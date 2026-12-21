package mission

import (
	"bytes"
	_ "embed"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"math"
	"os"
	"slices"
	"strings"
)

const (
	// PoolOutdoor identifies outdoor-only or outdoor-tagged missions.
	PoolOutdoor = "outdoor"
	// PoolIndoor identifies indoor-only or indoor-tagged missions.
	PoolIndoor = "indoor"
	// PoolMotion identifies body-movement challenges (Pose Landmarker).
	PoolMotion = "motion"
)

//go:embed catalog.json
var embeddedCatalogJSON []byte

// LocalizedText carries bilingual French and English text.
type LocalizedText struct {
	FR string `json:"fr"`
	EN string `json:"en"`
}

// Mission describes a single object-hunt target in the catalog.
type Mission struct {
	ID              string        `json:"id"`
	TargetID        string        `json:"targetId"`
	Pool            string        `json:"pool"`
	Difficulty      int           `json:"difficulty"`
	Label           LocalizedText `json:"label"`
	Hint            LocalizedText `json:"hint"`
	ModelClass      string        `json:"modelClass"`
	AcceptedClasses []string      `json:"acceptedClasses,omitempty"`
	MinConfidence   float64       `json:"minConfidence"`
}

// Catalog holds a validated, immutable set of missions.
type Catalog struct {
	missions []Mission
	byID     map[string]Mission
}

// Load parses and validates the mission catalog. If overridePath is non-empty
// after trimming, the JSON file at overridePath is loaded instead of the
// embedded catalog.json.
func Load(overridePath string) (*Catalog, error) {
	raw := embeddedCatalogJSON
	if trimmed := strings.TrimSpace(overridePath); trimmed != "" {
		data, err := os.ReadFile(trimmed)
		if err != nil {
			return nil, fmt.Errorf("mission: read catalog %q: %w", trimmed, err)
		}
		raw = data
	}

	missions, err := decodeCatalogJSON(raw)
	if err != nil {
		return nil, err
	}
	if len(missions) == 0 {
		return nil, errors.New("mission: catalog must contain at least one mission")
	}

	seenIDs := make(map[string]struct{}, len(missions))
	seenTargets := make(map[string]struct{}, len(missions))
	stored := make([]Mission, 0, len(missions))
	byID := make(map[string]Mission, len(missions))

	for i, m := range missions {
		if err := validateMission(m); err != nil {
			return nil, fmt.Errorf("mission: catalog entry %d (%q): %w", i, m.ID, err)
		}
		if _, dup := seenIDs[m.ID]; dup {
			return nil, fmt.Errorf("mission: duplicate mission id %q", m.ID)
		}
		if _, dup := seenTargets[m.TargetID]; dup {
			return nil, fmt.Errorf("mission: duplicate targetId %q", m.TargetID)
		}
		seenIDs[m.ID] = struct{}{}
		seenTargets[m.TargetID] = struct{}{}

		cloned := cloneMission(m)
		stored = append(stored, cloned)
		byID[cloned.ID] = cloned
	}

	return &Catalog{
		missions: stored,
		byID:     byID,
	}, nil
}

func decodeCatalogJSON(raw []byte) ([]Mission, error) {
	trimmed := bytes.TrimSpace(raw)
	if len(trimmed) == 0 {
		return nil, errors.New("mission: catalog JSON is empty")
	}

	dec := json.NewDecoder(bytes.NewReader(trimmed))
	dec.DisallowUnknownFields()

	var missions []Mission
	if trimmed[0] == '[' {
		if err := dec.Decode(&missions); err != nil {
			return nil, fmt.Errorf("mission: decode catalog array: %w", err)
		}
	} else {
		var wrapper struct {
			Missions []Mission `json:"missions"`
		}
		if err := dec.Decode(&wrapper); err != nil {
			return nil, fmt.Errorf("mission: decode catalog object: %w", err)
		}
		missions = wrapper.Missions
	}

	var trailing any
	if err := dec.Decode(&trailing); err != io.EOF {
		return nil, errors.New("mission: unexpected trailing data in catalog JSON")
	}
	return missions, nil
}

