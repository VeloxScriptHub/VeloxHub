-- VeloxShaders — Realistic Visual Overhaul
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/VeloxShaders.lua",true))()

local Lighting   = game:GetService("Lighting")
local TweenSvc   = game:GetService("TweenService")
local Players    = game:GetService("Players")
local RunSvc     = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local LP         = Players.LocalPlayer
local PGui       = LP.PlayerGui

-- ═══════════════════════════════════════════════
--  PRESETS
-- ═══════════════════════════════════════════════
local PRESETS = {
    {
        id = "cinematic",
        label = "Cinematic",
        dot = Color3.fromRGB(167,139,250),
        lighting = {
            Ambient           = Color3.fromRGB(20, 18, 30),
            OutdoorAmbient    = Color3.fromRGB(55, 50, 70),
            Brightness        = 1.4,
            ClockTime         = 14,
            FogEnd            = 2800,
            FogColor          = Color3.fromRGB(180,185,200),
            ShadowSoftness    = 0.3,
            ExposureCompensation = 0.1,
        },
        atmosphere = {
            Density           = 0.38,
            Offset            = 0.08,
            Color             = Color3.fromRGB(199,199,218),
            Decay             = Color3.fromRGB(96, 90,110),
            Glare             = 0.08,
            Haze              = 1.6,
        },
        bloom = { Intensity=0.6, Size=24, Threshold=0.95 },
        cc    = { Brightness=0.03, Contrast=0.14, Saturation=0.08, TintColor=Color3.fromRGB(240,235,255) },
        sun   = { Intensity=0.22, Spread=0.07 },
        dof   = { FarIntensity=0.14, NearIntensity=0.0, FocusDistance=48, InFocusRadius=28 },
    },
    {
        id = "golden",
        label = "Golden Hour",
        dot = Color3.fromRGB(245,158,11),
        lighting = {
            Ambient           = Color3.fromRGB(40, 28, 14),
            OutdoorAmbient    = Color3.fromRGB(90, 62, 28),
            Brightness        = 1.6,
            ClockTime         = 17.4,
            FogEnd            = 2200,
            FogColor          = Color3.fromRGB(220,170,110),
            ShadowSoftness    = 0.25,
            ExposureCompensation = 0.2,
        },
        atmosphere = {
            Density           = 0.52,
            Offset            = 0.12,
            Color             = Color3.fromRGB(220,160, 90),
            Decay             = Color3.fromRGB(120, 60, 20),
            Glare             = 0.22,
            Haze              = 2.6,
        },
        bloom = { Intensity=0.9, Size=28, Threshold=0.85 },
        cc    = { Brightness=0.06, Contrast=0.12, Saturation=0.22, TintColor=Color3.fromRGB(255,230,190) },
        sun   = { Intensity=0.44, Spread=0.10 },
        dof   = { FarIntensity=0.18, NearIntensity=0.0, FocusDistance=40, InFocusRadius=22 },
    },
    {
        id = "midnight",
        label = "Midnight",
        dot = Color3.fromRGB(59,130,246),
        lighting = {
            Ambient           = Color3.fromRGB(8,  10, 22),
            OutdoorAmbient    = Color3.fromRGB(14, 18, 40),
            Brightness        = 0.3,
            ClockTime         = 1.0,
            FogEnd            = 900,
            FogColor          = Color3.fromRGB(10, 12, 28),
            ShadowSoftness    = 0.6,
            ExposureCompensation = 0.6,
        },
        atmosphere = {
            Density           = 0.65,
            Offset            = 0.04,
            Color             = Color3.fromRGB(18, 20, 55),
            Decay             = Color3.fromRGB(8,   8, 20),
            Glare             = 0.0,
            Haze              = 0.9,
        },
        bloom = { Intensity=1.4, Size=32, Threshold=0.70 },
        cc    = { Brightness=-0.08, Contrast=0.22, Saturation=-0.18, TintColor=Color3.fromRGB(180,190,255) },
        sun   = { Intensity=0.0,  Spread=0.05 },
        dof   = { FarIntensity=0.28, NearIntensity=0.04, FocusDistance=30, InFocusRadius=16 },
    },
    {
        id = "overcast",
        label = "Overcast",
        dot = Color3.fromRGB(148,163,184),
        lighting = {
            Ambient           = Color3.fromRGB(50, 52, 56),
            OutdoorAmbient    = Color3.fromRGB(85, 88, 95),
            Brightness        = 1.0,
            ClockTime         = 12,
            FogEnd            = 1200,
            FogColor          = Color3.fromRGB(165,168,175),
            ShadowSoftness    = 0.8,
            ExposureCompensation = -0.1,
        },
        atmosphere = {
            Density           = 0.78,
            Offset            = 0.02,
            Color             = Color3.fromRGB(160,162,168),
            Decay             = Color3.fromRGB(100,102,108),
            Glare             = 0.0,
            Haze              = 3.5,
        },
        bloom = { Intensity=0.3, Size=18, Threshold=1.1 },
        cc    = { Brightness=-0.04, Contrast=0.08, Saturation=-0.22, TintColor=Color3.fromRGB(220,222,230) },
        sun   = { Intensity=0.0,  Spread=0.05 },
        dof   = { FarIntensity=0.0, NearIntensity=0.0, FocusDistance=60, InFocusRadius=40 },
    },
    {
        id = "neon",
        label = "Neon City",
        dot = Color3.fromRGB(236,72,153),
        lighting = {
            Ambient           = Color3.fromRGB(10,  6, 20),
            OutdoorAmbient    = Color3.fromRGB(18, 10, 40),
            Brightness        = 0.4,
            ClockTime         = 23,
            FogEnd            = 600,
            FogColor          = Color3.fromRGB(20, 8, 40),
            ShadowSoftness    = 0.5,
            ExposureCompensation = 0.8,
        },
        atmosphere = {
            Density           = 0.72,
            Offset            = 0.06,
            Color             = Color3.fromRGB(80, 20,120),
            Decay             = Color3.fromRGB(30,  8, 60),
            Glare             = 0.0,
            Haze              = 1.2,
        },
        bloom = { Intensity=1.8, Size=36, Threshold=0.60 },
        cc    = { Brightness=0.04, Contrast=0.28, Saturation=0.44, TintColor=Color3.fromRGB(220,170,255) },
        sun   = { Intensity=0.0,  Spread=0.05 },
        dof   = { FarIntensity=0.32, NearIntensity=0.06, FocusDistance=22, InFocusRadius=12 },
    },
}

