package mission_test

import (
	"errors"
	"sync"
	"testing"

	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

func TestGeneratorDeterministicSeed(t *testing.T) {
	t.Parallel()

	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("Load error = %v", err)
	}

	for _, seed := range []uint64{0, 42} {
		g1 := mission.NewGenerator(cat, seed)
		g2 := mission.NewGenerator(cat, seed)

		used1 := make(map[string]bool)
		used2 := make(map[string]bool)
		for i := 0; i < 8; i++ {
			m1, err := g1.Next([]string{mission.PoolIndoor, mission.PoolOutdoor}, 3, used1, false)
			if err != nil {
				t.Fatalf("seed=%d step=%d g1.Next error = %v", seed, i, err)
			}
			m2, err := g2.Next([]string{mission.PoolIndoor, mission.PoolOutdoor}, 3, used2, false)
			if err != nil {
				t.Fatalf("seed=%d step=%d g2.Next error = %v", seed, i, err)
			}
			if m1.ID != m2.ID {
				t.Fatalf("seed=%d step=%d mismatch: %q != %q", seed, i, m1.ID, m2.ID)
			}
			used1[m1.TargetID] = true
			used2[m2.TargetID] = true
		}
	}
}

func TestGeneratorRespectsPoolAndDifficulty(t *testing.T) {
	t.Parallel()

	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("Load error = %v", err)
	}

	gen := mission.NewGenerator(cat, 123)
	for i := 0; i < 20; i++ {
		m, err := gen.Next([]string{mission.PoolIndoor}, 1, nil, true)
		if err != nil {
			t.Fatalf("Next error = %v", err)
		}
		if m.Pool != mission.PoolIndoor || m.Difficulty != 1 {
			t.Fatalf("picked mission %q with pool=%q diff=%d, want indoor diff 1", m.ID, m.Pool, m.Difficulty)
		}
	}
}

func TestGeneratorNoRepeatExhaustion(t *testing.T) {
	t.Parallel()

	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("Load error = %v", err)
	}

	gen := mission.NewGenerator(cat, 99)
	used := make(map[string]bool)

	m1, err := gen.Next([]string{mission.PoolOutdoor}, 1, used, false)
	if err != nil {
		t.Fatalf("1st pick error = %v", err)
	}
	used[m1.TargetID] = true

	m2, err := gen.Next([]string{mission.PoolOutdoor}, 1, used, false)
	if err != nil {
		t.Fatalf("2nd pick error = %v", err)
	}
	if m2.TargetID == m1.TargetID {
		t.Fatalf("2nd pick repeated target %q", m2.TargetID)
	}
	used[m2.TargetID] = true

	if _, err := gen.Next([]string{mission.PoolOutdoor}, 1, used, false); !errors.Is(err, mission.ErrNoMissionsAvailable) {
		t.Fatalf("3rd pick error = %v, want ErrNoMissionsAvailable", err)
	}
}

func TestGeneratorAllowRepeatPrefersUnusedFirst(t *testing.T) {
	t.Parallel()

	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("Load error = %v", err)
	}

	gen := mission.NewGenerator(cat, 7)
	used := make(map[string]bool)

	m1, err := gen.Next([]string{mission.PoolOutdoor}, 1, used, true)
	if err != nil {
		t.Fatalf("1st pick error = %v", err)
	}
	used[m1.TargetID] = true

	m2, err := gen.Next([]string{mission.PoolOutdoor}, 1, used, true)
	if err != nil {
		t.Fatalf("2nd pick error = %v", err)
	}
	if m2.TargetID == m1.TargetID {
		t.Fatalf("expected unused target before repeat, got %q twice", m2.TargetID)
	}
	used[m2.TargetID] = true

	m3, err := gen.Next([]string{mission.PoolOutdoor}, 1, used, true)
	if err != nil {
		t.Fatalf("3rd pick with allowRepeat=true error = %v", err)
	}
	if m3.Pool != mission.PoolOutdoor || m3.Difficulty != 1 {
		t.Fatalf("3rd pick out of filter: %+v", m3)
	}
}

