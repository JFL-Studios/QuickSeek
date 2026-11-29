package clock

import (
	"container/heap"
	"sync"
	"time"
)

// Timer represents a cancellable scheduled callback.
type Timer interface {
	Stop() bool
}

// Clock abstracts time reading and timer scheduling for deterministic testing.
type Clock interface {
	Now() time.Time
	AfterFunc(d time.Duration, f func()) Timer
}

// Real implements Clock using the standard library time package in UTC.
type Real struct{}

// Now returns the current UTC time.
func (Real) Now() time.Time {
	return time.Now().UTC()
}

// AfterFunc schedules f to run in its own goroutine after duration d.
func (Real) AfterFunc(d time.Duration, f func()) Timer {
	return time.AfterFunc(d, f)
}

// Fake is a thread-safe, deterministic Clock controlled manually via Advance and Set.
type Fake struct {
	mu     sync.Mutex
	now    time.Time
	nextID uint64
	timers timerHeap
}

// NewFake creates a Fake clock initialized at start.
func NewFake(start time.Time) *Fake {
	return &Fake{
		now: start,
	}
}

// Now returns the current simulated time.
func (f *Fake) Now() time.Time {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.now
}

// AfterFunc schedules fn to fire once the simulated clock reaches Now()+d.
// Negative durations are clamped to 0. fn is never executed synchronously;
// timers at or behind Now() fire on the next Advance or Set call.
func (f *Fake) AfterFunc(d time.Duration, fn func()) Timer {
	if fn == nil {
		panic("clock: AfterFunc called with nil func")
	}
	if d < 0 {
		d = 0
	}

	f.mu.Lock()
	defer f.mu.Unlock()

	t := &fakeTimer{
		fake:     f,
		id:       f.nextID,
		deadline: f.now.Add(d),
		fn:       fn,
	}
	f.nextID++
	heap.Push(&f.timers, t)
	return t
}

// Advance moves the simulated clock forward by d and fires all due timers
// in deterministic (deadline, registration-order) sequence.
// Negative durations are a no-op; d == 0 drains timers due at or before Now().
func (f *Fake) Advance(d time.Duration) {
	if d < 0 {
		return
	}

	f.mu.Lock()
	target := f.now.Add(d)
	f.advanceLocked(target)
	f.mu.Unlock()
}

// Set advances the simulated clock to t and fires all due timers up to t.
// Moving backwards (t before Now()) is a no-op.
func (f *Fake) Set(t time.Time) {
	f.mu.Lock()
	if t.Before(f.now) {
		f.mu.Unlock()
		return
	}
	f.advanceLocked(t)
	f.mu.Unlock()
}

// Pending returns the number of active, non-stopped, unfired timers.
func (f *Fake) Pending() int {
	f.mu.Lock()
	defer f.mu.Unlock()
	return len(f.timers)
}

func (f *Fake) advanceLocked(target time.Time) {
	for {
		if len(f.timers) == 0 || f.timers[0].deadline.After(target) {
			if target.After(f.now) {
				f.now = target
			}
			return
		}

		next := heap.Pop(&f.timers).(*fakeTimer)
		next.fired = true
		if next.deadline.After(f.now) {
			f.now = next.deadline
		}

		f.mu.Unlock()
		next.fn()
		f.mu.Lock()
	}
}

type fakeTimer struct {
	fake     *Fake
	id       uint64
	deadline time.Time
	fn       func()
	stopped  bool
	fired    bool
	index    int
}

func (t *fakeTimer) Stop() bool {
	t.fake.mu.Lock()
	defer t.fake.mu.Unlock()

	if t.stopped || t.fired {
		return false
	}
	t.stopped = true
	heap.Remove(&t.fake.timers, t.index)
	return true
}

type timerHeap []*fakeTimer

func (h timerHeap) Len() int { return len(h) }

func (h timerHeap) Less(i, j int) bool {
	if h[i].deadline.Equal(h[j].deadline) {
		return h[i].id < h[j].id
	}
	return h[i].deadline.Before(h[j].deadline)
}

func (h timerHeap) Swap(i, j int) {
	h[i], h[j] = h[j], h[i]
	h[i].index = i
	h[j].index = j
}

func (h *timerHeap) Push(x any) {
	t := x.(*fakeTimer)
	t.index = len(*h)
	*h = append(*h, t)
}

func (h *timerHeap) Pop() any {
	old := *h
	n := len(old)
	t := old[n-1]
	old[n-1] = nil
	t.index = -1
	*h = old[:n-1]
	return t
}
