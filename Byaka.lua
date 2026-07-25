-- LocalScript (единый целый скрипт)
-- Плавающие окна для настроек и шейдеров
-- Группировка настроек в секции
-- Все подсветки в одной секции «💡 Подсветки»
-- Отдельная вкладка «⌨️ Бинды» для горячих клавиш
-- Anti-AFK с имитацией ввода (случайное направление)
-- Smart Aim (умное прицеливание) с переключателем в настройках
-- Adaptive Audio (адаптивный звук) с переключателем в настройках
-- Perfect Shot (идеальный выстрел) с переключателем в настройках
-- Максимальное сокращение задержки скрипта (предварительный расчёт, кэширование)
-- Защита от ошибок (pcall, safeGet с FindFirstChild)
-- Профессиональное прицеливание, улучшенный интерфейс
-- Перемещение, изменение размера (за угол / 2 пальца)
-- Все функции: автонаводка, подсветки, шейдеры, FOV, языки, сохранение

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local isMobile = UserInputService.TouchEnabled

-- === ЗАЩИТА ОТ ОШИБОК ===
local function safeCall(func, fallback)
    local success, result = pcall(func)
    if not success then
        warn("Ошибка: " .. tostring(result))
        return fallback
    end
    return result
end

local function safeGet(obj, path, fallback)
    if not obj then return fallback end
    local current = obj
    for i, key in ipairs(path) do
        if type(current) == "table" then
            current = current[key]
        elseif current:IsA("Instance") then
            current = current:FindFirstChild(key)
        else
            return fallback
        end
        if not current then
            return fallback
        end
    end
    return current
end

-- === ЛОКАЛИЗАЦИЯ ===
local LANGUAGES = {
    ["Русский"] = {
        SHOOT_BUTTON = "🔫 Выстрел",
        SETTINGS = "⚙ Настройки",
        SHADERS = "🌅 Шейдеры",
        CLOSE = "✖",
        ON = "ВКЛ",
        OFF = "ВЫКЛ",
        TAB_INTERFACE = "🖥️ Интерфейс",
        TAB_SCOPE = "🎯 Прицел",
        TAB_GAME = "🎮 Игровые",
        TAB_AIMBOT = "🤖 Автонаводка",
        TAB_HIGHLIGHTS = "💡 Подсветки",
        TAB_BINDS = "⌨️ Бинды",
        SUB_MURDERER = "🔪 Убийца",
        SUB_SHERIFF = "⭐ Шериф",
        SUB_GUN = "🔫 Пистолет",
        SUB_DROPPED = "📦 Выпавший",
        MODE = "Режим прицела",
        MODE_TEXT = "Текст",
        MODE_ICON = "Иконка",
        MODE_BOTH = "Текст+Иконка",
        CROSSHAIR_COLOR = "Цвет прицела",
        ICON_ID = "ID иконки:",
        ICON_SIZE = "Размер иконки",
        TEXT_LABEL = "Текст:",
        TEXT_SIZE = "Размер текста",
        FONT = "Шрифт:",
        BUTTON_COLOR = "Цвет кнопки",
        BUTTON_TRANSPARENCY = "Прозрачность кнопки",
        BUTTON_SIZE = "Размер кнопки",
        FOV = "Поле зрения (FOV)",
        ENABLE = "Включить подсветку",
        COLOR = "Цвет",
        FILL = "Заполнение (0=контур, 1=заливка)",
        SHADER_ENABLE = "Включить шейдеры",
        TIME_OF_DAY = "Время суток:",
        DAY = "День",
        SUNSET = "Закат",
        NIGHT = "Ночь",
        DAWN = "Рассвет",
        CUSTOM = "Своё",
        SKY_COLOR = "Цвет неба",
        FOG_COLOR = "Цвет тумана",
        AMBIENT = "Ambient (окружение)",
        FOG_DISTANCE = "Дальность тумана",
        BRIGHTNESS = "Яркость",
        REFLECTIONS = "Отражения (пост-эффекты)",
        REFLECTION_INTENSITY = "Интенсивность",
        REFLECTION_BLUR = "Резкость / Размытие",
        LANGUAGE = "Язык:",
        AIM_PART = "Часть тела:",
        AIM_MODE = "Режим попадания:",
        AIM_MODE_EXACT = "Точно в центр",
        AIM_MODE_RANDOM_PART = "Случайная часть",
        AIM_MODE_RANDOM_OFFSET = "Случайное смещение",
        AIM_RANDOM_OFFSET = "Разброс (в студиях):",
        PARTS_TORSO = "Туловище",
        PARTS_HEAD = "Голова",
        PARTS_LEFTARM = "Левая рука",
        PARTS_RIGHTARM = "Правая рука",
        PARTS_LEFTLEG = "Левая нога",
        PARTS_RIGHTLEG = "Правая нога",
        PING = "Пинг:",
        PREDICTION = "Предсказание (компенсация пинга)",
        PREDICTION_MULTIPLIER = "Множитель упреждения:",
        PREDICTION_DISABLED = "Выкл",
        PREDICTION_LOW = "0.5x",
        PREDICTION_MEDIUM = "1.0x",
        PREDICTION_HIGH = "1.5x",
        GUN_SOURCE = "Источник пистолета:",
        GUN_SOURCE_BOTH = "Инвентарь + Земля",
        GUN_SOURCE_INVENTORY = "Только инвентарь",
        GUN_SOURCE_GROUND = "Только земля",
        GUN_NOT_FOUND = "❌ Пистолет не найден!",
        GUN_FOUND = "✅ Пистолет взят!",
        SEARCHING_GUN = "🔫 Ищем пистолет...",
        AIMBOT = "Автонаводка",
        AIMBOT_SMOOTH = "Скорость наведения:",
        AIMBOT_TOOLTIP = "Автонаводка (вкл/выкл)",
        SMART_AIM = "🧠 Smart Aim",
        SMART_AIM_TOOLTIP = "Анализирует движение, предсказывает позицию, выбирает лучшую часть тела",
        PERFECT_SHOT = "🎯 Идеальный выстрел",
        PERFECT_SHOT_TOOLTIP = "Сглаживание, адаптивный разброс, коррекция, приоритет целей, трассер",
        ADAPTIVE_AUDIO = "🎧 Адаптивный звук",
        ADAPTIVE_AUDIO_TOOLTIP = "Меняет громкость звуков в зависимости от расстояния до убийцы",
        TOP_ICON_SIZE = "Размер верхних иконок:",
        SHOOT_KEY = "Выстрел:",
        AIMBOT_KEY = "Автонаводка (вкл/выкл):",
        SHADERS_KEY = "Шейдеры (вкл/выкл):",
        PRESS_KEY = "Нажмите клавишу...",
        ANTI_AFK = "Anti-AFK (защита от вылета)",
        ANTI_AFK_TOOLTIP = "Имитирует активность, чтобы не вылететь за AFK",
        MURDERER_NOT_FOUND = "❌ Убийца не найден",
        NOT_SHERIFF = "⛔ Вы не шериф/герой",
        HIT = "✅ Попадание!",
        MISS = "❌ Промах",
        KILLED = "💀 Убийца мёртв",
        MURDERER_TAG = "🔴 УБИЙЦА",
        SECTION_INTERFACE = "🖥️ Интерфейс",
        SECTION_SCOPE = "🎯 Прицел",
        SECTION_GAME = "🎮 Игровые",
        SECTION_AIMBOT = "🤖 Автонаводка",
        SECTION_HIGHLIGHTS = "💡 Подсветки",
        SECTION_BINDS = "⌨️ Горячие клавиши",
    },
    ["Українська"] = {
        SHOOT_BUTTON = "🔫 Постріл",
        SETTINGS = "⚙ Налаштування",
        SHADERS = "🌅 Шейдери",
        CLOSE = "✖",
        ON = "УВІМК",
        OFF = "ВИМК",
        TAB_INTERFACE = "🖥️ Інтерфейс",
        TAB_SCOPE = "🎯 Приціл",
        TAB_GAME = "🎮 Ігрові",
        TAB_AIMBOT = "🤖 Автонаводка",
        TAB_HIGHLIGHTS = "💡 Підсвітки",
        TAB_BINDS = "⌨️ Бінди",
        SUB_MURDERER = "🔪 Вбивця",
        SUB_SHERIFF = "⭐ Шериф",
        SUB_GUN = "🔫 Пістолет",
        SUB_DROPPED = "📦 Випавший",
        MODE = "Режим прицілу",
        MODE_TEXT = "Текст",
        MODE_ICON = "Іконка",
        MODE_BOTH = "Текст+Іконка",
        CROSSHAIR_COLOR = "Колір прицілу",
        ICON_ID = "ID іконки:",
        ICON_SIZE = "Розмір іконки",
        TEXT_LABEL = "Текст:",
        TEXT_SIZE = "Розмір тексту",
        FONT = "Шрифт:",
        BUTTON_COLOR = "Колір кнопки",
        BUTTON_TRANSPARENCY = "Прозорість кнопки",
        BUTTON_SIZE = "Розмір кнопки",
        FOV = "Поле зору (FOV)",
        ENABLE = "Увімкнути підсвітку",
        COLOR = "Колір",
        FILL = "Заповнення (0=контур, 1=заливка)",
        SHADER_ENABLE = "Увімкнути шейдери",
        TIME_OF_DAY = "Час доби:",
        DAY = "День",
        SUNSET = "Захід сонця",
        NIGHT = "Ніч",
        DAWN = "Світанок",
        CUSTOM = "Своє",
        SKY_COLOR = "Колір неба",
        FOG_COLOR = "Колір туману",
        AMBIENT = "Ambient (оточення)",
        FOG_DISTANCE = "Дальність туману",
        BRIGHTNESS = "Яскравість",
        REFLECTIONS = "Відображення (пост-ефекти)",
        REFLECTION_INTENSITY = "Інтенсивність",
        REFLECTION_BLUR = "Різкість / Розмиття",
        LANGUAGE = "Мова:",
        AIM_PART = "Частина тіла:",
        AIM_MODE = "Режим влучення:",
        AIM_MODE_EXACT = "Точно в центр",
        AIM_MODE_RANDOM_PART = "Випадкова частина",
        AIM_MODE_RANDOM_OFFSET = "Випадкове зміщення",
        AIM_RANDOM_OFFSET = "Розкид (в студиях):",
        PARTS_TORSO = "Тулуб",
        PARTS_HEAD = "Голова",
        PARTS_LEFTARM = "Ліва рука",
        PARTS_RIGHTARM = "Права рука",
        PARTS_LEFTLEG = "Ліва нога",
        PARTS_RIGHTLEG = "Права нога",
        PING = "Пінг:",
        PREDICTION = "Передбачення (компенсація пінгу)",
        PREDICTION_MULTIPLIER = "Множник випередження:",
        PREDICTION_DISABLED = "Вимк",
        PREDICTION_LOW = "0.5x",
        PREDICTION_MEDIUM = "1.0x",
        PREDICTION_HIGH = "1.5x",
        GUN_SOURCE = "Джерело пістолета:",
        GUN_SOURCE_BOTH = "Інвентар + Земля",
        GUN_SOURCE_INVENTORY = "Тільки інвентар",
        GUN_SOURCE_GROUND = "Тільки земля",
        GUN_NOT_FOUND = "❌ Пістолет не знайдено!",
        GUN_FOUND = "✅ Пістолет взято!",
        SEARCHING_GUN = "🔫 Шукаємо пістолет...",
        AIMBOT = "Автонаводка",
        AIMBOT_SMOOTH = "Швидкість наведення:",
        AIMBOT_TOOLTIP = "Автонаводка (вкл/вимк)",
        SMART_AIM = "🧠 Smart Aim",
        SMART_AIM_TOOLTIP = "Аналізує рух, передбачає позицію, обирає найкращу частину тіла",
        PERFECT_SHOT = "🎯 Ідеальний постріл",
        PERFECT_SHOT_TOOLTIP = "Згладжування, адаптивний розкид, корекція, пріоритет цілей, трасер",
        ADAPTIVE_AUDIO = "🎧 Адаптивний звук",
        ADAPTIVE_AUDIO_TOOLTIP = "Змінює гучність звуків залежно від відстані до вбивці",
        TOP_ICON_SIZE = "Розмір верхніх іконок:",
        SHOOT_KEY = "Постріл:",
        AIMBOT_KEY = "Автонаводка (вкл/вимк):",
        SHADERS_KEY = "Шейдери (вкл/вимк):",
        PRESS_KEY = "Натисніть клавішу...",
        ANTI_AFK = "Anti-AFK (захист від вильоту)",
        ANTI_AFK_TOOLTIP = "Імітує активність, щоб не вилетіти за AFK",
        MURDERER_NOT_FOUND = "❌ Вбивцю не знайдено",
        NOT_SHERIFF = "⛔ Ви не шериф/герой",
        HIT = "✅ Влучення!",
        MISS = "❌ Промах",
        KILLED = "💀 Вбивця мертвий",
        MURDERER_TAG = "🔴 ВБИВЦЯ",
        SECTION_INTERFACE = "🖥️ Інтерфейс",
        SECTION_SCOPE = "🎯 Приціл",
        SECTION_GAME = "🎮 Ігрові",
        SECTION_AIMBOT = "🤖 Автонаводка",
        SECTION_HIGHLIGHTS = "💡 Підсвітки",
        SECTION_BINDS = "⌨️ Гарячі клавіші",
    },
    ["English"] = {
        SHOOT_BUTTON = "🔫 Shoot",
        SETTINGS = "⚙ Settings",
        SHADERS = "🌅 Shaders",
        CLOSE = "✖",
        ON = "ON",
        OFF = "OFF",
        TAB_INTERFACE = "🖥️ Interface",
        TAB_SCOPE = "🎯 Scope",
        TAB_GAME = "🎮 Game",
        TAB_AIMBOT = "🤖 Aimbot",
        TAB_HIGHLIGHTS = "💡 Highlights",
        TAB_BINDS = "⌨️ Binds",
        SUB_MURDERER = "🔪 Murderer",
        SUB_SHERIFF = "⭐ Sheriff",
        SUB_GUN = "🔫 Gun",
        SUB_DROPPED = "📦 Dropped",
        MODE = "Scope mode",
        MODE_TEXT = "Text",
        MODE_ICON = "Icon",
        MODE_BOTH = "Text+Icon",
        CROSSHAIR_COLOR = "Crosshair color",
        ICON_ID = "Icon ID:",
        ICON_SIZE = "Icon size",
        TEXT_LABEL = "Text:",
        TEXT_SIZE = "Text size",
        FONT = "Font:",
        BUTTON_COLOR = "Button color",
        BUTTON_TRANSPARENCY = "Button transparency",
        BUTTON_SIZE = "Button size",
        FOV = "Field of view (FOV)",
        ENABLE = "Enable highlight",
        COLOR = "Color",
        FILL = "Fill (0=outline, 1=full)",
        SHADER_ENABLE = "Enable shaders",
        TIME_OF_DAY = "Time of day:",
        DAY = "Day",
        SUNSET = "Sunset",
        NIGHT = "Night",
        DAWN = "Dawn",
        CUSTOM = "Custom",
        SKY_COLOR = "Sky color",
        FOG_COLOR = "Fog color",
        AMBIENT = "Ambient",
        FOG_DISTANCE = "Fog distance",
        BRIGHTNESS = "Brightness",
        REFLECTIONS = "Reflections (post-effects)",
        REFLECTION_INTENSITY = "Intensity",
        REFLECTION_BLUR = "Sharpness / Blur",
        LANGUAGE = "Language:",
        AIM_PART = "Body part:",
        AIM_MODE = "Aim mode:",
        AIM_MODE_EXACT = "Exact center",
        AIM_MODE_RANDOM_PART = "Random part",
        AIM_MODE_RANDOM_OFFSET = "Random offset",
        AIM_RANDOM_OFFSET = "Spread (in studs):",
        PARTS_TORSO = "Torso",
        PARTS_HEAD = "Head",
        PARTS_LEFTARM = "Left arm",
        PARTS_RIGHTARM = "Right arm",
        PARTS_LEFTLEG = "Left leg",
        PARTS_RIGHTLEG = "Right leg",
        PING = "Ping:",
        PREDICTION = "Prediction (ping compensation)",
        PREDICTION_MULTIPLIER = "Prediction multiplier:",
        PREDICTION_DISABLED = "Off",
        PREDICTION_LOW = "0.5x",
        PREDICTION_MEDIUM = "1.0x",
        PREDICTION_HIGH = "1.5x",
        GUN_SOURCE = "Gun source:",
        GUN_SOURCE_BOTH = "Inventory + Ground",
        GUN_SOURCE_INVENTORY = "Only inventory",
        GUN_SOURCE_GROUND = "Only ground",
        GUN_NOT_FOUND = "❌ Gun not found!",
        GUN_FOUND = "✅ Gun equipped!",
        SEARCHING_GUN = "🔫 Searching for gun...",
        AIMBOT = "Aimbot",
        AIMBOT_SMOOTH = "Aimbot smoothness:",
        AIMBOT_TOOLTIP = "Aimbot (on/off)",
        SMART_AIM = "🧠 Smart Aim",
        SMART_AIM_TOOLTIP = "Analyzes movement, predicts position, chooses best body part",
        PERFECT_SHOT = "🎯 Perfect Shot",
        PERFECT_SHOT_TOOLTIP = "Smoothing, adaptive spread, correction, target priority, tracer",
        ADAPTIVE_AUDIO = "🎧 Adaptive Audio",
        ADAPTIVE_AUDIO_TOOLTIP = "Changes sound volume based on distance to murderer",
        TOP_ICON_SIZE = "Top icons size:",
        SHOOT_KEY = "Shoot:",
        AIMBOT_KEY = "Aimbot (on/off):",
        SHADERS_KEY = "Shaders (on/off):",
        PRESS_KEY = "Press a key...",
        ANTI_AFK = "Anti-AFK (idle protection)",
        ANTI_AFK_TOOLTIP = "Simulates activity to prevent AFK kick",
        MURDERER_NOT_FOUND = "❌ Murderer not found",
        NOT_SHERIFF = "⛔ You are not sheriff/hero",
        HIT = "✅ Hit!",
        MISS = "❌ Miss",
        KILLED = "💀 Murderer dead",
        MURDERER_TAG = "🔴 MURDERER",
        SECTION_INTERFACE = "🖥️ Interface",
        SECTION_SCOPE = "🎯 Scope",
        SECTION_GAME = "🎮 Game",
        SECTION_AIMBOT = "🤖 Aimbot",
        SECTION_HIGHLIGHTS = "💡 Highlights",
        SECTION_BINDS = "⌨️ Hotkeys",
    }
}

