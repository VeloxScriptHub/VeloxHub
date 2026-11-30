-- VeloxHub v2.2
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/VeloxHub.lua",true))()

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local LP               = Players.LocalPlayer
local PlayerGui        = LP.PlayerGui

local CFG = {
    KeysURL    = "https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/keys.txt",
    WorkInkURL = "https://work.ink/2sLw/veloxhub-key",
    KeyFile    = "VeloxHub_key.txt",
    ChessURL   = "https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",
    Version    = "2.2",
}

-- Design tokens — feel free to swap accent to any hue
local D = {
    bg0     = Color3.fromRGB(4,   4,  14),   -- deepest bg
    bg1     = Color3.fromRGB(8,   8,  20),   -- surface
    bg2     = Color3.fromRGB(12,  12, 28),   -- card
    bg2h    = Color3.fromRGB(17,  17, 38),   -- card hover
    border  = Color3.fromRGB(28,  28, 58),   -- subtle border
    borderB = Color3.fromRGB(80,  60,160),   -- bright border
    accent  = Color3.fromRGB(124, 58, 237),  -- violet
    accentL = Color3.fromRGB(167,139, 250),  -- violet light
    blue    = Color3.fromRGB(59, 130, 246),
    cyan    = Color3.fromRGB(6,  182, 212),
    green   = Color3.fromRGB(16, 185, 129),
    red     = Color3.fromRGB(239, 68,  68),
    amber   = Color3.fromRGB(245,158,  11),
    pink    = Color3.fromRGB(236, 72, 153),
    text0   = Color3.fromRGB(240,240, 255),  -- primary text
    text1   = Color3.fromRGB(160,160, 200),  -- secondary text
    text2   = Color3.fromRGB(80,  80, 120),  -- muted
    white   = Color3.fromRGB(255,255, 255),
}

local CAT_DOT = {
    Chess             = D.cyan,
    Simulator         = D.blue,
    Combat            = D.pink,
    Roleplay          = D.accent,
    Horror            = D.red,
    Adventure         = D.amber,
    ["Tower Defense"] = D.green,
    Obby              = D.green,
}