-- ═══════════════════════════════════════════════
--  ORIGINAL STATE (restore on disable)
-- ═══════════════════════════════════════════════
local origLighting = {}
local origAtm      = {}
do
    local props = {"Ambient","OutdoorAmbient","Brightness","ClockTime","FogEnd","FogColor","ShadowSoftness","ExposureCompensation"}
    for _,p in pairs(props) do pcall(function() origLighting[p]=Lighting[p] end) end
    local atm = Lighting:FindFirstChildOfClass("Atmosphere")
    if atm then
        for _,p in pairs({"Density","Offset","Color","Decay","Glare","Haze"}) do
            pcall(function() origAtm[p]=atm[p] end)
        end
    end
end

-- ═══════════════════════════════════════════════
--  HELPERS
-- ═══════════════════════════════════════════════
local function tw(o,p,t) TweenSvc:Create(o,TweenInfo.new(t or 1.2,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),p):Play() end
local function mk(cls,parent,props)
    local o=Instance.new(cls); for k,v in pairs(props or {}) do o[k]=v end; if parent then o.Parent=parent end; return o
end
local function rnd(p,r) mk("UICorner",p,{CornerRadius=UDim.new(0,r or 8)}) end
local function brd(p,c,t) mk("UIStroke",p,{Color=c,Thickness=t or 1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end

-- ═══════════════════════════════════════════════
--  APPLY PRESET
-- ═══════════════════════════════════════════════
local activeEffects = {}

local function getOrCreate(cls, name)
    local existing = Lighting:FindFirstChild(name) or Lighting:FindFirstChildOfClass(cls)
    if existing and existing:IsA(cls) then return existing end
    local new = Instance.new(cls); new.Name=name; new.Parent=Lighting
    table.insert(activeEffects, new)
    return new
end

local function applyPreset(p)
    -- lighting
    tw(Lighting, p.lighting, 1.4)

    -- atmosphere
    local atm = getOrCreate("Atmosphere","Atmosphere")
    tw(atm, p.atmosphere, 1.4)

    -- bloom
    local bloom = getOrCreate("BloomEffect","VeloxBloom")
    tw(bloom, {Intensity=p.bloom.Intensity, Size=p.bloom.Size, Threshold=p.bloom.Threshold}, 1.0)
    bloom.Enabled = true

    -- color correction
    local cc = getOrCreate("ColorCorrectionEffect","VeloxCC")
    tw(cc, {Brightness=p.cc.Brightness, Contrast=p.cc.Contrast, Saturation=p.cc.Saturation, TintColor=p.cc.TintColor}, 1.0)
    cc.Enabled = true

    -- sun rays
    local sun = getOrCreate("SunRaysEffect","VeloxSun")
    tw(sun, {Intensity=p.sun.Intensity, Spread=p.sun.Spread}, 1.0)
    sun.Enabled = true

    -- depth of field
    local dof = getOrCreate("DepthOfFieldEffect","VeloxDOF")
    tw(dof, {FarIntensity=p.dof.FarIntensity, NearIntensity=p.dof.NearIntensity,
             FocusDistance=p.dof.FocusDistance, InFocusRadius=p.dof.InFocusRadius}, 1.0)
    dof.Enabled = p.dof.FarIntensity > 0 or p.dof.NearIntensity > 0
end

local function restoreAll()
    tw(Lighting, origLighting, 1.0)
    local atm = Lighting:FindFirstChildOfClass("Atmosphere")
    if atm then tw(atm, origAtm, 1.0) end
    for _, obj in pairs(activeEffects) do
        task.delay(1.1, function() pcall(function() obj:Destroy() end) end)
    end
    -- disable velox effects
    for _, name in pairs({"VeloxBloom","VeloxCC","VeloxSun","VeloxDOF"}) do
        local e = Lighting:FindFirstChild(name)
        if e then task.delay(1.1, function() pcall(function() e:Destroy() end) end) end
    end
    activeEffects = {}
end

-- ═══════════════════════════════════════════════
--  UI
-- ═══════════════════════════════════════════════
if PGui:FindFirstChild("VeloxShaders") then PGui.VeloxShaders:Destroy() end
local ROOT = mk("ScreenGui", PGui, {Name="VeloxShaders", ResetOnSpawn=false,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=200})

local D = {
    bg0    = Color3.fromRGB(4,   4,  14),
    bg1    = Color3.fromRGB(8,   8,  20),
    bg2    = Color3.fromRGB(12,  12, 28),
    bg2h   = Color3.fromRGB(17,  17, 38),
    border = Color3.fromRGB(28,  28, 58),
    accent = Color3.fromRGB(124, 58, 237),
    accentL= Color3.fromRGB(167,139, 250),
    text0  = Color3.fromRGB(240,240, 255),
    text1  = Color3.fromRGB(160,160, 200),
    text2  = Color3.fromRGB(80,  80, 120),
    white  = Color3.fromRGB(255,255, 255),
    green  = Color3.fromRGB(16, 185, 129),
    red    = Color3.fromRGB(239, 68,  68),
}

local WIN_W = 310
local WIN_H = 310
local shadersOn = false
local currentPreset = nil

-- pill (always visible, click to open panel)
local Pill = mk("TextButton", ROOT, {
    Size=UDim2.fromOffset(84,26),
    Position=UDim2.new(1,-94, 0, 42),
    BackgroundColor3=D.bg1,
    Text="", ZIndex=20, AutoButtonColor=false,
})
rnd(Pill,13); brd(Pill,D.border,1)
local pillDot=mk("Frame",Pill,{Size=UDim2.fromOffset(6,6),Position=UDim2.fromOffset(10,10),
    BackgroundColor3=D.text2,ZIndex=21}); rnd(pillDot,3)
local pillTxt=mk("TextLabel",Pill,{Size=UDim2.new(1,-24,1,0),Position=UDim2.fromOffset(22,0),
    BackgroundTransparency=1,Text="SHADERS",Font=Enum.Font.GothamBold,TextSize=10,
    TextColor3=D.text1,ZIndex=21})
local pillStat=mk("TextLabel",Pill,{Size=UDim2.fromOffset(28,14),Position=UDim2.new(1,-30,0.5,-7),
    BackgroundColor3=D.bg0,Text="OFF",Font=Enum.Font.GothamBold,TextSize=8,
    TextColor3=D.text2,ZIndex=21}); rnd(pillStat,7); brd(pillStat,D.border)

-- main window
local Win = mk("Frame", ROOT, {
    Size=UDim2.fromOffset(WIN_W,0),
    Position=UDim2.new(1,-(WIN_W+10), 0, 76),
    BackgroundColor3=D.bg1,
    ClipsDescendants=true, ZIndex=10, Visible=false,
})
rnd(Win,14); brd(Win,D.border,1)

-- animated top stripe
local stripe=mk("Frame",Win,{Size=UDim2.fromOffset(0,2),BackgroundColor3=D.accent,ZIndex=11,BorderSizePixel=0})
mk("UIGradient",stripe,{Color=ColorSequence.new{
    ColorSequenceKeypoint.new(0,D.accent),
    ColorSequenceKeypoint.new(0.4,Color3.fromRGB(167,139,250)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(59,130,246)),
}})

-- header
local Hdr=mk("Frame",Win,{Size=UDim2.new(1,0,0,46),BackgroundColor3=D.bg1,ZIndex=11})
rnd(Hdr,14)
mk("Frame",Hdr,{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,-14),BackgroundColor3=D.bg1,ZIndex=11})
mk("Frame",Hdr,{Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,-1),BackgroundColor3=D.border,ZIndex=11,BorderSizePixel=0})