-- === НАСТРОЙКИ ===
local settings = {
    ButtonColor = Color3.fromRGB(200, 0, 0),
    Transparency = 0.85,
    CrosshairColor = Color3.fromRGB(255, 255, 255),
    ButtonSize = 70,
    DisplayMode = "both",
    TextContent = "🔴",
    TextSize = 20,
    TextFont = 1,
    IconImage = "rbxassetid://0",
    IconSize = 1.0,
    IconTransparency = 0,
    ButtonR = 200, ButtonG = 0, ButtonB = 0,
    CrosshairR = 255, CrosshairG = 255, CrosshairB = 255,
    FOV = 70,
    Language = "Русский",
    
    AimPart = "Torso",
    AimMode = "exact",
    AimRandomOffset = 0.5,
    
    PredictionEnabled = false,
    PredictionMultiplier = 1.0,
    
    GunSource = "both",
    
    AimbotEnabled = false,
    AimbotSmoothness = 0.15,
    
    SmartAimEnabled = false,
    PerfectShotEnabled = false,
    AdaptiveAudio = false,
    
    IconSizeTop = 30,
    
    ShootKey = Enum.KeyCode.Q,
    AimbotKey = Enum.KeyCode.V,
    ShadersKey = Enum.KeyCode.F,
    
    AntiAFK = false,
    
    MurdererEnabled = true,
    MurdererR = 255, MurdererG = 0, MurdererB = 0,
    MurdererFill = 0.3,
    SheriffEnabled = true,
    SheriffR = 255, SheriffG = 215, SheriffB = 0,
    SheriffFill = 0.2,
    GunEnabled = true,
    GunR = 0, GunG = 255, GunB = 100,
    GunFill = 0.1,
    DroppedGunEnabled = true,
    DroppedGunR = 200, DroppedGunG = 0, DroppedGunB = 255,
    DroppedGunFill = 0.2,
    
    ShaderEnabled = false,
    TimeOfDay = "Day",
    SkyR = 135, SkyG = 206, SkyB = 235,
    FogR = 135, FogG = 206, FogB = 235,
    AmbientR = 180, AmbientG = 180, AmbientB = 200,
    FogEnd = 1000,
    Brightness = 1,
    ReflectionEnabled = false,
    ReflectionIntensity = 0.3,
    ReflectionBlur = 0.5,
}

local L = LANGUAGES[settings.Language] or LANGUAGES["Русский"]

local fontList = {
    Enum.Font.SourceSans,
    Enum.Font.SourceSansBold,
    Enum.Font.Roboto,
    Enum.Font.Gotham,
    Enum.Font.Highway,
}
local fontNames = {"SourceSans", "SourceSansBold", "Roboto", "Gotham", "Highway"}

local timePresets = {
    Day = {SkyR=135,SkyG=206,SkyB=235, FogR=135,FogG=206,FogB=235, AmbientR=180,AmbientG=180,AmbientB=200, FogEnd=1000, Brightness=1.2},
    Sunset = {SkyR=255,SkyG=120,SkyB=80, FogR=255,FogG=150,FogB=100, AmbientR=200,AmbientG=120,AmbientB=80, FogEnd=800, Brightness=0.9},
    Night = {SkyR=10,SkyG=10,SkyB=30, FogR=10,FogG=10,FogB=30, AmbientR=40,AmbientG=40,AmbientB=60, FogEnd=400, Brightness=0.4},
    Dawn = {SkyR=255,SkyG=200,SkyB=150, FogR=255,FogG=180,FogB=140, AmbientR=200,AmbientG=180,AmbientB=160, FogEnd=900, Brightness=0.8},
}

local function getColor(rKey, gKey, bKey)
    return Color3.fromRGB(settings[rKey], settings[gKey], settings[bKey])
end

local function getPing()
    local network = safeGet(Stats, {"Network", "ServerStatsItem", "Ping"}, nil)
    if network and network:IsA("NumberValue") then
        return network.Value
    end
    return 0
end

-- === ЗАГРУЗКА/СОХРАНЕНИЕ ===
local function loadSettings()
    local saved = player:FindFirstChild("MurderSettings")
    if saved then
        for k, _ in pairs(settings) do
            local val = saved:FindFirstChild(k)
            if val then
                if typeof(val) == "Color3Value" then
                    if k == "ButtonColor" then settings.ButtonColor = val.Value
                    elseif k == "CrosshairColor" then settings.CrosshairColor = val.Value
                    end
                elseif typeof(val) == "NumberValue" then
                    settings[k] = val.Value
                elseif typeof(val) == "BoolValue" then
                    settings[k] = val.Value
                elseif typeof(val) == "StringValue" then
                    settings[k] = val.Value
                end
            end
        end
    end
    if settings.FOV < 50 then settings.FOV = 70 end
    if settings.FOV > 120 then settings.FOV = 70 end
    if not LANGUAGES[settings.Language] then settings.Language = "Русский" end
    L = LANGUAGES[settings.Language]
end

local function saveSettings()
    local saved = player:FindFirstChild("MurderSettings")
    if not saved then
        saved = Instance.new("Folder")
        saved.Name = "MurderSettings"
        saved.Parent = player
    end
    for k, v in pairs(settings) do
        local val = saved:FindFirstChild(k)
        if not val then
            if type(v) == "Color3" then
                val = Instance.new("Color3Value")
            elseif type(v) == "number" then
                val = Instance.new("NumberValue")
            elseif type(v) == "boolean" then
                val = Instance.new("BoolValue")
            elseif type(v) == "string" then
                val = Instance.new("StringValue")
            end
            val.Name = k
            val.Parent = saved
        end
        val.Value = v
    end
end

loadSettings()

-- === GUI (УЛУЧШЕННЫЙ ИНТЕРФЕЙС) ===
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MurderTargetGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = safeCall(function() return player:WaitForChild("PlayerGui") end)

-- === ОСНОВНАЯ КНОПКА ВЫСТРЕЛА ===
local mainButton = Instance.new("ImageButton")
mainButton.Name = "ShootButton"
mainButton.Size = UDim2.new(0, settings.ButtonSize, 0, settings.ButtonSize)
mainButton.Position = UDim2.new(0.5, -settings.ButtonSize/2, 0.85, 0)
mainButton.BackgroundColor3 = settings.ButtonColor
mainButton.BackgroundTransparency = 1 - settings.Transparency
mainButton.Image = "rbxassetid://0"
mainButton.Parent = screenGui

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(1, 0)
buttonCorner.Parent = mainButton

local buttonShadow = Instance.new("ImageLabel")
buttonShadow.Size = UDim2.new(1.1, 0, 1.1, 0)
buttonShadow.Position = UDim2.new(-0.05, 0, -0.05, 0)
buttonShadow.BackgroundTransparency = 1
buttonShadow.Image = "rbxassetid://13159793554"
buttonShadow.ImageColor3 = Color3.fromRGB(0,0,0)
buttonShadow.ImageTransparency = 0.6
buttonShadow.ZIndex = -1
buttonShadow.Parent = mainButton

local iconLabel = Instance.new("ImageLabel")
iconLabel.Name = "IconLabel"
iconLabel.Size = UDim2.new(0.7, 0, 0.7, 0)
iconLabel.Position = UDim2.new(0.15, 0, 0.15, 0)
iconLabel.BackgroundTransparency = 1
iconLabel.Image = settings.IconImage
iconLabel.ImageTransparency = settings.IconTransparency
iconLabel.ImageColor3 = settings.CrosshairColor
iconLabel.Visible = (settings.DisplayMode == "icon" or settings.DisplayMode == "both")
iconLabel.Parent = mainButton

local displayLabel = Instance.new("TextLabel")
displayLabel.Name = "DisplayLabel"
displayLabel.Size = UDim2.new(1, 0, 1, 0)
displayLabel.BackgroundTransparency = 1
displayLabel.Text = L.SHOOT_BUTTON
displayLabel.TextColor3 = settings.CrosshairColor
displayLabel.TextSize = settings.TextSize
displayLabel.Font = fontList[settings.TextFont] or Enum.Font.SourceSans
displayLabel.TextScaled = false
displayLabel.Visible = (settings.DisplayMode == "text" or settings.DisplayMode == "both")
displayLabel.Parent = mainButton

local function updateDisplay()
    iconLabel.Visible = (settings.DisplayMode == "icon" or settings.DisplayMode == "both")
    displayLabel.Visible = (settings.DisplayMode == "text" or settings.DisplayMode == "both")
    iconLabel.Image = settings.IconImage
    iconLabel.ImageTransparency = settings.IconTransparency
    iconLabel.ImageColor3 = settings.CrosshairColor
    local sizeMulti = settings.IconSize
    iconLabel.Size = UDim2.new(0.7 * sizeMulti, 0, 0.7 * sizeMulti, 0)
    iconLabel.Position = UDim2.new(0.15 - (sizeMulti-1)*0.1, 0, 0.15 - (sizeMulti-1)*0.1, 0)
    displayLabel.Text = L.SHOOT_BUTTON
    displayLabel.TextColor3 = settings.CrosshairColor
    displayLabel.TextSize = settings.TextSize
    displayLabel.Font = fontList[settings.TextFont] or Enum.Font.SourceSans
    mainButton.BackgroundColor3 = settings.ButtonColor
    mainButton.BackgroundTransparency = 1 - settings.Transparency
    mainButton.Size = UDim2.new(0, settings.ButtonSize, 0, settings.ButtonSize)
end
updateDisplay()

-- === ПЕРЕТАСКИВАНИЕ КНОПКИ ===
local dragging = false
local dragStartPos = nil
local startMousePos = nil

mainButton.MouseButton1Down:Connect(function()
    dragging = true
    dragStartPos = mainButton.Position
    startMousePos = Vector2.new(mouse.X, mouse.Y)
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = Vector2.new(mouse.X, mouse.Y) - startMousePos
        local newX = dragStartPos.X.Offset + delta.X
        local newY = dragStartPos.Y.Offset + delta.Y
        newX = math.clamp(newX, 0, screenGui.AbsoluteSize.X - settings.ButtonSize)
        newY = math.clamp(newY, 0, screenGui.AbsoluteSize.Y - settings.ButtonSize)
        mainButton.Position = UDim2.new(0, newX, 0, newY)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- === ВЕРХНИЕ КНОПКИ ===
local buttonFrame = Instance.new("Frame")
buttonFrame.Size = UDim2.new(0, 105, 0, 30)
buttonFrame.Position = UDim2.new(0, 5, 0, 45)
buttonFrame.BackgroundTransparency = 1
buttonFrame.Parent = screenGui

local function createIconButton(parent, pos, image, callback, tooltipText)
    local btn = Instance.new("ImageButton")
    btn.Size = UDim2.new(0, 30, 0, 30)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.BackgroundTransparency = 0.3
    btn.Image = image
    btn.ImageColor3 = Color3.fromRGB(255,255,255)
    btn.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = btn
    
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundTransparency = 0.1}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundTransparency = 0.3}):Play()
    end)
    
    if callback then
        btn.MouseButton1Click:Connect(callback)
    end
    
    if tooltipText then
        local tooltip = Instance.new("TextLabel")
        tooltip.Size = UDim2.new(0, 120, 0, 20)
        tooltip.Position = UDim2.new(0, -20, 0, 35)
        tooltip.BackgroundColor3 = Color3.fromRGB(30,30,30)
        tooltip.BackgroundTransparency = 0.5
        tooltip.Text = tooltipText
        tooltip.TextColor3 = Color3.fromRGB(255,255,255)
        tooltip.TextScaled = true
        tooltip.Font = Enum.Font.SourceSans
        tooltip.Visible = false
        tooltip.Parent = parent
        
        btn.MouseEnter:Connect(function() tooltip.Visible = true end)
        btn.MouseLeave:Connect(function() tooltip.Visible = false end)
        
        return btn, tooltip
    end
    
    return btn
