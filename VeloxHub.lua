-- ================================================================
--  VeloxHub v1.0.0  |  Premium Roblox Script Hub
--  github.com/YOUR_USERNAME/VeloxHub
-- ================================================================

-- [ Services ] -------------------------------------------------------
local Players         = game:GetService("Players")
local TweenService    = game:GetService("TweenService")
local HttpService     = game:GetService("HttpService")
local UserInputService= game:GetService("UserInputService")
local RunService      = game:GetService("RunService")
local CoreGui         = game:GetService("CoreGui")

local LP    = Players.LocalPlayer
local Mouse = LP:GetMouse()

-- [ Config ] ---------------------------------------------------------
local Config = {
    Hub = {
        Name       = "VeloxHub",
        Version    = "1.0.0",
        Discord    = "",
        GameCount  = "200+",
    },

    Keys = {
        Enabled       = true,           -- set false to disable key system entirely
        SaveFile      = "VeloxHub_Key.txt",
        RemoteKeyURL  = "https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/keys.txt",
        WorkInkURL    = "https://work.ink/2sLw/veloxhub-key",
        LinkvertiseURL= "",  -- unused
    },

    Theme = {
        BG          = Color3.fromRGB(11, 11, 16),
        Surface     = Color3.fromRGB(18, 18, 26),
        SurfaceAlt  = Color3.fromRGB(24, 24, 34),
        SurfaceHov  = Color3.fromRGB(30, 30, 44),
        Accent      = Color3.fromRGB(110, 55, 245),
        AccentHov   = Color3.fromRGB(135, 80, 255),
        AccentDim   = Color3.fromRGB(70, 35, 160),
        Blue        = Color3.fromRGB(50, 120, 255),
        Text        = Color3.fromRGB(235, 235, 252),
        SubText     = Color3.fromRGB(138, 138, 165),
        Muted       = Color3.fromRGB(65, 65, 88),
        Success     = Color3.fromRGB(38, 190, 90),
        Error       = Color3.fromRGB(220, 55, 55),
        Warning     = Color3.fromRGB(240, 170, 28),
        Border      = Color3.fromRGB(32, 32, 48),
        White       = Color3.fromRGB(255, 255, 255),
        Black       = Color3.fromRGB(0, 0, 0),
    },
}

-- [ State ] ----------------------------------------------------------
local State = {
    KeyValidated = false,
    FreeMode     = false,
    CurrentGame  = nil,
    CurrentTab   = "Scripts",
    Dragging     = false,
    DragStart    = nil,
    StartPos     = nil,
    SearchQuery  = "",
}

-- [ Utilities ] -------------------------------------------------------
local T = Config.Theme

