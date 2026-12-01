-- Hyprland: перенос темы «mango lite» (Quickshell + жидкое стекло)
-- Прежние версии лежат рядом: hyprland.lua.bak-*

local home = os.getenv("HOME")
local bin  = home .. "/.local/bin/"

---------------- МОНИТОРЫ ----------------
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
-- как стоят на столе: DP-1 слева, DP-3 по центру, DP-2 справа вертикально
hl.monitor({ output = "DP-1", mode = "1920x1080@144", position = "0x420",    scale = 1 })
hl.monitor({ output = "DP-3", mode = "2560x1440@200", position = "1920x240", scale = 1 })
hl.monitor({ output = "DP-2", mode = "1920x1080@165", position = "4480x0",   scale = 1, transform = 1 })
-- режим «ноутбук» (laptop-mode): пока есть флаг, центральный монитор не используется
local laptopFlag = io.open((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/laptop-mode", "r")
if laptopFlag then
    laptopFlag:close()
    hl.monitor({ output = "DP-3", disabled = true })
    -- правый монитор вплотную к левому, чтобы курсор переходил между ними
    hl.monitor({ output = "DP-2", mode = "1920x1080@165", position = "1920x0", scale = 1, transform = 1 })
end

---------------- ОКРУЖЕНИЕ ----------------
local path = os.getenv("PATH") or "/usr/local/bin:/usr/bin:/bin"
if not path:find(home .. "/.local/bin", 1, true) then
    hl.env("PATH", home .. "/.local/bin:" .. path)
end
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
-- тёмная тема: Qt-программы берут «светлая/тёмная» из портала (с gtk3 подписи в Dolphin были чёрными)
hl.env("QT_QPA_PLATFORMTHEME", "xdgdesktopportal")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

---------------- АВТОЗАПУСК ----------------
-- блокировки, гашения экранов и сна по простою здесь нет намеренно
hl.on("hyprland.start", function()
    hl.exec_cmd(bin .. "fix-dp1")
    hl.exec_cmd("throne")
    hl.exec_cmd("Telegram")
    hl.exec_cmd("discord")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("sh -c 'sleep 1.5; awww restore'")
    hl.exec_cmd(bin .. "qs-run")
    hl.exec_cmd("wl-paste --no-newline --type text --watch " .. bin .. "clip-store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("wl-clip-persist --clipboard regular --reconnect-tries 0")
end)

---------------- ВНЕШНИЙ ВИД ----------------
-- цвета рамки подбираются под обои (скрипт wall-accent пишет accent.lua)
local ok, accent = pcall(dofile, home .. "/.config/hypr/accent.lua")
if not ok or type(accent) ~= "table" then
    accent = { c1 = "rgba(a6c8ffff)", c2 = "rgba(c3a6ffff)", c3 = "rgba(0a84ffff)" }
end

hl.config({
    general = {
        gaps_in  = 3,
        gaps_out = 8,
        border_size = 2,
        col = {
            active_border   = { colors = { accent.c1, accent.c2, accent.c3 }, angle = 45 },
            inactive_border = "rgba(ffffff1f)",
        },
        layout = "master",
        resize_on_border = true,
        allow_tearing = false,
    },
    decoration = {
        rounding = 15,
        rounding_power = 2,
        shadow = { enabled = true, range = 18, render_power = 3, color = 0x66000000 },
        -- жидкое стекло: вариант 8 = acrylic (выпуклый край-линза, преломление, расслоение цвета)
        blur = {
            enabled = true,
            variant = 8,
            size = 8,
            passes = 3,
            noise = 0.01,
            brightness = 0.85,
            contrast = 0.9,
            vibrancy = 0.2,
            popups = true,
            acrylic = { refraction = 24, bulb = 40, clarity = 0.18, aberration = 0.025 },
        },
    },
    animations = { enabled = true },
    master = { new_status = "slave", mfact = 0.55 },
    dwindle = { preserve_split = true },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
    },
    input = {
        kb_layout  = "us,ru",
        kb_options = "grp:caps_toggle,caps:none",
        repeat_rate = 50,
        repeat_delay = 250,
        follow_mouse = 1,
        -- мышь без ускорения; при "flat" множитель скорости равен 1 + sensitivity
        accel_profile = "flat",
        sensitivity = -0.35,
    },
})

---------------- АНИМАЦИИ (короткие, без отскоков) ----------------
hl.curve("out",   { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("move",  { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.curve("close", { type = "bezier", points = { { 0.32, 0 }, { 0.67, 0 } } })
hl.animation({ leaf = "global",     enabled = true, speed = 3,   bezier = "out" })
hl.animation({ leaf = "windows",    enabled = true, speed = 2.6, bezier = "move" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 2.4, bezier = "out",   style = "popin 92%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "close", style = "popin 94%" })
hl.animation({ leaf = "fade",       enabled = true, speed = 2,   bezier = "move" })
hl.animation({ leaf = "border",     enabled = true, speed = 1.6, bezier = "move" })
hl.animation({ leaf = "layers",     enabled = true, speed = 2,   bezier = "out",   style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.2, bezier = "move",  style = "slide" })

---------------- СТЕКЛО ПОД ОБОЛОЧКОЙ ----------------
-- имя QS_BLUR_RULE нужно оболочке: кнопка «размытие» включает и выключает это правило
QS_BLUR_RULE = hl.layer_rule({ name = "qs-glass", match = { namespace = "^qs-.*" }, blur = true, ignore_alpha = 0.08 })
hl.layer_rule({ name = "qs-own-anim", match = { namespace = "^qs-.*" }, no_anim = true })
hl.layer_rule({ name = "qs-no-blur", match = { namespace = "^qs-(corners|idle-dim|desk|shot|shot-editor|osd|osd-layout)$" }, blur = false })

---------------- РАБОЧИЕ СТОЛЫ: по 10 на каждом мониторе ----------------
-- те же номера ждут бар и прослойка mmsg
local wsBase = { ["DP-3"] = 0, ["DP-1"] = 10, ["DP-2"] = 20 }
for mon, base in pairs(wsBase) do
    for i = 1, 10 do
        local rule = { workspace = tostring(base + i), monitor = mon, default = (i == 1) }
        if mon == "DP-2" then rule.layout_opts = { orientation = "top" } end  -- вертикальный: главное окно сверху
        hl.workspace_rule(rule)
    end
end
local function wsid(i)
    local m = hl.get_active_monitor()
    return (m and wsBase[m.name] or 0) + i
end

---------------- НОВОЕ ОКНО — НА СВОБОДНОМ СТОЛЕ ----------------
-- эти классы остаются там, куда их ставят правила окон
local keepPlace = { Throne = true }

local function tiledNeighbours(w)
    local count = 0
    for _, other in ipairs(hl.get_workspace_windows(w.workspace)) do
        if other.address ~= w.address and other.mapped and not other.floating then count = count + 1 end
    end
    return count
end

local function nextFreeWorkspace(base, current)
    for step = 1, 9 do
        local id = base + (current - base - 1 + step) % 10 + 1
        local ws = hl.get_workspace(id)
        if not ws or ws.windows == 0 then return id end
    end
end

---------------- ПРОГРАММЫ С ПОСТОЯННЫМ МЕСТОМ ----------------
-- класс окна -> стол по умолчанию; перенесёшь окно, и новый стол запомнится
PLACE_APPS = { ["discord"] = 21, ["org.telegram.desktop"] = 21 }

local placesFile = home .. "/.local/state/hypr-places"
local places = {}
local saved = io.open(placesFile, "r")
if saved then
    for line in saved:lines() do
        local class, id = line:match("^(%S+) (%d+)$")
        if class then places[class] = tonumber(id) end
    end
    saved:close()
end

local function laptopModeActive()
    local flag = io.open((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/laptop-mode", "r")
    if flag then flag:close() end
    return flag ~= nil
end

local function rememberPlace(w, ws)
    if not w or w.floating or not PLACE_APPS[w.class] or laptopModeActive() then return end
    ws = ws or w.workspace
    if not ws or ws.special or not ws.id or ws.id < 1 or places[w.class] == ws.id then return end
    places[w.class] = ws.id
    local file = io.open(placesFile, "w")
    if not file then return end
    for class, id in pairs(places) do file:write(class, " ", id, "\n") end
    file:close()
end

-- порядок на общем столе: меньшее число — выше (на горизонтальном мониторе — левее)
PLACE_ORDER = { ["org.telegram.desktop"] = 1, ["discord"] = 2 }

-- за один проход меняется одна пара: позициям нужно время обновиться, поэтому проходы повторяются
local function keepOrder(passes)
    local byWorkspace = {}
    for _, w in ipairs(hl.get_windows()) do
        local ws = w.workspace
        if PLACE_ORDER[w.class] and w.mapped and not w.floating and ws then
            byWorkspace[ws.id] = byWorkspace[ws.id] or {}
            table.insert(byWorkspace[ws.id], w)
        end
    end
    local swapped = false
    for _, windows in pairs(byWorkspace) do
        table.sort(windows, function(a, b)
            if a.at.y ~= b.at.y then return a.at.y < b.at.y end
            return a.at.x < b.at.x
        end)
        for i = 1, #windows - 1 do
            if PLACE_ORDER[windows[i].class] > PLACE_ORDER[windows[i + 1].class] then
                hl.dispatch(hl.dsp.window.swap({ window = "address:" .. windows[i].address, target = "address:" .. windows[i + 1].address }))
                swapped = true
                break
            end
        end
    end
    if swapped and passes > 1 then
        hl.timer(function() keepOrder(passes - 1) end, { timeout = 400, type = "oneshot" })
    end
end

-- задержка нужна, чтобы раскладка успела расставить окна
local function keepOrderSoon(w)
    if w and PLACE_ORDER[w.class] and not laptopModeActive() then
        hl.timer(function() keepOrder(6) end, { timeout = 600, type = "oneshot" })
    end
end

-- перетаскивание мышью не всегда сообщает о переезде, поэтому места ещё и сверяются раз в 10 с
hl.timer(function()
    local seen = {}
    for _, w in ipairs(hl.get_windows()) do
        if PLACE_APPS[w.class] and w.mapped and not w.floating and not seen[w.class] then
            seen[w.class] = true
            rememberPlace(w)
        end
    end
end, { timeout = 10000, type = "repeat" })

hl.on("window.move_to_workspace", function(w, ws)
    rememberPlace(w, ws)
    keepOrderSoon(w)
end)
-- после закрытия окна-заставки порядок проверяется ещё раз
hl.on("window.close", function(w)
    rememberPlace(w)
    keepOrderSoon(w)
end)
hl.on("window.open", keepOrderSoon)

hl.on("window.open", function(w)
    local ws = w and w.workspace
    if not ws or ws.special or w.floating or w.pinned or keepPlace[w.class] then return end
    if PLACE_APPS[w.class] then
        local place = places[w.class] or PLACE_APPS[w.class]
        if place ~= ws.id then
            hl.dispatch(hl.dsp.window.move({ workspace = place, follow = false, window = "address:" .. w.address }))
        else
            rememberPlace(w)
        end
        return
    end
    local base = ws.monitor and wsBase[ws.monitor.name]
    if not base or tiledNeighbours(w) == 0 then return end
    local target = nextFreeWorkspace(base, ws.id)
    if target then
        hl.dispatch(hl.dsp.window.move({ workspace = target, follow = true, window = "address:" .. w.address }))
    end
end)

---------------- ОКНА ----------------
hl.window_rule({ name = "throne-left", match = { class = "^Throne$" }, monitor = "DP-1", workspace = "11" })
hl.window_rule({ name = "suppress-maximize-events", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    name = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
hl.window_rule({ name = "float-dialogs", match = { title = "^(Open|Save|Select|Choose|Открыть|Сохранить|Выбор|Выберите|Выбрать).*" }, float = true, center = true })
hl.window_rule({ name = "float-tools", match = { class = "^(pavucontrol|org\\.pulseaudio\\.pavucontrol|blueman-manager|org\\.kde\\.ark)$" }, float = true, center = true })
hl.window_rule({ name = "float-telegram-media", match = { class = "^org\\.telegram\\.desktop$", title = "^(Media viewer|Просмотр медиа)$" }, float = true })
hl.window_rule({ name = "pip", match = { title = "^(Picture-in-Picture|Картинка в картинке)$" }, float = true, pin = true })

---------------- КЛАВИШИ ----------------
local function run(cmd) return hl.dsp.exec_cmd(cmd) end
local function qs(args) return run("qs -c lite ipc call " .. args) end

-- оболочка
hl.bind("SUPER + space",     qs("modal toggle launcher"))
hl.bind("SUPER + R",         qs("modal toggle launcher"))
hl.bind("SUPER + Tab",       qs("modal toggle overview"))
hl.bind("SUPER + V",         qs("modal toggle clipboard"))
hl.bind("SUPER + period",    qs("modal toggle emoji"))
hl.bind("SUPER + comma",     qs("modal toggle settings"))
hl.bind("SUPER + slash",     qs("modal toggle cheatsheet"))
hl.bind("SUPER + P",         qs("modal toggle power"))
hl.bind("CTRL + ALT + T",    qs("modal toggle wallpapers"))
hl.bind("SUPER + ALT + F",   qs("modal toggle wininfo"))
hl.bind("SUPER + SHIFT + S", qs("region menu"))
hl.bind("SUPER + SHIFT + B", qs("privacy toggle"))
hl.bind("ALT + Tab",         qs("switcher next"))
hl.bind("ALT + SHIFT + Tab", qs("switcher prev"))

-- программы
hl.bind("SUPER + Return",         run("kitty"))
hl.bind("SUPER + SHIFT + Return", run("dolphin"))
hl.bind("SUPER + E",              run("dolphin"))

-- окна: Super+Q закрывает окно оболочки, а если его нет — окно в фокусе
hl.bind("SUPER + Q", run("sh -c 'qs -c lite ipc call modal dismissOrKill || " .. bin .. "mmsg dispatch killclient'"))
hl.bind("SUPER + SHIFT + Q", run(bin .. "wm kill-focused"))
hl.bind("SUPER + F",         hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + D",         hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind("SUPER + SHIFT + P", hl.dsp.window.pin())
hl.bind("SUPER + SHIFT + R", run("hyprctl reload"))
hl.bind("SUPER + SHIFT + O", run(bin .. "laptop-mode"))
hl.bind("SUPER + SHIFT + M", run(bin .. "wm quit"))

for _, d in ipairs({ "left", "right", "up", "down" }) do
    hl.bind("SUPER + " .. d,         hl.dsp.focus({ direction = d }))
    hl.bind("SUPER + CTRL + " .. d,  hl.dsp.window.swap({ direction = d }))
end

-- окно на соседний монитор (фокус уходит вместе с ним)
hl.bind("SUPER + CTRL + SHIFT + left",  hl.dsp.window.move({ monitor = "l" }))
hl.bind("SUPER + CTRL + SHIFT + right", hl.dsp.window.move({ monitor = "r" }))

-- раскладки окон
hl.bind("SUPER + SHIFT + right", hl.dsp.layout("mfact +0.05"), { repeating = true })
hl.bind("SUPER + SHIFT + left",  hl.dsp.layout("mfact -0.05"), { repeating = true })
hl.bind("SUPER + SHIFT + up",    hl.dsp.layout("addmaster"))
hl.bind("SUPER + SHIFT + down",  hl.dsp.layout("removemaster"))
hl.bind("SUPER + Z",             hl.dsp.layout("swapwithmaster"))
hl.bind("SUPER + J",             run(bin .. "mmsg dispatch switch_layout"))
hl.bind("SUPER + T",             run(bin .. "mmsg dispatch setlayout,tile"))
hl.bind("SUPER + M",             run(bin .. "mmsg dispatch setlayout,monocle"))
hl.bind("SUPER + G",             run(bin .. "mmsg dispatch setlayout,grid"))

-- выпадающий и свёрнутые окна
hl.bind("SUPER + grave",         hl.dsp.workspace.toggle_special("magic"))
hl.bind("SUPER + SHIFT + grave", hl.dsp.window.move({ workspace = "special:magic" }))

-- рабочие столы текущего монитора
for i = 1, 10 do
    local key = i % 10
    hl.bind("SUPER + " .. key, function() hl.dispatch(hl.dsp.focus({ workspace = wsid(i) })) end)
    hl.bind("SUPER + SHIFT + " .. key, function() hl.dispatch(hl.dsp.window.move({ workspace = wsid(i) })) end)
end
-- боковые кнопки мыши: задняя (275) — следующий стол, передняя (276) — предыдущий; в пределах 1…10
function STEP_WORKSPACE(delta)
    local m = hl.get_active_monitor()
    local ws = hl.get_active_workspace()
    if not m or not ws then return end
    local base = wsBase[m.name] or 0
    local n = math.max(1, math.min(10, ws.id - base + delta))
    if base + n ~= ws.id then hl.dispatch(hl.dsp.focus({ workspace = base + n })) end
end
hl.bind("mouse:275", function() STEP_WORKSPACE(1) end)
hl.bind("mouse:276", function() STEP_WORKSPACE(-1) end)

hl.bind("SUPER + SHIFT + mouse_down", hl.dsp.focus({ workspace = "m+1" }))
hl.bind("SUPER + SHIFT + mouse_up",   hl.dsp.focus({ workspace = "m-1" }))
hl.bind("SUPER + mouse_down", hl.dsp.window.cycle_next())
hl.bind("SUPER + mouse_up",   hl.dsp.window.cycle_next({ next = false }))

hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- звук и яркость
hl.bind("XF86AudioRaiseVolume",  run("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86AudioMicMute",      run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
hl.bind("XF86MonBrightnessUp",   run("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", run("brightnessctl set 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioNext",  run("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", run("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  run("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  run("playerctl previous"),   { locked = true })
