-- NovaVisualsUI | Creator: dzv1ce | Roblox: hjqtn
if not game:IsLoaded() then
	game.Loaded:Wait()
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if typeof(_G.NovaVisualsUnload) == "function" then
	pcall(_G.NovaVisualsUnload)
end
pcall(function()
	RunService:UnbindFromRenderStep("NovaVisuals_CameraStep")
end)

for _, guiName in ipairs({ "NovaVisualsUI", "NovaStatsHUDGui" }) do
	local g = PlayerGui:FindFirstChild(guiName)
	if g then g:Destroy() end
end
local oldWsFx = Workspace:FindFirstChild("NovaVisualEffects")
if oldWsFx then oldWsFx:Destroy() end
for _, lightName in ipairs({ "NovaThemeAtmosphere", "NovaBloom", "NovaColorCorrection", "NovaCustomSky" }) do
	local inst = Lighting:FindFirstChild(lightName)
	if inst then inst:Destroy() end
end

local METADATA = { Name = "NovaVisualsUI", Version = "v4.1", Creator = "dzv1ce", Roblox = "hjqtn" }
local Unloaded = false
local TrackedInstances = {}
local TrackedConnections = {}

local function TrackInstance(inst)
	if inst then table.insert(TrackedInstances, inst) end
	return inst
end

local function TrackConnection(conn)
	if conn then table.insert(TrackedConnections, conn) end
	return conn
end

local function SafeTween(obj, info, props)
	if not obj or not obj.Parent then return nil end
	local ok, tw = pcall(function()
		local t = TweenService:Create(obj, info, props)
		t:Play()
		return t
	end)
	return ok and tw or nil
end

local Themes = {
	["Violet Dream"] = {
		Accent = Color3.fromRGB(152, 92, 255), Accent2 = Color3.fromRGB(220, 120, 255),
		Bg = Color3.fromRGB(10, 11, 17), Sidebar = Color3.fromRGB(13, 14, 22),
		Card = Color3.fromRGB(17, 19, 29), CardHover = Color3.fromRGB(24, 27, 42),
		Text = Color3.fromRGB(242, 244, 255), SubText = Color3.fromRGB(150, 156, 185),
	},
	["Night Red"] = {
		Accent = Color3.fromRGB(240, 62, 86), Accent2 = Color3.fromRGB(255, 122, 98),
		Bg = Color3.fromRGB(12, 9, 12), Sidebar = Color3.fromRGB(16, 11, 15),
		Card = Color3.fromRGB(22, 15, 20), CardHover = Color3.fromRGB(32, 21, 28),
		Text = Color3.fromRGB(255, 240, 244), SubText = Color3.fromRGB(178, 142, 152),
	},
	["Ocean"] = {
		Accent = Color3.fromRGB(56, 178, 255), Accent2 = Color3.fromRGB(92, 240, 228),
		Bg = Color3.fromRGB(8, 12, 18), Sidebar = Color3.fromRGB(11, 16, 24),
		Card = Color3.fromRGB(15, 22, 33), CardHover = Color3.fromRGB(21, 31, 46),
		Text = Color3.fromRGB(238, 248, 255), SubText = Color3.fromRGB(140, 168, 194),
	},
	["Emerald"] = {
		Accent = Color3.fromRGB(48, 224, 148), Accent2 = Color3.fromRGB(124, 255, 188),
		Bg = Color3.fromRGB(8, 14, 12), Sidebar = Color3.fromRGB(11, 19, 16),
		Card = Color3.fromRGB(15, 25, 21), CardHover = Color3.fromRGB(21, 35, 29),
		Text = Color3.fromRGB(238, 255, 246), SubText = Color3.fromRGB(142, 176, 160),
	},
	["Sunset"] = {
		Accent = Color3.fromRGB(255, 132, 64), Accent2 = Color3.fromRGB(255, 84, 142),
		Bg = Color3.fromRGB(14, 10, 12), Sidebar = Color3.fromRGB(19, 14, 17),
		Card = Color3.fromRGB(26, 18, 22), CardHover = Color3.fromRGB(36, 25, 30),
		Text = Color3.fromRGB(255, 244, 238), SubText = Color3.fromRGB(185, 154, 148),
	},
	["Rose Gold"] = {
		Accent = Color3.fromRGB(238, 148, 172), Accent2 = Color3.fromRGB(255, 204, 178),
		Bg = Color3.fromRGB(14, 11, 14), Sidebar = Color3.fromRGB(19, 15, 19),
		Card = Color3.fromRGB(25, 19, 24), CardHover = Color3.fromRGB(35, 27, 33),
		Text = Color3.fromRGB(255, 244, 248), SubText = Color3.fromRGB(184, 158, 170),
	},
}
local ThemeOrder = { "Violet Dream", "Night Red", "Ocean", "Emerald", "Sunset", "Rose Gold" }

local Config = {
	Language = "EN",
	Theme = "Violet Dream",
	MenuOpen = false,
	WindowWidth = 760,
	WindowHeight = 500,
	Visuals = {
		CustomFOV = false, FOV = 95,
		StretchEnabled = false, StretchRatio = 0.67,
		AssensiaSky = false, FogEnabled = false, FogDensity = 0.35, FogEnd = 420,
		Fullbright = false, TimeLock = false, ClockTime = 21.5,
		Bloom = false, BloomIntensity = 1.1, ColorCorrection = false, Saturation = 0.28, Contrast = 0.16,
	},
	Rain = {
		Enabled = false, ColorMode = "Realistic", Rate = 220, Speed = 64,
		Size = 0.08, Length = 2.6, Wind = 8, Transparency = 0.16, Splashes = true, Mist = true,
	},
	HUD = {
		Watermark = false, ArrayList = false, Keystrokes = false, SpeedHud = false,
		Minimap = false, TargetHud = false, HideWhileMenuOpen = false, Scale = 1.0, Transparency = 0.18,
	},
	Outlines = {
		Players = false, NPCs = false, ColorMode = "Theme", Pulse = true, MaxTargets = 28,
		OutlineTransparency = 0.0, FillTransparency = 0.56, DepthMode = "AlwaysOnTop",
		AliveOnly = true, ExcludeTeammates = false,
	},
	ESP = { ShowNames = false, ShowDistance = true, ShowHealth = true, MaxTags = 20, MaxDistance = 350 },
	Extras = {
		FloorStar = false, StarScale = 1.15, StarSpin = 1.5, StarIntensity = 1.4,
		JumpCircles = false, JumpCircleIntensity = 1.3,
		OrbitBalls = false, OrbitCount = 7, OrbitRadius = 3.4, OrbitSpeed = 2.2, OrbitIntensity = 1.4,
		HaloRing = false, CharacterTrail = false, CameraParticles = false,
	},
	FPS = { DisableShadows = false, RemoveTextures = false, SmoothPlastic = false, DisableMapPostFX = false },
}

local OrigLighting = {
	FogColor = Lighting.FogColor, FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd,
	Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
	Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows,
}
local SavedOriginalSkies, SavedBaseParts, SavedTextures, SavedPostEffectsDisabled = {}, {}, {}, {}
local OriginalCameraFOV = Workspace.CurrentCamera and Workspace.CurrentCamera.FieldOfView or 70

local function BackupLightingSkies()
	if #SavedOriginalSkies > 0 then return end
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Sky") and child.Name ~= "NovaCustomSky" then
			table.insert(SavedOriginalSkies, child)
		end
	end
end

local Translations = {
	EN = {
		Subtitle = "ASSENSIA EDITION", SearchPlaceholder = "Search modules...", ActiveTag = "active",
		PresetNight = "Assensia Night", PresetShowcase = "Showcase", PresetLegit = "Legit", PresetPotato = "Potato FPS",
		ToastLoaded = "NovaVisuals loaded", ToastPreset = "Preset applied: ", ToastReset = "Section reset",
		ToastDisabledAll = "All modules disabled", ToastWorldRestored = "Original world restored",
		ToastRefreshed = "Outlines & ESP refreshed", ToastHudReset = "HUD positions reset",
		Tabs = { Visuals = "Visuals", Rain = "Rain", Hud = "HUD", Outlines = "Outlines", Extras = "Extras", FPS = "FPS Boost", Settings = "Settings", Help = "Guide" },
		Sections = {
			CameraView = "Camera & View", AtmosphereSky = "Atmosphere & Sky", RainCore = "Realistic Rain", RainPhysics = "Streaks & Splashes",
			ClientHud = "Client HUD Widgets", Outlines = "Neon Outlines", EspTags = "ESP Nameplates",
			StarAura = "3D Star & Jump Circles", OrbitsTrails = "Orbit Balls & Trails", PerfOpt = "World Optimization",
			Appearance = "Theme & Layout", DangerZone = "Controls & Session", Guide = "Module Guide", Credits = "Creator & Build",
		},
		Controls = {
			CustomFOV = "Custom FOV", FOV = "Field of View", StretchEnabled = "Stretch Resolution", StretchRatio = "Stretch Ratio (0.67 = 4:3)",
			AssensiaSky = "Assensia Galaxy Sky", FogEnabled = "Atmospheric Fog", FogDensity = "Fog Density", FogEnd = "Fog Distance",
			Fullbright = "Fullbright", TimeLock = "Lock Time of Day", ClockTime = "Time (Hours)", Bloom = "Neon Bloom", BloomIntensity = "Bloom Intensity",
			ColorCorrection = "Color Grading", Saturation = "Saturation", Contrast = "Contrast",
			RainEnabled = "Enable Live Rain", RainColorMode = "Rain Color", RainRate = "Rain Density", RainSpeed = "Fall Speed",
			RainSize = "Drop Thickness", RainLength = "Streak Length", RainWind = "Wind Sway", RainTransparency = "Drop Transparency",
			RainSplashes = "Ground Ripples & Splashes", RainMist = "Rain Mist Haze",
			HudWatermark = "Client Watermark", HudArrayList = "Active ArrayList", HudKeystrokes = "Keystrokes (WASD)", HudSpeed = "Speedometer (st/s)",
			HudMinimap = "Radar Minimap", HudTarget = "Target HUD", HudHideMenu = "Hide HUD in Menu", HudScale = "HUD Scale", HudTransparency = "HUD Glass Fade", HudReset = "Reset All HUD Positions",
			OutlinesPlayers = "Highlight Players", OutlinesNPCs = "Highlight NPCs & Models", OutlinesColorMode = "Outline Palette", OutlinesPulse = "Neon Pulse Glow",
			OutlinesMax = "Max Targets", OutlinesOutlineTrans = "Outline Fade", OutlinesFillTrans = "Inner Fill Fade", OutlinesDepthMode = "Visibility Depth",
			OutlinesAliveOnly = "Alive Targets Only", OutlinesExcludeTeam = "Exclude Teammates", OutlinesRefresh = "Force Refresh Targets",
			EspNames = "3D Billboard Names", EspDistance = "Show Distance", EspHealth = "Show Health Bar", EspMaxTags = "Max ESP Tags", EspMaxDist = "Max ESP Distance",
			ExtrasFloorStar = "3D Neon Floor Star", ExtrasStarScale = "Star Scale", ExtrasStarSpin = "Star Rotation Speed", ExtrasStarIntensity = "Star Neon Intensity",
			ExtrasJumpCircles = "Neon Jump Circles", ExtrasJumpIntensity = "Jump Shockwave Glow",
			ExtrasOrbitBalls = "Neon Orbit Balls", ExtrasOrbitCount = "Orbit Ball Count", ExtrasOrbitRadius = "Orbit Radius", ExtrasOrbitSpeed = "Orbit Speed", ExtrasOrbitIntensity = "Orbit Neon Intensity",
			ExtrasHaloRing = "Floating Neon Halo", ExtrasCharacterTrail = "Character Ribbon Trail", ExtrasCameraParticles = "Ambient Bokeh Particles",
			FpsShadows = "Disable World Shadows", FpsTextures = "Remove Textures & Decals", FpsSmoothPlastic = "SmoothPlastic Materials", FpsMapPostFX = "Disable Map Post-FX",
			FpsLowPreset = "Apply Low-End Boost", FpsRestore = "Restore Original World",
			ThemeSelect = "Color Theme", LangSelect = "Language", WinPresetSmall = "Compact (620x430)", WinPresetMed = "Default (760x500)", WinPresetLarge = "Large (880x580)",
			ResetWindowPos = "Reset Window & N Orb", DisableAll = "Disable All Modules (Keep Menu)", UnloadBtn = "Unload NovaVisuals", ResetBtn = "Reset",
		},
		GuideText = {
			"Visuals: Customize FOV, stretch resolution (0.67 sample), galaxy skybox, bloom, fog, and time lock.",
			"Rain: Realistic 3D rain streaks + particle sheets + live ground ripple splashes.",
			"HUD: Modular draggable client HUD widgets (Watermark, ArrayList, Keystrokes, Radar, Target).",
			"Outlines: Saturated neon Highlight shaders with pulse mode and sleek ESP billboards.",
			"Extras: High-intensity 3D Floor Star, Jump shockwaves, dual-trail Orbit Balls, Halo & Bokeh.",
			"Shortcuts: Press RightShift or tap the floating N orb to toggle menu. Drag bottom-right corner to resize.",
		},
	},
	DE = {
		Subtitle = "ASSENSIA EDITION", SearchPlaceholder = "Module suchen...", ActiveTag = "aktiv",
		PresetNight = "Assensia Nacht", PresetShowcase = "Showcase", PresetLegit = "Legit", PresetPotato = "Potato FPS",
		ToastLoaded = "NovaVisuals geladen", ToastPreset = "Preset aktiviert: ", ToastReset = "Bereich zurueckgesetzt",
		ToastDisabledAll = "Alle Module deaktiviert", ToastWorldRestored = "Welt wiederhergestellt",
		ToastRefreshed = "Outlines & ESP aktualisiert", ToastHudReset = "HUD-Positionen zurueckgesetzt",
		Tabs = { Visuals = "Visuals", Rain = "Regen", Hud = "HUD", Outlines = "Umrisse", Extras = "Extras", FPS = "FPS Boost", Settings = "Setup", Help = "Guide" },
		Sections = {
			CameraView = "Kamera & Sicht", AtmosphereSky = "Atmosphaere & Himmel", RainCore = "Realistischer Regen", RainPhysics = "Tropfen & Spritzer",
			ClientHud = "Client HUD Widgets", Outlines = "Neon-Umrisse", EspTags = "ESP Namensschilder",
			StarAura = "3D Stern & Sprungkreise", OrbitsTrails = "Orbit-Kugeln & Schweife", PerfOpt = "Welt-Optimierung",
			Appearance = "Design & Layout", DangerZone = "Steuerung & Sitzung", Guide = "Modul-Anleitung", Credits = "Ersteller & Version",
		},
		Controls = {
			CustomFOV = "Eigenes FOV", FOV = "Sichtfeld (FOV)", StretchEnabled = "Stretch Resolution", StretchRatio = "Stretch Ratio (0.67 = 4:3)",
			AssensiaSky = "Assensia Galaxie-Himmel", FogEnabled = "Atmosphaerischer Nebel", FogDensity = "Nebeldichte", FogEnd = "Nebelweite",
			Fullbright = "Fullbright", TimeLock = "Tageszeit sperren", ClockTime = "Uhrzeit (Stunden)", Bloom = "Neon Bloom", BloomIntensity = "Bloom-Staerke",
			ColorCorrection = "Farbkorrektur", Saturation = "Saettigung", Contrast = "Kontrast",
			RainEnabled = "Live-Regen aktivieren", RainColorMode = "Regenfarbe", RainRate = "Regendichte", RainSpeed = "Fallgeschwindigkeit",
			RainSize = "Tropfendicke", RainLength = "Streifenlaenge", RainWind = "Windneigung", RainTransparency = "Transparenz",
			RainSplashes = "Bodenwellen & Spritzer", RainMist = "Regennebel",
			HudWatermark = "Client-Wasserzeichen", HudArrayList = "Aktive ArrayList", HudKeystrokes = "Tastenanzeige (WASD)", HudSpeed = "Geschwindigkeit (st/s)",
			HudMinimap = "Radar-Minimap", HudTarget = "Ziel-HUD", HudHideMenu = "HUD im Menue verbergen", HudScale = "HUD-Groesse", HudTransparency = "HUD-Transparenz", HudReset = "Alle HUD-Positionen Reset",
			OutlinesPlayers = "Spieler hervorheben", OutlinesNPCs = "NPCs & Modelle", OutlinesColorMode = "Umriss-Palette", OutlinesPulse = "Neon-Pulsieren",
			OutlinesMax = "Max. Ziele", OutlinesOutlineTrans = "Umriss-Transparenz", OutlinesFillTrans = "Fuell-Transparenz", OutlinesDepthMode = "Sichtbarkeitstiefe",
			OutlinesAliveOnly = "Nur lebende Ziele", OutlinesExcludeTeam = "Teammitglieder ignorieren", OutlinesRefresh = "Ziele neu laden",
			EspNames = "3D ESP-Namen", EspDistance = "Distanz anzeigen", EspHealth = "Lebensbalken", EspMaxTags = "Max. ESP-Tags", EspMaxDist = "Max. ESP-Distanz",
			ExtrasFloorStar = "3D Neon-Bodenstern", ExtrasStarScale = "Stern-Groesse", ExtrasStarSpin = "Drehgeschwindigkeit", ExtrasStarIntensity = "Neon-Intensitaet",
			ExtrasJumpCircles = "Neon-Sprungkreise", ExtrasJumpIntensity = "Sprung-Leuchtkraft",
			ExtrasOrbitBalls = "Neon-Orbitkugeln", ExtrasOrbitCount = "Kugelanzahl", ExtrasOrbitRadius = "Orbit-Radius", ExtrasOrbitSpeed = "Orbit-Tempo", ExtrasOrbitIntensity = "Orbit-Intensitaet",
			ExtrasHaloRing = "Schwebender Neon-Halo", ExtrasCharacterTrail = "Charakter-Schweif", ExtrasCameraParticles = "Kamera-Bokeh-Partikel",
			FpsShadows = "Schatten deaktivieren", FpsTextures = "Texturen & Decals entfernen", FpsSmoothPlastic = "SmoothPlastic Material", FpsMapPostFX = "Karten-PostFX aus",
			FpsLowPreset = "Low-End Boost anwenden", FpsRestore = "Welt wiederherstellen",
			ThemeSelect = "Farbthema", LangSelect = "Sprache", WinPresetSmall = "Kompakt (620x430)", WinPresetMed = "Standard (760x500)", WinPresetLarge = "Gross (880x580)",
			ResetWindowPos = "Fenster & N-Orb Reset", DisableAll = "Alle Module aus (Menue bleibt)", UnloadBtn = "NovaVisuals entladen", ResetBtn = "Reset",
		},
		GuideText = {
			"Visuals: FOV, Stretch (0.67 Beispiel), Galaxie-Himmel, Bloom, Nebel und Zeitsperre.",
			"Regen: Realistische 3D-Regenstreifen + Partikel + echte Bodenwellen.",
			"HUD: Frei verschiebbare HUD-Widgets (Watermark, ArrayList, Keystrokes, Radar, Target).",
			"Umrisse: Leuchtende Neon-Highlights mit Puls-Effekt und ESP-Anzeige.",
			"Extras: Intensiver 3D Bodenstern, Sprungwellen, Orbit-Kugeln mit Doppelschweif & Halo.",
			"Steuerung: RightShift oder N-Button oeffnet das Menue. Unten rechts ziehen zum Skalieren.",
		},
	},
	RU = {
		Subtitle = "ASSENSIA EDITION", SearchPlaceholder = "Поиск модулей...", ActiveTag = "акт.",
		PresetNight = "Assensia Ночь", PresetShowcase = "Шоукейс", PresetLegit = "Легит", PresetPotato = "Potato FPS",
		ToastLoaded = "NovaVisuals загружен", ToastPreset = "Пресет применён: ", ToastReset = "Секция сброшена",
		ToastDisabledAll = "Все модули выключены", ToastWorldRestored = "Мир восстановлен",
		ToastRefreshed = "Обводка и ESP обновлены", ToastHudReset = "Позиции HUD сброшены",
		Tabs = { Visuals = "Визуалы", Rain = "Дождь", Hud = "HUD", Outlines = "Обводка", Extras = "Эффекты", FPS = "FPS Буст", Settings = "Настройки", Help = "Гайд" },
		Sections = {
			CameraView = "Камера и обзор", AtmosphereSky = "Атмосфера и небо", RainCore = "Реалистичный дождь", RainPhysics = "Струи и брызги",
			ClientHud = "Виджеты HUD", Outlines = "Неоновая обводка", EspTags = "ESP метки",
			StarAura = "3D Звезда и круги прыжка", OrbitsTrails = "Орбитальные шары и шлейфы", PerfOpt = "Оптимизация мира",
			Appearance = "Тема и размер", DangerZone = "Управление сессией", Guide = "Описание модулей", Credits = "Автор и сборка",
		},
		Controls = {
			CustomFOV = "Кастомный FOV", FOV = "Поле зрения (FOV)", StretchEnabled = "Stretch Resolution", StretchRatio = "Коэффициент (0.67 = 4:3)",
			AssensiaSky = "Галактическое небо", FogEnabled = "Атмосферный туман", FogDensity = "Плотность тумана", FogEnd = "Дальность тумана",
			Fullbright = "Яркость (Fullbright)", TimeLock = "Фиксация времени", ClockTime = "Время суток", Bloom = "Неоновое свечение", BloomIntensity = "Сила свечения",
			ColorCorrection = "Цветокоррекция", Saturation = "Насыщенность", Contrast = "Контраст",
			RainEnabled = "Включить живой дождь", RainColorMode = "Цвет дождя", RainRate = "Плотность дождя", RainSpeed = "Скорость падения",
			RainSize = "Толщина капель", RainLength = "Длина струй", RainWind = "Сила ветра", RainTransparency = "Прозрачность",
			RainSplashes = "Круги и брызги на земле", RainMist = "Дождевая дымка",
			HudWatermark = "Вотермарка", HudArrayList = "Список модулей", HudKeystrokes = "Нажатия (WASD)", HudSpeed = "Спидометр (st/s)",
			HudMinimap = "Радар-миникарта", HudTarget = "Target HUD", HudHideMenu = "Скрывать HUD в меню", HudScale = "Масштаб HUD", HudTransparency = "Прозрачность HUD", HudReset = "Сбросить позиции HUD",
			OutlinesPlayers = "Обводка игроков", OutlinesNPCs = "Обводка NPC и моделей", OutlinesColorMode = "Палитра обводки", OutlinesPulse = "Неоновая пульсация",
			OutlinesMax = "Макс. целей", OutlinesOutlineTrans = "Прозрачность контура", OutlinesFillTrans = "Прозрачность заливки", OutlinesDepthMode = "Режим глубины",
			OutlinesAliveOnly = "Только живые", OutlinesExcludeTeam = "Без союзников", OutlinesRefresh = "Обновить цели",
			EspNames = "3D ESP имена", EspDistance = "Показывать дистанцию", EspHealth = "Полоса здоровья", EspMaxTags = "Макс. ESP меток", EspMaxDist = "Дальность ESP",
			ExtrasFloorStar = "3D Неоновая звезда", ExtrasStarScale = "Размер звезды", ExtrasStarSpin = "Скорость вращения", ExtrasStarIntensity = "Сила неона звезды",
			ExtrasJumpCircles = "Круги при прыжке", ExtrasJumpIntensity = "Сила волны прыжка",
			ExtrasOrbitBalls = "Орбитальные шары", ExtrasOrbitCount = "Кол-во шаров", ExtrasOrbitRadius = "Радиус орбиты", ExtrasOrbitSpeed = "Скорость орбиты", ExtrasOrbitIntensity = "Сила неона шаров",
			ExtrasHaloRing = "Неоновый нимб", ExtrasCharacterTrail = "Шлейф персонажа", ExtrasCameraParticles = "Боке частицы камеры",
			FpsShadows = "Отключить тени", FpsTextures = "Убрать текстуры и декали", FpsSmoothPlastic = "SmoothPlastic материалы", FpsMapPostFX = "Отключить PostFX карты",
			FpsLowPreset = "Максимум FPS", FpsRestore = "Восстановить мир",
			ThemeSelect = "Цветовая тема", LangSelect = "Язык", WinPresetSmall = "Компактный (620x430)", WinPresetMed = "Обычный (760x500)", WinPresetLarge = "Большой (880x580)",
			ResetWindowPos = "Сброс окна и кнопки N", DisableAll = "Выключить все модули", UnloadBtn = "Выгрузить NovaVisuals", ResetBtn = "Сброс",
		},
		GuideText = {
			"Визуалы: настройка FOV, stretch (образец 0.67), галактического неба, блума и тумана.",
			"Дождь: объёмные 3D струи дождя + плотные частицы + реалистичные круги на земле.",
			"HUD: перетаскиваемые виджеты клиента (Watermark, ArrayList, Keystrokes, Радар, Target).",
			"Обводка: насыщенный неоновый Highlight с пульсацией и стильными ESP метками.",
			"Эффекты: яркая 3D звезда под ногами, круги прыжка, орбитальные шары с двойным шлейфом.",
			"Управление: RightShift или кнопка N открывают меню. Правый нижний угол меняет размер.",
		},
	},
}

