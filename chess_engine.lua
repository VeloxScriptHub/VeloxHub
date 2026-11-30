-- VeloxHub Chess Engine
-- Works with: RoChess, Chess Duels, Play Chess!
-- Detects board, reads pieces, queries Stockfish, shows move arrow

local Players         = game:GetService("Players")
local RunService      = game:GetService("RunService")
local HttpService     = game:GetService("HttpService")
local LP              = Players.LocalPlayer
local PlayerGui       = LP.PlayerGui
local Camera          = workspace.CurrentCamera

-- ── Destroy old instance ──────────────────────────────────────────
if PlayerGui:FindFirstChild("VeloxChessHUD") then
    PlayerGui.VeloxChessHUD:Destroy()
end

-- ── HUD ──────────────────────────────────────────────────────────
local Gui = Instance.new("ScreenGui")
Gui.Name = "VeloxChessHUD"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

local Status = Instance.new("TextLabel")
Status.Size        = UDim2.new(0, 320, 0, 34)
Status.Position    = UDim2.new(0.5, -160, 0, 10)
Status.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
Status.BackgroundTransparency = 0.15
Status.TextColor3  = Color3.fromRGB(90, 220, 130)
Status.Font        = Enum.Font.GothamBold
Status.TextSize    = 13
Status.Text        = "⚡ VeloxHub Chess — Scanning board..."
Status.ZIndex      = 20
Status.Parent      = Gui
Instance.new("UICorner", Status).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", Status).Color = Color3.fromRGB(50, 180, 100)

local function setStatus(txt, color)
    Status.Text = "⚡ " .. txt
    Status.TextColor3 = color or Color3.fromRGB(90, 220, 130)
end

-- ── Arrow drawing ─────────────────────────────────────────────────
local ArrowFrame = Instance.new("Frame")
ArrowFrame.Name = "Arrows"
ArrowFrame.Size = UDim2.new(1,0,1,0)
ArrowFrame.BackgroundTransparency = 1
ArrowFrame.ZIndex = 15
ArrowFrame.Parent = Gui

local function w2s(pos)
    local sp, vis = Camera:WorldToScreenPoint(pos + Vector3.new(0,2,0))
    return Vector2.new(sp.X, sp.Y), vis
end

local function clearArrows() ArrowFrame:ClearAllChildren() end

local function drawArrow(fromW, toW)
    clearArrows()
    local s1, v1 = w2s(fromW)
    local s2, v2 = w2s(toW)
    if not v1 or not v2 then return end

    local delta  = s2 - s1
    local len    = delta.Magnitude
    local angle  = math.deg(math.atan2(delta.Y, delta.X))

    -- source highlight
    local src = Instance.new("Frame", ArrowFrame)
    src.AnchorPoint    = Vector2.new(0.5, 0.5)
    src.Position       = UDim2.fromOffset(s1.X, s1.Y)
    src.Size           = UDim2.fromOffset(44, 44)
    src.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
    src.BackgroundTransparency = 0.35
    src.BorderSizePixel = 0
    src.ZIndex = 16
    Instance.new("UICorner", src).CornerRadius = UDim.new(0, 6)

    -- shaft
    local shaft = Instance.new("Frame", ArrowFrame)
    shaft.AnchorPoint    = Vector2.new(0, 0.5)
    shaft.Position       = UDim2.fromOffset(s1.X, s1.Y)
    shaft.Size           = UDim2.fromOffset(len, 7)
    shaft.Rotation       = angle
    shaft.BackgroundColor3 = Color3.fromRGB(80, 220, 120)
    shaft.BorderSizePixel = 0
    shaft.ZIndex = 17
    Instance.new("UICorner", shaft).CornerRadius = UDim.new(0, 3)

    -- arrowhead
    local head = Instance.new("Frame", ArrowFrame)
    head.AnchorPoint    = Vector2.new(0.5, 0.5)
    head.Position       = UDim2.fromOffset(s2.X, s2.Y)
    head.Size           = UDim2.fromOffset(20, 20)
    head.Rotation       = angle + 45
    head.BackgroundColor3 = Color3.fromRGB(80, 220, 120)
    head.BorderSizePixel = 0
    head.ZIndex = 18
    Instance.new("UICorner", head).CornerRadius = UDim.new(0, 2)
end

-- ── Board detection ───────────────────────────────────────────────
local BOARD_NAMES = {"Board","ChessBoard","Chess_Board","GameBoard","board","chessboard"}

local function findBoard()
    for _, name in ipairs(BOARD_NAMES) do
        local b = workspace:FindFirstChild(name, true)
        if b then return b end
    end
    -- fallback: find by tile parts
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if (n:find("tile") or n:find("square") or n:find("cell")) and obj.Parent then
                return obj.Parent
            end
        end
    end
    return nil
end

