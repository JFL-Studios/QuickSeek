package clock_test

import (
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/jayson-poirier/QuickSeek/backend/internal/clock"
)

func TestRealClock(t *testing.T) {
	var clk clock.Clock = clock.Real{}

	before := time.Now().UTC()
	now := clk.Now()
	after := time.Now().UTC()

	if now.Location() != time.UTC {
		t.Fatalf("expected UTC location, got %v", now.Location())
	}
	if now.Before(before.Add(-time.Second)) || now.After(after.Add(time.Second)) {
		t.Fatalf("Now() = %v outside [%v, %v]", now, before, after)
	}

	// Timer that fires.
	fired := make(chan struct{}, 1)
	timer := clk.AfterFunc(10*time.Millisecond, func() {
		fired <- struct{}{}
	})
	select {
	case <-fired:
	case <-time.After(2 * time.Second):
		t.Fatal("real AfterFunc did not fire within 2s")
	}
	if timer.Stop() {
		t.Fatal("expected Stop() after firing to return false")
	}

	// Timer that is stopped before firing.
	var cancelled atomic.Bool
	t2 := clk.AfterFunc(200*time.Millisecond, func() {
		cancelled.Store(true)
	})
	if !t2.Stop() {
		t.Fatal("expected Stop() before firing to return true")
	}
	if t2.Stop() {
		t.Fatal("expected second Stop() to return false")
	}
	time.Sleep(30 * time.Millisecond)
	if cancelled.Load() {
		t.Fatal("stopped real timer fired unexpectedly")
	}
}

func TestFakeInitialAndSetMonotonic(t *testing.T) {
	t0 := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(t0)

	if !clk.Now().Equal(t0) {
		t.Fatalf("initial Now() = %v, want %v", clk.Now(), t0)
	}

	// Moving backwards via Set or Advance is a no-op.
	clk.Set(t0.Add(-5 * time.Second))
	if !clk.Now().Equal(t0) {
		t.Fatalf("Set backwards moved clock to %v", clk.Now())
	}
	clk.Advance(-5 * time.Second)
	if !clk.Now().Equal(t0) {
		t.Fatalf("negative Advance moved clock to %v", clk.Now())
	}

	t1 := t0.Add(42 * time.Second)
	clk.Set(t1)
	if !clk.Now().Equal(t1) {
		t.Fatalf("Set(%v) yielded Now() = %v", t1, clk.Now())
	}
}

func TestFakeOrderingSameTimestamp(t *testing.T) {
	t0 := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(t0)

	var order []int
	for i := 0; i < 10; i++ {
		idx := i
		clk.AfterFunc(5*time.Second, func() {
			order = append(order, idx)
		})
	}

	if clk.Pending() != 10 {
		t.Fatalf("Pending() = %d, want 10", clk.Pending())
	}

	clk.Advance(5 * time.Second)
	if len(order) != 10 {
		t.Fatalf("fired %d timers, want 10", len(order))
	}
	for i, got := range order {
		if got != i {
			t.Fatalf("order[%d] = %d, want %d (full=%v)", i, got, i, order)
		}
	}
	if clk.Pending() != 0 {
		t.Fatalf("Pending() = %d, want 0", clk.Pending())
	}
}

func TestFakeStepByStepNowAndChainedTimers(t *testing.T) {
	t0 := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(t0)

	var events []string
	clk.AfterFunc(10*time.Second, func() {
		if !clk.Now().Equal(t0.Add(10 * time.Second)) {
			t.Errorf("inside A: Now() = %v, want %v", clk.Now(), t0.Add(10*time.Second))
		}
		events = append(events, "A")
		clk.AfterFunc(5*time.Second, func() {
			if !clk.Now().Equal(t0.Add(15 * time.Second)) {
				t.Errorf("inside B: Now() = %v, want %v", clk.Now(), t0.Add(15*time.Second))
			}
			events = append(events, "B")
		})
	})

	clk.AfterFunc(25*time.Second, func() {
		if !clk.Now().Equal(t0.Add(25 * time.Second)) {
			t.Errorf("inside C: Now() = %v, want %v", clk.Now(), t0.Add(25*time.Second))
		}
		events = append(events, "C")
	})

	clk.Advance(30 * time.Second)

	want := []string{"A", "B", "C"}
	if len(events) != len(want) {
		t.Fatalf("events = %v, want %v", events, want)
	}
	for i := range want {
		if events[i] != want[i] {
			t.Fatalf("events[%d] = %q, want %q (all=%v)", i, events[i], want[i], events)
		}
	}
	if !clk.Now().Equal(t0.Add(30 * time.Second)) {
		t.Fatalf("final Now() = %v, want %v", clk.Now(), t0.Add(30*time.Second))
	}
}

