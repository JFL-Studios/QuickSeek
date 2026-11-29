package game

import (
	"bytes"
	"encoding/json"
	"errors"
	"slices"
	"testing"

	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

func loadTestCatalog(t *testing.T) *mission.Catalog {
	t.Helper()
	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("mission.Load: %v", err)
	}
	return cat
}

func TestDefaultSettingsAndPresets(t *testing.T) {
	cat := loadTestCatalog(t)

	def := DefaultSettings()
	if err := def.Validate(); err != nil {
		t.Fatalf("DefaultSettings().Validate() = %v", err)
	}
	if err := def.ValidateCatalog(cat); err != nil {
		t.Fatalf("DefaultSettings().ValidateCatalog() = %v", err)
	}
	if def.RoundCount != 5 || def.RoundDurationSec != 120 || def.IntermissionSec != 5 ||
		def.CountdownSec != 3 || def.MinPlayers != 1 || def.MaxPlayers != 12 ||
		!def.AllowLateJoin || def.ScoringMode != ScoringRanked || def.FindPoints != 25 ||
		!def.EndRoundWhenAllFound || def.MaxDifficulty != 3 ||
		def.AllowRepeatMissions {
		t.Fatalf("unexpected DefaultSettings: %+v", def)
	}

	quick, ok := SettingsForPreset(PresetQuick)
	if !ok {
		t.Fatal("PresetQuick missing")
	}
	if quick.RoundCount != 3 || quick.RoundDurationSec != 60 || quick.IntermissionSec != 5 {
		t.Fatalf("unexpected quick preset: %+v", quick)
	}
	if err := quick.ValidateCatalog(cat); err != nil {
		t.Fatalf("quick preset catalog check: %v", err)
	}

	demo, ok := SettingsForPreset(PresetDemo)
	if !ok {
		t.Fatal("PresetDemo missing")
	}
	if demo.RoundCount != 12 || demo.RoundDurationSec != 45 ||
		!slices.Equal(demo.MissionPools, []string{mission.PoolIndoor, mission.PoolMotion}) {
		t.Fatalf("unexpected demo preset: %+v", demo)
	}
	if err := demo.ValidateCatalog(cat); err != nil {
		t.Fatalf("demo preset catalog check: %v", err)
	}

	// The values players can no longer change are the same in every preset.
	for id, s := range map[PresetID]Settings{PresetClassic: def, PresetQuick: quick, PresetDemo: demo} {
		if s.Preset != id {
			t.Errorf("%s: Preset = %q", id, s.Preset)
		}
		if !slices.Equal(s.PointsByRank, []int{100, 75, 50}) || s.FindPoints != 25 ||
			!s.EndRoundWhenAllFound || s.MaxDifficulty != 3 {
			t.Errorf("%s: unexpected fixed values: %+v", id, s)
		}
		if err := s.Validate(); err != nil {
			t.Errorf("%s: Validate() = %v", id, err)
		}
	}

	// "Movements" is only an objective type now.
	if _, ok := SettingsForPreset("motion"); ok {
		t.Fatal("the motion preset must no longer exist")
	}
}

func TestDemoModeOnlyAllowsItsTwelveObjectives(t *testing.T) {
	cat := loadTestCatalog(t)
	demo, _ := SettingsForPreset(PresetDemo)

	want := []string{
		"clock", "wallet", "phone", "book", "water_bottle", "keyboard", "watch", "backpack",
		"push_ups", "jumps", "six_seven", "jumping_jacks",
	}
	var got []string
	pools := make(map[string]int)
	for _, m := range cat.Filter(demo.MissionPools, demo.MaxDifficulty, demo.missionTargets()...) {
		got = append(got, m.TargetID)
		pools[m.Pool]++
	}
	slices.Sort(got)
	slices.Sort(want)
	if !slices.Equal(got, want) {
		t.Fatalf("demo objectives = %v, want %v", got, want)
	}
	if pools[mission.PoolIndoor] != 8 || pools[mission.PoolMotion] != 4 {
		t.Fatalf("demo objectives per pool = %v, want 8 indoor and 4 motion", pools)
	}

	for _, id := range []PresetID{PresetClassic, PresetQuick} {
		s, _ := SettingsForPreset(id)
		if targets := s.missionTargets(); targets != nil {
			t.Errorf("%s must not restrict objectives, got %v", id, targets)
		}
	}
}