end

local settingsButton, settingsTooltip = createIconButton(buttonFrame, UDim2.new(0, 0, 0, 0), "rbxassetid://6031091046", nil, L.SETTINGS)
local shaderButton, shaderTooltip = createIconButton(buttonFrame, UDim2.new(0, 35, 0, 0), "rbxassetid://1052380857", nil, L.SHADERS)
local aimbotButton, aimbotTooltip = createIconButton(buttonFrame, UDim2.new(0, 70, 0, 0), "rbxassetid://3944686470", function()
    settings.AimbotEnabled = not settings.AimbotEnabled
    aimbotButton.BackgroundColor3 = settings.AimbotEnabled and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
    saveSettings()
end, L.AIMBOT_TOOLTIP)

local function updateTopIcons()
    local size = settings.IconSizeTop or 30
    local spacing = size + 5
    settingsButton.Size = UDim2.new(0, size, 0, size)
    settingsButton.Position = UDim2.new(0, 0, 0, 0)
    shaderButton.Size = UDim2.new(0, size, 0, size)
    shaderButton.Position = UDim2.new(0, spacing, 0, 0)
    aimbotButton.Size = UDim2.new(0, size, 0, size)
    aimbotButton.Position = UDim2.new(0, spacing * 2, 0, 0)
    buttonFrame.Size = UDim2.new(0, spacing * 3 + 5, 0, size)
end
updateTopIcons()

-- === ПЛАВАЮЩИЕ ОКНА ===
local function createFloatingWindow(title, size, position)
    local window = Instance.new("Frame")
    window.Size = size
    window.Position = position
    window.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
    window.BackgroundTransparency = 0.05
    window.BorderSizePixel = 0
    window.Visible = false
    window.Parent = screenGui
    
    local shadow = Instance.new("ImageLabel")
    shadow.Size = UDim2.new(1.03, 0, 1.03, 0)
    shadow.Position = UDim2.new(-0.015, 0, -0.015, 0)
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://13159793554"
    shadow.ImageColor3 = Color3.fromRGB(0,0,0)
    shadow.ImageTransparency = 0.7
    shadow.ZIndex = -1
    shadow.Parent = window
    
    local winCorner = Instance.new("UICorner")
    winCorner.CornerRadius = UDim.new(0, 12)
    winCorner.Parent = window
    
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 30)
    titleBar.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
    titleBar.BackgroundTransparency = 0.5
    titleBar.Parent = window
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 12)
    titleCorner.Parent = titleBar
    
    local titleText = Instance.new("TextLabel")
    titleText.Size = UDim2.new(0.8, 0, 1, 0)
    titleText.Position = UDim2.new(0.05, 0, 0, 0)
    titleText.BackgroundTransparency = 1
    titleText.Text = title
    titleText.TextColor3 = Color3.fromRGB(255,255,255)
    titleText.TextScaled = true
    titleText.Font = Enum.Font.SourceSansBold
    titleText.TextXAlignment = Enum.TextXAlignment.Left
    titleText.Parent = titleBar
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 25, 0, 25)
    closeBtn.Position = UDim2.new(1, -30, 0, 2)
    closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    closeBtn.Text = L.CLOSE
    closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
    closeBtn.TextScaled = true
    closeBtn.Font = Enum.Font.SourceSansBold
    closeBtn.Parent = titleBar
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = closeBtn
    
    local content = Instance.new("ScrollingFrame")
    content.Size = UDim2.new(1, -20, 1, -45)
    content.Position = UDim2.new(0, 10, 0, 35)
    content.BackgroundTransparency = 1
    content.BorderSizePixel = 0
    content.ScrollBarThickness = 4
    content.ScrollBarImageColor3 = Color3.fromRGB(100,100,110)
    content.Parent = window
    
    -- Перетаскивание
    local dragData = {active = false, startPos = nil, startMouse = nil}
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragData.active = true
            dragData.startPos = window.Position
            dragData.startMouse = Vector2.new(input.Position.X, input.Position.Y)
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragData.active and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = Vector2.new(input.Position.X, input.Position.Y) - dragData.startMouse
            window.Position = UDim2.new(0, dragData.startPos.X.Offset + delta.X, 0, dragData.startPos.Y.Offset + delta.Y)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragData.active = false
        end
    end)
    
    -- Изменение размера
    local resizeHandle = Instance.new("ImageButton")
    resizeHandle.Size = UDim2.new(0, 20, 0, 20)
    resizeHandle.Position = UDim2.new(1, -20, 1, -20)
    resizeHandle.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
    resizeHandle.BackgroundTransparency = 0.5
    resizeHandle.Image = "rbxassetid://6031091046"
    resizeHandle.Parent = window
    local resizeCorner = Instance.new("UICorner")
    resizeCorner.CornerRadius = UDim.new(1, 0)
    resizeCorner.Parent = resizeHandle
    
    local resizeData = {active = false, startSize = nil, startMouse = nil}
    resizeHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizeData.active = true
            resizeData.startSize = window.Size
            resizeData.startMouse = Vector2.new(input.Position.X, input.Position.Y)
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if resizeData.active and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = Vector2.new(input.Position.X, input.Position.Y) - resizeData.startMouse
            local newWidth = math.clamp(resizeData.startSize.X.Offset + delta.X, 280, 600)
            local newHeight = math.clamp(resizeData.startSize.Y.Offset + delta.Y, 280, 700)
            window.Size = UDim2.new(0, newWidth, 0, newHeight)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizeData.active = false
        end
    end)
    
    -- Два пальца
    local touchData = {start1 = nil, start2 = nil, startSize = nil}
    UserInputService.TouchStarted:Connect(function(input)
        if window.Visible then
            if not touchData.start1 then
                touchData.start1 = input.Position
            elseif not touchData.start2 then
                touchData.start2 = input.Position
                touchData.startSize = window.Size
            end
        end
    end)
    
    UserInputService.TouchMoved:Connect(function(input)
        if window.Visible and touchData.start1 and touchData.start2 then
            local pos1, pos2 = nil, nil
            for _, touch in ipairs(UserInputService:GetTouchPositions()) do
                if not pos1 then pos1 = touch
                elseif not pos2 then pos2 = touch
                end
            end
            if pos1 and pos2 then
                local startDist = (touchData.start2 - touchData.start1).Magnitude
                local currentDist = (pos2 - pos1).Magnitude
                local scale = currentDist / startDist
                local newWidth = math.clamp(touchData.startSize.X.Offset * scale, 280, 600)
                local newHeight = math.clamp(touchData.startSize.Y.Offset * scale, 280, 700)
                window.Size = UDim2.new(0, newWidth, 0, newHeight)
            end
        end
    end)
    
    UserInputService.TouchEnded:Connect(function(input)
        if not touchData.start1 then
            touchData.start1 = nil
        elseif not touchData.start2 then
            touchData.start2 = nil
            touchData.startSize = nil
        end
    end)
    
    return {window = window, content = content, closeBtn = closeBtn, titleBar = titleBar}
end

-- === СОЗДАЁМ ОКНА ===
local settingsWin = createFloatingWindow("⚙ " .. L.SETTINGS, UDim2.new(0, 420, 0, 500), UDim2.new(0.5, -210, 0.5, -250))
local shaderWin = createFloatingWindow("🌅 " .. L.SHADERS, UDim2.new(0, 420, 0, 500), UDim2.new(0.5, -210, 0.5, -250))

settingsWin.closeBtn.MouseButton1Click:Connect(function()
    settingsWin.window.Visible = false
end)
shaderWin.closeBtn.MouseButton1Click:Connect(function()
    shaderWin.window.Visible = false
end)

settingsButton.MouseButton1Click:Connect(function()
    settingsWin.window.Visible = not settingsWin.window.Visible
    if settingsWin.window.Visible then updateSettingsWindow() end
end)

shaderButton.MouseButton1Click:Connect(function()
    shaderWin.window.Visible = not shaderWin.window.Visible
    if shaderWin.window.Visible then updateShaderWindow() end
end)

-- === ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ===
local function createToggle(parent, yPos, labelText, getVal, setVal)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 30)
    frame.Position = UDim2.new(0, 0, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(220,220,220)
    label.TextScaled = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.SourceSans
    label.Parent = frame
    
    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 50, 0, 26)
    toggle.Position = UDim2.new(0.8, 0, 0, 2)
    toggle.BackgroundColor3 = getVal() and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
    toggle.BorderSizePixel = 0
    toggle.Text = getVal() and L.ON or L.OFF
    toggle.TextColor3 = Color3.fromRGB(255,255,255)
    toggle.TextScaled = true
    toggle.Font = Enum.Font.SourceSansBold
    toggle.Parent = frame
    local togCorner = Instance.new("UICorner")
    togCorner.CornerRadius = UDim.new(1, 0)
    togCorner.Parent = toggle
    
    toggle.MouseButton1Click:Connect(function()
        local newVal = not getVal()
        setVal(newVal)
        toggle.BackgroundColor3 = newVal and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
        toggle.Text = newVal and L.ON or L.OFF
        saveSettings()
        updateAllHighlights()
    end)
    return toggle
end

local function createSlider(parent, yPos, labelText, minVal, maxVal, step, getVal, setVal)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 30)
    frame.Position = UDim2.new(0, 0, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(220,220,220)
    label.TextScaled = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.SourceSans
    label.Parent = frame
    
    local slider = Instance.new("Slider")
    slider.Size = UDim2.new(0.35, 0, 0.7, 0)
    slider.Position = UDim2.new(0.5, 0, 0.15, 0)
    slider.MinValue = minVal
    slider.MaxValue = maxVal
    slider.Step = step
    slider.Value = getVal()
    slider.Parent = frame
    
    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.1, 0, 1, 0)
    valLbl.Position = UDim2.new(0.88, 0, 0, 0)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(getVal())
    valLbl.TextColor3 = Color3.fromRGB(200,200,200)
    valLbl.TextScaled = true
    valLbl.Font = Enum.Font.SourceSans
    valLbl.Parent = frame
    
    slider:GetPropertyChangedSignal("Value"):Connect(function()
        local val = slider.Value
        setVal(val)
        valLbl.Text = tostring(math.round(val * 100) / 100)
        saveSettings()
        updateAllHighlights()
    end)
    return slider
end

