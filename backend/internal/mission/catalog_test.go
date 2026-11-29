package mission_test

import (
	"os"
	"path/filepath"
	"regexp"
	"testing"

	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

func TestLoadEmbeddedCatalog(t *testing.T) {
	t.Parallel()

	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("Load(\"\") error = %v", err)
	}

	all := cat.All()
	if len(all) != 37 {
		t.Fatalf("len(All()) = %d, want 37", len(all))
	}

	idRe := regexp.MustCompile(`^m_[A-Z0-9]{8}$`)
	poolDiffCounts := make(map[string]map[int]int)
	ids := make(map[string]bool, len(all))
	targets := make(map[string]bool, len(all))

	for _, m := range all {
		if !idRe.MatchString(m.ID) {
			t.Errorf("mission ID %q does not match ^m_[A-Z0-9]{8}$", m.ID)
		}
		if ids[m.ID] {
			t.Errorf("duplicate mission ID %q", m.ID)
		}
		ids[m.ID] = true

		if targets[m.TargetID] {
			t.Errorf("duplicate targetId %q", m.TargetID)
		}
		targets[m.TargetID] = true

		if m.Label.FR == "" || m.Label.EN == "" {
			t.Errorf("mission %q missing localized label: %+v", m.ID, m.Label)
		}
		if m.Hint.FR == "" || m.Hint.EN == "" {
			t.Errorf("mission %q missing localized hint: %+v", m.ID, m.Hint)
		}
		if m.MinConfidence <= 0 || m.MinConfidence > 1 {
			t.Errorf("mission %q invalid minConfidence %v", m.ID, m.MinConfidence)
		}

		if poolDiffCounts[m.Pool] == nil {
			poolDiffCounts[m.Pool] = make(map[int]int)
		}
		poolDiffCounts[m.Pool][m.Difficulty]++

		gotByID, ok := cat.ByID(m.ID)
		if !ok || gotByID.TargetID != m.TargetID {
			t.Errorf("ByID(%q) = (%+v, %v)", m.ID, gotByID, ok)
		}
	}

	wantOutdoor := map[int]int{1: 2, 2: 5, 3: 2}
	for diff, want := range wantOutdoor {
		if got := poolDiffCounts[mission.PoolOutdoor][diff]; got != want {
			t.Errorf("outdoor difficulty %d count = %d, want %d", diff, got, want)
		}
	}
	wantIndoor := map[int]int{1: 13, 2: 8, 3: 3}
	for diff, want := range wantIndoor {
		if got := poolDiffCounts[mission.PoolIndoor][diff]; got != want {
			t.Errorf("indoor difficulty %d count = %d, want %d", diff, got, want)
		}
	}
	wantMotion := map[int]int{1: 2, 2: 1, 3: 1}
	for diff, want := range wantMotion {
		if got := poolDiffCounts[mission.PoolMotion][diff]; got != want {
			t.Errorf("motion difficulty %d count = %d, want %d", diff, got, want)
		}
	}

	expectedTargets := []string{
		// outdoor (9)
		"bicycle", "car", "stop_sign", "traffic_light", "bench", "bus", "dog", "fire_hydrant", "parking_meter",
		// indoor (24) : la banque d'objets vérifiés du module object_recognition
		"cup", "phone", "laptop", "keyboard", "book", "backpack", "pen",
		"remote", "tv", "chair", "shoe", "sock", "water_bottle",
		"wallet", "fork", "spoon", "sunglasses", "watch", "umbrella", "toilet_paper", "game_controller",
		"scissors", "clock", "hammer",
		// motion (4)
		"six_seven", "jumping_jacks", "jumps", "push_ups",
	}
	if len(expectedTargets) != len(all) {
		t.Fatalf("len(expectedTargets) = %d, want %d", len(expectedTargets), len(all))
	}
	for _, target := range expectedTargets {
		if !targets[target] {
			t.Errorf("missing expected targetId %q", target)
		}
	}
}

func TestLoadOverridePath(t *testing.T) {
	t.Parallel()

	dir := t.TempDir()
	path := filepath.Join(dir, "custom_catalog.json")
	payload := `{
		"missions": [
			{
				"id": "m_TEST1234",
				"targetId": "banana",
				"pool": "indoor",
				"difficulty": 1,
				"label": {"fr": "Banane", "en": "Banana"},
				"hint": {"fr": "Un fruit jaune.", "en": "A yellow fruit."},
				"modelClass": "banana",
				"minConfidence": 0.6
			}
		]
	}`
	if err := os.WriteFile(path, []byte(payload), 0o600); err != nil {
		t.Fatalf("WriteFile error = %v", err)
	}

	cat, err := mission.Load(path)
	if err != nil {
		t.Fatalf("Load(overridePath) error = %v", err)
	}
	all := cat.All()
	if len(all) != 1 || all[0].ID != "m_TEST1234" || all[0].ModelClass != "banana" {
		t.Fatalf("unexpected override catalog: %+v", all)
	}

	// Also verify bare array override format.
	arrayPath := filepath.Join(dir, "array_catalog.json")
	arrayPayload := `[{
		"id": "m_ARRAY123",
		"targetId": "apple",
		"pool": "outdoor",
		"difficulty": 2,
		"label": {"fr": "Pomme", "en": "Apple"},
		"hint": {"fr": "Un fruit rouge.", "en": "A red fruit."},
		"modelClass": "apple",
		"minConfidence": 0.5
	}]`
	if err := os.WriteFile(arrayPath, []byte(arrayPayload), 0o600); err != nil {
		t.Fatalf("WriteFile array error = %v", err)
	}
	catArr, err := mission.Load(arrayPath)
	if err != nil {
		t.Fatalf("Load(arrayPath) error = %v", err)
	}
	if len(catArr.All()) != 1 || catArr.All()[0].TargetID != "apple" {
		t.Fatalf("unexpected array override catalog: %+v", catArr.All())
	}

	if _, err := mission.Load(filepath.Join(dir, "missing.json")); err == nil {
		t.Fatal("expected error loading missing override file")
	}
}