local function Tween(obj, props, t, style, dir)
    TweenService:Create(
        obj,
        TweenInfo.new(t or 0.25, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    ):Play()
end

local function TweenSpring(obj, props, t)
    TweenService:Create(
        obj,
        TweenInfo.new(t or 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        props
    ):Play()
end

local function New(class, props, children)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            pcall(function() obj[k] = v end)
        end
    end
    for _, child in ipairs(children or {}) do
        if child then child.Parent = obj end
    end
    if props and props.Parent then obj.Parent = props.Parent end
    return obj
end

local function Corner(r, parent)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = parent
    return c
end

local function Stroke(thickness, color, parent)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 1
    s.Color = color or T.Border
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function Padding(all, parent)
    local p = Instance.new("UIPadding")
    local u = UDim.new(0, all or 8)
    p.PaddingLeft = u; p.PaddingRight = u
    p.PaddingTop = u;  p.PaddingBottom = u
    p.Parent = parent
    return p
end

local function ListLayout(dir, align, spacing, parent)
    local l = Instance.new("UIListLayout")
    l.FillDirection = dir or Enum.FillDirection.Vertical
    l.HorizontalAlignment = align or Enum.HorizontalAlignment.Left
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Padding = UDim.new(0, spacing or 4)
    l.Parent = parent
    return l
end

local function Gradient(parent, rotation, c0, c1)
    local g = Instance.new("UIGradient")
    g.Rotation = rotation or 90
    g.Color = ColorSequence.new(c0, c1)
    g.Parent = parent
    return g
end

local function Shadow(parent, offset)
    local s = New("ImageLabel", {
        Name = "Shadow", BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.new(0,0,0), ImageTransparency = 0.55,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        Size = UDim2.new(1, offset or 28, 1, offset or 28),
        Position = UDim2.new(0, -(offset or 28)/2, 0, -(offset or 28)/2),
        ZIndex = (parent.ZIndex or 1) - 1,
        Parent = parent,
    })
    return s
end

local function Hover(btn, norm, hov)
    btn.MouseEnter:Connect(function() Tween(btn, {BackgroundColor3 = hov}, 0.18) end)
    btn.MouseLeave:Connect(function() Tween(btn, {BackgroundColor3 = norm}, 0.18) end)
end

local function Ripple(btn)
    btn.MouseButton1Click:Connect(function()
        local r = New("Frame", {
            BackgroundColor3 = T.White, BackgroundTransparency = 0.82,
            Size = UDim2.new(0,0,0,0),
            AnchorPoint = Vector2.new(0.5,0.5),
            Position = UDim2.new(0.5,0,0.5,0),
            ZIndex = btn.ZIndex + 5, Parent = btn,
        })
        Corner(999, r)
        local sz = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 2.2
        Tween(r, {Size = UDim2.new(0,sz,0,sz), BackgroundTransparency = 1}, 0.45, Enum.EasingStyle.Quad)
        task.delay(0.5, function() r:Destroy() end)
    end)
end

local function MakeButton(parent, text, accent, layoutOrder)
    local btn = New("TextButton", {
        BackgroundColor3 = accent or T.SurfaceAlt,
        Size = UDim2.new(1,0,0,38),
        Font = Enum.Font.GothamBold,
        Text = text, TextColor3 = T.Text,
        TextSize = 13, AutoButtonColor = false,
        LayoutOrder = layoutOrder or 0,
        Parent = parent,
    })
    Corner(8, btn)
    Ripple(btn)
    if not accent then
        Hover(btn, T.SurfaceAlt, T.SurfaceHov)
        Stroke(1, T.Border, btn)
    else
        Hover(btn, accent, T.AccentHov)
    end
    return btn
end

local function MakeIconButton(parent, icon, layoutOrder)
    local btn = New("TextButton", {
        BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 1,
        Size = UDim2.new(1,0,0,42),
        Font = Enum.Font.GothamBold,
        Text = icon, TextColor3 = T.SubText,
        TextSize = 18, AutoButtonColor = false,
        LayoutOrder = layoutOrder or 0,
        Parent = parent,
    })
    btn.MouseEnter:Connect(function() Tween(btn, {TextColor3 = T.Text}, 0.18) end)
    btn.MouseLeave:Connect(function() Tween(btn, {TextColor3 = T.SubText}, 0.18) end)
    return btn
end

local function OpenURL(url)
    if setclipboard then
        setclipboard(url)
    end
    if syn and syn.open_link then
        syn.open_link(url)
    else
        -- fallback: notify
    end
end

-- [ Key Manager ] ----------------------------------------------------
local KeyManager = {}

function KeyManager.SaveKey(key)
    pcall(function()
        if writefile then writefile(Config.Keys.SaveFile, key) end
    end)
end

function KeyManager.LoadSaved()
    local ok, key = pcall(function()
        if readfile and isfile and isfile(Config.Keys.SaveFile) then
            return readfile(Config.Keys.SaveFile)
        end
        return nil
    end)
    return ok and key or nil
end

function KeyManager.FetchValid()
    local ok, body = pcall(function()
        return game:HttpGet(Config.Keys.RemoteKeyURL)
    end)
    if ok and body then
        local keys = {}
        for line in body:gmatch("[^\r\n]+") do
            if #line > 0 then keys[line:match("^%s*(.-)%s*$")] = true end
        end
        return keys
    end
    return {}
end

function KeyManager.Validate(key)
    if not key or key == "" then return false end
    local valid = KeyManager.FetchValid()
    return valid[key] == true
end

-- [ Games Database ] -------------------------------------------------
-- Structure:  { Name, Icon, Category, PlaceId, Scripts[] }
-- Scripts[]:  { Name, Desc, Free (bool), Execute (function) }
local Games = {
    -- ── TOP PLAYED (from analytics) ───────────────────────────────
    {
        Name = "99 Nights in the Forest", Icon = "🌲", Category = "Horror", PlaceId = "1265099999114328",
        Scripts = {
            { Name = "Infinite Stamina", Desc = "Never run out of stamina",    Free = true,  Execute = function() print("[VeloxHub] 99Nights Stamina") end },
            { Name = "Speed Hack",       Desc = "Move faster than monsters",   Free = true,  Execute = function() print("[VeloxHub] 99Nights Speed") end },
            { Name = "No-Clip",          Desc = "Walk through walls & trees",  Free = false, Execute = function() print("[VeloxHub] 99Nights NoClip") end },
            { Name = "God Mode",         Desc = "Become invincible",           Free = false, Execute = function() print("[VeloxHub] 99Nights God") end },
            { Name = "Item ESP",         Desc = "See all hidden items",        Free = true,  Execute = function() print("[VeloxHub] 99Nights ESP") end },
        }
    },
    {
        Name = "Murder Mystery 2", Icon = "🔪", Category = "Horror", PlaceId = "142823291",
        Scripts = {
            { Name = "Role ESP",        Desc = "See murderer & sheriff role",  Free = true,  Execute = function() print("[VeloxHub] MM2 Role ESP") end },
            { Name = "Gun ESP",         Desc = "Show dropped gun location",    Free = true,  Execute = function() print("[VeloxHub] MM2 Gun ESP") end },
            { Name = "Value ESP",       Desc = "Show all knife/gun values",    Free = false, Execute = function() print("[VeloxHub] MM2 Value ESP") end },
            { Name = "Kill Aura",       Desc = "Auto-kill nearby players",     Free = false, Execute = function() print("[VeloxHub] MM2 Kill Aura") end },
            { Name = "Fast Walk",       Desc = "Increased movement speed",     Free = true,  Execute = function() print("[VeloxHub] MM2 Speed") end },
        }
    },
    {
        Name = "Throw Food For Animals", Icon = "🍎", Category = "Simulator", PlaceId = "120219252362013",
        Scripts = {
            { Name = "Auto Throw",      Desc = "Automatically throw food",     Free = true,  Execute = function() print("[VeloxHub] TFFA AutoThrow") end },
            { Name = "Inf Food",        Desc = "Unlimited food supply",        Free = false, Execute = function() print("[VeloxHub] TFFA InfFood") end },
            { Name = "Auto Collect",    Desc = "Auto collect coins & gems",    Free = true,  Execute = function() print("[VeloxHub] TFFA AutoCollect") end },
            { Name = "Speed Farm",      Desc = "Max throw speed for fast farm",Free = false, Execute = function() print("[VeloxHub] TFFA SpeedFarm") end },
        }
    },
    {
        Name = "Throw Food For Spooky Animals", Icon = "🎃", Category = "Simulator", PlaceId = "84622560457958",
        Scripts = {
            { Name = "Auto Throw",      Desc = "Automatically throw food",     Free = true,  Execute = function() print("[VeloxHub] TFFSA AutoThrow") end },
            { Name = "Inf Food",        Desc = "Unlimited food supply",        Free = false, Execute = function() print("[VeloxHub] TFFSA InfFood") end },
            { Name = "Auto Collect",    Desc = "Auto collect seasonal rewards", Free = true,  Execute = function() print("[VeloxHub] TFFSA Collect") end },
            { Name = "Speed Farm",      Desc = "Rapid farm all spooky animals",Free = false, Execute = function() print("[VeloxHub] TFFSA Speed") end },
        }
    },
    {
        Name = "Blox Fruits", Icon = "⚔️", Category = "Adventure", PlaceId = "2753915549",
        Scripts = {
            { Name = "Auto Farm",       Desc = "Auto level & fruit farm",      Free = true,  Execute = function() print("[VeloxHub] BF AutoFarm") end },
            { Name = "Fruit Sniper",    Desc = "Snipe & collect devil fruits",  Free = false, Execute = function() print("[VeloxHub] BF FruitSniper") end },
            { Name = "Auto Raid",       Desc = "Complete raids automatically", Free = false, Execute = function() print("[VeloxHub] BF AutoRaid") end },
            { Name = "Chest ESP",       Desc = "See all chest locations",      Free = true,  Execute = function() print("[VeloxHub] BF ChestESP") end },
            { Name = "Teleport Hub",    Desc = "TP to any island instantly",   Free = false, Execute = function() print("[VeloxHub] BF TpHub") end },
            { Name = "Auto Boss",       Desc = "Auto kill and loot bosses",    Free = false, Execute = function() print("[VeloxHub] BF AutoBoss") end },
        }
    },
    {
        Name = "RoCitizens", Icon = "🏘️", Category = "Roleplay", PlaceId = "137877687",
        Scripts = {
            { Name = "Inf Money",       Desc = "Unlimited in-game money",      Free = false, Execute = function() print("[VeloxHub] RC InfMoney") end },
            { Name = "Fly",             Desc = "Fly around the city",          Free = true,  Execute = function() print("[VeloxHub] RC Fly") end },
            { Name = "Speed",           Desc = "Increased walk speed",         Free = true,  Execute = function() print("[VeloxHub] RC Speed") end },
            { Name = "Job Skip",        Desc = "Instant job completion",       Free = false, Execute = function() print("[VeloxHub] RC JobSkip") end },
        }
    },
    {
        Name = "War Machines", Icon = "🤖", Category = "Combat", PlaceId = "12828227139",
        Scripts = {
            { Name = "Aimbot",          Desc = "Silent aimbot on enemies",     Free = false, Execute = function() print("[VeloxHub] WM Aimbot") end },
            { Name = "No Recoil",       Desc = "Remove all weapon recoil",     Free = true,  Execute = function() print("[VeloxHub] WM NoRecoil") end },
            { Name = "Speed Hack",      Desc = "Move at increased speed",      Free = true,  Execute = function() print("[VeloxHub] WM Speed") end },
            { Name = "Inf Ammo",        Desc = "Never run out of ammo",        Free = false, Execute = function() print("[VeloxHub] WM InfAmmo") end },
            { Name = "Wall Check",      Desc = "See enemies through walls",    Free = false, Execute = function() print("[VeloxHub] WM WallESP") end },
        }
    },
    {
        Name = "Brookhaven RP", Icon = "🏙️", Category = "Roleplay", PlaceId = "4924922222",
        Scripts = {
            { Name = "Fly Hack",        Desc = "Fly anywhere on the map",      Free = true,  Execute = function() print("[VeloxHub] BH Fly") end },
            { Name = "Speed",           Desc = "Walkspeed modifier",           Free = true,  Execute = function() print("[VeloxHub] BH Speed") end },
            { Name = "Noclip",          Desc = "Walk through any building",    Free = false, Execute = function() print("[VeloxHub] BH Noclip") end },
            { Name = "Inf Items",       Desc = "Unlimited item usage",         Free = false, Execute = function() print("[VeloxHub] BH Items") end },
        }
    },
    -- ── ADDITIONAL POPULAR GAMES ──────────────────────────────────
    {
        Name = "Pet Simulator X", Icon = "🐾", Category = "Simulator",
        Scripts = {
            { Name = "Auto Farm",       Desc = "Farm coins & diamonds",        Free = true,  Execute = function() print("[VeloxHub] PSX AutoFarm") end },
            { Name = "Auto Hatch",      Desc = "Auto hatch all eggs",          Free = false, Execute = function() print("[VeloxHub] PSX AutoHatch") end },
            { Name = "Pet ESP",         Desc = "Show all rare pets on map",    Free = true,  Execute = function() print("[VeloxHub] PSX PetESP") end },
        }
    },
    {
        Name = "Da Hood", Icon = "🔫", Category = "Combat",
        Scripts = {
            { Name = "Aimbot",          Desc = "Silent aimbot",                Free = false, Execute = function() print("[VeloxHub] DH Aimbot") end },
            { Name = "Speed Hack",      Desc = "Walk speed modifier",          Free = true,  Execute = function() print("[VeloxHub] DH Speed") end },
            { Name = "Infinite Cash",   Desc = "Dupe cash exploit",            Free = false, Execute = function() print("[VeloxHub] DH Cash") end },
        }
    },
    {
        Name = "Arsenal", Icon = "💣", Category = "FPS",
        Scripts = {
            { Name = "Aimbot",          Desc = "Silent head aimbot",           Free = false, Execute = function() print("[VeloxHub] AR Aimbot") end },
            { Name = "Wall Check",      Desc = "Remove wall obstruction",      Free = false, Execute = function() print("[VeloxHub] AR WallCheck") end },
            { Name = "Bunny Hop",       Desc = "Auto bunny hop",               Free = true,  Execute = function() print("[VeloxHub] AR BHop") end },
        }
    },
    {
        Name = "Adopt Me!", Icon = "🐶", Category = "Roleplay",
        Scripts = {
            { Name = "Pet Dupe",        Desc = "Duplicate pet exploit",        Free = false, Execute = function() print("[VeloxHub] AM PetDupe") end },
            { Name = "Auto Farm",       Desc = "Auto mini-game farm",          Free = true,  Execute = function() print("[VeloxHub] AM AutoFarm") end },
        }
    },
    {
        Name = "Tower of Hell", Icon = "🗼", Category = "Obby",
        Scripts = {
            { Name = "Auto Complete",   Desc = "Beat tower instantly",         Free = false, Execute = function() print("[VeloxHub] ToH AutoComplete") end },
            { Name = "No-Clip",         Desc = "Walk through walls",           Free = true,  Execute = function() print("[VeloxHub] ToH NoClip") end },
            { Name = "Jump Power",      Desc = "Infinite jump height",         Free = true,  Execute = function() print("[VeloxHub] ToH Jump") end },
        }
    },
    {
        Name = "Jailbreak", Icon = "🚔", Category = "Adventure",
        Scripts = {
            { Name = "Auto Rob",        Desc = "Auto rob all locations",       Free = false, Execute = function() print("[VeloxHub] JB AutoRob") end },
            { Name = "Car Fly",         Desc = "Make any vehicle fly",         Free = true,  Execute = function() print("[VeloxHub] JB CarFly") end },
            { Name = "Infinite Cash",   Desc = "Max cash exploit",             Free = false, Execute = function() print("[VeloxHub] JB Cash") end },
        }
    },
    {
        Name = "Anime Defenders", Icon = "⭐", Category = "Tower Defense",
        Scripts = {
            { Name = "Auto Farm",       Desc = "Auto wave completion",         Free = true,  Execute = function() print("[VeloxHub] AD AutoFarm") end },
            { Name = "Unit Dupe",       Desc = "Duplicate units exploit",      Free = false, Execute = function() print("[VeloxHub] AD UnitDupe") end },
        }
    },
    {
        Name = "RoChess", Icon = "♟️", Category = "Chess", PlaceId = "130878180532794",
        Scripts = {
            { Name = "Best Move Arrow", Desc = "AI suggests best move with arrow overlay", Free = true,
              Execute = function()
                loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()
              end },
        }
    },
    {
        Name = "Chess Duels", Icon = "♟️", Category = "Chess", PlaceId = "89083628291452",
        Scripts = {
            { Name = "Best Move Arrow", Desc = "AI suggests best move with arrow overlay", Free = true,
              Execute = function()
                loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()
              end },
        }
    },
    {
        Name = "Play Chess!", Icon = "♟️", Category = "Chess", PlaceId = "93365009198479",
        Scripts = {
            { Name = "Best Move Arrow", Desc = "AI suggests best move with arrow overlay", Free = true,
              Execute = function()
                loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()
              end },
        }
    },
}

-- [ UI ] -------------------------------------------------------------
local function BuildUI()
    if CoreGui:FindFirstChild("VeloxHub") then CoreGui:FindFirstChild("VeloxHub"):Destroy() end
    if LP.PlayerGui:FindFirstChild("VeloxHub") then LP.PlayerGui:FindFirstChild("VeloxHub"):Destroy() end

    local GUI_PARENT
    local ok = pcall(function()
        if syn and syn.protect_gui then
            GUI_PARENT = CoreGui
        else
            GUI_PARENT = LP.PlayerGui
        end
    end)
    if not ok then GUI_PARENT = LP.PlayerGui end

    local SG = New("ScreenGui", {
        Name = "VeloxHub", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = GUI_PARENT,
    })
    if syn and syn.protect_gui then pcall(syn.protect_gui, SG) end

    -- ==============================================================
    --  LOADING SCREEN
    -- ==============================================================
    local LoadFrame = New("Frame", {
        Size = UDim2.new(1,0,1,0), BackgroundColor3 = T.BG,
        BackgroundTransparency = 0, ZIndex = 100, Parent = SG,
    })

    -- Background gradient
    Gradient(LoadFrame, 135, T.BG, Color3.fromRGB(18, 10, 35))

    -- Center container
    local LoadCenter = New("Frame", {
        Size = UDim2.new(0,320,0,180),
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.new(0.5,0,0.5,0),
        BackgroundTransparency = 1, ZIndex = 101, Parent = LoadFrame,
    })

    -- Logo glow
    local LogoGlow = New("Frame", {
        Size = UDim2.new(0,120,0,120),
        AnchorPoint = Vector2.new(0.5,0),
        Position = UDim2.new(0.5,0,0,-10),
        BackgroundColor3 = T.Accent, BackgroundTransparency = 0.7,
        ZIndex = 101, Parent = LoadCenter,
    })
    Corner(60, LogoGlow)

    -- Logo text (use emoji as icon placeholder)
    local LogoText = New("TextLabel", {
        Size = UDim2.new(0,100,0,100),
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.new(0.5,0,0.5,0),
        BackgroundTransparency = 1, ZIndex = 102,
        Text = "⚡", TextColor3 = T.White,
        Font = Enum.Font.GothamBold, TextSize = 48,
        Parent = LogoGlow,
    })

    local HubTitle = New("TextLabel", {
        Size = UDim2.new(1,0,0,30),
        Position = UDim2.new(0,0,0,118),
        BackgroundTransparency = 1, ZIndex = 101,
        Text = "VeloxHub", TextColor3 = T.Text,
        Font = Enum.Font.GothamBold, TextSize = 26,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = LoadCenter,
    })

    local HubSub = New("TextLabel", {
        Size = UDim2.new(1,0,0,20),
        Position = UDim2.new(0,0,0,150),
        BackgroundTransparency = 1, ZIndex = 101,
        Text = "Premium Script Hub  •  "..Config.Hub.GameCount.." Games",
        TextColor3 = T.SubText, Font = Enum.Font.Gotham, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = LoadCenter,
    })

    -- Progress bar track
    local BarTrack = New("Frame", {
        Size = UDim2.new(0,280,0,4),
        AnchorPoint = Vector2.new(0.5,0),
        Position = UDim2.new(0.5,0,1,20),
        BackgroundColor3 = T.Surface, ZIndex = 101, Parent = LoadCenter,
    })
    Corner(4, BarTrack)

    local BarFill = New("Frame", {
        Size = UDim2.new(0,0,1,0), BackgroundColor3 = T.Accent,
        ZIndex = 102, Parent = BarTrack,
    })
    Corner(4, BarFill)
    Gradient(BarFill, 0, T.Accent, T.Blue)

    -- Loading label
    local LoadLabel = New("TextLabel", {
        Size = UDim2.new(0,280,0,20),
        AnchorPoint = Vector2.new(0.5,0),
        Position = UDim2.new(0.5,0,1,32),
        BackgroundTransparency = 1, ZIndex = 101,
        Text = "Initializing...", TextColor3 = T.SubText,
        Font = Enum.Font.Gotham, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = LoadCenter,
    })

    -- Animate loading
    local steps = {
        {0.15, "Loading modules..."},
        {0.35, "Fetching game data..."},
        {0.55, "Validating key..."},
        {0.75, "Building interface..."},
        {1.0,  "Ready!"},
    }

    local function AnimateLoad(callback)
        for _, step in ipairs(steps) do
            task.wait(0.4)
            Tween(BarFill, {Size = UDim2.new(step[1],0,1,0)}, 0.35)
            LoadLabel.Text = step[2]
        end
        task.wait(0.3)
        callback()
    end

    -- Logo pulse animation
    task.spawn(function()
        while LoadFrame.Parent do
            Tween(LogoGlow, {BackgroundTransparency = 0.5}, 0.8)
            task.wait(0.8)
            Tween(LogoGlow, {BackgroundTransparency = 0.75}, 0.8)
            task.wait(0.8)
        end
    end)

    -- ==============================================================
    --  KEY SCREEN
    -- ==============================================================
    local function ShowKeyScreen()
        -- Fade loading
        Tween(LoadFrame, {BackgroundTransparency = 1}, 0.5)
        task.wait(0.5)
        LoadFrame:Destroy()

        local KeyFrame = New("Frame", {
            Size = UDim2.new(1,0,1,0), BackgroundColor3 = T.BG,
            ZIndex = 90, Parent = SG,
        })
        Gradient(KeyFrame, 135, T.BG, Color3.fromRGB(18, 10, 35))

        local KeyBox = New("Frame", {
            Size = UDim2.new(0,420,0,380),
            AnchorPoint = Vector2.new(0.5,0.5),
            Position = UDim2.new(0.5,0,0.4,0),
            BackgroundColor3 = T.Surface,
            BackgroundTransparency = 0.05,
            ZIndex = 91, Parent = KeyFrame,
        })
        Corner(16, KeyBox)
        Stroke(1, T.Border, KeyBox)
        Shadow(KeyBox, 40)

        -- Scale in animation
        KeyBox.Size = UDim2.new(0,320,0,300)
        KeyBox.BackgroundTransparency = 1
        TweenSpring(KeyBox, {Size = UDim2.new(0,420,0,380)}, 0.5)
        Tween(KeyBox, {BackgroundTransparency = 0.05}, 0.4)

        -- Header
        local KeyHeader = New("Frame", {
            Size = UDim2.new(1,0,0,80),
            BackgroundColor3 = T.Accent, BackgroundTransparency = 0.1,
            ZIndex = 92, Parent = KeyBox,
        })
        Corner(16, KeyHeader)
        -- Clip bottom corners of header
        New("Frame", {
            Size = UDim2.new(1,0,0.5,0), Position = UDim2.new(0,0,0.5,0),
            BackgroundColor3 = T.Accent, BackgroundTransparency = 0.1,
            ZIndex = 92, Parent = KeyHeader,
        })
        Gradient(KeyHeader, 90, T.Accent, T.AccentDim)

        New("TextLabel", {
            Size = UDim2.new(1,0,1,0),
            BackgroundTransparency = 1, ZIndex = 93,
            Text = "⚡  VeloxHub  —  Key Required",
            TextColor3 = T.White, Font = Enum.Font.GothamBold,
            TextSize = 16, Parent = KeyHeader,
        })

        -- Body
        local KeyBody = New("Frame", {
            Size = UDim2.new(1,-40,0,290),
            Position = UDim2.new(0,20,0,90),
            BackgroundTransparency = 1, ZIndex = 92, Parent = KeyBox,
        })

        -- Key Input
        local InputBG = New("Frame", {
            Size = UDim2.new(1,0,0,46), Position = UDim2.new(0,0,0,0),
            BackgroundColor3 = T.SurfaceAlt, ZIndex = 93, Parent = KeyBody,
        })
        Corner(10, InputBG)
        Stroke(1, T.Border, InputBG)

        local KeyInput = New("TextBox", {
            Size = UDim2.new(1,-20,1,0), Position = UDim2.new(0,10,0,0),
            BackgroundTransparency = 1, ZIndex = 94,
            PlaceholderText = "VELOXHUB-XXXX-XXXX-XXXX",
            PlaceholderColor3 = T.Muted,
            Text = "", TextColor3 = T.Text,
            Font = Enum.Font.GothamBold, TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Center,
            ClearTextOnFocus = false,
            Parent = InputBG,
        })

        -- Status label
        local StatusLabel = New("TextLabel", {
            Size = UDim2.new(1,0,0,18), Position = UDim2.new(0,0,0,52),
            BackgroundTransparency = 1, ZIndex = 93,
            Text = "", TextColor3 = T.Error,
            Font = Enum.Font.Gotham, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = KeyBody,
        })

        -- Redeem button
        local RedeemBtn = New("TextButton", {
            Size = UDim2.new(1,0,0,44), Position = UDim2.new(0,0,0,76),
            BackgroundColor3 = T.Accent, ZIndex = 93,
            Text = "Redeem Key", TextColor3 = T.White,
            Font = Enum.Font.GothamBold, TextSize = 15,
            AutoButtonColor = false, Parent = KeyBody,
        })
        Corner(10, RedeemBtn)
        Hover(RedeemBtn, T.Accent, T.AccentHov)
        Ripple(RedeemBtn)
        Gradient(RedeemBtn, 0, T.Accent, T.Blue)

        -- Divider
        New("Frame", {
            Size = UDim2.new(1,0,0,1), Position = UDim2.new(0,0,0,138),
            BackgroundColor3 = T.Border, ZIndex = 93, Parent = KeyBody,
        })
        New("TextLabel", {
            Size = UDim2.new(0,80,0,18),
            AnchorPoint = Vector2.new(0.5,0.5),
            Position = UDim2.new(0.5,0,0,138),
            BackgroundColor3 = T.Surface, ZIndex = 94,
            Text = "— GET KEY FREE —", TextColor3 = T.SubText,
            Font = Enum.Font.GothamBold, TextSize = 10, Parent = KeyBody,
        })

        -- WorkInk button
        local WIBtn = New("TextButton", {
            Size = UDim2.new(1,0,0,44), Position = UDim2.new(0,0,0,152),
            BackgroundColor3 = Color3.fromRGB(90, 60, 200), ZIndex = 93,
            Text = "⚡  Get Key via WorkInk", TextColor3 = T.White,
            Font = Enum.Font.GothamBold, TextSize = 14,
            AutoButtonColor = false, Parent = KeyBody,
        })
        Corner(10, WIBtn)
        Hover(WIBtn, Color3.fromRGB(90,60,200), Color3.fromRGB(110,80,220))
        Ripple(WIBtn)
        Gradient(WIBtn, 0, Color3.fromRGB(90,60,200), Color3.fromRGB(50,100,230))

        -- Continue free button
        local FreeBtn = New("TextButton", {
            Size = UDim2.new(1,0,0,38), Position = UDim2.new(0,0,0,208),
            BackgroundColor3 = T.SurfaceAlt, ZIndex = 93,
            Text = "Continue Free  (Limited Scripts)",
            TextColor3 = T.SubText, Font = Enum.Font.Gotham, TextSize = 12,
            AutoButtonColor = false, Parent = KeyBody,
        })
        Corner(10, FreeBtn)
        Hover(FreeBtn, T.SurfaceAlt, T.SurfaceHov)
        Stroke(1, T.Border, FreeBtn)
        Ripple(FreeBtn)

        -- Key input focus glow
        KeyInput.Focused:Connect(function()
            Tween(InputBG, {BackgroundColor3 = T.SurfaceHov}, 0.18)
            Stroke(1, T.Accent, InputBG)
        end)
        KeyInput.FocusLost:Connect(function()
            Tween(InputBG, {BackgroundColor3 = T.SurfaceAlt}, 0.18)
            Stroke(1, T.Border, InputBG)
        end)

        local function TryRedeem()
            local key = KeyInput.Text:match("^%s*(.-)%s*$")
            RedeemBtn.Text = "Checking..."
            task.spawn(function()
                if KeyManager.Validate(key) then
                    KeyManager.SaveKey(key)
                    StatusLabel.TextColor3 = T.Success
                    StatusLabel.Text = "✓ Key accepted! Welcome to VeloxHub."
                    RedeemBtn.Text = "✓ Success"
                    task.wait(0.8)
                    State.KeyValidated = true
                    Tween(KeyFrame, {BackgroundTransparency = 1}, 0.5)
                    task.wait(0.5)
                    KeyFrame:Destroy()
                    ShowMainHub()
                else
                    StatusLabel.TextColor3 = T.Error
                    StatusLabel.Text = "✗ Invalid key. Get one below."
                    RedeemBtn.Text = "Redeem Key"
                    -- Shake input
                    local orig = InputBG.Position
                    for _ = 1, 4 do
                        Tween(InputBG, {Position = orig + UDim2.new(0,5,0,0)}, 0.05)
                        task.wait(0.05)
                        Tween(InputBG, {Position = orig - UDim2.new(0,5,0,0)}, 0.05)
                        task.wait(0.05)
                    end
                    Tween(InputBG, {Position = orig}, 0.05)
                end
            end)
        end

        RedeemBtn.MouseButton1Click:Connect(TryRedeem)
        KeyInput.FocusLost:Connect(function(ep) if ep then TryRedeem() end end)

        WIBtn.MouseButton1Click:Connect(function()
            OpenURL(Config.Keys.WorkInkURL)
            StatusLabel.TextColor3 = T.Warning
            StatusLabel.Text = "Link copied! Complete it, then paste your key above."
        end)

        FreeBtn.MouseButton1Click:Connect(function()
            State.FreeMode = true
            Tween(KeyFrame, {BackgroundTransparency = 1}, 0.4)
            task.wait(0.4)
            KeyFrame:Destroy()
            ShowMainHub()
        end)
    end

    -- ==============================================================
    --  MAIN HUB
    -- ==============================================================
    function ShowMainHub()
        local HubFrame = New("Frame", {
            Size = UDim2.new(0,760,0,500),
            AnchorPoint = Vector2.new(0.5,0.5),
            Position = UDim2.new(0.5,0,0.5,0),
            BackgroundColor3 = T.BG, BackgroundTransparency = 1,
            ZIndex = 10, Parent = SG,
        })
        Corner(16, HubFrame)
        Stroke(1, T.Border, HubFrame)
        Shadow(HubFrame, 50)

        -- Entrance animation
        HubFrame.Size = UDim2.new(0,600,0,400)
        TweenSpring(HubFrame, {Size = UDim2.new(0,760,0,500)}, 0.55)
        Tween(HubFrame, {BackgroundTransparency = 0}, 0.4)

        -- ── TITLE BAR ──────────────────────────────────────────────
        local TitleBar = New("Frame", {
            Size = UDim2.new(1,0,0,46),
            BackgroundColor3 = T.Surface,
            ZIndex = 11, Parent = HubFrame,
        })
        Corner(16, TitleBar)
        New("Frame", {
            Size = UDim2.new(1,0,0.5,0), Position = UDim2.new(0,0,0.5,0),
            BackgroundColor3 = T.Surface, ZIndex = 11, Parent = TitleBar,
        })

        -- Accent stripe
        local AccentStripe = New("Frame", {
            Size = UDim2.new(0,3,0.6,0),
            AnchorPoint = Vector2.new(0,0.5),
            Position = UDim2.new(0,14,0.5,0),
            BackgroundColor3 = T.Accent, ZIndex = 12, Parent = TitleBar,
        })
        Corner(4, AccentStripe)
        Gradient(AccentStripe, 90, T.Accent, T.Blue)

        New("TextLabel", {
            Size = UDim2.new(0,120,1,0), Position = UDim2.new(0,24,0,0),
            BackgroundTransparency = 1, ZIndex = 12,
            Text = "VeloxHub", TextColor3 = T.Text,
            Font = Enum.Font.GothamBold, TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = TitleBar,
        })

        New("TextLabel", {
            Size = UDim2.new(0,60,1,0), Position = UDim2.new(0,120,0,0),
            BackgroundTransparency = 1, ZIndex = 12,
            Text = "v"..Config.Hub.Version, TextColor3 = T.Muted,
            Font = Enum.Font.Gotham, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = TitleBar,
        })

        if State.FreeMode then
            local FreeBadge = New("TextLabel", {
                Size = UDim2.new(0,80,0,20),
                AnchorPoint = Vector2.new(0,0.5),
                Position = UDim2.new(0,190,0.5,0),
                BackgroundColor3 = T.Warning, BackgroundTransparency = 0.3,
                ZIndex = 12,
                Text = " FREE MODE ", TextColor3 = T.White,
                Font = Enum.Font.GothamBold, TextSize = 10,
                Parent = TitleBar,
            })
            Corner(6, FreeBadge)
        end

        -- Close button
        local CloseBtn = New("TextButton", {
            Size = UDim2.new(0,30,0,30),
            AnchorPoint = Vector2.new(1,0.5),
            Position = UDim2.new(1,-12,0.5,0),
            BackgroundColor3 = Color3.fromRGB(220,55,55), BackgroundTransparency = 0.3,
            ZIndex = 12,
            Text = "✕", TextColor3 = T.White,
            Font = Enum.Font.GothamBold, TextSize = 13,
            AutoButtonColor = false, Parent = TitleBar,
        })
        Corner(8, CloseBtn)
        Hover(CloseBtn, Color3.fromRGB(220,55,55), Color3.fromRGB(240,70,70))
        CloseBtn.MouseButton1Click:Connect(function()
            Tween(HubFrame, {Size = UDim2.new(0,600,0,400), BackgroundTransparency = 1}, 0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In)
            task.wait(0.4)
            SG:Destroy()
        end)

        -- Minimize button
        local MinBtn = New("TextButton", {
            Size = UDim2.new(0,30,0,30),
            AnchorPoint = Vector2.new(1,0.5),
            Position = UDim2.new(1,-48,0.5,0),
            BackgroundColor3 = T.SurfaceAlt, BackgroundTransparency = 0.3,
            ZIndex = 12,
            Text = "—", TextColor3 = T.SubText,
            Font = Enum.Font.GothamBold, TextSize = 13,
            AutoButtonColor = false, Parent = TitleBar,
        })
        Corner(8, MinBtn)
        Hover(MinBtn, T.SurfaceAlt, T.SurfaceHov)
        local minimized = false
        MinBtn.MouseButton1Click:Connect(function()
            minimized = not minimized
            if minimized then
                Tween(HubFrame, {Size = UDim2.new(0,760,0,46)}, 0.35)
                MinBtn.Text = "□"
            else
                TweenSpring(HubFrame, {Size = UDim2.new(0,760,0,500)}, 0.45)
                MinBtn.Text = "—"
            end
        end)

        -- Drag
        TitleBar.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                State.Dragging = true
                State.DragStart = inp.Position
                State.StartPos = HubFrame.Position
            end
        end)
        UserInputService.InputChanged:Connect(function(inp)
            if State.Dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
                local delta = inp.Position - State.DragStart
                HubFrame.Position = UDim2.new(
                    State.StartPos.X.Scale, State.StartPos.X.Offset + delta.X,
                    State.StartPos.Y.Scale, State.StartPos.Y.Offset + delta.Y
                )
            end
        end)
        UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                State.Dragging = false
            end
        end)

        -- ── SIDEBAR ────────────────────────────────────────────────
        local Sidebar = New("Frame", {
            Size = UDim2.new(0,52,1,-46),
            Position = UDim2.new(0,0,0,46),
            BackgroundColor3 = T.Surface,
            ZIndex = 11, Parent = HubFrame,
        })
        New("Frame", {
            Size = UDim2.new(0,0.5,1,0), Position = UDim2.new(1,0,0,0),
            BackgroundColor3 = T.Border, ZIndex = 12, Parent = Sidebar,
        })

        local SideList = New("Frame", {
            Size = UDim2.new(1,0,1,0),
            BackgroundTransparency = 1, ZIndex = 12, Parent = Sidebar,
        })
        ListLayout(Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Center, 2, SideList)
        Padding(5, SideList)

        local TabIcons = {
            { icon = "🏠", tab = "Scripts",  tip = "Scripts"  },
            { icon = "🔍", tab = "Search",   tip = "Search"   },
            { icon = "⚙️", tab = "Settings", tip = "Settings" },
            { icon = "ℹ️", tab = "Credits",  tip = "Credits"  },
        }

        local SideButtons = {}

        -- ── MAIN PANEL ─────────────────────────────────────────────
        local MainPanel = New("Frame", {
            Size = UDim2.new(1,-52,1,-46),
            Position = UDim2.new(0,52,0,46),
            BackgroundTransparency = 1, ZIndex = 11, Parent = HubFrame,
        })

        -- Content switcher
        local Pages = {}

        -- PAGE: Scripts
        local ScriptPage = New("Frame", {
            Size = UDim2.new(1,0,1,0),
            BackgroundTransparency = 1, ZIndex = 12, Parent = MainPanel,
        })
        Pages["Scripts"] = ScriptPage

        -- Game list (left column)
        local GameListPanel = New("Frame", {
            Size = UDim2.new(0,180,1,0),
            BackgroundColor3 = T.Surface, BackgroundTransparency = 0.5,
            ZIndex = 12, Parent = ScriptPage,
        })

        New("TextLabel", {
            Size = UDim2.new(1,0,0,32), Position = UDim2.new(0,0,0,0),
            BackgroundTransparency = 1, ZIndex = 13,
            Text = "Games", TextColor3 = T.SubText,
            Font = Enum.Font.GothamBold, TextSize = 11,
            Parent = GameListPanel,
        })
        Padding(12, GameListPanel)

        local GameScroll = New("ScrollingFrame", {
            Size = UDim2.new(1,0,1,-36),
            Position = UDim2.new(0,0,0,36),
            BackgroundTransparency = 1, ZIndex = 13,
            ScrollBarThickness = 2, ScrollBarImageColor3 = T.Accent,
            CanvasSize = UDim2.new(0,0,0,0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Parent = GameListPanel,
        })
        ListLayout(Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, 2, GameScroll)
        Padding(4, GameScroll)

        -- Script detail panel (right)
        local ScriptPanel = New("Frame", {
            Size = UDim2.new(1,-180,1,0), Position = UDim2.new(0,180,0,0),
            BackgroundTransparency = 1, ZIndex = 12, Parent = ScriptPage,
        })

        local ScriptHeader = New("TextLabel", {
            Size = UDim2.new(1,-20,0,32),
            Position = UDim2.new(0,12,0,8),
            BackgroundTransparency = 1, ZIndex = 13,
            Text = "Select a game →", TextColor3 = T.Text,
            Font = Enum.Font.GothamBold, TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = ScriptPanel,
        })

        local ScriptSubHeader = New("TextLabel", {
            Size = UDim2.new(1,-20,0,20),
            Position = UDim2.new(0,12,0,38),
            BackgroundTransparency = 1, ZIndex = 13,
            Text = "", TextColor3 = T.SubText,
            Font = Enum.Font.Gotham, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = ScriptPanel,
        })

        New("Frame", {
            Size = UDim2.new(1,-24,0,1), Position = UDim2.new(0,12,0,64),
            BackgroundColor3 = T.Border, ZIndex = 13, Parent = ScriptPanel,
        })

        local ScriptScroll = New("ScrollingFrame", {
            Size = UDim2.new(1,-24,1,-80),
            Position = UDim2.new(0,12,0,72),
            BackgroundTransparency = 1, ZIndex = 13,
            ScrollBarThickness = 2, ScrollBarImageColor3 = T.Accent,
            CanvasSize = UDim2.new(0,0,0,0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Parent = ScriptPanel,
        })
        ListLayout(Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, 6, ScriptScroll)

        local function LoadGameScripts(game_data)
            State.CurrentGame = game_data
            ScriptHeader.Text = game_data.Name
            ScriptSubHeader.Text = game_data.Category.."  •  "..#game_data.Scripts.." scripts"

            for _, child in ipairs(ScriptScroll:GetChildren()) do
                if child:IsA("Frame") or child:IsA("TextButton") then child:Destroy() end
            end

            for _, script in ipairs(game_data.Scripts) do
                local locked = State.FreeMode and not script.Free

                local ScriptCard = New("Frame", {
                    Size = UDim2.new(1,0,0,64),
                    BackgroundColor3 = T.SurfaceAlt,
                    ZIndex = 14, Parent = ScriptScroll,
                })
                Corner(10, ScriptCard)
                Stroke(1, locked and T.Muted or T.Border, ScriptCard)

                New("TextLabel", {
                    Size = UDim2.new(1,-90,0,22), Position = UDim2.new(0,12,0,10),
                    BackgroundTransparency = 1, ZIndex = 15,
                    Text = script.Name, TextColor3 = locked and T.Muted or T.Text,
                    Font = Enum.Font.GothamBold, TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = ScriptCard,
                })

                New("TextLabel", {
                    Size = UDim2.new(1,-100,0,18), Position = UDim2.new(0,12,0,34),
                    BackgroundTransparency = 1, ZIndex = 15,
                    Text = script.Desc, TextColor3 = T.SubText,
                    Font = Enum.Font.Gotham, TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = ScriptCard,
                })

                if locked then
                    New("TextLabel", {
                        Size = UDim2.new(0,56,0,22),
                        AnchorPoint = Vector2.new(1,0.5),
                        Position = UDim2.new(1,-12,0.5,0),
                        BackgroundColor3 = T.Warning, BackgroundTransparency = 0.3,
                        ZIndex = 15,
                        Text = "🔒 KEY", TextColor3 = T.White,
                        Font = Enum.Font.GothamBold, TextSize = 10,
                        Parent = ScriptCard,
                    }).Parent = ScriptCard
                    Corner(6, ScriptCard:FindFirstChildOfClass("TextLabel"))
                else
                    local ExecBtn = New("TextButton", {
                        Size = UDim2.new(0,72,0,30),
                        AnchorPoint = Vector2.new(1,0.5),
                        Position = UDim2.new(1,-12,0.5,0),
                        BackgroundColor3 = T.Accent, ZIndex = 15,
                        Text = "Execute", TextColor3 = T.White,
                        Font = Enum.Font.GothamBold, TextSize = 12,
                        AutoButtonColor = false, Parent = ScriptCard,
                    })
                    Corner(8, ExecBtn)
                    Hover(ExecBtn, T.Accent, T.AccentHov)
                    Ripple(ExecBtn)
                    Gradient(ExecBtn, 0, T.Accent, T.Blue)
                    ExecBtn.MouseButton1Click:Connect(function()
                        ExecBtn.Text = "✓"
                        Tween(ExecBtn, {BackgroundColor3 = T.Success}, 0.2)
                        task.spawn(script.Execute)
                        task.delay(1.2, function()
                            ExecBtn.Text = "Execute"
                            Tween(ExecBtn, {BackgroundColor3 = T.Accent}, 0.3)
                        end)
                    end)
                end
            end
        end

        -- Populate game list
        for idx, gd in ipairs(Games) do
            local GBtn = New("TextButton", {
                Size = UDim2.new(1,0,0,36),
                BackgroundColor3 = T.SurfaceAlt, BackgroundTransparency = 0.5,
                ZIndex = 14, LayoutOrder = idx,
                Text = "", AutoButtonColor = false,
                Parent = GameScroll,
            })
            Corner(8, GBtn)

            New("TextLabel", {
                Size = UDim2.new(0,24,1,0), Position = UDim2.new(0,4,0,0),
                BackgroundTransparency = 1, ZIndex = 15,
                Text = gd.Icon, TextColor3 = T.Text,
                Font = Enum.Font.GothamBold, TextSize = 16,
                Parent = GBtn,
            })

            New("TextLabel", {
                Size = UDim2.new(1,-30,1,0), Position = UDim2.new(0,30,0,0),
                BackgroundTransparency = 1, ZIndex = 15,
                Text = gd.Name, TextColor3 = T.SubText,
                Font = Enum.Font.Gotham, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = GBtn,
            })

            Hover(GBtn, Color3.fromRGB(0,0,0), T.SurfaceAlt)
            GBtn.BackgroundTransparency = 1

            GBtn.MouseButton1Click:Connect(function()
                -- Highlight
                for _, c in ipairs(GameScroll:GetChildren()) do
                    if c:IsA("TextButton") then
                        Tween(c, {BackgroundTransparency = 1}, 0.15)
                        local lbl = c:FindFirstChildOfClass("TextLabel")
                        if lbl then Tween(lbl, {TextColor3 = T.SubText}, 0.15) end
                    end
                end
                Tween(GBtn, {BackgroundTransparency = 0.5}, 0.15)
                local lbl = GBtn:FindFirstChild("TextLabel", true)
                if lbl then Tween(lbl, {TextColor3 = T.Text}, 0.15) end

                LoadGameScripts(gd)
            end)
        end

        -- PAGE: Search
        local SearchPage = New("Frame", {
            Size = UDim2.new(1,0,1,0),
            BackgroundTransparency = 1, ZIndex = 12, Visible = false, Parent = MainPanel,
        })
        Pages["Search"] = SearchPage

        local SearchInputBG = New("Frame", {
            Size = UDim2.new(1,-24,0,42), Position = UDim2.new(0,12,0,12),
            BackgroundColor3 = T.SurfaceAlt, ZIndex = 13, Parent = SearchPage,
        })
        Corner(10, SearchInputBG)
        Stroke(1, T.Border, SearchInputBG)

        local SearchBox = New("TextBox", {
            Size = UDim2.new(1,-16,1,0), Position = UDim2.new(0,8,0,0),
            BackgroundTransparency = 1, ZIndex = 14,
            PlaceholderText = "🔍  Search scripts across all games...",
            PlaceholderColor3 = T.Muted,
            Text = "", TextColor3 = T.Text,
            Font = Enum.Font.Gotham, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false, Parent = SearchInputBG,
        })

        local SearchResults = New("ScrollingFrame", {
            Size = UDim2.new(1,-24,1,-68), Position = UDim2.new(0,12,0,62),
            BackgroundTransparency = 1, ZIndex = 13,
            ScrollBarThickness = 2, ScrollBarImageColor3 = T.Accent,
            CanvasSize = UDim2.new(0,0,0,0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Parent = SearchPage,
        })
        ListLayout(Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, 4, SearchResults)

        local function DoSearch(query)
            for _, c in ipairs(SearchResults:GetChildren()) do
                if not c:IsA("UIListLayout") then c:Destroy() end
            end
            if #query < 2 then return end
            query = query:lower()
            local count = 0
            for _, gd in ipairs(Games) do
                for _, sc in ipairs(gd.Scripts) do
                    if sc.Name:lower():find(query) or gd.Name:lower():find(query) or sc.Desc:lower():find(query) then
                        count = count + 1
                        local locked = State.FreeMode and not sc.Free
                        local R = New("Frame", {
                            Size = UDim2.new(1,0,0,52),
                            BackgroundColor3 = T.SurfaceAlt, ZIndex = 14,
                            LayoutOrder = count, Parent = SearchResults,
                        })
                        Corner(8, R)

                        New("TextLabel", {
                            Size = UDim2.new(1,-90,0,20), Position = UDim2.new(0,12,0,8),
                            BackgroundTransparency = 1, ZIndex = 15,
                            Text = sc.Name.."  —  "..gd.Name, TextColor3 = locked and T.Muted or T.Text,
                            Font = Enum.Font.GothamBold, TextSize = 12,
                            TextXAlignment = Enum.TextXAlignment.Left, Parent = R,
                        })
                        New("TextLabel", {
                            Size = UDim2.new(1,-90,0,16), Position = UDim2.new(0,12,0,30),
                            BackgroundTransparency = 1, ZIndex = 15,
                            Text = sc.Desc, TextColor3 = T.SubText,
                            Font = Enum.Font.Gotham, TextSize = 10,
                            TextXAlignment = Enum.TextXAlignment.Left, Parent = R,
                        })

                        if not locked then
                            local ExBtn = New("TextButton", {
                                Size = UDim2.new(0,66,0,26),
                                AnchorPoint = Vector2.new(1,0.5),
                                Position = UDim2.new(1,-10,0.5,0),
                                BackgroundColor3 = T.Accent, ZIndex = 15,
                                Text = "Execute", TextColor3 = T.White,
                                Font = Enum.Font.GothamBold, TextSize = 11,
                                AutoButtonColor = false, Parent = R,
                            })
                            Corner(6, ExBtn)
                            Hover(ExBtn, T.Accent, T.AccentHov)
                            Ripple(ExBtn)
                            local captured = sc
                            ExBtn.MouseButton1Click:Connect(function()
                                ExBtn.Text = "✓"
                                task.spawn(captured.Execute)
                                task.delay(1, function() ExBtn.Text = "Execute" end)
                            end)
                        end
                    end
                end
            end
        end

        SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
            DoSearch(SearchBox.Text)
        end)
        SearchBox.Focused:Connect(function()
            Stroke(1, T.Accent, SearchInputBG)
        end)
        SearchBox.FocusLost:Connect(function()
            Stroke(1, T.Border, SearchInputBG)
        end)

        -- PAGE: Settings
        local SettingsPage = New("Frame", {
            Size = UDim2.new(1,0,1,0),
            BackgroundTransparency = 1, ZIndex = 12, Visible = false, Parent = MainPanel,
        })
        Pages["Settings"] = SettingsPage

        Padding(16, SettingsPage)
        New("TextLabel", {
            Size = UDim2.new(1,0,0,30),
            BackgroundTransparency = 1, ZIndex = 13,
            Text = "Settings", TextColor3 = T.Text,
            Font = Enum.Font.GothamBold, TextSize = 18,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = SettingsPage,
        })

        local function SettingRow(parent, label, sublabel, yPos)
            local row = New("Frame", {
                Size = UDim2.new(1,0,0,52), Position = UDim2.new(0,0,0,yPos),
                BackgroundColor3 = T.SurfaceAlt, ZIndex = 13, Parent = parent,
            })
            Corner(10, row)
            Stroke(1, T.Border, row)
            New("TextLabel", {
                Size = UDim2.new(1,-80,0,24), Position = UDim2.new(0,14,0,6),
                BackgroundTransparency = 1, ZIndex = 14,
                Text = label, TextColor3 = T.Text,
                Font = Enum.Font.GothamBold, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
            })
            New("TextLabel", {
                Size = UDim2.new(1,-80,0,20), Position = UDim2.new(0,14,0,26),
                BackgroundTransparency = 1, ZIndex = 14,
                Text = sublabel, TextColor3 = T.SubText,
                Font = Enum.Font.Gotham, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
            })
            return row
        end

        SettingRow(SettingsPage, "Toggle Hub", "Keybind: RightShift", 38)
        SettingRow(SettingsPage, "Clear Saved Key", "Re-enter key on next launch", 96)
        SettingRow(SettingsPage, "Discord", Config.Hub.Discord, 154)

        -- Clear key button
        local ClearKeyBtn = New("TextButton", {
            Size = UDim2.new(0,100,0,30),
            AnchorPoint = Vector2.new(1,0.5),
            Position = UDim2.new(1,-12,0.5,0),
            BackgroundColor3 = T.Error, BackgroundTransparency = 0.3,
            ZIndex = 15,
            Text = "Clear Key", TextColor3 = T.White,
            Font = Enum.Font.GothamBold, TextSize = 11,
            AutoButtonColor = false,
            Parent = SettingsPage:GetChildren()[3] or SettingsPage,
        })
        Corner(8, ClearKeyBtn)
        ClearKeyBtn.MouseButton1Click:Connect(function()
            pcall(function()
                if delfile then delfile(Config.Keys.SaveFile) end
            end)
            ClearKeyBtn.Text = "✓ Cleared"
            task.delay(1.5, function() ClearKeyBtn.Text = "Clear Key" end)
        end)

        -- PAGE: Credits
        local CreditsPage = New("Frame", {
            Size = UDim2.new(1,0,1,0),
            BackgroundTransparency = 1, ZIndex = 12, Visible = false, Parent = MainPanel,
        })
        Pages["Credits"] = CreditsPage

        local CreditCenter = New("Frame", {
            Size = UDim2.new(0,320,0,260),
            AnchorPoint = Vector2.new(0.5,0.5),
            Position = UDim2.new(0.5,0,0.5,0),
            BackgroundTransparency = 1, ZIndex = 13, Parent = CreditsPage,
        })

        New("TextLabel", {
            Size = UDim2.new(1,0,0,50),
            BackgroundTransparency = 1, ZIndex = 14,
            Text = "⚡ VeloxHub", TextColor3 = T.Text,
            Font = Enum.Font.GothamBold, TextSize = 28,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = CreditCenter,
        })
        New("TextLabel", {
            Size = UDim2.new(1,0,0,30), Position = UDim2.new(0,0,0,50),
            BackgroundTransparency = 1, ZIndex = 14,
            Text = "Version "..Config.Hub.Version.."  •  "..Config.Hub.GameCount.." Games",
            TextColor3 = T.SubText, Font = Enum.Font.Gotham, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = CreditCenter,
        })
        New("TextLabel", {
            Size = UDim2.new(1,0,0,80), Position = UDim2.new(0,0,0,100),
            BackgroundTransparency = 1, ZIndex = 14,
            Text = "Premium Roblox Script Hub\nFast  •  Clean  •  Regularly Updated\n\nJoin the Discord for updates & support\n"..Config.Hub.Discord,
            TextColor3 = T.SubText, Font = Enum.Font.Gotham, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true,
            Parent = CreditCenter,
        })

        local DiscordBtn = MakeButton(CreditCenter, "Join Discord Server", T.Blue, 0)
        DiscordBtn.Size = UDim2.new(0,220,0,38)
        DiscordBtn.AnchorPoint = Vector2.new(0.5,0)
        DiscordBtn.Position = UDim2.new(0.5,0,0,196)
        Gradient(DiscordBtn, 0, T.Blue, Color3.fromRGB(100,60,220))
        DiscordBtn.MouseButton1Click:Connect(function()
            OpenURL("https://"..Config.Hub.Discord)
        end)

        -- Sidebar tab switching
        local function SwitchTab(tabName)
            State.CurrentTab = tabName
            for name, page in pairs(Pages) do
                page.Visible = (name == tabName)
            end
            for _, btn in ipairs(SideButtons) do
                local isActive = (btn:GetAttribute("Tab") == tabName)
                Tween(btn, {TextColor3 = isActive and T.Accent or T.SubText}, 0.2)
            end
        end

        for _, td in ipairs(TabIcons) do
            local b = MakeIconButton(SideList, td.icon, _)
            b:SetAttribute("Tab", td.tab)
            table.insert(SideButtons, b)
            b.MouseButton1Click:Connect(function() SwitchTab(td.tab) end)
        end

        SwitchTab("Scripts")

        -- Keybind toggle
        UserInputService.InputBegan:Connect(function(inp, gpe)
            if gpe then return end
            if inp.KeyCode == Enum.KeyCode.RightShift then
                HubFrame.Visible = not HubFrame.Visible
            end
        end)

        -- Entrance done
        task.delay(0.6, function()
            Tween(HubFrame, {BackgroundTransparency = 0}, 0.3)
        end)
    end

    -- ==============================================================
    --  INIT SEQUENCE
    -- ==============================================================
    task.spawn(function()
        AnimateLoad(function()
            if not Config.Keys.Enabled then
                -- Key system off, skip to hub
                Tween(LoadFrame, {BackgroundTransparency = 1}, 0.5)
                task.wait(0.5)
                LoadFrame:Destroy()
                ShowMainHub()
                return
            end

            -- Try saved key
            local saved = KeyManager.LoadSaved()
            if saved then
                LoadLabel.Text = "Validating saved key..."
                task.spawn(function()
                    if KeyManager.Validate(saved) then
                        State.KeyValidated = true
                        LoadLabel.Text = "✓ Key validated!"
                        task.wait(0.4)
                        Tween(LoadFrame, {BackgroundTransparency = 1}, 0.5)
                        task.wait(0.5)
                        LoadFrame:Destroy()
                        ShowMainHub()
                    else
                        -- Saved key invalid, show key screen
                        ShowKeyScreen()
                    end
                end)
            else
                ShowKeyScreen()
            end
        end)
    end)
end

BuildUI()
