// Command server runs the QuickSeek backend.
package main

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/jayson-poirier/QuickSeek/backend/internal/api"
	"github.com/jayson-poirier/QuickSeek/backend/internal/clock"
	"github.com/jayson-poirier/QuickSeek/backend/internal/config"
	"github.com/jayson-poirier/QuickSeek/backend/internal/game"
	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
	"github.com/jayson-poirier/QuickSeek/backend/internal/ws"
)

func main() {
	if err := run(); err != nil {
		slog.Error("fatal", "err", err)
		os.Exit(1)
	}
}

func run() error {
	cfg, err := config.Load()
	if err != nil {
		return err
	}
	slog.SetDefault(slog.New(slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{Level: cfg.LogSlogLevel()})))
	slog.Info("starting", "config", cfg)

	cat, err := mission.Load(cfg.CatalogPath)
	if err != nil {
		return err
	}

	mgr := game.NewManager(clock.Real{}, cat, game.ManagerConfig{
		FinishedTTL:          cfg.FinishedTTL,
		LobbyIdleTTL:         cfg.LobbyIdleTTL,
		AbandonedTTL:         cfg.AbandonedTTL,
		LobbyDisconnectGrace: cfg.LobbyDisconnectGrace,
		HostGrace:            cfg.HostGrace,
		LobbyHostGrace:       cfg.LobbyHostGrace,
		MinCompletionDelay:   cfg.MinCompletionDelay,
		ActorCommandTimeout:  cfg.ActorCommandTimeout,
		MaxGlobalSessions:    cfg.MaxGlobalSessions,
		MissionSeed:          cfg.MissionSeed,
		PrepareEvent:         ws.PrepareEvent,
	})

	wsHandler := ws.NewHandler(mgr, ws.Options{
		PingInterval:  cfg.WSPingInterval,
		PongTimeout:   cfg.WSPongTimeout,
		WriteTimeout:  cfg.WSWriteTimeout,
		SendQueueSize: cfg.WSSendQueueSize,
	})

	srv := &http.Server{
		Addr:              cfg.ListenAddr(),
		Handler:           api.NewRouter(cfg, mgr, cat, wsHandler),
		ReadHeaderTimeout: 10 * time.Second,
		IdleTimeout:       120 * time.Second,
	}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	// Periodic cleanup: TTLs and grace periods.
	go func() {
		t := time.NewTicker(cfg.CleanupInterval)
		defer t.Stop()
		for {
			select {
			case <-ctx.Done():
				return
			case now := <-t.C:
				mgr.Tick(now)
			}
		}
	}()

	errCh := make(chan error, 1)
	go func() {
		slog.Info("listening", "addr", srv.Addr)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			errCh <- err
		}
		close(errCh)
	}()

	select {
	case err := <-errCh:
		return err
	case <-ctx.Done():
	}

	slog.Info("shutting down")
	sctx, cancel := context.WithTimeout(context.Background(), cfg.ShutdownTimeout)
	defer cancel()
	// Stop accepting new sessions, broadcast server_shutdown and close every WS with 1012,
	// then drain HTTP requests.
	if err := mgr.Shutdown(sctx); err != nil {
		slog.Warn("manager shutdown", "err", err)
	}
	if err := srv.Shutdown(sctx); err != nil {
		slog.Warn("http shutdown", "err", err)
	}
	slog.Info("stopped")
	return nil
}
