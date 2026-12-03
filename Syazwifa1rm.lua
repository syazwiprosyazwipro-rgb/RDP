--[[ Syazwi Hub l PUBLIC | Muscle Legends
     Ditulis sendiri: UI, intro, enjin farm (rebirth / strength), kill karma, sistem tema.
     Nama tag & atribut boss/chest dibaca dari script Silence (Henrik & Muki). ]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players      = game:GetService("Players")
local RS           = game:GetService("ReplicatedStorage")
local RUN          = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local VIM          = game:GetService("VirtualInputManager")
local LIGHT        = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local CS           = game:GetService("CollectionService")

local P  = Players.LocalPlayer
local ME = P:WaitForChild("muscleEvent")
local LS = P:WaitForChild("leaderstats")
local ST = LS:WaitForChild("Strength")
local RB = LS:WaitForChild("Rebirths")
local DU = P:WaitForChild("Durability")

local LOGO = "rbxassetid://103757822357212"
local HUB  = "Syazwi Hub l PUBLIC"

local INTRO_STAGE = 1.1   -- saat setiap peringkat loading (5 peringkat) = ~7s. Ubah untuk lebih lama / singkat.

-- Anti AFK (boleh dimatikan dari tab Killing)
local antiAfkOn = true
P.Idled:Connect(function()
    if not antiAfkOn then return end
    VIM:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
    task.wait(0.05)
    VIM:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
end)

-- ============================================================
-- TEMA (6 warna) + PENYIMPAN PILIHAN
-- ============================================================
local ROLES = {"bg", "panel", "item", "hover", "line", "text", "sub", "accent", "accent2", "barA", "barB"}
local function C(r, g, b) return Color3.fromRGB(r, g, b) end

local THEMES = {
    {name = "White", c = {
        bg = C(240, 240, 244), panel = C(228, 228, 234), item = C(250, 250, 252), hover = C(218, 218, 228),
        line = C(196, 196, 208), text = C(22, 22, 28), sub = C(98, 98, 112), accent = C(24, 24, 32),
        accent2 = C(70, 70, 86), barA = C(252, 252, 254), barB = C(222, 222, 230)}},
    {name = "Crimson Red", c = {
        bg = C(34, 12, 16), panel = C(48, 16, 22), item = C(62, 22, 28), hover = C(86, 28, 36),
        line = C(112, 40, 50), text = C(255, 244, 244), sub = C(212, 165, 170), accent = C(239, 68, 68),
        accent2 = C(252, 165, 165), barA = C(170, 24, 36), barB = C(70, 10, 16)}},
    {name = "Neon Purple", c = {
        bg = C(20, 10, 38), panel = C(30, 16, 56), item = C(42, 24, 76), hover = C(62, 36, 108),
        line = C(92, 58, 150), text = C(246, 240, 255), sub = C(190, 170, 225), accent = C(168, 85, 247),
        accent2 = C(216, 180, 254), barA = C(124, 58, 237), barB = C(46, 16, 92)}},
    {name = "Ocean Blue", c = {
        bg = C(8, 22, 40), panel = C(12, 34, 60), item = C(18, 48, 82), hover = C(26, 68, 114),
        line = C(40, 96, 150), text = C(236, 248, 255), sub = C(150, 196, 230), accent = C(56, 189, 248),
        accent2 = C(147, 220, 252), barA = C(14, 116, 190), barB = C(8, 40, 82)}},
    {name = "Toxic Green", c = {
        bg = C(8, 26, 16), panel = C(12, 38, 24), item = C(18, 54, 34), hover = C(26, 78, 48),
        line = C(40, 110, 68), text = C(236, 255, 244), sub = C(150, 215, 176), accent = C(34, 197, 94),
        accent2 = C(134, 239, 172), barA = C(22, 140, 64), barB = C(6, 48, 26)}},
    {name = "Sunset Orange", c = {
        bg = C(36, 18, 6), panel = C(52, 26, 8), item = C(70, 36, 12), hover = C(98, 52, 16),
        line = C(128, 72, 24), text = C(255, 246, 236), sub = C(222, 180, 140), accent = C(249, 115, 22),
        accent2 = C(253, 186, 116), barA = C(200, 80, 10), barB = C(84, 32, 4)}},
}

local THEME = {}
local currentTheme
local function setThemeValues(t)
    for _, r in ipairs(ROLES) do THEME[r] = t.c[r] end
    currentTheme = t.name
end

local THEME_FILE = "SyazwiHub_theme.txt"
local saved
pcall(function()
    if isfile and isfile(THEME_FILE) then saved = readfile(THEME_FILE) end
end)
local startTheme = THEMES[2]
for _, t in ipairs(THEMES) do if t.name == saved then startTheme = t end end
setThemeValues(startTheme)

local function ckey(c)
    return string.format("%d,%d,%d", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

-- ============================================================
-- UTIL
-- ============================================================
local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function corner(o, r) mk("UICorner", {CornerRadius = UDim.new(0, r or 6)}, o) end
local function stroke(o, c)
    return mk("UIStroke", {
        Color = c or THEME.line, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, o)
end
local function tweenX(o, t, props, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end
local function tween(o, t, props) return tweenX(o, t, props) end
-- hover guna nama peranan supaya ikut tema semasa
local function hover(o, baseRole, overRole)
    o.MouseEnter:Connect(function() tween(o, 0.12, {BackgroundColor3 = THEME[overRole]}) end)
    o.MouseLeave:Connect(function() tween(o, 0.12, {BackgroundColor3 = THEME[baseRole]}) end)
end

local function getHost()
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok = pcall(function() return game:GetService("CoreGui"):GetChildren() end)
    if ok then return game:GetService("CoreGui") end
    return P:WaitForChild("PlayerGui")
end

local host = getHost()
for _, c in ipairs(host:GetChildren()) do
    if c.Name == "SyazwiHub" or c.Name == "SyazwiIntro" or c.Name == "SyazwiToast" then c:Destroy() end
end

-- tukar tema serta-merta untuk semua elemen UI sedia ada
local function applyTheme(t, root)
    local old = {}
    for _, r in ipairs(ROLES) do old[ckey(THEME[r])] = r end
    setThemeValues(t)
    local function remap(c)
        local r = old[ckey(c)]
        return r and THEME[r] or nil
    end
    local function swap(inst, prop)
        local new = remap(inst[prop])
        if new then tweenX(inst, 0.35, {[prop] = new}) end
    end
    for _, d in ipairs(root:GetDescendants()) do
        if not d:GetAttribute("NoTheme") then
            if d:IsA("GuiObject") then
                swap(d, "BackgroundColor3")
                if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then swap(d, "TextColor3") end
                if d:IsA("TextBox") then swap(d, "PlaceholderColor3") end
                if d:IsA("ScrollingFrame") then swap(d, "ScrollBarImageColor3") end
            elseif d:IsA("UIStroke") then
                swap(d, "Color")
            elseif d:IsA("UIGradient") then
                local nk, changed = {}, false
                for i, k in ipairs(d.Color.Keypoints) do
                    local n = remap(k.Value)
                    if n then changed = true end
                    nk[i] = ColorSequenceKeypoint.new(k.Time, n or k.Value)
                end
                if changed then d.Color = ColorSequence.new(nk) end
            end
        end
    end
    pcall(function() if writefile then writefile(THEME_FILE, t.name) end end)
end

-- ============================================================
-- INTRO HALLOWEEN (tak boleh skip)
-- ============================================================
local introGui
local introFinished = false

local function playIntro()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)

    introGui = mk("ScreenGui", {
        Name = "SyazwiIntro", ResetOnSpawn = false, IgnoreGuiInset = true,
        DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, host)
    local gui = introGui
    local skipped, done = false, false

    local function w(t)
        local e = 0
        while e < t and not skipped do e += task.wait(0.03) end
    end

    local bg = mk("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
    }, gui)
    mk("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 2, 24)),
            ColorSequenceKeypoint.new(0.65, Color3.fromRGB(34, 6, 44)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(78, 20, 0)),
        }),
        Rotation = 90,
    }, bg)

    local stage = mk("CanvasGroup", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1,
    }, bg)

    local flash = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 50,
    }, gui)
    local function lightning(color)
        flash.BackgroundColor3 = color or Color3.new(1, 1, 1)
        tween(flash, 0.06, {BackgroundTransparency = 0.4})
        w(0.1)
        tween(flash, 0.15, {BackgroundTransparency = 1})
        w(0.16)
        tween(flash, 0.06, {BackgroundTransparency = 0.55})
        w(0.08)
        tween(flash, 0.5, {BackgroundTransparency = 1})
    end

    tween(bg, 0.7, {BackgroundTransparency = 0})
    tween(stage, 1.0, {GroupTransparency = 0})

    -- bintang berkelip
    for _ = 1, 45 do
        local s = mk("Frame", {
            Size = UDim2.fromOffset(math.random(2, 3), math.random(2, 3)),
            Position = UDim2.fromScale(math.random(), math.random() * 0.65),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.3 + math.random() * 0.5, BorderSizePixel = 0,
        }, stage)
        task.spawn(function()
            task.wait(math.random())
            while not done do
                tween(s, 0.8 + math.random(), {BackgroundTransparency = 0.1 + math.random() * 0.85})
                task.wait(1 + math.random())
            end
        end)
    end

    -- bulan purnama (naik perlahan)
    local ms = vp.Y * 0.26
    local moonGlow = mk("Frame", {
        Size = UDim2.fromOffset(ms * 1.7, ms * 1.7), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.8, 0.5), BackgroundColor3 = Color3.fromRGB(255, 214, 140),
        BackgroundTransparency = 0.9, BorderSizePixel = 0,
    }, stage)
    corner(moonGlow, 999)
    local moon = mk("Frame", {
        Size = UDim2.fromOffset(ms, ms), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.8, 0.5), BackgroundColor3 = Color3.fromRGB(255, 238, 196),
        BorderSizePixel = 0, ZIndex = 2,
    }, stage)
    corner(moon, 999)
    for _, c in ipairs({{0.3, 0.3, 0.22}, {0.62, 0.55, 0.16}, {0.45, 0.75, 0.12}}) do
        local cr = mk("Frame", {
            Size = UDim2.fromScale(c[3], c[3]), Position = UDim2.fromScale(c[1], c[2]),
            BackgroundColor3 = Color3.fromRGB(232, 208, 160), BorderSizePixel = 0,
        }, moon)
        corner(cr, 999)
    end
    tweenX(moon, 7, {Position = UDim2.fromScale(0.8, 0.2)}, Enum.EasingStyle.Sine)
    tweenX(moonGlow, 7, {Position = UDim2.fromScale(0.8, 0.2)}, Enum.EasingStyle.Sine)

    -- kabus bergerak
    for i = 1, 3 do
        local f = mk("Frame", {
            Size = UDim2.fromScale(1.6, 0.26),
            Position = UDim2.fromScale(-0.3, 0.64 + i * 0.07),
            BackgroundColor3 = Color3.fromRGB(176, 140, 210), BackgroundTransparency = 0.82,
            BorderSizePixel = 0, ZIndex = 2,
        }, stage)
        mk("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
            }),
            Rotation = 90,
        }, f)
        TweenService:Create(f, TweenInfo.new(6 + i * 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            {Position = UDim2.fromScale(-0.55 + i * 0.1, 0.64 + i * 0.07)}):Play()
    end

    -- sarang labah-labah
    mk("TextLabel", {
        Text = "🕸️", TextSize = 70, BackgroundTransparency = 1, Size = UDim2.fromOffset(80, 80),
        Position = UDim2.fromOffset(2, 0), TextTransparency = 0.25, ZIndex = 4,
    }, stage)
    local spiderLen = vp.Y * 0.3
    local thread = mk("Frame", {
        Size = UDim2.new(0, 2, 0, 0), Position = UDim2.new(0.17, 0, 0, 0),
        BackgroundColor3 = Color3.fromRGB(225, 225, 235), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 4,
    }, stage)
    local spider = mk("TextLabel", {
        Text = "🕷️", TextSize = 34, BackgroundTransparency = 1, Size = UDim2.fromOffset(40, 40),
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.17, 1, 0, 0), ZIndex = 5,
    }, stage)

    -- kelawar
    local bats = {}
    for i = 1, 9 do
        local fromLeft = i % 2 == 0
        local b = mk("TextLabel", {
            BackgroundTransparency = 1, Text = "🦇", TextSize = math.random(22, 46),
            Size = UDim2.fromOffset(50, 50), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5,
            Position = UDim2.fromScale(-0.2, 0.2),
        }, stage)
        bats[i] = {
            o = b, x = fromLeft and -0.1 or 1.1, dir = fromLeft and 1 or -1,
            y = 0.08 + math.random() * 0.5, spd = 0.07 + math.random() * 0.09,
            amp = 0.03 + math.random() * 0.05, ph = math.random() * 6.28, delay = math.random() * 3,
        }
    end

    -- hantu terapung
    local ghosts = {}
    for i, p in ipairs({{0.12, 0.55}, {0.88, 0.62}, {0.3, 0.22}, {0.68, 0.1}}) do
        local g = mk("TextLabel", {
            BackgroundTransparency = 1, Text = "👻", TextSize = math.random(30, 44),
            Size = UDim2.fromOffset(60, 60), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(p[1], p[2]), TextTransparency = 0.4, ZIndex = 4,
        }, stage)
        ghosts[i] = {o = g, x = p[1], y = p[2], ph = math.random() * 6.28}
    end

    -- cahaya labu
    local rings = {}
    for _, r in ipairs({{0.58, 0.94}, {0.42, 0.9}, {0.28, 0.84}}) do
        local f = mk("Frame", {
            Size = UDim2.fromOffset(vp.Y * r[1], vp.Y * r[1]), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.3), BackgroundColor3 = Color3.fromRGB(255, 110, 0),
            BackgroundTransparency = r[2], BorderSizePixel = 0, ZIndex = 3,
        }, stage)
        corner(f, 999)
        table.insert(rings, {o = f, base = r[2]})
    end

    local pumpSize = math.clamp(vp.Y * 0.16, 40, 96)
    local pumpkin = mk("TextLabel", {
        Text = "🎃", TextSize = 1, BackgroundTransparency = 1, Size = UDim2.fromOffset(130, 130),
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), ZIndex = 6,
    }, stage)
    local popped = false

    -- tajuk
    local titleSize = math.clamp(vp.Y * 0.13, 34, 90)
    local title = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, titleSize + 12), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.52), BackgroundTransparency = 1, Text = "",
        TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.Creepster, TextSize = titleSize, ZIndex = 7,
    }, stage)
    mk("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(255, 214, 90), Color3.fromRGB(255, 86, 0)), Rotation = 90,
    }, title)
    mk("UIStroke", {Color = Color3.fromRGB(20, 0, 30), Thickness = 3}, title)

    local sub = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.63), BackgroundTransparency = 1,
        Text = "PUBLIC ☢️  •  HAPPY HALLOWEEN 🎃", TextTransparency = 1,
        TextColor3 = Color3.fromRGB(214, 180, 255), Font = Enum.Font.GothamBold,
        TextSize = math.clamp(vp.Y * 0.04, 12, 20), ZIndex = 7,
    }, stage)
    local greet = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.7), BackgroundTransparency = 1,
        Text = "Welcome, " .. P.Name .. " 👻", TextTransparency = 1,
        TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.Gotham,
        TextSize = math.clamp(vp.Y * 0.035, 11, 17), ZIndex = 7,
    }, stage)

    -- bar loading
    local bar = mk("Frame", {
        Size = UDim2.new(0.36, 0, 0, 10), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.82), BackgroundColor3 = Color3.fromRGB(40, 15, 50),
        BorderSizePixel = 0, ZIndex = 7,
    }, stage)
    corner(bar, 5)
    mk("UIStroke", {Color = Color3.fromRGB(255, 140, 30), Transparency = 0.5, Thickness = 1}, bar)
    local fill = mk("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 8,
    }, bar)
    corner(fill, 5)
    mk("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(255, 90, 0), Color3.fromRGB(255, 220, 80))}, fill)
    local runner = mk("TextLabel", {
        Text = "🎃", TextSize = 20, BackgroundTransparency = 1, Size = UDim2.fromOffset(24, 24),
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), ZIndex = 9,
    }, bar)
    local stageLbl = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.88), BackgroundTransparency = 1, Text = "",
        TextColor3 = Color3.fromRGB(255, 190, 120), Font = Enum.Font.GothamMedium,
        TextSize = math.clamp(vp.Y * 0.032, 11, 15), ZIndex = 7,
    }, stage)
    local pct = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, 4), BackgroundTransparency = 1,
        Text = "0%", TextColor3 = Color3.fromRGB(230, 200, 255), Font = Enum.Font.GothamBold,
        TextSize = 11, ZIndex = 8,
    }, bar)

    -- animasi berterusan
    local t = 0
    local conn = RUN.RenderStepped:Connect(function(dt)
        t += dt
        for _, b in ipairs(bats) do
            if t > b.delay then
                b.x += b.dir * b.spd * dt
                if (b.dir == 1 and b.x > 1.15) or (b.dir == -1 and b.x < -0.15) then
                    b.x = b.dir == 1 and -0.15 or 1.15
                    b.y = 0.08 + math.random() * 0.5
                end
                b.o.Position = UDim2.fromScale(b.x, b.y + math.sin(t * 3 + b.ph) * b.amp)
                b.o.Rotation = math.sin(t * 8 + b.ph) * 18
            end
        end
        for _, g in ipairs(ghosts) do
            g.o.Position = UDim2.fromScale(g.x + math.sin(t * 0.8 + g.ph) * 0.03, g.y + math.sin(t * 1.3 + g.ph) * 0.03)
            g.o.TextTransparency = 0.45 + math.sin(t * 2 + g.ph) * 0.2
        end
        for i, r in ipairs(rings) do
            r.o.BackgroundTransparency = r.base + math.sin(t * 3 + i) * 0.03
        end
        if popped then pumpkin.TextSize = pumpSize + math.floor(math.sin(t * 3) * 4) end
        local bx = bar.AbsoluteSize.X
        if bx > 0 then
            local frac = math.clamp(fill.AbsoluteSize.X / bx, 0, 1)
            pct.Text = math.floor(frac * 100) .. "%"
            runner.Position = UDim2.new(0, fill.AbsoluteSize.X, 0.5, 0)
        end
    end)

    local progressDone = false

    -- progress (5 peringkat x INTRO_STAGE saat)
    task.spawn(function()
        w(1.0)
        local msgs = {"Summoning spirits...", "Carving pumpkins...", "Waking the boss...",
            "Sharpening fists...", "Ready to haunt! 🎃"}
        for i, msg in ipairs(msgs) do
            stageLbl.Text = msg
            tweenX(fill, INTRO_STAGE, {Size = UDim2.new(i / #msgs, 0, 1, 0)}, Enum.EasingStyle.Linear)
            w(INTRO_STAGE)
        end
        progressDone = true
    end)

    -- urutan utama
    w(0.8)
    lightning()
    tweenX(pumpkin, 0.9, {TextSize = pumpSize}, Enum.EasingStyle.Back)
    w(0.9)
    popped = true

    task.spawn(function()
        local info = TweenInfo.new(2.2, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
        TweenService:Create(thread, info, {Size = UDim2.new(0, 2, 0, spiderLen)}):Play()
        TweenService:Create(spider, info, {Position = UDim2.new(0.17, 1, 0, spiderLen)}):Play()
    end)

    local txt = "SYAZWI HUB"
    for i = 1, #txt do
        title.Text = txt:sub(1, i)
        w(0.12)
    end
    for _ = 1, 8 do
        title.TextTransparency = math.random() > 0.5 and 0.6 or 0
        title.Position = UDim2.fromScale(0.5, 0.52) + UDim2.fromOffset(math.random(-3, 3), math.random(-2, 2))
        w(0.08)
    end
    title.TextTransparency = 0
    title.Position = UDim2.fromScale(0.5, 0.52)
    lightning(Color3.fromRGB(255, 200, 120))

    tween(sub, 0.9, {TextTransparency = 0})
    w(0.6)
    tween(greet, 0.9, {TextTransparency = 0.1})

    while not progressDone and not skipped do task.wait(0.05) end
    stageLbl.Text = "Ready to haunt! 🎃"
    pct.Text = "100%"
    lightning(Color3.fromRGB(255, 150, 40))
    w(0.5)

    tween(stage, 0.7, {GroupTransparency = 1})
    tween(bg, 0.8, {BackgroundTransparency = 1})
    task.wait(0.85)
    done = true
    conn:Disconnect()
    gui:Destroy()
end

task.spawn(function()
    local ok, err = pcall(playIntro)
    if not ok then warn("[" .. HUB .. "] Intro error: " .. tostring(err)) end
    if introGui then pcall(function() introGui:Destroy() end) end
    introFinished = true
end)

-- ============================================================
-- UI LIBRARY
-- ============================================================
local function Window(title)
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local WIDTH  = math.floor(math.clamp(vp.X * 0.58, 420, 700))
    local TOTAL  = math.floor(math.clamp(vp.Y * 0.70, 250, 400))
    local BAR_H, GAP = 24, 0
    local BODY_H = TOTAL - BAR_H - GAP
    local PAD = 3

    local gui = mk("ScreenGui", {
        Name = "SyazwiHub", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, host)

    local main = mk("Frame", {
        Size = UDim2.fromOffset(WIDTH, BAR_H),
        Position = UDim2.fromOffset(math.floor((vp.X - WIDTH) / 2), math.floor((vp.Y - TOTAL) / 2)),
        BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
    }, gui)

    -- BAR
    local bar = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, main)
    corner(bar, 6)
    local barStroke = stroke(bar, THEME.accent)
    mk("UIGradient", {Color = ColorSequence.new(THEME.barA, THEME.barB), Rotation = 0}, bar)

    local logoBtn = mk("ImageButton", {
        Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(5, 3),
        BackgroundColor3 = THEME.bg, Image = LOGO, AutoButtonColor = false, BorderSizePixel = 0,
    }, bar)
    corner(logoBtn, 9) stroke(logoBtn, THEME.text)

    local titleLbl = mk("TextLabel", {
        Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(30, 0),
        BackgroundTransparency = 1, Text = title, TextColor3 = THEME.text,
        Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, bar)

    -- BODY
    local body = mk("Frame", {
        Size = UDim2.new(1, 0, 0, BODY_H), Position = UDim2.fromOffset(0, BAR_H + GAP),
        BackgroundColor3 = THEME.bg, BackgroundTransparency = 0.03,
        BorderSizePixel = 0, ClipsDescendants = true,
    }, main)
    corner(body, 6) stroke(body, THEME.line)

    -- drag
    local dragging, dStart, sPos
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dStart, sPos = true, i.Position, main.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dStart
            main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
        end
    end)

    -- hide / show
    local collapsed = false
    local function setCollapsed(v)
        if v == collapsed then return end
        collapsed = v
        if v then
            local tw = TweenService:Create(body, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                {Size = UDim2.new(1, 0, 0, 0)})
            tw.Completed:Connect(function() if collapsed then body.Visible = false end end)
            tw:Play()
        else
            body.Visible = true
            tween(body, 0.2, {Size = UDim2.new(1, 0, 0, BODY_H)})
        end
    end
    logoBtn.MouseButton1Click:Connect(function() setCollapsed(not collapsed) end)
    UIS.InputBegan:Connect(function(i, gp)
        if not gp and i.KeyCode == Enum.KeyCode.RightShift then setCollapsed(not collapsed) end
    end)

    -- TAB BAR
    local tabBar = mk("Frame", {
        Size = UDim2.new(1, -PAD * 2, 0, 26), Position = UDim2.fromOffset(PAD, PAD),
        BackgroundColor3 = THEME.panel, BorderSizePixel = 0,
    }, body)
    corner(tabBar, 5) stroke(tabBar)

    local row = mk("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, tabBar)
    mk("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
    }, row)

    local underline = mk("Frame", {
        Size = UDim2.new(0, 0, 0, 2), Position = UDim2.new(0, 0, 1, -3),
        BackgroundColor3 = THEME.accent, BorderSizePixel = 0, ZIndex = 3,
    }, tabBar)
    corner(underline, 1)

    local pages = mk("Frame", {
        Size = UDim2.new(1, -PAD * 2, 0, BODY_H - 26 - PAD * 3), Position = UDim2.fromOffset(PAD, 26 + PAD * 2),
        BackgroundTransparency = 1,
    }, body)

    local win = {Root = main, Gui = gui}
    function win:SetTitle(t) titleLbl.Text = t end

    function win:Reveal()
        collapsed = false
        local finalPos = main.Position
        main.Position = finalPos - UDim2.fromOffset(0, 26)
        body.Size = UDim2.new(1, 0, 0, 0)
        body.Visible = true
        main.Visible = true
        barStroke.Color = Color3.fromRGB(255, 160, 40)
        tweenX(main, 0.5, {Position = finalPos}, Enum.EasingStyle.Back)
        tweenX(body, 0.55, {Size = UDim2.new(1, 0, 0, BODY_H)}, Enum.EasingStyle.Back)
        task.delay(0.6, function() tween(barStroke, 0.5, {Color = THEME.accent}) end)
    end

    local tabs, activeIdx = {}, 1

    local function relayout()
        local n = #tabs
        for _, t in ipairs(tabs) do t.btn.Size = UDim2.new(1 / n, 0, 1, 0) end
        tween(underline, 0.2, {
            Size = UDim2.new(1 / n, -12, 0, 2),
            Position = UDim2.new((activeIdx - 1) / n, 6, 1, -3),
        })
    end

    function win:Tab(name)
        local btn = mk("TextButton", {
            Size = UDim2.fromScale(0.2, 1), BackgroundTransparency = 1, Text = name,
            TextColor3 = THEME.sub, Font = Enum.Font.GothamMedium, TextSize = 12,
            AutoButtonColor = false, BorderSizePixel = 0,
        }, row)

        local page = mk("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 2, ScrollBarImageColor3 = THEME.accent,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
        }, pages)
        mk("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, page)
        mk("UIPadding", {PaddingRight = UDim.new(0, 3), PaddingTop = UDim.new(0, 0), PaddingBottom = UDim.new(0, 3)}, page)

        table.insert(tabs, {page = page, btn = btn})
        local myIdx = #tabs

        local function select()
            activeIdx = myIdx
            for _, t in ipairs(tabs) do
                t.page.Visible = false
                tween(t.btn, 0.15, {TextColor3 = THEME.sub})
            end
            page.Visible = true
            tween(btn, 0.15, {TextColor3 = THEME.text})
            relayout()
        end
        btn.MouseButton1Click:Connect(select)
        relayout()
        if #tabs == 1 then select() end

        local tab = {}

        function tab:Header(text)
            local f = mk("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1}, page)
            mk("Frame", {Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = THEME.accent, BorderSizePixel = 0}, f)
            mk("Frame", {
                Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2),
                BackgroundColor3 = THEME.accent, BorderSizePixel = 0,
            }, f)
            mk("TextLabel", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text,
                TextColor3 = THEME.accent2, Font = Enum.Font.GothamBold, TextSize = 18,
            }, f)
        end

        function tab:Center(text, size, color)
            return mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, (size or 13) + 8), BackgroundTransparency = 1, Text = text,
                TextColor3 = color or THEME.text, Font = Enum.Font.GothamBold, TextSize = size or 13,
                TextWrapped = true,
            }, page)
        end

        function tab:Section(text)
            return mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = text,
                TextColor3 = THEME.accent2, Font = Enum.Font.GothamBold, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, page)
        end

        function tab:Label(text)
            local l = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, 17), BackgroundTransparency = 1, Text = text,
                TextColor3 = THEME.sub, Font = Enum.Font.Gotham, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
            }, page)
            mk("UIPadding", {PaddingLeft = UDim.new(0, 3)}, l)
            return l
        end

        function tab:Frame(h)
            return mk("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1}, page)
        end

        function tab:Button(text, cb)
            local b = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = THEME.item, Text = text,
                TextColor3 = THEME.text, Font = Enum.Font.GothamMedium, TextSize = 12,
                AutoButtonColor = false, BorderSizePixel = 0,
            }, page)
            corner(b, 5) stroke(b)
            hover(b, "item", "hover")
            b.MouseButton1Click:Connect(function() task.spawn(cb) end)
            return b
        end

        function tab:Toggle(text, default, cb)
            local r = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = THEME.item, Text = "",
                AutoButtonColor = false, BorderSizePixel = 0,
            }, page)
            corner(r, 5) stroke(r)
            hover(r, "item", "hover")
            mk("TextLabel", {
                Size = UDim2.new(1, -52, 1, 0), Position = UDim2.fromOffset(8, 0),
                BackgroundTransparency = 1, Text = text, TextColor3 = THEME.text,
                Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
            }, r)
            local pill = mk("Frame", {
                Size = UDim2.fromOffset(32, 16), Position = UDim2.new(1, -38, 0.5, -8),
                BackgroundColor3 = THEME.line, BorderSizePixel = 0,
            }, r)
            corner(pill, 8)
            local knob = mk("Frame", {
                Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(2, 2),
                BackgroundColor3 = THEME.sub, BorderSizePixel = 0,
            }, pill)
            corner(knob, 6)

            local obj = {State = false}
            function obj:Set(v)
                self.State = v
                tween(pill, 0.15, {BackgroundColor3 = v and THEME.accent or THEME.line})
                tween(knob, 0.15, {
                    BackgroundColor3 = v and Color3.new(1, 1, 1) or THEME.sub,
                    Position = v and UDim2.fromOffset(18, 2) or UDim2.fromOffset(2, 2),
                })
                task.spawn(cb, v)
            end
            r.MouseButton1Click:Connect(function() obj:Set(not obj.State) end)
            if default then obj:Set(true) end
            return obj
        end

        function tab:TextBox(text, placeholder, cb)
            local r = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = THEME.item, BorderSizePixel = 0,
            }, page)
            corner(r, 5) stroke(r)
            mk("TextLabel", {
                Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.fromOffset(8, 0),
                BackgroundTransparency = 1, Text = text, TextColor3 = THEME.text,
                Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
            }, r)
            local box = mk("TextBox", {
                Size = UDim2.new(0.4, 0, 0, 20), Position = UDim2.new(0.6, -6, 0.5, -10),
                BackgroundColor3 = THEME.bg, Text = "", PlaceholderText = placeholder or "",
                PlaceholderColor3 = THEME.sub, TextColor3 = THEME.text,
                Font = Enum.Font.Gotham, TextSize = 11, ClearTextOnFocus = false, BorderSizePixel = 0,
            }, r)
            corner(box, 4) stroke(box)
            box.FocusLost:Connect(function() cb(box.Text) end)
            return box
        end

        -- senarai warna UI
        function tab:ColorList(themes, current, onPick)
            local checks = {}
            for _, t in ipairs(themes) do
                local r = mk("TextButton", {
                    Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = THEME.item, Text = "",
                    AutoButtonColor = false, BorderSizePixel = 0,
                }, page)
                corner(r, 5) stroke(r)
                hover(r, "item", "hover")

                local sw = mk("Frame", {
                    Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(8, 5),
                    BackgroundColor3 = t.c.bg, BorderSizePixel = 0,
                }, r)
                corner(sw, 10)
                sw:SetAttribute("NoTheme", true)
                local swStroke = mk("UIStroke", {Color = t.c.line, Thickness = 1}, sw)
                swStroke:SetAttribute("NoTheme", true)
                local dot = mk("Frame", {
                    Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(5, 5),
                    BackgroundColor3 = t.c.accent, BorderSizePixel = 0,
                }, sw)
                corner(dot, 5)
                dot:SetAttribute("NoTheme", true)

                mk("TextLabel", {
                    Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(36, 0),
                    BackgroundTransparency = 1, Text = t.name, TextColor3 = THEME.text,
                    Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
                }, r)
                local ck = mk("TextLabel", {
                    Size = UDim2.fromOffset(24, 28), Position = UDim2.new(1, -30, 0, 1),
                    BackgroundTransparency = 1, Text = "✔", TextColor3 = THEME.accent,
                    Font = Enum.Font.GothamBold, TextSize = 15, Visible = (t.name == current),
                }, r)
                checks[t.name] = ck

                r.MouseButton1Click:Connect(function()
                    for n, c in pairs(checks) do c.Visible = (n == t.name) end
                    task.spawn(onPick, t)
                end)
            end
        end

        -- senarai pemain (username + display name) dengan kotak carian
        function tab:PlayerPicker(onSelect, infoFn)
            local holder = mk("Frame", {Size = UDim2.new(1, 0, 0, 138), BackgroundTransparency = 1}, page)
            local search = mk("TextBox", {
                Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = THEME.item, Text = "",
                PlaceholderText = "Cari username / display name...", PlaceholderColor3 = THEME.sub,
                TextColor3 = THEME.text, Font = Enum.Font.Gotham, TextSize = 11,
                ClearTextOnFocus = false, BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left,
            }, holder)
            corner(search, 5) stroke(search)
            mk("UIPadding", {PaddingLeft = UDim.new(0, 8)}, search)

            local list = mk("ScrollingFrame", {
                Size = UDim2.new(1, 0, 0, 108), Position = UDim2.fromOffset(0, 30),
                BackgroundColor3 = THEME.panel, BorderSizePixel = 0, ScrollBarThickness = 2,
                ScrollBarImageColor3 = THEME.accent, CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
            }, holder)
            corner(list, 5) stroke(list)
            mk("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, list)
            mk("UIPadding", {
                PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2),
            }, list)

            local obj = {Selected = nil}

            local function refresh()
                for _, c in ipairs(list:GetChildren()) do
                    if c:IsA("TextButton") then c:Destroy() end
                end
                local q = search.Text:lower()
                local plrs = Players:GetPlayers()
                table.sort(plrs, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)
                for _, plr in ipairs(plrs) do
                    if plr ~= P then
                        if q == "" or plr.Name:lower():find(q, 1, true) or plr.DisplayName:lower():find(q, 1, true) then
                            local sel = obj.Selected == plr
                            local tag = infoFn and infoFn(plr) or ""
                            local b = mk("TextButton", {
                                Size = UDim2.new(1, 0, 0, 22),
                                BackgroundColor3 = sel and THEME.accent or THEME.item,
                                Text = plr.DisplayName .. " (@" .. plr.Name .. ")" .. tag,
                                TextColor3 = sel and Color3.new(1, 1, 1) or THEME.text,
                                Font = Enum.Font.Gotham, TextSize = 11,
                                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                                AutoButtonColor = false, BorderSizePixel = 0,
                            }, list)
                            corner(b, 4)
                            mk("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, b)
                            b.MouseButton1Click:Connect(function()
                                obj.Selected = plr
                                task.spawn(onSelect, plr)
                                refresh()
                            end)
                        end
                    end
                end
            end
            obj.Refresh = refresh

            search:GetPropertyChangedSignal("Text"):Connect(refresh)
            Players.PlayerAdded:Connect(function() task.delay(0.3, refresh) end)
            Players.PlayerRemoving:Connect(function(plr)
                if obj.Selected == plr then
                    obj.Selected = nil
                    task.spawn(onSelect, nil)
                end
                task.delay(0.3, refresh)
            end)
            task.spawn(function()
                while true do
                    refresh()
                    task.wait(5)
                end
            end)
            return obj
        end

        return tab
    end

    return win
end

-- ============================================================
-- HELPERS
-- ============================================================
local function F(n)
    if not n or n == 0 then return "0" end
    if n >= 1e18 then return string.format("%.2fQi", n / 1e18)
    elseif n >= 1e15 then return string.format("%.2fQa", n / 1e15)
    elseif n >= 1e12 then return string.format("%.2fT", n / 1e12)
    elseif n >= 1e9 then return string.format("%.2fB", n / 1e9)
    elseif n >= 1e6 then return string.format("%.2fM", n / 1e6)
    elseif n >= 1e3 then return string.format("%.2fK", n / 1e3)
    else return string.format("%.1f", n) end
end

local function Ftime(s)
    return string.format("%dd %dh %dm %ds", math.floor(s / 86400), math.floor((s % 86400) / 3600),
        math.floor((s % 3600) / 60), math.floor(s % 60))
end

-- ============================================================
-- ANTI LAG + MUTE SOUND (toggle)
-- ============================================================
local SoundService = game:GetService("SoundService")
local antiOn, muteTog, fpsTog = false, false, false
local lagActive, muteActive = false, false
local savedLag, savedMute = {}, {}
local hooked = setmetatable({}, {__mode = "k"})
local antiToggles, muteToggles = {}, {}

local function setProp(list, o, p, v)
    local ok, old = pcall(function() return o[p] end)
    if ok and old ~= v then
        list[#list + 1] = {o, p, old}
        pcall(function() o[p] = v end)
    end
end

local function restoreList(list)
    for i = #list, 1, -1 do
        local r = list[i]
        pcall(function() r[1][r[2]] = r[3] end)
    end
    table.clear(list)
end

local function lagFix(o)
    if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Fire")
        or o:IsA("Smoke") or o:IsA("Sparkles") or o:IsA("PostEffect") then
        setProp(savedLag, o, "Enabled", false)
    elseif o:IsA("BasePart") then
        setProp(savedLag, o, "CastShadow", false)
        setProp(savedLag, o, "Reflectance", 0)
    elseif o:IsA("Atmosphere") then
        setProp(savedLag, o, "Density", 0)
        setProp(savedLag, o, "Haze", 0)
    end
end

local function hush(o)
    if not o:IsA("Sound") then return end
    setProp(savedMute, o, "Volume", 0)
    if o.Playing then pcall(function() o:Stop() end) end
    if not hooked[o] then
        hooked[o] = o:GetPropertyChangedSignal("Playing"):Connect(function()
            if muteActive and o.Playing then
                pcall(function() o.Volume = 0 o:Stop() end)
            end
        end)
    end
end

local function touch(o)
    if lagActive then lagFix(o) end
    if muteActive then hush(o) end
end

local function sweep(roots)
    task.spawn(function()
        local n = 0
        for _, root in ipairs(roots) do
            for _, o in ipairs(root:GetDescendants()) do
                touch(o)
                n += 1
                if n % 1500 == 0 then task.wait() end
            end
        end
    end)
end

local function roots()
    return {workspace, SoundService, P:FindFirstChild("PlayerGui") or P, LIGHT}
end

local rendSaved
local function refreshAnti()
    local wantLag, wantMute = antiOn or fpsTog, antiOn or muteTog

    if wantLag and not lagActive then
        lagActive = true
        pcall(function()
            local r = settings().Rendering
            rendSaved = r.QualityLevel
            r.QualityLevel = Enum.QualityLevel.Level01
        end)
        setProp(savedLag, LIGHT, "GlobalShadows", false)
        setProp(savedLag, LIGHT, "FogEnd", 9e9)
        setProp(savedLag, LIGHT, "EnvironmentDiffuseScale", 0)
        setProp(savedLag, LIGHT, "EnvironmentSpecularScale", 0)
        pcall(function()
            local t = workspace.Terrain
            setProp(savedLag, t, "WaterWaveSize", 0)
            setProp(savedLag, t, "WaterWaveSpeed", 0)
            setProp(savedLag, t, "WaterReflectance", 0)
            setProp(savedLag, t, "Decoration", false)
        end)
    elseif not wantLag and lagActive then
        lagActive = false
        restoreList(savedLag)
        pcall(function() if rendSaved then settings().Rendering.QualityLevel = rendSaved end end)
    end

    if wantMute and not muteActive then
        muteActive = true
    elseif not wantMute and muteActive then
        muteActive = false
        restoreList(savedMute)
    end

    if lagActive or muteActive then sweep(roots()) end
end

-- sambung sekali sahaja: apa-apa yang baru muncul terus dibisukan / dikurangkan
for _, root in ipairs(roots()) do
    root.DescendantAdded:Connect(function(o)
        if lagActive or muteActive then touch(o) end
    end)
end
task.spawn(function()
    local pg = P:WaitForChild("PlayerGui")
    pg.DescendantAdded:Connect(function(o) if muteActive then hush(o) end end)
end)

local function syncOthers(list, s)
    for _, t in ipairs(list) do
        if t.State ~= s then t:Set(s) end
    end
end

local function antiToggle(tab)
    local t
    t = tab:Toggle("Anti Lag (tiada lag + tiada sound)", false, function(s)
        if s == antiOn then return end
        antiOn = s
        syncOthers(antiToggles, s)
        refreshAnti()
    end)
    table.insert(antiToggles, t)
end

local fpsToggles = {}
local function fpsToggle(tab)
    local t
    t = tab:Toggle("FPS Booster (grafik rendah sahaja)", false, function(s)
        if s == fpsTog then return end
        fpsTog = s
        syncOthers(fpsToggles, s)
        refreshAnti()
    end)
    table.insert(fpsToggles, t)
end

local function muteToggle(tab)
    local t
    t = tab:Toggle("Mute Sound Game sahaja", false, function(s)
        if s == muteTog then return end
        muteTog = s
        syncOthers(muteToggles, s)
        refreshAnti()
    end)
    table.insert(muteToggles, t)
end

-- ============================================================
-- ENJIN FARM (buatan sendiri)
-- ============================================================

-- 1) Penghantar rep berasaskan "bajet" per frame
local function newRepEngine(rate)
    local self = {rate = rate, running = false}
    local conn, budget = nil, 0
    function self:start()
        if conn then return end
        budget, self.running = 0, true
        conn = RUN.Heartbeat:Connect(function(dt)
            budget = math.min(budget + self.rate * dt, 40)
            local n = math.floor(budget)
            if n > 0 then
                budget -= n
                for _ = 1, n do ME:FireServer("rep") end
            end
        end)
    end
    function self:stop()
        if conn then conn:Disconnect() conn = nil end
        self.running = false
    end
    return self
end

-- 2) Sesi: jejak masa berjalan + perubahan nilai statistik
local function newSession(reads)
    local s = {running = false, started = 0, banked = 0, base = {}}
    for k, f in pairs(reads) do s.base[k] = f() end
    function s:elapsed() return self.banked + (self.running and (os.clock() - self.started) or 0) end
    function s:resume() if not self.running then self.running, self.started = true, os.clock() end end
    function s:pause()
        if self.running then self.banked += os.clock() - self.started self.running = false end
    end
    function s:gain(k) return reads[k]() - self.base[k] end
    function s:perHour(k)
        local e = self:elapsed()
        return e > 1 and self:gain(k) / e * 3600 or 0
    end
    function s:reset() for k, f in pairs(reads) do self.base[k] = f() end self.banked = 0 self.started = os.clock() end
    return s