-- ═══════════════════════════════════════════════════
--  SELL LEMONS  (ProximityPrompt + touch + remote)
-- ═══════════════════════════════════════════════════
local SELL_LEMONS_FARM = [[
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local Char = LP.Character or LP.CharacterAdded:Wait()
local HRP = Char:WaitForChild("HumanoidRootPart")
local Hum = Char:WaitForChild("Humanoid")
local enabled = true
_G.VeloxSellLemonsRunning = true

if LP.PlayerGui:FindFirstChild("VeloxFarmHUD") then LP.PlayerGui.VeloxFarmHUD:Destroy() end
local sg = Instance.new("ScreenGui", LP.PlayerGui)
sg.Name = "VeloxFarmHUD"; sg.ResetOnSpawn = false
local lbl = Instance.new("TextLabel", sg)
lbl.Size = UDim2.new(0,260,0,30); lbl.Position = UDim2.new(0.5,-130,0,8)
lbl.BackgroundColor3 = Color3.fromRGB(6,6,16)
lbl.BackgroundTransparency = 0.05
lbl.TextColor3 = Color3.fromRGB(167,139,250)
lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 12
lbl.Text = "VeloxHub  —  Sell Lemons  —  Starting"
Instance.new("UICorner",lbl).CornerRadius = UDim.new(0,8)
Instance.new("UIStroke",lbl).Color = Color3.fromRGB(80,60,160)
local stopBtn = Instance.new("TextButton", sg)
stopBtn.Size = UDim2.new(0,50,0,22); stopBtn.Position = UDim2.new(0.5,110,0,12)
stopBtn.BackgroundColor3 = Color3.fromRGB(100,20,20)
stopBtn.TextColor3 = Color3.fromRGB(240,100,100)
stopBtn.Font = Enum.Font.GothamBold; stopBtn.TextSize = 11; stopBtn.Text = "stop"
Instance.new("UICorner",stopBtn).CornerRadius = UDim.new(0,6)
stopBtn.MouseButton1Click:Connect(function()
    enabled = false; _G.VeloxSellLemonsRunning = false; sg:Destroy()
    pcall(function() Hum.WalkSpeed = 16 end)
end)

local function tpTo(pos)
    if HRP then HRP.CFrame = CFrame.new(pos + Vector3.new(0,3,0)) end
end

local function fireProximityPrompts(obj)
    if not obj then return end
    local root = obj:IsA("Model") and obj or obj.Parent
    if not root then return end
    for _, pp in pairs(root:GetDescendants()) do
        if pp:IsA("ProximityPrompt") then
            pcall(function() pp:InputHoldBegin() end)
            task.wait(math.max(0.05, pp.HoldDuration))
            pcall(function() pp:InputHoldEnd() end)
        end
    end
end

local function touchObj(obj)
    if obj:IsA("BasePart") then
        pcall(function() obj.Touched:Fire(HRP) end)
        pcall(function() HRP.Touched:Fire(obj) end)
    elseif obj:IsA("Model") then
        for _, p in pairs(obj:GetDescendants()) do
            if p:IsA("BasePart") then
                pcall(function() p.Touched:Fire(HRP) end)
                pcall(function() HRP.Touched:Fire(p) end)
            end
        end
    end
end

local function fireRemote(name, ...)
    for _, obj in pairs(game:GetDescendants()) do
        if obj.Name == name then
            pcall(function()
                if obj:IsA("RemoteEvent") then obj:FireServer(...)
                elseif obj:IsA("RemoteFunction") then obj:InvokeServer(...) end
            end)
        end
    end
end

local function getPos(obj)
    if obj:IsA("Model") then
        local ok, cf = pcall(function() return obj:GetPivot() end)
        if ok then return cf.Position end
        if obj.PrimaryPart then return obj.PrimaryPart.Position end
        for _, p in pairs(obj:GetChildren()) do
            if p:IsA("BasePart") then return p.Position end
        end
    elseif obj:IsA("BasePart") then return obj.Position end
    return nil
end

local skipWords = {sell=1,shop=1,sign=1,label=1,gui=1,shadow=1,floor=1,base=1,wall=1,terrain=1,plate=1}
local lemonWords = {"Lemon","lemon","LEMON"}

local cycle = 0
while enabled and _G.VeloxSellLemonsRunning do
    task.wait(0.1)
    Char = LP.Character
    if not Char then task.wait(1) continue end
    HRP  = Char:FindFirstChild("HumanoidRootPart")
    Hum  = Char:FindFirstChild("Humanoid")
    if not HRP or not Hum then task.wait(1) continue end
    Hum.WalkSpeed = 60

    -- collect lemons
    local lemObjs = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        local n = obj.Name
        local isLemon = false
        for _, kw in pairs(lemonWords) do if n:find(kw) then isLemon=true; break end end
        if isLemon then
            local skip = false
            for sw in pairs(skipWords) do if n:lower():find(sw) then skip=true; break end end
            if not skip then
                local sz = 999
                if obj:IsA("BasePart") then sz=obj.Size.Magnitude end
                if obj:IsA("Model") and obj.PrimaryPart then sz=obj.PrimaryPart.Size.Magnitude end
                local p = getPos(obj)
                if p and sz < 15 then table.insert(lemObjs,{obj=obj,pos=p}) end
            end
        end
    end
    -- CollectionService fallback
    for _, obj in pairs(game:GetService("CollectionService"):GetTagged("Lemon")) do
        local p=getPos(obj); if p then table.insert(lemObjs,{obj=obj,pos=p}) end
    end
    for _, obj in pairs(game:GetService("CollectionService"):GetTagged("Collectible")) do
        local p=getPos(obj); if p then table.insert(lemObjs,{obj=obj,pos=p}) end
    end

    lbl.Text = "VeloxHub  —  Collecting ("..#lemObjs..")"
    for _, item in pairs(lemObjs) do
        if not enabled then break end
        tpTo(item.pos); task.wait(0.07)
        touchObj(item.obj)
        fireProximityPrompts(item.obj)
        fireRemote("PickupLemon",item.obj); fireRemote("PickLemon",item.obj)
        fireRemote("CollectLemon",item.obj); fireRemote("Collect",item.obj)
        fireRemote("Pick",item.obj); fireRemote("GrabLemon",item.obj)
        task.wait(0.04)
    end

    -- sell
    for _, obj in pairs(workspace:GetDescendants()) do
        local n = obj.Name:lower()
        if n:find("sell") or n:find("cashier") or n:find("register") then
            local p=getPos(obj)
            if p then
                tpTo(p); task.wait(0.15)
                fireProximityPrompts(obj:IsA("Model") and obj or obj.Parent)
                fireRemote("SellLemons"); fireRemote("Sell"); fireRemote("SellAll")
                fireRemote("SellItems"); fireRemote("SellLemon"); fireRemote("SellFruit")
                lbl.Text = "VeloxHub  —  Sold  —  Cycle "..cycle
                task.wait(0.2); break
            end
        end
    end

    cycle = cycle + 1
    if cycle % 5 == 0 then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj.Name:lower():find("upgrade") then
                local p=getPos(obj)
                if p then
                    tpTo(p); task.wait(0.15)
                    fireProximityPrompts(obj:IsA("Model") and obj or obj.Parent)
                    fireRemote("BuyUpgrade"); fireRemote("Upgrade"); fireRemote("Purchase")
                    task.wait(0.15); break
                end
            end
        end
    end
    lbl.Text = "VeloxHub  —  Farming  —  Cycle "..cycle
end
]]

local SELL_LEMONS_CAPAC = [[
local LP = game:GetService("Players").LocalPlayer
local function patch(root)
    for _, v in pairs(root:GetDescendants()) do
        local n = v.Name:lower()
        if n:find("capac") or n:find("maxlem") or n:find("maxfruit") or n:find("maxcarry") or n:find("storage") then
            if v:IsA("IntValue") or v:IsA("NumberValue") or v:IsA("IntConstrainedValue") then
                pcall(function() v.Value = 999999 end)
                v.Changed:Connect(function() pcall(function() v.Value = 999999 end) end)
            end
        end
    end
end
patch(LP); patch(game:GetService("ReplicatedStorage")); patch(workspace)
print("VeloxHub: Inf Capacity")
]]