func TestDemoModeSurvivesChangesUntilAnotherPreset(t *testing.T) {
	cat := loadTestCatalog(t)
	intP := func(v int) *int { return &v }
	boolP := func(v bool) *bool { return &v }
	strP := func(v string) *string { return &v }

	demo, err := ApplyPatch(DefaultSettings(), SettingsPatch{Preset: strP(" Demo ")}, 1, cat)
	if err != nil {
		t.Fatalf("demo preset patch failed: %v", err)
	}

	for name, patch := range map[string]SettingsPatch{
		"fewer rounds": {RoundCount: intP(4)},
		"objects only": {MissionPools: &[]string{mission.PoolIndoor}, RoundCount: intP(8)},
		"movements":    {MissionPools: &[]string{mission.PoolMotion}, RoundCount: intP(4)},
		// Outdoor objectives stay impossible even when the type is ticked.
		"every type":  {MissionPools: &[]string{mission.PoolOutdoor, mission.PoolIndoor, mission.PoolMotion}},
		"with repeat": {RoundCount: intP(20), AllowRepeatMissions: boolP(true)},
	} {
		next, err := ApplyPatch(demo, patch, 1, cat)
		if err != nil {
			t.Errorf("%s: %v", name, err)
			continue
		}
		if next.Preset != PresetDemo {
			t.Errorf("%s: Preset = %q, want demo", name, next.Preset)
		}
		for _, m := range cat.Filter(next.MissionPools, next.MaxDifficulty, next.missionTargets()...) {
			if !slices.Contains(demoTargets, m.TargetID) {
				t.Errorf("%s: %q is not a demo objective", name, m.TargetID)
			}
		}
	}

	for name, patch := range map[string]SettingsPatch{
		"13 rounds":                  {RoundCount: intP(13)},
		"12 rounds with 8 objects":   {MissionPools: &[]string{mission.PoolIndoor}},
		"no demo objective outdoors": {MissionPools: &[]string{mission.PoolOutdoor}, RoundCount: intP(1)},
	} {
		if _, err := ApplyPatch(demo, patch, 1, cat); !errors.Is(err, ErrNotEnoughMissions) {
			t.Errorf("%s: err = %v, want ErrNotEnoughMissions", name, err)
		}
	}

	classic, err := ApplyPatch(demo, SettingsPatch{Preset: strP("classic")}, 1, cat)
	if err != nil {
		t.Fatalf("classic preset patch failed: %v", err)
	}
	if classic.Preset != PresetClassic || classic.missionTargets() != nil || classic.RoundCount != 5 ||
		!slices.Equal(classic.MissionPools, []string{mission.PoolOutdoor}) {
		t.Fatalf("leaving demo mode left traces: %+v", classic)
	}
}

func TestFixedSettingsAreNotPatchable(t *testing.T) {
	for _, body := range []string{
		`{"pointsByRank": [10, 5]}`,
		`{"findPoints": 5}`,
		`{"endRoundWhenAllFound": false}`,
		`{"maxDifficulty": 1}`,
	} {
		var patch SettingsPatch
		dec := json.NewDecoder(bytes.NewReader([]byte(body)))
		dec.DisallowUnknownFields()
		if err := dec.Decode(&patch); err == nil {
			t.Errorf("%s must be refused as an unknown field", body)
		}
	}

	// They stay readable: apps still get the values in force.
	raw, err := json.Marshal(DefaultSettings())
	if err != nil {
		t.Fatalf("Marshal: %v", err)
	}
	for _, want := range []string{
		`"preset":"classic"`, `"pointsByRank":[100,75,50]`, `"findPoints":25`,
		`"endRoundWhenAllFound":true`, `"maxDifficulty":3`,
	} {
		if !bytes.Contains(raw, []byte(want)) {
			t.Errorf("settings JSON misses %s: %s", want, raw)
		}
	}
}