func TestFakeReentrancyNoDeadlock(t *testing.T) {
	t0 := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(t0)

	var selfTimer clock.Timer
	var otherTimer clock.Timer
	var otherFired bool
	var chainedFired bool

	selfTimer = clk.AfterFunc(5*time.Second, func() {
		_ = clk.Now()
		if selfTimer.Stop() {
			t.Error("selfTimer.Stop() inside own callback returned true, want false")
		}
		if !otherTimer.Stop() {
			t.Error("otherTimer.Stop() returned false, want true")
		}
		clk.AfterFunc(2*time.Second, func() {
			chainedFired = true
		})
	})
	otherTimer = clk.AfterFunc(10*time.Second, func() {
		otherFired = true
	})

	clk.Advance(15 * time.Second)

	if otherFired {
		t.Fatal("otherTimer fired despite being stopped inside callback")
	}
	if !chainedFired {
		t.Fatal("chained timer scheduled inside callback did not fire")
	}
}

func TestFakeAfterFuncZeroAndNegative(t *testing.T) {
	t0 := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(t0)

	var order []string
	tCancel := clk.AfterFunc(0, func() {
		order = append(order, "cancelled")
	})
	clk.AfterFunc(0, func() {
		order = append(order, "zero")
	})
	clk.AfterFunc(-3*time.Second, func() {
		order = append(order, "neg")
	})

	if len(order) != 0 {
		t.Fatalf("timers executed synchronously on AfterFunc: %v", order)
	}
	if !tCancel.Stop() {
		t.Fatal("expected Stop() on zero-duration timer before Advance(0) to return true")
	}

	clk.Advance(0)
	if len(order) != 2 || order[0] != "zero" || order[1] != "neg" {
		t.Fatalf("order = %v, want [zero neg]", order)
	}
	if !clk.Now().Equal(t0) {
		t.Fatalf("Advance(0) changed Now() to %v", clk.Now())
	}
}

func TestFakeAfterFuncNilPanics(t *testing.T) {
	clk := clock.NewFake(time.Unix(0, 0).UTC())
	defer func() {
		if recover() == nil {
			t.Fatal("expected panic on nil AfterFunc callback")
		}
	}()
	clk.AfterFunc(time.Second, nil)
}

func TestFakeStopSemantics(t *testing.T) {
	t0 := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(t0)

	fired := false
	timer := clk.AfterFunc(5*time.Second, func() { fired = true })
	if clk.Pending() != 1 {
		t.Fatalf("Pending() = %d, want 1", clk.Pending())
	}
	if !timer.Stop() {
		t.Fatal("first Stop() returned false, want true")
	}
	if timer.Stop() {
		t.Fatal("second Stop() returned true, want false")
	}
	if clk.Pending() != 0 {
		t.Fatalf("Pending() after Stop() = %d, want 0", clk.Pending())
	}

	clk.Advance(10 * time.Second)
	if fired {
		t.Fatal("stopped timer fired after Advance")
	}

	// Timer that fires normally cannot be stopped afterwards.
	timer2 := clk.AfterFunc(time.Second, func() {})
	clk.Advance(time.Second)
	if timer2.Stop() {
		t.Fatal("Stop() after timer fired returned true, want false")
	}
}

func TestFakeSetFiresDueTimersStepByStep(t *testing.T) {
	t0 := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(t0)

	var seen []time.Duration
	clk.AfterFunc(4*time.Second, func() { seen = append(seen, clk.Now().Sub(t0)) })
	clk.AfterFunc(8*time.Second, func() { seen = append(seen, clk.Now().Sub(t0)) })
	clk.AfterFunc(12*time.Second, func() { seen = append(seen, clk.Now().Sub(t0)) })

	clk.Set(t0.Add(10 * time.Second))
	if len(seen) != 2 || seen[0] != 4*time.Second || seen[1] != 8*time.Second {
		t.Fatalf("seen = %v, want [4s 8s]", seen)
	}
	if clk.Pending() != 1 {
		t.Fatalf("Pending() = %d, want 1", clk.Pending())
	}
}

func TestFakeConcurrentRace(t *testing.T) {
	t0 := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(t0)

	var wg sync.WaitGroup
	var count atomic.Int64

	for g := 0; g < 8; g++ {
		wg.Add(1)
		go func(id int) {
			defer wg.Done()
			for i := 0; i < 50; i++ {
				_ = clk.Now()
				tm := clk.AfterFunc(time.Duration(i%5)*time.Millisecond, func() {
					count.Add(1)
				})
				if i%3 == 0 {
					tm.Stop()
				}
				if i%7 == 0 {
					clk.Advance(2 * time.Millisecond)
				}
			}
		}(g)
	}
	wg.Wait()

	clk.Advance(time.Second)
	if clk.Pending() != 0 {
		t.Fatalf("Pending() after final Advance = %d, want 0", clk.Pending())
	}
	if count.Load() == 0 {
		t.Fatal("expected at least some concurrent timers to fire")
	}
}
