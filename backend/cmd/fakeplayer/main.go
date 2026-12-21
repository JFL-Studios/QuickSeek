// Command fakeplayer simulates QuickSeek players for tests and demos.
//
// Without -code it creates a session (host bot), adds bots, plays a full game and exits 0
// when every bot received game_ended. With -code it joins an existing session and plays.
package main

import (
	"bytes"
	"context"
	"encoding/json"
	"flag"
	"fmt"
	"log"
	"math/rand/v2"
	"net/http"
	"os"
	"strings"
	"sync"
	"time"

	"github.com/coder/websocket"
)

type creds struct {
	PlayerID    string `json:"playerId"`
	PlayerToken string `json:"playerToken"`
	WSURL       string `json:"wsUrl"`
	Session     struct {
		Code string `json:"code"`
	} `json:"session"`
}

type envelope struct {
	Type string          `json:"type"`
	Seq  uint64          `json:"seq"`
	Data json.RawMessage `json:"data"`
}

type roundStarted struct {
	RoundNumber int `json:"roundNumber"`
	Mission     struct {
		ID            string  `json:"id"`
		ModelClass    string  `json:"modelClass"`
		MinConfidence float64 `json:"minConfidence"`
		Label         struct {
			FR string `json:"fr"`
		} `json:"label"`
	} `json:"mission"`
}

var (
	baseURL  = flag.String("url", "http://localhost:8080", "server base URL")
	code     = flag.String("code", "", "join an existing session instead of creating one")
	bots     = flag.Int("bots", 3, "number of bots (including the host bot when creating)")
	rounds   = flag.Int("rounds", 2, "rounds when creating a session")
	duration = flag.Int("duration", 15, "round duration (seconds) when creating a session")
	missRate = flag.Float64("miss", 0.0, "probability that a bot does not find the object in a round")
	timeout  = flag.Duration("timeout", 3*time.Minute, "overall timeout")
)

func main() {
	flag.Parse()
	log.SetFlags(log.Ltime | log.Lmicroseconds)
	ctx, cancel := context.WithTimeout(context.Background(), *timeout)
	defer cancel()
	if err := run(ctx); err != nil {
		log.Printf("FAIL: %v", err)
		os.Exit(1)
	}
	log.Printf("OK")
}

func run(ctx context.Context) error {
	var host *creds
	sessionCode := *code
	if sessionCode == "" {
		host = &creds{}
		body := map[string]any{
			"nickname": "HostBot",
			"settings": map[string]any{
				"roundCount": *rounds, "roundDurationSec": *duration,
				"countdownSec": 0, "intermissionSec": 3, "missionPools": []string{"indoor", "outdoor"},
			},
		}
		if err := call(ctx, "POST", "/v1/sessions", "", body, http.StatusCreated, host); err != nil {
			return fmt.Errorf("create session: %w", err)
		}
		sessionCode = host.Session.Code
		log.Printf("session %s created", sessionCode)
	}

	var players []*creds
	if host != nil {
		players = append(players, host)
	}
	for i := len(players); i < *bots; i++ {
		c := &creds{}
		nick := fmt.Sprintf("Bot%d", i+1)
		if err := call(ctx, "POST", "/v1/sessions/"+sessionCode+"/players", "", map[string]any{"nickname": nick}, http.StatusCreated, c); err != nil {
			return fmt.Errorf("join %s: %w", nick, err)
		}
		players = append(players, c)
	}

	var wg sync.WaitGroup
	errs := make(chan error, len(players))
	ready := make(chan struct{}, len(players))
	for i, p := range players {
		wg.Add(1)
		go func(i int, p *creds) {
			defer wg.Done()
			if err := play(ctx, sessionCode, fmt.Sprintf("bot%d", i+1), p, ready); err != nil {
				errs <- err
			}
		}(i, p)
	}

	if host != nil {
		for range players {
			select {
			case <-ready:
			case <-ctx.Done():
				return ctx.Err()
			}
		}
		if err := call(ctx, "POST", "/v1/sessions/"+sessionCode+"/start", host.PlayerToken, nil, http.StatusAccepted, nil); err != nil {
			return fmt.Errorf("start: %w", err)
		}
		log.Printf("game started")
	}

	wg.Wait()
	close(errs)
	for err := range errs {
		return err
	}

	if host != nil {
		var sb struct {
			Scoreboard []struct {
				Rank     int    `json:"rank"`
				Nickname string `json:"nickname"`
				Score    int    `json:"score"`
				Found    int    `json:"missionsFound"`
			} `json:"scoreboard"`
		}
		if err := call(ctx, "GET", "/v1/sessions/"+sessionCode+"/scoreboard", host.PlayerToken, nil, http.StatusOK, &sb); err != nil {
			return fmt.Errorf("scoreboard: %w", err)
		}
		for _, e := range sb.Scoreboard {
			log.Printf("  #%d %-8s %4d pts (%d found)", e.Rank, e.Nickname, e.Score, e.Found)
		}
		if len(sb.Scoreboard) != len(players) {
			return fmt.Errorf("scoreboard has %d entries, want %d", len(sb.Scoreboard), len(players))
		}
	}
	return nil
}