local function createColorPicker(parent, yPos, labelText, getColor, setColor)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 30)
    frame.Position = UDim2.new(0, 0, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(220,220,220)
    label.TextScaled = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.SourceSans
    label.Parent = frame
    
    local preview = Instance.new("ImageButton")
    preview.Size = UDim2.new(0, 40, 0, 26)
    preview.Position = UDim2.new(0.8, 0, 0, 2)
    preview.BackgroundColor3 = getColor()
    preview.BorderSizePixel = 2
    preview.BorderColor3 = Color3.fromRGB(100,100,100)
    preview.Parent = frame
    local prevCorner = Instance.new("UICorner")
    prevCorner.CornerRadius = UDim.new(0, 6)
    prevCorner.Parent = preview
    
    preview.MouseButton1Click:Connect(function()
        local r = math.random(0, 255) / 255
        local g = math.random(0, 255) / 255
        local b = math.random(0, 255) / 255
        local newColor = Color3.fromRGB(r*255, g*255, b*255)
        setColor(newColor)
        preview.BackgroundColor3 = newColor
        saveSettings()
        updateAllHighlights()
    end)
    return preview
end

local function createSection(parent, yPos, title)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 25)
    frame.Position = UDim2.new(0, 0, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local line = Instance.new("Frame")
    line.Size = UDim2.new(0.8, 0, 0, 1)
    line.Position = UDim2.new(0.1, 0, 0.5, 0)
    line.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    line.BackgroundTransparency = 0.5
    line.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.9, 0, 1, 0)
    label.Position = UDim2.new(0.05, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = title
    label.TextColor3 = Color3.fromRGB(150, 180, 220)
    label.TextScaled = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.SourceSansBold
    label.Parent = frame
    
    return 25
end

local function createKeyBinder(parent, yPos, labelText, getKey, setKey)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 35)
    frame.Position = UDim2.new(0, 0, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.45, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(220,220,220)
    label.TextScaled = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.SourceSans
    label.Parent = frame
    
    local keyButton = Instance.new("TextButton")
    keyButton.Size = UDim2.new(0, 80, 0, 28)
    keyButton.Position = UDim2.new(0.7, 0, 0, 0)
    keyButton.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    keyButton.BorderSizePixel = 0
    keyButton.Text = tostring(getKey()):gsub("Enum.KeyCode.", "")
    keyButton.TextColor3 = Color3.fromRGB(255,255,255)
    keyButton.TextScaled = true
    keyButton.Font = Enum.Font.SourceSansBold
    keyButton.Parent = frame
    local keyCorner = Instance.new("UICorner")
    keyCorner.CornerRadius = UDim.new(0, 6)
    keyCorner.Parent = keyButton
    
    local isWaiting = false
    
    keyButton.MouseButton1Click:Connect(function()
        isWaiting = true
        keyButton.Text = L.PRESS_KEY
        keyButton.BackgroundColor3 = Color3.fromRGB(80, 130, 200)
    end)
    
    local function onKeyPress(input)
        if not isWaiting then return end
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local key = input.KeyCode
            if key ~= Enum.KeyCode.Unknown then
                setKey(key)
                keyButton.Text = tostring(key):gsub("Enum.KeyCode.", "")
                keyButton.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
                isWaiting = false
                saveSettings()
            end
        end
    end
    
    UserInputService.InputBegan:Connect(onKeyPress)
    
    return keyButton
end

-- === ANTI-AFK ===
local antiAFKRunning = false
local antiAFKConnection = nil
local antiAFKTask = nil

local function startAntiAFK()
    if antiAFKRunning then return end
    antiAFKRunning = true
    
    local function simulateCameraMove()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local randomDirection = Vector3.new(
            math.random() - 0.5,
            math.random() - 0.5,
            math.random() - 0.5
        ).Unit * 0.0001
        local original = cam.CFrame
        cam.CFrame = original * CFrame.new(randomDirection)
        task.wait(0.05 + math.random() * 0.05)
        cam.CFrame = original
    end
    
    local function simulateTouch()
        local screenSize = workspace.CurrentCamera.ViewportSize
        local touchPos = Vector2.new(
            screenSize.X * (0.3 + math.random() * 0.4),
            screenSize.Y * (0.3 + math.random() * 0.4)
        )
        local input = {
            UserInputType = Enum.UserInputType.Touch,
            Position = touchPos,
        }
        UserInputService:SetUserInputState(input, Enum.UserInputState.Begin)
        task.wait(0.01)
        UserInputService:SetUserInputState(input, Enum.UserInputState.End)
    end
    
    local function simulateKeyPress()
        if isMobile then return end
        local input = {
            UserInputType = Enum.UserInputType.Keyboard,
            KeyCode = Enum.KeyCode.Unknown,
            Position = Vector2.new(0, 0),
        }
        UserInputService:SetUserInputState(input, Enum.UserInputState.Begin)
        task.wait(0.01)
        UserInputService:SetUserInputState(input, Enum.UserInputState.End)
    end
    
    local function simulateMouseMove()
        if isMobile then return end
        local mousePos = UserInputService:GetMouseLocation()
        local offset = Vector2.new(
            math.random(-1, 1),
            math.random(-1, 1)
        )
        UserInputService:SetMouseLocation(mousePos + offset)
        task.wait(0.01)
        UserInputService:SetMouseLocation(mousePos)
    end
    
    antiAFKTask = task.spawn(function()
        while antiAFKRunning and settings.AntiAFK do
            task.wait(5 + math.random() * 5)
            if isMobile then
                local action = math.random(1, 2)
                if action == 1 then
                    simulateCameraMove()
                else
                    simulateTouch()
                end
            else
                local action = math.random(1, 3)
                if action == 1 then
                    simulateCameraMove()
                elseif action == 2 then
                    simulateKeyPress()
                else
                    simulateMouseMove()
                end
            end
        end
    end)
    
    antiAFKConnection = RunService.Heartbeat:Connect(function()
        if not settings.AntiAFK then return end
        if tick() % 2 < 0.01 then
            if isMobile then
                local screenSize = workspace.CurrentCamera.ViewportSize
                local input = {
                    UserInputType = Enum.UserInputType.Touch,
                    Position = Vector2.new(screenSize.X * 0.5, screenSize.Y * 0.5),
                }
                UserInputService:SetUserInputState(input, Enum.UserInputState.Begin)
            else
                local input = {
                    UserInputType = Enum.UserInputType.MouseMovement,
                    Position = UserInputService:GetMouseLocation(),
                }
                UserInputService:SetUserInputState(input, Enum.UserInputState.Begin)
            end
        end
    end)
end

local function stopAntiAFK()
    antiAFKRunning = false
    if antiAFKConnection then
        antiAFKConnection:Disconnect()
        antiAFKConnection = nil
    end
    if antiAFKTask then
        task.cancel(antiAFKTask)
        antiAFKTask = nil
    end
end

-- === SMART AIM ===
local smartAimData = {
    targets = {},
    predictions = {},
    lastUpdate = 0,
    updateInterval = 0.05,
}

local function getAllMurderers()
    local result = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local role = safeGet(plr, {"Role"}, nil)
            if role and role.Value == "Murderer" then
                table.insert(result, plr)
            end
        end
    end
    return result
end

local function analyzeMovement(character)
    local torso = safeGet(character, {"HumanoidRootPart"}, nil) or safeGet(character, {"Torso"}, nil)
    if not torso then return nil end
    
    local data = {
        position = torso.Position,
        velocity = torso.Velocity or Vector3.new(0,0,0),
        acceleration = Vector3.new(0,0,0),
        direction = torso.CFrame.LookVector,
        isMoving = (torso.Velocity and torso.Velocity.Magnitude > 1) or false,
        isJumping = false,
        isSprinting = false,
    }
    
    local humanoid = safeGet(character, {"Humanoid"}, nil)
    if humanoid then
        data.isJumping = humanoid.Jump
        data.isSprinting = humanoid.Sit == false and data.isMoving and humanoid.WalkSpeed > 16
    end
    
    return data
end

local function predictPosition(character, data, predictionTime)
    if not data then return nil end
    
    local torso = safeGet(character, {"HumanoidRootPart"}, nil) or safeGet(character, {"Torso"}, nil)
    if not torso then return nil end
    
    local pos = data.position
    local vel = data.velocity
    
    if smartAimData.predictions[character] then
        local prevData = smartAimData.predictions[character]
        local accel = (vel - prevData.velocity) / smartAimData.updateInterval
        vel = vel + accel * predictionTime
    end
    
    if data.isJumping then
        vel = vel + Vector3.new(0, -20, 0) * predictionTime
    end
    
    if data.isSprinting then
        vel = vel * 1.3
    end
    
    return pos + vel * predictionTime
end

local function getBestAimPart(character, data)
    if not data then return "Torso" end
    
    local distance = (data.position - player.Character.Head.Position).Magnitude
    
    if not data.isMoving and distance < 50 then
        return "Head"
    end
    
    if data.isSprinting then
        return "Torso"
    end
    
    if data.isJumping then
        return "LeftLeg"
    end
    
    if distance > 100 then
        return "Torso"
    end
    
    return "Torso"
end

local function performSmartAim()
    if not settings.SmartAimEnabled then return end
    if aimbotPaused then return end
    
    local murderers = getAllMurderers()
    if #murderers == 0 then return end
    
    local bestTarget = nil
    local bestDistance = math.huge
    local cam = workspace.CurrentCamera
    if not cam then return end
    
    for _, murderer in ipairs(murderers) do
        local char = murderer.Character
        if char and char:IsDescendantOf(Workspace) then
            local torso = safeGet(char, {"HumanoidRootPart"}, nil) or safeGet(char, {"Torso"}, nil)
            if torso then
                local dist = (torso.Position - cam.CFrame.Position).Magnitude
                if dist < bestDistance then
                    bestDistance = dist
                    bestTarget = char
                end
            end
        end
    end
    
    if not bestTarget then return end
    
    local data = analyzeMovement(bestTarget)
    if not data then return end
    
    smartAimData.predictions[bestTarget] = data
    
    local ping = getPing()
    local predictionTime = ping / 1000 * 1.2 + 0.05
    local predictedPos = predictPosition(bestTarget, data, predictionTime)
    if not predictedPos then return end
    
    local origin = cam.CFrame.Position
    local direction = (predictedPos - origin).Unit * 500
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {player.Character}
    local result = workspace:Raycast(origin, direction, raycastParams)
    if result and not result.Instance:IsDescendantOf(bestTarget) then
        return
    end
    
    local aimPart = getBestAimPart(bestTarget, data)
    local targetPart = getAimPart(bestTarget, aimPart)
    if not targetPart then return end
    
    local finalPos = predictedPos
    if aimPart == "Head" then
        finalPos = finalPos + Vector3.new(0, 0.5, 0)
    elseif aimPart == "LeftLeg" or aimPart == "RightLeg" then
        finalPos = finalPos - Vector3.new(0, 1, 0)
    end
    
    local targetCFrame = CFrame.lookAt(cam.CFrame.Position, finalPos)
    local smoothness = settings.AimbotSmoothness or 0.15
    local distanceFactor = math.clamp(bestDistance / 100, 0.5, 1.5)
    local adaptiveSmoothness = smoothness * distanceFactor
    local currentCFrame = cam.CFrame
    local newCFrame = currentCFrame:Lerp(targetCFrame, adaptiveSmoothness)
    
    cam.CFrame = newCFrame
    
    smartAimData.lastPrediction = finalPos
    smartAimData.bestTarget = bestTarget
end

-- === ВИЗУАЛИЗАЦИЯ ПРЕДСКАЗАННОЙ ТОЧКИ ===
local predictionMarker = Instance.new("ImageLabel")
predictionMarker.Size = UDim2.new(0, 20, 0, 20)
predictionMarker.Position = UDim2.new(0.5, -10, 0.5, -10)
predictionMarker.BackgroundTransparency = 1
predictionMarker.Image = "rbxassetid://3944686470"
predictionMarker.ImageColor3 = Color3.fromRGB(0, 255, 0)
predictionMarker.Visible = false
predictionMarker.Parent = screenGui

RunService.RenderStepped:Connect(function()
    if not settings.SmartAimEnabled or not smartAimData.lastPrediction then
        predictionMarker.Visible = false
        return
    end
    
    local cam = workspace.CurrentCamera
    if not cam then return end
    
    local screenPos, onScreen = cam:WorldToScreenPoint(smartAimData.lastPrediction)
    if onScreen then
        predictionMarker.Position = UDim2.new(0, screenPos.X - 10, 0, screenPos.Y - 10)
        predictionMarker.Visible = true
    else
        predictionMarker.Visible = false
    end
end)

-- === АДАПТИВНЫЙ ЗВУК ===
local adaptiveAudioRunning = false
local adaptiveAudioConnection = nil
local originalVolumes = {}

local function getAllSounds()
    local sounds = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Sound") then
            table.insert(sounds, obj)
        end
    end
    return sounds
end

local function getDistanceToMurderer()
    local murderer = getMurderer()
    if not murderer or not murderer.Character then return nil end
    local torso = safeGet(murderer.Character, {"HumanoidRootPart"}, nil) or safeGet(murderer.Character, {"Torso"}, nil)
    if not torso then return nil end
    local playerTorso = player.Character and (safeGet(player.Character, {"HumanoidRootPart"}, nil) or safeGet(player.Character, {"Torso"}, nil))
    if not playerTorso then return nil end
    return (torso.Position - playerTorso.Position).Magnitude
end

local function isSoundFromMurderer(sound)
    if not sound or not sound.Parent then return false end
    local parent = sound.Parent
    while parent do
        if parent:IsA("Model") and parent:FindFirstChild("Humanoid") then
            local plr = Players:GetPlayerFromCharacter(parent)
            if plr and plr ~= player then
                local role = safeGet(plr, {"Role"}, nil)
                if role and role.Value == "Murderer" then
                    return true
                end
            end
        end
        parent = parent.Parent
    end
    return false
end

local function getEnvironmentType(position)
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {player.Character}
    
    local directions = {
        Vector3.new(1,0,0), Vector3.new(-1,0,0),
        Vector3.new(0,1,0), Vector3.new(0,-1,0),
        Vector3.new(0,0,1), Vector3.new(0,0,-1),
    }
    
    local walls = 0
    local distance = 10
    for _, dir in ipairs(directions) do
        local result = workspace:Raycast(position, dir * distance, raycastParams)
        if result then
            walls = walls + 1
        end
    end
    
    if walls >= 5 then return "closed" end
    if walls >= 3 then return "semi" end
    return "open"
end

local function updateAdaptiveAudio()
    if not settings.AdaptiveAudio then return end
    
    local distance = getDistanceToMurderer()
    local sounds = getAllSounds()
    
    for _, sound in ipairs(sounds) do
        if not originalVolumes[sound] then
            originalVolumes[sound] = sound.Volume
        end
        
        local isMurdererSound = isSoundFromMurderer(sound)
        local baseVolume = originalVolumes[sound] or 1
        
        if isMurdererSound and distance then
            local volumeMultiplier = math.clamp(1 - (distance / 200), 0, 1)
            sound.Volume = baseVolume * volumeMultiplier
        else
            sound.Volume = baseVolume * 0.5
        end
        
        local murderer = getMurderer()
        if murderer and murderer.Character and isMurdererSound then
            local humanoid = murderer.Character:FindFirstChild("Humanoid")
            if humanoid then
                if humanoid.WalkSpeed > 16 then
                    sound.Volume = math.min(sound.Volume * 1.5, 1)
                end
                if humanoid.Jump then
                    sound.Volume = math.min(sound.Volume * 1.3, 1)
                end
            end
        end
        
        if isMurdererSound and distance and distance < 30 then
            local envType = getEnvironmentType(sound.Parent and sound.Parent.Position or Vector3.new(0,0,0))
            if envType == "closed" then
                sound.Reverb = 0.3
            elseif envType == "semi" then
                sound.Reverb = 0.15
            else
                sound.Reverb = 0
            end
        end
    end
end

local function startAdaptiveAudio()
    if adaptiveAudioRunning then return end
    adaptiveAudioRunning = true
    adaptiveAudioConnection = RunService.Heartbeat:Connect(function()
        updateAdaptiveAudio()
    end)
end

local function stopAdaptiveAudio()
    adaptiveAudioRunning = false
    if adaptiveAudioConnection then
        adaptiveAudioConnection:Disconnect()
        adaptiveAudioConnection = nil
    end
    for sound, vol in pairs(originalVolumes) do
        if sound and sound.Parent then
            sound.Volume = vol
            sound.Reverb = 0
        end
    end
    originalVolumes = {}
end

-- === PERFECT SHOT ===
local perfectShotData = {
    smoothPredictions = {},
    missOffset = Vector3.new(0,0,0),
    correctionFactor = 0.1,
    lastMiss = nil,
}

local function getSmoothedPrediction(character, rawPos)
    if not perfectShotData.smoothPredictions[character] then
        perfectShotData.smoothPredictions[character] = rawPos
    end
    local prev = perfectShotData.smoothPredictions[character]
    local smoothed = prev + (rawPos - prev) * 0.3
    perfectShotData.smoothPredictions[character] = smoothed
    return smoothed
end

local function getAdaptiveSpread(character, data)
    if not data then return 0 end
    local speed = data.velocity.Magnitude
    if speed < 5 then return 0 end
    if speed < 15 then return 0.3 end
    if speed < 25 then return 0.6 end
    return 1.0
end

local function getDangerScore(character)
    local torso = safeGet(character, {"HumanoidRootPart"}, nil) or safeGet(character, {"Torso"}, nil)
    if not torso then return 0 end
    local dist = (torso.Position - player.Character.Head.Position).Magnitude
    local humanoid = character:FindFirstChild("Humanoid")
    local health = humanoid and humanoid.Health or 100
    return (100 / (dist + 1)) * (health / 100)
end

local function drawTracer(from, to)
    local tracer = Instance.new("Part")
    local distance = (from - to).Magnitude
    if distance < 0.5 then return end
    tracer.Size = Vector3.new(0.1, 0.1, distance)
    tracer.CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -distance / 2)
    tracer.Material = Enum.Material.Neon
    tracer.Color = Color3.fromRGB(255, 255, 100)
    tracer.Anchored = true
    tracer.CanCollide = false
    tracer.Parent = workspace
    game:GetService("Debris"):AddItem(tracer, 0.2)
end