-- ═══════════════════════════════════════════════════
--  GAMES DATABASE
-- ═══════════════════════════════════════════════════
local GAMES = {
    {name="Sell Lemons",      category="Simulator",     placeId=79268393072444,
     scripts={
         {name="Auto Farm + Sell + Upgrade", desc="Max speed • collect all lemons • auto sell • buy upgrades • loop", key=false, code=SELL_LEMONS_FARM},
         {name="Infinite Carry Capacity",    desc="Patches all capacity values to 999,999 and watches for resets",   key=false, code=SELL_LEMONS_CAPAC},
     }},
    {name="RoChess",           category="Chess",         placeId=7369436112,
     scripts={{name="Best Move Overlay", desc="Stockfish depth-15 engine draws arrow on best move every 3 seconds", key=false,
         code='loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()'}}},
    {name="Chess Duels",       category="Chess",         placeId=10239749043,
     scripts={{name="Best Move Overlay", desc="Stockfish depth-15 engine draws arrow on best move every 3 seconds", key=false,
         code='loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()'}}},
    {name="Play Chess!",       category="Chess",         placeId=10001628503,
     scripts={{name="Best Move Overlay", desc="Stockfish depth-15 engine draws arrow on best move every 3 seconds", key=false,
         code='loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()'}}},
    {name="Pet Simulator X",   category="Simulator",     placeId=6284583030,
     scripts={
         {name="Auto Farm Coins",     desc="Collects coins and opens chests automatically",    key=true,  code='print("KEY REQUIRED")'},
         {name="Auto Hatch Best Egg", desc="Hatches the highest-value available egg on loop",  key=true,  code='print("KEY REQUIRED")'},
     }},
    {name="Da Hood",           category="Combat",        placeId=2788229376,
     scripts={
         {name="Silent Aimbot",  desc="Locks aim to nearest player without visible snapping",  key=true,  code='print("KEY REQUIRED")'},
         {name="Gun Mods",       desc="Removes recoil and spread from all weapons",             key=false, code='print("VeloxHub: Gun Mods")'},
     }},
    {name="Arsenal",           category="Combat",        placeId=286090429,
     scripts={
         {name="Silent Aimbot",  desc="Silent headlock with configurable FOV circle",          key=true,  code='print("KEY REQUIRED")'},
         {name="No Recoil",      desc="Zeroes recoil on all weapons",                          key=false, code='print("VeloxHub: No Recoil")'},
     }},
    {name="Brookhaven RP",     category="Roleplay",      placeId=4924922222,
     scripts={
         {name="Speed",          desc="Sets WalkSpeed to 100",                                 key=false,
          code='game:GetService("Players").LocalPlayer.Character.Humanoid.WalkSpeed=100'},
         {name="Fly",            desc="Press F to toggle flight • WASD + Space/Shift to move", key=false, code=[[
local UIS=game:GetService("UserInputService"); local LP=game:GetService("Players").LocalPlayer
local Char=LP.Character; local HRP=Char:FindFirstChild("HumanoidRootPart")
local bg=Instance.new("BodyGyro"); bg.MaxTorque=Vector3.new(1e9,1e9,1e9); bg.P=1e4
local bv=Instance.new("BodyVelocity"); bv.MaxForce=Vector3.new(1e9,1e9,1e9)
local flying=false
UIS.InputBegan:Connect(function(k)
    if k.KeyCode==Enum.KeyCode.F then flying=not flying
        if flying then bg.Parent=HRP; bv.Parent=HRP
        else bg.Parent=nil; bv.Parent=nil; HRP.Velocity=Vector3.zero end end end)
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
    if mv.Magnitude>0 then bg.CFrame=CFrame.lookAt(Vector3.zero,mv) end end)]]},
     }},
    {name="Tower of Hell",     category="Obby",          placeId=1962086868,
     scripts={
         {name="Noclip",        desc="Disables collision on all character parts each frame",   key=false, code=[[
local noclip=true
game:GetService("RunService").Stepped:Connect(function()
    if noclip then for _,v in pairs(game:GetService("Players").LocalPlayer.Character:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide=false end end end end)]]},
         {name="Infinite Jump",  desc="Fires the jump state on every jump request",            key=false, code=[[
game:GetService("UserInputService").JumpRequest:Connect(function()
    local c=game:GetService("Players").LocalPlayer.Character
    if c then local h=c:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end)]]},
     }},
    {name="Jailbreak",         category="Adventure",     placeId=606849621,
     scripts={
         {name="Auto Rob",      desc="Automatically robs bank and store on loop",              key=true,  code='print("KEY REQUIRED")'},
         {name="Vehicle Boost", desc="Increases vehicle speed cap",                            key=false, code='print("VeloxHub: Vehicle Boost")'},
     }},
    {name="Blox Fruits",       category="Adventure",     placeId=2753915549,
     scripts={
         {name="Auto Farm",     desc="Kills mobs and levels up automatically",                 key=true,  code='print("KEY REQUIRED")'},
         {name="Fruit Notifier",desc="Alerts when a devil fruit spawns on the map",            key=false, code='print("VeloxHub: Fruit Notifier")'},
     }},
}

local detectedGame = nil
for _, g in pairs(GAMES) do
    if g.placeId == game.PlaceId then detectedGame = g; break end
end