local acDot=mk("Frame",Hdr,{Size=UDim2.fromOffset(6,6),Position=UDim2.fromOffset(14,20),BackgroundColor3=D.accent,ZIndex=12}); rnd(acDot,3)
mk("TextLabel",Hdr,{Size=UDim2.new(1,-80,0,20),Position=UDim2.fromOffset(28,13),
    BackgroundTransparency=1,Text="Visual Shaders",Font=Enum.Font.GothamBold,TextSize=13,
    TextColor3=D.text0,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=12})
mk("TextLabel",Hdr,{Size=UDim2.new(1,-80,0,13),Position=UDim2.fromOffset(28,30),
    BackgroundTransparency=1,Text="Post-processing overhaul",Font=Enum.Font.Gotham,TextSize=10,
    TextColor3=D.text2,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=12})

-- close btn
local closeBtn=mk("TextButton",Hdr,{Size=UDim2.fromOffset(16,16),Position=UDim2.new(1,-20,0.5,-8),
    BackgroundColor3=D.bg0,Text="",ZIndex=12,AutoButtonColor=false}); rnd(closeBtn,8); brd(closeBtn,D.border)
local xL1=mk("Frame",closeBtn,{Size=UDim2.fromOffset(9,1.5),Position=UDim2.fromOffset(3.5,7),Rotation=45,BackgroundColor3=D.text2,ZIndex=13,BorderSizePixel=0})
local xL2=mk("Frame",closeBtn,{Size=UDim2.fromOffset(9,1.5),Position=UDim2.fromOffset(3.5,7),Rotation=-45,BackgroundColor3=D.text2,ZIndex=13,BorderSizePixel=0})
closeBtn.MouseEnter:Connect(function()
    TweenSvc:Create(xL1,TweenInfo.new(0.12),{BackgroundColor3=D.red}):Play()
    TweenSvc:Create(xL2,TweenInfo.new(0.12),{BackgroundColor3=D.red}):Play()
end)
closeBtn.MouseLeave:Connect(function()
    TweenSvc:Create(xL1,TweenInfo.new(0.12),{BackgroundColor3=D.text2}):Play()
    TweenSvc:Create(xL2,TweenInfo.new(0.12),{BackgroundColor3=D.text2}):Play()
end)

