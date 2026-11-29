package ws

import (
	"context"
	"encoding/json"
	"fmt"
	"log/slog"
	"runtime/debug"
	"sync"
	"time"

	"github.com/coder/websocket"

	"github.com/jayson-poirier/QuickSeek/backend/internal/game"
)

// prepared is a game.PreparedEvent whose JSON is marshalled once per broadcast.
type prepared struct {
	evt  game.Event
	data []byte
}

func (p *prepared) RawEvent() game.Event { return p.evt }

// PrepareEvent is the game.EventPreparer used by the Manager: one json.Marshal per broadcast.
func PrepareEvent(evt game.Event) game.PreparedEvent {
	b, err := json.Marshal(evt)
	if err != nil {
		slog.Error("ws: marshal event", "type", evt.Type, "err", err)
	}
	return &prepared{evt: evt, data: b}
}

func encode(p game.PreparedEvent) []byte {
	if pp, ok := p.(*prepared); ok && pp.data != nil {
		return pp.data
	}
	b, _ := json.Marshal(p.RawEvent())
	return b
}

type closeReq struct {
	code   websocket.StatusCode
	reason string
}

// conn is one player's WebSocket; it implements game.Subscriber (non-blocking Send/Close).
type conn struct {
	ws    *websocket.Conn
	opts  Options
	queue chan []byte

	closeOnce sync.Once
	closeCh   chan closeReq
}

func newConn(c *websocket.Conn, opts Options) *conn {
	return &conn{
		ws: c, opts: opts,
		queue:   make(chan []byte, opts.SendQueueSize),
		closeCh: make(chan closeReq, 1),
	}
}

// Send enqueues a message; a full queue closes the connection with 4009.
func (c *conn) Send(msg game.PreparedEvent) {
	b := encode(msg)
	if b == nil {
		return
	}
	select {
	case c.queue <- b:
	default:
		c.Close(game.CloseSlowConsumer, "send queue full")
	}
}

// Close asks the writer to flush pending messages and close with code.
func (c *conn) Close(code int, reason string) {
	c.closeOnce.Do(func() {
		c.closeCh <- closeReq{code: websocket.StatusCode(code), reason: reason}
	})
}

// writeLoop sends queued messages and pings until ctx ends or Close is requested.
func (c *conn) writeLoop(ctx context.Context, cancel context.CancelFunc) {
	defer cancel()
	defer func() {
		if r := recover(); r != nil {
			slog.Error("ws: writeLoop panic", "panic", fmt.Sprint(r), "stack", string(debug.Stack()))
		}
	}()
	ping := time.NewTicker(c.opts.PingInterval)
	defer ping.Stop()

	write := func(b []byte) bool {
		wctx, wcancel := context.WithTimeout(ctx, c.opts.WriteTimeout)
		defer wcancel()
		return c.ws.Write(wctx, websocket.MessageText, b) == nil
	}

	for {
		select {
		case <-ctx.Done():
			return
		case b := <-c.queue:
			if !write(b) {
				return
			}
		case <-ping.C:
			pctx, pcancel := context.WithTimeout(ctx, c.opts.PongTimeout)
			err := c.ws.Ping(pctx)
			pcancel()
			if err != nil {
				_ = c.ws.Close(websocket.StatusGoingAway, "ping timeout")
				return
			}
		case req := <-c.closeCh:
			// Close immediately for slow consumers (4009) or replaced sockets (4008);
			// flush queued messages only on clean/lifecycle closes (e.g. session_closed, server_shutdown).
			if req.code != websocket.StatusCode(game.CloseSlowConsumer) && req.code != websocket.StatusCode(game.CloseReplaced) {
				for drained := false; !drained; {
					select {
					case b := <-c.queue:
						if !write(b) {
							drained = true
						}
					default:
						drained = true
					}
				}
			}
			_ = c.ws.Close(req.code, req.reason)
			return
		}
	}
}

// readLoop answers {"type":"ping"} with pong and ignores any other message.
func (c *conn) readLoop(ctx context.Context) {
	defer func() {
		if r := recover(); r != nil {
			slog.Error("ws: readLoop panic", "panic", fmt.Sprint(r), "stack", string(debug.Stack()))
		}
	}()
	for {
		_, data, err := c.ws.Read(ctx)
		if err != nil {
			return
		}
		var msg struct {
			Type string `json:"type"`
		}
		if json.Unmarshal(data, &msg) == nil && msg.Type == "ping" {
			c.Send(PrepareEvent(game.Event{
				Type:       game.EventPong,
				ServerTime: game.FormatTime(time.Now()),
				Data:       struct{}{},
			}))
		}
	}
}