local function L(group, key)
	local dict = Translations[Config.Language] or Translations.EN
	if group then
		local tbl = dict[group]
		if tbl and tbl[key] then return tbl[key] end
		local fb = Translations.EN[group]
		return (fb and fb[key]) or key
	end
	return dict[key] or Translations.EN[key] or key
end

local function GetTheme()
	return Themes[Config.Theme] or Themes["Violet Dream"]
end

local EffectsFolder = TrackInstance(Instance.new("Folder"))
EffectsFolder.Name = "NovaVisualEffects"
EffectsFolder.Parent = Workspace

local MainGui = TrackInstance(Instance.new("ScreenGui"))
MainGui.Name = "NovaVisualsUI"
MainGui.ResetOnSpawn = false
MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
MainGui.IgnoreGuiInset = true
MainGui.DisplayOrder = 100
MainGui.Parent = PlayerGui

local HudGui = TrackInstance(Instance.new("ScreenGui"))
HudGui.Name = "NovaStatsHUDGui"
HudGui.ResetOnSpawn = false
HudGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
HudGui.IgnoreGuiInset = true
HudGui.DisplayOrder = 50
HudGui.Parent = PlayerGui

local ToastHolder = TrackInstance(Instance.new("Frame"))
ToastHolder.BackgroundTransparency = 1
ToastHolder.AnchorPoint = Vector2.new(1, 1)
ToastHolder.Position = UDim2.new(1, -18, 1, -18)
ToastHolder.Size = UDim2.new(0, 290, 0, 260)
ToastHolder.ZIndex = 40
ToastHolder.Parent = MainGui

local ToastLayout = TrackInstance(Instance.new("UIListLayout"))
ToastLayout.SortOrder = Enum.SortOrder.LayoutOrder
ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
ToastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ToastLayout.Padding = UDim.new(0, 8)
ToastLayout.Parent = ToastHolder

local function Notify(msg, duration)
	if Unloaded then return end
	local t = GetTheme()
	local toast = Instance.new("Frame", ToastHolder)
	toast.Size = UDim2.new(0, 270, 0, 40)
	toast.BackgroundColor3 = t.Card
	toast.BackgroundTransparency = 1
	toast.BorderSizePixel = 0
	toast.ZIndex = 41
	Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 10)
	local stroke = Instance.new("UIStroke", toast)
	stroke.Color = t.Accent
	stroke.Thickness = 1.2
	stroke.Transparency = 1
	local bar = Instance.new("Frame", toast)
	bar.Size = UDim2.new(0, 3, 0.62, 0)
	bar.Position = UDim2.new(0, 8, 0.19, 0)
	bar.BackgroundColor3 = t.Accent
	bar.BorderSizePixel = 0
	bar.ZIndex = 42
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
	local lbl = Instance.new("TextLabel", toast)
	lbl.Size = UDim2.new(1, -26, 1, 0)
	lbl.Position = UDim2.new(0, 18, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 12
	lbl.TextColor3 = t.Text
	lbl.TextTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Text = tostring(msg)
	lbl.ZIndex = 42

	SafeTween(toast, TweenInfo.new(0.22), { BackgroundTransparency = 0.08 })
	SafeTween(lbl, TweenInfo.new(0.22), { TextTransparency = 0 })
	SafeTween(stroke, TweenInfo.new(0.22), { Transparency = 0.3 })
	task.delay(duration or 2.4, function()
		if toast and toast.Parent then
			SafeTween(toast, TweenInfo.new(0.22), { BackgroundTransparency = 1 })
			SafeTween(lbl, TweenInfo.new(0.22), { TextTransparency = 1 })
			SafeTween(stroke, TweenInfo.new(0.22), { Transparency = 1 })
			task.delay(0.24, function()
				if toast then toast:Destroy() end
			end)
		end
	end)
end

local function CountActiveModules()
	local n = 0
	for _, tbl in ipairs({ Config.Visuals, Config.Outlines, Config.Extras, Config.FPS }) do
		for _, val in pairs(tbl) do
			if val == true then n += 1 end
		end
	end
	if Config.Rain.Enabled then n += 1 end
	if Config.ESP.ShowNames then n += 1 end
	return n
end

-- ============================================================================
-- VISUALS ENGINE (SOFT ATMOSPHERE FOG + STRETCH 0.67 MATRIX)
-- ============================================================================
local NovaAtmosphere, NovaBloom, NovaCC, NovaSky, NovaSkyBoxPart

local function ApplyVisuals()
	if Unloaded then return end
	local v = Config.Visuals
	local t = GetTheme()
	local cam = Workspace.CurrentCamera
	if cam then
		cam.FieldOfView = v.CustomFOV and v.FOV or OriginalCameraFOV
	end

	if v.AssensiaSky then
		BackupLightingSkies()
		for _, sky in ipairs(SavedOriginalSkies) do
			if sky and sky.Parent == Lighting then sky.Parent = nil end
		end
		if not NovaSky or not NovaSky.Parent then
			NovaSky = TrackInstance(Instance.new("Sky"))
			NovaSky.Name = "NovaCustomSky"
			NovaSky.SkyboxBk = "rbxassetid://159454299"
			NovaSky.SkyboxDn = "rbxassetid://159454296"
			NovaSky.SkyboxFt = "rbxassetid://159454293"
			NovaSky.SkyboxLf = "rbxassetid://159454286"
			NovaSky.SkyboxRt = "rbxassetid://159454300"
			NovaSky.SkyboxUp = "rbxassetid://159454288"
			NovaSky.StarCount = 5000
			NovaSky.MoonAngularSize = 16
			NovaSky.Parent = Lighting
		end
		if not NovaSkyBoxPart or not NovaSkyBoxPart.Parent then
			NovaSkyBoxPart = TrackInstance(Instance.new("Part"))
			NovaSkyBoxPart.Name = "NovaSkyStars"
			NovaSkyBoxPart.Anchored = true
			NovaSkyBoxPart.CanCollide = false
			NovaSkyBoxPart.CanQuery = false
			NovaSkyBoxPart.CanTouch = false
			NovaSkyBoxPart.Transparency = 1
			NovaSkyBoxPart.Size = Vector3.new(120, 20, 120)
			NovaSkyBoxPart.Parent = EffectsFolder
			local pe = Instance.new("ParticleEmitter", NovaSkyBoxPart)
			pe.Name = "GalaxyStars"
			pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			pe.Rate = 45
			pe.Lifetime = NumberRange.new(3.5, 6.5)
			pe.Speed = NumberRange.new(0.4, 1.8)
			pe.SpreadAngle = Vector2.new(180, 180)
			pe.LightEmission = 1
			pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.35, 0.42), NumberSequenceKeypoint.new(1, 0) })
			pe.Color = ColorSequence.new(Color3.new(1, 1, 1), t.Accent2)
		else
			local pe = NovaSkyBoxPart:FindFirstChild("GalaxyStars")
			if pe then pe.Color = ColorSequence.new(Color3.new(1, 1, 1), t.Accent2) end
		end
	else
		if NovaSky then NovaSky:Destroy() NovaSky = nil end
		if NovaSkyBoxPart then NovaSkyBoxPart:Destroy() NovaSkyBoxPart = nil end
		for _, sky in ipairs(SavedOriginalSkies) do
			if sky and not sky.Parent then pcall(function() sky.Parent = Lighting end) end
		end
	end

	if v.FogEnabled then
		if not NovaAtmosphere or not NovaAtmosphere.Parent then
			NovaAtmosphere = TrackInstance(Instance.new("Atmosphere"))
			NovaAtmosphere.Name = "NovaThemeAtmosphere"
			NovaAtmosphere.Parent = Lighting
		end
		local fogCol = t.Accent:Lerp(Color3.fromRGB(14, 16, 26), 0.72)
		local decayCol = t.Accent2:Lerp(Color3.fromRGB(8, 10, 18), 0.78)
		NovaAtmosphere.Density = math.clamp(v.FogDensity * 0.65, 0.03, 0.65)
		NovaAtmosphere.Offset = 0.22
		NovaAtmosphere.Color = fogCol
		NovaAtmosphere.Decay = decayCol
		NovaAtmosphere.Glare = 0.25
		NovaAtmosphere.Haze = 2.6
		Lighting.FogColor = fogCol
		Lighting.FogStart = math.max(12, v.FogEnd * 0.14)
		Lighting.FogEnd = v.FogEnd
	else
		if NovaAtmosphere then NovaAtmosphere:Destroy() NovaAtmosphere = nil end
		Lighting.FogColor = OrigLighting.FogColor
		Lighting.FogStart = OrigLighting.FogStart
		Lighting.FogEnd = OrigLighting.FogEnd
	end

	if v.Fullbright then
		Lighting.Ambient = Color3.fromRGB(190, 195, 210)
		Lighting.OutdoorAmbient = Color3.fromRGB(190, 195, 210)
		Lighting.Brightness = 2.6
	else
		Lighting.Ambient = OrigLighting.Ambient
		Lighting.OutdoorAmbient = OrigLighting.OutdoorAmbient
		Lighting.Brightness = OrigLighting.Brightness
	end

	if v.TimeLock then Lighting.ClockTime = v.ClockTime end

	if v.Bloom then
		if not NovaBloom or not NovaBloom.Parent then
			NovaBloom = TrackInstance(Instance.new("BloomEffect"))
			NovaBloom.Name = "NovaBloom"
			NovaBloom.Parent = Lighting
		end
		NovaBloom.Intensity = v.BloomIntensity
		NovaBloom.Size = 32
		NovaBloom.Threshold = 0.9
	elseif NovaBloom then
		NovaBloom:Destroy() NovaBloom = nil
	end

	if v.ColorCorrection then
		if not NovaCC or not NovaCC.Parent then
			NovaCC = TrackInstance(Instance.new("ColorCorrectionEffect"))
			NovaCC.Name = "NovaColorCorrection"
			NovaCC.Parent = Lighting
		end
		NovaCC.Saturation = v.Saturation
		NovaCC.Contrast = v.Contrast
		NovaCC.TintColor = Color3.new(1, 1, 1):Lerp(t.Accent, 0.1)
	elseif NovaCC then
		NovaCC:Destroy() NovaCC = nil
	end
end

-- ============================================================================
-- REALISTIC ALIVE RAIN ENGINE
-- ============================================================================
local RainFolder = TrackInstance(Instance.new("Folder"))
RainFolder.Name = "NovaRainSystem"
RainFolder.Parent = EffectsFolder

local RainBox, RainEmitter, RainSplashBox, RainSplashEmitter, RainMistEmitter
local RainDrops, RainRipples = {}, {}
local RainRayParams = RaycastParams.new()
RainRayParams.FilterType = Enum.RaycastFilterType.Exclude

local function GetRainColor()
	local mode = Config.Rain.ColorMode
	local t = GetTheme()
	if mode == "Realistic" then return Color3.fromRGB(204, 228, 255)
	elseif mode == "Storm" then return Color3.fromRGB(168, 198, 232)
	elseif mode == "White" then return Color3.fromRGB(242, 248, 255)
	elseif mode == "Cyan" then return Color3.fromRGB(105, 238, 255)
	elseif mode == "Neon Purple" then return Color3.fromRGB(190, 118, 255)
	else return t.Accent:Lerp(Color3.fromRGB(220, 236, 255), 0.35) end
end

local function DestroyRainVisuals()
	for _, drop in ipairs(RainDrops) do if drop.Part then drop.Part:Destroy() end end
	table.clear(RainDrops)
	for _, rip in ipairs(RainRipples) do if rip.Part then rip.Part:Destroy() end end
	table.clear(RainRipples)
	if RainBox then RainBox:Destroy() RainBox = nil RainEmitter = nil RainMistEmitter = nil end
	if RainSplashBox then RainSplashBox:Destroy() RainSplashBox = nil RainSplashEmitter = nil end
end

local function SpawnRipple(pos, col)
	if not Config.Rain.Splashes or #RainRipples >= 42 then return end
	local p = Instance.new("Part")
	p.Name = "RainRipple"
	p.Shape = Enum.PartType.Cylinder
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = col
	p.Transparency = 0.3
	p.Size = Vector3.new(0.03, 0.25, 0.25)
	p.CFrame = CFrame.new(pos + Vector3.new(0, 0.04, 0)) * CFrame.Angles(0, 0, math.rad(90))
	p.Parent = RainFolder
	table.insert(RainRipples, { Part = p, Age = 0, Life = 0.32 + math.random() * 0.16, MaxSize = 1.1 + math.random() * 0.8 })
end

local function EnsureRainObjects()
	local col = GetRainColor()
	if not RainBox or not RainBox.Parent then
		RainBox = Instance.new("Part", RainFolder)
		RainBox.Name = "NovaRainBox"
		RainBox.Anchored = true
		RainBox.CanCollide = false
		RainBox.CanQuery = false
		RainBox.CanTouch = false
		RainBox.Transparency = 1
		RainBox.Size = Vector3.new(64, 4, 64)

		RainEmitter = Instance.new("ParticleEmitter", RainBox)
		RainEmitter.Name = "NovaRainEmitter"
		RainEmitter.Texture = ""
		RainEmitter.Orientation = Enum.ParticleOrientation.VelocityParallel
		RainEmitter.LightEmission = 0.65
		RainEmitter.LightInfluence = 0.2
		RainEmitter.Lifetime = NumberRange.new(0.75, 1.35)
		RainEmitter.SpreadAngle = Vector2.new(3, 3)

		RainMistEmitter = Instance.new("ParticleEmitter", RainBox)
		RainMistEmitter.Name = "NovaRainMist"
		RainMistEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
		RainMistEmitter.LightEmission = 0.35
		RainMistEmitter.Lifetime = NumberRange.new(1.5, 2.5)
		RainMistEmitter.Speed = NumberRange.new(2, 5)
		RainMistEmitter.SpreadAngle = Vector2.new(45, 45)
		RainMistEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 4.5), NumberSequenceKeypoint.new(0.5, 7.5), NumberSequenceKeypoint.new(1, 9.5) })
		RainMistEmitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.88), NumberSequenceKeypoint.new(1, 1) })
	end
	if not RainSplashBox or not RainSplashBox.Parent then
		RainSplashBox = Instance.new("Part", RainFolder)
		RainSplashBox.Name = "NovaRainSplashBox"
		RainSplashBox.Anchored = true
		RainSplashBox.CanCollide = false
		RainSplashBox.CanQuery = false
		RainSplashBox.CanTouch = false
		RainSplashBox.Transparency = 1
		RainSplashBox.Size = Vector3.new(36, 0.4, 36)

		RainSplashEmitter = Instance.new("ParticleEmitter", RainSplashBox)
		RainSplashEmitter.Name = "NovaRainSplashes"
		RainSplashEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		RainSplashEmitter.LightEmission = 0.85
		RainSplashEmitter.Lifetime = NumberRange.new(0.18, 0.36)
		RainSplashEmitter.Speed = NumberRange.new(6, 14)
		RainSplashEmitter.Acceleration = Vector3.new(0, -34, 0)
		RainSplashEmitter.SpreadAngle = Vector2.new(65, 65)
		RainSplashEmitter.EmissionDirection = Enum.NormalId.Top
		RainSplashEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.22), NumberSequenceKeypoint.new(0.6, 0.12), NumberSequenceKeypoint.new(1, 0) })
	end

	local rc = Config.Rain
	RainEmitter.Color = ColorSequence.new(col, Color3.new(1, 1, 1))
	RainEmitter.Rate = math.clamp(rc.Rate * 2.4, 40, 900)
	RainEmitter.Speed = NumberRange.new(rc.Speed * 0.9, rc.Speed * 1.15)
	RainEmitter.Acceleration = Vector3.new(rc.Wind * 2.4, -rc.Speed * 1.4, rc.Wind * 0.6)
	RainEmitter.EmissionDirection = Enum.NormalId.Bottom
	RainEmitter.Size = NumberSequence.new(math.clamp(rc.Size * 1.6, 0.06, 0.35))
	RainEmitter.Squash = NumberSequence.new(math.clamp(rc.Length * 1.35, 1.2, 6.5))
	local tr = math.clamp(rc.Transparency, 0, 0.85)
	RainEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, math.min(0.95, tr + 0.35)),
		NumberSequenceKeypoint.new(0.18, tr),
		NumberSequenceKeypoint.new(0.82, math.min(0.95, tr + 0.1)),
		NumberSequenceKeypoint.new(1, 1),
	})
	RainMistEmitter.Enabled = rc.Mist
	RainMistEmitter.Rate = rc.Mist and math.clamp(rc.Rate * 0.1, 6, 35) or 0
	RainMistEmitter.Color = ColorSequence.new(col)
	RainSplashEmitter.Enabled = rc.Splashes
	RainSplashEmitter.Rate = rc.Splashes and math.clamp(rc.Rate * 0.75, 20, 260) or 0
	RainSplashEmitter.Color = ColorSequence.new(Color3.new(1, 1, 1), col)

	local targetDrops = math.clamp(math.floor(rc.Rate * 0.48), 35, 150)
	while #RainDrops < targetDrops do
		local d = Instance.new("Part", RainFolder)
		d.Name = "RainStreak3D"
		d.Anchored = true
		d.CanCollide = false
		d.CanQuery = false
		d.CanTouch = false
		d.CastShadow = false
		d.Material = Enum.Material.Neon
		table.insert(RainDrops, { Part = d, Pos = Vector3.zero, SpeedMul = 0.85 + math.random() * 0.35, Active = false })
	end
	while #RainDrops > targetDrops do
		local rem = table.remove(RainDrops)
		if rem and rem.Part then rem.Part:Destroy() end
	end
end

