package mission

import (
	crand "crypto/rand"
	"encoding/binary"
	"errors"
	"io"
	"math/rand/v2"
	"sync"
)

// ErrNoMissionsAvailable is returned when no eligible mission can be selected.
var ErrNoMissionsAvailable = errors.New("mission: no eligible missions available")

// Generator selects missions from a Catalog using a thread-safe seeded PRNG.
type Generator struct {
	mu  sync.Mutex
	cat *Catalog
	rng *rand.Rand
}

// NewGenerator constructs a deterministic Generator seeded with seed.
func NewGenerator(cat *Catalog, seed uint64) *Generator {
	return &Generator{
		cat: cat,
		rng: rand.New(rand.NewPCG(seed, seed^0x9e3779b97f4a7c15)),
	}
}

// NewRandomGenerator constructs a Generator seeded from crypto/rand.
func NewRandomGenerator(cat *Catalog) (*Generator, error) {
	var buf [8]byte
	if _, err := io.ReadFull(crand.Reader, buf[:]); err != nil {
		return nil, err
	}
	return NewGenerator(cat, binary.LittleEndian.Uint64(buf[:])), nil
}

// Next selects an eligible mission matching pools, maxDifficulty and, when given, onlyTargets.
// Unused targets (not present with value true in usedTargets) are preferred first.
// When all eligible targets have been used, Next returns ErrNoMissionsAvailable unless allowRepeat is true.
// Next does not mutate usedTargets.
func (g *Generator) Next(pools []string, maxDifficulty int, usedTargets map[string]bool, allowRepeat bool, onlyTargets ...string) (Mission, error) {
	g.mu.Lock()
	defer g.mu.Unlock()

	if g.cat == nil {
		return Mission{}, ErrNoMissionsAvailable
	}

	eligible := g.cat.Filter(pools, maxDifficulty, onlyTargets...)
	if len(eligible) == 0 {
		return Mission{}, ErrNoMissionsAvailable
	}

	unused := make([]Mission, 0, len(eligible))
	for _, m := range eligible {
		if !usedTargets[m.TargetID] {
			unused = append(unused, m)
		}
	}

	if len(unused) > 0 {
		return unused[g.rng.IntN(len(unused))], nil
	}
	if !allowRepeat {
		return Mission{}, ErrNoMissionsAvailable
	}
	return eligible[g.rng.IntN(len(eligible))], nil
}