-- section label
mk("TextLabel",Win,{Size=UDim2.new(1,-24,0,14),Position=UDim2.fromOffset(14,54),
    BackgroundTransparency=1,Text="SELECT PRESET",Font=Enum.Font.GothamBold,TextSize=9,
    TextColor3=D.text2,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=11,
    LetterSpacing=4})

-- preset cards (2 per row)
local CARD_W = (WIN_W - 28 - 6) / 2
local CARD_H = 54
local cardBtns = {}

for i, p in ipairs(PRESETS) do
    local col = (i-1) % 2
    local row = math.floor((i-1) / 2)
    local x = 14 + col * (CARD_W + 6)
    local y = 74 + row * (CARD_H + 6)

    local card = mk("TextButton", Win, {
        Size=UDim2.fromOffset(CARD_W, CARD_H),
        Position=UDim2.fromOffset(x, y),
        BackgroundColor3=D.bg2,
        Text="", ZIndex=11, AutoButtonColor=false,
    })
    rnd(card, 10)
    local cardBorder = mk("UIStroke",card,{Color=D.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})

    -- color left bar
    local bar = mk("Frame",card,{Size=UDim2.fromOffset(3,CARD_H-16),Position=UDim2.fromOffset(0,8),
        BackgroundColor3=p.dot,ZIndex=12}); rnd(bar,2)

    -- dot
    local dot=mk("Frame",card,{Size=UDim2.fromOffset(6,6),Position=UDim2.fromOffset(14,10),
        BackgroundColor3=p.dot,ZIndex=12}); rnd(dot,3)

    mk("TextLabel",card,{Size=UDim2.new(1,-20,0,16),Position=UDim2.fromOffset(14,8),
        BackgroundTransparency=1,Text=p.label,Font=Enum.Font.GothamBold,TextSize=12,
        TextColor3=D.text0,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=12})

    -- effects mini-tags
    local tags = {"Bloom","Color","DOF","Sun"}
    for j, tag in ipairs(tags) do
        local t=mk("TextLabel",card,{
            Size=UDim2.fromOffset(0,13),
            Position=UDim2.fromOffset(14+(j-1)*38, 30),
            BackgroundColor3=p.dot,BackgroundTransparency=0.82,
            Text="  "..tag.."  ",Font=Enum.Font.Gotham,TextSize=8,TextColor3=p.dot,
            ZIndex=12,AutomaticSize=Enum.AutomaticSize.X
        }); rnd(t,6)
    end

    -- active indicator (hidden by default)
    local activeBar=mk("Frame",card,{Size=UDim2.new(1,0,0,2),Position=UDim2.new(0,0,1,-2),
        BackgroundColor3=p.dot,ZIndex=13,BorderSizePixel=0,Visible=false})

    cardBtns[i] = {card=card, border=cardBorder, bar=activeBar, dot=dot, preset=p, dotColor=p.dot}

    card.MouseEnter:Connect(function()
        if currentPreset ~= p.id then
            TweenSvc:Create(card,TweenInfo.new(0.12),{BackgroundColor3=D.bg2h}):Play()
            TweenSvc:Create(cardBorder,TweenInfo.new(0.12),{Color=p.dot}):Play()
        end
    end)
    card.MouseLeave:Connect(function()
        if currentPreset ~= p.id then
            TweenSvc:Create(card,TweenInfo.new(0.12),{BackgroundColor3=D.bg2}):Play()
            TweenSvc:Create(cardBorder,TweenInfo.new(0.12),{Color=D.border}):Play()
        end
    end)
    card.MouseButton1Click:Connect(function()
        -- deselect all
        for _,cb in pairs(cardBtns) do
            TweenSvc:Create(cb.card,TweenInfo.new(0.15),{BackgroundColor3=D.bg2}):Play()
            TweenSvc:Create(cb.border,TweenInfo.new(0.15),{Color=D.border}):Play()
            cb.bar.Visible=false
        end
        -- select this
        TweenSvc:Create(card,TweenInfo.new(0.15),{BackgroundColor3=D.bg2h}):Play()
        TweenSvc:Create(cardBorder,TweenInfo.new(0.15),{Color=p.dot}):Play()
        activeBar.Visible=true
        currentPreset = p.id

        -- apply if shaders on
        if shadersOn then
            applyPreset(p)
            TweenSvc:Create(pillDot,TweenInfo.new(0.3),{BackgroundColor3=p.dot}):Play()
            TweenSvc:Create(acDot,TweenInfo.new(0.3),{BackgroundColor3=p.dot}):Play()
        end
    end)