local function UpdateRain(dt)
	if not Config.Rain.Enabled or Unloaded then
		if RainBox or #RainDrops > 0 or #RainRipples > 0 then DestroyRainVisuals() end
		return
	end
	local cam = Workspace.CurrentCamera
	if not cam then return end
	EnsureRainObjects()

	local rc = Config.Rain
	local col = GetRainColor()
	local camPos = cam.CFrame.Position
	local lookFlat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	lookFlat = lookFlat.Magnitude < 0.01 and Vector3.new(0, 0, -1) or lookFlat.Unit
	local centerPos = camPos + lookFlat * 14

	local char = LocalPlayer.Character
	RainRayParams.FilterDescendantsInstances = char and { EffectsFolder, char } or { EffectsFolder }

	local groundY = camPos.Y - 14
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local gHit = Workspace:Raycast(hrp and (hrp.Position + Vector3.new(0, 4, 0)) or (camPos + Vector3.new(0, 2, 0)), Vector3.new(0, -60, 0), RainRayParams)
	if gHit then groundY = gHit.Position.Y end

	RainBox.CFrame = CFrame.new(centerPos + Vector3.new(0, 28, 0))
	RainSplashBox.CFrame = CFrame.new(centerPos.X, groundY + 0.18, centerPos.Z)

	local vel = Vector3.new(rc.Wind, -rc.Speed, rc.Wind * 0.25)
	local dirUnit = vel.Unit
	local dropSize = Vector3.new(rc.Size, rc.Length, rc.Size)
	local dropTrans = math.clamp(rc.Transparency + 0.08, 0.08, 0.85)
	local splashBudget = 2

	for _, drop in ipairs(RainDrops) do
		if not drop.Active then
			local a, rad = math.random() * 6.283, 2 + math.random() * 44
			drop.Pos = Vector3.new(centerPos.X + math.cos(a) * rad, groundY + 6 + math.random() * 34, centerPos.Z + math.sin(a) * rad)
			drop.Active = true
		else
			drop.Pos += vel * (dt * drop.SpeedMul)
		end
		if drop.Pos.Y <= groundY + 0.4 then
			if rc.Splashes and splashBudget > 0 and math.random() < 0.45 then
				splashBudget -= 1
				local rHit = Workspace:Raycast(Vector3.new(drop.Pos.X, groundY + 12, drop.Pos.Z), Vector3.new(0, -28, 0), RainRayParams)
				SpawnRipple(rHit and rHit.Position or Vector3.new(drop.Pos.X, groundY, drop.Pos.Z), col)
			end
			local a, rad = math.random() * 6.283, 2 + math.random() * 44
			drop.Pos = Vector3.new(centerPos.X + math.cos(a) * rad, groundY + 28 + math.random() * 14, centerPos.Z + math.sin(a) * rad)
		end
		local p = drop.Part
		p.Color = col
		p.Transparency = dropTrans
		p.Size = dropSize
		p.CFrame = CFrame.lookAt(drop.Pos, drop.Pos + dirUnit) * CFrame.Angles(math.pi / 2, 0, 0)
	end

	for i = #RainRipples, 1, -1 do
		local rip = RainRipples[i]
		rip.Age += dt
		local alpha = rip.Age / rip.Life
		if alpha >= 1 or not rip.Part or not rip.Part.Parent then
			if rip.Part then rip.Part:Destroy() end
			table.remove(RainRipples, i)
		else
			local sz = 0.25 + rip.MaxSize * alpha
			rip.Part.Size = Vector3.new(0.03, sz, sz)
			rip.Part.Transparency = 0.3 + 0.7 * alpha
		end
	end
end

-- ============================================================================
-- OUTLINES & ESP ENGINE
-- ============================================================================
local ActiveHighlights, ActiveESPTags = {}, {}
local LastOutlineScan = 0

local function GetHealthColor(hum)
	if not hum or hum.MaxHealth <= 0 then return Color3.fromRGB(0, 255, 140) end
	local pct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
	if pct > 0.5 then return Color3.fromRGB(255, 225, 65):Lerp(Color3.fromRGB(65, 255, 145), (pct - 0.5) * 2) end
	return Color3.fromRGB(255, 65, 85):Lerp(Color3.fromRGB(255, 225, 65), pct * 2)
end

local function GetOutlineColor(model, hum, now)
	local attrCol = model:GetAttribute("HighlightColor")
	if typeof(attrCol) == "Color3" then return attrCol, attrCol end
	local mode, t = Config.Outlines.ColorMode, GetTheme()
	if mode == "Rainbow" then
		local c = Color3.fromHSV((now * 0.28) % 1, 0.92, 1)
		return c, c
	elseif mode == "Health" then
		local c = GetHealthColor(hum)
		return c, c
	elseif mode == "White" then return Color3.new(1, 1, 1), t.Accent
	elseif mode == "Crimson" then return Color3.fromRGB(255, 55, 88), Color3.fromRGB(255, 120, 95)
	elseif mode == "Cyan" then return Color3.fromRGB(65, 240, 255), Color3.fromRGB(115, 165, 255)
	else return t.Accent, t.Accent2 end
end

local function ClearAllOutlines()
	for model, data in pairs(ActiveHighlights) do
		if data.Highlight then data.Highlight:Destroy() end
		ActiveHighlights[model] = nil
	end
end

local function ClearAllESPTags()
	for model, data in pairs(ActiveESPTags) do
		if data.Gui then data.Gui:Destroy() end
		ActiveESPTags[model] = nil
	end
end

local function GatherOutlineTargets()
	local targets, out = {}, Config.Outlines
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local camPos = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or Vector3.zero

	if out.Players or Config.ESP.ShowNames then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and not (out.ExcludeTeammates and LocalPlayer.Team and plr.Team == LocalPlayer.Team) then
				local char = plr.Character
				if char and char.Parent then
					local hum = char:FindFirstChildOfClass("Humanoid")
					local root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
					if root and (not out.AliveOnly or (hum and hum.Health > 0)) then
						local dist = myRoot and (root.Position - myRoot.Position).Magnitude or (root.Position - camPos).Magnitude
						table.insert(targets, { Model = char, Humanoid = hum, Root = root, Name = plr.DisplayName, IsPlayer = true, Distance = dist })
					end
				end
			end
		end
	end
	if out.NPCs then
		local seen = {}
		for _, item in ipairs(targets) do seen[item.Model] = true end
		for _, tagged in ipairs(CollectionService:GetTagged("HighlightTarget")) do
			if tagged:IsA("Model") and not seen[tagged] and tagged ~= myChar then
				seen[tagged] = true
				local hum = tagged:FindFirstChildOfClass("Humanoid")
				local root = tagged:FindFirstChild("HumanoidRootPart") or tagged.PrimaryPart or tagged:FindFirstChildWhichIsA("BasePart")
				if root and (not out.AliveOnly or not hum or hum.Health > 0) then
					table.insert(targets, { Model = tagged, Humanoid = hum, Root = root, Name = tagged.Name, IsPlayer = false, Distance = (root.Position - camPos).Magnitude })
				end
			end
		end
		for _, obj in ipairs(Workspace:GetChildren()) do
			if obj:IsA("Model") and not seen[obj] and obj ~= myChar and obj ~= EffectsFolder then
				local hum = obj:FindFirstChildOfClass("Humanoid")
				if hum and not Players:GetPlayerFromCharacter(obj) then
					local root = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
					if root and (not out.AliveOnly or hum.Health > 0) then
						table.insert(targets, { Model = obj, Humanoid = hum, Root = root, Name = obj.Name, IsPlayer = false, Distance = (root.Position - camPos).Magnitude })
					end
				end
			end
		end
	end
	table.sort(targets, function(a, b) return a.Distance < b.Distance end)
	return targets
end

local function UpdateOutlinesAndESP(now, force)
	if Unloaded then return end
	local out, esp = Config.Outlines, Config.ESP
	local wantOutlines, wantESP = (out.Players or out.NPCs), esp.ShowNames
	if not wantOutlines and next(ActiveHighlights) then ClearAllOutlines() end
	if not wantESP and next(ActiveESPTags) then ClearAllESPTags() end
	if not wantOutlines and not wantESP then return end

	if wantOutlines and out.Pulse then
		local pulseAlpha = (math.sin(now * 3.8) + 1) * 0.5
		for model, data in pairs(ActiveHighlights) do
			if data.Highlight and data.Highlight.Parent and model.Parent then
				local c1, c2 = GetOutlineColor(model, data.Humanoid, now)
				local rich = c1:Lerp(c2, pulseAlpha)
				data.Highlight.OutlineColor = rich
				data.Highlight.FillColor = rich
				data.Highlight.FillTransparency = math.clamp(out.FillTransparency - 0.1 + pulseAlpha * 0.16, 0.15, 0.95)
				data.Highlight.OutlineTransparency = math.clamp(out.OutlineTransparency + pulseAlpha * 0.12, 0, 0.9)
			end
		end
	end

	if not force and (now - LastOutlineScan < 0.22) then return end
	LastOutlineScan = now

	local targets, keepHL, keepESP = GatherOutlineTargets(), {}, {}
	if wantOutlines then
		local hlCount = 0
		for _, tgt in ipairs(targets) do
			if (tgt.IsPlayer and out.Players) or (not tgt.IsPlayer and out.NPCs) then
				if hlCount >= out.MaxTargets then break end
				hlCount += 1
				keepHL[tgt.Model] = true
				local rec = ActiveHighlights[tgt.Model]
				local c1, c2 = GetOutlineColor(tgt.Model, tgt.Humanoid, now)
				if not rec or not rec.Highlight or not rec.Highlight.Parent then
					local hl = TrackInstance(Instance.new("Highlight"))
					hl.Name = "NovaOutlineHL"
					hl.Adornee = tgt.Model
					hl.Parent = tgt.Model
					rec = { Highlight = hl, Humanoid = tgt.Humanoid }
					ActiveHighlights[tgt.Model] = rec
				end
				rec.Humanoid = tgt.Humanoid
				rec.Highlight.DepthMode = out.DepthMode == "Occluded" and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
				if not out.Pulse then
					rec.Highlight.OutlineColor = c1
					rec.Highlight.FillColor = c2
					rec.Highlight.OutlineTransparency = out.OutlineTransparency
					rec.Highlight.FillTransparency = out.FillTransparency
				end
			end
		end
	end
	for m, rec in pairs(ActiveHighlights) do
		if not keepHL[m] or not m.Parent then
			if rec.Highlight then rec.Highlight:Destroy() end
			ActiveHighlights[m] = nil
		end
	end

	if wantESP then
		local espCount = 0
		for _, tgt in ipairs(targets) do
			if espCount >= esp.MaxTags then break end
			if tgt.Distance <= esp.MaxDistance then
				espCount += 1
				keepESP[tgt.Model] = true
				local rec = ActiveESPTags[tgt.Model]
				local head = tgt.Model:FindFirstChild("Head") or tgt.Root
				local c1, _ = GetOutlineColor(tgt.Model, tgt.Humanoid, now)
				if not rec or not rec.Gui or not rec.Gui.Parent then
					local bb = TrackInstance(Instance.new("BillboardGui"))
					bb.Name = "NovaESPTag"
					bb.AlwaysOnTop = true
					bb.Size = UDim2.new(0, 150, 0, 42)
					bb.StudsOffset = Vector3.new(0, 2.7, 0)
					bb.Adornee = head
					bb.Parent = head

					local bg = Instance.new("Frame", bb)
					bg.Size = UDim2.new(1, 0, 0, 24)
					bg.Position = UDim2.new(0.5, 0, 0, 2)
					bg.AnchorPoint = Vector2.new(0.5, 0)
					bg.BackgroundColor3 = Color3.fromRGB(10, 11, 18)
					bg.BackgroundTransparency = 0.22
					bg.BorderSizePixel = 0
					Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 7)
					local st = Instance.new("UIStroke", bg)
					st.Thickness = 1.2
					st.Transparency = 0.2
					local lbl = Instance.new("TextLabel", bg)
					lbl.Size = UDim2.new(1, -10, 1, 0)
					lbl.Position = UDim2.new(0, 5, 0, 0)
					lbl.BackgroundTransparency = 1
					lbl.Font = Enum.Font.GothamBold
					lbl.TextSize = 11
					lbl.RichText = true
					lbl.TextColor3 = Color3.new(1, 1, 1)

					local hpBack = Instance.new("Frame", bb)
					hpBack.Size = UDim2.new(0.75, 0, 0, 4)
					hpBack.Position = UDim2.new(0.125, 0, 0, 29)
					hpBack.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
					hpBack.BorderSizePixel = 0
					Instance.new("UICorner", hpBack).CornerRadius = UDim.new(1, 0)
					local hpFill = Instance.new("Frame", hpBack)
					hpFill.Size = UDim2.new(1, 0, 1, 0)
					hpFill.BorderSizePixel = 0
					Instance.new("UICorner", hpFill).CornerRadius = UDim.new(1, 0)

					rec = { Gui = bb, Stroke = st, Label = lbl, HpBack = hpBack, HpFill = hpFill }
					ActiveESPTags[tgt.Model] = rec
				end
				rec.Gui.Adornee = head
				rec.Stroke.Color = c1
				local distStr = esp.ShowDistance and string.format(' <font color="#A8B4D4">[%dm]</font>', math.floor(tgt.Distance)) or ""
				rec.Label.Text = tgt.Name .. distStr
				if esp.ShowHealth and tgt.Humanoid and tgt.Humanoid.MaxHealth > 0 then
					rec.HpBack.Visible = true
					rec.HpFill.Size = UDim2.new(math.clamp(tgt.Humanoid.Health / tgt.Humanoid.MaxHealth, 0, 1), 0, 1, 0)
					rec.HpFill.BackgroundColor3 = GetHealthColor(tgt.Humanoid)
				else
					rec.HpBack.Visible = false
				end
			end
		end
	end
	for m, rec in pairs(ActiveESPTags) do
		if not keepESP[m] or not m.Parent then
			if rec.Gui then rec.Gui:Destroy() end
			ActiveESPTags[m] = nil
		end
	end
end

-- ============================================================================
-- EXTRAS ENGINE (3D STAR, JUMP CIRCLES, ORBIT BALLS, HALO, TRAIL, BOKEH)
-- ============================================================================
local ExtrasFolder = TrackInstance(Instance.new("Folder"))
ExtrasFolder.Name = "NovaExtrasSystem"
ExtrasFolder.Parent = EffectsFolder

local StarRig, HaloRig, CharTrailObj, CamParticlePart
local OrbitNodes, ActiveJumpCircles = {}, {}
local ExtrasRayParams = RaycastParams.new()
ExtrasRayParams.FilterType = Enum.RaycastFilterType.Exclude

local function MakeNeonBeam(parent, att0, att1, col, width, trans)
	local b = Instance.new("Beam", parent)
	b.Attachment0 = att0
	b.Attachment1 = att1
	b.Color = ColorSequence.new(col)
	b.Width0 = width
	b.Width1 = width
	b.Transparency = NumberSequence.new(trans)
	b.LightEmission = 1
	b.LightInfluence = 0
	b.FaceCamera = true
	b.Segments = 1
	return b
end

local function DestroyFloorStar()
	if StarRig then StarRig.Anchor:Destroy() StarRig = nil end
end

local OUTER_SEGS = 64
local INNER_SEGS = 48

local function CreateFloorStar()
	DestroyFloorStar()
	local anchor = Instance.new("Part", ExtrasFolder)
	anchor.Name = "NovaFloorStar3D"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)

	local light = Instance.new("PointLight", anchor)
	light.Range = 14
	light.Brightness = 2.6

	local outerAtts, innerAtts, starAtts, tipNodes = {}, {}, {}, {}
	local outerCore, outerGlow, outerHalo, innerCore, innerGlow, starCore, starGlow, starHalo = {}, {}, {}, {}, {}, {}, {}, {}

	for i = 1, OUTER_SEGS do table.insert(outerAtts, Instance.new("Attachment", anchor)) end
	for i = 1, OUTER_SEGS do
		local a0, a1 = outerAtts[i], outerAtts[(i % OUTER_SEGS) + 1]
		table.insert(outerCore, MakeNeonBeam(anchor, a0, a1, Color3.new(1, 1, 1), 0.085, 0.02))
		table.insert(outerGlow, MakeNeonBeam(anchor, a0, a1, Color3.new(1, 1, 1), 0.36, 0.34))
		table.insert(outerHalo, MakeNeonBeam(anchor, a0, a1, Color3.new(1, 1, 1), 0.8, 0.68))
	end
	for i = 1, INNER_SEGS do table.insert(innerAtts, Instance.new("Attachment", anchor)) end
	for i = 1, INNER_SEGS do
		local a0, a1 = innerAtts[i], innerAtts[(i % INNER_SEGS) + 1]
		table.insert(innerCore, MakeNeonBeam(anchor, a0, a1, Color3.new(1, 1, 1), 0.065, 0.06))
		table.insert(innerGlow, MakeNeonBeam(anchor, a0, a1, Color3.new(1, 1, 1), 0.28, 0.40))
	end
	for i = 1, 5 do
		table.insert(starAtts, Instance.new("Attachment", anchor))
		local tip = Instance.new("Part", anchor)
		tip.Shape = Enum.PartType.Ball
		tip.Anchored = true
		tip.CanCollide = false
		tip.CanQuery = false
		tip.CanTouch = false
		tip.CastShadow = false
		tip.Material = Enum.Material.Neon
		tip.Size = Vector3.new(0.24, 0.24, 0.24)
		table.insert(tipNodes, tip)
	end
	for i = 1, 5 do
		local a0, a1 = starAtts[i], starAtts[((i + 1) % 5) + 1]
		table.insert(starCore, MakeNeonBeam(anchor, a0, a1, Color3.new(1, 1, 1), 0.095, 0.02))
		table.insert(starGlow, MakeNeonBeam(anchor, a0, a1, Color3.new(1, 1, 1), 0.4, 0.28))
		table.insert(starHalo, MakeNeonBeam(anchor, a0, a1, Color3.new(1, 1, 1), 0.88, 0.64))
	end

	local function makePE(tex, rate, spd, sz0, sz1, spread)
		local pe = Instance.new("ParticleEmitter", anchor)
		pe.Texture = tex
		pe.LightEmission = 1
		pe.Rate = rate
		pe.Lifetime = NumberRange.new(0.65, 1.3)
		pe.Speed = NumberRange.new(spd * 0.5, spd)
		pe.SpreadAngle = Vector2.new(spread, spread)
		pe.EmissionDirection = Enum.NormalId.Top
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, sz0), NumberSequenceKeypoint.new(0.5, sz1), NumberSequenceKeypoint.new(1, 0) })
		return pe
	end

	local pe1 = makePE("rbxasset://textures/particles/sparkles_main.dds", 95, 5.2, 0.38, 0.22, 26)
	local pe2 = makePE("", 85, 4.4, 0.14, 0.08, 36)
	local pe3 = makePE("rbxasset://textures/particles/smoke_main.dds", 38, 2.2, 0.9, 2.3, 80)
	pe3.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.88), NumberSequenceKeypoint.new(0.4, 0.58), NumberSequenceKeypoint.new(1, 1) })
	local pe4 = makePE("rbxasset://textures/particles/sparkles_main.dds", 55, 1.5, 0.05, 0.45, 180)

	StarRig = {
		Anchor = anchor, Light = light, OuterAtts = outerAtts, InnerAtts = innerAtts, StarAtts = starAtts, TipNodes = tipNodes,
		OuterCore = outerCore, OuterGlow = outerGlow, OuterHalo = outerHalo, InnerCore = innerCore, InnerGlow = innerGlow,
		StarCore = starCore, StarGlow = starGlow, StarHalo = starHalo, Emitters = { pe1, pe2, pe3, pe4 },
	}
end

local function SpawnJumpCircle(pos)
	local t, inten = GetTheme(), Config.Extras.JumpCircleIntensity
	local holder = Instance.new("Part", ExtrasFolder)
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.Transparency = 1
	holder.Size = Vector3.new(0.2, 0.2, 0.2)
	holder.CFrame = CFrame.new(pos)

	local pl = Instance.new("PointLight", holder)
	pl.Color = t.Accent
	pl.Range = 12
	pl.Brightness = 2.4 * inten

	local attsOut, attsIn, b1, b2, b3 = {}, {}, {}, {}, {}
	for i = 1, 24 do
		table.insert(attsOut, Instance.new("Attachment", holder))
		table.insert(attsIn, Instance.new("Attachment", holder))
	end
	for i = 1, 24 do
		local n = (i % 24) + 1
		table.insert(b1, MakeNeonBeam(holder, attsOut[i], attsOut[n], Color3.new(1, 1, 1), 0.08 * inten, 0))
		table.insert(b2, MakeNeonBeam(holder, attsOut[i], attsOut[n], t.Accent, 0.44 * inten, 0.25))
		table.insert(b3, MakeNeonBeam(holder, attsIn[i], attsIn[n], t.Accent2, 0.26 * inten, 0.2))
	end
	local burst = Instance.new("ParticleEmitter", holder)
	burst.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	burst.LightEmission = 1
	burst.Color = ColorSequence.new(Color3.new(1, 1, 1), t.Accent)
	burst.Speed = NumberRange.new(5, 11)
	burst.Lifetime = NumberRange.new(0.45, 0.8)
	burst.SpreadAngle = Vector2.new(85, 85)
	burst.EmissionDirection = Enum.NormalId.Top
	burst.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
	burst:Emit(math.floor(38 * inten))

	table.insert(ActiveJumpCircles, { Holder = holder, Light = pl, AttsOut = attsOut, AttsIn = attsIn, Beams = { b1, b2, b3 }, Age = 0, Life = 0.9 })
end

local function DestroyOrbitBalls()
	for _, n in ipairs(OrbitNodes) do if n.Core then n.Core:Destroy() end end
	table.clear(OrbitNodes)
end