end

-- 3) Pet: pangkalan data ringkas + pemilih loadout
local PET_DB = {  -- {nama, rep, str, dur, reb}
    {"Omega Overlord", 20, 0, 0, 0},   {"Swift Samurai", 15, 0, 0, 0},
    {"Inferno Drake", 40, 0, 0, 0},    {"Powercore Hound", 0, 25, 15, 0},
    {"Inferno Unicorn", 0, 25, 25, 0}, {"Titanium Hydra", 0, 0, 0, 2},
    {"Tribal Overlord", 0, 0, 0, 2},   {"Common Boss Pet", 5, 0, 0, 0},
    {"Rare Boss Pet", 7, 0, 0, 0},     {"Epic Boss Pet", 10, 0, 0, 0},
    {"Rainbow Boss Pet", 10, 7, 0, 0}, {"Legendary Boss Pet", 10, 10, 0, 0},
    {"Mythic Boss Pet", 10, 20, 0, 0},
}
local PETDATA = {}
for _, r in ipairs(PET_DB) do PETDATA[r[1]] = {rep = r[2], str = r[3], dur = r[4], reb = r[5]} end
local SLOTS, REP_CAP = 12, 100

local function equipRemote(action, pet)
    pcall(function() RS.rEvents.equipPetEvent:FireServer(action, pet) end)