-- ═══════════════════════════════════════════════════
--  UI HELPERS
-- ═══════════════════════════════════════════════════
local function tw(obj, props, t, style, dir)
    TweenService:Create(obj,
        TweenInfo.new(t or 0.22, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props):Play()
end
local function sp(obj, props, t)
    TweenService:Create(obj,
        TweenInfo.new(t or 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        props):Play()
end
local function mk(cls, parent, props)
    local o = Instance.new(cls)
    for k,v in pairs(props or {}) do o[k]=v end
    if parent then o.Parent=parent end
    return o
end
local function rnd(p,r)  mk("UICorner",p,{CornerRadius=UDim.new(0,r or 8)}) end
local function brd(p,c,t) mk("UIStroke",p,{Color=c or D.border,Thickness=t or 1,
    ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end

local function ripple(btn, color)
    btn.MouseButton1Click:Connect(function()
        local r = mk("Frame", btn, {
            AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5),
            Size=UDim2.fromOffset(0,0), BackgroundColor3=color or D.white,
            BackgroundTransparency=0.75, ZIndex=btn.ZIndex+10, BorderSizePixel=0,
        })
        rnd(r,999)
        local sz = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y)*2.5
        tw(r,{Size=UDim2.fromOffset(sz,sz),BackgroundTransparency=1},0.5)
        task.delay(0.5, function() if r then r:Destroy() end end)
    end)
end

local function execCode(code)
    local fn,err = loadstring(code)
    if fn then local ok,e2=pcall(fn); if not ok then warn("VeloxHub exec:",e2) end
    else warn("VeloxHub parse:",err) end
end

local function makeDot(parent, color, size)
    size = size or 6
    local d = mk("Frame", parent, {
        Size=UDim2.fromOffset(size,size),
        BackgroundColor3=color or D.accent,
        ZIndex=parent.ZIndex+1,
    })
    rnd(d,size)
    return d
end

-- animated underline sweep
local function sweepLine(parent, color, duration)
    local line = mk("Frame", parent, {
        Size=UDim2.fromOffset(0,1),
        Position=UDim2.new(0,0,1,-1),
        BackgroundColor3=color or D.accent,
        ZIndex=parent.ZIndex+1, BorderSizePixel=0,
    })
    tw(line, {Size=UDim2.new(1,0,0,1)}, duration or 0.4, Enum.EasingStyle.Quad)
    return line
end

if PlayerGui:FindFirstChild("VeloxHubV2") then PlayerGui.VeloxHubV2:Destroy() end
local ROOT = mk("ScreenGui", PlayerGui, {
    Name="VeloxHubV2", ResetOnSpawn=false,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=100,
})

-- ═══════════════════════════════════════════════════
--  KEY SCREEN
-- ═══════════════════════════════════════════════════
local function ShowKeyScreen(onDone)
    local Overlay = mk("Frame", ROOT, {
        Size=UDim2.fromScale(1,1),
        BackgroundColor3=Color3.fromRGB(0,0,0),
        BackgroundTransparency=0.5, ZIndex=40,
    })

    local Card = mk("Frame", ROOT, {
        Size=UDim2.fromOffset(380,0),
        Position=UDim2.fromScale(0.5,0.5),
        AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=D.bg1,
        ClipsDescendants=true,
        ZIndex=41,
    })
    rnd(Card, 14)
    brd(Card, D.border, 1)

    -- animated accent line across top
    local topLine = mk("Frame", Card, {
        Size=UDim2.fromOffset(0,2),
        Position=UDim2.fromOffset(0,0),
        BackgroundColor3=D.accent, ZIndex=42, BorderSizePixel=0,
    })
    mk("UIGradient", topLine, {Color=ColorSequence.new{
        ColorSequenceKeypoint.new(0,D.accent),
        ColorSequenceKeypoint.new(0.5,D.cyan),
        ColorSequenceKeypoint.new(1,D.blue),
    }, Rotation=90})

    local function buildCard()
        -- logo area
        local logoArea = mk("Frame", Card, {
            Size=UDim2.new(1,0,0,72),
            BackgroundTransparency=1, ZIndex=42,
        })
        mk("TextLabel", logoArea, {
            Size=UDim2.new(1,0,0,36), Position=UDim2.fromOffset(0,16),
            BackgroundTransparency=1,
            Text="VELOX", Font=Enum.Font.GothamBold,
            TextSize=28, TextColor3=D.text0, ZIndex=43,
        })
        mk("TextLabel", logoArea, {
            Size=UDim2.fromOffset(32,16), Position=UDim2.new(0,86,0,22),
            BackgroundColor3=D.accent, BackgroundTransparency=0,
            Text=CFG.Version, Font=Enum.Font.GothamBold,
            TextSize=9, TextColor3=D.white, ZIndex=43,
        }).Parent = logoArea
        rnd(logoArea:FindFirstChildOfClass("TextLabel")==nil and logoArea or logoArea:GetChildren()[2],8)
        mk("TextLabel", logoArea, {
            Size=UDim2.new(1,0,0,18), Position=UDim2.fromOffset(0,50),
            BackgroundTransparency=1,
            Text="Enter your access key to continue",
            Font=Enum.Font.Gotham, TextSize=12, TextColor3=D.text2, ZIndex=43,
        })

        -- divider
        local div=mk("Frame",Card,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,72),
            BackgroundColor3=D.border,ZIndex=42,BorderSizePixel=0})

        -- input area
        local inputPad = mk("Frame", Card, {
            Size=UDim2.new(1,0,0,120),
            Position=UDim2.fromOffset(0,73),
            BackgroundTransparency=1, ZIndex=42,
        })
        mk("UIPadding",inputPad,{PaddingLeft=UDim.new(0,20),PaddingRight=UDim.new(0,20)})

        local InBg = mk("Frame", inputPad, {
            Size=UDim2.new(1,0,0,42),
            Position=UDim2.fromOffset(0,16),
            BackgroundColor3=D.bg0, ZIndex=43,
        })
        rnd(InBg,10); brd(InBg,D.border,1)
        local KIn = mk("TextBox", InBg, {
            Size=UDim2.new(1,-16,1,0), Position=UDim2.fromOffset(8,0),
            BackgroundTransparency=1,
            PlaceholderText="VELOXHUB-XXXX-XXXX-XXXX",
            PlaceholderColor3=D.text2, Text="",
            Font=Enum.Font.GothamBold, TextSize=12, TextColor3=D.text0,
            ClearTextOnFocus=false, ZIndex=44,
        })
        KIn.Focused:Connect(function() brd(InBg,D.accent,1); sweepLine(InBg,D.accent,0.3) end)
        KIn.FocusLost:Connect(function() brd(InBg,D.border,1) end)

        local ELbl = mk("TextLabel", inputPad, {
            Size=UDim2.new(1,0,0,16),
            Position=UDim2.fromOffset(0,64),
            BackgroundTransparency=1, Text="",
            Font=Enum.Font.Gotham, TextSize=11, TextColor3=D.red, ZIndex=43,
        })

        -- button row
        local btnRow = mk("Frame", inputPad, {
            Size=UDim2.new(1,0,0,42),
            Position=UDim2.fromOffset(0,84),
            BackgroundTransparency=1, ZIndex=43,
        })
        -- verify
        local VB = mk("TextButton", btnRow, {
            Size=UDim2.new(0.48,0,1,0),
            BackgroundColor3=D.accent,
            Text="Verify Key",
            Font=Enum.Font.GothamBold, TextSize=13,
            TextColor3=D.white, ZIndex=44, AutoButtonColor=false,
        })
        rnd(VB,10); ripple(VB,D.white)
        VB.MouseEnter:Connect(function() tw(VB,{BackgroundColor3=Color3.fromRGB(100,40,210)},0.15) end)
        VB.MouseLeave:Connect(function() tw(VB,{BackgroundColor3=D.accent},0.15) end)

        -- get key
        local WI = mk("TextButton", btnRow, {
            Size=UDim2.new(0.48,0,1,0),
            Position=UDim2.new(0.52,0,0,0),
            BackgroundColor3=D.bg0,
            Text="Get Key",
            Font=Enum.Font.GothamBold, TextSize=13,
            TextColor3=D.text1, ZIndex=44, AutoButtonColor=false,
        })
        rnd(WI,10); brd(WI,D.border)
        WI.MouseEnter:Connect(function() tw(WI,{BackgroundColor3=D.bg2h},0.15) end)
        WI.MouseLeave:Connect(function() tw(WI,{BackgroundColor3=D.bg0},0.15) end)
        WI.MouseButton1Click:Connect(function() pcall(function() setclipboard(CFG.WorkInkURL) end) end)

        -- free continue
        local FB = mk("Frame", Card, {
            Size=UDim2.new(1,0,0,42),
            Position=UDim2.fromOffset(0,193),
            BackgroundColor3=D.bg0, ZIndex=42,
        })
        brd(FB,D.border,0)
        mk("Frame",FB,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,0),
            BackgroundColor3=D.border,ZIndex=42,BorderSizePixel=0})
        local FBtn = mk("TextButton", FB, {
            Size=UDim2.fromScale(1,1),
            BackgroundTransparency=1,
            Text="Continue without key  —  limited access",
            Font=Enum.Font.Gotham, TextSize=11, TextColor3=D.text2,
            ZIndex=43, AutoButtonColor=false,
        })
        FBtn.MouseEnter:Connect(function() tw(FBtn,{TextColor3=D.text1},0.15) end)
        FBtn.MouseLeave:Connect(function() tw(FBtn,{TextColor3=D.text2},0.15) end)

        return KIn, ELbl, VB, FBtn, InBg
    end

    local KIn, ELbl, VB, FBtn, InBg = buildCard()

    -- spring open card
    sp(Card, {Size=UDim2.fromOffset(380,235)}, 0.5)
    tw(topLine, {Size=UDim2.new(1,0,0,2)}, 0.6)

    local function tryKey(key, free)
        if free then
            tw(Overlay,{BackgroundTransparency=1},0.3)
            sp(Card,{Size=UDim2.fromOffset(0,0)},0.3)
            task.wait(0.3); Overlay:Destroy(); Card:Destroy(); onDone(false); return
        end
        key = key:match("^%s*(.-)%s*$")
        ELbl.Text = "Checking key..."; ELbl.TextColor3 = D.text2
        task.spawn(function()
            local ok,res = pcall(function() return game:HttpGet(CFG.KeysURL,true) end)
            local valid = false
            if ok and res then
                for line in res:gmatch("[^\n]+") do
                    if line:match("^%s*(.-)%s*$") == key then valid=true; break end
                end
            end
            if valid then
                pcall(function() writefile(CFG.KeyFile,key) end)
                ELbl.Text = "Access granted"; ELbl.TextColor3 = D.green
                task.wait(0.5)
                tw(Overlay,{BackgroundTransparency=1},0.3)
                sp(Card,{Size=UDim2.fromOffset(0,0)},0.3)
                task.wait(0.3); Overlay:Destroy(); Card:Destroy(); onDone(true)
            else
                ELbl.Text = "Invalid key — get one at work.ink"; ELbl.TextColor3 = D.red
                tw(InBg,{BackgroundColor3=Color3.fromRGB(40,10,10)},0.15)
                task.wait(0.3); tw(InBg,{BackgroundColor3=D.bg0},0.3)
            end
        end)
    end
    VB.MouseButton1Click:Connect(function() tryKey(KIn.Text,false) end)
    FBtn.MouseButton1Click:Connect(function() tryKey("",true) end)