local function EnsureOrbitBalls(count)
	while #OrbitNodes > count do
		local n = table.remove(OrbitNodes)
		if n and n.Core then n.Core:Destroy() end
	end
	while #OrbitNodes < count do
		local idx = #OrbitNodes + 1
		local core = Instance.new("Part", ExtrasFolder)
		core.Name = "NovaOrbitBall_" .. idx
		core.Shape = Enum.PartType.Ball
		core.Anchored = true
		core.CanCollide = false
		core.CanQuery = false
		core.CanTouch = false
		core.CastShadow = false
		core.Material = Enum.Material.Neon
		core.Size = Vector3.new(0.32, 0.32, 0.32)

		local shell = Instance.new("Part", core)
		shell.Shape = Enum.PartType.Ball
		shell.Anchored = true
		shell.CanCollide = false
		shell.CanQuery = false
		shell.CanTouch = false
		shell.CastShadow = false
		shell.Material = Enum.Material.Neon
		shell.Transparency = 0.4
		shell.Size = Vector3.new(0.64, 0.64, 0.64)

		local pl
		if idx % 2 == 1 then
			pl = Instance.new("PointLight", core)
			pl.Range = 9
			pl.Brightness = 2.0
		end

		local aT = Instance.new("Attachment", core) aT.Position = Vector3.new(0, 0.16, 0)
		local aB = Instance.new("Attachment", core) aB.Position = Vector3.new(0, -0.16, 0)
		local tCore = Instance.new("Trail", core)
		tCore.Attachment0 = aT tCore.Attachment1 = aB tCore.Lifetime = 0.52 tCore.MinLength = 0.05 tCore.LightEmission = 1
		tCore.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
		tCore.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(1, 1) })

		local wT = Instance.new("Attachment", core) wT.Position = Vector3.new(0, 0.34, 0)
		local wB = Instance.new("Attachment", core) wB.Position = Vector3.new(0, -0.34, 0)
		local tGlow = Instance.new("Trail", core)
		tGlow.Attachment0 = wT tGlow.Attachment1 = wB tGlow.Lifetime = 0.72 tGlow.MinLength = 0.05 tGlow.LightEmission = 1
		tGlow.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
		tGlow.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) })

		local spk = Instance.new("ParticleEmitter", core)
		spk.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		spk.LightEmission = 1 spk.Rate = 55 spk.Lifetime = NumberRange.new(0.45, 0.85) spk.Speed = NumberRange.new(0.5, 2.2) spk.SpreadAngle = Vector2.new(180, 180)
		spk.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.28), NumberSequenceKeypoint.new(1, 0) })

		local emb = Instance.new("ParticleEmitter", core)
		emb.Texture = "" emb.LightEmission = 1 emb.Rate = 42 emb.Lifetime = NumberRange.new(0.35, 0.7) emb.Speed = NumberRange.new(0.4, 1.8) emb.SpreadAngle = Vector2.new(180, 180)
		emb.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.11), NumberSequenceKeypoint.new(1, 0) })

		table.insert(OrbitNodes, { Core = core, Shell = shell, Light = pl, TrailCore = tCore, TrailGlow = tGlow, SparkPE = spk, EmberPE = emb })
	end
end

local function DestroyHalo() if HaloRig then HaloRig.Anchor:Destroy() HaloRig = nil end end
local function CreateHalo()
	DestroyHalo()
	local anchor = Instance.new("Part", ExtrasFolder)
	anchor.Name = "NovaHaloAnchor" anchor.Anchored = true anchor.CanCollide = false anchor.CanQuery = false anchor.CanTouch = false anchor.Transparency = 1
	local pl = Instance.new("PointLight", anchor) pl.Range = 7 pl.Brightness = 1.6
	local atts, glowBeams = {}, {}
	for i = 1, 18 do
		local a = Instance.new("Attachment", anchor)
		local ang = (i / 18) * 6.28318
		a.Position = Vector3.new(math.cos(ang) * 0.95, 0, math.sin(ang) * 0.95)
		table.insert(atts, a)
	end
	for i = 1, 18 do
		local a0, a1 = atts[i], atts[(i % 18) + 1]
		MakeNeonBeam(anchor, a0, a1, Color3.new(1, 1, 1), 0.06, 0)
		table.insert(glowBeams, MakeNeonBeam(anchor, a0, a1, Color3.new(1, 1, 1), 0.26, 0.3))
	end
	local pe = Instance.new("ParticleEmitter", anchor)
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds" pe.LightEmission = 1 pe.Rate = 28
	pe.Lifetime = NumberRange.new(0.5, 0.9) pe.Speed = NumberRange.new(0.4, 1.4) pe.SpreadAngle = Vector2.new(180, 180)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.22), NumberSequenceKeypoint.new(1, 0) })
	HaloRig = { Anchor = anchor, Light = pl, GlowBeams = glowBeams, Emitter = pe }
end

local function DestroyCharTrail()
	if CharTrailObj then
		for _, k in ipairs({ "Trail1", "A0", "A1", "PE" }) do if CharTrailObj[k] then CharTrailObj[k]:Destroy() end end
		CharTrailObj = nil
	end
end
local function DestroyCamParticles() if CamParticlePart then CamParticlePart:Destroy() CamParticlePart = nil end end

local function UpdateExtras(dt, now)
	if Unloaded then return end
	local ex, t = Config.Extras, GetTheme()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	ExtrasRayParams.FilterDescendantsInstances = char and { EffectsFolder, char } or { EffectsFolder }

	if ex.FloorStar and hrp then
		if not StarRig or not StarRig.Anchor.Parent then CreateFloorStar() end
		local hit = Workspace:Raycast(hrp.Position, Vector3.new(0, -14, 0), ExtrasRayParams)
		local floorY = hit and (hit.Position.Y + 0.08) or (hrp.Position.Y - 2.9)
		local basePos = Vector3.new(hrp.Position.X, floorY, hrp.Position.Z)
		local inten = ex.StarIntensity
		local sc = ex.StarScale * (1 + 0.03 * math.sin(now * 3.5))
		local rOut, rIn, rStar = 3.2 * sc, 1.65 * sc, 3.05 * sc
		local rot1, rot2 = now * ex.StarSpin, -now * ex.StarSpin * 0.72

		StarRig.Anchor.CFrame = CFrame.new(basePos)
		StarRig.Light.Color = t.Accent
		StarRig.Light.Brightness = (2.1 + 0.8 * math.sin(now * 5)) * inten
		StarRig.Light.Range = 11 * inten

		for i = 1, OUTER_SEGS do
			local ang = rot1 + ((i - 1) / OUTER_SEGS) * 6.2831853
			StarRig.OuterAtts[i].Position = Vector3.new(math.cos(ang) * rOut, 0.02, math.sin(ang) * rOut)
		end
		for i = 1, INNER_SEGS do
			local ang = rot2 + ((i - 1) / INNER_SEGS) * 6.2831853
			StarRig.InnerAtts[i].Position = Vector3.new(math.cos(ang) * rIn, 0.03, math.sin(ang) * rIn)
		end
		for i = 1, 5 do
			local ang = rot1 + (i - 1) * 1.256637
			local lp = Vector3.new(math.cos(ang) * rStar, 0.04, math.sin(ang) * rStar)
			StarRig.StarAtts[i].Position = lp
			local tip = StarRig.TipNodes[i]
			tip.Color = Color3.new(1, 1, 1):Lerp(t.Accent2, 0.45)
			tip.Size = Vector3.new(0.22, 0.22, 0.22) * (0.85 + 0.35 * math.sin(now * 6 + i)) * inten
			tip.CFrame = CFrame.new(basePos + lp)
		end
		local gCol, hCol = ColorSequence.new(t.Accent), ColorSequence.new(t.Accent2)
		for _, b in ipairs(StarRig.OuterCore) do b.Width0 = 0.085 * inten b.Width1 = 0.085 * inten end
		for _, b in ipairs(StarRig.OuterGlow) do b.Color = gCol b.Width0 = 0.36 * inten b.Width1 = 0.36 * inten end
		for _, b in ipairs(StarRig.OuterHalo) do b.Color = hCol b.Width0 = 0.78 * inten b.Width1 = 0.78 * inten end
		for _, b in ipairs(StarRig.InnerCore) do b.Width0 = 0.065 * inten b.Width1 = 0.065 * inten end
		for _, b in ipairs(StarRig.InnerGlow) do b.Color = hCol b.Width0 = 0.26 * inten b.Width1 = 0.26 * inten end
		for _, b in ipairs(StarRig.StarCore) do b.Width0 = 0.095 * inten b.Width1 = 0.095 * inten end
		for _, b in ipairs(StarRig.StarGlow) do b.Color = gCol b.Width0 = 0.4 * inten b.Width1 = 0.4 * inten end
		for _, b in ipairs(StarRig.StarHalo) do b.Color = hCol b.Width0 = 0.85 * inten b.Width1 = 0.85 * inten end
		StarRig.Emitters[1].Color = ColorSequence.new(Color3.new(1, 1, 1), t.Accent)
		StarRig.Emitters[1].Rate = math.clamp(95 * inten, 20, 220)
		StarRig.Emitters[2].Color = ColorSequence.new(t.Accent2, Color3.new(1, 1, 1))
		StarRig.Emitters[2].Rate = math.clamp(85 * inten, 20, 200)
		StarRig.Emitters[3].Color = gCol
		StarRig.Emitters[3].Rate = math.clamp(38 * inten, 10, 90)
		StarRig.Emitters[4].Color = ColorSequence.new(Color3.new(1, 1, 1), t.Accent2)
		StarRig.Emitters[4].Rate = math.clamp(55 * inten, 15, 140)
	elseif StarRig then
		DestroyFloorStar()
	end

	for i = #ActiveJumpCircles, 1, -1 do
		local jc = ActiveJumpCircles[i]
		jc.Age += dt
		local a = jc.Age / jc.Life
		if a >= 1 or not jc.Holder or not jc.Holder.Parent then
			if jc.Holder then jc.Holder:Destroy() end
			table.remove(ActiveJumpCircles, i)
		else
			local ease = 1 - (1 - a) ^ 3
			local rOut, rIn = 0.7 + ease * 5.2, 0.4 + ease * 3.5
			for k = 1, 24 do
				local ang = (k / 24) * 6.28318 + a * 1.4
				jc.AttsOut[k].Position = Vector3.new(math.cos(ang) * rOut, 0, math.sin(ang) * rOut)
				jc.AttsIn[k].Position = Vector3.new(math.cos(ang) * rIn, 0.04, math.sin(ang) * rIn)
			end
			jc.Light.Brightness = (1 - a) * 2.5 * ex.JumpCircleIntensity
			for _, grp in ipairs(jc.Beams) do
				for _, b in ipairs(grp) do b.Transparency = NumberSequence.new(math.clamp(a ^ 1.3, 0, 1)) end
			end
		end
	end

	if ex.OrbitBalls and hrp then
		EnsureOrbitBalls(ex.OrbitCount)
		local inten, count = ex.OrbitIntensity, #OrbitNodes
		for i, node in ipairs(OrbitNodes) do
			local phase = now * ex.OrbitSpeed + (i - 1) * (6.28318 / count)
			local tilt = math.sin(now * 1.3 + i * 0.9) * 0.95
			local rad = ex.OrbitRadius + math.sin(now * 2.5 + i) * 0.25
			local pos = hrp.Position + Vector3.new(math.cos(phase) * rad, 0.35 + math.sin(phase * 1.5 + i) * 1.15 + math.cos(phase) * tilt * 0.45, math.sin(phase) * rad)
			local c = (i % 2 == 0) and t.Accent2 or t.Accent
			node.Core.CFrame = CFrame.new(pos)
			node.Core.Color = Color3.new(1, 1, 1):Lerp(c, 0.35)
			node.Core.Size = Vector3.new(0.28, 0.28, 0.28) * (0.9 + 0.15 * inten)
			node.Shell.CFrame = CFrame.new(pos)
			node.Shell.Color = c
			node.Shell.Size = Vector3.new(0.62, 0.62, 0.62) * (0.85 + 0.22 * inten)
			if node.Light then node.Light.Color = c node.Light.Brightness = 1.9 * inten end
			node.TrailCore.Color = ColorSequence.new(Color3.new(1, 1, 1), c)
			node.TrailGlow.Color = ColorSequence.new(c, t.Accent2)
			node.SparkPE.Color = ColorSequence.new(Color3.new(1, 1, 1), c)
			node.SparkPE.Rate = math.clamp(55 * inten, 20, 140)
			node.EmberPE.Color = ColorSequence.new(c)
			node.EmberPE.Rate = math.clamp(42 * inten, 15, 110)
		end
	elseif #OrbitNodes > 0 then
		DestroyOrbitBalls()
	end

	if ex.HaloRing and head then
		if not HaloRig or not HaloRig.Anchor.Parent then CreateHalo() end
		HaloRig.Anchor.CFrame = CFrame.new(head.Position + Vector3.new(0, 1.32 + math.sin(now * 2.8) * 0.12, 0))
			* CFrame.Angles(math.rad(8) * math.sin(now * 1.7), now * 1.4, math.rad(8) * math.cos(now * 1.5))
		HaloRig.Light.Color = t.Accent
		for _, b in ipairs(HaloRig.GlowBeams) do b.Color = ColorSequence.new(t.Accent, t.Accent2) end
		HaloRig.Emitter.Color = ColorSequence.new(Color3.new(1, 1, 1), t.Accent)
	elseif HaloRig then
		DestroyHalo()
	end

	if ex.CharacterTrail and hrp then
		if not CharTrailObj or not CharTrailObj.A0 or CharTrailObj.A0.Parent ~= hrp then
			DestroyCharTrail()
			local a0 = Instance.new("Attachment", hrp) a0.Position = Vector3.new(0, 1.35, 0)
			local a1 = Instance.new("Attachment", hrp) a1.Position = Vector3.new(0, -1.35, 0)
			local t1 = Instance.new("Trail", hrp)
			t1.Attachment0 = a0 t1.Attachment1 = a1 t1.Lifetime = 0.65 t1.LightEmission = 1
			t1.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
			t1.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
			local pe = Instance.new("ParticleEmitter", hrp)
			pe.Texture = "rbxasset://textures/particles/sparkles_main.dds" pe.LightEmission = 1 pe.Rate = 32
			pe.Lifetime = NumberRange.new(0.45, 0.85) pe.Speed = NumberRange.new(0.6, 2.0) pe.SpreadAngle = Vector2.new(180, 180)
			pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0) })
			CharTrailObj = { Trail1 = t1, A0 = a0, A1 = a1, PE = pe }
		end
		CharTrailObj.Trail1.Color = ColorSequence.new(t.Accent, t.Accent2)
		CharTrailObj.PE.Color = ColorSequence.new(Color3.new(1, 1, 1), t.Accent)
	elseif CharTrailObj then
		DestroyCharTrail()
	end

	if ex.CameraParticles then
		local cam = Workspace.CurrentCamera
		if cam then
			if not CamParticlePart or not CamParticlePart.Parent then
				CamParticlePart = Instance.new("Part", ExtrasFolder)
				CamParticlePart.Name = "NovaCamParticles" CamParticlePart.Anchored = true CamParticlePart.CanCollide = false
				CamParticlePart.CanQuery = false CamParticlePart.CanTouch = false CamParticlePart.Transparency = 1
				CamParticlePart.Size = Vector3.new(34, 18, 34)
				local pe = Instance.new("ParticleEmitter", CamParticlePart)
				pe.Name = "Bokeh" pe.Texture = "rbxasset://textures/particles/sparkles_main.dds" pe.LightEmission = 1 pe.Rate = 48
				pe.Lifetime = NumberRange.new(2.2, 4.0) pe.Speed = NumberRange.new(0.6, 1.8) pe.SpreadAngle = Vector2.new(180, 180)
				pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.35, 0.32), NumberSequenceKeypoint.new(1, 0) })
			end
			CamParticlePart.CFrame = CFrame.new(cam.CFrame.Position)
			local pe = CamParticlePart:FindFirstChild("Bokeh")
			if pe then pe.Color = ColorSequence.new(Color3.new(1, 1, 1), t.Accent2) end
		end
	elseif CamParticlePart then
		DestroyCamParticles()
	end
end

local HumanoidConns = {}
local function HookCharacterEvents(char)
	for _, c in ipairs(HumanoidConns) do pcall(function() c:Disconnect() end) end
	table.clear(HumanoidConns)
	if not char then return end
	local hum = char:WaitForChild("Humanoid", 5)
	if not hum then return end
	table.insert(HumanoidConns, hum.StateChanged:Connect(function(_, newState)
		if Unloaded or not Config.Extras.JumpCircles then return end
		if newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Landed then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp then
				local hit = Workspace:Raycast(hrp.Position, Vector3.new(0, -10, 0), ExtrasRayParams)
				SpawnJumpCircle(hit and (hit.Position + Vector3.new(0, 0.08, 0)) or (hrp.Position - Vector3.new(0, 2.8, 0)))
			end
		end
	end))
end
if LocalPlayer.Character then task.spawn(HookCharacterEvents, LocalPlayer.Character) end
TrackConnection(LocalPlayer.CharacterAdded:Connect(function(char)
	task.spawn(HookCharacterEvents, char)
	task.delay(0.15, ApplyVisuals)
end))

-- ============================================================================
-- FPS & WORLD OPTIMIZATION
-- ============================================================================
local FpsJobToken = 0
local function IsIgnoredWorldInst(inst)
	if inst:IsDescendantOf(EffectsFolder) then return true end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and inst:IsDescendantOf(plr.Character) then return true end
	end
	return false
end

local function ApplyFPS()
	if Unloaded then return end
	FpsJobToken += 1
	local myToken, fps = FpsJobToken, Config.FPS
	Lighting.GlobalShadows = not fps.DisableShadows
	task.spawn(function()
		for i, obj in ipairs(Workspace:GetDescendants()) do
			if Unloaded or FpsJobToken ~= myToken then return end
			if not IsIgnoredWorldInst(obj) then
				if obj:IsA("BasePart") then
					if fps.SmoothPlastic then
						if not SavedBaseParts[obj] then SavedBaseParts[obj] = { Material = obj.Material } end
						obj.Material = Enum.Material.SmoothPlastic
					elseif SavedBaseParts[obj] then
						obj.Material = SavedBaseParts[obj].Material
						SavedBaseParts[obj] = nil
					end
				elseif obj:IsA("Texture") or obj:IsA("Decal") then
					if fps.RemoveTextures then
						if SavedTextures[obj] == nil then SavedTextures[obj] = obj.Transparency end
						obj.Transparency = 1
					elseif SavedTextures[obj] ~= nil then
						obj.Transparency = SavedTextures[obj]
						SavedTextures[obj] = nil
					end
				end
			end
			if i % 220 == 0 then task.wait() end
		end
		for _, eff in ipairs(Lighting:GetChildren()) do
			if eff:IsA("PostEffect") and eff.Name ~= "NovaBloom" and eff.Name ~= "NovaColorCorrection" then
				if fps.DisableMapPostFX then
					if SavedPostEffectsDisabled[eff] == nil then SavedPostEffectsDisabled[eff] = eff.Enabled end
					eff.Enabled = false
				elseif SavedPostEffectsDisabled[eff] ~= nil then
					eff.Enabled = SavedPostEffectsDisabled[eff]
					SavedPostEffectsDisabled[eff] = nil
				end
			end
		end
	end)
end

local function RestoreWorldFPS()
	FpsJobToken += 1
	Config.FPS.DisableShadows = false
	Config.FPS.RemoveTextures = false
	Config.FPS.SmoothPlastic = false
	Config.FPS.DisableMapPostFX = false
	Lighting.GlobalShadows = OrigLighting.GlobalShadows
	for obj, data in pairs(SavedBaseParts) do if obj and obj.Parent then pcall(function() obj.Material = data.Material end) end end
	table.clear(SavedBaseParts)
	for obj, tr in pairs(SavedTextures) do if obj and obj.Parent then pcall(function() obj.Transparency = tr end) end end
	table.clear(SavedTextures)
	for eff, en in pairs(SavedPostEffectsDisabled) do if eff and eff.Parent then pcall(function() eff.Enabled = en end) end end
	table.clear(SavedPostEffectsDisabled)
end

-- ============================================================================
-- MODULAR CLIENT HUD (CROSSHAIR REMOVED)
-- ============================================================================
local HudRoot = TrackInstance(Instance.new("Frame", HudGui))
HudRoot.Size = UDim2.new(1, 0, 1, 0)
HudRoot.BackgroundTransparency = 1
local HudScaleObj = Instance.new("UIScale", HudRoot)

local HudWidgets, DefaultHudPositions = {}, {}
local function MakeHudDraggable(frame, defaultPos)
	DefaultHudPositions[frame] = defaultPos
	frame.Position = defaultPos
	frame.Active = true
	local dragging, dragStart, startPos, dragInp = false, nil, nil, nil
	TrackConnection(frame.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true dragInp = inp dragStart = inp.Position startPos = frame.Position
			inp.Changed:Connect(function()
				if (inp.UserInputState == Enum.UserInputState.End or inp.UserInputState == Enum.UserInputState.Cancel) and dragInp == inp then dragging = false end
			end)
		end
	end))
	TrackConnection(UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - dragStart
			local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local sc = HudScaleObj.Scale
			frame.Position = UDim2.new(0, math.clamp(startPos.X.Offset + d.X / sc, 6, math.max(6, vp.X / sc - frame.AbsoluteSize.X / sc - 6)), 0, math.clamp(startPos.Y.Offset + d.Y / sc, 6, math.max(6, vp.Y / sc - frame.AbsoluteSize.Y / sc - 6)))
		end
	end))
	TrackConnection(UserInputService.InputEnded:Connect(function(inp) if inp == dragInp or inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end))
	TrackConnection(UserInputService.WindowFocusReleased:Connect(function() dragging = false end))
end

local function CreateHudCard(name, size, defaultPos)
	local f = Instance.new("Frame", HudRoot)
	f.Name = name f.Size = size f.BorderSizePixel = 0 f.Visible = false
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke", f) st.Thickness = 1.2 st.Transparency = 0.35
	MakeHudDraggable(f, defaultPos)
	HudWidgets[name] = { Frame = f, Stroke = st }
	return f, st
end

local WmFrame = CreateHudCard("Watermark", UDim2.new(0, 295, 0, 32), UDim2.new(0, 16, 0, 14))
local WmAccent = Instance.new("Frame", WmFrame) WmAccent.Size = UDim2.new(1, 0, 0, 2) WmAccent.BorderSizePixel = 0
local WmLabel = Instance.new("TextLabel", WmFrame) WmLabel.Size = UDim2.new(1, -18, 1, 0) WmLabel.Position = UDim2.new(0, 10, 0, 0)
WmLabel.BackgroundTransparency = 1 WmLabel.Font = Enum.Font.GothamBold WmLabel.TextSize = 12 WmLabel.TextXAlignment = Enum.TextXAlignment.Left

local ArrFrame = CreateHudCard("ArrayList", UDim2.new(0, 175, 0, 240), UDim2.new(0, 1060, 0, 14))
ArrFrame.BackgroundTransparency = 1 HudWidgets.ArrayList.Stroke.Transparency = 1
local ArrLayout = Instance.new("UIListLayout", ArrFrame)
ArrLayout.SortOrder = Enum.SortOrder.LayoutOrder ArrLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right ArrLayout.Padding = UDim.new(0, 4)