end

-- divider
local divY = 74 + (math.ceil(#PRESETS/2)) * (CARD_H + 6) + 2
mk("Frame",Win,{Size=UDim2.new(1,-28,0,1),Position=UDim2.fromOffset(14,divY),
    BackgroundColor3=D.border,ZIndex=11,BorderSizePixel=0})

-- toggle row
local togY = divY + 10
mk("TextLabel",Win,{Size=UDim2.new(1,-120,0,36),Position=UDim2.fromOffset(14,togY),
    BackgroundTransparency=1,Text="Shaders",Font=Enum.Font.GothamBold,TextSize=13,
    TextColor3=D.text0,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=11})
mk("TextLabel",Win,{Size=UDim2.new(1,-120,0,36),Position=UDim2.fromOffset(14,togY+16),
    BackgroundTransparency=1,Text="Apply visual overhaul",Font=Enum.Font.Gotham,TextSize=10,
    TextColor3=D.text2,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=11})

local togBg=mk("Frame",Win,{Size=UDim2.fromOffset(44,24),Position=UDim2.new(1,-58,0,togY+6),
    BackgroundColor3=D.bg0,ZIndex=11}); rnd(togBg,12); brd(togBg,D.border)
local togKnob=mk("Frame",togBg,{Size=UDim2.fromOffset(18,18),Position=UDim2.fromOffset(3,3),
    BackgroundColor3=D.text2,ZIndex=12}); rnd(togKnob,9)
local togBtn=mk("TextButton",togBg,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,
    Text="",ZIndex=13,AutoButtonColor=false})

local function setToggle(on, preset)
    shadersOn = on
    if on then
        TweenSvc:Create(togBg,TweenInfo.new(0.25),{BackgroundColor3=preset and preset.dot or D.accent}):Play()
        TweenSvc:Create(togKnob,TweenInfo.new(0.25,Enum.EasingStyle.Back),{Position=UDim2.fromOffset(23,3),BackgroundColor3=D.white}):Play()
        pillStat.Text="ON"; pillStat.TextColor3=preset and preset.dot or D.accent
        TweenSvc:Create(pillStat,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(8,16,8)}):Play()
        TweenSvc:Create(pillDot,TweenInfo.new(0.3),{BackgroundColor3=preset and preset.dot or D.accent}):Play()
    else
        TweenSvc:Create(togBg,TweenInfo.new(0.25),{BackgroundColor3=D.bg0}):Play()
        TweenSvc:Create(togKnob,TweenInfo.new(0.25,Enum.EasingStyle.Back),{Position=UDim2.fromOffset(3,3),BackgroundColor3=D.text2}):Play()
        pillStat.Text="OFF"; pillStat.TextColor3=D.text2
        TweenSvc:Create(pillStat,TweenInfo.new(0.2),{BackgroundColor3=D.bg0}):Play()
        TweenSvc:Create(pillDot,TweenInfo.new(0.3),{BackgroundColor3=D.text2}):Play()
    end