func validateMission(m Mission) error {
	if !isValidMissionID(m.ID) {
		return fmt.Errorf("invalid id %q (expected m_ + 8 uppercase alphanumeric chars)", m.ID)
	}
	if strings.TrimSpace(m.TargetID) == "" {
		return errors.New("targetId must be non-empty")
	}
	if m.Pool != PoolOutdoor && m.Pool != PoolIndoor && m.Pool != PoolMotion {
		return fmt.Errorf("invalid pool %q (expected outdoor, indoor, or motion)", m.Pool)
	}
	if m.Difficulty < 1 || m.Difficulty > 3 {
		return fmt.Errorf("difficulty must be in [1, 3], got %d", m.Difficulty)
	}
	if strings.TrimSpace(m.Label.FR) == "" || strings.TrimSpace(m.Label.EN) == "" {
		return errors.New("label.fr and label.en must be non-empty")
	}
	if strings.TrimSpace(m.Hint.FR) == "" || strings.TrimSpace(m.Hint.EN) == "" {
		return errors.New("hint.fr and hint.en must be non-empty")
	}
	if strings.TrimSpace(m.ModelClass) == "" {
		return errors.New("modelClass must be non-empty")
	}
	for i, ac := range m.AcceptedClasses {
		if strings.TrimSpace(ac) == "" {
			return fmt.Errorf("acceptedClasses[%d] must be non-empty", i)
		}
	}
	if math.IsNaN(m.MinConfidence) || math.IsInf(m.MinConfidence, 0) || m.MinConfidence <= 0 || m.MinConfidence > 1 {
		return fmt.Errorf("minConfidence must be in (0, 1], got %v", m.MinConfidence)
	}
	return nil
}

func isValidMissionID(id string) bool {
	if len(id) != 10 || id[0] != 'm' || id[1] != '_' {
		return false
	}
	for i := 2; i < len(id); i++ {
		c := id[i]
		if !((c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')) {
			return false
		}
	}
	return true
}

func cloneMission(m Mission) Mission {
	if m.AcceptedClasses != nil {
		cp := make([]string, len(m.AcceptedClasses))
		copy(cp, m.AcceptedClasses)
		m.AcceptedClasses = cp
	}
	return m
}

// All returns a defensive copy of all missions in catalog order.
func (c *Catalog) All() []Mission {
	if c == nil {
		return nil
	}
	out := make([]Mission, len(c.missions))
	for i, m := range c.missions {
		out[i] = cloneMission(m)
	}
	return out
}

// Filter returns a defensive copy of missions matching any pool in pools and with Difficulty <= maxDifficulty.
// When onlyTargets is given, missions whose TargetID is not listed are excluded.
func (c *Catalog) Filter(pools []string, maxDifficulty int, onlyTargets ...string) []Mission {
	if c == nil || len(pools) == 0 || maxDifficulty < 1 {
		return nil
	}
	poolSet := makePoolSet(pools)
	if len(poolSet) == 0 {
		return nil
	}

	var out []Mission
	for _, m := range c.missions {
		if isEligible(m, poolSet, maxDifficulty, onlyTargets) {
			out = append(out, cloneMission(m))
		}
	}
	return out
}

// CountEligible returns the count of missions Filter would return, without cloning slices.
func (c *Catalog) CountEligible(pools []string, maxDifficulty int, onlyTargets ...string) int {
	if c == nil || len(pools) == 0 || maxDifficulty < 1 {
		return 0
	}
	poolSet := makePoolSet(pools)
	if len(poolSet) == 0 {
		return 0
	}

	count := 0
	for _, m := range c.missions {
		if isEligible(m, poolSet, maxDifficulty, onlyTargets) {
			count++
		}
	}
	return count
}

func isEligible(m Mission, poolSet map[string]bool, maxDifficulty int, onlyTargets []string) bool {
	return poolSet[m.Pool] && m.Difficulty <= maxDifficulty &&
		(len(onlyTargets) == 0 || slices.Contains(onlyTargets, m.TargetID))
}

func makePoolSet(pools []string) map[string]bool {
	poolSet := make(map[string]bool, len(pools))
	for _, p := range pools {
		norm := strings.ToLower(strings.TrimSpace(p))
		if norm != "" {
			poolSet[norm] = true
		}
	}
	return poolSet
}

// ByID looks up a mission by ID and returns a defensive copy if found.
func (c *Catalog) ByID(id string) (Mission, bool) {
	if c == nil {
		return Mission{}, false
	}
	m, ok := c.byID[id]
	if !ok {
		return Mission{}, false
	}
	return cloneMission(m), true
}

// NormalizeClass trims surrounding whitespace and lowercases a detected ML class name.
func NormalizeClass(s string) string {
	return strings.ToLower(strings.TrimSpace(s))
}

// MatchesClass reports whether class matches m.ModelClass or any entry in m.AcceptedClasses
// after trimming whitespace and comparing case-insensitively.
func (m Mission) MatchesClass(class string) bool {
	norm := NormalizeClass(class)
	if norm == "" {
		return false
	}
	if NormalizeClass(m.ModelClass) == norm {
		return true
	}
	for _, ac := range m.AcceptedClasses {
		if NormalizeClass(ac) == norm {
			return true
		}
	}
	return false
}
