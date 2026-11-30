-- VeloxHub v2.3
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/VeloxHub.lua",true))()

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LP               = Players.LocalPlayer
local PlayerGui        = LP.PlayerGui

local CFG = {
    KeysURL    = "https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/keys.txt",
    WorkInkURL = "https://work.ink/2sLw/veloxhub-key",
    KeyFile    = "VeloxHub_key.txt",
    Version    = "2.3",
}

local D = {
    bg0    = Color3.fromRGB(4,   4,  14),
    bg1    = Color3.fromRGB(8,   8,  20),
    bg2    = Color3.fromRGB(12,  12, 28),
    bg2h   = Color3.fromRGB(17,  17, 38),
    border = Color3.fromRGB(28,  28, 58),
    accent = Color3.fromRGB(124, 58, 237),
    accentL= Color3.fromRGB(167,139, 250),
    blue   = Color3.fromRGB(59, 130, 246),
    cyan   = Color3.fromRGB(6,  182, 212),
    green  = Color3.fromRGB(16, 185, 129),
    red    = Color3.fromRGB(239, 68,  68),
    amber  = Color3.fromRGB(245,158,  11),
    pink   = Color3.fromRGB(236, 72, 153),
    text0  = Color3.fromRGB(240,240, 255),
    text1  = Color3.fromRGB(160,160, 200),
    text2  = Color3.fromRGB(80,  80, 120),
    white  = Color3.fromRGB(255,255, 255),
}

local CAT_COLOR = {
    Chess             = D.cyan,
    Simulator         = D.blue,
    Combat            = D.pink,
    Roleplay          = D.accent,
    Horror            = D.red,
    Adventure         = D.amber,
    ["Tower Defense"] = D.green,
    Obby              = D.green,
}