end

togBtn.MouseButton1Click:Connect(function()
    local selPreset = nil
    if currentPreset then
        for _,p in pairs(PRESETS) do if p.id==currentPreset then selPreset=p; break end end
    end
    if not shadersOn then
        if not selPreset then
            -- auto-select cinematic if nothing chosen
            selPreset = PRESETS[1]
            currentPreset = selPreset.id
            TweenSvc:Create(cardBtns[1].card,TweenInfo.new(0.15),{BackgroundColor3=D.bg2h}):Play()
            TweenSvc:Create(cardBtns[1].border,TweenInfo.new(0.15),{Color=selPreset.dot}):Play()
            cardBtns[1].bar.Visible=true
        end
        applyPreset(selPreset)
        setToggle(true, selPreset)
    else
        restoreAll()
        setToggle(false, nil)
    end
end)

-- dynamic time-of-day checkbox
local dynY = togY + 48
mk("Frame",Win,{Size=UDim2.new(1,-28,0,1),Position=UDim2.fromOffset(14,dynY-6),
    BackgroundColor3=D.border,ZIndex=11,BorderSizePixel=0})
mk("TextLabel",Win,{Size=UDim2.new(1,-120,0,30),Position=UDim2.fromOffset(14,dynY+2),
    BackgroundTransparency=1,Text="Dynamic time-of-day",Font=Enum.Font.GothamBold,TextSize=11,
    TextColor3=D.text1,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=11})
mk("TextLabel",Win,{Size=UDim2.new(1,-120,0,30),Position=UDim2.fromOffset(14,dynY+16),
    BackgroundTransparency=1,Text="Sunrise to sunset cycle",Font=Enum.Font.Gotham,TextSize=10,
    TextColor3=D.text2,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=11})

local dynOn = false
local dynBg=mk("Frame",Win,{Size=UDim2.fromOffset(44,24),Position=UDim2.new(1,-58,0,dynY+6),
    BackgroundColor3=D.bg0,ZIndex=11}); rnd(dynBg,12); brd(dynBg,D.border)