func TestApplyPatchBoundsAndAtomicity(t *testing.T) {
	cat := loadTestCatalog(t)
	base := DefaultSettings()

	intP := func(v int) *int { return &v }
	boolP := func(v bool) *bool { return &v }
	strP := func(v string) *string { return &v }
	modeP := func(v ScoringMode) *ScoringMode { return &v }

	badPatches := []struct {
		name  string
		patch SettingsPatch
		want  error
	}{
		{"unknownPreset", SettingsPatch{Preset: strP("unknown")}, ErrValidation},
		{"removedMotionPreset", SettingsPatch{Preset: strP("motion")}, ErrValidation},
		{"roundCountLow", SettingsPatch{RoundCount: intP(0)}, ErrValidation},
		{"roundCountHigh", SettingsPatch{RoundCount: intP(21)}, ErrValidation},
		{"roundDurationLow", SettingsPatch{RoundDurationSec: intP(14)}, ErrValidation},
		{"roundDurationHigh", SettingsPatch{RoundDurationSec: intP(901)}, ErrValidation},
		{"intermissionLow", SettingsPatch{IntermissionSec: intP(2)}, ErrValidation},
		{"intermissionHigh", SettingsPatch{IntermissionSec: intP(61)}, ErrValidation},
		{"countdownLow", SettingsPatch{CountdownSec: intP(-1)}, ErrValidation},
		{"countdownHigh", SettingsPatch{CountdownSec: intP(11)}, ErrValidation},
		{"minPlayersLow", SettingsPatch{MinPlayers: intP(0)}, ErrValidation},
		{"maxPlayersHigh", SettingsPatch{MaxPlayers: intP(51)}, ErrValidation},
		{"minGreaterThanMax", SettingsPatch{MinPlayers: intP(8), MaxPlayers: intP(5)}, ErrValidation},
		{"maxBelowActive", SettingsPatch{MaxPlayers: intP(2)}, ErrValidation},
		{"badScoringMode", SettingsPatch{ScoringMode: modeP("invalid")}, ErrValidation},
		{"pointsEmpty", SettingsPatch{PointsByRank: &[]int{}}, ErrValidation},
		{"pointsTooMany", SettingsPatch{PointsByRank: &[]int{100, 90, 80, 70, 60, 50}}, ErrValidation},
		{"pointsOutOfRange", SettingsPatch{PointsByRank: &[]int{1001}}, ErrValidation},
		{"pointsIncreasing", SettingsPatch{PointsByRank: &[]int{50, 100}}, ErrValidation},
		{"findPointsNegative", SettingsPatch{FindPoints: intP(-1)}, ErrValidation},
		{"removedScoringMode", SettingsPatch{ScoringMode: modeP("first_only")}, ErrValidation},
		{"poolsEmpty", SettingsPatch{MissionPools: &[]string{}}, ErrValidation},
		{"poolsDuplicate", SettingsPatch{MissionPools: &[]string{"indoor", "indoor"}}, ErrValidation},
		{"poolsInvalid", SettingsPatch{MissionPools: &[]string{"space"}}, ErrValidation},
		{"poolsTooMany", SettingsPatch{MissionPools: &[]string{"outdoor", "indoor", "motion", "extra"}}, ErrValidation},
		{"difficultyHigh", SettingsPatch{MaxDifficulty: intP(4)}, ErrValidation},
		{
			"notEnoughMissions",
			SettingsPatch{MissionPools: &[]string{"outdoor"}, MaxDifficulty: intP(1), RoundCount: intP(5), AllowRepeatMissions: boolP(false)},
			ErrNotEnoughMissions,
		},
		{
			"notEnoughMissionsMotion",
			SettingsPatch{MissionPools: &[]string{mission.PoolMotion}, RoundCount: intP(5), AllowRepeatMissions: boolP(false)},
			ErrNotEnoughMissions,
		},
	}

	for _, tc := range badPatches {
		t.Run(tc.name, func(t *testing.T) {
			_, err := ApplyPatch(base, tc.patch, 3, cat)
			if !errors.Is(err, tc.want) {
				t.Fatalf("ApplyPatch(%s) err = %v, want %v", tc.name, err, tc.want)
			}
			// Verify base was not mutated
			if base.RoundCount != 5 || len(base.PointsByRank) != 3 || base.PointsByRank[0] != 100 {
				t.Fatalf("base settings mutated after failed patch: %+v", base)
			}
		})
	}

	// Non-increasing equal points [100, 100, 50] is allowed.
	next, err := ApplyPatch(base, SettingsPatch{
		PointsByRank: &[]int{100, 100, 50},
	}, 3, cat)
	if err != nil {
		t.Fatalf("valid non-increasing PointsByRank failed: %v", err)
	}
	if len(next.PointsByRank) != 3 || next.PointsByRank[1] != 100 {
		t.Fatalf("unexpected PointsByRank: %v", next.PointsByRank)
	}

	// allowRepeatMissions = true makes outdoor diff=1 roundCount=5 valid (2 eligible >= 1).
	next, err = ApplyPatch(base, SettingsPatch{
		MissionPools:        &[]string{"outdoor"},
		MaxDifficulty:       intP(1),
		RoundCount:          intP(5),
		AllowRepeatMissions: boolP(true),
	}, 3, cat)
	if err != nil {
		t.Fatalf("repeat missions valid patch failed: %v", err)
	}
	if !next.AllowRepeatMissions || next.MaxDifficulty != 1 {
		t.Fatalf("unexpected patched settings: %+v", next)
	}

	// Preset + override in same patch
	next, err = ApplyPatch(base, SettingsPatch{
		Preset:     strP("quick"),
		RoundCount: intP(4),
	}, 1, cat)
	if err != nil {
		t.Fatalf("preset+override patch failed: %v", err)
	}
	if next.RoundCount != 4 || next.RoundDurationSec != 60 || next.IntermissionSec != 5 {
		t.Fatalf("unexpected preset+override result: %+v", next)
	}

	// Movements alone, then all 3 missionPools combined
	next, err = ApplyPatch(base, SettingsPatch{
		MissionPools: &[]string{mission.PoolMotion},
		RoundCount:   intP(4),
	}, 1, cat)
	if err != nil {
		t.Fatalf("motion pool patch failed: %v", err)
	}
	if !slices.Equal(next.MissionPools, []string{mission.PoolMotion}) || next.Preset != PresetClassic {
		t.Fatalf("unexpected motion pool result: %+v", next)
	}

	next, err = ApplyPatch(base, SettingsPatch{
		MissionPools: &[]string{mission.PoolOutdoor, mission.PoolIndoor, " Motion "},
	}, 1, cat)
	if err != nil {
		t.Fatalf("3-pool patch failed: %v", err)
	}
	if len(next.MissionPools) != 3 || next.MissionPools[2] != mission.PoolMotion {
		t.Fatalf("unexpected 3-pool MissionPools: %v", next.MissionPools)
	}
}