local SpdFrame = CreateHudCard("SpeedHud", UDim2.new(0, 140, 0, 36), UDim2.new(0, 16, 0, 56))
local SpdLabel = Instance.new("TextLabel", SpdFrame) SpdLabel.Size = UDim2.new(1, -16, 1, 0) SpdLabel.Position = UDim2.new(0, 8, 0, 0)
SpdLabel.BackgroundTransparency = 1 SpdLabel.Font = Enum.Font.GothamBold SpdLabel.TextSize = 13

local KeyFrame = CreateHudCard("Keystrokes", UDim2.new(0, 138, 0, 126), UDim2.new(0, 16, 0, 102))
KeyFrame.BackgroundTransparency = 1 HudWidgets.Keystrokes.Stroke.Transparency = 1
local KeyBtns = {}
for _, kd in ipairs({
	{ K = Enum.KeyCode.W, T = "W", P = UDim2.new(0, 47, 0, 0), S = UDim2.new(0, 44, 0, 38) },
	{ K = Enum.KeyCode.A, T = "A", P = UDim2.new(0, 0, 0, 42), S = UDim2.new(0, 44, 0, 38) },
	{ K = Enum.KeyCode.S, T = "S", P = UDim2.new(0, 47, 0, 42), S = UDim2.new(0, 44, 0, 38) },
	{ K = Enum.KeyCode.D, T = "D", P = UDim2.new(0, 94, 0, 42), S = UDim2.new(0, 44, 0, 38) },
	{ K = Enum.KeyCode.Space, T = "SPACE", P = UDim2.new(0, 0, 0, 84), S = UDim2.new(0, 138, 0, 34) },
}) do
	local kb = Instance.new("TextLabel", KeyFrame)
	kb.Position = kd.P kb.Size = kd.S kb.Font = Enum.Font.GothamBold kb.TextSize = 12 kb.Text = kd.T kb.BorderSizePixel = 0
	Instance.new("UICorner", kb).CornerRadius = UDim.new(0, 8)
	local ks = Instance.new("UIStroke", kb) ks.Thickness = 1.1
	KeyBtns[kd.K] = { Label = kb, Stroke = ks }
end

local MapFrame = CreateHudCard("Minimap", UDim2.new(0, 146, 0, 146), UDim2.new(0, 16, 0, 238))
MapFrame.ClipsDescendants = true
local MapCenterDot = Instance.new("Frame", MapFrame)
MapCenterDot.Size = UDim2.new(0, 7, 0, 7) MapCenterDot.AnchorPoint = Vector2.new(0.5, 0.5) MapCenterDot.Position = UDim2.new(0.5, 0, 0.5, 0) MapCenterDot.BorderSizePixel = 0
Instance.new("UICorner", MapCenterDot).CornerRadius = UDim.new(1, 0)
local MapDots = {}
for i = 1, 18 do
	local d = Instance.new("Frame", MapFrame)
	d.Size = UDim2.new(0, 5, 0, 5) d.AnchorPoint = Vector2.new(0.5, 0.5) d.BorderSizePixel = 0 d.Visible = false
	Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
	table.insert(MapDots, d)
end

local TgtFrame = CreateHudCard("TargetHud", UDim2.new(0, 224, 0, 66), UDim2.new(0, 174, 0, 56))
local TgtAvatar = Instance.new("ImageLabel", TgtFrame)
TgtAvatar.Size = UDim2.new(0, 44, 0, 44) TgtAvatar.Position = UDim2.new(0, 10, 0.5, 0) TgtAvatar.AnchorPoint = Vector2.new(0, 0.5)
TgtAvatar.BackgroundColor3 = Color3.fromRGB(22, 24, 34) TgtAvatar.BorderSizePixel = 0
Instance.new("UICorner", TgtAvatar).CornerRadius = UDim.new(1, 0)
local TgtName = Instance.new("TextLabel", TgtFrame)
TgtName.Position = UDim2.new(0, 64, 0, 10) TgtName.Size = UDim2.new(1, -74, 0, 18)
TgtName.BackgroundTransparency = 1 TgtName.Font = Enum.Font.GothamBold TgtName.TextSize = 13 TgtName.TextXAlignment = Enum.TextXAlignment.Left TgtName.TextTruncate = Enum.TextTruncate.AtEnd
local TgtInfo = Instance.new("TextLabel", TgtFrame)
TgtInfo.Position = UDim2.new(0, 64, 0, 27) TgtInfo.Size = UDim2.new(1, -74, 0, 14)
TgtInfo.BackgroundTransparency = 1 TgtInfo.Font = Enum.Font.Gotham TgtInfo.TextSize = 11 TgtInfo.TextXAlignment = Enum.TextXAlignment.Left
local TgtHpBack = Instance.new("Frame", TgtFrame)
TgtHpBack.Position = UDim2.new(0, 64, 0, 47) TgtHpBack.Size = UDim2.new(1, -76, 0, 6) TgtHpBack.BackgroundColor3 = Color3.fromRGB(25, 27, 38) TgtHpBack.BorderSizePixel = 0
Instance.new("UICorner", TgtHpBack).CornerRadius = UDim.new(1, 0)
local TgtHpFill = Instance.new("Frame", TgtHpBack) TgtHpFill.Size = UDim2.new(1, 0, 1, 0) TgtHpFill.BorderSizePixel = 0
Instance.new("UICorner", TgtHpFill).CornerRadius = UDim.new(1, 0)

local function ResetAllHudPositions()
	local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	DefaultHudPositions[ArrFrame] = UDim2.new(0, math.max(16, vp.X - 192), 0, 14)
	for f, pos in pairs(DefaultHudPositions) do f.Position = pos end
end
task.defer(ResetAllHudPositions)

local SmoothFPS, LastHudSlowTick, CachedTargetUserId = 60, 0, 0
local function UpdateHUD(now)
	if Unloaded then return end
	local t = GetTheme()
	HudRoot.Visible = not (Config.HUD.HideWhileMenuOpen and Config.MenuOpen)
	HudScaleObj.Scale = Config.HUD.Scale

	local tr = Config.HUD.Transparency
	for _, w in pairs(HudWidgets) do
		if w.Frame ~= ArrFrame and w.Frame ~= KeyFrame then
			w.Frame.BackgroundColor3 = t.Card w.Frame.BackgroundTransparency = tr w.Stroke.Color = t.Accent
		end
	end

	WmFrame.Visible = Config.HUD.Watermark
	if WmFrame.Visible then
		WmAccent.BackgroundColor3 = t.Accent WmLabel.TextColor3 = t.Text
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		WmLabel.Text = string.format("NOVA  |  %s  |  %d FPS  |  %dms", LocalPlayer.Name, math.floor(SmoothFPS + 0.5), ping)
	end

	SpdFrame.Visible = Config.HUD.SpeedHud
	if SpdFrame.Visible then
		local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		SpdLabel.TextColor3 = t.Text
		SpdLabel.Text = string.format("Speed: %.1f st/s", hrp and hrp.AssemblyLinearVelocity.Magnitude or 0)
	end

	KeyFrame.Visible = Config.HUD.Keystrokes
	if KeyFrame.Visible then
		for kc, kd in pairs(KeyBtns) do
			local down = UserInputService:IsKeyDown(kc)
			kd.Label.BackgroundColor3 = down and t.Accent or t.Card
			kd.Label.BackgroundTransparency = down and 0.1 or tr
			kd.Label.TextColor3 = down and Color3.new(1, 1, 1) or t.Text
			kd.Stroke.Color = down and t.Accent2 or t.Accent
		end
	end

	if now - LastHudSlowTick < 0.12 then return end
	LastHudSlowTick = now

	ArrFrame.Visible = Config.HUD.ArrayList
	if ArrFrame.Visible then
		for _, ch2 in ipairs(ArrFrame:GetChildren()) do if ch2:IsA("Frame") then ch2:Destroy() end end
		local active = {}
		if Config.Visuals.CustomFOV then table.insert(active, "CustomFOV") end
		if Config.Visuals.StretchEnabled then table.insert(active, "Stretch0.67") end
		if Config.Visuals.AssensiaSky then table.insert(active, "AssensiaSky") end
		if Config.Visuals.Bloom then table.insert(active, "NeonBloom") end
		if Config.Visuals.FogEnabled then table.insert(active, "ThemeFog") end
		if Config.Rain.Enabled then table.insert(active, "LiveRain") end
		if Config.Outlines.Players then table.insert(active, "PlayerOutlines") end
		if Config.Outlines.NPCs then table.insert(active, "NpcOutlines") end
		if Config.ESP.ShowNames then table.insert(active, "EspTags") end
		if Config.Extras.FloorStar then table.insert(active, "FloorStar3D") end
		if Config.Extras.OrbitBalls then table.insert(active, "OrbitBalls") end
		if Config.Extras.JumpCircles then table.insert(active, "JumpCircles") end
		if Config.Extras.HaloRing then table.insert(active, "HaloRing") end
		if Config.Extras.CharacterTrail then table.insert(active, "CharTrail") end
		table.sort(active, function(a, b) return #a > #b end)
		for i, modName in ipairs(active) do
			local pill = Instance.new("Frame", ArrFrame)
			pill.Size = UDim2.new(0, math.max(82, #modName * 8 + 20), 0, 22)
			pill.BackgroundColor3 = t.Card pill.BackgroundTransparency = tr pill.BorderSizePixel = 0 pill.LayoutOrder = i
			Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 6)
			local bar = Instance.new("Frame", pill) bar.Size = UDim2.new(0, 3, 1, 0) bar.Position = UDim2.new(1, -3, 0, 0)
			bar.BackgroundColor3 = (i % 2 == 0) and t.Accent2 or t.Accent bar.BorderSizePixel = 0
			local lbl = Instance.new("TextLabel", pill) lbl.Size = UDim2.new(1, -10, 1, 0) lbl.Position = UDim2.new(0, 4, 0, 0)
			lbl.BackgroundTransparency = 1 lbl.Font = Enum.Font.GothamBold lbl.TextSize = 11 lbl.TextColor3 = t.Text lbl.Text = modName
		end
	end

	MapFrame.Visible = Config.HUD.Minimap
	if MapFrame.Visible then
		MapCenterDot.BackgroundColor3 = Color3.new(1, 1, 1)
		local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local cam = Workspace.CurrentCamera
		local yaw = cam and math.atan2(-cam.CFrame.LookVector.X, -cam.CFrame.LookVector.Z) or 0
		local idx = 0
		if myRoot then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character then
					local r = plr.Character:FindFirstChild("HumanoidRootPart")
					if r then
						local rel = r.Position - myRoot.Position
						if Vector2.new(rel.X, rel.Z).Magnitude <= 180 and idx < #MapDots then
							idx += 1
							local rx = rel.X * math.cos(yaw) - rel.Z * math.sin(yaw)
							local rz = rel.X * math.sin(yaw) + rel.Z * math.cos(yaw)
							local dot = MapDots[idx]
							dot.Visible = true
							dot.Position = UDim2.new(math.clamp(0.5 + (rx / 180) * 0.45, 0.06, 0.94), 0, math.clamp(0.5 + (rz / 180) * 0.45, 0.06, 0.94), 0)
							dot.BackgroundColor3 = t.Accent2
						end
					end
				end
			end
		end
		for j = idx + 1, #MapDots do MapDots[j].Visible = false end
	end

	TgtFrame.Visible = Config.HUD.TargetHud
	if TgtFrame.Visible then
		local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local bestPlr, bestHum, bestDist = nil, nil, 150
		if myRoot then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character then
					local r = plr.Character:FindFirstChild("HumanoidRootPart")
					local h = plr.Character:FindFirstChildOfClass("Humanoid")
					if r and h and h.Health > 0 then
						local d = (r.Position - myRoot.Position).Magnitude
						if d < bestDist then bestDist = d bestPlr = plr bestHum = h end
					end
				end
			end
		end
		if bestPlr and bestHum then
			TgtName.TextColor3 = t.Text TgtInfo.TextColor3 = t.SubText
			TgtName.Text = bestPlr.DisplayName
			TgtInfo.Text = string.format("%dm  |  %d HP", math.floor(bestDist), math.floor(bestHum.Health))
			TgtHpFill.Size = UDim2.new(math.clamp(bestHum.Health / math.max(1, bestHum.MaxHealth), 0, 1), 0, 1, 0)
			TgtHpFill.BackgroundColor3 = GetHealthColor(bestHum)
			if CachedTargetUserId ~= bestPlr.UserId then
				CachedTargetUserId = bestPlr.UserId
				task.spawn(function()
					local ok, img = pcall(function()
						return Players:GetUserThumbnailAsync(bestPlr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
					end)
					if ok and img and TgtAvatar then TgtAvatar.Image = img end
				end)
			end
		else
			TgtName.TextColor3 = t.SubText TgtInfo.TextColor3 = t.SubText
			TgtName.Text = "No Target" TgtInfo.Text = "-- m  |  -- HP" TgtHpFill.Size = UDim2.new(0, 0, 1, 0) TgtAvatar.Image = "" CachedTargetUserId = 0
		end
	end
end

-- ============================================================================
-- PRESETS, DISABLE ALL & UNLOAD
-- ============================================================================
local SyncAllUIControls, ApplyTheme, UpdateActiveBadge = function() end, function() end, function() end

local function ApplyAllSystems()
	ApplyVisuals()
	ApplyFPS()
	UpdateOutlinesAndESP(os.clock(), true)
	UpdateActiveBadge()
end

local function DisableAllModules(silent)
	for _, tbl in ipairs({ Config.Visuals, Config.Outlines, Config.Extras }) do
		for k, val in pairs(tbl) do if type(val) == "boolean" then tbl[k] = false end end
	end
	for k, val in pairs(Config.HUD) do if type(val) == "boolean" and k ~= "HideWhileMenuOpen" then Config.HUD[k] = false end end
	Config.Rain.Enabled = false Config.ESP.ShowNames = false
	RestoreWorldFPS() ApplyVisuals() ClearAllOutlines() ClearAllESPTags()
	DestroyRainVisuals() DestroyFloorStar() DestroyOrbitBalls() DestroyHalo() DestroyCharTrail() DestroyCamParticles()
	for _, jc in ipairs(ActiveJumpCircles) do if jc.Holder then jc.Holder:Destroy() end end
	table.clear(ActiveJumpCircles)
	SyncAllUIControls() UpdateActiveBadge()
	if not silent then Notify(L(nil, "ToastDisabledAll")) end
end

local function ApplyPreset(name)
	DisableAllModules(true)
	if name == "Assensia Night" then
		Config.Theme = "Violet Dream"
		Config.Visuals.CustomFOV = true Config.Visuals.FOV = 102 Config.Visuals.AssensiaSky = true
		Config.Visuals.Bloom = true Config.Visuals.BloomIntensity = 1.25 Config.Visuals.ColorCorrection = true
		Config.Visuals.FogEnabled = true Config.Visuals.FogDensity = 0.28 Config.Visuals.TimeLock = true Config.Visuals.ClockTime = 22.0
		Config.Outlines.Players = true Config.Outlines.Pulse = true
		Config.Extras.FloorStar = true Config.Extras.OrbitBalls = true Config.Extras.JumpCircles = true Config.Extras.CharacterTrail = true
		Config.HUD.Watermark = true Config.HUD.ArrayList = true
	elseif name == "Showcase" then
		Config.Theme = "Rose Gold"
		Config.Visuals.CustomFOV = true Config.Visuals.FOV = 95 Config.Visuals.AssensiaSky = true Config.Visuals.Bloom = true Config.Visuals.BloomIntensity = 1.4
		Config.Rain.Enabled = true Config.Rain.ColorMode = "Realistic"
		Config.Extras.FloorStar = true Config.Extras.OrbitBalls = true Config.Extras.HaloRing = true Config.Extras.JumpCircles = true Config.Extras.CameraParticles = true
		Config.Outlines.Players = true Config.ESP.ShowNames = true Config.HUD.Watermark = true Config.HUD.TargetHud = true
	elseif name == "Legit" then
		Config.Theme = "Ocean"
		Config.Visuals.CustomFOV = true Config.Visuals.FOV = 85 Config.Visuals.StretchEnabled = true Config.Visuals.StretchRatio = 0.67
		Config.Outlines.Players = true Config.Outlines.DepthMode = "Occluded" Config.Outlines.FillTransparency = 0.78
		Config.HUD.Watermark = true Config.HUD.SpeedHud = true
	elseif name == "Potato FPS" then
		Config.Theme = "Emerald"
		Config.FPS.DisableShadows = true Config.FPS.RemoveTextures = true Config.FPS.SmoothPlastic = true Config.FPS.DisableMapPostFX = true
		Config.HUD.Watermark = true
	end
	ApplyTheme() ApplyAllSystems() SyncAllUIControls()
	Notify(L(nil, "ToastPreset") .. name)
end

local function UnloadAll()
	if Unloaded then return end
	Unloaded = true
	pcall(function() RunService:UnbindFromRenderStep("NovaVisuals_CameraStep") end)
	for _, c in ipairs(TrackedConnections) do pcall(function() c:Disconnect() end) end
	table.clear(TrackedConnections)
	for _, c in ipairs(HumanoidConns) do pcall(function() c:Disconnect() end) end
	table.clear(HumanoidConns)
	RestoreWorldFPS() ClearAllOutlines() ClearAllESPTags()
	DestroyRainVisuals() DestroyFloorStar() DestroyOrbitBalls() DestroyHalo() DestroyCharTrail() DestroyCamParticles()
	for _, jc in ipairs(ActiveJumpCircles) do if jc.Holder then jc.Holder:Destroy() end end
	table.clear(ActiveJumpCircles)
	for _, sky in ipairs(SavedOriginalSkies) do if sky and not sky.Parent then pcall(function() sky.Parent = Lighting end) end end
	for k, val in pairs(OrigLighting) do pcall(function() Lighting[k] = val end) end
	if Workspace.CurrentCamera then pcall(function() Workspace.CurrentCamera.FieldOfView = OriginalCameraFOV end) end
	for _, inst in ipairs(TrackedInstances) do if inst and inst.Parent then pcall(function() inst:Destroy() end) end end
	table.clear(TrackedInstances)
	_G.NovaVisualsUnload = nil
end
_G.NovaVisualsUnload = UnloadAll

-- ============================================================================
-- SLEEK ASSENSIA / REFERENCE EDITION MENU UI
-- ============================================================================
local MainFrame = TrackInstance(Instance.new("CanvasGroup", MainGui))
MainFrame.Name = "MainWindow" MainFrame.AnchorPoint = Vector2.new(0.5, 0.5) MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.new(0, Config.WindowWidth, 0, Config.WindowHeight) MainFrame.BorderSizePixel = 0
MainFrame.GroupTransparency = 1 MainFrame.Visible = false MainFrame.ClipsDescendants = true MainFrame.ZIndex = 10
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 18)
local MainStroke = Instance.new("UIStroke", MainFrame) MainStroke.Thickness = 1.15 MainStroke.Transparency = 0.45
local MainScale = Instance.new("UIScale", MainFrame) MainScale.Scale = 0.92

local BgLayer = Instance.new("Frame", MainFrame)
BgLayer.Size = UDim2.new(1, 0, 1, 0) BgLayer.BackgroundTransparency = 1 BgLayer.ClipsDescendants = true BgLayer.ZIndex = 1
local BlobTopLeft = Instance.new("Frame", BgLayer)
BlobTopLeft.Size = UDim2.new(0, 420, 0, 420) BlobTopLeft.Position = UDim2.new(0, -140, 0, -160) BlobTopLeft.BackgroundTransparency = 0.9 BlobTopLeft.BorderSizePixel = 0 BlobTopLeft.ZIndex = 1
Instance.new("UICorner", BlobTopLeft).CornerRadius = UDim.new(1, 0)
local BlobBotRight = Instance.new("Frame", BgLayer)
BlobBotRight.Size = UDim2.new(0, 360, 0, 360) BlobBotRight.Position = UDim2.new(1, -220, 1, -220) BlobBotRight.BackgroundTransparency = 0.92 BlobBotRight.BorderSizePixel = 0 BlobBotRight.ZIndex = 1
Instance.new("UICorner", BlobBotRight).CornerRadius = UDim.new(1, 0)

local MenuStars = {}
for i = 1, 18 do
	local st = Instance.new("Frame", BgLayer)
	local sz = math.random(2, 3)
	st.Size = UDim2.new(0, sz, 0, sz) st.Position = UDim2.new(math.random(), 0, math.random(), 0)
	st.BackgroundColor3 = Color3.new(1, 1, 1) st.BackgroundTransparency = 0.65 + math.random() * 0.25 st.BorderSizePixel = 0 st.ZIndex = 2
	Instance.new("UICorner", st).CornerRadius = UDim.new(1, 0)
	table.insert(MenuStars, { Obj = st, X = math.random(), Y = math.random(), SpdX = (math.random() - 0.5) * 0.015, SpdY = -0.008 - math.random() * 0.015, Phase = math.random() * 6.28 })
end

local Sidebar = Instance.new("Frame", MainFrame)
Sidebar.Size = UDim2.new(0, 184, 1, 0) Sidebar.BorderSizePixel = 0 Sidebar.BackgroundTransparency = 0.06 Sidebar.ZIndex = 3
local SideDivider = Instance.new("Frame", Sidebar)
SideDivider.Size = UDim2.new(0, 1, 1, 0) SideDivider.Position = UDim2.new(1, -1, 0, 0) SideDivider.BorderSizePixel = 0 SideDivider.BackgroundTransparency = 0.86 SideDivider.ZIndex = 4

local BrandBox = Instance.new("Frame", Sidebar)
BrandBox.Size = UDim2.new(1, 0, 0, 72) BrandBox.BackgroundTransparency = 1 BrandBox.ZIndex = 4
local LogoBadge = Instance.new("Frame", BrandBox)
LogoBadge.Size = UDim2.new(0, 38, 0, 38) LogoBadge.Position = UDim2.new(0, 16, 0.5, 0) LogoBadge.AnchorPoint = Vector2.new(0, 0.5) LogoBadge.BorderSizePixel = 0 LogoBadge.ZIndex = 5
Instance.new("UICorner", LogoBadge).CornerRadius = UDim.new(0, 11)
local LogoGrad = Instance.new("UIGradient", LogoBadge) LogoGrad.Rotation = 45
local LogoText = Instance.new("TextLabel", LogoBadge)
LogoText.Size = UDim2.new(1, 0, 1, 0) LogoText.BackgroundTransparency = 1 LogoText.Font = Enum.Font.GothamBlack LogoText.TextSize = 18 LogoText.TextColor3 = Color3.new(1, 1, 1) LogoText.Text = "N" LogoText.ZIndex = 6
local BrandTitle = Instance.new("TextLabel", BrandBox)
BrandTitle.Position = UDim2.new(0, 64, 0, 16) BrandTitle.Size = UDim2.new(1, -72, 0, 20) BrandTitle.BackgroundTransparency = 1 BrandTitle.Font = Enum.Font.GothamBlack BrandTitle.TextSize = 16 BrandTitle.TextXAlignment = Enum.TextXAlignment.Left BrandTitle.Text = "NOVA" BrandTitle.ZIndex = 5
local BrandSub = Instance.new("TextLabel", BrandBox)
BrandSub.Position = UDim2.new(0, 64, 0, 36) BrandSub.Size = UDim2.new(1, -72, 0, 14) BrandSub.BackgroundTransparency = 1 BrandSub.Font = Enum.Font.GothamBold BrandSub.TextSize = 9 BrandSub.TextXAlignment = Enum.TextXAlignment.Left BrandSub.Text = L(nil, "Subtitle") BrandSub.ZIndex = 5

local NavScroll = Instance.new("ScrollingFrame", Sidebar)
NavScroll.Position = UDim2.new(0, 10, 0, 78) NavScroll.Size = UDim2.new(1, -20, 1, -154) NavScroll.BackgroundTransparency = 1 NavScroll.BorderSizePixel = 0 NavScroll.ScrollBarThickness = 2 NavScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y NavScroll.CanvasSize = UDim2.new(0, 0, 0, 0) NavScroll.ZIndex = 4
local NavLayout = Instance.new("UIListLayout", NavScroll) NavLayout.SortOrder = Enum.SortOrder.LayoutOrder NavLayout.Padding = UDim.new(0, 4)
local ActiveIndicator = Instance.new("Frame", Sidebar)
ActiveIndicator.Size = UDim2.new(0, 3, 0, 20) ActiveIndicator.Position = UDim2.new(0, 12, 0, 86) ActiveIndicator.BorderSizePixel = 0 ActiveIndicator.ZIndex = 8
Instance.new("UICorner", ActiveIndicator).CornerRadius = UDim.new(1, 0)

local ProfileCard = Instance.new("Frame", Sidebar)
ProfileCard.Size = UDim2.new(1, -20, 0, 58) ProfileCard.Position = UDim2.new(0, 10, 1, -68) ProfileCard.BorderSizePixel = 0 ProfileCard.ZIndex = 4
Instance.new("UICorner", ProfileCard).CornerRadius = UDim.new(0, 12)
local ProfileStroke = Instance.new("UIStroke", ProfileCard) ProfileStroke.Thickness = 1 ProfileStroke.Transparency = 0.78
local AvatarImg = Instance.new("ImageLabel", ProfileCard)
AvatarImg.Size = UDim2.new(0, 36, 0, 36) AvatarImg.Position = UDim2.new(0, 10, 0.5, 0) AvatarImg.AnchorPoint = Vector2.new(0, 0.5) AvatarImg.BackgroundColor3 = Color3.fromRGB(25, 28, 40) AvatarImg.BorderSizePixel = 0 AvatarImg.ZIndex = 5
Instance.new("UICorner", AvatarImg).CornerRadius = UDim.new(1, 0)
local AvatarStroke = Instance.new("UIStroke", AvatarImg) AvatarStroke.Thickness = 1.3
task.spawn(function()
	local ok, url = pcall(function() return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
	if ok and url then AvatarImg.Image = url end
end)
local OnlineDot = Instance.new("Frame", ProfileCard)
OnlineDot.Size = UDim2.new(0, 9, 0, 9) OnlineDot.Position = UDim2.new(0, 38, 0, 38) OnlineDot.BackgroundColor3 = Color3.fromRGB(64, 232, 138) OnlineDot.BorderSizePixel = 0 OnlineDot.ZIndex = 6
Instance.new("UICorner", OnlineDot).CornerRadius = UDim.new(1, 0)
local ProfileName = Instance.new("TextLabel", ProfileCard)
ProfileName.Position = UDim2.new(0, 54, 0, 11) ProfileName.Size = UDim2.new(1, -60, 0, 17) ProfileName.BackgroundTransparency = 1 ProfileName.Font = Enum.Font.GothamBold ProfileName.TextSize = 12 ProfileName.TextXAlignment = Enum.TextXAlignment.Left ProfileName.TextTruncate = Enum.TextTruncate.AtEnd ProfileName.Text = LocalPlayer.DisplayName ProfileName.ZIndex = 5
local ProfileHandle = Instance.new("TextLabel", ProfileCard)
ProfileHandle.Position = UDim2.new(0, 54, 0, 29) ProfileHandle.Size = UDim2.new(1, -60, 0, 15) ProfileHandle.BackgroundTransparency = 1 ProfileHandle.Font = Enum.Font.Gotham ProfileHandle.TextSize = 10 ProfileHandle.TextXAlignment = Enum.TextXAlignment.Left ProfileHandle.TextTruncate = Enum.TextTruncate.AtEnd ProfileHandle.Text = "@" .. LocalPlayer.Name ProfileHandle.ZIndex = 5

local RightArea = Instance.new("Frame", MainFrame)
RightArea.Position = UDim2.new(0, 184, 0, 0) RightArea.Size = UDim2.new(1, -184, 1, 0) RightArea.BackgroundTransparency = 1 RightArea.ZIndex = 3
local TopBar = Instance.new("Frame", RightArea)
TopBar.Size = UDim2.new(1, 0, 0, 56) TopBar.BackgroundTransparency = 1 TopBar.ZIndex = 4
local TopTitle = Instance.new("TextLabel", TopBar)
TopTitle.Position = UDim2.new(0, 18, 0.5, 0) TopTitle.AnchorPoint = Vector2.new(0, 0.5) TopTitle.Size = UDim2.new(0, 145, 0, 24) TopTitle.BackgroundTransparency = 1 TopTitle.Font = Enum.Font.GothamBold TopTitle.TextSize = 16 TopTitle.TextXAlignment = Enum.TextXAlignment.Left TopTitle.Text = "Visuals" TopTitle.ZIndex = 5
local ActivePill = Instance.new("TextLabel", TopBar)
ActivePill.Position = UDim2.new(0, 142, 0.5, 0) ActivePill.AnchorPoint = Vector2.new(0, 0.5) ActivePill.Size = UDim2.new(0, 72, 0, 22) ActivePill.Font = Enum.Font.GothamBold ActivePill.TextSize = 10 ActivePill.BorderSizePixel = 0 ActivePill.ZIndex = 5
Instance.new("UICorner", ActivePill).CornerRadius = UDim.new(1, 0)

local SearchFrame = Instance.new("Frame", TopBar)
SearchFrame.AnchorPoint = Vector2.new(1, 0.5) SearchFrame.Position = UDim2.new(1, -56, 0.5, 0) SearchFrame.Size = UDim2.new(0, 198, 0, 32) SearchFrame.BorderSizePixel = 0 SearchFrame.ZIndex = 5
Instance.new("UICorner", SearchFrame).CornerRadius = UDim.new(1, 0)
local SearchStroke = Instance.new("UIStroke", SearchFrame) SearchStroke.Thickness = 1 SearchStroke.Transparency = 0.74
local SearchBox = Instance.new("TextBox", SearchFrame)
SearchBox.Position = UDim2.new(0, 14, 0, 0) SearchBox.Size = UDim2.new(1, -40, 1, 0) SearchBox.BackgroundTransparency = 1 SearchBox.Font = Enum.Font.GothamMedium SearchBox.TextSize = 11 SearchBox.TextXAlignment = Enum.TextXAlignment.Left SearchBox.ClearTextOnFocus = false SearchBox.Text = "" SearchBox.PlaceholderText = L(nil, "SearchPlaceholder") SearchBox.ZIndex = 6
local SearchClearBtn = Instance.new("TextButton", SearchFrame)
SearchClearBtn.AnchorPoint = Vector2.new(1, 0.5) SearchClearBtn.Position = UDim2.new(1, -6, 0.5, 0) SearchClearBtn.Size = UDim2.new(0, 20, 0, 20) SearchClearBtn.BackgroundTransparency = 1 SearchClearBtn.Font = Enum.Font.GothamBold SearchClearBtn.TextSize = 12 SearchClearBtn.Text = "x" SearchClearBtn.Visible = false SearchClearBtn.ZIndex = 6

local CloseBtn = Instance.new("TextButton", TopBar)
CloseBtn.AnchorPoint = Vector2.new(1, 0.5) CloseBtn.Position = UDim2.new(1, -16, 0.5, 0) CloseBtn.Size = UDim2.new(0, 30, 0, 30) CloseBtn.Font = Enum.Font.GothamBold CloseBtn.TextSize = 14 CloseBtn.Text = "-" CloseBtn.BorderSizePixel = 0 CloseBtn.ZIndex = 5
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)

local PresetBar = Instance.new("Frame", RightArea)
PresetBar.Position = UDim2.new(0, 16, 0, 56) PresetBar.Size = UDim2.new(1, -32, 0, 36) PresetBar.BackgroundTransparency = 1 PresetBar.ZIndex = 4
local PresetLayout = Instance.new("UIListLayout", PresetBar)
PresetLayout.FillDirection = Enum.FillDirection.Horizontal PresetLayout.VerticalAlignment = Enum.VerticalAlignment.Center PresetLayout.Padding = UDim.new(0, 8)
local PresetButtons = {}
for _, pk in ipairs({ { Id = "Assensia Night", Key = "PresetNight" }, { Id = "Showcase", Key = "PresetShowcase" }, { Id = "Legit", Key = "PresetLegit" }, { Id = "Potato FPS", Key = "PresetPotato" } }) do
	local pb = Instance.new("TextButton", PresetBar)
	pb.Size = UDim2.new(0, 118, 0, 28) pb.Font = Enum.Font.GothamBold pb.TextSize = 11 pb.Text = L(nil, pk.Key) pb.BorderSizePixel = 0 pb.AutoButtonColor = false pb.ZIndex = 5
	Instance.new("UICorner", pb).CornerRadius = UDim.new(1, 0)
	local ps = Instance.new("UIStroke", pb) ps.Thickness = 1 ps.Transparency = 0.72
	pb.MouseButton1Click:Connect(function() ApplyPreset(pk.Id) end)
	table.insert(PresetButtons, { Btn = pb, Stroke = ps, Key = pk.Key })
end

local ContentScroll = Instance.new("ScrollingFrame", RightArea)
ContentScroll.Position = UDim2.new(0, 16, 0, 98) ContentScroll.Size = UDim2.new(1, -32, 1, -112) ContentScroll.BackgroundTransparency = 1 ContentScroll.BorderSizePixel = 0 ContentScroll.ScrollBarThickness = 3 ContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y ContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0) ContentScroll.ZIndex = 4
local ContentLayout = Instance.new("UIListLayout", ContentScroll) ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder ContentLayout.Padding = UDim.new(0, 12)
local ContentPad = Instance.new("UIPadding", ContentScroll) ContentPad.PaddingBottom = UDim.new(0, 14) ContentPad.PaddingRight = UDim.new(0, 4)

local ResizeHandle = Instance.new("TextButton", MainFrame)
ResizeHandle.AnchorPoint = Vector2.new(1, 1) ResizeHandle.Position = UDim2.new(1, -4, 1, -4) ResizeHandle.Size = UDim2.new(0, 20, 0, 20)
ResizeHandle.BackgroundTransparency = 1 ResizeHandle.Text = "::" ResizeHandle.Font = Enum.Font.GothamBold ResizeHandle.TextSize = 11 ResizeHandle.ZIndex = 12

local ToggleOrb = TrackInstance(Instance.new("TextButton", MainGui))
ToggleOrb.Position = UDim2.new(0, 24, 0.5, -24) ToggleOrb.Size = UDim2.new(0, 48, 0, 48)
ToggleOrb.Font = Enum.Font.GothamBlack ToggleOrb.TextSize = 20 ToggleOrb.Text = "N" ToggleOrb.TextColor3 = Color3.new(1, 1, 1) ToggleOrb.BorderSizePixel = 0 ToggleOrb.AutoButtonColor = false ToggleOrb.ZIndex = 30
Instance.new("UICorner", ToggleOrb).CornerRadius = UDim.new(1, 0)
local OrbGrad = Instance.new("UIGradient", ToggleOrb) OrbGrad.Rotation = 45
local OrbStroke = Instance.new("UIStroke", ToggleOrb) OrbStroke.Thickness = 2 OrbStroke.Color = Color3.new(1, 1, 1) OrbStroke.Transparency = 0.55

local function SetMenuOpen(open)
	Config.MenuOpen = open
	if open then
		MainFrame.Visible = true MainScale.Scale = 0.92 MainFrame.GroupTransparency = 1
		SafeTween(MainScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
		SafeTween(MainFrame, TweenInfo.new(0.2), { GroupTransparency = 0 })
	else
		SafeTween(MainScale, TweenInfo.new(0.18), { Scale = 0.93 })
		SafeTween(MainFrame, TweenInfo.new(0.18), { GroupTransparency = 1 })
		task.delay(0.19, function() if not Config.MenuOpen and MainFrame then MainFrame.Visible = false end end)
	end
end

local function SetupDragWindow(handle)
	handle.Active = true
	local dragging, dragStart, startPos, dragInp = false, nil, nil, nil
	TrackConnection(handle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true dragInp = inp dragStart = inp.Position startPos = MainFrame.Position
			inp.Changed:Connect(function()
				if (inp.UserInputState == Enum.UserInputState.End or inp.UserInputState == Enum.UserInputState.Cancel) and dragInp == inp then dragging = false end
			end)
		end
	end))
	TrackConnection(UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - dragStart
			local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local hw, hh = MainFrame.AbsoluteSize.X * 0.5, MainFrame.AbsoluteSize.Y * 0.5
			MainFrame.Position = UDim2.new(0, math.clamp(startPos.X.Scale * vp.X + startPos.X.Offset + d.X, hw + 6, math.max(hw + 6, vp.X - hw - 6)), 0, math.clamp(startPos.Y.Scale * vp.Y + startPos.Y.Offset + d.Y, hh + 6, math.max(hh + 6, vp.Y - hh - 6)))
		end
	end))
	TrackConnection(UserInputService.InputEnded:Connect(function(inp) if inp == dragInp or inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end))
	TrackConnection(UserInputService.WindowFocusReleased:Connect(function() dragging = false end))