local dynKnob=mk("Frame",dynBg,{Size=UDim2.fromOffset(18,18),Position=UDim2.fromOffset(3,3),
    BackgroundColor3=D.text2,ZIndex=12}); rnd(dynKnob,9)
local dynBtn=mk("TextButton",dynBg,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,
    Text="",ZIndex=13,AutoButtonColor=false})

local dynConn
dynBtn.MouseButton1Click:Connect(function()
    dynOn = not dynOn
    if dynOn then
        TweenSvc:Create(dynBg,TweenInfo.new(0.25),{BackgroundColor3=D.accentL}):Play()
        TweenSvc:Create(dynKnob,TweenInfo.new(0.25,Enum.EasingStyle.Back),{Position=UDim2.fromOffset(23,3),BackgroundColor3=D.white}):Play()
        -- slowly advance clock
        dynConn = RunSvc.Heartbeat:Connect(function(dt)
            Lighting.ClockTime = (Lighting.ClockTime + dt * 0.08) % 24
        end)
    else
        TweenSvc:Create(dynBg,TweenInfo.new(0.25),{BackgroundColor3=D.bg0}):Play()
        TweenSvc:Create(dynKnob,TweenInfo.new(0.25,Enum.EasingStyle.Back),{Position=UDim2.fromOffset(3,3),BackgroundColor3=D.text2}):Play()
        if dynConn then dynConn:Disconnect(); dynConn=nil end
    end
end)

-- compute total height
local TOTAL_H = dynY + 56
mk("Frame",Win,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,TOTAL_H-32),
    BackgroundColor3=D.border,ZIndex=11,BorderSizePixel=0})
mk("TextLabel",Win,{Size=UDim2.new(1,0,0,22),Position=UDim2.fromOffset(0,TOTAL_H-28),
    BackgroundTransparency=1,Text="RShift to hide panel",Font=Enum.Font.Gotham,TextSize=10,
    TextColor3=D.text2,ZIndex=11})

-- ═══════════════════════════════════════════════
--  OPEN / CLOSE PANEL
-- ═══════════════════════════════════════════════
local panelOpen = false

local function openPanel()
    panelOpen = true
    Win.Visible = true
    TweenSvc:Create(Win,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),
        {Size=UDim2.fromOffset(WIN_W,TOTAL_H)}):Play()
    TweenSvc:Create(stripe,TweenInfo.new(0.6),{Size=UDim2.new(1,0,0,2)}):Play()
end

local function closePanel()
    panelOpen = false
    TweenSvc:Create(Win,TweenInfo.new(0.28,Enum.EasingStyle.Back,Enum.EasingDirection.In),
        {Size=UDim2.fromOffset(WIN_W,0)}):Play()
    task.delay(0.3, function() Win.Visible=false end)
end

Pill.MouseButton1Click:Connect(function()
    if panelOpen then closePanel() else openPanel() end
end)
closeBtn.MouseButton1Click:Connect(closePanel)

UIS.InputBegan:Connect(function(inp,gpe)
    if gpe then return end
    if inp.KeyCode==Enum.KeyCode.RightShift then
        if panelOpen then closePanel() else openPanel() end
    end
end)

-- drag panel
local drag,ds,sp0
Hdr.InputBegan:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.MouseButton1 then
        drag=true; ds=inp.Position; sp0=Win.Position end
end)
UIS.InputChanged:Connect(function(inp)
    if drag and inp.UserInputType==Enum.UserInputType.MouseMovement then
        local d=inp.Position-ds
        Win.Position=UDim2.new(sp0.X.Scale,sp0.X.Offset+d.X,sp0.Y.Scale,sp0.Y.Offset+d.Y)
    end
end)
UIS.InputEnded:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end
end)

-- glow pulse on pill when active
task.spawn(function()
    while ROOT and ROOT.Parent do
        if shadersOn then
            TweenSvc:Create(Pill,TweenInfo.new(1.4),{BackgroundColor3=D.bg2}):Play()
            task.wait(1.4)
            TweenSvc:Create(Pill,TweenInfo.new(1.4),{BackgroundColor3=D.bg1}):Play()
        end
        task.wait(1.4)
    end
end)

print("VeloxShaders loaded. Click the SHADERS pill or press RShift.")