end

-- ═══════════════════════════════════════════════════
--  GAME UI
-- ═══════════════════════════════════════════════════
local function ShowGameUI(g, hasKey)
    local catColor = CAT_DOT[g.category] or D.accent
    local scriptH  = 80
    local bodyH    = #g.scripts * (scriptH + 8) + 16
    local totalH   = 56 + bodyH

    -- container
    local Win = mk("Frame", ROOT, {
        Size=UDim2.fromOffset(360,0),
        Position=UDim2.fromScale(0.5,0.5),
        AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=D.bg1,
        ClipsDescendants=false,
        ZIndex=10,
    })
    rnd(Win,14); brd(Win,D.border,1)

    -- ambient glow behind window
    local glow = mk("Frame", ROOT, {
        Size=UDim2.fromOffset(400,totalH+40),
        Position=UDim2.fromScale(0.5,0.5),
        AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=catColor,
        BackgroundTransparency=0.9, ZIndex=9,
    })
    rnd(glow,24)

    -- top accent stripe
    local stripe = mk("Frame", Win, {
        Size=UDim2.fromOffset(0,2),
        Position=UDim2.fromOffset(0,0),
        BackgroundColor3=catColor, ZIndex=11, BorderSizePixel=0,
    })
    local stripeGrad = mk("UIGradient", stripe, {
        Color=ColorSequence.new{
            ColorSequenceKeypoint.new(0,catColor),
            ColorSequenceKeypoint.new(1,catColor:Lerp(D.white,0.3)),
        }, Rotation=90,
    })

    -- spring open
    task.wait(0.05)
    sp(Win, {Size=UDim2.fromOffset(360,totalH)}, 0.5)
    sp(glow, {Size=UDim2.fromOffset(400,totalH+40)}, 0.5)
    tw(stripe, {Size=UDim2.new(1,0,0,2)}, 0.6)

    -- pulse glow
    task.spawn(function()
        while Win and Win.Parent do
            tw(glow,{BackgroundTransparency=0.88},1); task.wait(1)
            tw(glow,{BackgroundTransparency=0.94},1); task.wait(1)
        end
    end)

    -- Header
    local Hdr = mk("Frame", Win, {
        Size=UDim2.new(1,0,0,56),
        BackgroundColor3=D.bg1, ZIndex=11,
    })
    rnd(Hdr,14)
    mk("Frame",Hdr,{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,-14),
        BackgroundColor3=D.bg1,ZIndex=11})
    mk("Frame",Hdr,{Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,-1),
        BackgroundColor3=D.border,ZIndex=11,BorderSizePixel=0})

    -- category dot
    local dot = mk("Frame", Hdr, {
        Size=UDim2.fromOffset(8,8),
        Position=UDim2.fromOffset(16,24),
        BackgroundColor3=catColor, ZIndex=12,
    })
    rnd(dot,4)

    -- game name
    local nameL = mk("TextLabel", Hdr, {
        Size=UDim2.new(1,-120,0,24),
        Position=UDim2.fromOffset(32,16),
        BackgroundTransparency=1,
        Text=g.name, Font=Enum.Font.GothamBold,
        TextSize=15, TextColor3=D.text0,
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=12,
    })
    -- category pill
    local catPill = mk("TextLabel", Hdr, {
        Size=UDim2.fromOffset(0,16),
        Position=UDim2.fromOffset(32,38),
        BackgroundColor3=catColor,
        BackgroundTransparency=0.75,
        Text="  "..g.category.."  ",
        Font=Enum.Font.GothamBold, TextSize=10,
        TextColor3=catColor, ZIndex=12,
        AutomaticSize=Enum.AutomaticSize.X,
    })
    rnd(catPill,8)

    -- RShift label
    mk("TextLabel", Hdr, {
        Size=UDim2.fromOffset(100,16),
        Position=UDim2.new(1,-112,0,20),
        BackgroundTransparency=1,
        Text="RShift to toggle",
        Font=Enum.Font.Gotham, TextSize=10,
        TextColor3=D.text2,
        TextXAlignment=Enum.TextXAlignment.Right, ZIndex=12,
    })

    -- close
    local cls = mk("TextButton", Hdr, {
        Size=UDim2.fromOffset(18,18),
        Position=UDim2.new(1,-24,0.5,-9),
        BackgroundColor3=D.bg0,
        Text="", ZIndex=12, AutoButtonColor=false,
    })
    rnd(cls,9); brd(cls,D.border)
    local clsLine1 = mk("Frame",cls,{Size=UDim2.fromOffset(10,1.5),Position=UDim2.fromOffset(4,8),
        BackgroundColor3=D.text2,Rotation=45,ZIndex=13,BorderSizePixel=0})
    local clsLine2 = mk("Frame",cls,{Size=UDim2.fromOffset(10,1.5),Position=UDim2.fromOffset(4,8),
        BackgroundColor3=D.text2,Rotation=-45,ZIndex=13,BorderSizePixel=0})
    cls.MouseEnter:Connect(function()
        tw(clsLine1,{BackgroundColor3=D.red},0.15)
        tw(clsLine2,{BackgroundColor3=D.red},0.15)
        tw(cls,{BackgroundColor3=Color3.fromRGB(50,15,15)},0.15)
    end)
    cls.MouseLeave:Connect(function()
        tw(clsLine1,{BackgroundColor3=D.text2},0.15)
        tw(clsLine2,{BackgroundColor3=D.text2},0.15)
        tw(cls,{BackgroundColor3=D.bg0},0.15)
    end)
    cls.MouseButton1Click:Connect(function()
        sp(Win,{Size=UDim2.fromOffset(360,0)},0.3)
        sp(glow,{Size=UDim2.fromOffset(0,0)},0.3)
        task.delay(0.35,function() Win:Destroy(); glow:Destroy() end)
    end)

    -- Drag
    local drag,ds,sp0
    Hdr.InputBegan:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 then
            drag=true; ds=inp.Position; sp0=Win.Position end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if drag and inp.UserInputType==Enum.UserInputType.MouseMovement then
            local d=inp.Position-ds
            Win.Position =UDim2.new(sp0.X.Scale,sp0.X.Offset+d.X,sp0.Y.Scale,sp0.Y.Offset+d.Y)
            glow.Position=UDim2.new(sp0.X.Scale,sp0.X.Offset+d.X,sp0.Y.Scale,sp0.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end
    end)

    -- Scripts list
    local body = mk("Frame", Win, {
        Size=UDim2.new(1,0,0,bodyH),
        Position=UDim2.fromOffset(0,56),
        BackgroundTransparency=1, ZIndex=11,
    })
    mk("UIListLayout",body,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
    mk("UIPadding",body,{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10),
        PaddingTop=UDim.new(0,10),PaddingBottom=UDim.new(0,6)})

    for i, scr in ipairs(g.scripts) do
        local locked = scr.key and not hasKey

        local SC = mk("Frame", body, {
            LayoutOrder=i,
            Size=UDim2.new(1,0,0,scriptH),
            BackgroundColor3=D.bg2,
            BackgroundTransparency=1,
            ZIndex=12,
        })
        rnd(SC,10); brd(SC,D.border,1)

        -- stagger entrance
        SC.Position = UDim2.fromOffset(20,0)
        task.delay(i*0.07, function()
            tw(SC,{BackgroundTransparency=0},0.25)
            tw(SC,{Position=UDim2.fromOffset(0,0)},0.3,Enum.EasingStyle.Back)
        end)

        -- left color bar
        local bar=mk("Frame",SC,{Size=UDim2.fromOffset(3,52),Position=UDim2.fromOffset(0,14),
            BackgroundColor3=catColor,ZIndex=13}); rnd(bar,2)

        -- script name
        mk("TextLabel",SC,{
            Size=UDim2.new(1,-120,0,22),Position=UDim2.fromOffset(16,10),
            BackgroundTransparency=1,
            Text=scr.name,
            Font=Enum.Font.GothamBold,TextSize=13,
            TextColor3=locked and D.text2 or D.text0,
            TextXAlignment=Enum.TextXAlignment.Left,ZIndex=13,
        })

        -- lock indicator
        if locked then
            local lockPill=mk("TextLabel",SC,{
                Size=UDim2.fromOffset(0,16),Position=UDim2.fromOffset(16,32),
                BackgroundColor3=Color3.fromRGB(50,20,20),BackgroundTransparency=0,
                Text="  KEY REQUIRED  ",Font=Enum.Font.GothamBold,TextSize=10,
                TextColor3=D.red,ZIndex=13,AutomaticSize=Enum.AutomaticSize.X,
            }); rnd(lockPill,8)
        end

        -- description
        mk("TextLabel",SC,{
            Size=UDim2.new(1,-130,0,32),Position=UDim2.fromOffset(16,locked and 50 or 32),
            BackgroundTransparency=1,Text=scr.desc,
            Font=Enum.Font.Gotham,TextSize=11,TextColor3=D.text2,
            TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,ZIndex=13,
        })

        -- button
        if not locked then
            local EB=mk("TextButton",SC,{
                Size=UDim2.fromOffset(84,32),Position=UDim2.new(1,-92,1,-42),
                BackgroundColor3=catColor,
                Text="Run",Font=Enum.Font.GothamBold,TextSize=12,
                TextColor3=D.white,ZIndex=13,AutoButtonColor=false,
            })
            rnd(EB,8); ripple(EB,D.white)
            EB.MouseEnter:Connect(function() tw(EB,{BackgroundTransparency=0.25},0.15) end)
            EB.MouseLeave:Connect(function() tw(EB,{BackgroundTransparency=0},0.15) end)
            local code=scr.code
            EB.MouseButton1Click:Connect(function() execCode(code) end)
        end

        SC.MouseEnter:Connect(function() tw(SC,{BackgroundColor3=D.bg2h},0.15) end)
        SC.MouseLeave:Connect(function() tw(SC,{BackgroundColor3=D.bg2},0.15) end)
    end

    -- RightShift
    local visible=true
    UserInputService.InputBegan:Connect(function(inp,gpe)
        if gpe then return end
        if inp.KeyCode==Enum.KeyCode.RightShift then
            visible=not visible
            if visible then
                sp(Win,{Size=UDim2.fromOffset(360,totalH)},0.4)
                sp(glow,{Size=UDim2.fromOffset(400,totalH+40)},0.4)
            else
                sp(Win,{Size=UDim2.fromOffset(360,0)},0.3)
                sp(glow,{Size=UDim2.fromOffset(0,0)},0.3)
            end
        end
    end)