// play connects one bot over WebSocket and plays until game_ended.
func play(ctx context.Context, sessionCode, name string, p *creds, ready chan<- struct{}) error {
	wsURL := strings.Replace(*baseURL, "http", "ws", 1) + "/v1/sessions/" + sessionCode + "/ws"
	c, _, err := websocket.Dial(ctx, wsURL, &websocket.DialOptions{
		HTTPHeader: http.Header{"Authorization": {"Bearer " + p.PlayerToken}},
	})
	if err != nil {
		return fmt.Errorf("%s dial: %w", name, err)
	}
	defer c.CloseNow()
	c.SetReadLimit(1 << 20)

	var lastSeq uint64
	for {
		_, data, err := c.Read(ctx)
		if err != nil {
			return fmt.Errorf("%s read: %w", name, err)
		}
		var ev envelope
		if err := json.Unmarshal(data, &ev); err != nil {
			return fmt.Errorf("%s bad envelope: %w", name, err)
		}
		if ev.Type != "pong" && ev.Type != "session_snapshot" && ev.Seq <= lastSeq && lastSeq != 0 {
			return fmt.Errorf("%s non-increasing seq %d after %d (%s)", name, ev.Seq, lastSeq, ev.Type)
		}
		if ev.Seq > lastSeq {
			lastSeq = ev.Seq
		}
		switch ev.Type {
		case "session_snapshot":
			ready <- struct{}{}
		case "round_started":
			var rs roundStarted
			if err := json.Unmarshal(ev.Data, &rs); err != nil {
				return fmt.Errorf("%s round_started: %w", name, err)
			}
			log.Printf("%s round %d: find %q", name, rs.RoundNumber, rs.Mission.Label.FR)
			if rand.Float64() < *missRate {
				continue
			}
			go func(rs roundStarted) {
				time.Sleep(time.Duration(1200+rand.IntN(1500)) * time.Millisecond)
				conf := min(1.0, rs.Mission.MinConfidence+0.1)
				var res struct {
					Already    bool `json:"alreadyCompleted"`
					TotalScore int  `json:"totalScore"`
					Completion struct {
						Rank   int `json:"rank"`
						Points int `json:"points"`
					} `json:"completion"`
				}
				err := call(ctx, "POST", "/v1/sessions/"+sessionCode+"/completions", p.PlayerToken, map[string]any{
					"roundNumber": rs.RoundNumber, "missionId": rs.Mission.ID,
					"detectedClass": rs.Mission.ModelClass, "confidence": conf,
					"clientRequestId": fmt.Sprintf("%s-r%d", name, rs.RoundNumber),
				}, http.StatusOK, &res)
				if err != nil {
					log.Printf("%s completion: %v", name, err)
					return
				}
				log.Printf("%s found it: rank %d, +%d (total %d)", name, res.Completion.Rank, res.Completion.Points, res.TotalScore)
			}(rs)
		case "round_ended":
			var re struct {
				RoundNumber int    `json:"roundNumber"`
				Reason      string `json:"reason"`
			}
			_ = json.Unmarshal(ev.Data, &re)
			log.Printf("%s round %d ended (%s)", name, re.RoundNumber, re.Reason)
		case "game_ended":
			log.Printf("%s game ended", name)
			_ = c.Close(websocket.StatusNormalClosure, "bye")
			return nil
		case "session_closed", "server_shutdown":
			return fmt.Errorf("%s unexpected %s", name, ev.Type)
		}
	}
}

func call(ctx context.Context, method, path, token string, body any, want int, out any) error {
	var rd *bytes.Reader
	if body != nil {
		b, _ := json.Marshal(body)
		rd = bytes.NewReader(b)
	} else {
		rd = bytes.NewReader(nil)
	}
	req, err := http.NewRequestWithContext(ctx, method, *baseURL+path, rd)
	if err != nil {
		return err
	}
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	resp, err := http.DefaultClient.Do(req)
	if err != nil {
		return err
	}
	defer resp.Body.Close()
	if resp.StatusCode != want {
		var e map[string]any
		_ = json.NewDecoder(resp.Body).Decode(&e)
		return fmt.Errorf("%s %s: status %d, want %d: %v", method, path, resp.StatusCode, want, e)
	}
	if out != nil {
		return json.NewDecoder(resp.Body).Decode(out)
	}
	return nil
}