-- ═══════════════════════════════════════════════
--  SELL LEMONS  — single OP farm script
-- ═══════════════════════════════════════════════
local SELL_LEMONS_CODE = [[
local Players=game:GetService("Players"); local LP=Players.LocalPlayer
local Char=LP.Character or LP.CharacterAdded:Wait()
local HRP=Char:WaitForChild("HumanoidRootPart"); local Hum=Char:WaitForChild("Humanoid")
local enabled=true; _G.VeloxSellLemonsRunning=true

if LP.PlayerGui:FindFirstChild("VeloxFarmHUD") then LP.PlayerGui.VeloxFarmHUD:Destroy() end
local sg=Instance.new("ScreenGui",LP.PlayerGui); sg.Name="VeloxFarmHUD"; sg.ResetOnSpawn=false
local lbl=Instance.new("TextLabel",sg)
lbl.Size=UDim2.new(0,260,0,28); lbl.Position=UDim2.new(0.5,-130,0,8)
lbl.BackgroundColor3=Color3.fromRGB(6,6,16); lbl.BackgroundTransparency=0.05
lbl.TextColor3=Color3.fromRGB(167,139,250); lbl.Font=Enum.Font.GothamBold; lbl.TextSize=11
lbl.Text="VeloxHub — Sell Lemons — Starting"
Instance.new("UICorner",lbl).CornerRadius=UDim.new(0,8)
Instance.new("UIStroke",lbl).Color=Color3.fromRGB(80,60,160)
local stopBtn=Instance.new("TextButton",sg)
stopBtn.Size=UDim2.new(0,46,0,20); stopBtn.Position=UDim2.new(0.5,112,0,12)
stopBtn.BackgroundColor3=Color3.fromRGB(80,16,16); stopBtn.TextColor3=Color3.fromRGB(240,80,80)
stopBtn.Font=Enum.Font.GothamBold; stopBtn.TextSize=10; stopBtn.Text="stop"
Instance.new("UICorner",stopBtn).CornerRadius=UDim.new(0,6)
stopBtn.MouseButton1Click:Connect(function()
    enabled=false; _G.VeloxSellLemonsRunning=false; sg:Destroy()
    pcall(function() Hum.WalkSpeed=16 end)
end)

local function tpTo(pos) if HRP then HRP.CFrame=CFrame.new(pos+Vector3.new(0,3,0)) end end

local function fireProximityPrompts(obj)
    if not obj then return end
    local root=obj:IsA("Model") and obj or obj.Parent
    if not root then return end
    for _,pp in pairs(root:GetDescendants()) do
        if pp:IsA("ProximityPrompt") then
            pcall(function() pp:InputHoldBegin() end)
            task.wait(math.max(0.05,pp.HoldDuration))
            pcall(function() pp:InputHoldEnd() end)
        end
    end
end

local function touchObj(obj)
    if obj:IsA("BasePart") then
        pcall(function() obj.Touched:Fire(HRP) end)
    elseif obj:IsA("Model") then
        for _,p in pairs(obj:GetDescendants()) do
            if p:IsA("BasePart") then pcall(function() p.Touched:Fire(HRP) end) end
        end
    end
end

local function fireRemote(name,...)
    for _,obj in pairs(game:GetDescendants()) do
        if obj.Name==name then
            pcall(function()
                if obj:IsA("RemoteEvent") then obj:FireServer(...)
                elseif obj:IsA("RemoteFunction") then obj:InvokeServer(...) end
            end)
        end
    end
end

local function getPos(obj)
    if obj:IsA("Model") then
        local ok,cf=pcall(function() return obj:GetPivot() end)
        if ok then return cf.Position end
        if obj.PrimaryPart then return obj.PrimaryPart.Position end
        for _,p in pairs(obj:GetChildren()) do if p:IsA("BasePart") then return p.Position end end
    elseif obj:IsA("BasePart") then return obj.Position end
end

local skipWords={sell=1,shop=1,sign=1,label=1,gui=1,shadow=1,floor=1,base=1,wall=1,terrain=1,plate=1}
local lemonWords={"Lemon","lemon","LEMON"}
local cycle=0

while enabled and _G.VeloxSellLemonsRunning do
    task.wait(0.1)
    Char=LP.Character; if not Char then task.wait(1) continue end
    HRP=Char:FindFirstChild("HumanoidRootPart"); Hum=Char:FindFirstChild("Humanoid")
    if not HRP or not Hum then task.wait(1) continue end
    Hum.WalkSpeed=60

    local lemObjs={}
    for _,obj in pairs(workspace:GetDescendants()) do
        local n=obj.Name; local isL=false
        for _,kw in pairs(lemonWords) do if n:find(kw) then isL=true; break end end
        if isL then
            local skip=false
            for sw in pairs(skipWords) do if n:lower():find(sw) then skip=true; break end end
            if not skip then
                local sz=999
                if obj:IsA("BasePart") then sz=obj.Size.Magnitude end
                if obj:IsA("Model") and obj.PrimaryPart then sz=obj.PrimaryPart.Size.Magnitude end
                local p=getPos(obj)
                if p and sz<15 then table.insert(lemObjs,{obj=obj,pos=p}) end
            end
        end
    end
    for _,obj in pairs(game:GetService("CollectionService"):GetTagged("Lemon")) do
        local p=getPos(obj); if p then table.insert(lemObjs,{obj=obj,pos=p}) end
    end
    for _,obj in pairs(game:GetService("CollectionService"):GetTagged("Collectible")) do
        local p=getPos(obj); if p then table.insert(lemObjs,{obj=obj,pos=p}) end
    end

    lbl.Text="VeloxHub — Collecting ("..#lemObjs..")"
    for _,item in pairs(lemObjs) do
        if not enabled then break end
        tpTo(item.pos); task.wait(0.07)
        touchObj(item.obj); fireProximityPrompts(item.obj)
        fireRemote("PickupLemon",item.obj); fireRemote("PickLemon",item.obj)
        fireRemote("CollectLemon",item.obj); fireRemote("Collect",item.obj)
        fireRemote("Pick",item.obj); task.wait(0.04)
    end

    for _,obj in pairs(workspace:GetDescendants()) do
        local n=obj.Name:lower()
        if n:find("sell") or n:find("cashier") or n:find("register") then
            local p=getPos(obj)
            if p then
                tpTo(p); task.wait(0.15)
                fireProximityPrompts(obj:IsA("Model") and obj or obj.Parent)
                fireRemote("SellLemons"); fireRemote("Sell"); fireRemote("SellAll")
                fireRemote("SellItems"); fireRemote("SellLemon")
                lbl.Text="VeloxHub — Sold — Cycle "..cycle
                task.wait(0.2); break
            end
        end
    end

    cycle=cycle+1
    if cycle%5==0 then
        for _,obj in pairs(workspace:GetDescendants()) do
            if obj.Name:lower():find("upgrade") then
                local p=getPos(obj)
                if p then
                    tpTo(p); task.wait(0.15)
                    fireProximityPrompts(obj:IsA("Model") and obj or obj.Parent)
                    fireRemote("BuyUpgrade"); fireRemote("Upgrade"); task.wait(0.15); break
                end
            end
        end
    end
    lbl.Text="VeloxHub — Farming — Cycle "..cycle
end
]]

