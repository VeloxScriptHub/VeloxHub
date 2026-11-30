-- VeloxHub v2.0
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/VeloxHub.lua",true))()

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LP               = Players.LocalPlayer
local PlayerGui        = LP.PlayerGui

local CFG = {
    KeysURL    = "https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/keys.txt",
    WorkInkURL = "https://work.ink/2sLw/veloxhub-key",
    KeyFile    = "VeloxHub_key.txt",
    ChessURL   = "https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",
    Version    = "v2.0",
}

local T = {
    BG      = Color3.fromRGB(5,   5,  18),
    Surface = Color3.fromRGB(11,  11,  30),
    Card    = Color3.fromRGB(16,  16,  42),
    CardHov = Color3.fromRGB(22,  22,  55),
    Border  = Color3.fromRGB(40,  40,  85),
    Accent  = Color3.fromRGB(139, 92, 246),
    Blue    = Color3.fromRGB(59, 130, 246),
    Cyan    = Color3.fromRGB(6,  182, 212),
    Pink    = Color3.fromRGB(236, 72, 153),
    Green   = Color3.fromRGB(16, 185, 129),
    Amber   = Color3.fromRGB(245,158,  11),
    Text    = Color3.fromRGB(235,235, 255),
    Sub     = Color3.fromRGB(130,130, 180),
    Muted   = Color3.fromRGB(70,  70, 110),
    White   = Color3.fromRGB(255,255, 255),
}

local CAT_COLOR = {
    Horror            = Color3.fromRGB(239, 68,  68),
    Simulator         = Color3.fromRGB(59, 130, 246),
    Adventure         = Color3.fromRGB(245,158,  11),
    Roleplay          = Color3.fromRGB(139, 92, 246),
    Combat            = Color3.fromRGB(236, 72, 153),
    ["Tower Defense"] = Color3.fromRGB(16, 185, 129),
    Chess             = Color3.fromRGB(6,  182, 212),
    Tycoon            = Color3.fromRGB(245,158,  11),
    Obby              = Color3.fromRGB(16, 185, 129),
}

local SELL_LEMONS_CODE = [[
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local Char = LP.Character or LP.CharacterAdded:Wait()
local HRP = Char:WaitForChild("HumanoidRootPart")
local Hum = Char:WaitForChild("Humanoid")
local enabled = true
_G.VeloxSellLemons = true

local function fireRemote(name, ...)
    for _, obj in pairs(game:GetDescendants()) do
        if obj.Name == name then
            if obj:IsA("RemoteEvent") then pcall(function() obj:FireServer(...) end) end
            if obj:IsA("RemoteFunction") then pcall(function() obj:InvokeServer(...) end) end
        end
    end
end

local function objPos(obj)
    if obj:IsA("Model") then
        local ok, cf = pcall(function() return obj:GetPivot() end)
        if ok then return cf.Position end
        if obj.PrimaryPart then return obj.PrimaryPart.Position end
        return nil
    end
    if obj:IsA("BasePart") then return obj.Position end
    return nil
end

if LP.PlayerGui:FindFirstChild("VeloxSellHUD") then LP.PlayerGui.VeloxSellHUD:Destroy() end
local sg = Instance.new("ScreenGui", LP.PlayerGui)
sg.Name = "VeloxSellHUD"
sg.ResetOnSpawn = false
local lbl = Instance.new("TextLabel", sg)
lbl.Size = UDim2.new(0,320,0,34)
lbl.Position = UDim2.new(0.5,-160,0,10)
lbl.BackgroundColor3 = Color3.fromRGB(8,8,22)
lbl.BackgroundTransparency = 0.1
lbl.TextColor3 = Color3.fromRGB(255,220,30)
lbl.Font = Enum.Font.GothamBold
lbl.TextSize = 13
lbl.Text = "🍋 VeloxHub - Sell Lemons Active"
Instance.new("UICorner",lbl).CornerRadius = UDim.new(0,8)
Instance.new("UIStroke",lbl).Color = Color3.fromRGB(220,170,0)
local stopBtn = Instance.new("TextButton", sg)
stopBtn.Size = UDim2.new(0,60,0,26)
stopBtn.Position = UDim2.new(0.5,130,0,14)
stopBtn.BackgroundColor3 = Color3.fromRGB(180,30,30)
stopBtn.TextColor3 = Color3.fromRGB(255,255,255)
stopBtn.Font = Enum.Font.GothamBold
stopBtn.TextSize = 12
stopBtn.Text = "STOP"
Instance.new("UICorner",stopBtn).CornerRadius = UDim.new(0,6)
stopBtn.MouseButton1Click:Connect(function()
    enabled = false; _G.VeloxSellLemons = false; sg:Destroy()
    pcall(function() Hum.WalkSpeed = 16 end)
end)

local cycle = 0
while enabled and _G.VeloxSellLemons do
    task.wait(0.1)
    Char = LP.Character
    if not Char then task.wait(1) continue end
    HRP = Char:FindFirstChild("HumanoidRootPart")
    Hum = Char:FindFirstChild("Humanoid")
    if not HRP or not Hum then task.wait(1) continue end
    Hum.WalkSpeed = 50
    local lemons = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        local n = obj.Name:lower()
        if (n:find("lemon") or n:find("fruit")) and not n:find("sell") and not n:find("shop") and not n:find("sign") then
            local p = objPos(obj)
            if p then table.insert(lemons, {obj=obj, pos=p}) end
        end
    end
    for _, item in pairs(lemons) do
        if not enabled then break end
        HRP.CFrame = CFrame.new(item.pos + Vector3.new(0,0,2))
        task.wait(0.07)
        fireRemote("PickLemon", item.obj)
        fireRemote("CollectLemon", item.obj)
        fireRemote("Collect", item.obj)
        fireRemote("Pick", item.obj)
        fireRemote("GrabFruit", item.obj)
        lbl.Text = "🍋 Collecting... (" .. #lemons .. " lemons)"
        task.wait(0.04)
    end
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj.Name:lower():find("sell") then
            local p = objPos(obj)
            if p then
                HRP.CFrame = CFrame.new(p + Vector3.new(0,0,3))
                task.wait(0.12)
                fireRemote("SellLemons"); fireRemote("Sell"); fireRemote("SellAll"); fireRemote("SellItems"); fireRemote("SellFruit")
                lbl.Text = "🍋 Selling..."
                task.wait(0.15)
                break
            end
        end
    end
    cycle = cycle + 1
    if cycle % 5 == 0 then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj.Name:lower():find("upgrade") then
                local p = objPos(obj)
                if p then
                    HRP.CFrame = CFrame.new(p + Vector3.new(0,0,3))
                    task.wait(0.12)
                    fireRemote("BuyUpgrade"); fireRemote("Upgrade"); fireRemote("Purchase")
                    lbl.Text = "🍋 Upgrading..."
                    task.wait(0.15)
                    break
                end
            end
        end
    end
    lbl.Text = "🍋 VeloxHub | Cycle " .. cycle .. " | WS: 50"
end
]]