func TestLoadValidationErrors(t *testing.T) {
	t.Parallel()

	base := `{
		"id": "m_AAAA1111",
		"targetId": "cup",
		"pool": "indoor",
		"difficulty": 1,
		"label": {"fr": "Tasse", "en": "Cup"},
		"hint": {"fr": "Une tasse.", "en": "A cup."},
		"modelClass": "cup",
		"minConfidence": 0.55
	}`

	cases := []struct {
		name string
		json string
	}{
		{"empty_missions", `{"missions": []}`},
		{"empty_file", `   `},
		{"unknown_field", `{"missions": [{"id":"m_AAAA1111","targetId":"cup","pool":"indoor","difficulty":1,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":"cup","minConfidence":0.5,"extra":1}]}`},
		{"trailing_json", `{"missions": [` + base + `]} {}`},
		{"duplicate_id", `{"missions": [` + base + `, {"id":"m_AAAA1111","targetId":"book","pool":"indoor","difficulty":1,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":"book","minConfidence":0.5}]}`},
		{"duplicate_target_id", `{"missions": [` + base + `, {"id":"m_BBBB2222","targetId":"cup","pool":"indoor","difficulty":1,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":"cup","minConfidence":0.5}]}`},
		{"invalid_id", `{"missions": [{"id":"bad_id","targetId":"cup","pool":"indoor","difficulty":1,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":"cup","minConfidence":0.5}]}`},
		{"invalid_pool", `{"missions": [{"id":"m_AAAA1111","targetId":"cup","pool":"space","difficulty":1,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":"cup","minConfidence":0.5}]}`},
		{"difficulty_zero", `{"missions": [{"id":"m_AAAA1111","targetId":"cup","pool":"indoor","difficulty":0,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":"cup","minConfidence":0.5}]}`},
		{"difficulty_four", `{"missions": [{"id":"m_AAAA1111","targetId":"cup","pool":"indoor","difficulty":4,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":"cup","minConfidence":0.5}]}`},
		{"empty_label_fr", `{"missions": [{"id":"m_AAAA1111","targetId":"cup","pool":"indoor","difficulty":1,"label":{"fr":" ","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":"cup","minConfidence":0.5}]}`},
		{"empty_hint_en", `{"missions": [{"id":"m_AAAA1111","targetId":"cup","pool":"indoor","difficulty":1,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":""},"modelClass":"cup","minConfidence":0.5}]}`},
		{"empty_model_class", `{"missions": [{"id":"m_AAAA1111","targetId":"cup","pool":"indoor","difficulty":1,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":" ","minConfidence":0.5}]}`},
		{"empty_accepted_class", `{"missions": [{"id":"m_AAAA1111","targetId":"cup","pool":"indoor","difficulty":1,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":"cup","acceptedClasses":[""],"minConfidence":0.5}]}`},
		{"confidence_zero", `{"missions": [{"id":"m_AAAA1111","targetId":"cup","pool":"indoor","difficulty":1,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":"cup","minConfidence":0}]}`},
		{"confidence_over_one", `{"missions": [{"id":"m_AAAA1111","targetId":"cup","pool":"indoor","difficulty":1,"label":{"fr":"a","en":"b"},"hint":{"fr":"c","en":"d"},"modelClass":"cup","minConfidence":1.01}]}`},
	}

	dir := t.TempDir()
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			t.Parallel()
			p := filepath.Join(dir, tc.name+".json")
			if err := os.WriteFile(p, []byte(tc.json), 0o600); err != nil {
				t.Fatalf("WriteFile: %v", err)
			}
			if _, err := mission.Load(p); err == nil {
				t.Fatalf("Load(%s) expected error, got nil", tc.name)
			}
		})
	}
}