end

local function ownedPets()
    local list = {}
    local pf = P:FindFirstChild("petsFolder")
    if not pf then return list end
    for _, f in ipairs(pf:GetChildren()) do
        if f:IsA("Folder") then
            for _, pet in ipairs(f:GetChildren()) do
                local d = PETDATA[pet.Name]
                if d then list[#list + 1] = {inst = pet, d = d} end
            end
        end
    end
    return list
end

local function unequipAll()
    local pf = P:FindFirstChild("petsFolder")
    if not pf then return end
    for _, f in ipairs(pf:GetChildren()) do
        if f:IsA("Folder") then
            for _, pet in ipairs(f:GetChildren()) do equipRemote("unequipPet", pet) end
        end
    end
    task.wait(0.08)
end

local function choose(goal)
    local pets, picked, used = ownedPets(), {}, {}
    local function take(p) picked[#picked + 1] = p.inst used[p] = true end
    if goal == "reb" then
        table.sort(pets, function(a, b) return a.d.reb > b.d.reb end)
        for _, p in ipairs(pets) do
            if #picked >= SLOTS then break end
            if p.d.reb > 0 then take(p) end
        end
    else
        local repSum = 0
        table.sort(pets, function(a, b) return a.d.rep > b.d.rep end)
        for _, p in ipairs(pets) do
            if #picked >= SLOTS or repSum >= REP_CAP then break end
            if p.d.rep > 0 then take(p) repSum += p.d.rep end
        end
        table.sort(pets, function(a, b) return (a.d.str + a.d.dur) > (b.d.str + b.d.dur) end)
        for _, p in ipairs(pets) do
            if #picked >= SLOTS then break end
            if not used[p] and (p.d.str + p.d.dur) > 0 then take(p) end
        end
    end
    return picked
end

local function wearLoadout(goal)
    unequipAll()
    for _, inst in ipairs(choose(goal)) do equipRemote("equipPet", inst) end
end

-- ============================================================
-- KILL HELPERS
-- ============================================================
local function karmaOf(plr)
    local good, evil
    local function scan(folder)
        for _, v in ipairs(folder:GetChildren()) do
            if v:IsA("IntValue") or v:IsA("NumberValue") then
                local n = v.Name:lower()
                if n:find("karma") then
                    if n:find("good") then good = v.Value
                    elseif n:find("evil") or n:find("bad") then evil = v.Value end
                end
            end
        end
    end
    scan(plr)
    local ls = plr:FindFirstChild("leaderstats")
    if ls then scan(ls) end
    if good == nil and evil == nil then return nil end
    good, evil = good or 0, evil or 0
    if evil > good then return "bad" elseif good > evil then return "good" end
    return nil
end

local function karmaTag(plr)
    local k = karmaOf(plr)
    if k == "bad" then return "  [Bad]" elseif k == "good" then return "  [Good]" end
    return ""
end

local function alive(plr)
    local c = plr and plr.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    return h ~= nil and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") ~= nil
end

local function equipPunch(c)
    local hum = c:FindFirstChildOfClass("Humanoid")
    local tool = c:FindFirstChild("Punch") or (P:FindFirstChild("Backpack") and P.Backpack:FindFirstChild("Punch"))
    if tool and hum and tool.Parent ~= c then hum:EquipTool(tool) end
end

local function touch(a, b, s)
    if type(firetouchinterest) == "function" and a and b then pcall(firetouchinterest, a, b, s) end
end

local function attack(plr)
    local c, tc = P.Character, plr.Character
    if not c or not tc then return end
    local hrp, troot = c:FindFirstChild("HumanoidRootPart"), tc:FindFirstChild("HumanoidRootPart")
    if not hrp or not troot then return end
    equipPunch(c)
    hrp.CFrame = troot.CFrame * CFrame.new(0, 0, 2.5)
    hrp.AssemblyLinearVelocity = Vector3.zero
    pcall(function()
        ME:FireServer("punch", "rightHand")
        ME:FireServer("punch", "leftHand")
    end)
    for _, n in ipairs({"RightHand", "LeftHand", "Right Arm", "Left Arm"}) do
        local hand = c:FindFirstChild(n)
        if hand then touch(troot, hand, 0) touch(troot, hand, 1) end
    end
end

-- ============================================================
-- BUILD UI
-- ============================================================
local W = Window(HUB .. " Hello, " .. P.Name)
local T = {
    Reb  = W:Tab("Rebirths"),
    Str  = W:Tab("Strength"),
    Kill = W:Tab("Killing"),
    Boss = W:Tab("Boss"),
    Oth  = W:Tab("Other"),
    Cfg  = W:Tab("Configs"),
    Info = W:Tab("Info"),
}

-- ---------------- REBIRTH (mesin keadaan) ----------------
local rebStatus  = T.Reb:Label("Status: Idle")
local rebRuntime = T.Reb:Label("Runtime: 0d 0h 0m 0s")
local rebStats   = T.Reb:Label("Rebirths: " .. F(RB.Value) .. " | Gained: 0")
local rebNeed    = T.Reb:Label("Strength diperlukan: -")
local rebPace    = T.Reb:Label("Pace: -- /h | -- /day")
local rebTarget  = 0
T.Reb:TextBox("Rebirth Sasaran", "contoh 500", function(v) rebTarget = math.floor(tonumber(v) or 0) end)
local rebEta     = T.Reb:Label("Masa ke sasaran: set sasaran dulu")

local rebOn, rebBusy = false, false
local grindRate = 300
local grindEngine = newRepEngine(grindRate)
local rebSess = newSession({rb = function() return RB.Value end})
local function needStrength() return 5000 + RB.Value * 2550 end

local PHASE = {}
function PHASE.gear()
    rebStatus.Text = "Status: Pasang pet farm..."
    wearLoadout("grind")
    task.wait(0.15)
    return "grind"
end
function PHASE.grind()
    local goal = needStrength()
    grindEngine.rate = grindRate
    grindEngine:start()
    while rebOn and ST.Value < goal do
        rebStatus.Text = "Status: Farming " .. F(ST.Value) .. " / " .. F(goal)
        task.wait(0.1)
    end
    grindEngine:stop()
    return rebOn and "swap" or nil
end
function PHASE.swap()
    rebStatus.Text = "Status: Pasang pet rebirth..."
    wearLoadout("reb")
    task.wait(0.1)
    return "rebirth"
end
function PHASE.rebirth()
    rebStatus.Text = "Status: Rebirth..."
    local before = RB.Value
    for _ = 1, 40 do
        if not rebOn or RB.Value > before then break end
        pcall(function() RS.rEvents.rebirthRemote:InvokeServer("rebirthRequest") end)
        task.wait(0.05)
    end
    return "respawn"
end
function PHASE.respawn()
    rebStatus.Text = "Status: Tunggu respawn..."
    local waited = 0
    while rebOn and waited < 6 and not (P.Character and P.Character:FindFirstChild("HumanoidRootPart")) do
        task.wait(0.1)
        waited += 0.1
    end
    task.wait(0.2)
    return "gear"
end

T.Reb:TextBox("Grind Rate (reps/s)", "300", function(v)
    local n = tonumber(v)
    if n then grindRate = math.clamp(math.floor(n), 20, 900) grindEngine.rate = grindRate end
end)

T.Reb:Toggle("Auto Rebirth", false, function(on)
    rebOn = on
    if on then
        rebSess:resume()
        if rebBusy then return end
        rebBusy = true
        task.spawn(function()
            local ph = "gear"
            while rebOn and ph do ph = PHASE[ph]() end
            grindEngine:stop()
            rebBusy = false
            rebStatus.Text = "Status: Berhenti"
        end)
    else
        rebSess:pause()
    end
end)

task.spawn(function()
    while true do
        rebRuntime.Text = "Runtime: " .. Ftime(rebSess:elapsed())
        rebStats.Text = "Rebirths: " .. F(RB.Value) .. " | Gained: " .. F(rebSess:gain("rb"))
        rebNeed.Text = "Strength diperlukan: " .. F(needStrength())
        local ph = rebSess:perHour("rb")
        if ph > 0 then rebPace.Text = "Pace: " .. F(ph) .. " /h | " .. F(ph * 24) .. " /day" end
        if rebTarget > RB.Value then
            local left = rebTarget - RB.Value
            local needStr = left * 5000 + 2550 * ((RB.Value + rebTarget - 1) * left / 2)
            rebEta.Text = ph > 0
                and ("Ke " .. F(rebTarget) .. ": " .. Ftime(left / ph * 3600) .. " (Str " .. F(needStr) .. ")")
                or ("Ke " .. F(rebTarget) .. ": tunggu data pace... (Str " .. F(needStr) .. ")")
        elseif rebTarget > 0 then
            rebEta.Text = "Sasaran rebirth dah dicapai"
        end
        task.wait(0.5)
    end
end)

-- ---------------- STRENGTH (turbo auto-tune / manual) ----------------
local sStatus = T.Str:Label("Status: Idle")
local sTime   = T.Str:Label("Runtime: 0d 0h 0m 0s")
local sStrL   = T.Str:Label("Strength: " .. F(ST.Value) .. " | Gained: 0")
local sDurL   = T.Str:Label("Durability: " .. F(DU.Value) .. " | Gained: 0")
local sAvgL   = T.Str:Label("Avg Str: -- /h | -- /day")
local sAvgL2  = T.Str:Label("Avg Dura: -- /h | -- /day")
local sRateL  = T.Str:Label("Rate: -")

local sSess   = newSession({str = function() return ST.Value end, dur = function() return DU.Value end})
local sEngine = newRepEngine(120)
local sMode, tuneGen, manualRate = nil, 0, 40
local tTurbo, tManual

local function applyFarm()
    if sMode then
        if not sEngine.running then sEngine:start() end
        sSess:resume()
    else
        sEngine:stop()
        sSess:pause()
        sStatus.Text = "Status: Berhenti"
    end
end

-- hill-climbing: laras kadar rep ikut pertambahan strength sebenar
local function tuneLoop(gen)
    local dir, step, last = 1, 60, -1
    sEngine.rate = 100
    while sMode == "turbo" and tuneGen == gen do
        local s0, t0 = ST.Value, os.clock()
        task.wait(3)
        if not (sMode == "turbo" and tuneGen == gen) then break end
        local gain = (ST.Value - s0) / (os.clock() - t0)
        if last >= 0 and gain < last * 1.02 then
            dir = -dir
            step = math.max(10, step // 2)
        end
        last = gain
        sEngine.rate = math.clamp(sEngine.rate + dir * step, 60, 659)
    end
end

tTurbo = T.Str:Toggle("Turbo Farm (auto-tune)", false, function(on)
    if on then
        sMode = "turbo"
        tuneGen += 1
        task.spawn(tuneLoop, tuneGen)
        if tManual and tManual.State then tManual:Set(false) end
    elseif sMode == "turbo" then
        sMode = nil
    end
    applyFarm()
end)

T.Str:TextBox("Manual Rate (reps/s)", "40", function(v)
    local n = tonumber(v)
    if n then
        manualRate = math.clamp(math.floor(n), 1, 1000)
        if sMode == "manual" then sEngine.rate = manualRate end
    end
end)

tManual = T.Str:Toggle("Manual Rate Farm", false, function(on)
    if on then
        sMode = "manual"
        tuneGen += 1
        sEngine.rate = manualRate
        if tTurbo and tTurbo.State then tTurbo:Set(false) end
    elseif sMode == "manual" then
        sMode = nil
    end
    applyFarm()
end)

task.spawn(function()
    while true do
        sTime.Text = "Runtime: " .. Ftime(sSess:elapsed())
        sStrL.Text = "Strength: " .. F(ST.Value) .. " | Gained: " .. F(sSess:gain("str"))
        sDurL.Text = "Durability: " .. F(DU.Value) .. " | Gained: " .. F(sSess:gain("dur"))
        sAvgL.Text = "Avg Str: " .. F(sSess:perHour("str")) .. " /h | " .. F(sSess:perHour("str") * 24) .. " /day"
        sAvgL2.Text = "Avg Dura: " .. F(sSess:perHour("dur")) .. " /h | " .. F(sSess:perHour("dur") * 24) .. " /day"
        if sMode then
            sStatus.Text = "Status: " .. (sMode == "turbo" and "Turbo" or "Manual") .. " farming"
            sRateL.Text = "Rate: " .. math.floor(sEngine.rate) .. " reps/s"
        end
        task.wait(0.5)
    end
end)

-- ---------------- KILLING ----------------
local mode = {all = false, bad = false, good = false, target = false}
local selectedTarget = nil
local function anyGroup() return mode.all or mode.bad or mode.good end

local killStatus = T.Kill:Label("Status: Idle")

T.Kill:Section("Auto Kill")
T.Kill:Toggle("Auto Kill All",  false, function(s) mode.all  = s end)
T.Kill:Toggle("Auto Kill Bad",  false, function(s) mode.bad  = s end)
T.Kill:Toggle("Auto Kill Good", false, function(s) mode.good = s end)

T.Kill:Section("Kill Gains")
local targetLbl = T.Kill:Label("Target: -")
T.Kill:PlayerPicker(function(plr)
    selectedTarget = plr
    targetLbl.Text = plr and ("Target: " .. plr.DisplayName .. " (@" .. plr.Name .. ")") or "Target: -"
end, karmaTag)

local tgtToggle
tgtToggle = T.Kill:Toggle("Auto Kill (Target)", false, function(s)
    if s and not selectedTarget then
        targetLbl.Text = "Target: pilih pemain dari senarai dulu!"
        task.defer(function() tgtToggle:Set(false) end)
        return
    end
    mode.target = s
end)

local spectating = false
local function restoreCamera()
    local hum = P.Character and P.Character:FindFirstChildOfClass("Humanoid")
    if hum and workspace.CurrentCamera then workspace.CurrentCamera.CameraSubject = hum end
end
local specToggle
specToggle = T.Kill:Toggle("Spectate Player", false, function(s)
    if s and not selectedTarget then
        targetLbl.Text = "Target: pilih pemain dari senarai dulu!"
        task.defer(function() specToggle:Set(false) end)
        return
    end
    spectating = s
    if not s then restoreCamera() end
end)
task.spawn(function()
    while true do
        if spectating then
            local t = selectedTarget
            local hum = t and t.Character and t.Character:FindFirstChildOfClass("Humanoid")
            if hum and workspace.CurrentCamera then workspace.CurrentCamera.CameraSubject = hum end
        end
        task.wait(0.25)
    end
end)

T.Kill:Section("Utility")
antiToggle(T.Kill)
muteToggle(T.Kill)
T.Kill:Toggle("Anti AFK", true, function(s) antiAfkOn = s end)

task.spawn(function()
    while true do
        if not (anyGroup() or mode.target) then
            killStatus.Text = "Status: Idle"
            task.wait(0.3)
        else
            if mode.target then
                local t = selectedTarget
                if t and t.Parent then
                    killStatus.Text = "Status: Kill target " .. t.DisplayName
                    while mode.target and selectedTarget == t and t.Parent and alive(t) do
                        attack(t)
                        task.wait(0.06)
                    end
                    if mode.target and selectedTarget == t then
                        killStatus.Text = "Status: Target kena kill"
                        tgtToggle:Set(false)
                    end
                else
                    tgtToggle:Set(false)
                end
            end

            if anyGroup() then
                local list = {}
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= P and alive(plr) then
                        local k = karmaOf(plr)
                        if mode.all or (mode.bad and k == "bad") or (mode.good and k == "good") then
                            table.insert(list, plr)
                        end
                    end
                end
                if #list == 0 then
                    killStatus.Text = "Status: Tiada sasaran sesuai"
                    task.wait(0.5)
                end
                for _, plr in ipairs(list) do
                    if not anyGroup() then break end
                    killStatus.Text = "Status: Kill " .. plr.DisplayName
                    local t0 = tick()
                    while anyGroup() and plr.Parent and alive(plr) and tick() - t0 < 3 do
                        attack(plr)
                        task.wait(0.06)
                    end
                end
            end
            task.wait(0.05)
        end
    end
end)

-- ---------------- BOSS ----------------
local bossCfg
pcall(function()
    bossCfg = require(RS:WaitForChild("shared", 5):WaitForChild("config", 5):WaitForChild("BossEventConfig", 5))
end)
local RARITY_FALLBACK = {"Common", "Rare", "Epic", "Legendary", "Mythic", "Rainbow"}
local HALLOWEEN_NAMES = {
    GrimReaper = "Grim Reaper", FrankenBrute = "Frankenbrute",
    PumpkinTitan = "Pumpkin Titan", ScarecrowColossus = "Scarecrow Colossus",
}

local function findBoss()
    local model
    for _, c in ipairs(CS:GetTagged("BossEventBoss")) do
        if c:IsA("Model") and c:IsDescendantOf(workspace) then model = c break end
    end
    if not model then
        local ev = workspace:FindFirstChild("Events")
        local folder = ev and (ev:FindFirstChild("BossEvent") or ev:FindFirstChild("BossArena"))
        if folder then
            for _, c in ipairs(folder:GetDescendants()) do
                if c:IsA("Model") and (c:FindFirstChild("BossDamageHitbox") or CS:HasTag(c, "BossEventBoss")) then
                    model = c break
                end
            end
        end
    end
    if model then
        local stats = model:FindFirstChild("stats")
        local hv = stats and stats:FindFirstChild("Health")
        local mv = stats and stats:FindFirstChild("MaxHealth")
        local hitbox = model:FindFirstChild("BossDamageHitbox", true)
        if hitbox and hitbox:IsA("BasePart") then
            local hp = hv and hv.Value or workspace:GetAttribute("BossHealth") or 0
            local mhp = mv and mv.Value or workspace:GetAttribute("BossMaxHealth") or 0
            if type(hp) == "number" and hp > 0 then
                return {model = model, hitbox = hitbox, hp = hp, max = mhp,
                    name = workspace:GetAttribute("BossDisplayName") or model.Name, halloween = false}
            end
        end
    end
    local root = P.Character and P.Character:FindFirstChild("HumanoidRootPart")
    local best, bd
    for _, c in ipairs(CS:GetTagged("HalloweenBoss")) do
        if c:IsA("Model") and c:IsDescendantOf(workspace) then
            local hp = tonumber(c:GetAttribute("Health")) or 0
            if hp > 0 then
                local hb = c:FindFirstChild("BossDamageHitbox", true) or c.PrimaryPart or c:FindFirstChild("HumanoidRootPart")
                if hb and hb:IsA("BasePart") then
                    local d = root and (root.Position - hb.Position).Magnitude or 0
                    if not best or d < bd then
                        best = {model = c, hitbox = hb, hp = hp, max = tonumber(c:GetAttribute("MaxHealth")) or 0,
                            name = HALLOWEEN_NAMES[c:GetAttribute("BossId") or c.Name] or c.Name, halloween = true}
                        bd = d
                    end
                end
            end
        end
    end
    return best
end

local function rarityOf(b)
    if b.halloween then return "Halloween" end
    local idx
    if bossCfg and bossCfg.RARITIES then
        for i, r in ipairs(bossCfg.RARITIES) do
            if r.BossModel == b.model.Name or r.DisplayName == b.name or r.Name == b.name then idx = i break end
        end
    end
    return (idx and RARITY_FALLBACK[idx]) or b.name
end

local function formatCountdown(s)
    s = math.max(0, math.floor(s or 0))
    return string.format("%dh %dmin %ds", math.floor(s / 3600), math.floor(s % 3600 / 60), s % 60)
end

T.Boss:Section("Boss Info")
local bossLbl    = T.Boss:Label("Boss: None")
local rarityLbl  = T.Boss:Label("Rarity: -")
local nextLbl    = T.Boss:Label("Next Boss: -")
local hpLbl      = T.Boss:Label("Hp Boss: 0 / 0")
local dmgLbl     = T.Boss:Label("Damage: 0 (hit terakhir) | Total: 0")
local bossStatus = T.Boss:Label("Status: Idle")

local toastGui = mk("ScreenGui", {
    Name = "SyazwiToast", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 900,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, host)
local toastCount = 0
function notify(title, msg)
    toastCount += 1
    local slot = toastCount
    local f = mk("Frame", {
        Size = UDim2.fromOffset(300, 46), AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, -60), BackgroundColor3 = THEME.panel, BorderSizePixel = 0,
    }, toastGui)
    corner(f, 8) stroke(f, THEME.accent)
    mk("TextLabel", {
        Size = UDim2.new(1, -12, 0, 20), Position = UDim2.fromOffset(8, 3), BackgroundTransparency = 1,
        Text = title, TextColor3 = THEME.accent2, Font = Enum.Font.GothamBold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, f)
    mk("TextLabel", {
        Size = UDim2.new(1, -12, 0, 18), Position = UDim2.fromOffset(8, 23), BackgroundTransparency = 1,
        Text = msg or "", TextColor3 = THEME.text, Font = Enum.Font.Gotham, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    }, f)
    tween(f, 0.3, {Position = UDim2.new(0.5, 0, 0, 12)})
    task.delay(5, function()
        tween(f, 0.3, {Position = UDim2.new(0.5, 0, 0, -60)})
        task.wait(0.35)
        f:Destroy()
    end)
end

local bossAlert = true
T.Boss:Toggle("Alert Boss Spawn", true, function(s) bossAlert = s end)

local currentBoss
local autoBoss, autoClaim, claiming = false, false, false
local totalDmg = 0

task.spawn(function()
    local lastModel, lastHP, lastHit = nil, nil, 0
    while true do
        local ok, b = pcall(findBoss)
        b = ok and b or nil
        currentBoss = b
        if b then
            bossLbl.Text = "Boss: " .. b.name
            rarityLbl.Text = "Rarity: " .. rarityOf(b)
            local pctHp = b.max > 0 and math.floor(b.hp / b.max * 100) or 0
            hpLbl.Text = "Hp Boss: " .. F(b.hp) .. " / " .. F(b.max) .. " (" .. pctHp .. "%)"
            nextLbl.Text = "Next Boss: boss sedang aktif"
            if lastModel ~= b.model then
                if bossAlert then notify("🎃 Boss Spawn: " .. b.name, "Rarity: " .. rarityOf(b) .. " | HP " .. F(b.max)) end
                lastModel, lastHP, lastHit, totalDmg = b.model, b.hp, 0, 0
            elseif b.hp < lastHP then
                lastHit = lastHP - b.hp
                if autoBoss then totalDmg += lastHit end
                lastHP = b.hp
            elseif b.hp > lastHP then
                lastHP = b.hp
            end
            dmgLbl.Text = "Damage: " .. F(lastHit) .. " (hit terakhir) | Total: " .. F(totalDmg)
        else
            lastModel, lastHP = nil, nil
            bossLbl.Text = "Boss: None"
            rarityLbl.Text = "Rarity: -"
            hpLbl.Text = "Hp Boss: 0 / 0"
            local nt = workspace:GetAttribute("BossSpawnNextTime")
            nextLbl.Text = type(nt) == "number"
                and ("Next Boss: " .. formatCountdown(nt - workspace:GetServerTimeNow())) or "Next Boss: -"
        end
        task.wait(0.2)
    end
end)

T.Boss:Section("Auto")

local atk = {seq = nil, evadeUntil = 0}
local lastPunch = 0

local function headPos(b)
    local head = b.model:FindFirstChild("Head", true) or b.model:FindFirstChild("head", true)
    if head and head:IsA("BasePart") then return head.Position end
    if head and head:IsA("Bone") then return head.WorldPosition end
    return b.hitbox.Position + Vector3.new(0, b.hitbox.Size.Y * 0.35, 0)
end

local function evade(b, root)
    local m = b.model
    local seq = m:GetAttribute("BossAttackSequence")
    local kind = m:GetAttribute("BossAttackKind")
    local acf = m:GetAttribute("BossAttackCFrame")
    local impact = m:GetAttribute("BossAttackImpactTime")

    if type(seq) == "number" and seq ~= atk.seq then
        atk.seq = seq
        if type(kind) == "string" and typeof(acf) == "CFrame" and type(impact) == "number" then
            atk.evadeUntil = impact + 0.6
        end
    end
    if typeof(acf) ~= "CFrame" or workspace:GetServerTimeNow() > atk.evadeUntil then return nil end

    kind = string.lower(tostring(kind or ""))
    if kind:find("punch", 1, true) then
        local center = headPos(b)
        local dir = Vector3.new(acf.LookVector.X, 0, acf.LookVector.Z)
        if dir.Magnitude < 1 then dir = Vector3.new(b.hitbox.CFrame.LookVector.X, 0, b.hitbox.CFrame.LookVector.Z) end
        if dir.Magnitude < 1 then dir = Vector3.new(0, 0, 1) end
        root.CFrame = CFrame.lookAt(center - dir.Unit * 45, center)
        root.AssemblyLinearVelocity = Vector3.zero
        return "Punch"
    end
    if kind:find("stomp", 1, true) then
        local dir = Vector3.new(root.Position.X - acf.Position.X, 0, root.Position.Z - acf.Position.Z)
        if dir.Magnitude < 1 then dir = Vector3.new(-acf.LookVector.X, 0, -acf.LookVector.Z) end
        if dir.Magnitude < 1 then dir = Vector3.new(1, 0, 0) end
        root.CFrame = CFrame.lookAt(acf.Position + dir.Unit * 230 + Vector3.new(0, 18, 0), acf.Position)
        root.AssemblyLinearVelocity = Vector3.zero
        return "Stomp"
    end
    return nil
end

local function attackBoss(b)
    local c = P.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then bossStatus.Text = "Status: Menunggu respawn" return end

    local dodge = evade(b, root)
    if dodge == "Stomp" then bossStatus.Text = "Status: Dodge stomp" return end

    equipPunch(c)
    if dodge == "Punch" then
        bossStatus.Text = "Status: Dodge punch (belakang boss)"
    else
        bossStatus.Text = "Status: Fighting " .. b.name
        local center = headPos(b)
        root.CFrame = CFrame.lookAt(center, center + b.hitbox.CFrame.LookVector)
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero

    for _, n in ipairs({"LeftHand", "RightHand"}) do
        local hand = c:FindFirstChild(n)
        if hand then touch(b.hitbox, hand, 0) touch(b.hitbox, hand, 1) end
    end
    if os.clock() - lastPunch >= 0.3 then
        lastPunch = os.clock()
        pcall(function()
            ME:FireServer("punch", "leftHand")
            ME:FireServer("punch", "rightHand")
            local tool = c:FindFirstChild("Punch")
            if tool then tool:Activate() end
        end)
    end
end

T.Boss:Toggle("Auto Kill Boss", false, function(s)
    autoBoss = s
    if s then
        atk.seq, atk.evadeUntil = nil, 0
        bossStatus.Text = "Status: Menunggu boss spawn"
    elseif not autoClaim then
        bossStatus.Text = "Status: Idle"
    end
end)

task.spawn(function()
    local lastModel
    while true do
        if autoBoss and not claiming then
            local ok, b = pcall(findBoss)
            b = ok and b or nil
            if b then
                if lastModel ~= b.model then lastModel = b.model atk.seq, atk.evadeUntil = nil, 0 end
                pcall(attackBoss, b)
                task.wait(0.03)
            else
                lastModel = nil
                bossStatus.Text = "Status: Menunggu boss spawn"
                task.wait(0.25)
            end
        else
            task.wait(0.25)
        end
    end
end)

local claimed = setmetatable({}, {__mode = "k"})
local lastDeepScan = 0

local function findChest()
    local chest
    for _, c in ipairs(CS:GetTagged("BossEventChest")) do
        if c:IsDescendantOf(workspace) then chest = c break end
    end
    if not chest then chest = workspace:FindFirstChild("BossChest", true) end
    if not chest and os.clock() - lastDeepScan > 3 then
        lastDeepScan = os.clock()
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.Name == "bossChestPrompt" then chest = d.Parent break end
        end
    end
    if not chest then return end
    local prompt = chest:FindFirstChild("bossChestPrompt", true)
    local part = prompt and prompt.Parent
        or (chest:IsA("Model") and (chest.PrimaryPart or chest:FindFirstChildWhichIsA("BasePart", true))) or chest
    if part and part:IsA("BasePart") then return chest, prompt, part end
end

T.Boss:Toggle("Auto Claim Reward", false, function(s) autoClaim = s end)

task.spawn(function()
    while true do
        if autoClaim then
            local ok, chest, prompt, part = pcall(findChest)
            local seq = workspace:GetAttribute("BossResultSequence") or workspace:GetAttribute("BossSpawnSequence") or 0
            if ok and chest and claimed[chest] ~= seq and chest:GetAttribute("BossChestEmerging") ~= true then
                claiming = true
                bossStatus.Text = "Status: Collecting chest"
                local t0 = os.clock()
                repeat
                    local c = P.Character
                    local root = c and c:FindFirstChild("HumanoidRootPart")
                    if root and chest.Parent and part.Parent then
                        pcall(function()
                            root.CFrame = CFrame.lookAt(part.Position + Vector3.new(0, 3, 4), part.Position)
                            root.AssemblyLinearVelocity = Vector3.zero
                        end)
                        task.wait(0.15)
                        if not (prompt and prompt.Parent and type(fireproximityprompt) == "function"
                            and pcall(fireproximityprompt, prompt)) then
                            pcall(function()
                                VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                                task.wait(0.1)
                                VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                            end)
                        end
                    end
                    task.wait(0.25)
                until not autoClaim or P:GetAttribute("BossChestPending") == false
                    or not chest.Parent or os.clock() - t0 >= 12
                claimed[chest] = seq
                claiming = false
                bossStatus.Text = "Status: Reward di-claim"
            end
        end
        task.wait(0.4)
    end
end)

-- ---------------- OTHER ----------------
local eggLbl   = T.Oth:Label("Protein Eggs: 0")
local boostLbl = T.Oth:Label("x2 Strength: 0d 0h 0m 0s")
task.spawn(function()
    while true do
        local n = 0
        local b = P:FindFirstChild("Backpack")
        if b then for _, i in ipairs(b:GetChildren()) do if i.Name == "Protein Egg" then n += 1 end end end
        eggLbl.Text = "Protein Eggs: " .. n
        local f = P:FindFirstChild("boostTimersFolder")
        local bt = f and f:FindFirstChild("Protein Egg")
        boostLbl.Text = "x2 Strength: " .. Ftime((bt and bt:IsA("IntValue")) and bt.Value or 0)
        task.wait(1)
    end
end)

T.Oth:Toggle("Hide Pets", true, function(s)
    pcall(function() RS.rEvents.showPetsEvent:FireServer(s and "hidePets" or "showPets") end)
end)

-- Hide Popups: remote "showPopupsOption" ialah SUIS TOGGLE (bukan set on/off).
-- Dulu ia ditembak setiap kali suis ditekan / setiap execute, jadi popup terbuka semula sendiri.
-- Sekarang: baca keadaan sebenar kalau ada, kalau tak ingat keadaan terakhir dalam fail,
-- dan hanya tembak bila keadaan perlu BERUBAH.
local POP_FILE = "SyazwiHub_popups.txt"
local hidePopups = false
local popFlag
pcall(function()
    for _, d in ipairs(P:GetDescendants()) do
        if (d:IsA("BoolValue") or d:IsA("IntValue") or d:IsA("StringValue")) and d.Name:lower():find("popup") then
            popFlag = d break
        end
    end
end)
local popKnown = "shown"
pcall(function() if isfile and isfile(POP_FILE) then popKnown = readfile(POP_FILE) end end)

local function popupsShownNow()
    if popFlag then
        local v = popFlag.Value
        if type(v) == "boolean" then return v end
        if type(v) == "number" then return v ~= 0 end
        return tostring(v):lower() ~= "false"
    end
    return popKnown == "shown"
end

local lastPopFire = 0
local function setPopups(hide)
    hidePopups = hide
    if popupsShownNow() == hide then   -- perlu ditukar
        if tick() - lastPopFire < 1 then return end
        lastPopFire = tick()
        pcall(function() RS.rEvents.savePlayerSizeEvent:FireServer("showPopupsOption") end)
        popKnown = hide and "hidden" or "shown"
        pcall(function() if writefile then writefile(POP_FILE, popKnown) end end)
    end
end

-- kalau game buka popup balik sendiri (contoh lepas rebirth), tutup semula
if popFlag then
    task.spawn(function()
        while true do
            task.wait(3)
            if hidePopups and popupsShownNow() then setPopups(true) end
        end
    end)
end

-- sembunyi GUI popup di client juga
local function hidePopGui(o)
    if not hidePopups then return end
    if o.Name:lower():find("popup") then
        pcall(function()
            if o:IsA("ScreenGui") then o.Enabled = false
            elseif o:IsA("GuiObject") then o.Visible = false end
        end)
    end
end
task.spawn(function()
    local pg = P:WaitForChild("PlayerGui")
    pg.DescendantAdded:Connect(hidePopGui)
    while true do
        if hidePopups then for _, o in ipairs(pg:GetDescendants()) do hidePopGui(o) end end
        task.wait(2)
    end
end)

T.Oth:Toggle("Hide Popups", false, function(s) setPopups(s) end)

local function findTool(name)
    local c, b = P.Character, P:FindFirstChild("Backpack")
    return (c and c:FindFirstChild(name)) or (b and b:FindFirstChild(name))
end

local autoEgg, autoShake, autoWheel = false, false, false

task.spawn(function()
    while true do
        if autoEgg then
            local t = findTool("Protein Egg")
            if t then for _ = 1, 10 do ME:FireServer("proteinEgg", t) end end
            task.wait(0.5)
        else task.wait(1) end
    end
end)
T.Oth:Toggle("Eat Eggs", false, function(s) autoEgg = s end)

task.spawn(function()
    while true do
        if autoShake then
            local t = findTool("Tropical Shake")
            if t then ME:FireServer("tropicalShake", t) end
            task.wait(150)
        else task.wait(1) end
    end
end)
T.Oth:Toggle("Auto Shake", false, function(s) autoShake = s end)

task.spawn(function()
    while true do
        if autoWheel then
            pcall(function()
                local r = RS.rEvents.openFortuneWheelRemote
                local c = RS.shared.catalogs.fortuneWheelChances["Fortune Wheel"]
                r:InvokeServer("openFortuneWheel", c)
            end)
        end
        task.wait(1)
    end
end)
T.Oth:Toggle("Spin Fortune Wheel", false, function(s) autoWheel = s end)

local function tpE(pos)
    local c = P.Character or P.CharacterAdded:Wait()
    local h = c:WaitForChild("HumanoidRootPart")
    h.CFrame = CFrame.new(pos)
    h.AssemblyLinearVelocity = Vector3.zero
    h.AssemblyAngularVelocity = Vector3.zero
    task.wait(0.4)
    VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    task.wait(0.1)
    VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game)
end

T.Oth:Button("Industrial Lift",   function() tpE(Vector3.new(-5491.68945, 81.2379913, 4643.85791)) end)
T.Oth:Button("Industrial Squat",  function() tpE(Vector3.new(-5217.25049, 89.8445511, 5416.01025)) end)
T.Oth:Button("Overcharged Lift",  function() tpE(Vector3.new(-3023.363, 151.797, 4696.859)) end)
T.Oth:Button("Overcharged Squat", function() tpE(Vector3.new(-2673.216, 151.797, 5494.047)) end)
T.Oth:Button("Equip Rep Pets",    function() wearLoadout("grind") end)
antiToggle(T.Oth)
muteToggle(T.Oth)

do
-- ---------------- FPS / VISUAL / SERVER ----------------
T.Oth:Section("FPS & Visual")
fpsToggle(T.Oth)

local savedFB, savedFog = {}, {}
local fbOn, fogOn = false, false
local function applyFB()
    setProp(savedFB, LIGHT, "Brightness", 2)
    setProp(savedFB, LIGHT, "ClockTime", 14)
    setProp(savedFB, LIGHT, "GlobalShadows", false)
    setProp(savedFB, LIGHT, "Ambient", Color3.fromRGB(190, 190, 190))
    setProp(savedFB, LIGHT, "OutdoorAmbient", Color3.fromRGB(190, 190, 190))
end
local function applyFog()
    setProp(savedFog, LIGHT, "FogEnd", 9e9)
    setProp(savedFog, LIGHT, "FogStart", 9e9)
    for _, a in ipairs(LIGHT:GetChildren()) do
        if a:IsA("Atmosphere") then
            setProp(savedFog, a, "Density", 0)
            setProp(savedFog, a, "Haze", 0)
        end
    end
end
T.Oth:Toggle("Fullbright", false, function(s)
    fbOn = s
    if s then
        task.spawn(function() while fbOn do applyFB() task.wait(2) end end)
    else
        task.wait(0.1)
        restoreList(savedFB)
    end
end)
T.Oth:Toggle("Buang Kabus (No Fog)", false, function(s)
    fogOn = s
    if s then
        task.spawn(function() while fogOn do applyFog() task.wait(2) end end)
    else
        task.wait(0.1)
        restoreList(savedFog)
    end
end)

T.Oth:Section("Server")
local TPS = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
T.Oth:Button("Rejoin", function()
    notify("Rejoin...", "Masuk semula ke server ini")
    pcall(function()
        if #Players:GetPlayers() <= 1 then
            TPS:Teleport(game.PlaceId, P)
        else
            TPS:TeleportToPlaceInstance(game.PlaceId, game.JobId, P)
        end
    end)
end)
T.Oth:Button("Server Hop", function()
    notify("Server Hop", "Cari server lain...")
    local target
    pcall(function()
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        local data = HttpService:JSONDecode(game:HttpGet(url))
        local pool = {}
        for _, sv in ipairs(data.data or {}) do
            if sv.id ~= game.JobId and sv.playing and sv.maxPlayers and sv.playing >= 1 and sv.playing < sv.maxPlayers - 1 then
                pool[#pool + 1] = sv.id
            end
        end
        if #pool > 0 then target = pool[math.random(#pool)] end
    end)
    pcall(function()
        if target then TPS:TeleportToPlaceInstance(game.PlaceId, target, P)
        else TPS:Teleport(game.PlaceId, P) end
    end)
end)

-- ---------------- HADIAH HARIAN / GIFT / KOD ----------------
-- Nama remote tak dapat disahkan dari luar game. Butang Scan tunjuk remote yang ada;
-- auto claim hanya cuba remote yang namanya mengandungi "daily" / "gift".
T.Oth:Section("Hadiah & Kod")
local function allRemotes()
    local out = {}
    for _, d in ipairs(RS:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then out[#out + 1] = d end
    end
    return out
end
local function fireRemote(r, ...)
    local args = {...}
    pcall(function()
        if r:IsA("RemoteFunction") then r:InvokeServer(table.unpack(args))
        else r:FireServer(table.unpack(args)) end
    end)
end
local function matchName(r, words, banned)
    local n = r.Name:lower()
    for _, b in ipairs(banned or {}) do if n:find(b) then return false end end
    for _, w in ipairs(words) do if n:find(w) then return true end end
    return false
end
local rewardLbl = T.Oth:Label("Scan: belum")
T.Oth:Button("Scan Remote Hadiah / Kod", function()
    local names = {}
    for _, r in ipairs(allRemotes()) do
        if matchName(r, {"daily", "gift", "code", "redeem", "reward"}) then names[#names + 1] = r.Name end
    end
    rewardLbl.Text = #names > 0 and ("Jumpa: " .. table.concat(names, ", ")) or "Jumpa: tiada remote padanan"
    rewardLbl.Size = UDim2.new(1, 0, 0, 34)
    rewardLbl.TextWrapped = true
end)
local autoDaily = false
T.Oth:Toggle("Auto Claim Hadiah Harian / Gift", false, function(s)
    autoDaily = s
    if not s then return end
    task.spawn(function()
        while autoDaily do
            for _, r in ipairs(allRemotes()) do
                if matchName(r, {"daily", "gift"}, {"send", "give", "boss", "chest"}) then fireRemote(r) end
            end
            task.wait(120)
        end
    end)
end)
T.Oth:TextBox("Kod Redeem", "taip kod", function(code)
    code = (code or ""):gsub("%s+", "")
    if code == "" then return end
    local tried = 0
    for _, r in ipairs(allRemotes()) do
        if matchName(r, {"code", "redeem"}) then fireRemote(r, code) tried += 1 end
    end
    notify("Kod Redeem", tried > 0 and ("Dihantar: " .. code) or "Tiada remote kod dijumpai")
end)
end

-- ---------------- CONFIGS ----------------
T.Cfg:Section("Change Colour UI")
T.Cfg:ColorList(THEMES, currentTheme, function(t)
    applyTheme(t, W.Gui)
end)
T.Cfg:Center("", 6)
T.Cfg:Center("More Coming Soon....", 13, THEME.sub)

-- ---------------- INFO ----------------
T.Info:Header("Syazwi HUB l PUBLIC☢️")
T.Info:Center("Script Make By : SyazwiOnTop🔛🔝", 14, THEME.accent2)
T.Info:Center("", 8)
T.Info:Center("New Version Coming Soon❕....", 13, THEME.text)
T.Info:Center("", 8)
T.Info:Center("Support My Script More❤️", 13, THEME.text)

-- tunjuk UI selepas intro Halloween habis
task.spawn(function()
    local t0 = tick()
    while not introFinished and tick() - t0 < 20 do task.wait(0.1) end
    W:Reveal()
end)

print("[" .. HUB .. "] Loaded")
