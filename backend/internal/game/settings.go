package game

import (
	"slices"
	"strings"

	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

// ScoringMode determines how points are awarded for mission completions.
type ScoringMode string

const (
	ScoringRanked    ScoringMode = "ranked"
	ScoringFirstOnly ScoringMode = "first_only"
	ScoringTimeBased ScoringMode = "time_based"
)

// PresetID identifies a built-in settings preset.
type PresetID string

const (
	PresetClassic PresetID = "classic"
	PresetQuick   PresetID = "quick"
	PresetDemo    PresetID = "demo"
	PresetMotion  PresetID = "motion"
)

const (
	minRoundCount       = 1
	maxRoundCount       = 20
	minRoundDurationSec = 15
	maxRoundDurationSec = 900
	minIntermissionSec  = 3
	maxIntermissionSec  = 60
	minCountdownSec     = 0
	maxCountdownSec     = 10
	minPlayersLimit     = 1
	maxPlayersLimit     = 50
	minPointsByRankLen  = 1
	maxPointsByRankLen  = 5
	minRankPoints       = 0
	maxRankPoints       = 1000
	minFindPoints       = 0
	maxFindPoints       = 1000
	minMaxPoints        = 10
	maxMaxPoints        = 1000
	minDifficulty       = 1
	maxDifficultyLimit  = 3
)

// Settings configures all 15 gameplay parameters of a session.
type Settings struct {
	RoundCount           int         `json:"roundCount"`
	RoundDurationSec     int         `json:"roundDurationSec"`
	IntermissionSec      int         `json:"intermissionSec"`
	CountdownSec         int         `json:"countdownSec"`
	MinPlayers           int         `json:"minPlayers"`
	MaxPlayers           int         `json:"maxPlayers"`
	AllowLateJoin        bool        `json:"allowLateJoin"`
	ScoringMode          ScoringMode `json:"scoringMode"`
	PointsByRank         []int       `json:"pointsByRank"`
	FindPoints           int         `json:"findPoints"`
	MaxPoints            int         `json:"maxPoints"`
	EndRoundWhenAllFound bool        `json:"endRoundWhenAllFound"`
	MissionPools         []string    `json:"missionPools"`
	MaxDifficulty        int         `json:"maxDifficulty"`
	AllowRepeatMissions  bool        `json:"allowRepeatMissions"`
}

// DefaultSettings returns the classic preset defaults.
func DefaultSettings() Settings {
	return Settings{
		RoundCount:           5,
		RoundDurationSec:     120,
		IntermissionSec:      10,
		CountdownSec:         3,
		MinPlayers:           1,
		MaxPlayers:           12,
		AllowLateJoin:        true,
		ScoringMode:          ScoringRanked,
		PointsByRank:         []int{100, 75, 50},
		FindPoints:           25,
		MaxPoints:            100,
		EndRoundWhenAllFound: true,
		MissionPools:         []string{mission.PoolOutdoor},
		MaxDifficulty:        3,
		AllowRepeatMissions:  false,
	}
}

// SettingsForPreset returns the resolved Settings for a named preset.
func SettingsForPreset(id PresetID) (Settings, bool) {
	switch id {
	case PresetClassic:
		return DefaultSettings(), true
	case PresetQuick:
		s := DefaultSettings()
		s.RoundCount = 3
		s.RoundDurationSec = 60
		s.IntermissionSec = 5
		return s, true
	case PresetDemo:
		s := DefaultSettings()
		s.MissionPools = []string{mission.PoolIndoor}
		s.RoundCount = 3
		s.RoundDurationSec = 45
		s.MaxDifficulty = 1
		return s, true
	case PresetMotion:
		s := DefaultSettings()
		s.MissionPools = []string{mission.PoolMotion}
		s.RoundCount = 4
		s.RoundDurationSec = 60
		s.IntermissionSec = 5
		s.MaxDifficulty = 3
		return s, true
	default:
		return Settings{}, false
	}
}

// Clone returns a deep copy of Settings so slice fields cannot alias.
func (s Settings) Clone() Settings {
	cp := s
	if s.PointsByRank != nil {
		cp.PointsByRank = make([]int, len(s.PointsByRank))
		copy(cp.PointsByRank, s.PointsByRank)
	}
	if s.MissionPools != nil {
		cp.MissionPools = make([]string, len(s.MissionPools))
		copy(cp.MissionPools, s.MissionPools)
	}
	return cp
}

// Validate verifies all single-field bounds and structural cross-field constraints.
func (s Settings) Validate() error {
	if s.RoundCount < minRoundCount || s.RoundCount > maxRoundCount {
		return validationErr("roundCount", "roundCount must be between 1 and 20")
	}
	if s.RoundDurationSec < minRoundDurationSec || s.RoundDurationSec > maxRoundDurationSec {
		return validationErr("roundDurationSec", "roundDurationSec must be between 15 and 900")
	}
	if s.IntermissionSec < minIntermissionSec || s.IntermissionSec > maxIntermissionSec {
		return validationErr("intermissionSec", "intermissionSec must be between 3 and 60")
	}
	if s.CountdownSec < minCountdownSec || s.CountdownSec > maxCountdownSec {
		return validationErr("countdownSec", "countdownSec must be between 0 and 10")
	}
	if s.MinPlayers < minPlayersLimit || s.MinPlayers > maxPlayersLimit {
		return validationErr("minPlayers", "minPlayers must be between 1 and 50")
	}
	if s.MaxPlayers < minPlayersLimit || s.MaxPlayers > maxPlayersLimit {
		return validationErr("maxPlayers", "maxPlayers must be between 1 and 50")
	}
	if s.MinPlayers > s.MaxPlayers {
		return validationErr("minPlayers", "minPlayers must not exceed maxPlayers")
	}
	switch s.ScoringMode {
	case ScoringRanked, ScoringFirstOnly, ScoringTimeBased:
	default:
		return validationErr("scoringMode", "scoringMode must be ranked, first_only, or time_based")
	}
	if len(s.PointsByRank) < minPointsByRankLen || len(s.PointsByRank) > maxPointsByRankLen {
		return validationErr("pointsByRank", "pointsByRank must contain between 1 and 5 entries")
	}
	for i, pts := range s.PointsByRank {
		if pts < minRankPoints || pts > maxRankPoints {
			return validationErr("pointsByRank", "pointsByRank entries must be between 0 and 1000")
		}
		if i > 0 && pts > s.PointsByRank[i-1] {
			return validationErr("pointsByRank", "pointsByRank must be non-increasing")
		}
	}
	if s.FindPoints < minFindPoints || s.FindPoints > maxFindPoints {
		return validationErr("findPoints", "findPoints must be between 0 and 1000")
	}
	if s.MaxPoints < minMaxPoints || s.MaxPoints > maxMaxPoints {
		return validationErr("maxPoints", "maxPoints must be between 10 and 1000")
	}
	if len(s.MissionPools) < 1 || len(s.MissionPools) > 3 {
		return validationErr("missionPools", "missionPools must contain between 1 and 3 pools")
	}
	seenPools := make(map[string]struct{}, len(s.MissionPools))
	for _, pool := range s.MissionPools {
		if pool != mission.PoolOutdoor && pool != mission.PoolIndoor && pool != mission.PoolMotion {
			return validationErr("missionPools", "missionPools entries must be outdoor, indoor, or motion")
		}
		if _, dup := seenPools[pool]; dup {
			return validationErr("missionPools", "missionPools must not contain duplicates")
		}
		seenPools[pool] = struct{}{}
	}
	if s.MaxDifficulty < minDifficulty || s.MaxDifficulty > maxDifficultyLimit {
		return validationErr("maxDifficulty", "maxDifficulty must be between 1 and 3")
	}
	return nil
}

// ValidateCatalog verifies that cat has enough eligible missions for s.
func (s Settings) ValidateCatalog(cat *mission.Catalog) error {
	if cat == nil {
		return ErrNotEnoughMissions
	}
	eligible := cat.CountEligible(s.MissionPools, s.MaxDifficulty)
	if eligible == 0 {
		return ErrNotEnoughMissions
	}
	if !s.AllowRepeatMissions && eligible < s.RoundCount {
		return ErrNotEnoughMissions
	}
	return nil
}

// SettingsPatch carries optional partial updates to Settings.
type SettingsPatch struct {
	Preset               *string      `json:"preset,omitempty"`
	RoundCount           *int         `json:"roundCount,omitempty"`
	RoundDurationSec     *int         `json:"roundDurationSec,omitempty"`
	IntermissionSec      *int         `json:"intermissionSec,omitempty"`
	CountdownSec         *int         `json:"countdownSec,omitempty"`
	MinPlayers           *int         `json:"minPlayers,omitempty"`
	MaxPlayers           *int         `json:"maxPlayers,omitempty"`
	AllowLateJoin        *bool        `json:"allowLateJoin,omitempty"`
	ScoringMode          *ScoringMode `json:"scoringMode,omitempty"`
	PointsByRank         *[]int       `json:"pointsByRank,omitempty"`
	FindPoints           *int         `json:"findPoints,omitempty"`
	MaxPoints            *int         `json:"maxPoints,omitempty"`
	EndRoundWhenAllFound *bool        `json:"endRoundWhenAllFound,omitempty"`
	MissionPools         *[]string    `json:"missionPools,omitempty"`
	MaxDifficulty        *int         `json:"maxDifficulty,omitempty"`
	AllowRepeatMissions  *bool        `json:"allowRepeatMissions,omitempty"`
}

// ApplyPatch applies patch atomically onto a copy of current and validates all rules.
// If any check fails, current is untouched and an error is returned.
func ApplyPatch(current Settings, patch SettingsPatch, activePlayers int, cat *mission.Catalog) (Settings, error) {
	next := current.Clone()

	if patch.Preset != nil {
		presetID := PresetID(strings.ToLower(strings.TrimSpace(*patch.Preset)))
		presetSettings, ok := SettingsForPreset(presetID)
		if !ok {
			return Settings{}, validationErr("preset", "unknown preset")
		}
		next = presetSettings
	}
	if patch.RoundCount != nil {
		next.RoundCount = *patch.RoundCount
	}
	if patch.RoundDurationSec != nil {
		next.RoundDurationSec = *patch.RoundDurationSec
	}
	if patch.IntermissionSec != nil {
		next.IntermissionSec = *patch.IntermissionSec
	}
	if patch.CountdownSec != nil {
		next.CountdownSec = *patch.CountdownSec
	}
	if patch.MinPlayers != nil {
		next.MinPlayers = *patch.MinPlayers
	}
	if patch.MaxPlayers != nil {
		next.MaxPlayers = *patch.MaxPlayers
	}
	if patch.AllowLateJoin != nil {
		next.AllowLateJoin = *patch.AllowLateJoin
	}
	if patch.ScoringMode != nil {
		next.ScoringMode = ScoringMode(strings.ToLower(strings.TrimSpace(string(*patch.ScoringMode))))
	}
	if patch.PointsByRank != nil {
		cp := make([]int, len(*patch.PointsByRank))
		copy(cp, *patch.PointsByRank)
		next.PointsByRank = cp
	}
	if patch.FindPoints != nil {
		next.FindPoints = *patch.FindPoints
	}
	if patch.MaxPoints != nil {
		next.MaxPoints = *patch.MaxPoints
	}
	if patch.EndRoundWhenAllFound != nil {
		next.EndRoundWhenAllFound = *patch.EndRoundWhenAllFound
	}
	if patch.MissionPools != nil {
		cp := make([]string, len(*patch.MissionPools))
		for i, p := range *patch.MissionPools {
			cp[i] = strings.ToLower(strings.TrimSpace(p))
		}
		next.MissionPools = cp
	}
	if patch.MaxDifficulty != nil {
		next.MaxDifficulty = *patch.MaxDifficulty
	}
	if patch.AllowRepeatMissions != nil {
		next.AllowRepeatMissions = *patch.AllowRepeatMissions
	}

	if err := next.Validate(); err != nil {
		return Settings{}, err
	}
	if next.MaxPlayers < activePlayers {
		return Settings{}, validationErr("maxPlayers", "maxPlayers must not be less than active player count")
	}
	if cat != nil {
		if err := next.ValidateCatalog(cat); err != nil {
			return Settings{}, err
		}
	}

	return next, nil
}

// SettingOption describes one allowed enum/enum_list option in SettingsSchema.
type SettingOption struct {
	Value string                `json:"value"`
	Label mission.LocalizedText `json:"label"`
}

// SettingDef describes metadata, bounds, and conditional visibility of one setting.
type SettingDef struct {
	Key         string                `json:"key"`
	Type        string                `json:"type"`
	Label       mission.LocalizedText `json:"label"`
	Description mission.LocalizedText `json:"description"`
	Default     any                   `json:"default"`
	Min         *int                  `json:"min,omitempty"`
	Max         *int                  `json:"max,omitempty"`
	MinItems    *int                  `json:"minItems,omitempty"`
	MaxItems    *int                  `json:"maxItems,omitempty"`
	Options     []SettingOption       `json:"options,omitempty"`
	VisibleWhen map[string][]string   `json:"visibleWhen,omitempty"`
}

// PresetDef describes a named settings preset with resolved default values.
type PresetDef struct {
	ID          PresetID              `json:"id"`
	Label       mission.LocalizedText `json:"label"`
	Description mission.LocalizedText `json:"description"`
	Settings    Settings              `json:"settings"`
}

// SettingsSchema describes all configurable settings and presets for dynamic UIs.
type SettingsSchema struct {
	Version  int          `json:"version"`
	Settings []SettingDef `json:"settings"`
	Presets  []PresetDef  `json:"presets"`
}

func intPtr(v int) *int {
	return &v
}

// SettingsSchemaFunc returns a fresh SettingsSchema safe for concurrent use.
func SettingsSchemaFunc() SettingsSchema {
	defaults := DefaultSettings()
	classic, _ := SettingsForPreset(PresetClassic)
	quick, _ := SettingsForPreset(PresetQuick)
	demo, _ := SettingsForPreset(PresetDemo)
	motion, _ := SettingsForPreset(PresetMotion)

	return SettingsSchema{
		Version: 1,
		Settings: []SettingDef{
			{
				Key:         "roundCount",
				Type:        "int",
				Label:       mission.LocalizedText{FR: "Nombre de manches", EN: "Round count"},
				Description: mission.LocalizedText{FR: "Nombre total de manches dans la partie.", EN: "Total number of rounds in the game."},
				Default:     defaults.RoundCount,
				Min:         intPtr(minRoundCount),
				Max:         intPtr(maxRoundCount),
			},
			{
				Key:         "roundDurationSec",
				Type:        "int",
				Label:       mission.LocalizedText{FR: "Durée d'une manche (s)", EN: "Round duration (s)"},
				Description: mission.LocalizedText{FR: "Temps disponible pour trouver l'objet de la manche.", EN: "Time available to find each round's target."},
				Default:     defaults.RoundDurationSec,
				Min:         intPtr(minRoundDurationSec),
				Max:         intPtr(maxRoundDurationSec),
			},
			{
				Key:         "intermissionSec",
				Type:        "int",
				Label:       mission.LocalizedText{FR: "Entracte (s)", EN: "Intermission (s)"},
				Description: mission.LocalizedText{FR: "Pause entre deux manches.", EN: "Pause between rounds."},
				Default:     defaults.IntermissionSec,
				Min:         intPtr(minIntermissionSec),
				Max:         intPtr(maxIntermissionSec),
			},
			{
				Key:         "countdownSec",
				Type:        "int",
				Label:       mission.LocalizedText{FR: "Compte à rebours (s)", EN: "Countdown (s)"},
				Description: mission.LocalizedText{FR: "Compte à rebours avant le début de la première manche.", EN: "Countdown before the first round begins."},
				Default:     defaults.CountdownSec,
				Min:         intPtr(minCountdownSec),
				Max:         intPtr(maxCountdownSec),
			},
			{
				Key:         "minPlayers",
				Type:        "int",
				Label:       mission.LocalizedText{FR: "Joueurs minimum", EN: "Minimum players"},
				Description: mission.LocalizedText{FR: "Nombre minimum de joueurs actifs pour démarrer.", EN: "Minimum active players required to start."},
				Default:     defaults.MinPlayers,
				Min:         intPtr(minPlayersLimit),
				Max:         intPtr(maxPlayersLimit),
			},
			{
				Key:         "maxPlayers",
				Type:        "int",
				Label:       mission.LocalizedText{FR: "Joueurs maximum", EN: "Maximum players"},
				Description: mission.LocalizedText{FR: "Nombre maximum de joueurs actifs dans la partie.", EN: "Maximum active players allowed in the session."},
				Default:     defaults.MaxPlayers,
				Min:         intPtr(minPlayersLimit),
				Max:         intPtr(maxPlayersLimit),
			},
			{
				Key:         "allowLateJoin",
				Type:        "bool",
				Label:       mission.LocalizedText{FR: "Rejoindre en cours de partie", EN: "Allow late join"},
				Description: mission.LocalizedText{FR: "Autorise de nouveaux joueurs à rejoindre après le démarrage.", EN: "Allows new players to join after the game starts."},
				Default:     defaults.AllowLateJoin,
			},
			{
				Key:         "scoringMode",
				Type:        "enum",
				Label:       mission.LocalizedText{FR: "Mode de score", EN: "Scoring mode"},
				Description: mission.LocalizedText{FR: "Méthode de calcul des points à chaque manche.", EN: "Method used to award points each round."},
				Default:     string(defaults.ScoringMode),
				Options: []SettingOption{
					{Value: string(ScoringRanked), Label: mission.LocalizedText{FR: "Classement", EN: "Ranked"}},
					{Value: string(ScoringFirstOnly), Label: mission.LocalizedText{FR: "Premier seulement", EN: "First only"}},
					{Value: string(ScoringTimeBased), Label: mission.LocalizedText{FR: "Basé sur le temps", EN: "Time-based"}},
				},
			},
			{
				Key:         "pointsByRank",
				Type:        "int_list",
				Label:       mission.LocalizedText{FR: "Points par rang", EN: "Points by rank"},
				Description: mission.LocalizedText{FR: "Points attribués aux premiers joueurs ayant trouvé l'objet.", EN: "Points awarded to the first finishers in ranked mode."},
				Default:     slices.Clone(defaults.PointsByRank),
				Min:         intPtr(minRankPoints),
				Max:         intPtr(maxRankPoints),
				MinItems:    intPtr(minPointsByRankLen),
				MaxItems:    intPtr(maxPointsByRankLen),
				VisibleWhen: map[string][]string{"scoringMode": {string(ScoringRanked)}},
			},
			{
				Key:         "findPoints",
				Type:        "int",
				Label:       mission.LocalizedText{FR: "Points de participation", EN: "Find points"},
				Description: mission.LocalizedText{FR: "Points attribués au-delà des rangs configurés.", EN: "Fallback points awarded beyond configured rank slots."},
				Default:     defaults.FindPoints,
				Min:         intPtr(minFindPoints),
				Max:         intPtr(maxFindPoints),
				VisibleWhen: map[string][]string{"scoringMode": {string(ScoringRanked)}},
			},
			{
				Key:         "maxPoints",
				Type:        "int",
				Label:       mission.LocalizedText{FR: "Points maximum", EN: "Max points"},
				Description: mission.LocalizedText{FR: "Points maximum attribués en mode premier ou temps.", EN: "Maximum points awarded in first-only or time-based mode."},
				Default:     defaults.MaxPoints,
				Min:         intPtr(minMaxPoints),
				Max:         intPtr(maxMaxPoints),
				VisibleWhen: map[string][]string{"scoringMode": {string(ScoringFirstOnly), string(ScoringTimeBased)}},
			},
			{
				Key:         "endRoundWhenAllFound",
				Type:        "bool",
				Label:       mission.LocalizedText{FR: "Finir quand tous ont trouvé", EN: "End round when all found"},
				Description: mission.LocalizedText{FR: "Termine la manche dès que tous les joueurs connectés ont trouvé l'objet.", EN: "Ends the round once all connected active players have found the target."},
				Default:     defaults.EndRoundWhenAllFound,
			},
			{
				Key:         "missionPools",
				Type:        "enum_list",
				Label:       mission.LocalizedText{FR: "Environnements des missions", EN: "Mission pools"},
				Description: mission.LocalizedText{FR: "Catégories utilisées pour tirer les missions (lieux et mouvements).", EN: "Environment and motion pools eligible for mission selection."},
				Default:     slices.Clone(defaults.MissionPools),
				MinItems:    intPtr(1),
				MaxItems:    intPtr(3),
				Options: []SettingOption{
					{Value: mission.PoolOutdoor, Label: mission.LocalizedText{FR: "Extérieur", EN: "Outdoor"}},
					{Value: mission.PoolIndoor, Label: mission.LocalizedText{FR: "Intérieur", EN: "Indoor"}},
					{Value: mission.PoolMotion, Label: mission.LocalizedText{FR: "Mouvements", EN: "Motion"}},
				},
			},
			{
				Key:         "maxDifficulty",
				Type:        "int",
				Label:       mission.LocalizedText{FR: "Difficulté maximale", EN: "Max difficulty"},
				Description: mission.LocalizedText{FR: "Niveau de difficulté maximal des missions tirées.", EN: "Maximum difficulty level for selected missions."},
				Default:     defaults.MaxDifficulty,
				Min:         intPtr(minDifficulty),
				Max:         intPtr(maxDifficultyLimit),
			},
			{
				Key:         "allowRepeatMissions",
				Type:        "bool",
				Label:       mission.LocalizedText{FR: "Autoriser les répétitions", EN: "Allow repeat missions"},
				Description: mission.LocalizedText{FR: "Autorise la réutilisation d'un même objet dans une partie.", EN: "Allows repeating targets within the same game."},
				Default:     defaults.AllowRepeatMissions,
			},
		},
		Presets: []PresetDef{
			{
				ID:          PresetClassic,
				Label:       mission.LocalizedText{FR: "Classique", EN: "Classic"},
				Description: mission.LocalizedText{FR: "5 manches en extérieur de 120 secondes.", EN: "5 outdoor rounds of 120 seconds."},
				Settings:    classic,
			},
			{
				ID:          PresetQuick,
				Label:       mission.LocalizedText{FR: "Rapide", EN: "Quick"},
				Description: mission.LocalizedText{FR: "3 manches de 60 secondes avec entracte court.", EN: "3 rounds of 60 seconds with a short intermission."},
				Settings:    quick,
			},
			{
				ID:          PresetDemo,
				Label:       mission.LocalizedText{FR: "Démo", EN: "Demo"},
				Description: mission.LocalizedText{FR: "3 manches en intérieur faciles de 45 secondes.", EN: "3 easy indoor rounds of 45 seconds."},
				Settings:    demo,
			},
			{
				ID:          PresetMotion,
				Label:       mission.LocalizedText{FR: "Mouvements", EN: "Motion"},
				Description: mission.LocalizedText{FR: "4 défis sportifs et gestuels (6-7, jumping jacks, sauts, push-ups) de 60 secondes.", EN: "4 movement challenges (6-7, jumping jacks, jumps, push-ups) of 60 seconds."},
				Settings:    motion,
			},
		},
	}
}