local function getTileSize(board)
    for _, obj in ipairs(board:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n:find("tile") or n:find("square") or n:find("cell") then
                return math.max(obj.Size.X, obj.Size.Z)
            end
        end
    end
    return 5
end

local function getOrigin(board)
    -- Try named A1 tile first
    for _, obj in ipairs(board:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name == "A1" or obj.Name == "a1") then
            return obj.Position
        end
    end
    -- Fallback: min X,Z corner of tile parts
    local minX, minZ, refY = math.huge, math.huge, 0
    for _, obj in ipairs(board:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n:find("tile") or n:find("square") or n:find("cell") then
                if obj.Position.X < minX then minX = obj.Position.X end
                if obj.Position.Z < minZ then minZ = obj.Position.Z end
                refY = obj.Position.Y
            end
        end
    end
    if minX == math.huge then
        local bp = board:IsA("BasePart") and board or board.PrimaryPart
        if bp then return bp.Position end
        return Vector3.new(0,0,0)
    end
    return Vector3.new(minX, refY, minZ)
end

-- ── Piece detection ───────────────────────────────────────────────
local PIECE_TYPES = {
    king="K", queen="Q", rook="R", bishop="B", knight="N", pawn="P",
    King="K", Queen="Q", Rook="R", Bishop="B", Knight="N", Pawn="P",
}

local function pieceColor(name)
    local n = name:lower()
    if n:find("white") or n:find("light") or n:find("^w_") or n:find("_w_") then return "w" end
    if n:find("black") or n:find("dark")  or n:find("^b_") or n:find("_b_") then return "b" end
    return nil
end

local function pieceType(name)
    for key, char in pairs(PIECE_TYPES) do
        if name:find(key) then return char end
    end
    return nil
end

local function objPos(obj)
    if obj:IsA("Model") then
        if obj.PrimaryPart then return obj.PrimaryPart.Position end
        local ok, cf = pcall(function() return obj:GetBoundingBox() end)
        if ok then return cf.Position end
        return nil
    end
    return obj.Position
end

local function scanBoard(origin, tileSize)
    -- 8x8 FEN array [rank1..8][file1..8]
    local grid = {}
    for r = 1,8 do grid[r] = {} for f = 1,8 do grid[r][f] = "." end end

    for _, obj in ipairs(workspace:GetDescendants()) do
        local ptype = pieceType(obj.Name)
        local pcolor = ptype and pieceColor(obj.Name) or nil
        if ptype and pcolor then
            local pos = objPos(obj)
            if pos then
                local relX = pos.X - origin.X
                local relZ = pos.Z - origin.Z
                local file = math.clamp(math.floor(relX / tileSize + 0.5), 0, 7) + 1
                local rank = math.clamp(math.floor(relZ / tileSize + 0.5), 0, 7) + 1
                local ch = pcolor == "w" and ptype or ptype:lower()
                grid[rank][file] = ch
            end
        end
    end
    return grid
end

local function gridToFEN(grid)
    local rows = {}
    for rank = 8, 1, -1 do
        local row, empty = "", 0
        for file = 1, 8 do
            local c = grid[rank][file]
            if c == "." then
                empty = empty + 1
            else
                if empty > 0 then row = row .. empty; empty = 0 end
                row = row .. c
            end
        end
        if empty > 0 then row = row .. empty end
        table.insert(rows, row)
    end
    return table.concat(rows, "/") .. " w KQkq - 0 1"
end

local function squareToWorld(sq, origin, tileSize)
    local file = string.byte(sq:sub(1,1)) - 96   -- a=1
    local rank = tonumber(sq:sub(2,2))            -- 1-8
    return Vector3.new(
        origin.X + (file - 1) * tileSize,
        origin.Y,
        origin.Z + (rank - 1) * tileSize
    )
end

-- ── Stockfish query ───────────────────────────────────────────────
local function queryMove(fen)
    local url = "https://stockfish.online/api/s/v2.php?fen="
              .. HttpService:UrlEncode(fen) .. "&depth=15"
    local ok, res = pcall(function()
        if request then
            return request({Url=url, Method="GET"})
        elseif http_request then
            return http_request({Url=url, Method="GET"})
        end
        return nil
    end)
    if not ok or not res or res.StatusCode ~= 200 then return nil end
    local ok2, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
    if not ok2 or not data or not data.success then return nil end
    -- "bestmove e2e4 ponder ..."
    local move = tostring(data.bestmove or ""):match("bestmove%s+([a-h][1-8][a-h][1-8])")
    return move
end

-- ── Main loop ─────────────────────────────────────────────────────
local board = findBoard()
if not board then
    setStatus("Board not found — join a chess game first", Color3.fromRGB(255,80,80))
    return
end

local origin   = getOrigin(board)
local tileSize = getTileSize(board)
local lastFEN  = ""
local lastMove = ""

setStatus("Board found! Waiting for move...")

while task.wait(3) do
    local ok, err = pcall(function()
        local grid = scanBoard(origin, tileSize)
        local fen  = gridToFEN(grid)
        if fen == lastFEN then return end
        lastFEN = fen

        setStatus("Analyzing position...")
        local move = queryMove(fen)
        if not move or move == lastMove then
            setStatus("Best Move: " .. (lastMove ~= "" and lastMove:sub(1,2):upper() .. " → " .. lastMove:sub(3,4):upper() or "thinking..."))
            return
        end
        lastMove = move

        local fromSq = move:sub(1,2)
        local toSq   = move:sub(3,4)
        local fromW  = squareToWorld(fromSq, origin, tileSize)
        local toW    = squareToWorld(toSq,   origin, tileSize)
        drawArrow(fromW, toW)
        setStatus("Best Move: " .. fromSq:upper() .. " → " .. toSq:upper())
    end)
    if not ok then
        setStatus("Error: " .. tostring(err):sub(1,40), Color3.fromRGB(255,80,80))
    end
end