end
SetupDragWindow(TopBar)
SetupDragWindow(BrandBox)

do
	local resizing, rStart, rSize, rInp = false, nil, nil, nil
	TrackConnection(ResizeHandle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			resizing = true rInp = inp rStart = inp.Position rSize = Vector2.new(MainFrame.AbsoluteSize.X, MainFrame.AbsoluteSize.Y)
			inp.Changed:Connect(function()
				if (inp.UserInputState == Enum.UserInputState.End or inp.UserInputState == Enum.UserInputState.Cancel) and rInp == inp then resizing = false end
			end)
		end
	end))
	TrackConnection(UserInputService.InputChanged:Connect(function(inp)
		if resizing and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - rStart
			local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local nw, nh = math.clamp(rSize.X + d.X, 540, math.max(540, vp.X - 24)), math.clamp(rSize.Y + d.Y, 370, math.max(370, vp.Y - 24))
			Config.WindowWidth, Config.WindowHeight = nw, nh
			MainFrame.Size = UDim2.new(0, nw, 0, nh)
		end
	end))
	TrackConnection(UserInputService.InputEnded:Connect(function(inp) if inp == rInp or inp.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end end))
	TrackConnection(UserInputService.WindowFocusReleased:Connect(function() resizing = false end))
end

do
	local orbDrag, orbMoved, orbStart, orbPos, orbInp = false, false, nil, nil, nil
	TrackConnection(ToggleOrb.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			orbDrag = true orbMoved = false orbInp = inp orbStart = inp.Position orbPos = ToggleOrb.Position
			inp.Changed:Connect(function()
				if (inp.UserInputState == Enum.UserInputState.End or inp.UserInputState == Enum.UserInputState.Cancel) and orbInp == inp then
					orbDrag = false
					if not orbMoved then SetMenuOpen(not Config.MenuOpen) end
				end
			end)
		end
	end))
	TrackConnection(UserInputService.InputChanged:Connect(function(inp)
		if orbDrag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - orbStart
			if d.Magnitude > 6 then orbMoved = true end
			if orbMoved then
				local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
				ToggleOrb.Position = UDim2.new(0, math.clamp(orbPos.X.Scale * vp.X + orbPos.X.Offset + d.X, 8, math.max(8, vp.X - 56)), 0, math.clamp(orbPos.Y.Scale * vp.Y + orbPos.Y.Offset + d.Y, 8, math.max(8, vp.Y - 56)))
			end
		end
	end))
	TrackConnection(UserInputService.WindowFocusReleased:Connect(function() orbDrag = false end))
end
CloseBtn.MouseButton1Click:Connect(function() SetMenuOpen(false) end)

-- ============================================================================
-- TABS & CONTROLS
-- ============================================================================
local TabOrderList = {
	{ Id = "Visuals", Glyph = "V" }, { Id = "Rain", Glyph = "R" }, { Id = "Hud", Glyph = "H" }, { Id = "Outlines", Glyph = "O" },
	{ Id = "Extras", Glyph = "E" }, { Id = "FPS", Glyph = "F" }, { Id = "Settings", Glyph = "S" }, { Id = "Help", Glyph = "?" },
}
local CurrentTab = "Visuals"
local NavButtons, SectionsRegistry, ControlSyncCallbacks, ThemeCallbacks, LanguageCallbacks = {}, {}, {}, {}, {}

SyncAllUIControls = function() for _, fn in ipairs(ControlSyncCallbacks) do pcall(fn) end end
UpdateActiveBadge = function() ActivePill.Text = string.format("%d %s", CountActiveModules(), L(nil, "ActiveTag")) end

local function MoveIndicatorToTab(tabId)
	local nb = NavButtons[tabId]
	if not nb then return end
	task.defer(function()
		if not nb.Btn.Parent then return end
		SafeTween(ActiveIndicator, TweenInfo.new(0.22), { Position = UDim2.new(0, 12, 0, nb.Btn.AbsolutePosition.Y - Sidebar.AbsolutePosition.Y + (nb.Btn.AbsoluteSize.Y * 0.5) - 10) })
	end)
end

local function RefreshVisibility()
	local query = string.lower(SearchBox.Text or "")
	local searching = #query > 0
	SearchClearBtn.Visible = searching
	for _, sec in ipairs(SectionsRegistry) do
		if not searching then
			sec.Card.Visible = (sec.Tab == CurrentTab)
			for _, row in ipairs(sec.Rows) do row.Frame.Visible = true end
		else
			local anyVisible = false
			for _, row in ipairs(sec.Rows) do
				local match = string.find(string.lower(row.GetSearchText()), query, 1, true) ~= nil
				row.Frame.Visible = match
				if match then anyVisible = true end
			end
			sec.Card.Visible = anyVisible
		end
	end
	TopTitle.Text = searching and (L(nil, "SearchPlaceholder") .. " (" .. SearchBox.Text .. ")") or L("Tabs", CurrentTab)
end

local function SelectTab(tabId)
	CurrentTab = tabId
	local t = GetTheme()
	for id, nb in pairs(NavButtons) do
		local active = (id == tabId)
		SafeTween(nb.Btn, TweenInfo.new(0.18), { BackgroundTransparency = active and 0.14 or 0.92, BackgroundColor3 = active and t.CardHover or t.Card })
		SafeTween(nb.Label, TweenInfo.new(0.18), { TextColor3 = active and t.Text or t.SubText })
		SafeTween(nb.IconBg, TweenInfo.new(0.18), { BackgroundColor3 = active and t.Accent or t.Card })
		SafeTween(nb.IconLbl, TweenInfo.new(0.18), { TextColor3 = active and Color3.new(1, 1, 1) or t.SubText })
	end
	MoveIndicatorToTab(tabId)
	RefreshVisibility()
end

for idx, tabInfo in ipairs(TabOrderList) do
	local btn = Instance.new("TextButton", NavScroll)
	btn.Size = UDim2.new(1, 0, 0, 38) btn.BackgroundTransparency = 0.92 btn.BorderSizePixel = 0 btn.Text = "" btn.AutoButtonColor = false btn.LayoutOrder = idx btn.ZIndex = 5
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
	local iconBg = Instance.new("Frame", btn) iconBg.Size = UDim2.new(0, 24, 0, 24) iconBg.Position = UDim2.new(0, 12, 0.5, 0) iconBg.AnchorPoint = Vector2.new(0, 0.5) iconBg.BorderSizePixel = 0 iconBg.ZIndex = 6
	Instance.new("UICorner", iconBg).CornerRadius = UDim.new(0, 7)
	local iconLbl = Instance.new("TextLabel", iconBg) iconLbl.Size = UDim2.new(1, 0, 1, 0) iconLbl.BackgroundTransparency = 1 iconLbl.Font = Enum.Font.GothamBlack iconLbl.TextSize = 11 iconLbl.Text = tabInfo.Glyph iconLbl.ZIndex = 7
	local lbl = Instance.new("TextLabel", btn) lbl.Position = UDim2.new(0, 44, 0, 0) lbl.Size = UDim2.new(1, -50, 1, 0) lbl.BackgroundTransparency = 1 lbl.Font = Enum.Font.GothamBold lbl.TextSize = 12 lbl.TextXAlignment = Enum.TextXAlignment.Left lbl.Text = L("Tabs", tabInfo.Id) lbl.ZIndex = 6
	btn.MouseButton1Click:Connect(function() SelectTab(tabInfo.Id) end)
	btn.MouseEnter:Connect(function() if CurrentTab ~= tabInfo.Id then SafeTween(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.58 }) end end)
	btn.MouseLeave:Connect(function() if CurrentTab ~= tabInfo.Id then SafeTween(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.92 }) end end)
	NavButtons[tabInfo.Id] = { Btn = btn, IconBg = iconBg, IconLbl = iconLbl, Label = lbl, Id = tabInfo.Id }