func TestFilterCountEligibleAndDefensiveCopies(t *testing.T) {
	t.Parallel()

	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("Load error = %v", err)
	}

	if got := cat.CountEligible([]string{mission.PoolOutdoor}, 3); got != 9 {
		t.Errorf("classic outdoor diff<=3 count = %d, want 9", got)
	}
	if got := cat.CountEligible([]string{mission.PoolIndoor}, 1); got != 13 {
		t.Errorf("indoor diff<=1 count = %d, want 13", got)
	}
	if got := cat.CountEligible([]string{mission.PoolOutdoor}, 1); got != 2 {
		t.Errorf("outdoor diff<=1 count = %d, want 2", got)
	}
	if got := cat.CountEligible([]string{mission.PoolMotion}, 3); got != 4 {
		t.Errorf("motion diff<=3 count = %d, want 4", got)
	}
	if got := cat.CountEligible([]string{mission.PoolMotion}, 1); got != 2 {
		t.Errorf("motion diff<=1 count = %d, want 2", got)
	}
	if got := cat.CountEligible([]string{mission.PoolOutdoor, mission.PoolIndoor}, 3); got != 33 {
		t.Errorf("outdoor+indoor count = %d, want 33", got)
	}
	if got := cat.CountEligible([]string{mission.PoolOutdoor, mission.PoolIndoor, mission.PoolMotion}, 3); got != 37 {
		t.Errorf("all pools count = %d, want 37", got)
	}
	if got := cat.CountEligible([]string{}, 3); got != 0 {
		t.Errorf("empty pools count = %d, want 0", got)
	}

	filtered := cat.Filter([]string{"  INDOOR "}, 1)
	if len(filtered) != 13 {
		t.Fatalf("Filter(indoor, 1) len = %d, want 13", len(filtered))
	}
	motionFiltered := cat.Filter([]string{"  MOTION "}, 3)
	if len(motionFiltered) != 4 {
		t.Fatalf("Filter(motion, 3) len = %d, want 4", len(motionFiltered))
	}

	// onlyTargets narrows the selection but never widens pools or difficulty.
	only := []string{"cup", "jumps", "car", "clock", "unknown"}
	all := []string{mission.PoolIndoor, mission.PoolMotion}
	var picked []string
	for _, m := range cat.Filter(all, 3, only...) {
		picked = append(picked, m.TargetID)
	}
	if len(picked) != 3 || picked[0] != "cup" || picked[1] != "clock" || picked[2] != "jumps" {
		t.Errorf("Filter(onlyTargets) = %v, want [cup clock jumps]", picked)
	}
	if got := cat.CountEligible(all, 3, only...); got != 3 {
		t.Errorf("CountEligible(onlyTargets) = %d, want 3", got)
	}
	if got := cat.CountEligible(all, 1, only...); got != 1 {
		t.Errorf("CountEligible(onlyTargets, diff<=1) = %d, want 1", got)
	}
	if got := cat.CountEligible([]string{mission.PoolOutdoor}, 3, "cup"); got != 0 {
		t.Errorf("CountEligible(onlyTargets out of pool) = %d, want 0", got)
	}

	// Mutating returned slice or AcceptedClasses must not affect catalog.
	filtered[0].ModelClass = "mutated"
	if len(filtered[0].AcceptedClasses) > 0 {
		filtered[0].AcceptedClasses[0] = "mutated"
	}
	fresh, ok := cat.ByID(filtered[0].ID)
	if !ok {
		t.Fatal("ByID failed")
	}
	if fresh.ModelClass == "mutated" {
		t.Fatal("Filter leaked mutable reference to ModelClass")
	}
	if len(fresh.AcceptedClasses) > 0 && fresh.AcceptedClasses[0] == "mutated" {
		t.Fatal("Filter leaked mutable AcceptedClasses slice")
	}
}

func TestNormalizeAndMatchesClass(t *testing.T) {
	t.Parallel()

	if got := mission.NormalizeClass("  Cell Phone \t"); got != "cell phone" {
		t.Fatalf("NormalizeClass got %q, want %q", got, "cell phone")
	}

	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("Load error = %v", err)
	}

	cup, ok := cat.ByID("m_K7P3R5T1")
	if !ok {
		t.Fatal("cup mission not found")
	}
	if !cup.MatchesClass("CUP") || !cup.MatchesClass("  MUG  ") {
		t.Fatal("cup should match CUP and MUG")
	}
	if cup.MatchesClass("") || cup.MatchesClass("   ") || cup.MatchesClass("bottle") {
		t.Fatal("cup matched invalid/unrelated class")
	}

	stopSign, ok := cat.ByID("m_S9T5V2W3")
	if !ok {
		t.Fatal("stop sign mission not found")
	}
	if !stopSign.MatchesClass("Stop_Sign") || !stopSign.MatchesClass(" stop sign ") {
		t.Fatal("stop sign should match Stop_Sign and stop sign")
	}

	sixSeven, ok := cat.ByID("m_M67A1B2C")
	if !ok {
		t.Fatal("six_seven mission not found")
	}
	if !sixSeven.MatchesClass(" SIX_SEVEN ") || sixSeven.MatchesClass("jumps") {
		t.Fatal("six_seven should match SIX_SEVEN and reject jumps")
	}
}