local function getPerfectShotAimPoint(character)
    local data = analyzeMovement(character)
    if not data then return nil end
    
    local ping = getPing()
    local predictionTime = ping / 1000 * 1.2 + 0.05
    local rawPrediction = predictPosition(character, data, predictionTime)
    if not rawPrediction then return nil end
    
    local smoothedPos = getSmoothedPrediction(character, rawPrediction)
    
    local spread = getAdaptiveSpread(character, data)
    local aimPart = getBestAimPart(character, data)
    local targetPart = getAimPart(character, aimPart)
    if not targetPart then return nil end
    
    local finalPos = smoothedPos
    if aimPart == "Head" then
        finalPos = finalPos + Vector3.new(0, 0.5, 0)
    elseif aimPart == "LeftLeg" or aimPart == "RightLeg" then
        finalPos = finalPos - Vector3.new(0, 1, 0)
    end
    
    finalPos = finalPos + perfectShotData.missOffset
    
    local cam = workspace.CurrentCamera
    if cam then
        drawTracer(cam.CFrame.Position, finalPos)
    end
    
    return finalPos
end

-- === ФУНКЦИИ ШЕЙДЕРОВ ===
local function applyTimePreset(preset)
    if preset == "Custom" then return end
    local data = timePresets[preset]
    if not data then return end
    for k, v in pairs(data) do
        settings[k] = v
    end
    settings.TimeOfDay = preset
    applyShaderSettings()
    saveSettings()
end

local function applyShaderSettings()
    if not settings.ShaderEnabled then
        Lighting.SkyColor = Color3.fromRGB(135, 206, 235)
        Lighting.FogColor = Color3.fromRGB(135, 206, 235)
        Lighting.Ambient = Color3.fromRGB(180, 180, 200)
        Lighting.FogEnd = 1000
        Lighting.Brightness = 1
        return
    end
    TweenService:Create(Lighting, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
        SkyColor = getColor("SkyR","SkyG","SkyB"),
        FogColor = getColor("FogR","FogG","FogB"),
        Ambient = getColor("AmbientR","AmbientG","AmbientB"),
        FogEnd = settings.FogEnd,
        Brightness = settings.Brightness,
    }):Play()
end

