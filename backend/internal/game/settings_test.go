package game

import (
	"errors"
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
	if demo.RoundCount != 3 || demo.RoundDurationSec != 45 || demo.MaxDifficulty != 1 ||
		len(demo.MissionPools) != 1 || demo.MissionPools[0] != mission.PoolIndoor {
		t.Fatalf("unexpected demo preset: %+v", demo)
	}
	if err := demo.ValidateCatalog(cat); err != nil {
		t.Fatalf("demo preset catalog check: %v", err)
	}

	motion, ok := SettingsForPreset(PresetMotion)
	if !ok {
		t.Fatal("PresetMotion missing")
	}
	if motion.RoundCount != 4 || motion.RoundDurationSec != 60 || motion.IntermissionSec != 5 ||
		motion.MaxDifficulty != 3 || len(motion.MissionPools) != 1 || motion.MissionPools[0] != mission.PoolMotion {
		t.Fatalf("unexpected motion preset: %+v", motion)
	}
	if err := motion.ValidateCatalog(cat); err != nil {
		t.Fatalf("motion preset catalog check: %v", err)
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
			SettingsPatch{Preset: strP("motion"), RoundCount: intP(5), AllowRepeatMissions: boolP(false)},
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

	// Motion preset + all 3 missionPools combined
	next, err = ApplyPatch(base, SettingsPatch{
		Preset: strP("motion"),
	}, 1, cat)
	if err != nil {
		t.Fatalf("motion preset patch failed: %v", err)
	}
	if next.RoundCount != 4 || next.RoundDurationSec != 60 || next.IntermissionSec != 5 ||
		next.MaxDifficulty != 3 || len(next.MissionPools) != 1 || next.MissionPools[0] != mission.PoolMotion {
		t.Fatalf("unexpected motion preset result: %+v", next)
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
	if len(schema.Settings) != 13 {
		t.Fatalf("len(schema.Settings) = %d, want 13", len(schema.Settings))
	}
	if len(schema.Presets) != 4 {
		t.Fatalf("len(schema.Presets) = %d, want 4", len(schema.Presets))
	}
	presetsByID := make(map[PresetID]PresetDef, len(schema.Presets))
	for _, p := range schema.Presets {
		presetsByID[p.ID] = p
	}
	for _, wantID := range []PresetID{PresetClassic, PresetQuick, PresetDemo, PresetMotion} {
		if _, ok := presetsByID[wantID]; !ok {
			t.Fatalf("missing preset %q in schema.Presets", wantID)
		}
	}
	if got := presetsByID[PresetMotion].Settings; got.RoundCount != 4 || len(got.MissionPools) != 1 || got.MissionPools[0] != mission.PoolMotion {
		t.Fatalf("unexpected PresetMotion schema settings: %+v", got)
	}

	byKey := make(map[string]SettingDef, len(schema.Settings))
	for _, s := range schema.Settings {
		byKey[s.Key] = s
	}

	if len(byKey["pointsByRank"].VisibleWhen) != 0 || len(byKey["findPoints"].VisibleWhen) != 0 {
		t.Fatalf("points settings must always be visible: %+v / %+v", byKey["pointsByRank"], byKey["findPoints"])
	}
	for _, removed := range []string{"scoringMode", "maxPoints"} {
		if _, ok := byKey[removed]; ok {
			t.Fatalf("schema must not expose %q any more", removed)
		}
	}
	if byKey["intermissionSec"].Default != 5 {
		t.Fatalf("intermissionSec default = %v, want 5", byKey["intermissionSec"].Default)
	}
	if byKey["pointsByRank"].MinItems == nil || *byKey["pointsByRank"].MinItems != 1 ||
		byKey["pointsByRank"].MaxItems == nil || *byKey["pointsByRank"].MaxItems != 5 {
		t.Fatalf("unexpected pointsByRank item bounds: %+v", byKey["pointsByRank"])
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