end
TrackConnection(SearchBox:GetPropertyChangedSignal("Text"):Connect(RefreshVisibility))
SearchClearBtn.MouseButton1Click:Connect(function() SearchBox.Text = "" end)

local function CreateSection(tabId, titleKey, resetFn)
	local card = Instance.new("Frame", ContentScroll)
	card.Size = UDim2.new(1, 0, 0, 50) card.AutomaticSize = Enum.AutomaticSize.Y card.BorderSizePixel = 0 card.BackgroundTransparency = 0.16 card.LayoutOrder = #SectionsRegistry + 1 card.ZIndex = 5
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 13)
	local stroke = Instance.new("UIStroke", card) stroke.Thickness = 1 stroke.Transparency = 0.78
	local topAccent = Instance.new("Frame", card) topAccent.Size = UDim2.new(1, -28, 0, 2) topAccent.Position = UDim2.new(0, 14, 0, 0) topAccent.BorderSizePixel = 0 topAccent.BackgroundTransparency = 0.45 topAccent.ZIndex = 6
	local header = Instance.new("Frame", card) header.Size = UDim2.new(1, 0, 0, 38) header.BackgroundTransparency = 1 header.ZIndex = 6
	local titleLbl = Instance.new("TextLabel", header) titleLbl.Position = UDim2.new(0, 14, 0, 4) titleLbl.Size = UDim2.new(1, -90, 1, -4) titleLbl.BackgroundTransparency = 1 titleLbl.Font = Enum.Font.GothamBold titleLbl.TextSize = 13 titleLbl.TextXAlignment = Enum.TextXAlignment.Left titleLbl.Text = L("Sections", titleKey) titleLbl.ZIndex = 6
	local resetBtn
	if resetFn then
		resetBtn = Instance.new("TextButton", header)
		resetBtn.AnchorPoint = Vector2.new(1, 0.5) resetBtn.Position = UDim2.new(1, -12, 0.5, 2) resetBtn.Size = UDim2.new(0, 58, 0, 22)
		resetBtn.Font = Enum.Font.GothamBold resetBtn.TextSize = 10 resetBtn.Text = L("Controls", "ResetBtn") resetBtn.BorderSizePixel = 0 resetBtn.AutoButtonColor = false resetBtn.ZIndex = 6
		Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(1, 0)
		resetBtn.MouseButton1Click:Connect(function() resetFn() SyncAllUIControls() ApplyAllSystems() Notify(L(nil, "ToastReset")) end)
	end
	local body = Instance.new("Frame", card) body.Position = UDim2.new(0, 12, 0, 40) body.Size = UDim2.new(1, -24, 0, 0) body.AutomaticSize = Enum.AutomaticSize.Y body.BackgroundTransparency = 1 body.ZIndex = 6
	Instance.new("UIPadding", body).PaddingBottom = UDim.new(0, 12)
	local bl = Instance.new("UIListLayout", body) bl.SortOrder = Enum.SortOrder.LayoutOrder bl.Padding = UDim.new(0, 7)

	local secObj = { Tab = tabId, Card = card, Body = body, Rows = {} }
	table.insert(SectionsRegistry, secObj)
	table.insert(ThemeCallbacks, function(t)
		card.BackgroundColor3 = t.Card stroke.Color = t.Accent topAccent.BackgroundColor3 = t.Accent titleLbl.TextColor3 = t.Text
		if resetBtn then resetBtn.BackgroundColor3 = t.CardHover resetBtn.TextColor3 = t.SubText end
	end)
	table.insert(LanguageCallbacks, function()
		titleLbl.Text = L("Sections", titleKey)
		if resetBtn then resetBtn.Text = L("Controls", "ResetBtn") end
	end)
	return secObj
end

local function AddToggle(sec, textKey, getter, setter)
	local row = Instance.new("Frame", sec.Body)
	row.Size = UDim2.new(1, 0, 0, 38) row.BorderSizePixel = 0 row.BackgroundTransparency = 0.45 row.LayoutOrder = #sec.Rows + 1 row.ZIndex = 6
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9)
	local lbl = Instance.new("TextLabel", row)
	lbl.Position = UDim2.new(0, 12, 0, 0) lbl.Size = UDim2.new(1, -72, 1, 0) lbl.BackgroundTransparency = 1 lbl.Font = Enum.Font.GothamMedium lbl.TextSize = 12 lbl.TextXAlignment = Enum.TextXAlignment.Left lbl.Text = L("Controls", textKey) lbl.ZIndex = 7
	local pill = Instance.new("Frame", row)
	pill.AnchorPoint = Vector2.new(1, 0.5) pill.Position = UDim2.new(1, -10, 0.5, 0) pill.Size = UDim2.new(0, 42, 0, 22) pill.BorderSizePixel = 0 pill.ZIndex = 7
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
	local knob = Instance.new("Frame", pill)
	knob.AnchorPoint = Vector2.new(0, 0.5) knob.Size = UDim2.new(0, 16, 0, 16) knob.Position = UDim2.new(0, 3, 0.5, 0) knob.BackgroundColor3 = Color3.new(1, 1, 1) knob.BorderSizePixel = 0 knob.ZIndex = 8
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	local hit = Instance.new("TextButton", row) hit.Size = UDim2.new(1, 0, 1, 0) hit.BackgroundTransparency = 1 hit.Text = "" hit.ZIndex = 9

	local function refresh(anim)
		local t, on = GetTheme(), getter()
		local tc = on and t.Accent or Color3.fromRGB(36, 40, 58)
		local tp = on and UDim2.new(0, 23, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		if anim then
			SafeTween(pill, TweenInfo.new(0.16), { BackgroundColor3 = tc })
			SafeTween(knob, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = tp })
		else
			pill.BackgroundColor3 = tc knob.Position = tp
		end
		lbl.TextColor3 = on and t.Text or t.SubText row.BackgroundColor3 = t.Sidebar
	end
	hit.MouseButton1Click:Connect(function() setter(not getter()) refresh(true) UpdateActiveBadge() end)
	hit.MouseEnter:Connect(function() row.BackgroundColor3 = GetTheme().CardHover end)
	hit.MouseLeave:Connect(function() row.BackgroundColor3 = GetTheme().Sidebar end)
	table.insert(ControlSyncCallbacks, function() refresh(false) end)
	table.insert(ThemeCallbacks, function() refresh(false) end)
	table.insert(LanguageCallbacks, function() lbl.Text = L("Controls", textKey) end)
	table.insert(sec.Rows, { Frame = row, GetSearchText = function() return lbl.Text end })
	refresh(false)
end