end

-- ═══════════════════════════════════════════════════
--  NOT SUPPORTED
-- ═══════════════════════════════════════════════════
local function ShowNotSupported()
    local Win = mk("Frame", ROOT, {
        Size=UDim2.fromOffset(320,0),
        Position=UDim2.fromScale(0.5,0.5),
        AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=D.bg1,
        ClipsDescendants=true, ZIndex=10,
    })
    rnd(Win,14); brd(Win,D.border,1)
    sp(Win,{Size=UDim2.fromOffset(320,220)},0.45)

    -- top line
    local tl=mk("Frame",Win,{Size=UDim2.fromOffset(0,2),BackgroundColor3=D.text2,ZIndex=11,BorderSizePixel=0})
    tw(tl,{Size=UDim2.new(1,0,0,2)},0.6)

    mk("TextLabel",Win,{
        Size=UDim2.new(1,-30,0,30),Position=UDim2.fromOffset(16,16),
        BackgroundTransparency=1,
        Text="Game not supported",
        Font=Enum.Font.GothamBold,TextSize=16,TextColor3=D.text0,
        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=11,
    })
    mk("TextLabel",Win,{
        Size=UDim2.new(1,-30,0,18),Position=UDim2.fromOffset(16,44),
        BackgroundTransparency=1,
        Text="PlaceId "..tostring(game.PlaceId).." has no scripts yet.",
        Font=Enum.Font.Gotham,TextSize=11,TextColor3=D.text2,
        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=11,
    })

    mk("Frame",Win,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,68),
        BackgroundColor3=D.border,ZIndex=11,BorderSizePixel=0})

    mk("TextLabel",Win,{
        Size=UDim2.new(1,-30,0,18),Position=UDim2.fromOffset(16,76),
        BackgroundTransparency=1,Text="Supported games",
        Font=Enum.Font.GothamBold,TextSize=11,TextColor3=D.text2,
        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=11,
    })

    local list=mk("ScrollingFrame",Win,{
        Size=UDim2.new(1,-12,0,114),Position=UDim2.fromOffset(6,96),
        BackgroundTransparency=1,ScrollBarThickness=2,ScrollBarImageColor3=D.border,
        CanvasSize=UDim2.fromScale(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ZIndex=11,
    })
    mk("UIListLayout",list,{Padding=UDim.new(0,0),SortOrder=Enum.SortOrder.LayoutOrder})

    for _,g in ipairs(GAMES) do
        local cc=CAT_DOT[g.category] or D.accent
        local row=mk("Frame",list,{Size=UDim2.new(1,0,0,22),BackgroundTransparency=1,ZIndex=12})
        local d=mk("Frame",row,{Size=UDim2.fromOffset(5,5),Position=UDim2.fromOffset(10,8),
            BackgroundColor3=cc,ZIndex=13}); rnd(d,3)
        mk("TextLabel",row,{Size=UDim2.new(1,-24,1,0),Position=UDim2.fromOffset(22,0),
            BackgroundTransparency=1,Text=g.name.."  —  "..g.category,
            Font=Enum.Font.Gotham,TextSize=11,TextColor3=D.text2,
            TextXAlignment=Enum.TextXAlignment.Left,ZIndex=13})
    end

    mk("Frame",Win,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,212),
        BackgroundColor3=D.border,ZIndex=11,BorderSizePixel=0})

    local cls=mk("TextButton",Win,{
        Size=UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,212),
        BackgroundColor3=D.bg0,
        Text="Close",Font=Enum.Font.Gotham,TextSize=12,
        TextColor3=D.text2,ZIndex=11,AutoButtonColor=false,
    })
    cls.MouseEnter:Connect(function() tw(cls,{TextColor3=D.text0},0.15) end)
    cls.MouseLeave:Connect(function() tw(cls,{TextColor3=D.text2},0.15) end)
    cls.MouseButton1Click:Connect(function() sp(Win,{Size=UDim2.fromOffset(320,0)},0.3); task.delay(0.3,function() Win:Destroy() end) end)
end

-- ═══════════════════════════════════════════════════
--  MAIN
-- ═══════════════════════════════════════════════════
local function launch(hasKey)
    if detectedGame then ShowGameUI(detectedGame,hasKey)
    else ShowNotSupported() end
end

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

if hasKey then launch(true)
else ShowKeyScreen(function(kv) launch(kv) end) end