-- ═══════════════════════════════════════════════
--  GAMES  — one script per game, no arrays
-- ═══════════════════════════════════════════════
local GAMES = {
    {name="Sell Lemons",    category="Simulator",  placeId=79268393072444,
     desc="Auto farm • collect lemons • sell loop • auto buy upgrades",
     code=SELL_LEMONS_CODE},

    {name="RoChess",        category="Chess",      placeId=7369436112,
     desc="Stockfish depth-15 engine draws best-move arrow every 3 seconds",
     code='loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()'},

    {name="Chess Duels",    category="Chess",      placeId=10239749043,
     desc="Stockfish depth-15 engine draws best-move arrow every 3 seconds",
     code='loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()'},

    {name="Play Chess!",    category="Chess",      placeId=10001628503,
     desc="Stockfish depth-15 engine draws best-move arrow every 3 seconds",
     code='loadstring(game:HttpGet("https://raw.githubusercontent.com/VeloxScriptHub/VeloxHub/master/chess_engine.lua",true))()'},

    {name="Da Hood",        category="Combat",     placeId=2788229376,
     desc="Silent aimbot • no recoil • configurable FOV",
     code='print("VeloxHub: Da Hood coming soon")'},

    {name="Arsenal",        category="Combat",     placeId=286090429,
     desc="Silent aimbot • no recoil • headlock",
     code='print("VeloxHub: Arsenal coming soon")'},

    {name="Brookhaven RP",  category="Roleplay",   placeId=4924922222,
     desc="Fly (F key) • speed boost • noclip toggle",
     code=[[
local UIS=game:GetService("UserInputService"); local LP=game:GetService("Players").LocalPlayer
local Char=LP.Character; local HRP=Char:FindFirstChild("HumanoidRootPart"); local Hum=Char:FindFirstChild("Humanoid")
Hum.WalkSpeed=100
local bg=Instance.new("BodyGyro"); bg.MaxTorque=Vector3.new(1e9,1e9,1e9); bg.P=1e4
local bv=Instance.new("BodyVelocity"); bv.MaxForce=Vector3.new(1e9,1e9,1e9)
local flying=false
UIS.InputBegan:Connect(function(k) if k.KeyCode==Enum.KeyCode.F then
    flying=not flying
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
    bv.Velocity=mv*60; if mv.Magnitude>0 then bg.CFrame=CFrame.lookAt(Vector3.zero,mv) end end)
print("VeloxHub: Speed 100 active. F to fly.")]]},

    {name="Tower of Hell",  category="Obby",       placeId=1962086868,
     desc="Noclip • infinite jump • F toggles noclip",
     code=[[
local noclip=true; local ij=true
game:GetService("RunService").Stepped:Connect(function()
    if noclip then for _,v in pairs(game:GetService("Players").LocalPlayer.Character:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide=false end end end end)
game:GetService("UserInputService").JumpRequest:Connect(function()
    local c=game:GetService("Players").LocalPlayer.Character
    if ij and c then local h=c:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end)
game:GetService("UserInputService").InputBegan:Connect(function(k)
    if k.KeyCode==Enum.KeyCode.F then noclip=not noclip end end)
print("VeloxHub: Noclip ON, Infinite Jump ON. F to toggle noclip.")]]},

    {name="Jailbreak",      category="Adventure",  placeId=606849621,
     desc="Auto rob • vehicle boost • speed hack",
     code='print("VeloxHub: Jailbreak coming soon")'},

    {name="Blox Fruits",    category="Adventure",  placeId=2753915549,
     desc="Auto farm • fruit notifier • level loop",
     code='print("VeloxHub: Blox Fruits coming soon")'},

    {name="Pet Simulator X",category="Simulator",  placeId=6284583030,
     desc="Auto farm coins • auto hatch best egg loop",
     code='print("VeloxHub: Pet Simulator X coming soon")'},
}

local detectedGame = nil
for _, g in pairs(GAMES) do
    if g.placeId == game.PlaceId then detectedGame = g; break end
end

-- ═══════════════════════════════════════════════
--  HELPERS
-- ═══════════════════════════════════════════════
local function tw(o,p,t,s,d)
    TweenService:Create(o,TweenInfo.new(t or 0.22,s or Enum.EasingStyle.Quad,d or Enum.EasingDirection.Out),p):Play()
end
local function sp(o,p,t)
    TweenService:Create(o,TweenInfo.new(t or 0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),p):Play()
end
local function mk(cls,parent,props)
    local o=Instance.new(cls); for k,v in pairs(props or {}) do o[k]=v end; if parent then o.Parent=parent end; return o
end
local function rnd(p,r) mk("UICorner",p,{CornerRadius=UDim.new(0,r or 8)}) end
local function brd(p,c,t) mk("UIStroke",p,{Color=c or D.border,Thickness=t or 1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end

local function execCode(code)
    local fn,err=loadstring(code)
    if fn then local ok,e2=pcall(fn); if not ok then warn("VeloxHub:",e2) end
    else warn("VeloxHub parse:",err) end
end

if PlayerGui:FindFirstChild("VeloxHubV2") then PlayerGui.VeloxHubV2:Destroy() end
local ROOT = mk("ScreenGui", PlayerGui, {
    Name="VeloxHubV2", ResetOnSpawn=false,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=100,
})

-- ═══════════════════════════════════════════════
--  PILL  — tiny restore handle when window hidden
-- ═══════════════════════════════════════════════
local function makePill(onRestore)
    local pill = mk("TextButton", ROOT, {
        Size=UDim2.fromOffset(72,24),
        Position=UDim2.new(1,0,0,10),
        AnchorPoint=Vector2.new(0,0),
        BackgroundColor3=D.bg1,
        Text="VELOX",
        Font=Enum.Font.GothamBold, TextSize=11,
        TextColor3=D.accentL,
        ZIndex=50, AutoButtonColor=false,
    })
    rnd(pill,12); brd(pill,D.border,1)
    local bar=mk("Frame",pill,{Size=UDim2.fromOffset(3,14),Position=UDim2.fromOffset(0,5),
        BackgroundColor3=D.accent,ZIndex=51}); rnd(bar,2)
    pill.MouseEnter:Connect(function() tw(pill,{BackgroundColor3=D.bg2h},0.12) end)
    pill.MouseLeave:Connect(function() tw(pill,{BackgroundColor3=D.bg1},0.12) end)
    pill.MouseButton1Click:Connect(function()
        pill:Destroy(); onRestore()
    end)
    sp(pill,{Position=UDim2.new(1,-82,0,10)},0.35)
    return pill
end

-- ═══════════════════════════════════════════════
--  KEY SCREEN
-- ═══════════════════════════════════════════════
local function ShowKeyScreen(onDone)
    local overlay = mk("Frame", ROOT, {
        Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.new(0,0,0),
        BackgroundTransparency=0.5, ZIndex=40,
    })
    local card = mk("Frame", ROOT, {
        Size=UDim2.fromOffset(360,0),
        Position=UDim2.fromScale(0.5,0.5), AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=D.bg1, ClipsDescendants=true, ZIndex=41,
    })
    rnd(card,14); brd(card,D.border,1)

    local topLine=mk("Frame",card,{Size=UDim2.fromOffset(0,2),BackgroundColor3=D.accent,ZIndex=42,BorderSizePixel=0})
    mk("UIGradient",topLine,{Color=ColorSequence.new{
        ColorSequenceKeypoint.new(0,D.accent),
        ColorSequenceKeypoint.new(0.5,D.cyan),
        ColorSequenceKeypoint.new(1,D.blue),
    }})

    mk("TextLabel",card,{Size=UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,16),
        BackgroundTransparency=1,Text="VELOX",Font=Enum.Font.GothamBold,
        TextSize=26,TextColor3=D.text0,ZIndex=43})
    local vpill=mk("TextLabel",card,{Size=UDim2.fromOffset(32,16),Position=UDim2.fromOffset(80,20),
        BackgroundColor3=D.accent,Text=CFG.Version,Font=Enum.Font.GothamBold,
        TextSize=9,TextColor3=D.white,ZIndex=43}); rnd(vpill,8)
    mk("TextLabel",card,{Size=UDim2.new(1,0,0,16),Position=UDim2.fromOffset(0,48),
        BackgroundTransparency=1,Text="Enter your access key to continue",
        Font=Enum.Font.Gotham,TextSize=12,TextColor3=D.text2,ZIndex=43})

    mk("Frame",card,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,68),
        BackgroundColor3=D.border,ZIndex=42,BorderSizePixel=0})

    local pad=mk("Frame",card,{Size=UDim2.new(1,-40,0,110),Position=UDim2.fromOffset(20,76),
        BackgroundTransparency=1,ZIndex=42})
    local inBg=mk("Frame",pad,{Size=UDim2.new(1,0,0,40),BackgroundColor3=D.bg0,ZIndex=43})
    rnd(inBg,10); brd(inBg,D.border,1)
    local KIn=mk("TextBox",inBg,{Size=UDim2.new(1,-16,1,0),Position=UDim2.fromOffset(8,0),
        BackgroundTransparency=1,PlaceholderText="VELOXHUB-XXXX-XXXX-XXXX",
        PlaceholderColor3=D.text2,Text="",Font=Enum.Font.GothamBold,TextSize=12,
        TextColor3=D.text0,ClearTextOnFocus=false,ZIndex=44})
    KIn.Focused:Connect(function() brd(inBg,D.accent,1) end)
    KIn.FocusLost:Connect(function() brd(inBg,D.border,1) end)
    local ELbl=mk("TextLabel",pad,{Size=UDim2.new(1,0,0,14),Position=UDim2.fromOffset(0,44),
        BackgroundTransparency=1,Text="",Font=Enum.Font.Gotham,TextSize=11,TextColor3=D.red,ZIndex=43})

    local VB=mk("TextButton",pad,{Size=UDim2.new(0.48,0,0,38),Position=UDim2.fromOffset(0,62),
        BackgroundColor3=D.accent,Text="Verify Key",Font=Enum.Font.GothamBold,TextSize=13,
        TextColor3=D.white,ZIndex=43,AutoButtonColor=false})
    rnd(VB,10)
    VB.MouseEnter:Connect(function() tw(VB,{BackgroundColor3=Color3.fromRGB(100,40,210)},0.15) end)
    VB.MouseLeave:Connect(function() tw(VB,{BackgroundColor3=D.accent},0.15) end)

    local WI=mk("TextButton",pad,{Size=UDim2.new(0.48,0,0,38),Position=UDim2.new(0.52,0,0,62),
        BackgroundColor3=D.bg0,Text="Get Key",Font=Enum.Font.GothamBold,TextSize=13,
        TextColor3=D.text1,ZIndex=43,AutoButtonColor=false})
    rnd(WI,10); brd(WI,D.border)
    WI.MouseEnter:Connect(function() tw(WI,{BackgroundColor3=D.bg2h},0.15) end)
    WI.MouseLeave:Connect(function() tw(WI,{BackgroundColor3=D.bg0},0.15) end)
    WI.MouseButton1Click:Connect(function() pcall(function() setclipboard(CFG.WorkInkURL) end) end)

    mk("Frame",card,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,196),
        BackgroundColor3=D.border,ZIndex=42,BorderSizePixel=0})
    local FB=mk("TextButton",card,{Size=UDim2.new(1,0,0,36),Position=UDim2.fromOffset(0,196),
        BackgroundTransparency=1,Text="Continue without key — limited access",
        Font=Enum.Font.Gotham,TextSize=11,TextColor3=D.text2,ZIndex=42,AutoButtonColor=false})
    FB.MouseEnter:Connect(function() tw(FB,{TextColor3=D.text1},0.15) end)
    FB.MouseLeave:Connect(function() tw(FB,{TextColor3=D.text2},0.15) end)

    sp(card,{Size=UDim2.fromOffset(360,232)},0.45)
    tw(topLine,{Size=UDim2.new(1,0,0,2)},0.6)

    local function tryKey(key,free)
        if free then
            tw(overlay,{BackgroundTransparency=1},0.25)
            sp(card,{Size=UDim2.fromOffset(360,0)},0.3)
            task.wait(0.3); overlay:Destroy(); card:Destroy(); onDone(false); return
        end
        key=key:match("^%s*(.-)%s*$")
        ELbl.Text="Checking..."; ELbl.TextColor3=D.text2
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
                ELbl.Text="Access granted"; ELbl.TextColor3=D.green
                task.wait(0.5)
                tw(overlay,{BackgroundTransparency=1},0.25)
                sp(card,{Size=UDim2.fromOffset(360,0)},0.3)
                task.wait(0.3); overlay:Destroy(); card:Destroy(); onDone(true)
            else
                ELbl.Text="Invalid key — get one at work.ink"
                ELbl.TextColor3=D.red
            end
        end)
    end
    VB.MouseButton1Click:Connect(function() tryKey(KIn.Text,false) end)
    FB.MouseButton1Click:Connect(function() tryKey("",true) end)