func TestGeneratorEmptyPoolAndNilCatalog(t *testing.T) {
	t.Parallel()

	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("Load error = %v", err)
	}

	gen := mission.NewGenerator(cat, 1)
	if _, err := gen.Next([]string{"underwater"}, 3, nil, true); !errors.Is(err, mission.ErrNoMissionsAvailable) {
		t.Fatalf("unknown pool error = %v, want ErrNoMissionsAvailable", err)
	}
	if _, err := gen.Next([]string{mission.PoolIndoor}, 0, nil, true); !errors.Is(err, mission.ErrNoMissionsAvailable) {
		t.Fatalf("maxDifficulty=0 error = %v, want ErrNoMissionsAvailable", err)
	}

	nilGen := mission.NewGenerator(nil, 1)
	if _, err := nilGen.Next([]string{mission.PoolIndoor}, 3, nil, true); !errors.Is(err, mission.ErrNoMissionsAvailable) {
		t.Fatalf("nil catalog error = %v, want ErrNoMissionsAvailable", err)
	}
}

func TestNewRandomGeneratorAndConcurrentSafety(t *testing.T) {
	t.Parallel()

	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("Load error = %v", err)
	}

	gen, err := mission.NewRandomGenerator(cat)
	if err != nil {
		t.Fatalf("NewRandomGenerator error = %v", err)
	}

	var wg sync.WaitGroup
	for g := 0; g < 8; g++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for i := 0; i < 50; i++ {
				m, err := gen.Next([]string{mission.PoolOutdoor, mission.PoolIndoor}, 3, nil, true)
				if err != nil {
					t.Errorf("concurrent Next error = %v", err)
					return
				}
				if m.ID == "" {
					t.Error("concurrent Next returned empty mission ID")
					return
				}
			}
		}()
	}
	wg.Wait()
}

func TestGeneratorMotionPool(t *testing.T) {
	t.Parallel()

	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("Load error = %v", err)
	}

	gen := mission.NewGenerator(cat, 2026)
	used := make(map[string]bool)
	for i := 0; i < 4; i++ {
		m, err := gen.Next([]string{mission.PoolMotion}, 3, used, false)
		if err != nil {
			t.Fatalf("step %d Next(motion) error = %v", i, err)
		}
		if m.Pool != mission.PoolMotion {
			t.Fatalf("step %d picked pool %q, want %q", i, m.Pool, mission.PoolMotion)
		}
		if used[m.TargetID] {
			t.Fatalf("step %d repeated target %q", i, m.TargetID)
		}
		used[m.TargetID] = true
	}
	if _, err := gen.Next([]string{mission.PoolMotion}, 3, used, false); !errors.Is(err, mission.ErrNoMissionsAvailable) {
		t.Fatalf("5th pick error = %v, want ErrNoMissionsAvailable", err)
	}
}

func TestGeneratorOnlyTargets(t *testing.T) {
	t.Parallel()

	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("Load error = %v", err)
	}

	gen := mission.NewGenerator(cat, 12)
	pools := []string{mission.PoolIndoor, mission.PoolMotion}
	only := []string{"clock", "jumps", "watch"}
	used := make(map[string]bool)
	for i := range only {
		m, err := gen.Next(pools, 3, used, false, only...)
		if err != nil {
			t.Fatalf("step %d Next error = %v", i, err)
		}
		if used[m.TargetID] || (m.TargetID != "clock" && m.TargetID != "jumps" && m.TargetID != "watch") {
			t.Fatalf("step %d picked %q (used=%v)", i, m.TargetID, used)
		}
		used[m.TargetID] = true
	}
	if _, err := gen.Next(pools, 3, used, false, only...); !errors.Is(err, mission.ErrNoMissionsAvailable) {
		t.Fatalf("4th pick error = %v, want ErrNoMissionsAvailable", err)
	}
	m, err := gen.Next(pools, 3, used, true, only...)
	if err != nil || !used[m.TargetID] {
		t.Fatalf("repeat pick = (%q, %v), want one of %v", m.TargetID, err, only)
	}
}