func TestSettingsSchemaFunc(t *testing.T) {
	schema := SettingsSchemaFunc()
	if schema.Version != 1 {
		t.Fatalf("schema.Version = %d, want 1", schema.Version)
	}

	var presetIDs []PresetID
	for _, p := range schema.Presets {
		presetIDs = append(presetIDs, p.ID)
		if p.Settings.Preset != p.ID {
			t.Errorf("preset %q resolves to settings of %q", p.ID, p.Settings.Preset)
		}
	}
	if !slices.Equal(presetIDs, []PresetID{PresetClassic, PresetQuick, PresetDemo}) {
		t.Fatalf("presets = %v, want classic, quick, demo", presetIDs)
	}

	var keys []string
	byKey := make(map[string]SettingDef, len(schema.Settings))
	for _, s := range schema.Settings {
		keys = append(keys, s.Key)
		byKey[s.Key] = s
	}
	// Scoring, end of round and difficulty are fixed: nothing to edit.
	wantKeys := []string{
		"roundCount", "roundDurationSec", "intermissionSec", "countdownSec",
		"minPlayers", "maxPlayers", "allowLateJoin", "missionPools", "allowRepeatMissions",
	}
	if !slices.Equal(keys, wantKeys) {
		t.Fatalf("schema keys = %v, want %v", keys, wantKeys)
	}
	if byKey["intermissionSec"].Default != 5 {
		t.Fatalf("intermissionSec default = %v, want 5", byKey["intermissionSec"].Default)
	}
	if byKey["missionPools"].MinItems == nil || *byKey["missionPools"].MinItems != 1 ||
		byKey["missionPools"].MaxItems == nil || *byKey["missionPools"].MaxItems != 3 {
		t.Fatalf("unexpected missionPools item bounds: %+v", byKey["missionPools"])
	}
	if opts := byKey["missionPools"].Options; len(opts) != 3 ||
		opts[0].Value != mission.PoolOutdoor || opts[1].Value != mission.PoolIndoor || opts[2].Value != mission.PoolMotion {
		t.Fatalf("unexpected missionPools options: %+v", opts)
	}
}