end

-- ═══════════════════════════════════════════════
--  GAME UI  — one card, one Run button
-- ═══════════════════════════════════════════════
local function ShowGameUI(g)
    local cc = CAT_COLOR[g.category] or D.accent
    local FULL_H = 170

    local Win = mk("Frame", ROOT, {
        Size=UDim2.fromOffset(320,0),
        Position=UDim2.fromScale(0.5,0.5),
        AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=D.bg1,
        ClipsDescendants=true, ZIndex=10,
    })
    rnd(Win,14); brd(Win,D.border,1)

    local glow=mk("Frame",ROOT,{
        Size=UDim2.fromOffset(360,0),
        Position=UDim2.fromScale(0.5,0.5), AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=cc, BackgroundTransparency=0.9, ZIndex=9,
    }); rnd(glow,24)

    local stripe=mk("Frame",Win,{Size=UDim2.fromOffset(0,2),BackgroundColor3=cc,ZIndex=11,BorderSizePixel=0})
    mk("UIGradient",stripe,{Color=ColorSequence.new{
        ColorSequenceKeypoint.new(0,cc), ColorSequenceKeypoint.new(1,cc:Lerp(D.white,0.3))
    }})

    task.wait(0.05)
    sp(Win,{Size=UDim2.fromOffset(320,FULL_H)},0.45)
    sp(glow,{Size=UDim2.fromOffset(360,FULL_H+40)},0.45)
    tw(stripe,{Size=UDim2.new(1,0,0,2)},0.6)

    task.spawn(function()
        while Win and Win.Parent do
            tw(glow,{BackgroundTransparency=0.88},1.2); task.wait(1.2)
            tw(glow,{BackgroundTransparency=0.94},1.2); task.wait(1.2)
        end
    end)

    -- HEADER
    local Hdr=mk("Frame",Win,{Size=UDim2.new(1,0,0,52),BackgroundColor3=D.bg1,ZIndex=11})
    rnd(Hdr,14)
    mk("Frame",Hdr,{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,-14),BackgroundColor3=D.bg1,ZIndex=11})
    mk("Frame",Hdr,{Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,-1),BackgroundColor3=D.border,ZIndex=11,BorderSizePixel=0})

    local dot=mk("Frame",Hdr,{Size=UDim2.fromOffset(7,7),Position=UDim2.fromOffset(14,22),BackgroundColor3=cc,ZIndex=12}); rnd(dot,4)
    mk("TextLabel",Hdr,{Size=UDim2.new(1,-110,0,22),Position=UDim2.fromOffset(28,14),
        BackgroundTransparency=1,Text=g.name,Font=Enum.Font.GothamBold,TextSize=14,
        TextColor3=D.text0,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=12})
    local cpill=mk("TextLabel",Hdr,{Size=UDim2.fromOffset(0,14),Position=UDim2.fromOffset(28,36),
        BackgroundColor3=cc,BackgroundTransparency=0.78,Text="  "..g.category.."  ",
        Font=Enum.Font.GothamBold,TextSize=9,TextColor3=cc,ZIndex=12,
        AutomaticSize=Enum.AutomaticSize.X}); rnd(cpill,7)

    -- minimize button (hides window, shows pill)
    local minBtn=mk("TextButton",Hdr,{Size=UDim2.fromOffset(16,16),Position=UDim2.new(1,-42,0.5,-8),
        BackgroundColor3=D.bg0,Text="",ZIndex=12,AutoButtonColor=false}); rnd(minBtn,8); brd(minBtn,D.border)
    local mbar=mk("Frame",minBtn,{Size=UDim2.fromOffset(8,1.5),Position=UDim2.fromOffset(4,7),
        BackgroundColor3=D.text2,ZIndex=13,BorderSizePixel=0})
    minBtn.MouseEnter:Connect(function() tw(mbar,{BackgroundColor3=D.amber},0.12) end)
    minBtn.MouseLeave:Connect(function() tw(mbar,{BackgroundColor3=D.text2},0.12) end)

    -- close button
    local cls=mk("TextButton",Hdr,{Size=UDim2.fromOffset(16,16),Position=UDim2.new(1,-20,0.5,-8),
        BackgroundColor3=D.bg0,Text="",ZIndex=12,AutoButtonColor=false}); rnd(cls,8); brd(cls,D.border)
    local cl1=mk("Frame",cls,{Size=UDim2.fromOffset(9,1.5),Position=UDim2.fromOffset(3.5,7),Rotation=45,
        BackgroundColor3=D.text2,ZIndex=13,BorderSizePixel=0})
    local cl2=mk("Frame",cls,{Size=UDim2.fromOffset(9,1.5),Position=UDim2.fromOffset(3.5,7),Rotation=-45,
        BackgroundColor3=D.text2,ZIndex=13,BorderSizePixel=0})
    cls.MouseEnter:Connect(function()
        tw(cl1,{BackgroundColor3=D.red},0.12); tw(cl2,{BackgroundColor3=D.red},0.12)
        tw(cls,{BackgroundColor3=Color3.fromRGB(40,10,10)},0.12)
    end)
    cls.MouseLeave:Connect(function()
        tw(cl1,{BackgroundColor3=D.text2},0.12); tw(cl2,{BackgroundColor3=D.text2},0.12)
        tw(cls,{BackgroundColor3=D.bg0},0.12)
    end)
    cls.MouseButton1Click:Connect(function()
        sp(Win,{Size=UDim2.fromOffset(320,0)},0.3)
        sp(glow,{Size=UDim2.fromOffset(0,0)},0.3)
        task.delay(0.35,function() Win:Destroy(); glow:Destroy() end)
    end)

    local function hideTopill()
        sp(Win,{Size=UDim2.fromOffset(320,0)},0.28)
        sp(glow,{Size=UDim2.fromOffset(0,0)},0.28)
        task.wait(0.1)
        makePill(function()
            sp(Win,{Size=UDim2.fromOffset(320,FULL_H)},0.4)
            sp(glow,{Size=UDim2.fromOffset(360,FULL_H+40)},0.4)
        end)
    end

    minBtn.MouseButton1Click:Connect(hideTopill)

    -- RShift hides window to pill
    UserInputService.InputBegan:Connect(function(inp,gpe)
        if gpe then return end
        if inp.KeyCode==Enum.KeyCode.RightShift then hideTopill() end
    end)

    -- DRAG
    local drag,ds,sp0
    Hdr.InputBegan:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 then
            drag=true; ds=inp.Position; sp0=Win.Position end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if drag and inp.UserInputType==Enum.UserInputType.MouseMovement then
            local d=inp.Position-ds
            Win.Position=UDim2.new(sp0.X.Scale,sp0.X.Offset+d.X,sp0.Y.Scale,sp0.Y.Offset+d.Y)
            glow.Position=Win.Position
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end
    end)

    -- SINGLE SCRIPT CARD
    local body=mk("Frame",Win,{Size=UDim2.new(1,-20,0,FULL_H-66),Position=UDim2.fromOffset(10,56),
        BackgroundColor3=D.bg2,ZIndex=11}); rnd(body,10); brd(body,D.border,1)

    mk("Frame",body,{Size=UDim2.fromOffset(3,FULL_H-90),Position=UDim2.fromOffset(0,10),
        BackgroundColor3=cc,ZIndex=12})

    mk("TextLabel",body,{Size=UDim2.new(1,-110,0,20),Position=UDim2.fromOffset(14,10),
        BackgroundTransparency=1,Text=g.name.." Script",Font=Enum.Font.GothamBold,TextSize=13,
        TextColor3=D.text0,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=12})

    mk("TextLabel",body,{Size=UDim2.new(1,-110,0,36),Position=UDim2.fromOffset(14,30),
        BackgroundTransparency=1,Text=g.desc,Font=Enum.Font.Gotham,TextSize=11,
        TextColor3=D.text2,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,ZIndex=12})

    -- Run button
    local running=false
    local RunBtn=mk("TextButton",body,{
        Size=UDim2.fromOffset(80,30),
        Position=UDim2.new(1,-90,1,-40),
        BackgroundColor3=cc,Text="Run",Font=Enum.Font.GothamBold,TextSize=12,
        TextColor3=D.white,ZIndex=12,AutoButtonColor=false,
    }); rnd(RunBtn,8)
    RunBtn.MouseEnter:Connect(function() if not running then tw(RunBtn,{BackgroundTransparency=0.25},0.12) end end)
    RunBtn.MouseLeave:Connect(function() tw(RunBtn,{BackgroundTransparency=0},0.12) end)

    RunBtn.MouseButton1Click:Connect(function()
        if running then return end
        running=true
        tw(RunBtn,{BackgroundColor3=D.green},0.2)
        RunBtn.Text="Running"
        task.spawn(function() execCode(g.code) end)
        task.spawn(function()
            while running and Win and Win.Parent do
                tw(dot,{BackgroundTransparency=0},0.4); task.wait(0.5)
                tw(dot,{BackgroundTransparency=0.5},0.4); task.wait(0.5)
            end
        end)
        local stopB=mk("TextButton",body,{
            Size=UDim2.fromOffset(60,20),Position=UDim2.new(1,-68,1,-16),
            BackgroundColor3=Color3.fromRGB(50,15,15),
            Text="Stop",Font=Enum.Font.Gotham,TextSize=10,TextColor3=D.red,
            ZIndex=13,AutoButtonColor=false,
        }); rnd(stopB,6); brd(stopB,D.border)
        stopB.MouseButton1Click:Connect(function()
            running=false; _G.VeloxSellLemonsRunning=false
            tw(RunBtn,{BackgroundColor3=cc},0.2); RunBtn.Text="Run"
            stopB:Destroy()
        end)
    end)