local function applyReflections()
    if settings.ReflectionEnabled then
        local bloom = Instance.new("BloomEffect")
        bloom.Name = "ShaderBloom"
        bloom.Intensity = settings.ReflectionIntensity * 0.5
        bloom.Size = settings.ReflectionBlur * 10
        bloom.Parent = Lighting
        local colorCorrection = Instance.new("ColorCorrectionEffect")
        colorCorrection.Name = "ShaderColorCorrection"
        colorCorrection.Saturation = 1 + settings.ReflectionIntensity * 0.2
        colorCorrection.Parent = Lighting
        local sunRays = Instance.new("SunRaysEffect")
        sunRays.Name = "ShaderSunRays"
        sunRays.Intensity = settings.ReflectionIntensity * 0.3
        sunRays.Parent = Lighting
    else
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("BloomEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("SunRaysEffect") then
                v:Destroy()
            end
        end
    end
end

local function applyFOV()
    local cam = workspace.CurrentCamera
    if cam then
        cam.FieldOfView = settings.FOV
    end
end

-- === ФУНКЦИЯ ПОЛУЧЕНИЯ ЧАСТИ ТЕЛА ===
local function getAimPart(character, partName)
    local partNames = {
        ["Torso"] = {"HumanoidRootPart", "Torso"},
        ["Head"] = {"Head"},
        ["LeftArm"] = {"LeftArm", "LeftUpperArm"},
        ["RightArm"] = {"RightArm", "RightUpperArm"},
        ["LeftLeg"] = {"LeftLeg", "LeftLowerLeg"},
        ["RightLeg"] = {"RightLeg", "RightLowerLeg"},
    }
    local list = partNames[partName] or partNames["Torso"]
    for _, name in ipairs(list) do
        local part = safeGet(character, {name}, nil)
        if part then return part end
    end
    return safeGet(character, {"HumanoidRootPart"}, nil) or safeGet(character, {"Torso"}, nil)
end

local function getRandomPart(character)
    local allParts = {"Head", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "Torso"}
    local chosen = allParts[math.random(1, #allParts)]
    return getAimPart(character, chosen)
end

local function getAimPoint(character)
    local targetPart
    local ping = getPing()
    local predictionTime = ping / 1000 * settings.PredictionMultiplier
    
    if settings.AimMode == "random_part" then
        targetPart = getRandomPart(character)
    elseif settings.AimMode == "random_offset" then
        targetPart = getAimPart(character, settings.AimPart)
        if targetPart then
            local pos = targetPart.Position
            if settings.PredictionEnabled and targetPart.Velocity then
                pos = pos + targetPart.Velocity * predictionTime
            end
            local offset = Vector3.new(
                (math.random() - 0.5) * 2 * settings.AimRandomOffset,
                (math.random() - 0.5) * 2 * settings.AimRandomOffset,
                (math.random() - 0.5) * 2 * settings.AimRandomOffset
            )
            return pos + offset
        end
    else
        targetPart = getAimPart(character, settings.AimPart)
        if targetPart then
            local pos = targetPart.Position
            if settings.PredictionEnabled and targetPart.Velocity then
                pos = pos + targetPart.Velocity * predictionTime
            end
            return pos
        end
    end
    
    if targetPart then
        return targetPart.Position
    end
    return nil
end

-- === ПОИСК И ВЗЯТИЕ ПИСТОЛЕТА ===
local function findAndEquipGun()
    local character = player.Character
    if not character then return nil end
    
    local tool = character:FindFirstChildOfClass("Tool")
    if tool and (tool.Name:lower():find("gun") or tool.Name:lower():find("pistol") or tool.Name:lower():find("revolver")) then
        return tool
    end
    
    local gunSource = settings.GunSource
    
    if gunSource == "both" or gunSource == "inventory" then
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, item in ipairs(backpack:GetChildren()) do
                if item:IsA("Tool") and (item.Name:lower():find("gun") or item.Name:lower():find("pistol") or item.Name:lower():find("revolver")) then
                    item.Parent = character
                    return item
                end
            end
        end
    end
    
    if gunSource == "both" or gunSource == "ground" then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Tool") and (obj.Name:lower():find("gun") or obj.Name:lower():find("pistol") or obj.Name:lower():find("revolver")) then
                if not obj:IsDescendantOf(Players) then
                    obj.Parent = character
                    return obj
                end
            end
        end
    end
    
    return nil
end

-- === ПРЕДВАРИТЕЛЬНЫЙ РАСЧЁТ ===
local precomputedAimPoint = nil
local precomputedTarget = nil
local precomputedGun = nil
local precomputedPerfectShotPoint = nil

RunService.RenderStepped:Connect(function()
    if settings.AimbotEnabled or settings.SmartAimEnabled then
        local murderer = getMurderer()
        if murderer and murderer.Character and murderer.Character:IsDescendantOf(Workspace) then
            precomputedTarget = murderer.Character
            precomputedAimPoint = getAimPoint(murderer.Character)
            local gun = player.Character and player.Character:FindFirstChildOfClass("Tool")
            if gun and (gun.Name:lower():find("gun") or gun.Name:lower():find("pistol") or gun.Name:lower():find("revolver")) then
                precomputedGun = gun
            else
                precomputedGun = nil
            end
        else
            precomputedTarget = nil
            precomputedAimPoint = nil
        end
    end
    
    if settings.PerfectShotEnabled then
        local murderer = getMurderer()
        if murderer and murderer.Character and murderer.Character:IsDescendantOf(Workspace) then
            precomputedPerfectShotPoint = getPerfectShotAimPoint(murderer.Character)
        else
            precomputedPerfectShotPoint = nil
        end
    end
end)

-- === ЛОГИКА ПОДСВЕТОК ===
local murdererHighlight = nil
local sheriffHighlight = nil
local gunHighlight = nil
local droppedGunHighlight = nil

local function createHighlight(obj, color, fill)
    if not obj or not obj:IsDescendantOf(Workspace) then return nil end
    local h = Instance.new("Highlight")
    h.Parent = obj
    h.FillColor = color
    h.FillTransparency = 1 - fill
    h.OutlineColor = color
    h.OutlineTransparency = 0.0
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Adornee = obj
    return h
end

local function getMurderer()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local role = safeGet(plr, {"Role"}, nil)
            if role and role.Value == "Murderer" then return plr end
            if plr.Name == "Murderer" or plr.DisplayName == "Murderer" then return plr end
        end
    end
    return nil
end

local function getSheriff()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local role = safeGet(plr, {"Role"}, nil)
            if role and (role.Value == "Sheriff" or role.Value == "Hero") then return plr end
            if plr.Character then
                local tool = plr.Character:FindFirstChildOfClass("Tool")
                if tool and (tool.Name:lower():find("gun") or tool.Name:lower():find("pistol") or tool.Name:lower():find("revolver")) then
                    return plr
                end
            end
        end
    end
    return nil
end

local function getDroppedGun()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if (obj:IsA("Tool") or obj:IsA("Part")) and obj:IsDescendantOf(Workspace) then
            local name = obj.Name:lower()
            if name:find("gun") or name:find("pistol") or name:find("revolver") or name:find("weapon") then
                if not obj:IsDescendantOf(Players) then
                    return obj
                end
            end
        end
    end
    return nil
end

function updateAllHighlights()
    if settings.MurdererEnabled then
        local m = getMurderer()
        if m and m.Character and m.Character:IsDescendantOf(Workspace) then
            if not murdererHighlight or not murdererHighlight.Parent then
                murdererHighlight = createHighlight(m.Character, getColor("MurdererR","MurdererG","MurdererB"), settings.MurdererFill)
                local bill = Instance.new("BillboardGui")
                bill.Name = "MurdererTag"
                bill.Size = UDim2.new(0, 200, 0, 50)
                bill.Adornee = safeGet(m.Character, {"Head"}, nil) or safeGet(m.Character, {"HumanoidRootPart"}, nil)
                bill.StudsOffset = Vector3.new(0, 2.5, 0)
                bill.Parent = m.Character
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = L.MURDERER_TAG
                lbl.TextColor3 = Color3.fromRGB(255, 0, 0)
                lbl.TextScaled = true
                lbl.Font = Enum.Font.SourceSansBold
                lbl.Parent = bill
            else
                murdererHighlight.FillColor = getColor("MurdererR","MurdererG","MurdererB")
                murdererHighlight.FillTransparency = 1 - settings.MurdererFill
                murdererHighlight.OutlineColor = getColor("MurdererR","MurdererG","MurdererB")
                local bill = m.Character:FindFirstChild("MurdererTag")
                if bill then
                    local lbl = bill:FindFirstChildOfClass("TextLabel")
                    if lbl then lbl.Text = L.MURDERER_TAG end
                end
            end
        else
            if murdererHighlight then murdererHighlight:Destroy(); murdererHighlight = nil end
        end
    else
        if murdererHighlight then murdererHighlight:Destroy(); murdererHighlight = nil end
    end
    
    if settings.SheriffEnabled then
        local s = getSheriff()
        if s and s.Character and s.Character:IsDescendantOf(Workspace) then
            if not sheriffHighlight or not sheriffHighlight.Parent then
                sheriffHighlight = createHighlight(s.Character, getColor("SheriffR","SheriffG","SheriffB"), settings.SheriffFill)
            else
                sheriffHighlight.FillColor = getColor("SheriffR","SheriffG","SheriffB")
                sheriffHighlight.FillTransparency = 1 - settings.SheriffFill
                sheriffHighlight.OutlineColor = getColor("SheriffR","SheriffG","SheriffB")
            end
        else
            if sheriffHighlight then sheriffHighlight:Destroy(); sheriffHighlight = nil end
        end
    else
        if sheriffHighlight then sheriffHighlight:Destroy(); sheriffHighlight = nil end
    end
    
    if settings.GunEnabled then
        local s = getSheriff()
        if s and s.Character then
            local tool = s.Character:FindFirstChildOfClass("Tool")
            if tool and (tool.Name:lower():find("gun") or tool.Name:lower():find("pistol") or tool.Name:lower():find("revolver")) then
                if not gunHighlight or not gunHighlight.Parent then
                    gunHighlight = createHighlight(tool, getColor("GunR","GunG","GunB"), settings.GunFill)
                else
                    gunHighlight.FillColor = getColor("GunR","GunG","GunB")
                    gunHighlight.FillTransparency = 1 - settings.GunFill
                    gunHighlight.OutlineColor = getColor("GunR","GunG","GunB")
                end
            else
                if gunHighlight then gunHighlight:Destroy(); gunHighlight = nil end
            end
        else
            if gunHighlight then gunHighlight:Destroy(); gunHighlight = nil end
        end
    else
        if gunHighlight then gunHighlight:Destroy(); gunHighlight = nil end
    end
    
    if settings.DroppedGunEnabled then
        local d = getDroppedGun()
        if d then
            if not droppedGunHighlight or not droppedGunHighlight.Parent then
                droppedGunHighlight = createHighlight(d, getColor("DroppedGunR","DroppedGunG","DroppedGunB"), settings.DroppedGunFill)
            else
                droppedGunHighlight.FillColor = getColor("DroppedGunR","DroppedGunG","DroppedGunB")
                droppedGunHighlight.FillTransparency = 1 - settings.DroppedGunFill
                droppedGunHighlight.OutlineColor = getColor("DroppedGunR","DroppedGunG","DroppedGunB")
            end
        else
            if droppedGunHighlight then droppedGunHighlight:Destroy(); droppedGunHighlight = nil end
        end
    else
        if droppedGunHighlight then droppedGunHighlight:Destroy(); droppedGunHighlight = nil end
    end
end

RunService.Heartbeat:Connect(updateAllHighlights)
task.wait(0.5)
updateAllHighlights()

-- === АВТОНАВОДКА ===
local aimbotPaused = false

local function getClosestMurderer()
    local murderer = getMurderer()
    if not murderer or not murderer.Character then return nil end
    local char = murderer.Character
    if not char:IsDescendantOf(Workspace) then return nil end
    local torso = safeGet(char, {"HumanoidRootPart"}, nil) or safeGet(char, {"Torso"}, nil)
    if not torso then return nil end
    return torso
end

local function isMurdererVisible(targetPart)
    if not targetPart then return false end
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local screenPos, onScreen = cam:WorldToScreenPoint(targetPart.Position)
    if not onScreen then return false end
    local origin = cam.CFrame.Position
    local direction = (targetPart.Position - origin).Unit * 500
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {player.Character}
    local result = workspace:Raycast(origin, direction, raycastParams)
    if result then
        local hit = result.Instance
        if hit and hit:IsDescendantOf(targetPart.Parent) then return true end
        if hit and hit.Parent and hit.Parent:FindFirstChild("Humanoid") then return true end
        return false
    end
    return true
end

local function performAimbot()
    if settings.SmartAimEnabled then return end
    if not settings.AimbotEnabled then return end
    if aimbotPaused then return end
    local targetPart = getClosestMurderer()
    if not targetPart then return end
    if not isMurdererVisible(targetPart) then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local targetPos = targetPart.Position
    if settings.PredictionEnabled and targetPart.Velocity then
        local ping = getPing()
        local predictionTime = ping / 1000 * settings.PredictionMultiplier
        targetPos = targetPos + targetPart.Velocity * predictionTime
    end
    local currentCFrame = cam.CFrame
    local targetCFrame = CFrame.lookAt(currentCFrame.Position, targetPos)
    local smoothness = settings.AimbotSmoothness or 0.15
    local newCFrame = currentCFrame:Lerp(targetCFrame, smoothness)
    cam.CFrame = newCFrame
end

RunService.RenderStepped:Connect(function()
    performAimbot()
end)

RunService.RenderStepped:Connect(function()
    performSmartAim()
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        aimbotPaused = true
    end
end)

UserInputService.InputEnded:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        task.wait(0.1)
        aimbotPaused = false
    end
end)

-- === ВЫСТРЕЛ (МАКСИМАЛЬНО БЫСТРЫЙ) ===
local lastShotTime = 0
local shotCooldown = 0.01

local function shootMurderer()
    local now = tick()
    if now - lastShotTime < shotCooldown then return end
    lastShotTime = now
    
    local aimPoint = nil
    local character = nil
    
    if settings.PerfectShotEnabled and precomputedPerfectShotPoint then
        aimPoint = precomputedPerfectShotPoint
        character = getMurderer() and getMurderer().Character
    elseif settings.AimbotEnabled or settings.SmartAimEnabled then
        aimPoint = precomputedAimPoint
        character = precomputedTarget
    end
    
    if not aimPoint or not character then
        local murderer = getMurderer()
        if not murderer or not murderer.Character then
            displayLabel.Text = L.MURDERER_NOT_FOUND
            task.spawn(function()
                task.wait(0.3)
                displayLabel.Text = L.SHOOT_BUTTON
            end)
            return
        end
        character = murderer.Character
        if settings.PerfectShotEnabled then
            aimPoint = getPerfectShotAimPoint(character)
        else
            aimPoint = getAimPoint(character)
        end
        if not aimPoint then
            displayLabel.Text = L.MISS
            task.spawn(function()
                task.wait(0.3)
                displayLabel.Text = L.SHOOT_BUTTON
            end)
            return
        end
    end
    
    local gun = precomputedGun or (player.Character and player.Character:FindFirstChildOfClass("Tool"))
    if not gun or not (gun.Name:lower():find("gun") or gun.Name:lower():find("pistol") or gun.Name:lower():find("revolver")) then
        local newGun = findAndEquipGun()
        if not newGun then
            displayLabel.Text = L.GUN_NOT_FOUND
            task.spawn(function()
                task.wait(0.3)
                displayLabel.Text = L.SHOOT_BUTTON
            end)
            return
        end
        gun = newGun
        precomputedGun = gun
    end
    
    local isSheriff = safeGet(player, {"Role"}, nil) and (player.Role.Value == "Sheriff" or player.Role.Value == "Hero")
    if not (isSheriff or gun) then
        displayLabel.Text = L.NOT_SHERIFF
        task.spawn(function()
            task.wait(0.3)
            displayLabel.Text = L.SHOOT_BUTTON
        end)
        return
    end
    
    if aimPoint then
        local flash = Instance.new("Part")
        flash.Shape = Enum.PartType.Ball
        flash.Size = Vector3.new(0.5, 0.5, 0.5)
        flash.Position = aimPoint
        flash.Material = Enum.Material.Neon
        flash.Color = Color3.fromRGB(255, 50, 50)
        flash.Anchored = true
        flash.CanCollide = false
        flash.Parent = workspace
        game:GetService("Debris"):AddItem(flash, 0.1)
    end
    
    local remote = game:GetService("ReplicatedStorage"):FindFirstChild("ShootEvent")
    if remote then
        remote:FireServer(aimPoint, nil)
    else
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.Health = 0
            if murdererHighlight then murdererHighlight:Destroy(); murdererHighlight = nil end
        end
    end
    
    displayLabel.Text = L.HIT
    task.spawn(function()
        task.wait(0.2)
        displayLabel.Text = L.SHOOT_BUTTON
    end)
end

mainButton.MouseButton1Click:Connect(shootMurderer)

-- === ОБРАБОТКА БИНДОВ ===
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local key = input.KeyCode
        
        if key == settings.ShootKey then
            shootMurderer()
        end
        
        if key == settings.AimbotKey then
            settings.AimbotEnabled = not settings.AimbotEnabled
            aimbotButton.BackgroundColor3 = settings.AimbotEnabled and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
            saveSettings()
        end
        
        if key == settings.ShadersKey then
            settings.ShaderEnabled = not settings.ShaderEnabled
            applyShaderSettings()
            saveSettings()
            if shaderWin.window.Visible then updateShaderWindow() end
        end
    end
end)

-- === ОБНОВЛЕНИЕ ОКНА НАСТРОЕК ===
function updateSettingsWindow()
    for _, child in ipairs(settingsWin.content:GetChildren()) do child:Destroy() end
    local y = 5
    
    local tabFrame = Instance.new("Frame")
    tabFrame.Size = UDim2.new(1, 0, 0, 35)
    tabFrame.Position = UDim2.new(0, 0, 0, y)
    tabFrame.BackgroundTransparency = 1
    tabFrame.Parent = settingsWin.content
    y = y + 40
    
    local tabData = {
        {icon = "🖥️", key = "interface"},
        {icon = "🎯", key = "scope"},
        {icon = "🎮", key = "game"},
        {icon = "🤖", key = "aimbot"},
        {icon = "💡", key = "highlights"},
        {icon = "⌨️", key = "binds"},
    }
    local currentTab = 1
    local tabButtons = {}
    
    for i, data in ipairs(tabData) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1/#tabData, -4, 1, 0)
        btn.Position = UDim2.new((i-1)/#tabData, 2, 0, 0)
        btn.BackgroundColor3 = (i == 1) and Color3.fromRGB(70, 70, 80) or Color3.fromRGB(45, 45, 52)
        btn.BackgroundTransparency = 0.3
        btn.BorderSizePixel = 0
        btn.Text = data.icon
        btn.TextColor3 = (i == 1) and Color3.fromRGB(255,255,255) or Color3.fromRGB(180,180,180)
        btn.TextScaled = true
        btn.Font = Enum.Font.SourceSansBold
        btn.Parent = tabFrame
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 8)
        btnCorner.Parent = btn
        tabButtons[i] = btn
        
        btn.MouseButton1Click:Connect(function()
            currentTab = i
            for j, b in ipairs(tabButtons) do
                b.BackgroundColor3 = (j == i) and Color3.fromRGB(70, 70, 80) or Color3.fromRGB(45, 45, 52)
                b.TextColor3 = (j == i) and Color3.fromRGB(255,255,255) or Color3.fromRGB(180,180,180)
            end
            updateSettingsWindow()
        end)
    end
    
    local contentY = 5
    
    -- Интерфейс
    if currentTab == 1 then
        local sectionHeight = createSection(settingsWin.content, y + contentY, L.SECTION_INTERFACE)
        contentY = contentY + sectionHeight
        createSlider(settingsWin.content, y + contentY, L.TOP_ICON_SIZE, 20, 50, 1, function() return settings.IconSizeTop end, function(v) settings.IconSizeTop = math.round(v); updateTopIcons(); saveSettings() end)
        contentY = contentY + 35
        createSlider(settingsWin.content, y + contentY, L.BUTTON_SIZE, 30, 150, 2, function() return settings.ButtonSize end, function(v) settings.ButtonSize = math.round(v); updateDisplay(); saveSettings() end)
        contentY = contentY + 35
        createSlider(settingsWin.content, y + contentY, L.BUTTON_TRANSPARENCY, 0, 1, 0.05, function() return settings.Transparency end, function(v) settings.Transparency = v; updateDisplay(); saveSettings() end)
        contentY = contentY + 35
        createColorPicker(settingsWin.content, y + contentY, L.BUTTON_COLOR, function() return settings.ButtonColor end, function(v) settings.ButtonColor = v; updateDisplay(); saveSettings() end)
    
    -- Прицел
    elseif currentTab == 2 then
        local sectionHeight = createSection(settingsWin.content, y + contentY, L.SECTION_SCOPE)
        contentY = contentY + sectionHeight
        createColorPicker(settingsWin.content, y + contentY, L.CROSSHAIR_COLOR, function() return settings.CrosshairColor end, function(v) settings.CrosshairColor = v; updateDisplay(); saveSettings() end)
        contentY = contentY + 35
        createSlider(settingsWin.content, y + contentY, L.FOV, 50, 120, 1, function() return settings.FOV end, function(v) settings.FOV = math.round(v); applyFOV(); saveSettings() end)
        contentY = contentY + 35
        
        local modeFrame = Instance.new("Frame")
        modeFrame.Size = UDim2.new(1, 0, 0, 30)
        modeFrame.Position = UDim2.new(0, 0, 0, y + contentY)
        modeFrame.BackgroundTransparency = 1
        modeFrame.Parent = settingsWin.content
        local modeLabel = Instance.new("TextLabel")
        modeLabel.Size = UDim2.new(0.5, 0, 1, 0)
        modeLabel.BackgroundTransparency = 1
        modeLabel.Text = L.MODE
        modeLabel.TextColor3 = Color3.fromRGB(220,220,220)
        modeLabel.TextScaled = true
        modeLabel.TextXAlignment = Enum.TextXAlignment.Left
        modeLabel.Font = Enum.Font.SourceSans
        modeLabel.Parent = modeFrame
        local modeToggle = Instance.new("TextButton")
        modeToggle.Size = UDim2.new(0, 80, 0, 26)
        modeToggle.Position = UDim2.new(0.7, 0, 0, 2)
        modeToggle.BackgroundColor3 = Color3.fromRGB(50,50,55)
        modeToggle.Text = settings.DisplayMode == "text" and L.MODE_TEXT or (settings.DisplayMode == "icon" and L.MODE_ICON or L.MODE_BOTH)
        modeToggle.TextColor3 = Color3.fromRGB(255,255,255)
        modeToggle.TextScaled = true
        modeToggle.Font = Enum.Font.SourceSansBold
        modeToggle.Parent = modeFrame
        local modeCorner = Instance.new("UICorner")
        modeCorner.CornerRadius = UDim.new(0, 6)
        modeCorner.Parent = modeToggle
        modeToggle.MouseButton1Click:Connect(function()
            local modes = {"text", "icon", "both"}
            local currentIdx = table.find(modes, settings.DisplayMode) or 1
            local nextIdx = currentIdx % #modes + 1
            settings.DisplayMode = modes[nextIdx]
            modeToggle.Text = settings.DisplayMode == "text" and L.MODE_TEXT or (settings.DisplayMode == "icon" and L.MODE_ICON or L.MODE_BOTH)
            updateDisplay()
            saveSettings()
        end)
        contentY = contentY + 35
        
        local iconFrame = Instance.new("Frame")
        iconFrame.Size = UDim2.new(1, 0, 0, 30)
        iconFrame.Position = UDim2.new(0, 0, 0, y + contentY)
        iconFrame.BackgroundTransparency = 1
        iconFrame.Parent = settingsWin.content
        local iconLabel = Instance.new("TextLabel")
        iconLabel.Size = UDim2.new(0.35, 0, 1, 0)
        iconLabel.BackgroundTransparency = 1
        iconLabel.Text = L.ICON_ID
        iconLabel.TextColor3 = Color3.fromRGB(220,220,220)
        iconLabel.TextScaled = true
        iconLabel.TextXAlignment = Enum.TextXAlignment.Left
        iconLabel.Font = Enum.Font.SourceSans
        iconLabel.Parent = iconFrame
        local iconInput = Instance.new("TextBox")
        iconInput.Size = UDim2.new(0.5, 0, 0.8, 0)
        iconInput.Position = UDim2.new(0.4, 0, 0.1, 0)
        iconInput.BackgroundColor3 = Color3.fromRGB(50,50,55)
        iconInput.TextColor3 = Color3.fromRGB(255,255,255)
        iconInput.Text = settings.IconImage
        iconInput.TextScaled = true
        iconInput.Font = Enum.Font.SourceSans
        iconInput.Parent = iconFrame
        local iconCorner = Instance.new("UICorner")
        iconCorner.CornerRadius = UDim.new(0, 4)
        iconCorner.Parent = iconInput
        iconInput.FocusLost:Connect(function()
            settings.IconImage = iconInput.Text
            updateDisplay()
            saveSettings()
        end)
        contentY = contentY + 35
        createSlider(settingsWin.content, y + contentY, L.ICON_SIZE, 0.3, 1.5, 0.05, function() return settings.IconSize end, function(v) settings.IconSize = v; updateDisplay(); saveSettings() end)
        contentY = contentY + 35
        
        local textFrame = Instance.new("Frame")
        textFrame.Size = UDim2.new(1, 0, 0, 30)
        textFrame.Position = UDim2.new(0, 0, 0, y + contentY)
        textFrame.BackgroundTransparency = 1
        textFrame.Parent = settingsWin.content
        local textLabel = Instance.new("TextLabel")
        textLabel.Size = UDim2.new(0.3, 0, 1, 0)
        textLabel.BackgroundTransparency = 1
        textLabel.Text = L.TEXT_LABEL
        textLabel.TextColor3 = Color3.fromRGB(220,220,220)
        textLabel.TextScaled = true
        textLabel.TextXAlignment = Enum.TextXAlignment.Left
        textLabel.Font = Enum.Font.SourceSans
        textLabel.Parent = textFrame
        local textInput = Instance.new("TextBox")
        textInput.Size = UDim2.new(0.5, 0, 0.8, 0)
        textInput.Position = UDim2.new(0.35, 0, 0.1, 0)
        textInput.BackgroundColor3 = Color3.fromRGB(50,50,55)
        textInput.TextColor3 = Color3.fromRGB(255,255,255)
        textInput.Text = settings.TextContent
        textInput.TextScaled = true
        textInput.Font = Enum.Font.SourceSans
        textInput.Parent = textFrame
        local textCorner = Instance.new("UICorner")
        textCorner.CornerRadius = UDim.new(0, 4)
        textCorner.Parent = textInput
        textInput.FocusLost:Connect(function()
            settings.TextContent = textInput.Text
            updateDisplay()
            saveSettings()
        end)
        contentY = contentY + 35
        createSlider(settingsWin.content, y + contentY, L.TEXT_SIZE, 8, 60, 1, function() return settings.TextSize end, function(v) settings.TextSize = math.round(v); updateDisplay(); saveSettings() end)
        contentY = contentY + 35
        
        local fontFrame = Instance.new("Frame")
        fontFrame.Size = UDim2.new(1, 0, 0, 30)
        fontFrame.Position = UDim2.new(0, 0, 0, y + contentY)
        fontFrame.BackgroundTransparency = 1
        fontFrame.Parent = settingsWin.content
        local fontLabel = Instance.new("TextLabel")
        fontLabel.Size = UDim2.new(0.3, 0, 1, 0)
        fontLabel.BackgroundTransparency = 1
        fontLabel.Text = L.FONT
        fontLabel.TextColor3 = Color3.fromRGB(220,220,220)
        fontLabel.TextScaled = true
        fontLabel.TextXAlignment = Enum.TextXAlignment.Left
        fontLabel.Font = Enum.Font.SourceSans
        fontLabel.Parent = fontFrame
        local fontToggle = Instance.new("TextButton")
        fontToggle.Size = UDim2.new(0, 80, 0, 26)
        fontToggle.Position = UDim2.new(0.7, 0, 0, 2)
        fontToggle.BackgroundColor3 = Color3.fromRGB(50,50,55)
        fontToggle.Text = fontNames[settings.TextFont] or fontNames[1]
        fontToggle.TextColor3 = Color3.fromRGB(255,255,255)
        fontToggle.TextScaled = true
        fontToggle.Font = Enum.Font.SourceSansBold
        fontToggle.Parent = fontFrame
        local fontCorner = Instance.new("UICorner")
        fontCorner.CornerRadius = UDim.new(0, 6)
        fontCorner.Parent = fontToggle
        fontToggle.MouseButton1Click:Connect(function()
            local nextIdx = settings.TextFont % #fontNames + 1
            settings.TextFont = nextIdx
            fontToggle.Text = fontNames[nextIdx]
            updateDisplay()
            saveSettings()
        end)
    
    -- Игровые
    elseif currentTab == 3 then
        local sectionHeight = createSection(settingsWin.content, y + contentY, L.SECTION_GAME)
        contentY = contentY + sectionHeight
        
        local gsFrame = Instance.new("Frame")
        gsFrame.Size = UDim2.new(1, 0, 0, 30)
        gsFrame.Position = UDim2.new(0, 0, 0, y + contentY)
        gsFrame.BackgroundTransparency = 1
        gsFrame.Parent = settingsWin.content
        local gsLabel = Instance.new("TextLabel")
        gsLabel.Size = UDim2.new(0.5, 0, 1, 0)
        gsLabel.BackgroundTransparency = 1
        gsLabel.Text = L.GUN_SOURCE
        gsLabel.TextColor3 = Color3.fromRGB(220,220,220)
        gsLabel.TextScaled = true
        gsLabel.TextXAlignment = Enum.TextXAlignment.Left
        gsLabel.Font = Enum.Font.SourceSans
        gsLabel.Parent = gsFrame
        local gsToggle = Instance.new("TextButton")
        gsToggle.Size = UDim2.new(0, 80, 0, 26)
        gsToggle.Position = UDim2.new(0.7, 0, 0, 2)
        gsToggle.BackgroundColor3 = Color3.fromRGB(50,50,55)
        gsToggle.Text = settings.GunSource == "both" and L.GUN_SOURCE_BOTH or (settings.GunSource == "inventory" and L.GUN_SOURCE_INVENTORY or L.GUN_SOURCE_GROUND)
        gsToggle.TextColor3 = Color3.fromRGB(255,255,255)
        gsToggle.TextScaled = true
        gsToggle.Font = Enum.Font.SourceSansBold
        gsToggle.Parent = gsFrame
        local gsCorner = Instance.new("UICorner")
        gsCorner.CornerRadius = UDim.new(0, 6)
        gsCorner.Parent = gsToggle
        gsToggle.MouseButton1Click:Connect(function()
            local sources = {"both", "inventory", "ground"}
            local currentIdx = table.find(sources, settings.GunSource) or 1
            local nextIdx = currentIdx % #sources + 1
            settings.GunSource = sources[nextIdx]
            gsToggle.Text = settings.GunSource == "both" and L.GUN_SOURCE_BOTH or (settings.GunSource == "inventory" and L.GUN_SOURCE_INVENTORY or L.GUN_SOURCE_GROUND)
            saveSettings()
        end)
        contentY = contentY + 35
        
        local langFrame = Instance.new("Frame")
        langFrame.Size = UDim2.new(1, 0, 0, 30)
        langFrame.Position = UDim2.new(0, 0, 0, y + contentY)
        langFrame.BackgroundTransparency = 1
        langFrame.Parent = settingsWin.content
        local langLabel = Instance.new("TextLabel")
        langLabel.Size = UDim2.new(0.4, 0, 1, 0)
        langLabel.BackgroundTransparency = 1
        langLabel.Text = L.LANGUAGE
        langLabel.TextColor3 = Color3.fromRGB(220,220,220)
        langLabel.TextScaled = true
        langLabel.TextXAlignment = Enum.TextXAlignment.Left
        langLabel.Font = Enum.Font.SourceSans
        langLabel.Parent = langFrame
        local langToggle = Instance.new("TextButton")
        langToggle.Size = UDim2.new(0, 80, 0, 26)
        langToggle.Position = UDim2.new(0.7, 0, 0, 2)
        langToggle.BackgroundColor3 = Color3.fromRGB(50,50,55)
        langToggle.Text = settings.Language
        langToggle.TextColor3 = Color3.fromRGB(255,255,255)
        langToggle.TextScaled = true
        langToggle.Font = Enum.Font.SourceSansBold
        langToggle.Parent = langFrame
        local langCorner = Instance.new("UICorner")
        langCorner.CornerRadius = UDim.new(0, 6)
        langCorner.Parent = langToggle
        langToggle.MouseButton1Click:Connect(function()
            local langs = {"Русский", "Українська", "English"}
            local currentIdx = table.find(langs, settings.Language) or 1
            local nextIdx = currentIdx % #langs + 1
            settings.Language = langs[nextIdx]
            L = LANGUAGES[settings.Language]
            langToggle.Text = settings.Language
            saveSettings()
            updateSettingsWindow()
            updateShaderWindow()
            updateDisplay()
        end)
        contentY = contentY + 35
        
        -- Anti-AFK
        local afkFrame = Instance.new("Frame")
        afkFrame.Size = UDim2.new(1, 0, 0, 30)
        afkFrame.Position = UDim2.new(0, 0, 0, y + contentY)
        afkFrame.BackgroundTransparency = 1
        afkFrame.Parent = settingsWin.content
        local afkLabel = Instance.new("TextLabel")
        afkLabel.Size = UDim2.new(0.5, 0, 1, 0)
        afkLabel.BackgroundTransparency = 1
        afkLabel.Text = L.ANTI_AFK
        afkLabel.TextColor3 = Color3.fromRGB(220,220,220)
        afkLabel.TextScaled = true
        afkLabel.TextXAlignment = Enum.TextXAlignment.Left
        afkLabel.Font = Enum.Font.SourceSans
        afkLabel.Parent = afkFrame
        local afkToggle = Instance.new("TextButton")
        afkToggle.Size = UDim2.new(0, 50, 0, 26)
        afkToggle.Position = UDim2.new(0.8, 0, 0, 2)
        afkToggle.BackgroundColor3 = settings.AntiAFK and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
        afkToggle.BorderSizePixel = 0
        afkToggle.Text = settings.AntiAFK and L.ON or L.OFF
        afkToggle.TextColor3 = Color3.fromRGB(255,255,255)
        afkToggle.TextScaled = true
        afkToggle.Font = Enum.Font.SourceSansBold
        afkToggle.Parent = afkFrame
        local afkCorner = Instance.new("UICorner")
        afkCorner.CornerRadius = UDim.new(1, 0)
        afkCorner.Parent = afkToggle
        afkToggle.MouseButton1Click:Connect(function()
            settings.AntiAFK = not settings.AntiAFK
            afkToggle.BackgroundColor3 = settings.AntiAFK and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
            afkToggle.Text = settings.AntiAFK and L.ON or L.OFF
            saveSettings()
            if settings.AntiAFK then startAntiAFK() else stopAntiAFK() end
        end)
        contentY = contentY + 35
        
        -- Адаптивный звук
        local audioFrame = Instance.new("Frame")
        audioFrame.Size = UDim2.new(1, 0, 0, 30)
        audioFrame.Position = UDim2.new(0, 0, 0, y + contentY)
        audioFrame.BackgroundTransparency = 1
        audioFrame.Parent = settingsWin.content
        local audioLabel = Instance.new("TextLabel")
        audioLabel.Size = UDim2.new(0.5, 0, 1, 0)
        audioLabel.BackgroundTransparency = 1
        audioLabel.Text = L.ADAPTIVE_AUDIO
        audioLabel.TextColor3 = Color3.fromRGB(220,220,220)
        audioLabel.TextScaled = true
        audioLabel.TextXAlignment = Enum.TextXAlignment.Left
        audioLabel.Font = Enum.Font.SourceSans
        audioLabel.Parent = audioFrame
        local audioToggle = Instance.new("TextButton")
        audioToggle.Size = UDim2.new(0, 50, 0, 26)
        audioToggle.Position = UDim2.new(0.8, 0, 0, 2)
        audioToggle.BackgroundColor3 = settings.AdaptiveAudio and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
        audioToggle.BorderSizePixel = 0
        audioToggle.Text = settings.AdaptiveAudio and L.ON or L.OFF
        audioToggle.TextColor3 = Color3.fromRGB(255,255,255)
        audioToggle.TextScaled = true
        audioToggle.Font = Enum.Font.SourceSansBold
        audioToggle.Parent = audioFrame
        local audioCorner = Instance.new("UICorner")
        audioCorner.CornerRadius = UDim.new(1, 0)
        audioCorner.Parent = audioToggle
        
        audioToggle.MouseButton1Click:Connect(function()
            settings.AdaptiveAudio = not settings.AdaptiveAudio
            audioToggle.BackgroundColor3 = settings.AdaptiveAudio and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
            audioToggle.Text = settings.AdaptiveAudio and L.ON or L.OFF
            saveSettings()
            if settings.AdaptiveAudio then startAdaptiveAudio() else stopAdaptiveAudio() end
        end)
        contentY = contentY + 35
        
        local audioTooltip = Instance.new("TextLabel")
        audioTooltip.Size = UDim2.new(0, 250, 0, 20)
        audioTooltip.Position = UDim2.new(0, -60, 0, 35)
        audioTooltip.BackgroundColor3 = Color3.fromRGB(30,30,30)
        audioTooltip.BackgroundTransparency = 0.5
        audioTooltip.Text = L.ADAPTIVE_AUDIO_TOOLTIP
        audioTooltip.TextColor3 = Color3.fromRGB(255,255,255)
        audioTooltip.TextScaled = true
        audioTooltip.Font = Enum.Font.SourceSans
        audioTooltip.Visible = false
        audioTooltip.Parent = audioFrame
        audioLabel.MouseEnter:Connect(function() audioTooltip.Visible = true end)
        audioLabel.MouseLeave:Connect(function() audioTooltip.Visible = false end)
    
    -- Автонаводка
    elseif currentTab == 4 then
        local sectionHeight = createSection(settingsWin.content, y + contentY, L.SECTION_AIMBOT)
        contentY = contentY + sectionHeight
        
        createToggle(settingsWin.content, y + contentY, L.AIMBOT, function() return settings.AimbotEnabled end, function(v) settings.AimbotEnabled = v end)
        contentY = contentY + 35
        createSlider(settingsWin.content, y + contentY, L.AIMBOT_SMOOTH, 0.02, 0.5, 0.01, function() return settings.AimbotSmoothness end, function(v) settings.AimbotSmoothness = v; saveSettings() end)
        contentY = contentY + 35
        createToggle(settingsWin.content, y + contentY, L.PREDICTION, function() return settings.PredictionEnabled end, function(v) settings.PredictionEnabled = v; saveSettings() end)
        contentY = contentY + 35
        createSlider(settingsWin.content, y + contentY, L.PREDICTION_MULTIPLIER, 0, 1.5, 0.1, function() return settings.PredictionMultiplier end, function(v) settings.PredictionMultiplier = v; saveSettings() end)
        contentY = contentY + 35
        
        -- Smart Aim
        local smartFrame = Instance.new("Frame")
        smartFrame.Size = UDim2.new(1, 0, 0, 30)
        smartFrame.Position = UDim2.new(0, 0, 0, y + contentY)
        smartFrame.BackgroundTransparency = 1
        smartFrame.Parent = settingsWin.content
        local smartLabel = Instance.new("TextLabel")
        smartLabel.Size = UDim2.new(0.5, 0, 1, 0)
        smartLabel.BackgroundTransparency = 1
        smartLabel.Text = L.SMART_AIM
        smartLabel.TextColor3 = Color3.fromRGB(220,220,220)
        smartLabel.TextScaled = true
        smartLabel.TextXAlignment = Enum.TextXAlignment.Left
        smartLabel.Font = Enum.Font.SourceSans
        smartLabel.Parent = smartFrame
        local smartToggle = Instance.new("TextButton")
        smartToggle.Size = UDim2.new(0, 50, 0, 26)
        smartToggle.Position = UDim2.new(0.8, 0, 0, 2)
        smartToggle.BackgroundColor3 = settings.SmartAimEnabled and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
        smartToggle.BorderSizePixel = 0
        smartToggle.Text = settings.SmartAimEnabled and L.ON or L.OFF
        smartToggle.TextColor3 = Color3.fromRGB(255,255,255)
        smartToggle.TextScaled = true
        smartToggle.Font = Enum.Font.SourceSansBold
        smartToggle.Parent = smartFrame
        local smartCorner = Instance.new("UICorner")
        smartCorner.CornerRadius = UDim.new(1, 0)
        smartCorner.Parent = smartToggle
        smartToggle.MouseButton1Click:Connect(function()
            settings.SmartAimEnabled = not settings.SmartAimEnabled
            smartToggle.BackgroundColor3 = settings.SmartAimEnabled and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
            smartToggle.Text = settings.SmartAimEnabled and L.ON or L.OFF
            saveSettings()
        end)
        contentY = contentY + 35
        
        local smartTooltip = Instance.new("TextLabel")
        smartTooltip.Size = UDim2.new(0, 250, 0, 20)
        smartTooltip.Position = UDim2.new(0, -60, 0, 35)
        smartTooltip.BackgroundColor3 = Color3.fromRGB(30,30,30)
        smartTooltip.BackgroundTransparency = 0.5
        smartTooltip.Text = L.SMART_AIM_TOOLTIP
        smartTooltip.TextColor3 = Color3.fromRGB(255,255,255)
        smartTooltip.TextScaled = true
        smartTooltip.Font = Enum.Font.SourceSans
        smartTooltip.Visible = false
        smartTooltip.Parent = smartFrame
        smartLabel.MouseEnter:Connect(function() smartTooltip.Visible = true end)
        smartLabel.MouseLeave:Connect(function() smartTooltip.Visible = false end)
        
        -- Perfect Shot
        local perfectFrame = Instance.new("Frame")
        perfectFrame.Size = UDim2.new(1, 0, 0, 30)
        perfectFrame.Position = UDim2.new(0, 0, 0, y + contentY)
        perfectFrame.BackgroundTransparency = 1
        perfectFrame.Parent = settingsWin.content
        local perfectLabel = Instance.new("TextLabel")
        perfectLabel.Size = UDim2.new(0.5, 0, 1, 0)
        perfectLabel.BackgroundTransparency = 1
        perfectLabel.Text = L.PERFECT_SHOT
        perfectLabel.TextColor3 = Color3.fromRGB(220,220,220)
        perfectLabel.TextScaled = true
        perfectLabel.TextXAlignment = Enum.TextXAlignment.Left
        perfectLabel.Font = Enum.Font.SourceSans
        perfectLabel.Parent = perfectFrame
        local perfectToggle = Instance.new("TextButton")
        perfectToggle.Size = UDim2.new(0, 50, 0, 26)
        perfectToggle.Position = UDim2.new(0.8, 0, 0, 2)
        perfectToggle.BackgroundColor3 = settings.PerfectShotEnabled and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
        perfectToggle.BorderSizePixel = 0
        perfectToggle.Text = settings.PerfectShotEnabled and L.ON or L.OFF
        perfectToggle.TextColor3 = Color3.fromRGB(255,255,255)
        perfectToggle.TextScaled = true
        perfectToggle.Font = Enum.Font.SourceSansBold
        perfectToggle.Parent = perfectFrame
        local perfectCorner = Instance.new("UICorner")
        perfectCorner.CornerRadius = UDim.new(1, 0)
        perfectCorner.Parent = perfectToggle
        
        perfectToggle.MouseButton1Click:Connect(function()
            settings.PerfectShotEnabled = not settings.PerfectShotEnabled
            perfectToggle.BackgroundColor3 = settings.PerfectShotEnabled and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
            perfectToggle.Text = settings.PerfectShotEnabled and L.ON or L.OFF
            saveSettings()
        end)
        contentY = contentY + 35
        
        local perfectTooltip = Instance.new("TextLabel")
        perfectTooltip.Size = UDim2.new(0, 250, 0, 20)
        perfectTooltip.Position = UDim2.new(0, -60, 0, 35)
        perfectTooltip.BackgroundColor3 = Color3.fromRGB(30,30,30)
        perfectTooltip.BackgroundTransparency = 0.5
        perfectTooltip.Text = L.PERFECT_SHOT_TOOLTIP
        perfectTooltip.TextColor3 = Color3.fromRGB(255,255,255)
        perfectTooltip.TextScaled = true
        perfectTooltip.Font = Enum.Font.SourceSans
        perfectTooltip.Visible = false
        perfectTooltip.Parent = perfectFrame
        perfectLabel.MouseEnter:Connect(function() perfectTooltip.Visible = true end)
        perfectLabel.MouseLeave:Connect(function() perfectTooltip.Visible = false end)
    
    -- Подсветки
    elseif currentTab == 5 then
        local sectionHeight = createSection(settingsWin.content, y + contentY, L.SECTION_HIGHLIGHTS)
        contentY = contentY + sectionHeight
        
        local subTabFrame = Instance.new("Frame")
        subTabFrame.Size = UDim2.new(1, 0, 0, 30)
        subTabFrame.Position = UDim2.new(0, 0, 0, y + contentY)
        subTabFrame.BackgroundTransparency = 1
        subTabFrame.Parent = settingsWin.content
        contentY = contentY + 35
        
        local subTabs = {
            {icon = "🔪", key = "murderer"},
            {icon = "⭐", key = "sheriff"},
            {icon = "🔫", key = "gun"},
            {icon = "📦", key = "dropped"},
        }
        local currentSubTab = 1
        local subTabButtons = {}
        
        for i, data in ipairs(subTabs) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1/#subTabs, -4, 1, 0)
            btn.Position = UDim2.new((i-1)/#subTabs, 2, 0, 0)
            btn.BackgroundColor3 = (i == 1) and Color3.fromRGB(70, 70, 80) or Color3.fromRGB(45, 45, 52)
            btn.BackgroundTransparency = 0.3
            btn.BorderSizePixel = 0
            btn.Text = data.icon
            btn.TextColor3 = (i == 1) and Color3.fromRGB(255,255,255) or Color3.fromRGB(180,180,180)
            btn.TextScaled = true
            btn.Font = Enum.Font.SourceSansBold
            btn.Parent = subTabFrame
            local btnCorner = Instance.new("UICorner")
            btnCorner.CornerRadius = UDim.new(0, 8)
            btnCorner.Parent = btn
            subTabButtons[i] = btn
            
            btn.MouseButton1Click:Connect(function()
                currentSubTab = i
                for j, b in ipairs(subTabButtons) do
                    b.BackgroundColor3 = (j == i) and Color3.fromRGB(70, 70, 80) or Color3.fromRGB(45, 45, 52)
                    b.TextColor3 = (j == i) and Color3.fromRGB(255,255,255) or Color3.fromRGB(180,180,180)
                end
                updateSettingsWindow()
            end)
        end
        
        if currentSubTab == 1 then
            createToggle(settingsWin.content, y + contentY, L.ENABLE .. " " .. L.SUB_MURDERER, function() return settings.MurdererEnabled end, function(v) settings.MurdererEnabled = v end)
            contentY = contentY + 35
            createColorPicker(settingsWin.content, y + contentY, L.COLOR, function() return getColor("MurdererR","MurdererG","MurdererB") end, function(v) settings.MurdererR = math.round(v.R*255); settings.MurdererG = math.round(v.G*255); settings.MurdererB = math.round(v.B*255); saveSettings(); updateAllHighlights() end)
            contentY = contentY + 35
            createSlider(settingsWin.content, y + contentY, L.FILL, 0, 1, 0.05, function() return settings.MurdererFill end, function(v) settings.MurdererFill = v; saveSettings(); updateAllHighlights() end)
        elseif currentSubTab == 2 then
            createToggle(settingsWin.content, y + contentY, L.ENABLE .. " " .. L.SUB_SHERIFF, function() return settings.SheriffEnabled end, function(v) settings.SheriffEnabled = v end)
            contentY = contentY + 35
            createColorPicker(settingsWin.content, y + contentY, L.COLOR, function() return getColor("SheriffR","SheriffG","SheriffB") end, function(v) settings.SheriffR = math.round(v.R*255); settings.SheriffG = math.round(v.G*255); settings.SheriffB = math.round(v.B*255); saveSettings(); updateAllHighlights() end)
            contentY = contentY + 35
            createSlider(settingsWin.content, y + contentY, L.FILL, 0, 1, 0.05, function() return settings.SheriffFill end, function(v) settings.SheriffFill = v; saveSettings(); updateAllHighlights() end)
        elseif currentSubTab == 3 then
            createToggle(settingsWin.content, y + contentY, L.ENABLE .. " " .. L.SUB_GUN, function() return settings.GunEnabled end, function(v) settings.GunEnabled = v end)
            contentY = contentY + 35
            createColorPicker(settingsWin.content, y + contentY, L.COLOR, function() return getColor("GunR","GunG","GunB") end, function(v) settings.GunR = math.round(v.R*255); settings.GunG = math.round(v.G*255); settings.GunB = math.round(v.B*255); saveSettings(); updateAllHighlights() end)
            contentY = contentY + 35
            createSlider(settingsWin.content, y + contentY, L.FILL, 0, 1, 0.05, function() return settings.GunFill end, function(v) settings.GunFill = v; saveSettings(); updateAllHighlights() end)
        elseif currentSubTab == 4 then
            createToggle(settingsWin.content, y + contentY, L.ENABLE .. " " .. L.SUB_DROPPED, function() return settings.DroppedGunEnabled end, function(v) settings.DroppedGunEnabled = v end)
            contentY = contentY + 35
            createColorPicker(settingsWin.content, y + contentY, L.COLOR, function() return getColor("DroppedGunR","DroppedGunG","DroppedGunB") end, function(v) settings.DroppedGunR = math.round(v.R*255); settings.DroppedGunG = math.round(v.G*255); settings.DroppedGunB = math.round(v.B*255); saveSettings(); updateAllHighlights() end)
            contentY = contentY + 35
            createSlider(settingsWin.content, y + contentY, L.FILL, 0, 1, 0.05, function() return settings.DroppedGunFill end, function(v) settings.DroppedGunFill = v; saveSettings(); updateAllHighlights() end)
        end
    
    -- Бинды
    elseif currentTab == 6 then
        local sectionHeight = createSection(settingsWin.content, y + contentY, L.SECTION_BINDS)
        contentY = contentY + sectionHeight
        
        local bindY = y + contentY
        createKeyBinder(settingsWin.content, bindY, L.SHOOT_KEY, function() return settings.ShootKey end, function(v) settings.ShootKey = v end)
        contentY = contentY + 40
        
        createKeyBinder(settingsWin.content, y + contentY, L.AIMBOT_KEY, function() return settings.AimbotKey end, function(v) settings.AimbotKey = v end)
        contentY = contentY + 40
        
        createKeyBinder(settingsWin.content, y + contentY, L.SHADERS_KEY, function() return settings.ShadersKey end, function(v) settings.ShadersKey = v end)
        contentY = contentY + 40
    end
end

-- === ОБНОВЛЕНИЕ ОКНА ШЕЙДЕРОВ ===
function updateShaderWindow()
    for _, child in ipairs(shaderWin.content:GetChildren()) do child:Destroy() end
    local y = 5
    
    createToggle(shaderWin.content, y, L.SHADER_ENABLE, function() return settings.ShaderEnabled end, function(v) settings.ShaderEnabled = v; applyShaderSettings(); saveSettings() end)
    y = y + 35
    
    local timeFrame = Instance.new("Frame")
    timeFrame.Size = UDim2.new(1, 0, 0, 35)
    timeFrame.Position = UDim2.new(0, 0, 0, y)
    timeFrame.BackgroundTransparency = 1
    timeFrame.Parent = shaderWin.content
    y = y + 40
    
    local timeLabel = Instance.new("TextLabel")
    timeLabel.Size = UDim2.new(0.4, 0, 1, 0)
    timeLabel.BackgroundTransparency = 1
    timeLabel.Text = L.TIME_OF_DAY
    timeLabel.TextColor3 = Color3.fromRGB(220,220,220)
    timeLabel.TextScaled = true
    timeLabel.TextXAlignment = Enum.TextXAlignment.Left
    timeLabel.Font = Enum.Font.SourceSans
    timeLabel.Parent = timeFrame
    
    local timeKeys = {"Day", "Sunset", "Night", "Dawn", "Custom"}
    local timeNames = {L.DAY, L.SUNSET, L.NIGHT, L.DAWN, L.CUSTOM}
    for i, name in ipairs(timeNames) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.18, 0, 0.8, 0)
        btn.Position = UDim2.new(0.0 + (i-1)*0.2, 0, 0.1, 0)
        btn.BackgroundColor3 = (settings.TimeOfDay == timeKeys[i]) and Color3.fromRGB(70, 130, 200) or Color3.fromRGB(50,50,55)
        btn.BorderSizePixel = 0
        btn.Text = name
        btn.TextColor3 = Color3.fromRGB(255,255,255)
        btn.TextScaled = true
        btn.Font = Enum.Font.SourceSansBold
        btn.Parent = timeFrame
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = btn
        
        btn.MouseButton1Click:Connect(function()
            settings.TimeOfDay = timeKeys[i]
            if timeKeys[i] ~= "Custom" then
                applyTimePreset(timeKeys[i])
            end
            saveSettings()
            updateShaderWindow()
        end)
    end
    
    createColorPicker(shaderWin.content, y, L.SKY_COLOR, function() return getColor("SkyR","SkyG","SkyB") end, function(v) settings.SkyR = math.round(v.R*255); settings.SkyG = math.round(v.G*255); settings.SkyB = math.round(v.B*255); applyShaderSettings(); saveSettings() end)
    y = y + 35
    createColorPicker(shaderWin.content, y, L.FOG_COLOR, function() return getColor("FogR","FogG","FogB") end, function(v) settings.FogR = math.round(v.R*255); settings.FogG = math.round(v.G*255); settings.FogB = math.round(v.B*255); applyShaderSettings(); saveSettings() end)
    y = y + 35
    createColorPicker(shaderWin.content, y, L.AMBIENT, function() return getColor("AmbientR","AmbientG","AmbientB") end, function(v) settings.AmbientR = math.round(v.R*255); settings.AmbientG = math.round(v.G*255); settings.AmbientB = math.round(v.B*255); applyShaderSettings(); saveSettings() end)
    y = y + 35
    createSlider(shaderWin.content, y, L.FOG_DISTANCE, 100, 2000, 10, function() return settings.FogEnd end, function(v) settings.FogEnd = math.round(v); applyShaderSettings(); saveSettings() end)
    y = y + 35
    createSlider(shaderWin.content, y, L.BRIGHTNESS, 0.1, 2, 0.05, function() return settings.Brightness end, function(v) settings.Brightness = v; applyShaderSettings(); saveSettings() end)
    y = y + 35
    createToggle(shaderWin.content, y, L.REFLECTIONS, function() return settings.ReflectionEnabled end, function(v) settings.ReflectionEnabled = v; applyReflections(); saveSettings() end)
    y = y + 35
    createSlider(shaderWin.content, y, L.REFLECTION_INTENSITY, 0, 1, 0.05, function() return settings.ReflectionIntensity end, function(v) settings.ReflectionIntensity = v; applyReflections(); saveSettings() end)
    y = y + 35
    createSlider(shaderWin.content, y, L.REFLECTION_BLUR, 0, 1, 0.05, function() return settings.ReflectionBlur end, function(v) settings.ReflectionBlur = v; applyReflections(); saveSettings() end)
end

-- === ИНИЦИАЛИЗАЦИЯ ===
applyFOV()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(applyFOV)
if settings.ShaderEnabled then applyShaderSettings() end
if settings.ReflectionEnabled then applyReflections() end
if settings.AntiAFK then startAntiAFK() end
if settings.AdaptiveAudio then startAdaptiveAudio() end

-- === ОЧИСТКА ===
player:WaitForChild("PlayerGui").ChildRemoved:Connect(function(child)
    if child.Name == "MurderTargetGUI" then
        screenGui:Destroy()
        for _, h in ipairs({murdererHighlight, sheriffHighlight, gunHighlight, droppedGunHighlight}) do
            if h then h:Destroy() end
        end
        stopAntiAFK()
        stopAdaptiveAudio()
    end
end)