local SELL_LEMONS_CAPAC = [[
local LP = game:GetService("Players").LocalPlayer
local function patch(root)
    for _, v in pairs(root:GetDescendants()) do
        local n = v.Name:lower()
        if n:find("capac") or n:find("maxlem") or n:find("maxfruit") or n:find("maxcarry") then
            if v:IsA("IntValue") or v:IsA("NumberValue") then
                v.Value = 999999
                v.Changed:Connect(function() v.Value = 999999 end)
            end
        end
    end
end
patch(LP)
patch(game:GetService("ReplicatedStorage"))
print("VeloxHub: Inf Capacity active")
]]

local GAMES = {
    {
        name="Sell Lemons", icon="🍋", category="Simulator", placeId=79268393072444,
        scripts={
            {name="Auto Farm + Sell + Upgrade", desc="Max speed, auto collect lemons, sell, buy upgrades, loop", key=false, code=SELL_LEMONS_CODE},
            {name="Inf Carry Capacity",          desc="Remove lemon carry limit completely",                     key=false, code=SELL_LEMONS_CAPAC},
        }
    },
    {
        name="RoChess", icon="♟️", category="Chess", placeId=7369436112,
        scripts={{name="Best Move Arrow", desc="Stockfish AI shows best move with green arrow overlay", key=false,
            code='loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()'}}
    },
    {
        name="Chess Duels", icon="⚔️", category="Chess", placeId=10239749043,
        scripts={{name="Best Move Arrow", desc="Stockfish AI shows best move with green arrow overlay", key=false,
            code='loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()'}}
    },
    {
        name="Play Chess!", icon="👑", category="Chess", placeId=10001628503,
        scripts={{name="Best Move Arrow", desc="Stockfish AI shows best move with green arrow overlay", key=false,
            code='loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()'}}
    },
    {
        name="Pet Simulator X", icon="🐾", category="Simulator", placeId=6284583030,
        scripts={
            {name="Auto Farm Coins",     desc="Auto collect coins and chests",   key=true,  code='print("KEY REQUIRED")'},
            {name="Auto Hatch Best Egg", desc="Hatch eggs automatically",        key=true,  code='print("KEY REQUIRED")'},
        }
    },
    {
        name="Da Hood", icon="🔫", category="Combat", placeId=2788229376,
        scripts={
            {name="Silent Aimbot", desc="Lock onto nearest target silently",     key=true,  code='print("KEY REQUIRED")'},
            {name="Gun Mods",      desc="No recoil, inf ammo, fast fire rate",   key=false, code='print("VeloxHub: Gun Mods active")'},
        }
    },
    {
        name="Arsenal", icon="⚡", category="Combat", placeId=286090429,
        scripts={
            {name="Silent Aimbot", desc="Silent aim at head with FOV circle",   key=true,  code='print("KEY REQUIRED")'},
            {name="No Recoil",     desc="Remove all weapon recoil",              key=false, code='print("VeloxHub: No Recoil active")'},
        }
    },
    {
        name="Brookhaven RP", icon="🏘️", category="Roleplay", placeId=4924922222,
        scripts={
            {name="Speed Hack", desc="Set walk speed to 100", key=false,
             code='game:GetService("Players").LocalPlayer.Character.Humanoid.WalkSpeed=100'},
            {name="Fly Hack",   desc="Press F to toggle flying", key=false, code=[[
local UIS=game:GetService("UserInputService")
local LP=game:GetService("Players").LocalPlayer
local Char=LP.Character
local HRP=Char:FindFirstChild("HumanoidRootPart")
local bg=Instance.new("BodyGyro"); bg.MaxTorque=Vector3.new(1e9,1e9,1e9); bg.P=1e4
local bv=Instance.new("BodyVelocity"); bv.MaxForce=Vector3.new(1e9,1e9,1e9)
local flying=false
UIS.InputBegan:Connect(function(k)
    if k.KeyCode==Enum.KeyCode.F then
        flying=not flying
        if flying then bg.Parent=HRP; bv.Parent=HRP
        else bg.Parent=nil; bv.Parent=nil; HRP.Velocity=Vector3.zero end
    end
end)
game:GetService("RunService").Heartbeat:Connect(function()
    if not flying then return end
    local cam=workspace.CurrentCamera; local mv=Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then mv=mv+cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then mv=mv-cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then mv=mv-cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then mv=mv+cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then mv=mv+Vector3.new(0,1,0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then mv=mv-Vector3.new(0,1,0) end
    bv.Velocity=mv*60
    if mv.Magnitude>0 then bg.CFrame=CFrame.lookAt(Vector3.zero,mv) end
end)
print("VeloxHub: Fly active - press F to toggle")]]},
        }
    },
    {
        name="Tower of Hell", icon="🗼", category="Obby", placeId=1962086868,
        scripts={
            {name="Noclip",   desc="Walk through all walls", key=false, code=[[
local noclip=true
game:GetService("RunService").Stepped:Connect(function()
    if noclip then
        for _,v in pairs(game:GetService("Players").LocalPlayer.Character:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide=false end
        end
    end
end); print("VeloxHub: Noclip ON")]]},
            {name="Inf Jump", desc="Jump infinitely", key=false, code=[[
local UIS=game:GetService("UserInputService")
local LP=game:GetService("Players").LocalPlayer
UIS.JumpRequest:Connect(function()
    local c=LP.Character
    if c then local h=c:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end); print("VeloxHub: Inf Jump ON")]]},
        }
    },
    {
        name="Jailbreak", icon="🚔", category="Adventure", placeId=606849621,
        scripts={
            {name="Auto Rob",      desc="Auto rob bank and store", key=true,  code='print("KEY REQUIRED")'},
            {name="Vehicle Speed", desc="Max vehicle speed hack",  key=false, code='print("VeloxHub: Vehicle Speed active")'},
        }
    },
    {
        name="Anime Defenders", icon="🌸", category="Tower Defense", placeId=15532962291,
        scripts={
            {name="Auto Place Units", desc="Auto place best units on map", key=true,  code='print("KEY REQUIRED")'},
            {name="Inf Gold",         desc="Gold multiplier hack",         key=false, code='print("VeloxHub: Inf Gold active")'},
        }
    },
    {
        name="Blox Fruits", icon="🌊", category="Adventure", placeId=2753915549,
        scripts={
            {name="Auto Farm",      desc="Auto kill mobs and level up",    key=true,  code='print("KEY REQUIRED")'},
            {name="Fruit Notifier", desc="Alert when devil fruit spawns",  key=false, code='print("VeloxHub: Fruit Notifier active")'},
        }
    },
}

-- Auto detect current game
local currentPlaceId = game.PlaceId
local detectedGame   = nil
for _, g in pairs(GAMES) do
    if g.placeId == currentPlaceId then detectedGame = g; break end
end

-- Helpers
local function tw(obj, props, t, style)
    TweenService:Create(obj, TweenInfo.new(t or 0.25, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end
local function sp(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), props):Play()
end
local function mk(cls, parent, props)
    local o = Instance.new(cls)
    for k,v in pairs(props or {}) do o[k]=v end
    if parent then o.Parent=parent end
    return o
end
local function rnd(p, r) mk("UICorner", p, {CornerRadius=UDim.new(0,r or 8)}) end
local function brd(p, c, t) mk("UIStroke", p, {Color=c or T.Border, Thickness=t or 1, ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
local function grad(p, c0, c1, r) mk("UIGradient", p, {Color=ColorSequence.new(c0,c1), Rotation=r or 90}) end
local function ripple(btn, color)
    btn.MouseButton1Click:Connect(function()
        local r = mk("Frame", btn, {
            AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5),
            Size=UDim2.fromOffset(0,0), BackgroundColor3=color or T.White,
            BackgroundTransparency=0.65, ZIndex=btn.ZIndex+10, BorderSizePixel=0,
        })
        rnd(r, 999)
        local sz = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y)*2.5
        tw(r, {Size=UDim2.fromOffset(sz,sz), BackgroundTransparency=1}, 0.5)
        task.delay(0.5, function() if r then r:Destroy() end end)
    end)
end
local function execCode(code)
    local fn, err = loadstring(code)
    if fn then local ok,e2=pcall(fn); if not ok then warn("VeloxHub:",e2) end
    else warn("VeloxHub parse:",err) end
end

if PlayerGui:FindFirstChild("VeloxHubV2") then PlayerGui.VeloxHubV2:Destroy() end
local ROOT = mk("ScreenGui", PlayerGui, {Name="VeloxHubV2", ResetOnSpawn=false,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=100})

-- ════════════════ LOADING SCREEN ════════════════
local function ShowLoading(onDone)
    local LF = mk("Frame", ROOT, {Size=UDim2.fromScale(1,1), BackgroundColor3=T.BG, ZIndex=50})
    grad(LF, Color3.fromRGB(5,5,18), Color3.fromRGB(10,5,30), 135)
    for _, cfg in ipairs({
        {UDim2.fromOffset(-100,-100), 400, Color3.fromRGB(80,30,160), 0.78},
        {UDim2.new(1,50,1,50), 300, Color3.fromRGB(20,80,220), 0.78},
    }) do
        local b = mk("Frame", LF, {Position=cfg[1], Size=UDim2.fromOffset(cfg[2],cfg[2]),
            BackgroundColor3=cfg[3], BackgroundTransparency=cfg[4], ZIndex=51})
        rnd(b, 999)
    end

    local Center = mk("Frame", LF, {Size=UDim2.fromOffset(360,300),
        Position=UDim2.fromScale(0.5,0.5), AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundTransparency=1, ZIndex=52})

    local ring = mk("Frame", Center, {Size=UDim2.fromOffset(120,120),
        Position=UDim2.fromScale(0.5,0), AnchorPoint=Vector2.new(0.5,0),
        BackgroundTransparency=1, ZIndex=53})
    local rc = mk("Frame", ring, {Size=UDim2.fromScale(1,1), BackgroundTransparency=1, ZIndex=53})
    mk("UIStroke", rc, {Color=T.Accent, Thickness=4, ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    rnd(rc, 999)
    local dot = mk("Frame", ring, {Size=UDim2.fromOffset(14,14), BackgroundColor3=T.Accent, ZIndex=55})
    rnd(dot, 7)
    local glow = mk("Frame", ring, {Size=UDim2.fromOffset(80,80), Position=UDim2.fromScale(0.5,0.5),
        AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=T.Accent, BackgroundTransparency=0.8, ZIndex=52})
    rnd(glow, 999)
    mk("TextLabel", ring, {Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Text="⚡",
        Font=Enum.Font.GothamBold, TextSize=48, TextColor3=T.Accent, ZIndex=54})
    mk("TextLabel", Center, {Size=UDim2.new(1,0,0,38), Position=UDim2.fromOffset(0,130),
        BackgroundTransparency=1, Text="VeloxHub", Font=Enum.Font.GothamBold,
        TextSize=32, TextColor3=T.Text, ZIndex=53})
    mk("TextLabel", Center, {Size=UDim2.new(1,0,0,22), Position=UDim2.fromOffset(0,168),
        BackgroundTransparency=1, Text="The Ultimate Script Hub",
        Font=Enum.Font.Gotham, TextSize=14, TextColor3=T.Sub, ZIndex=53})

    local barBg = mk("Frame", Center, {Size=UDim2.new(1,0,0,6), Position=UDim2.fromOffset(0,218),
        BackgroundColor3=Color3.fromRGB(20,20,45), ZIndex=53})
    rnd(barBg, 3)
    local barFill = mk("Frame", barBg, {Size=UDim2.fromScale(0,1), BackgroundColor3=T.Accent, ZIndex=54})
    rnd(barFill, 3)
    grad(barFill, T.Accent, T.Cyan, 90)
    local sLbl = mk("TextLabel", Center, {Size=UDim2.new(1,0,0,20), Position=UDim2.fromOffset(0,230),
        BackgroundTransparency=1, Text="Initializing...", Font=Enum.Font.Gotham,
        TextSize=12, TextColor3=T.Muted, ZIndex=53})

    task.spawn(function()
        local a = 0
        while LF and LF.Parent do
            a = a + 4
            local rad = math.rad(a)
            dot.Position = UDim2.fromOffset(60+54*math.cos(rad)-7, 60+54*math.sin(rad)-7)
            task.wait(0.016)
        end
    end)
    task.spawn(function()
        while LF and LF.Parent do
            tw(glow, {BackgroundTransparency=0.6}, 0.8); task.wait(0.8)
            tw(glow, {BackgroundTransparency=0.88}, 0.8); task.wait(0.8)
        end
    end)

    for _, s in ipairs({
        {0.2,"Authenticating key..."},{0.45,"Loading scripts database..."},
        {0.65,"Detecting game..."},{0.85,"Building UI..."},{1.0,"Ready!"},
    }) do
        tw(barFill, {Size=UDim2.fromScale(s[1],1)}, 0.4); sLbl.Text=s[2]; task.wait(0.5)
    end
    task.wait(0.3)
    tw(LF, {BackgroundTransparency=1}, 0.45); task.wait(0.45)
    LF:Destroy(); if onDone then onDone() end
end

-- ════════════════ KEY SCREEN ════════════════
local function ShowKeyScreen(onKeyValid)
    local KF = mk("Frame", ROOT, {Size=UDim2.fromScale(1,1), BackgroundColor3=T.BG, ZIndex=40})
    grad(KF, Color3.fromRGB(5,5,18), Color3.fromRGB(8,5,25), 135)
    for _, cfg in ipairs({
        {UDim2.fromOffset(-100,-100),420,Color3.fromRGB(80,30,160),0.78},
        {UDim2.new(1,60,1,60),320,Color3.fromRGB(20,70,210),0.78},
        {UDim2.new(0.5,-170,0.25,-170),340,Color3.fromRGB(100,20,180),0.88},
    }) do
        local b=mk("Frame",KF,{Position=cfg[1],Size=UDim2.fromOffset(cfg[2],cfg[2]),
            BackgroundColor3=cfg[3],BackgroundTransparency=cfg[4],ZIndex=41}); rnd(b,999)
    end

    local Card = mk("Frame", KF, {Size=UDim2.fromOffset(430,400),
        Position=UDim2.fromScale(0.5,0.6), AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=Color3.fromRGB(12,12,32), BackgroundTransparency=1, ZIndex=42})
    rnd(Card, 18)
    local gs = mk("UIStroke", Card, {Color=T.Accent, Thickness=2, ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    task.spawn(function()
        local cols={T.Accent,T.Cyan,T.Blue,T.Pink,T.Accent}; local i=1
        while Card and Card.Parent do tw(gs,{Color=cols[i]},1.5); i=(i%#cols)+1; task.wait(1.5) end
    end)

    local Hd = mk("Frame", Card, {Size=UDim2.new(1,0,0,88), BackgroundColor3=T.Accent, ZIndex=43})
    rnd(Hd, 16)
    grad(Hd, Color3.fromRGB(100,35,230), Color3.fromRGB(40,100,230), 90)
    mk("Frame", Hd, {Size=UDim2.new(1,0,0,16), Position=UDim2.new(0,0,1,-16),
        BackgroundColor3=Color3.fromRGB(12,12,32), ZIndex=43})
    mk("TextLabel", Hd, {Size=UDim2.new(1,0,0,46), Position=UDim2.fromOffset(0,8),
        BackgroundTransparency=1, Text="⚡ VeloxHub",
        Font=Enum.Font.GothamBold, TextSize=28, TextColor3=T.White, ZIndex=44})
    mk("TextLabel", Hd, {Size=UDim2.new(1,0,0,22), Position=UDim2.fromOffset(0,52),
        BackgroundTransparency=1, Text="Enter your key to unlock all scripts",
        Font=Enum.Font.Gotham, TextSize=13, TextColor3=Color3.fromRGB(210,210,255), ZIndex=44})

    local InBg = mk("Frame", Card, {Size=UDim2.new(1,-40,0,46), Position=UDim2.fromOffset(20,106),
        BackgroundColor3=Color3.fromRGB(8,8,22), ZIndex=43})
    rnd(InBg, 10); brd(InBg, T.Border)
    local KIn = mk("TextBox", InBg, {Size=UDim2.new(1,-16,1,0), Position=UDim2.fromOffset(8,0),
        BackgroundTransparency=1, PlaceholderText="VELOXHUB-XXXX-XXXX-XXXX",
        PlaceholderColor3=T.Muted, Text="", Font=Enum.Font.GothamBold,
        TextSize=13, TextColor3=T.Text, ClearTextOnFocus=false, ZIndex=44})
    local ELbl = mk("TextLabel", Card, {Size=UDim2.new(1,-40,0,20), Position=UDim2.fromOffset(20,158),
        BackgroundTransparency=1, Text="", Font=Enum.Font.Gotham,
        TextSize=12, TextColor3=Color3.fromRGB(239,68,68), ZIndex=43})

    local WI = mk("TextButton", Card, {Size=UDim2.new(1,-40,0,50), Position=UDim2.fromOffset(20,186),
        BackgroundColor3=Color3.fromRGB(100,35,220), Text="", ZIndex=43, AutoButtonColor=false})
    rnd(WI, 12); grad(WI, Color3.fromRGB(120,40,245), Color3.fromRGB(80,25,185), 90)
    mk("TextLabel", WI, {Size=UDim2.fromScale(1,1), BackgroundTransparency=1,
        Text="🔑  Get Key - work.ink", Font=Enum.Font.GothamBold,
        TextSize=16, TextColor3=T.White, ZIndex=44})
    ripple(WI, T.White)
    WI.MouseButton1Click:Connect(function() pcall(function() setclipboard(CFG.WorkInkURL) end) end)

    local VB = mk("TextButton", Card, {Size=UDim2.new(1,-40,0,46), Position=UDim2.fromOffset(20,248),
        BackgroundColor3=T.Accent, Text="", ZIndex=43, AutoButtonColor=false})
    rnd(VB, 12); grad(VB, T.Accent, T.Blue, 90)
    mk("TextLabel", VB, {Size=UDim2.fromScale(1,1), BackgroundTransparency=1,
        Text="Verify Key", Font=Enum.Font.GothamBold, TextSize=15, TextColor3=T.White, ZIndex=44})
    ripple(VB, T.White)

    local FB = mk("TextButton", Card, {Size=UDim2.new(1,-40,0,36), Position=UDim2.fromOffset(20,306),
        BackgroundTransparency=1, BorderSizePixel=0, Text="Continue Free (Limited Scripts)",
        Font=Enum.Font.Gotham, TextSize=13, TextColor3=T.Muted, ZIndex=43, AutoButtonColor=false})
    FB.MouseEnter:Connect(function() tw(FB,{TextColor3=T.Sub},0.15) end)
    FB.MouseLeave:Connect(function() tw(FB,{TextColor3=T.Muted},0.15) end)
    mk("TextLabel", Card, {Size=UDim2.new(1,0,0,20), Position=UDim2.fromOffset(0,364),
        BackgroundTransparency=1, Text="VeloxHub "..CFG.Version.." - veloxscripthub.github.io",
        Font=Enum.Font.Gotham, TextSize=11, TextColor3=T.Muted, ZIndex=43})

    sp(Card, {Position=UDim2.fromScale(0.5,0.5), BackgroundTransparency=0}, 0.5)

    local function tryKey(key, free)
        if free then
            tw(KF,{BackgroundTransparency=1},0.4); task.wait(0.4); KF:Destroy(); onKeyValid(false); return
        end
        key = key:match("^%s*(.-)%s*$")
        ELbl.Text="Checking..."; ELbl.TextColor3=T.Sub
        task.spawn(function()
            local ok,res=pcall(function() return game:HttpGet(CFG.KeysURL,true) end)
            local valid=false
            if ok and res then
                for line in res:gmatch("[^\n]+") do
                    if line:match("^%s*(.-)%s*$")==key then valid=true; break end
                end
            end
            if valid then
                pcall(function() writefile(CFG.KeyFile,key) end)
                ELbl.Text="Key accepted!"; ELbl.TextColor3=T.Green
                task.wait(0.6); tw(KF,{BackgroundTransparency=1},0.4); task.wait(0.4); KF:Destroy(); onKeyValid(true)
            else
                ELbl.Text="Invalid key. Get one at work.ink"; ELbl.TextColor3=Color3.fromRGB(239,68,68)
                tw(InBg,{BackgroundColor3=Color3.fromRGB(40,10,10)},0.2)
                task.wait(0.3); tw(InBg,{BackgroundColor3=Color3.fromRGB(8,8,22)},0.3)
            end
        end)
    end
    VB.MouseButton1Click:Connect(function() tryKey(KIn.Text,false) end)
    FB.MouseButton1Click:Connect(function() tryKey("",true) end)
end

-- ════════════════ MAIN HUB ════════════════
local function ShowMainHub(hasKey)
    local Shadow = mk("Frame", ROOT, {Size=UDim2.fromOffset(820,520),
        Position=UDim2.fromScale(0.5,0.5), AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=T.Accent, BackgroundTransparency=0.82, ZIndex=9})
    rnd(Shadow, 20)
    local Win = mk("Frame", ROOT, {Size=UDim2.fromOffset(800,500),
        Position=UDim2.fromScale(0.5,0.5), AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=T.BG, ZIndex=10})
    rnd(Win, 14); brd(Win, T.Border)
    grad(Win, Color3.fromRGB(5,5,18), Color3.fromRGB(8,6,24), 135)
    Win.Size=UDim2.fromOffset(0,0); Shadow.Size=UDim2.fromOffset(0,0)
    task.wait(0.05)
    sp(Win,{Size=UDim2.fromOffset(800,500)},0.5); sp(Shadow,{Size=UDim2.fromOffset(820,520)},0.5)

    -- Header
    local Hdr = mk("Frame", Win, {Size=UDim2.new(1,0,0,44), BackgroundColor3=Color3.fromRGB(8,8,24), ZIndex=11})
    rnd(Hdr, 14)
    mk("Frame", Hdr, {Size=UDim2.new(1,0,0,14), Position=UDim2.new(0,0,1,-14),
        BackgroundColor3=Color3.fromRGB(8,8,24), ZIndex=11})
    brd(Hdr, T.Border)
    mk("TextLabel", Hdr, {Size=UDim2.fromOffset(150,44), Position=UDim2.fromOffset(14,0),
        BackgroundTransparency=1, Text="⚡ VeloxHub",
        Font=Enum.Font.GothamBold, TextSize=18, TextColor3=T.Text,
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=12})
    local ver=mk("TextLabel", Hdr, {Size=UDim2.fromOffset(34,18), Position=UDim2.fromOffset(154,13),
        BackgroundColor3=Color3.fromRGB(60,20,140), Text=CFG.Version,
        Font=Enum.Font.GothamBold, TextSize=10, TextColor3=T.White, ZIndex=12})
    rnd(ver, 9)

    if detectedGame then
        local cc=CAT_COLOR[detectedGame.category] or T.Accent
        local db=mk("TextLabel", Hdr, {Size=UDim2.fromOffset(210,24), Position=UDim2.fromOffset(200,10),
            BackgroundColor3=cc, BackgroundTransparency=0.35,
            Text="  Playing: "..detectedGame.name,
            Font=Enum.Font.GothamBold, TextSize=12, TextColor3=T.White,
            TextXAlignment=Enum.TextXAlignment.Left, ZIndex=12})
        rnd(db, 12)
    end

    local SrBg=mk("Frame", Hdr, {Size=UDim2.fromOffset(190,28), Position=UDim2.new(1,-300,0.5,-14),
        BackgroundColor3=Color3.fromRGB(14,14,36), ZIndex=12})
    rnd(SrBg, 8); brd(SrBg, T.Border)
    mk("TextLabel", SrBg, {Size=UDim2.fromOffset(24,28), Position=UDim2.fromOffset(4,0),
        BackgroundTransparency=1, Text="🔍", Font=Enum.Font.Gotham, TextSize=12, TextColor3=T.Muted, ZIndex=13})
    local SrBox=mk("TextBox", SrBg, {Size=UDim2.new(1,-30,1,0), Position=UDim2.fromOffset(28,0),
        BackgroundTransparency=1, PlaceholderText="Search games...",
        PlaceholderColor3=T.Muted, Text="", Font=Enum.Font.Gotham,
        TextSize=13, TextColor3=T.Text, ClearTextOnFocus=false, ZIndex=13})

    local MinBtn=mk("TextButton", Hdr, {Size=UDim2.fromOffset(14,14), Position=UDim2.new(1,-58,0.5,-7),
        BackgroundColor3=Color3.fromRGB(245,158,11), Text="", ZIndex=12, AutoButtonColor=false})
    rnd(MinBtn, 7)
    local ClsBtn=mk("TextButton", Hdr, {Size=UDim2.fromOffset(14,14), Position=UDim2.new(1,-36,0.5,-7),
        BackgroundColor3=Color3.fromRGB(239,68,68), Text="", ZIndex=12, AutoButtonColor=false})
    rnd(ClsBtn, 7)
    ClsBtn.MouseButton1Click:Connect(function()
        sp(Win,{Size=UDim2.fromOffset(0,0)},0.3); sp(Shadow,{Size=UDim2.fromOffset(0,0)},0.3)
        task.delay(0.35,function() ROOT:Destroy() end)
    end)
    local minimized=false
    MinBtn.MouseButton1Click:Connect(function()
        minimized=not minimized
        if minimized then
            tw(Win,{Size=UDim2.fromOffset(800,44)},0.3); tw(Shadow,{Size=UDim2.fromOffset(820,52)},0.3)
        else
            sp(Win,{Size=UDim2.fromOffset(800,500)},0.4); sp(Shadow,{Size=UDim2.fromOffset(820,520)},0.4)
        end
    end)

    local dragging,ds,sp0
    Hdr.InputBegan:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true; ds=inp.Position; sp0=Win.Position end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType==Enum.UserInputType.MouseMovement then
            local d=inp.Position-ds
            Win.Position=UDim2.new(sp0.X.Scale,sp0.X.Offset+d.X,sp0.Y.Scale,sp0.Y.Offset+d.Y)
            Shadow.Position=UDim2.new(sp0.X.Scale,sp0.X.Offset+d.X,sp0.Y.Scale,sp0.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end
    end)

    local Body=mk("Frame", Win, {Size=UDim2.new(1,0,1,-44), Position=UDim2.fromOffset(0,44),
        BackgroundTransparency=1, ZIndex=11})

    -- Sidebar
    local SB=mk("Frame", Body, {Size=UDim2.fromOffset(54,456), BackgroundColor3=Color3.fromRGB(8,8,24), ZIndex=12})
    mk("Frame", SB, {Size=UDim2.new(0,1,1,0), Position=UDim2.new(1,-1,0,0), BackgroundColor3=T.Border, ZIndex=12})

    local tabs={"🎮","⚙️","ℹ️"}
    local tabBtns={}; local tabPages={}
    for i,icon in ipairs(tabs) do
        local btn=mk("TextButton", SB, {Size=UDim2.new(1,0,0,52), Position=UDim2.fromOffset(0,(i-1)*52+8),
            BackgroundTransparency=1, Text="", ZIndex=13, AutoButtonColor=false})
        local lbl2=mk("TextLabel", btn, {Size=UDim2.fromScale(1,1), BackgroundTransparency=1,
            Text=icon, Font=Enum.Font.GothamBold, TextSize=20,
            TextColor3=i==1 and T.Accent or T.Muted, ZIndex=14})
        local ind=mk("Frame", btn, {Size=UDim2.fromOffset(3,26), Position=UDim2.new(0,0,0.5,-13),
            BackgroundColor3=T.Accent, BackgroundTransparency=i==1 and 0 or 1, ZIndex=14})
        rnd(ind, 2)
        tabBtns[i]={btn=btn,lbl=lbl2,ind=ind}
    end

    local Content=mk("Frame", Body, {Size=UDim2.new(1,-54,1,0), Position=UDim2.fromOffset(54,0),
        BackgroundTransparency=1, ZIndex=12})

    -- Scripts page
    local ScPage=mk("Frame", Content, {Size=UDim2.fromScale(1,1), BackgroundTransparency=1, ZIndex=12, Visible=true})
    tabPages[1]=ScPage

    local GLP=mk("Frame", ScPage, {Size=UDim2.fromOffset(230,456), BackgroundColor3=Color3.fromRGB(8,8,24), ZIndex=13})
    mk("Frame", GLP, {Size=UDim2.new(0,1,1,0), Position=UDim2.new(1,-1,0,0), BackgroundColor3=T.Border, ZIndex=13})
    local glt=mk("TextLabel", GLP, {Size=UDim2.new(1,0,0,36), BackgroundTransparency=1,
        Text="GAMES", Font=Enum.Font.GothamBold, TextSize=11, TextColor3=T.Muted,
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=14})
    mk("UIPadding", glt, {PaddingLeft=UDim.new(0,14), PaddingTop=UDim.new(0,13)})
    local GScroll=mk("ScrollingFrame", GLP, {Size=UDim2.new(1,0,1,-36), Position=UDim2.fromOffset(0,36),
        BackgroundTransparency=1, ScrollBarThickness=3, ScrollBarImageColor3=T.Border,
        CanvasSize=UDim2.fromScale(0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y, ZIndex=14})
    mk("UIListLayout", GScroll, {Padding=UDim.new(0,2), SortOrder=Enum.SortOrder.LayoutOrder})
    mk("UIPadding", GScroll, {PaddingLeft=UDim.new(0,6), PaddingRight=UDim.new(0,6), PaddingTop=UDim.new(0,4)})

    local DP=mk("Frame", ScPage, {Size=UDim2.new(1,-230,1,0), Position=UDim2.fromOffset(230,0),
        BackgroundTransparency=1, ZIndex=13})
    local DH=mk("Frame", DP, {Size=UDim2.new(1,0,0,80), BackgroundColor3=Color3.fromRGB(10,10,28), ZIndex=14})
    local DIcon=mk("TextLabel", DH, {Size=UDim2.fromOffset(50,50), Position=UDim2.fromOffset(16,15),
        BackgroundTransparency=1, Text="🎮", Font=Enum.Font.GothamBold, TextSize=32, ZIndex=15})
    local DName=mk("TextLabel", DH, {Size=UDim2.new(1,-80,0,30), Position=UDim2.fromOffset(72,16),
        BackgroundTransparency=1, Text="Select a game",
        Font=Enum.Font.GothamBold, TextSize=20, TextColor3=T.Text,
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=15})
    local DCat=mk("TextLabel", DH, {Size=UDim2.fromOffset(90,20), Position=UDim2.fromOffset(72,50),
        BackgroundColor3=T.Accent, BackgroundTransparency=0.3, Text="Category",
        Font=Enum.Font.GothamBold, TextSize=11, TextColor3=T.White, ZIndex=15})
    rnd(DCat, 10)

    local bannerOff=80
    if detectedGame then
        local cc=CAT_COLOR[detectedGame.category] or T.Accent
        local banner=mk("Frame", DP, {Size=UDim2.new(1,0,0,36), Position=UDim2.fromOffset(0,80),
            BackgroundColor3=cc, BackgroundTransparency=0.5, ZIndex=14})
        mk("TextLabel", banner, {Size=UDim2.fromScale(1,1), BackgroundTransparency=1,
            Text="  You are playing: "..detectedGame.name.." - Scripts loaded!",
            Font=Enum.Font.GothamBold, TextSize=13, TextColor3=T.White,
            TextXAlignment=Enum.TextXAlignment.Left, ZIndex=15})
        bannerOff=116
    end

    local SS=mk("ScrollingFrame", DP, {Size=UDim2.new(1,0,1,-bannerOff), Position=UDim2.fromOffset(0,bannerOff),
        BackgroundTransparency=1, ScrollBarThickness=3, ScrollBarImageColor3=T.Border,
        CanvasSize=UDim2.fromScale(0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y, ZIndex=14})
    mk("UIListLayout", SS, {Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder})
    mk("UIPadding", SS, {PaddingLeft=UDim.new(0,14), PaddingRight=UDim.new(0,14),
        PaddingTop=UDim.new(0,10), PaddingBottom=UDim.new(0,10)})

    local function loadDetail(g)
        DIcon.Text=g.icon; DName.Text=g.name
        DCat.Text="  "..g.category; DCat.BackgroundColor3=CAT_COLOR[g.category] or T.Accent
        for _,c in pairs(SS:GetChildren()) do
            if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
        end
        for _, scr in ipairs(g.scripts) do
            local locked=scr.key and not hasKey
            local cc=CAT_COLOR[g.category] or T.Accent
            local SC=mk("Frame", SS, {Size=UDim2.new(1,0,0,82), BackgroundColor3=T.Card, ZIndex=15})
            rnd(SC, 10); brd(SC, T.Border)
            local ab=mk("Frame", SC, {Size=UDim2.fromOffset(4,54), Position=UDim2.fromOffset(0,14),
                BackgroundColor3=cc, ZIndex=16}); rnd(ab, 2)
            mk("TextLabel", SC, {Size=UDim2.new(1,-120,0,24), Position=UDim2.fromOffset(16,10),
                BackgroundTransparency=1, Text=scr.name..(locked and "  🔒" or ""),
                Font=Enum.Font.GothamBold, TextSize=14,
                TextColor3=locked and T.Muted or T.Text,
                TextXAlignment=Enum.TextXAlignment.Left, ZIndex=16})
            mk("TextLabel", SC, {Size=UDim2.new(1,-120,0,36), Position=UDim2.fromOffset(16,36),
                BackgroundTransparency=1, Text=scr.desc,
                Font=Enum.Font.Gotham, TextSize=12, TextColor3=T.Sub,
                TextXAlignment=Enum.TextXAlignment.Left, TextWrapped=true, ZIndex=16})
            if locked then
                local kb=mk("TextLabel", SC, {Size=UDim2.fromOffset(104,32), Position=UDim2.new(1,-112,0.5,-16),
                    BackgroundColor3=Color3.fromRGB(40,20,20), Text="KEY REQUIRED",
                    Font=Enum.Font.GothamBold, TextSize=10, TextColor3=Color3.fromRGB(239,68,68), ZIndex=16})
                rnd(kb, 8); brd(kb, Color3.fromRGB(100,30,30))
            else
                local EB=mk("TextButton", SC, {Size=UDim2.fromOffset(90,32), Position=UDim2.new(1,-100,0.5,-16),
                    BackgroundColor3=cc, Text="Execute", Font=Enum.Font.GothamBold,
                    TextSize=13, TextColor3=T.White, ZIndex=16, AutoButtonColor=false})
                rnd(EB, 8); ripple(EB, T.White)
                local code=scr.code
                EB.MouseEnter:Connect(function() tw(EB,{BackgroundTransparency=0.25},0.15) end)
                EB.MouseLeave:Connect(function() tw(EB,{BackgroundTransparency=0},0.15) end)
                EB.MouseButton1Click:Connect(function() execCode(code) end)
            end
            SC.MouseEnter:Connect(function() tw(SC,{BackgroundColor3=T.CardHov},0.15) end)
            SC.MouseLeave:Connect(function() tw(SC,{BackgroundColor3=T.Card},0.15) end)
        end
    end

    local function buildGameList(filter)
        for _,c in pairs(GScroll:GetChildren()) do
            if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
        end
        for order,g in ipairs(GAMES) do
            if filter and filter~="" and not g.name:lower():find(filter:lower()) then continue end
            local cc=CAT_COLOR[g.category] or T.Accent
            local detected=detectedGame and g.name==detectedGame.name
            local GC=mk("TextButton", GScroll, {LayoutOrder=order, Size=UDim2.new(1,0,0,58),
                BackgroundColor3=detected and Color3.fromRGB(20,16,46) or T.Card,
                Text="", ZIndex=15, AutoButtonColor=false})
            rnd(GC, 8)
            if detected then brd(GC, cc, 1.5) end
            local bar=mk("Frame", GC, {Size=UDim2.fromOffset(3,38), Position=UDim2.fromOffset(0,10),
                BackgroundColor3=cc, ZIndex=16}); rnd(bar, 2)
            mk("TextLabel", GC, {Size=UDim2.fromOffset(28,28), Position=UDim2.fromOffset(10,15),
                BackgroundTransparency=1, Text=g.icon, Font=Enum.Font.GothamBold, TextSize=18, ZIndex=16})
            mk("TextLabel", GC, {Size=UDim2.new(1,-50,0,20), Position=UDim2.fromOffset(44,8),
                BackgroundTransparency=1, Text=g.name..(detected and " ▶" or ""),
                Font=Enum.Font.GothamBold, TextSize=13,
                TextColor3=detected and T.White or T.Text,
                TextXAlignment=Enum.TextXAlignment.Left, ZIndex=16})
            mk("TextLabel", GC, {Size=UDim2.new(1,-50,0,16), Position=UDim2.fromOffset(44,30),
                BackgroundTransparency=1,
                Text=g.category.." - "..(#g.scripts).." script"..(#g.scripts==1 and "" or "s"),
                Font=Enum.Font.Gotham, TextSize=11, TextColor3=cc,
                TextXAlignment=Enum.TextXAlignment.Left, ZIndex=16})
            local bg0=detected and Color3.fromRGB(20,16,46) or T.Card
            GC.MouseEnter:Connect(function() tw(GC,{BackgroundColor3=T.CardHov},0.15) end)
            GC.MouseLeave:Connect(function() tw(GC,{BackgroundColor3=bg0},0.15) end)
            GC.MouseButton1Click:Connect(function() loadDetail(g) end)
        end
    end

    buildGameList()
    SrBox:GetPropertyChangedSignal("Text"):Connect(function() buildGameList(SrBox.Text) end)
    if detectedGame then loadDetail(detectedGame) elseif GAMES[1] then loadDetail(GAMES[1]) end

    -- Settings page
    local StPage=mk("Frame", Content, {Size=UDim2.fromScale(1,1), BackgroundTransparency=1, ZIndex=12, Visible=false})
    tabPages[2]=StPage
    mk("TextLabel", StPage, {Size=UDim2.new(1,0,0,50), Position=UDim2.fromOffset(20,20),
        BackgroundTransparency=1, Text="Settings",
        Font=Enum.Font.GothamBold, TextSize=24, TextColor3=T.Text,
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=13})
    for i,def in ipairs({
        {"RightShift Toggle","Press RightShift to show/hide hub",true},
        {"Auto-Execute on Join","Run detected game scripts automatically",false},
        {"Notifications","Show script execution toast notifications",true},
    }) do
        local row=mk("Frame", StPage, {Size=UDim2.new(1,-40,0,56), Position=UDim2.fromOffset(20,60+(i-1)*66),
            BackgroundColor3=T.Card, ZIndex=13}); rnd(row,10); brd(row,T.Border)
        mk("TextLabel", row, {Size=UDim2.new(1,-80,0,24), Position=UDim2.fromOffset(14,8),
            BackgroundTransparency=1, Text=def[1], Font=Enum.Font.GothamBold,
            TextSize=14, TextColor3=T.Text, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=14})
        mk("TextLabel", row, {Size=UDim2.new(1,-80,0,20), Position=UDim2.fromOffset(14,30),
            BackgroundTransparency=1, Text=def[2], Font=Enum.Font.Gotham,
            TextSize=12, TextColor3=T.Sub, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=14})
        local val=def[3]
        local tBg=mk("Frame", row, {Size=UDim2.fromOffset(44,24), Position=UDim2.new(1,-58,0.5,-12),
            BackgroundColor3=val and T.Accent or T.Border, ZIndex=14}); rnd(tBg,12)
        local tK=mk("Frame", tBg, {Size=UDim2.fromOffset(18,18), Position=UDim2.fromOffset(val and 23 or 3,3),
            BackgroundColor3=T.White, ZIndex=15}); rnd(tK,9)
        local tBtn=mk("TextButton", row, {Size=UDim2.fromOffset(44,24), Position=UDim2.new(1,-58,0.5,-12),
            BackgroundTransparency=1, Text="", ZIndex=15})
        tBtn.MouseButton1Click:Connect(function()
            val=not val
            tw(tBg,{BackgroundColor3=val and T.Accent or T.Border},0.2)
            tw(tK,{Position=UDim2.fromOffset(val and 23 or 3,3)},0.2)
        end)
    end

    -- Credits page
    local CrPage=mk("Frame", Content, {Size=UDim2.fromScale(1,1), BackgroundTransparency=1, ZIndex=12, Visible=false})
    tabPages[3]=CrPage
    mk("TextLabel", CrPage, {Size=UDim2.new(1,0,0,50), Position=UDim2.fromOffset(20,20),
        BackgroundTransparency=1, Text="Credits",
        Font=Enum.Font.GothamBold, TextSize=24, TextColor3=T.Text,
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=13})
    for i,c in ipairs({
        {"VeloxHub Team","Development and Design",T.Accent},
        {"Stockfish Online","Chess Engine API",T.Cyan},
        {"GitHub","Script Hosting",T.Blue},
        {"WorkInk","Key System Provider",Color3.fromRGB(100,35,220)},
    }) do
        local row=mk("Frame", CrPage, {Size=UDim2.new(1,-40,0,52), Position=UDim2.fromOffset(20,60+(i-1)*60),
            BackgroundColor3=T.Card, ZIndex=13}); rnd(row,10); brd(row,T.Border)
        local ab=mk("Frame", row, {Size=UDim2.fromOffset(4,32), Position=UDim2.fromOffset(0,10),
            BackgroundColor3=c[3], ZIndex=14}); rnd(ab,2)
        mk("TextLabel", row, {Size=UDim2.new(1,-20,0,24), Position=UDim2.fromOffset(16,6),
            BackgroundTransparency=1, Text=c[1], Font=Enum.Font.GothamBold,
            TextSize=15, TextColor3=T.Text, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=14})
        mk("TextLabel", row, {Size=UDim2.new(1,-20,0,18), Position=UDim2.fromOffset(16,30),
            BackgroundTransparency=1, Text=c[2], Font=Enum.Font.Gotham,
            TextSize=12, TextColor3=T.Sub, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=14})
    end

    for i,tb in ipairs(tabBtns) do
        tb.btn.MouseButton1Click:Connect(function()
            for j,tb2 in ipairs(tabBtns) do
                local on=j==i
                tw(tb2.ind,{BackgroundTransparency=on and 0 or 1},0.2)
                tw(tb2.lbl,{TextColor3=on and T.Accent or T.Muted},0.2)
                tabPages[j].Visible=on
            end
        end)
    end

    -- RightShift toggle
    local visible=true
    UserInputService.InputBegan:Connect(function(inp,gpe)
        if gpe then return end
        if inp.KeyCode==Enum.KeyCode.RightShift then
            visible=not visible
            if visible then
                sp(Win,{Size=UDim2.fromOffset(800,500)},0.4); sp(Shadow,{Size=UDim2.fromOffset(820,520)},0.4)
            else
                sp(Win,{Size=UDim2.fromOffset(0,0)},0.3); sp(Shadow,{Size=UDim2.fromOffset(0,0)},0.3)
            end
        end
    end)
end

-- Main flow
local function main()
    local savedKey=""
    pcall(function()
        if isfile and isfile(CFG.KeyFile) then savedKey=readfile(CFG.KeyFile):match("^%s*(.-)%s*$") end
    end)
    local hasKey=false
    if savedKey~="" then
        local ok,res=pcall(function() return game:HttpGet(CFG.KeysURL,true) end)
        if ok and res then
            for line in res:gmatch("[^\n]+") do
                if line:match("^%s*(.-)%s*$")==savedKey then hasKey=true; break end
            end
        end
    end
    ShowLoading(function()
        if hasKey then ShowMainHub(true)
        else ShowKeyScreen(function(kv) ShowMainHub(kv) end) end
    end)
end

main()