end

-- ═══════════════════════════════════════════════
--  NOT SUPPORTED SCREEN
-- ═══════════════════════════════════════════════
local function ShowNotSupported()
    local Win=mk("Frame",ROOT,{Size=UDim2.fromOffset(300,0),
        Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=D.bg1,ClipsDescendants=true,ZIndex=10})
    rnd(Win,14); brd(Win,D.border,1)
    sp(Win,{Size=UDim2.fromOffset(300,210)},0.4)

    local tl=mk("Frame",Win,{Size=UDim2.fromOffset(0,2),BackgroundColor3=D.text2,ZIndex=11,BorderSizePixel=0})
    tw(tl,{Size=UDim2.new(1,0,0,2)},0.55)

    mk("TextLabel",Win,{Size=UDim2.new(1,-30,0,28),Position=UDim2.fromOffset(14,14),
        BackgroundTransparency=1,Text="Game not supported",Font=Enum.Font.GothamBold,
        TextSize=15,TextColor3=D.text0,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=11})
    mk("TextLabel",Win,{Size=UDim2.new(1,-30,0,16),Position=UDim2.fromOffset(14,42),
        BackgroundTransparency=1,Text="PlaceId "..tostring(game.PlaceId),
        Font=Enum.Font.Gotham,TextSize=11,TextColor3=D.text2,
        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=11})

    mk("Frame",Win,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,62),
        BackgroundColor3=D.border,ZIndex=11,BorderSizePixel=0})
    mk("TextLabel",Win,{Size=UDim2.new(1,-30,0,16),Position=UDim2.fromOffset(14,70),
        BackgroundTransparency=1,Text="Supported games",
        Font=Enum.Font.GothamBold,TextSize=10,TextColor3=D.text2,
        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=11})

    local list=mk("ScrollingFrame",Win,{Size=UDim2.new(1,-12,0,100),Position=UDim2.fromOffset(6,88),
        BackgroundTransparency=1,ScrollBarThickness=2,ScrollBarImageColor3=D.border,
        CanvasSize=UDim2.fromScale(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ZIndex=11})
    mk("UIListLayout",list,{Padding=UDim.new(0,0),SortOrder=Enum.SortOrder.LayoutOrder})
    for _,g in ipairs(GAMES) do
        local cc=CAT_COLOR[g.category] or D.accent
        local row=mk("Frame",list,{Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,ZIndex=12})
        local d=mk("Frame",row,{Size=UDim2.fromOffset(5,5),Position=UDim2.fromOffset(10,7),
            BackgroundColor3=cc,ZIndex=13}); rnd(d,3)
        mk("TextLabel",row,{Size=UDim2.new(1,-24,1,0),Position=UDim2.fromOffset(22,0),
            BackgroundTransparency=1,Text=g.name.."  —  "..g.category,
            Font=Enum.Font.Gotham,TextSize=11,TextColor3=D.text2,
            TextXAlignment=Enum.TextXAlignment.Left,ZIndex=13})
    end

    mk("Frame",Win,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,192),
        BackgroundColor3=D.border,ZIndex=11,BorderSizePixel=0})
    local cBtn=mk("TextButton",Win,{Size=UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,192),
        BackgroundTransparency=1,Text="Close",Font=Enum.Font.Gotham,TextSize=12,
        TextColor3=D.text2,ZIndex=11,AutoButtonColor=false})
    cBtn.MouseEnter:Connect(function() tw(cBtn,{TextColor3=D.text0},0.12) end)
    cBtn.MouseLeave:Connect(function() tw(cBtn,{TextColor3=D.text2},0.12) end)
    cBtn.MouseButton1Click:Connect(function()
        sp(Win,{Size=UDim2.fromOffset(300,0)},0.3)
        task.delay(0.35,function() Win:Destroy() end)
    end)
end

-- ═══════════════════════════════════════════════
--  MAIN
-- ═══════════════════════════════════════════════
local function launch()
    if detectedGame then ShowGameUI(detectedGame)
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

if hasKey then launch()
else ShowKeyScreen(function() launch() end) end