local function AddSlider(sec, textKey, minV, maxV, step, getter, setter)
	local row = Instance.new("Frame", sec.Body)
	row.Size = UDim2.new(1, 0, 0, 54) row.BorderSizePixel = 0 row.BackgroundTransparency = 0.45 row.LayoutOrder = #sec.Rows + 1 row.ZIndex = 6
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9)
	local lbl = Instance.new("TextLabel", row)
	lbl.Position = UDim2.new(0, 12, 0, 6) lbl.Size = UDim2.new(1, -86, 0, 18) lbl.BackgroundTransparency = 1 lbl.Font = Enum.Font.GothamMedium lbl.TextSize = 12 lbl.TextXAlignment = Enum.TextXAlignment.Left lbl.Text = L("Controls", textKey) lbl.ZIndex = 7
	local valBadge = Instance.new("TextLabel", row)
	valBadge.AnchorPoint = Vector2.new(1, 0) valBadge.Position = UDim2.new(1, -12, 0, 6) valBadge.Size = UDim2.new(0, 56, 0, 18) valBadge.Font = Enum.Font.GothamBold valBadge.TextSize = 11 valBadge.BorderSizePixel = 0 valBadge.ZIndex = 7
	Instance.new("UICorner", valBadge).CornerRadius = UDim.new(1, 0)
	local track = Instance.new("Frame", row)
	track.Position = UDim2.new(0, 12, 0, 34) track.Size = UDim2.new(1, -24, 0, 6) track.BackgroundColor3 = Color3.fromRGB(34, 38, 55) track.BorderSizePixel = 0 track.Active = true track.ZIndex = 7
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local fill = Instance.new("Frame", track) fill.Size = UDim2.new(0.5, 0, 1, 0) fill.BorderSizePixel = 0 fill.ZIndex = 8
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	local thumb = Instance.new("Frame", track)
	thumb.AnchorPoint = Vector2.new(0.5, 0.5) thumb.Position = UDim2.new(0.5, 0, 0.5, 0) thumb.Size = UDim2.new(0, 14, 0, 14) thumb.BackgroundColor3 = Color3.new(1, 1, 1) thumb.BorderSizePixel = 0 thumb.ZIndex = 9
	Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)

	local function fmt(v)
		if step >= 1 then return tostring(math.floor(v + 0.5))
		elseif step >= 0.1 then return string.format("%.1f", v)
		else return string.format("%.2f", v) end
	end
	local function refresh()
		local t, v = GetTheme(), math.clamp(getter(), minV, maxV)
		local pct = (v - minV) / math.max(0.0001, maxV - minV)
		fill.Size = UDim2.new(pct, 0, 1, 0) fill.BackgroundColor3 = t.Accent thumb.Position = UDim2.new(pct, 0, 0.5, 0)
		valBadge.Text = fmt(v) valBadge.BackgroundColor3 = t.CardHover valBadge.TextColor3 = t.Accent2 lbl.TextColor3 = t.Text row.BackgroundColor3 = t.Sidebar
	end
	local function applyX(screenX)
		local pct = math.clamp((screenX - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		local raw = minV + (maxV - minV) * pct
		setter(math.clamp(math.floor(raw / step + 0.5) * step, minV, maxV))
		refresh()
	end
	local sliding, slideInp = false, nil
	TrackConnection(row.InputBegan:Connect(function(inp)
		if (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) and inp.Position.Y >= track.AbsolutePosition.Y - 14 then
			sliding = true slideInp = inp applyX(inp.Position.X)
			inp.Changed:Connect(function()
				if (inp.UserInputState == Enum.UserInputState.End or inp.UserInputState == Enum.UserInputState.Cancel) and slideInp == inp then sliding = false end
			end)
		end
	end))
	TrackConnection(UserInputService.InputChanged:Connect(function(inp)
		if sliding and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then applyX(inp.Position.X) end
	end))
	TrackConnection(UserInputService.InputEnded:Connect(function(inp) if inp == slideInp or inp.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end end))
	TrackConnection(UserInputService.WindowFocusReleased:Connect(function() sliding = false end))

	table.insert(ControlSyncCallbacks, refresh)
	table.insert(ThemeCallbacks, refresh)
	table.insert(LanguageCallbacks, function() lbl.Text = L("Controls", textKey) end)
	table.insert(sec.Rows, { Frame = row, GetSearchText = function() return lbl.Text end })
	refresh()
end

local function AddDropdown(sec, textKey, options, getter, setter)
	local holder = Instance.new("Frame", sec.Body)
	holder.Size = UDim2.new(1, 0, 0, 38) holder.AutomaticSize = Enum.AutomaticSize.Y holder.BackgroundTransparency = 1 holder.LayoutOrder = #sec.Rows + 1 holder.ZIndex = 6
	local row = Instance.new("TextButton", holder)
	row.Size = UDim2.new(1, 0, 0, 38) row.BorderSizePixel = 0 row.BackgroundTransparency = 0.45 row.Text = "" row.AutoButtonColor = false row.ZIndex = 7
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9)
	local lbl = Instance.new("TextLabel", row)
	lbl.Position = UDim2.new(0, 12, 0, 0) lbl.Size = UDim2.new(0.52, -12, 1, 0) lbl.BackgroundTransparency = 1 lbl.Font = Enum.Font.GothamMedium lbl.TextSize = 12 lbl.TextXAlignment = Enum.TextXAlignment.Left lbl.Text = L("Controls", textKey) lbl.ZIndex = 8
	local valLbl = Instance.new("TextLabel", row)
	valLbl.AnchorPoint = Vector2.new(1, 0.5) valLbl.Position = UDim2.new(1, -12, 0.5, 0) valLbl.Size = UDim2.new(0.45, 0, 0, 24) valLbl.Font = Enum.Font.GothamBold valLbl.TextSize = 11 valLbl.BorderSizePixel = 0 valLbl.ZIndex = 8
	Instance.new("UICorner", valLbl).CornerRadius = UDim.new(1, 0)
	local optList = Instance.new("Frame", holder)
	optList.Position = UDim2.new(0, 0, 0, 42) optList.Size = UDim2.new(1, 0, 0, 0) optList.AutomaticSize = Enum.AutomaticSize.Y optList.BackgroundTransparency = 0.2 optList.BorderSizePixel = 0 optList.Visible = false optList.ZIndex = 8
	Instance.new("UICorner", optList).CornerRadius = UDim.new(0, 9)
	Instance.new("UIListLayout", optList).Padding = UDim.new(0, 3)
	local olPad = Instance.new("UIPadding", optList) olPad.PaddingTop = UDim.new(0, 4) olPad.PaddingBottom = UDim.new(0, 4) olPad.PaddingLeft = UDim.new(0, 4) olPad.PaddingRight = UDim.new(0, 4)

	local optBtns = {}
	for _, opt in ipairs(options) do
		local ob = Instance.new("TextButton", optList)
		ob.Size = UDim2.new(1, 0, 0, 26) ob.BorderSizePixel = 0 ob.Font = Enum.Font.GothamBold ob.TextSize = 11 ob.Text = opt ob.AutoButtonColor = false ob.ZIndex = 9
		Instance.new("UICorner", ob).CornerRadius = UDim.new(0, 7)
		ob.MouseButton1Click:Connect(function() setter(opt) optList.Visible = false SyncAllUIControls() end)
		table.insert(optBtns, { Btn = ob, Opt = opt })
	end
	local function refresh()
		local t, cur = GetTheme(), getter()
		row.BackgroundColor3 = t.Sidebar lbl.TextColor3 = t.Text valLbl.BackgroundColor3 = t.CardHover valLbl.TextColor3 = t.Accent2
		valLbl.Text = cur .. (optList.Visible and "  ^" or "  v") optList.BackgroundColor3 = t.Sidebar
		for _, ob in ipairs(optBtns) do
			local active = (ob.Opt == cur)
			ob.Btn.BackgroundColor3 = active and t.Accent or t.Card
			ob.Btn.TextColor3 = active and Color3.new(1, 1, 1) or t.SubText
		end
	end
	row.MouseButton1Click:Connect(function() optList.Visible = not optList.Visible refresh() end)
	table.insert(ControlSyncCallbacks, refresh)
	table.insert(ThemeCallbacks, refresh)
	table.insert(LanguageCallbacks, function() lbl.Text = L("Controls", textKey) end)
	table.insert(sec.Rows, { Frame = holder, GetSearchText = function() return lbl.Text end })
	refresh()
end

local function AddButton(sec, textKey, accentStyle, onClick)
	local btn = Instance.new("TextButton", sec.Body)
	btn.Size = UDim2.new(1, 0, 0, 34) btn.BorderSizePixel = 0 btn.Font = Enum.Font.GothamBold btn.TextSize = 12 btn.Text = L("Controls", textKey) btn.AutoButtonColor = false btn.LayoutOrder = #sec.Rows + 1 btn.ZIndex = 6
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
	local stroke = Instance.new("UIStroke", btn) stroke.Thickness = 1 stroke.Transparency = 0.55
	local function refresh()
		local t = GetTheme()
		if accentStyle == "Danger" then btn.BackgroundColor3 = Color3.fromRGB(185, 42, 68) btn.TextColor3 = Color3.new(1, 1, 1) stroke.Color = Color3.fromRGB(255, 110, 130)
		elseif accentStyle == "Accent" then btn.BackgroundColor3 = t.Accent btn.TextColor3 = Color3.new(1, 1, 1) stroke.Color = t.Accent2
		else btn.BackgroundColor3 = t.CardHover btn.TextColor3 = t.Text stroke.Color = t.Accent end
	end
	btn.MouseButton1Click:Connect(function() onClick() UpdateActiveBadge() end)
	table.insert(ThemeCallbacks, refresh)
	table.insert(LanguageCallbacks, function() btn.Text = L("Controls", textKey) end)
	table.insert(sec.Rows, { Frame = btn, GetSearchText = function() return btn.Text end })
	refresh()
end

local function AddGuideCard(sec, index)
	local row = Instance.new("Frame", sec.Body)
	row.Size = UDim2.new(1, 0, 0, 36) row.AutomaticSize = Enum.AutomaticSize.Y row.BackgroundTransparency = 0.45 row.BorderSizePixel = 0 row.LayoutOrder = #sec.Rows + 1 row.ZIndex = 6
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
	local p = Instance.new("UIPadding", row) p.PaddingTop = UDim.new(0, 8) p.PaddingBottom = UDim.new(0, 8) p.PaddingLeft = UDim.new(0, 12) p.PaddingRight = UDim.new(0, 12)
	local lbl = Instance.new("TextLabel", row)
	lbl.Size = UDim2.new(1, 0, 0, 0) lbl.AutomaticSize = Enum.AutomaticSize.Y lbl.BackgroundTransparency = 1 lbl.Font = Enum.Font.Gotham lbl.TextSize = 11 lbl.TextWrapped = true lbl.TextXAlignment = Enum.TextXAlignment.Left lbl.ZIndex = 7
	local function refresh()
		local t = GetTheme()
		row.BackgroundColor3 = t.Sidebar lbl.TextColor3 = t.SubText
		lbl.Text = (Translations[Config.Language] or Translations.EN).GuideText[index] or ""
	end
	table.insert(ThemeCallbacks, refresh)
	table.insert(LanguageCallbacks, refresh)
	table.insert(sec.Rows, { Frame = row, GetSearchText = function() return lbl.Text end })
	refresh()
end

-- Populate All 8 Tabs (Crosshair removed, Stretch 0.67 added)
do
	local s1 = CreateSection("Visuals", "CameraView", function() Config.Visuals.CustomFOV = false Config.Visuals.FOV = 95 Config.Visuals.StretchEnabled = false Config.Visuals.StretchRatio = 0.67 end)
	AddToggle(s1, "CustomFOV", function() return Config.Visuals.CustomFOV end, function(v) Config.Visuals.CustomFOV = v ApplyVisuals() end)
	AddSlider(s1, "FOV", 50, 120, 1, function() return Config.Visuals.FOV end, function(v) Config.Visuals.FOV = v ApplyVisuals() end)
	AddToggle(s1, "StretchEnabled", function() return Config.Visuals.StretchEnabled end, function(v) Config.Visuals.StretchEnabled = v end)
	AddSlider(s1, "StretchRatio", 0.5, 1.0, 0.01, function() return Config.Visuals.StretchRatio end, function(v) Config.Visuals.StretchRatio = v end)

	local s2 = CreateSection("Visuals", "AtmosphereSky", function() Config.Visuals.AssensiaSky = false Config.Visuals.FogEnabled = false Config.Visuals.Fullbright = false Config.Visuals.TimeLock = false Config.Visuals.Bloom = false Config.Visuals.ColorCorrection = false end)
	AddToggle(s2, "AssensiaSky", function() return Config.Visuals.AssensiaSky end, function(v) Config.Visuals.AssensiaSky = v ApplyVisuals() end)
	AddToggle(s2, "FogEnabled", function() return Config.Visuals.FogEnabled end, function(v) Config.Visuals.FogEnabled = v ApplyVisuals() end)
	AddSlider(s2, "FogDensity", 0.05, 0.9, 0.05, function() return Config.Visuals.FogDensity end, function(v) Config.Visuals.FogDensity = v ApplyVisuals() end)
	AddSlider(s2, "FogEnd", 80, 1000, 20, function() return Config.Visuals.FogEnd end, function(v) Config.Visuals.FogEnd = v ApplyVisuals() end)
	AddToggle(s2, "Fullbright", function() return Config.Visuals.Fullbright end, function(v) Config.Visuals.Fullbright = v ApplyVisuals() end)
	AddToggle(s2, "TimeLock", function() return Config.Visuals.TimeLock end, function(v) Config.Visuals.TimeLock = v ApplyVisuals() end)
	AddSlider(s2, "ClockTime", 0, 24, 0.5, function() return Config.Visuals.ClockTime end, function(v) Config.Visuals.ClockTime = v ApplyVisuals() end)
	AddToggle(s2, "Bloom", function() return Config.Visuals.Bloom end, function(v) Config.Visuals.Bloom = v ApplyVisuals() end)
	AddSlider(s2, "BloomIntensity", 0.2, 3.0, 0.1, function() return Config.Visuals.BloomIntensity end, function(v) Config.Visuals.BloomIntensity = v ApplyVisuals() end)
	AddToggle(s2, "ColorCorrection", function() return Config.Visuals.ColorCorrection end, function(v) Config.Visuals.ColorCorrection = v ApplyVisuals() end)
	AddSlider(s2, "Saturation", -0.5, 1.0, 0.05, function() return Config.Visuals.Saturation end, function(v) Config.Visuals.Saturation = v ApplyVisuals() end)
	AddSlider(s2, "Contrast", -0.3, 0.8, 0.05, function() return Config.Visuals.Contrast end, function(v) Config.Visuals.Contrast = v ApplyVisuals() end)

	local r1 = CreateSection("Rain", "RainCore", function() Config.Rain.Enabled = false Config.Rain.ColorMode = "Realistic" Config.Rain.Rate = 220 Config.Rain.Speed = 64 end)
	AddToggle(r1, "RainEnabled", function() return Config.Rain.Enabled end, function(v) Config.Rain.Enabled = v end)
	AddDropdown(r1, "RainColorMode", { "Realistic", "Storm", "White", "Cyan", "Neon Purple", "Theme" }, function() return Config.Rain.ColorMode end, function(v) Config.Rain.ColorMode = v end)
	AddSlider(r1, "RainRate", 40, 400, 10, function() return Config.Rain.Rate end, function(v) Config.Rain.Rate = v end)
	AddSlider(r1, "RainSpeed", 25, 110, 5, function() return Config.Rain.Speed end, function(v) Config.Rain.Speed = v end)

	local r2 = CreateSection("Rain", "RainPhysics", function() Config.Rain.Size = 0.08 Config.Rain.Length = 2.6 Config.Rain.Wind = 8 Config.Rain.Transparency = 0.16 Config.Rain.Splashes = true Config.Rain.Mist = true end)
	AddSlider(r2, "RainSize", 0.04, 0.22, 0.01, function() return Config.Rain.Size end, function(v) Config.Rain.Size = v end)
	AddSlider(r2, "RainLength", 1.0, 5.5, 0.1, function() return Config.Rain.Length end, function(v) Config.Rain.Length = v end)
	AddSlider(r2, "RainWind", -35, 35, 1, function() return Config.Rain.Wind end, function(v) Config.Rain.Wind = v end)
	AddSlider(r2, "RainTransparency", 0.0, 0.75, 0.05, function() return Config.Rain.Transparency end, function(v) Config.Rain.Transparency = v end)
	AddToggle(r2, "RainSplashes", function() return Config.Rain.Splashes end, function(v) Config.Rain.Splashes = v end)
	AddToggle(r2, "RainMist", function() return Config.Rain.Mist end, function(v) Config.Rain.Mist = v end)

	local h1 = CreateSection("Hud", "ClientHud", function() Config.HUD.Watermark = false Config.HUD.ArrayList = false Config.HUD.Keystrokes = false Config.HUD.SpeedHud = false Config.HUD.Minimap = false Config.HUD.TargetHud = false Config.HUD.Scale = 1.0 Config.HUD.Transparency = 0.18 end)
	AddToggle(h1, "HudWatermark", function() return Config.HUD.Watermark end, function(v) Config.HUD.Watermark = v end)
	AddToggle(h1, "HudArrayList", function() return Config.HUD.ArrayList end, function(v) Config.HUD.ArrayList = v end)
	AddToggle(h1, "HudKeystrokes", function() return Config.HUD.Keystrokes end, function(v) Config.HUD.Keystrokes = v end)
	AddToggle(h1, "HudSpeed", function() return Config.HUD.SpeedHud end, function(v) Config.HUD.SpeedHud = v end)
	AddToggle(h1, "HudMinimap", function() return Config.HUD.Minimap end, function(v) Config.HUD.Minimap = v end)
	AddToggle(h1, "HudTarget", function() return Config.HUD.TargetHud end, function(v) Config.HUD.TargetHud = v end)
	AddToggle(h1, "HudHideMenu", function() return Config.HUD.HideWhileMenuOpen end, function(v) Config.HUD.HideWhileMenuOpen = v end)
	AddSlider(h1, "HudScale", 0.7, 1.5, 0.05, function() return Config.HUD.Scale end, function(v) Config.HUD.Scale = v end)
	AddSlider(h1, "HudTransparency", 0.0, 0.7, 0.05, function() return Config.HUD.Transparency end, function(v) Config.HUD.Transparency = v end)
	AddButton(h1, "HudReset", "Default", function() ResetAllHudPositions() Notify(L(nil, "ToastHudReset")) end)

	local o1 = CreateSection("Outlines", "Outlines", function() Config.Outlines.Players = false Config.Outlines.NPCs = false Config.Outlines.ColorMode = "Theme" Config.Outlines.Pulse = true Config.Outlines.OutlineTransparency = 0.0 Config.Outlines.FillTransparency = 0.56 ClearAllOutlines() end)
	AddToggle(o1, "OutlinesPlayers", function() return Config.Outlines.Players end, function(v) Config.Outlines.Players = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddToggle(o1, "OutlinesNPCs", function() return Config.Outlines.NPCs end, function(v) Config.Outlines.NPCs = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddDropdown(o1, "OutlinesColorMode", { "Theme", "Rainbow", "Health", "Crimson", "Cyan", "White" }, function() return Config.Outlines.ColorMode end, function(v) Config.Outlines.ColorMode = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddToggle(o1, "OutlinesPulse", function() return Config.Outlines.Pulse end, function(v) Config.Outlines.Pulse = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddSlider(o1, "OutlinesMax", 5, 50, 1, function() return Config.Outlines.MaxTargets end, function(v) Config.Outlines.MaxTargets = v end)
	AddSlider(o1, "OutlinesOutlineTrans", 0, 0.9, 0.05, function() return Config.Outlines.OutlineTransparency end, function(v) Config.Outlines.OutlineTransparency = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddSlider(o1, "OutlinesFillTrans", 0.1, 0.95, 0.05, function() return Config.Outlines.FillTransparency end, function(v) Config.Outlines.FillTransparency = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddDropdown(o1, "OutlinesDepthMode", { "AlwaysOnTop", "Occluded" }, function() return Config.Outlines.DepthMode end, function(v) Config.Outlines.DepthMode = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddToggle(o1, "OutlinesAliveOnly", function() return Config.Outlines.AliveOnly end, function(v) Config.Outlines.AliveOnly = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddToggle(o1, "OutlinesExcludeTeam", function() return Config.Outlines.ExcludeTeammates end, function(v) Config.Outlines.ExcludeTeammates = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddButton(o1, "OutlinesRefresh", "Accent", function() ClearAllOutlines() ClearAllESPTags() UpdateOutlinesAndESP(os.clock(), true) Notify(L(nil, "ToastRefreshed")) end)

	local o2 = CreateSection("Outlines", "EspTags", function() Config.ESP.ShowNames = false Config.ESP.ShowDistance = true Config.ESP.ShowHealth = true ClearAllESPTags() end)
	AddToggle(o2, "EspNames", function() return Config.ESP.ShowNames end, function(v) Config.ESP.ShowNames = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddToggle(o2, "EspDistance", function() return Config.ESP.ShowDistance end, function(v) Config.ESP.ShowDistance = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddToggle(o2, "EspHealth", function() return Config.ESP.ShowHealth end, function(v) Config.ESP.ShowHealth = v UpdateOutlinesAndESP(os.clock(), true) end)
	AddSlider(o2, "EspMaxTags", 4, 40, 2, function() return Config.ESP.MaxTags end, function(v) Config.ESP.MaxTags = v end)
	AddSlider(o2, "EspMaxDist", 80, 1000, 20, function() return Config.ESP.MaxDistance end, function(v) Config.ESP.MaxDistance = v end)

	local e1 = CreateSection("Extras", "StarAura", function() Config.Extras.FloorStar = false Config.Extras.StarScale = 1.15 Config.Extras.StarSpin = 1.5 Config.Extras.StarIntensity = 1.4 Config.Extras.JumpCircles = false Config.Extras.JumpCircleIntensity = 1.3 DestroyFloorStar() end)
	AddToggle(e1, "ExtrasFloorStar", function() return Config.Extras.FloorStar end, function(v) Config.Extras.FloorStar = v end)
	AddSlider(e1, "ExtrasStarScale", 0.6, 2.2, 0.05, function() return Config.Extras.StarScale end, function(v) Config.Extras.StarScale = v end)
	AddSlider(e1, "ExtrasStarSpin", 0.0, 5.0, 0.1, function() return Config.Extras.StarSpin end, function(v) Config.Extras.StarSpin = v end)
	AddSlider(e1, "ExtrasStarIntensity", 0.6, 2.5, 0.1, function() return Config.Extras.StarIntensity end, function(v) Config.Extras.StarIntensity = v end)
	AddToggle(e1, "ExtrasJumpCircles", function() return Config.Extras.JumpCircles end, function(v) Config.Extras.JumpCircles = v end)
	AddSlider(e1, "ExtrasJumpIntensity", 0.6, 2.5, 0.1, function() return Config.Extras.JumpCircleIntensity end, function(v) Config.Extras.JumpCircleIntensity = v end)

	local e2 = CreateSection("Extras", "OrbitsTrails", function() Config.Extras.OrbitBalls = false Config.Extras.OrbitCount = 7 Config.Extras.OrbitRadius = 3.4 Config.Extras.OrbitSpeed = 2.2 Config.Extras.OrbitIntensity = 1.4 Config.Extras.HaloRing = false Config.Extras.CharacterTrail = false Config.Extras.CameraParticles = false DestroyOrbitBalls() DestroyHalo() DestroyCharTrail() DestroyCamParticles() end)
	AddToggle(e2, "ExtrasOrbitBalls", function() return Config.Extras.OrbitBalls end, function(v) Config.Extras.OrbitBalls = v end)
	AddSlider(e2, "ExtrasOrbitCount", 2, 10, 1, function() return Config.Extras.OrbitCount end, function(v) Config.Extras.OrbitCount = v end)
	AddSlider(e2, "ExtrasOrbitRadius", 1.8, 6.5, 0.2, function() return Config.Extras.OrbitRadius end, function(v) Config.Extras.OrbitRadius = v end)
	AddSlider(e2, "ExtrasOrbitSpeed", 0.5, 6.0, 0.1, function() return Config.Extras.OrbitSpeed end, function(v) Config.Extras.OrbitSpeed = v end)
	AddSlider(e2, "ExtrasOrbitIntensity", 0.6, 2.5, 0.1, function() return Config.Extras.OrbitIntensity end, function(v) Config.Extras.OrbitIntensity = v end)
	AddToggle(e2, "ExtrasHaloRing", function() return Config.Extras.HaloRing end, function(v) Config.Extras.HaloRing = v end)
	AddToggle(e2, "ExtrasCharacterTrail", function() return Config.Extras.CharacterTrail end, function(v) Config.Extras.CharacterTrail = v end)
	AddToggle(e2, "ExtrasCameraParticles", function() return Config.Extras.CameraParticles end, function(v) Config.Extras.CameraParticles = v end)

	local f1 = CreateSection("FPS", "PerfOpt", function() RestoreWorldFPS() Notify(L(nil, "ToastWorldRestored")) end)
	AddToggle(f1, "FpsShadows", function() return Config.FPS.DisableShadows end, function(v) Config.FPS.DisableShadows = v ApplyFPS() end)
	AddToggle(f1, "FpsTextures", function() return Config.FPS.RemoveTextures end, function(v) Config.FPS.RemoveTextures = v ApplyFPS() end)
	AddToggle(f1, "FpsSmoothPlastic", function() return Config.FPS.SmoothPlastic end, function(v) Config.FPS.SmoothPlastic = v ApplyFPS() end)
	AddToggle(f1, "FpsMapPostFX", function() return Config.FPS.DisableMapPostFX end, function(v) Config.FPS.DisableMapPostFX = v ApplyFPS() end)
	AddButton(f1, "FpsLowPreset", "Accent", function() ApplyPreset("Potato FPS") end)
	AddButton(f1, "FpsRestore", "Default", function() RestoreWorldFPS() SyncAllUIControls() Notify(L(nil, "ToastWorldRestored")) end)

	local st1 = CreateSection("Settings", "Appearance", nil)
	AddDropdown(st1, "ThemeSelect", ThemeOrder, function() return Config.Theme end, function(v) Config.Theme = v ApplyTheme() ApplyVisuals() UpdateOutlinesAndESP(os.clock(), true) end)
	AddDropdown(st1, "LangSelect", { "EN", "DE", "RU" }, function() return Config.Language end, function(v)
		Config.Language = v
		for _, fn in ipairs(LanguageCallbacks) do pcall(fn) end
		for _, nb in pairs(NavButtons) do nb.Label.Text = L("Tabs", nb.Id) end
		for _, pb in ipairs(PresetButtons) do pb.Btn.Text = L(nil, pb.Key) end
		BrandSub.Text = L(nil, "Subtitle") SearchBox.PlaceholderText = L(nil, "SearchPlaceholder")
		RefreshVisibility() UpdateActiveBadge()
	end)
	AddButton(st1, "WinPresetSmall", "Default", function() Config.WindowWidth, Config.WindowHeight = 620, 430 MainFrame.Size = UDim2.new(0, 620, 0, 430) end)
	AddButton(st1, "WinPresetMed", "Default", function() Config.WindowWidth, Config.WindowHeight = 760, 500 MainFrame.Size = UDim2.new(0, 760, 0, 500) end)
	AddButton(st1, "WinPresetLarge", "Default", function() Config.WindowWidth, Config.WindowHeight = 880, 580 MainFrame.Size = UDim2.new(0, 880, 0, 580) end)
	AddButton(st1, "ResetWindowPos", "Default", function() MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0) MainFrame.Size = UDim2.new(0, 760, 0, 500) ToggleOrb.Position = UDim2.new(0, 24, 0.5, -24) end)

	local st2 = CreateSection("Settings", "DangerZone", nil)
	AddButton(st2, "DisableAll", "Accent", function() DisableAllModules(false) end)
	AddButton(st2, "UnloadBtn", "Danger", function() UnloadAll() end)

	local g1 = CreateSection("Help", "Guide", nil)
	for i = 1, 6 do AddGuideCard(g1, i) end
	local g2 = CreateSection("Help", "Credits", nil)
	local cred = Instance.new("TextLabel", g2.Body)
	cred.Size = UDim2.new(1, 0, 0, 32) cred.BackgroundTransparency = 1 cred.Font = Enum.Font.GothamBold cred.TextSize = 12
	cred.Text = string.format("%s %s  |  Creator: %s  |  Roblox: %s", METADATA.Name, METADATA.Version, METADATA.Creator, METADATA.Roblox) cred.ZIndex = 7
	table.insert(ThemeCallbacks, function(t) cred.TextColor3 = t.Accent2 end)
	table.insert(g2.Rows, { Frame = cred, GetSearchText = function() return cred.Text end })
end

ApplyTheme = function()
	local t = GetTheme()
	pcall(function()
		MainFrame.BackgroundColor3 = t.Bg MainStroke.Color = t.Accent
		BlobTopLeft.BackgroundColor3 = t.Accent BlobBotRight.BackgroundColor3 = t.Accent2
		Sidebar.BackgroundColor3 = t.Sidebar SideDivider.BackgroundColor3 = t.Accent
		LogoGrad.Color = ColorSequence.new(t.Accent, t.Accent2) BrandTitle.TextColor3 = t.Text BrandSub.TextColor3 = t.Accent2
		ActiveIndicator.BackgroundColor3 = t.Accent ProfileCard.BackgroundColor3 = t.Card ProfileStroke.Color = t.Accent AvatarStroke.Color = t.Accent
		ProfileName.TextColor3 = t.Text ProfileHandle.TextColor3 = t.SubText TopTitle.TextColor3 = t.Text
		ActivePill.BackgroundColor3 = t.CardHover ActivePill.TextColor3 = t.Accent2
		SearchFrame.BackgroundColor3 = t.Card SearchStroke.Color = t.Accent SearchBox.TextColor3 = t.Text SearchBox.PlaceholderColor3 = t.SubText SearchClearBtn.TextColor3 = t.SubText
		CloseBtn.BackgroundColor3 = t.CardHover CloseBtn.TextColor3 = t.Text ResizeHandle.TextColor3 = t.Accent2
		OrbGrad.Color = ColorSequence.new(t.Accent, t.Accent2)
		for _, pb in ipairs(PresetButtons) do pb.Btn.BackgroundColor3 = t.Card pb.Btn.TextColor3 = t.Text pb.Stroke.Color = t.Accent end
		for _, fn in ipairs(ThemeCallbacks) do pcall(fn, t) end
	end)
	SelectTab(CurrentTab)
end

-- ============================================================================
-- STARTUP LANGUAGE OVERLAY (DE / EN / RU, NO FLAG EMOJIS)
-- ============================================================================
local function ShowStartupOverlay()
	local t = GetTheme()
	local overlay = TrackInstance(Instance.new("Frame", MainGui))
	overlay.Size = UDim2.new(1, 0, 1, 0) overlay.BackgroundColor3 = Color3.fromRGB(6, 7, 12) overlay.BackgroundTransparency = 0.25 overlay.BorderSizePixel = 0 overlay.ZIndex = 50
	local card = Instance.new("Frame", overlay)
	card.AnchorPoint = Vector2.new(0.5, 0.5) card.Position = UDim2.new(0.5, 0, 0.5, 0) card.Size = UDim2.new(0, 360, 0, 210)
	card.BackgroundColor3 = t.Card card.BorderSizePixel = 0 card.ZIndex = 51
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 16)
	local cs = Instance.new("UIStroke", card) cs.Color = t.Accent cs.Thickness = 1.5 cs.Transparency = 0.3

	local badge = Instance.new("TextLabel", card)
	badge.AnchorPoint = Vector2.new(0.5, 0) badge.Position = UDim2.new(0.5, 0, 0, 18) badge.Size = UDim2.new(0, 44, 0, 44)
	badge.BackgroundColor3 = t.Accent badge.Font = Enum.Font.GothamBlack badge.TextSize = 20 badge.TextColor3 = Color3.new(1, 1, 1) badge.Text = "N" badge.BorderSizePixel = 0 badge.ZIndex = 52
	Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 12)

	local title = Instance.new("TextLabel", card)
	title.Position = UDim2.new(0, 16, 0, 72) title.Size = UDim2.new(1, -32, 0, 22) title.BackgroundTransparency = 1 title.Font = Enum.Font.GothamBold title.TextSize = 16 title.TextColor3 = t.Text title.Text = "NOVA VISUALS" title.ZIndex = 52
	local sub = Instance.new("TextLabel", card)
	sub.Position = UDim2.new(0, 16, 0, 95) sub.Size = UDim2.new(1, -32, 0, 18) sub.BackgroundTransparency = 1 sub.Font = Enum.Font.Gotham sub.TextSize = 11 sub.TextColor3 = t.SubText sub.Text = "Select interface language  |  DE / EN / RU" sub.ZIndex = 52

	local btnRow = Instance.new("Frame", card)
	btnRow.Position = UDim2.new(0, 24, 0, 134) btnRow.Size = UDim2.new(1, -48, 0, 44) btnRow.BackgroundTransparency = 1 btnRow.ZIndex = 52
	local rowLayout = Instance.new("UIListLayout", btnRow)
	rowLayout.FillDirection = Enum.FillDirection.Horizontal rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center rowLayout.Padding = UDim.new(0, 12)

	for _, lang in ipairs({ "DE", "EN", "RU" }) do
		local b = Instance.new("TextButton", btnRow)
		b.Size = UDim2.new(0, 92, 0, 42) b.BackgroundColor3 = t.CardHover b.Font = Enum.Font.GothamBlack b.TextSize = 14 b.TextColor3 = t.Text b.Text = lang b.BorderSizePixel = 0 b.AutoButtonColor = false b.ZIndex = 53
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
		local bs = Instance.new("UIStroke", b) bs.Color = t.Accent bs.Thickness = 1.2 bs.Transparency = 0.45
		b.MouseEnter:Connect(function() SafeTween(b, TweenInfo.new(0.14), { BackgroundColor3 = t.Accent }) end)
		b.MouseLeave:Connect(function() SafeTween(b, TweenInfo.new(0.14), { BackgroundColor3 = t.CardHover }) end)
		b.MouseButton1Click:Connect(function()
			Config.Language = lang
			for _, fn in ipairs(LanguageCallbacks) do pcall(fn) end
			for _, nb in pairs(NavButtons) do nb.Label.Text = L("Tabs", nb.Id) end
			for _, pb in ipairs(PresetButtons) do pb.Btn.Text = L(nil, pb.Key) end
			BrandSub.Text = L(nil, "Subtitle") SearchBox.PlaceholderText = L(nil, "SearchPlaceholder")
			SyncAllUIControls() RefreshVisibility() UpdateActiveBadge()
			overlay:Destroy()
			SetMenuOpen(true)
			Notify(L(nil, "ToastLoaded"))
		end)
	end
end

-- ============================================================================
-- MAIN LOOPS & KEYBIND
-- ============================================================================
TrackConnection(UserInputService.InputBegan:Connect(function(inp, gp)
	if gp or Unloaded then return end
	if inp.KeyCode == Enum.KeyCode.RightShift then SetMenuOpen(not Config.MenuOpen) end
end))

RunService:BindToRenderStep("NovaVisuals_CameraStep", Enum.RenderPriority.Camera.Value + 1, function()
	if Unloaded then return end
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local v = Config.Visuals
	if v.CustomFOV and math.abs(cam.FieldOfView - v.FOV) > 0.05 then cam.FieldOfView = v.FOV end
	if v.StretchEnabled then
		local ratio = math.clamp(v.StretchRatio or 0.67, 0.5, 1.0)
		cam.CFrame = cam.CFrame * CFrame.fromMatrix(Vector3.zero, Vector3.new(1 / ratio, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1))
	end
	if NovaSkyBoxPart and NovaSkyBoxPart.Parent then NovaSkyBoxPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 32, 0)) end
end)

TrackConnection(RunService.Heartbeat:Connect(function(dt)
	if Unloaded then return end
	local now = os.clock()
	if dt > 0 then SmoothFPS = SmoothFPS * 0.9 + (1 / dt) * 0.1 end
	if Config.Visuals.TimeLock then Lighting.ClockTime = Config.Visuals.ClockTime end
	if Config.MenuOpen then
		for _, s in ipairs(MenuStars) do
			s.X = (s.X + s.SpdX * dt) % 1
			s.Y = (s.Y + s.SpdY * dt) % 1
			s.Obj.Position = UDim2.new(s.X, 0, s.Y, 0)
			s.Obj.BackgroundTransparency = 0.55 + 0.3 * math.sin(now * 2.2 + s.Phase)
		end
	end
	UpdateRain(dt)
	UpdateExtras(dt, now)
	UpdateOutlinesAndESP(now, false)
	UpdateHUD(now)
end))

ApplyTheme()
UpdateActiveBadge()
ShowStartupOverlay()
