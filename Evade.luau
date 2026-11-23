local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local autoJumpToggleRef = nil

local function destroyOldWindUI()
    local parents = {}
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then
            parents[#parents + 1] = hui
        end
    end
    local playerGui = player:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        parents[#parents + 1] = playerGui
    end
    local okGui, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if okGui and coreGui then
        parents[#parents + 1] = coreGui
    end
    local names = { "WindUI", "WindUI/Notifications", "WindUI/Dropdowns", "WindUI/Tooltips" }
    for _, parent in ipairs(parents) do
        for _, guiName in ipairs(names) do
            local old = parent:FindFirstChild(guiName)
            if old then
                pcall(function()
                    old:Destroy()
                end)
            end
        end
    end
end

destroyOldWindUI()

local WINDUI_URL = "https://raw.githubusercontent.com/Yisan886/Aero/refs/heads/main/ui.lua.txt"
local WINDUI_CACHE = "Aero_ui.lua"

local function buildWindUI(source)
    pcall(destroyOldWindUI)
    local chunk = loadstring(source)
    if not chunk then
        return nil
    end
    local ok, ui = pcall(chunk)
    if ok and type(ui) == "table" then
        return ui
    end
    return nil
end

local function loadWindUI()
    for _ = 1, 3 do
        local okRemote, remote = pcall(function()
            return game:HttpGet(WINDUI_URL)
        end)
        if okRemote and type(remote) == "string" and #remote > 1000 then
            local ui = buildWindUI(remote)
            if ui then
                if type(writefile) == "function" then
                    pcall(writefile, WINDUI_CACHE, remote)
                end
                return ui
            end
        end
        task.wait(0.25)
    end
    if type(readfile) == "function" then
        local okCache, cached = pcall(readfile, WINDUI_CACHE)
        if okCache and type(cached) == "string" and #cached > 1000 then
            local ui = buildWindUI(cached)
            if ui then
                return ui
            end
        end
    end
    return nil
end

local WindUI = loadWindUI()
if not WindUI then
    error("Aero UI 加载失败：网络或库版本异常，重跑一次通常就好")
end

WindUI:AddTheme({
    Name = "Fallen Aero",
    Accent = Color3.fromHex("#7C3AED"),
    Background = Color3.fromHex("#09090B"),
    Outline = Color3.fromHex("#4C1D95"),
    Text = Color3.fromHex("#FFFFFF"),
    Placeholder = Color3.fromHex("#71717A"),
    Button = Color3.fromHex("#1E1B4B"),
    Icon = Color3.fromHex("#A78BFA"),
})

local CUSTOM_BACKGROUND = "rbxassetid://133423283880661"
local BACKGROUND_IMAGE = ""

if CUSTOM_BACKGROUND ~= "" then
    BACKGROUND_IMAGE = CUSTOM_BACKGROUND
elseif writefile and getcustomasset then
    local url = "https://chaton-images.s3.us-east-2.amazonaws.com/alHcHts2JjSlmMRKjQeDXFipKS5LjNhrKrkN8TxbH7HgPmXA1QbuEYZh3Hwnb9F5_1536x1024x1945789.png"
    local okData, data = pcall(function()
        return game:HttpGet(url)
    end)
    if okData and type(data) == "string" and #data > 1024 then
        local name = "AeroBackground.png"
        if pcall(writefile, name, data) then
            local okPath, path = pcall(getcustomasset, name)
            if okPath and type(path) == "string" then
                BACKGROUND_IMAGE = path
            end
        end
    end
end

local windowOptions = {
    Title = "Aero      ",
    Folder = "Aero",
    SideBarWidth = 180,
    OpenButton = {
        Title = "Open Script",
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 3,
        Enabled = true,
        Draggable = true,
        OnlyMobile = false,
        Scale = 0.9,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex("6D28D9")),
            ColorSequenceKeypoint.new(1, Color3.fromHex("A855F7")),
        }),
    },
    Topbar = {
        Height = 44,
        ButtonsType = "Mac",
    },
}

if BACKGROUND_IMAGE ~= "" then
    windowOptions.Background = BACKGROUND_IMAGE
    windowOptions.BackgroundImageTransparency = 0.35
end

local Window = WindUI:CreateWindow(windowOptions)

task.spawn(function()
    local function findOpenButton(title)
        local roots = {}
        local okHui, hui = pcall(gethui)
        if okHui and hui then
            roots[#roots + 1] = hui
        end
        local playerGui = player:FindFirstChildOfClass("PlayerGui")
        if playerGui then
            roots[#roots + 1] = playerGui
        end
        pcall(function()
            roots[#roots + 1] = game:GetService("CoreGui")
        end)
        for _, root in ipairs(roots) do
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                    if obj.Text == title then
                        local node = obj
                        local best = nil
                        while node and not node:IsA("ScreenGui") do
                            if node:IsA("GuiObject") then
                                local size = node.AbsoluteSize
                                if size.X > 0 and size.X < 500 and size.Y < 200 then
                                    best = node
                                end
                            end
                            node = node.Parent
                        end
                        if best then
                            return best
                        end
                    end
                end
            end
        end
        return nil
    end

    local title = "Open Script"
    local button
    for _ = 1, 40 do
        button = findOpenButton(title)
        if button then
            break
        end
        task.wait(0.25)
    end
    if not button then
        return
    end
    if button:GetAttribute("AeroDragging") then
        return
    end
    button:SetAttribute("AeroDragging", true)

    local dragging = false
    local dragStart = nil
    local startPos = nil

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = button.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if not dragging or not dragStart or not startPos then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            button.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end)

local COLOR_SCHEMES = {
    ["Fallen Purple"] = {
        ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex("2E1065")),
            ColorSequenceKeypoint.new(0.3, Color3.fromHex("4C1D95")),
            ColorSequenceKeypoint.new(0.6, Color3.fromHex("7C3AED")),
            ColorSequenceKeypoint.new(1, Color3.fromHex("C084FC")),
        }),
        "waves",
    },
}

local animationSpeed = 5

local function createRainbowBorder(window, colorScheme)
    local mainFrame = window.UIElements.Main
    if not mainFrame then
        return nil
    end
    local existingStroke = mainFrame:FindFirstChild("RainbowStroke")
    if existingStroke then
        existingStroke:Destroy()
    end
    if not mainFrame:FindFirstChildOfClass("UICorner") then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 16)
        corner.Parent = mainFrame
    end
    local rainbowStroke = Instance.new("UIStroke")
    rainbowStroke.Name = "RainbowStroke"
    rainbowStroke.Thickness = 1.5
    rainbowStroke.Transparency = 0.15
    rainbowStroke.Color = Color3.new(1, 1, 1)
    rainbowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rainbowStroke.LineJoinMode = Enum.LineJoinMode.Round
    rainbowStroke.Parent = mainFrame
    local glowEffect = Instance.new("UIGradient")
    glowEffect.Name = "GlowEffect"
    local schemeData = COLOR_SCHEMES[colorScheme or "Fallen Purple"]
    glowEffect.Color = schemeData[1]
    glowEffect.Rotation = 0
    glowEffect.Parent = rainbowStroke
    local outerGlow = Instance.new("UIStroke")
    outerGlow.Name = "OuterGlow"
    outerGlow.Thickness = 8
    outerGlow.Transparency = 0.85
    outerGlow.Color = Color3.fromHex("7C3AED")
    outerGlow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    outerGlow.Parent = mainFrame
    return rainbowStroke
end

local function startBorderAnimation(window, speed)
    local mainFrame = window.UIElements.Main
    if not mainFrame then
        return nil
    end
    local rainbowStroke = mainFrame:FindFirstChild("RainbowStroke")
    if not rainbowStroke then
        return nil
    end
    local glowEffect = rainbowStroke:FindFirstChild("GlowEffect")
    if not glowEffect then
        return nil
    end
    return RunService.Heartbeat:Connect(function()
        if not rainbowStroke.Parent then
            return
        end
        glowEffect.Rotation = (tick() * speed * 10) % 360
    end)
end

local rainbowStroke = createRainbowBorder(Window, "Fallen Purple")
if rainbowStroke then
    startBorderAnimation(Window, animationSpeed)
end

local blur = Lighting:FindFirstChildOfClass("BlurEffect")
if not blur then
    blur = Instance.new("BlurEffect")
    blur.Size = 0
    blur.Parent = Lighting
end

task.spawn(function()
    local wasOpen = false
    while true do
        task.wait(0.1)
        local mainFrame = Window.UIElements and Window.UIElements.Main
        local isOpen = mainFrame and mainFrame.Visible or false
        if isOpen ~= wasOpen then
            wasOpen = isOpen
            TweenService:Create(blur, TweenInfo.new(0.3), {
                Size = isOpen and 20 or 0,
            }):Play()
        end
    end
end)

local getRoot
getRoot = function(model)
    return model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
end

local function getGamePlayersContainer()
    local gameFolder = workspace:FindFirstChild("Game")
    local nested = gameFolder and gameFolder:FindFirstChild("Players")
    if nested then
        return nested
    end
    return workspace:FindFirstChild("Players")
end

local function isPlayerDowned(model)
    if not model or not model.Parent then
        return false
    end
    local ok, downed = pcall(function()
        return model:GetAttribute("Downed")
    end)
    if ok and downed ~= nil then
        return downed == true
    end
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    return humanoid ~= nil and humanoid.Health <= 0
end

local CharacterService = nil
local getLocalCharacterObject

local ESP = {
    Players = false,
    Monsters = false,
    Self = false,
    MaxDistance = 2500,
}

local D = Drawing or drawing
local drawPool = {}
local aliveKeys = {}

local BOUND_IGNORE = {
    toucher = true,
    hitbox = true,
    hitboxpart = true,
    collision = true,
    trigger = true,
    region = true,
    zone = true,
    nametag = true,
    invis = true,
    invisible = true,
    glow = true,
}

local LIMB_NAMES = {
    head = true,
    torso = true,
    humanoidrootpart = true,
    uppertorso = true,
    lowertorso = true,
    ["left arm"] = true,
    ["right arm"] = true,
    ["left leg"] = true,
    ["right leg"] = true,
    leftupperarm = true,
    leftlowerarm = true,
    lefthand = true,
    rightupperarm = true,
    rightlowerarm = true,
    righthand = true,
    leftupperleg = true,
    leftlowerleg = true,
    leftfoot = true,
    rightupperleg = true,
    rightlowerleg = true,
    rightfoot = true,
}

local function getDraw(key)
    local t = drawPool[key]
    if not t then
        t = {
            box = D.new("Square"),
            text = D.new("Text"),
            hp = D.new("Square"),
        }
        t.box.Thickness = 1.5
        t.box.Filled = false
        t.text.Size = 13
        t.text.Center = true
        t.text.Outline = true
        t.hp.Filled = true
        drawPool[key] = t
    end
    return t
end

local function getDistance(model)
    local lpChar = player.Character
    local lpRoot = lpChar and getRoot(lpChar)
    local root = getRoot(model)
    if lpRoot and root then
        return (lpRoot.Position - root.Position).Magnitude
    end
    return nil
end

local function hpColor(ratio)
    if ratio >= 0.5 then
        local k = (ratio - 0.5) * 2
        return Color3.fromRGB(math.floor(255 - 155 * k), 255, 60)
    end
    local k = ratio * 2
    return Color3.fromRGB(255, math.floor(60 + 195 * k), 60)
end

local function usablePart(part)
    if not part:IsA("BasePart") then
        return false
    end
    if part.Transparency >= 0.95 then
        return false
    end
    local size = part.Size
    if math.max(size.X, size.Y, size.Z) > 24 then
        return false
    end
    local lower = string.lower(part.Name)
    if BOUND_IGNORE[lower] then
        return false
    end
    return true
end

local function getModelPart(model)
    local root = model:FindFirstChild("HumanoidRootPart")
    if root then
        return root
    end
    local primary = model.PrimaryPart
    if primary then
        return primary
    end
    return model:FindFirstChildWhichIsA("BasePart", true)
end

local function getMonsterContainers()
    local containers = {}
    local seen = {}
    local function push(container)
        if container and not seen[container] then
            seen[container] = true
            containers[#containers + 1] = container
        end
    end
    local gameFolder = workspace:FindFirstChild("Game")
    if gameFolder then
        push(gameFolder:FindFirstChild("Players"))
        push(gameFolder:FindFirstChild("Rigs"))
        push(gameFolder:FindFirstChild("Nextbots"))
        push(gameFolder:FindFirstChild("Monsters"))
        push(gameFolder:FindFirstChild("NPCs"))
        for _, child in ipairs(gameFolder:GetChildren()) do
            if child:IsA("Folder") or child:IsA("Model") then
                local lower = string.lower(child.Name)
                if string.find(lower, "nextbot", 1, true)
                    or string.find(lower, "monster", 1, true)
                    or string.find(lower, "npc", 1, true) then
                    push(child)
                end
            end
        end
    end
    push(workspace:FindFirstChild("Players"))
    push(workspace:FindFirstChild("Rigs"))
    push(workspace:FindFirstChild("Nextbots"))
    push(workspace:FindFirstChild("Monsters"))
    return containers
end

local function isMonsterModel(model)
    local okAi, ai = pcall(function()
        return model:GetAttribute("AI")
    end)
    if okAi and ai ~= nil and ai ~= false then
        return true
    end
    local okTeam, team = pcall(function()
        return model:GetAttribute("Team")
    end)
    if okTeam and team == "Nextbot" then
        return true
    end
    return false
end

local monsterScanCache = {}
local lastMonsterScan = 0

local function refreshMonsterScan()
    local now = os.clock()
    if now - lastMonsterScan < 2 then
        return
    end
    lastMonsterScan = now
    monsterScanCache = {}
    pcall(function()
        for _, descendant in ipairs(workspace:GetDescendants()) do
            if descendant:IsA("Model") and isMonsterModel(descendant) then
                monsterScanCache[#monsterScanCache + 1] = descendant
                if #monsterScanCache >= 100 then
                    break
                end
            end
        end
    end)
end

local function getModelBounds(model)
    local parts = {}
    for _, part in ipairs(model:GetDescendants()) do
        if usablePart(part) then
            local lower = string.lower(part.Name)
            if LIMB_NAMES[lower] or (part.Parent and part.Parent:IsA("Accessory")) then
                parts[#parts + 1] = part
            end
        end
    end
    if #parts < 3 then
        parts = {}
        for _, part in ipairs(model:GetDescendants()) do
            if usablePart(part) then
                parts[#parts + 1] = part
            end
        end
    end
    if #parts == 0 then
        local fallback = getModelPart(model)
        if not fallback then
            return nil
        end
        parts = { fallback }
    end
    local minX, minY, minZ = math.huge, math.huge, math.huge
    local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
    for _, part in ipairs(parts) do
        local cf = part.CFrame
        local size = part.Size
        local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
        for sx = -1, 1, 2 do
            for sy = -1, 1, 2 do
                for sz = -1, 1, 2 do
                    local pos = cf:PointToWorldSpace(Vector3.new(hx * sx, hy * sy, hz * sz))
                    if pos.X < minX then minX = pos.X end
                    if pos.Y < minY then minY = pos.Y end
                    if pos.Z < minZ then minZ = pos.Z end
                    if pos.X > maxX then maxX = pos.X end
                    if pos.Y > maxY then maxY = pos.Y end
                    if pos.Z > maxZ then maxZ = pos.Z end
                end
            end
        end
    end
    local height = maxY - minY
    local width = math.max(maxX - minX, maxZ - minZ)
    if height > 16 or height < 1.2 or width > 16 then
        local root = getModelPart(model)
        if root then
            minX, maxX = root.Position.X - 1.2, root.Position.X + 1.2
            minZ, maxZ = root.Position.Z - 1.2, root.Position.Z + 1.2
            minY, maxY = root.Position.Y - 2.7, root.Position.Y + 3.3
        end
    end
    return Vector3.new(minX, minY, minZ), Vector3.new(maxX, maxY, maxZ)
end

local function drawTarget(t, cam, model, name, color, downed, hp, maxHp, dist)
    if not cam then
        t.box.Visible = false
        t.text.Visible = false
        t.hp.Visible = false
        return
    end
    local boxMin, boxMax = getModelBounds(model)
    if not boxMin or not boxMax then
        t.box.Visible = false
        t.text.Visible = false
        t.hp.Visible = false
        return
    end
    local corners = {
        Vector3.new(boxMin.X, boxMin.Y, boxMin.Z),
        Vector3.new(boxMin.X, boxMin.Y, boxMax.Z),
        Vector3.new(boxMax.X, boxMin.Y, boxMin.Z),
        Vector3.new(boxMax.X, boxMin.Y, boxMax.Z),
        Vector3.new(boxMin.X, boxMax.Y, boxMin.Z),
        Vector3.new(boxMin.X, boxMax.Y, boxMax.Z),
        Vector3.new(boxMax.X, boxMax.Y, boxMin.Z),
        Vector3.new(boxMax.X, boxMax.Y, boxMax.Z),
    }
    local minX, maxX = math.huge, -math.huge
    local minY, maxY = math.huge, -math.huge
    local onScreen = false
    for _, pos in ipairs(corners) do
        local v, vis = cam:WorldToViewportPoint(pos)
        if vis then
            onScreen = true
        end
        if v.X < minX then minX = v.X end
        if v.X > maxX then maxX = v.X end
        if v.Y < minY then minY = v.Y end
        if v.Y > maxY then maxY = v.Y end
    end
    if not onScreen or (dist and dist > ESP.MaxDistance) then
        t.box.Visible = false
        t.text.Visible = false
        t.hp.Visible = false
        return
    end
    local boxW = maxX - minX
    local boxH = maxY - minY
    if boxW < 2 or boxH < 2 or boxW > 2000 or boxH > 2000 then
        t.box.Visible = false
        t.text.Visible = false
        t.hp.Visible = false
        return
    end
    t.box.Position = Vector2.new(minX, minY)
    t.box.Size = Vector2.new(boxW, boxH)
    t.box.Color = color
    t.box.Visible = true

    if hp and maxHp and maxHp > 0 then
        local ratio = math.clamp(hp / maxHp, 0, 1)
        local barH = boxH * ratio
        t.hp.Position = Vector2.new(minX - 6, maxY - barH)
        t.hp.Size = Vector2.new(3, math.max(barH, 0))
        t.hp.Color = hpColor(ratio)
        t.hp.Visible = barH > 1
    else
        t.hp.Visible = false
    end

    local parts = {}
    if name then table.insert(parts, name) end
    if downed then table.insert(parts, "[DOWNED]") end
    if hp then table.insert(parts, "HP:" .. hp) end
    if dist then table.insert(parts, math.floor(dist) .. "m") end

    t.text.Text = table.concat(parts, " | ")
    t.text.Position = Vector2.new((minX + maxX) / 2, minY - 16)
    t.text.Color = color
    t.text.Visible = true
end

local function safeDraw(t, ...)
    if not pcall(drawTarget, t, ...) then
        t.box.Visible = false
        t.text.Visible = false
        t.hp.Visible = false
    end
end

local function collectTargets()
    local list = {}
    local seen = {}
    local function add(model, kind)
        if not model or seen[model] then
            return
        end
        seen[model] = true
        list[#list + 1] = { model = model, kind = kind }
    end

    for _, container in ipairs(getMonsterContainers()) do
        for _, model in ipairs(container:GetChildren()) do
            if model:IsA("Model") and model.Parent then
                if isMonsterModel(model) then
                    if ESP.Monsters then
                        add(model, "monster")
                    end
                elseif ESP.Players then
                    local team = model:GetAttribute("Team")
                    if team == "PlayerTeam" and (model ~= player.Character or ESP.Self) then
                        add(model, "player")
                    end
                end
            end
        end
    end

    if ESP.Monsters then
        refreshMonsterScan()
        for _, model in ipairs(monsterScanCache) do
            if model.Parent then
                add(model, "monster")
            end
        end
    end

    getLocalCharacterObject()
    if CharacterService then
        local ok, characters = pcall(CharacterService.GetCharacters, CharacterService)
        if ok and type(characters) == "table" then
            for _, characterObject in ipairs(characters) do
                local model = nil
                pcall(function()
                    model = characterObject.Model
                end)
                if model and model.Parent and model:IsA("Model") then
                    if isMonsterModel(model) then
                        if ESP.Monsters then
                            add(model, "monster")
                        end
                    elseif ESP.Players then
                        local team = model:GetAttribute("Team")
                        if team == "PlayerTeam" and (model ~= player.Character or ESP.Self) then
                            add(model, "player")
                        end
                    end
                end
            end
        end
    end
    return list
end

local espActive = false

local function clearDrawPool()
    for key, t in pairs(drawPool) do
        pcall(function() t.box:Remove() end)
        pcall(function() t.text:Remove() end)
        pcall(function() t.hp:Remove() end)
        drawPool[key] = nil
    end
    aliveKeys = {}
    espActive = false
end

local function update()
    if not D then return end

    if not ESP.Players and not ESP.Monsters then
        if espActive or next(drawPool) ~= nil then
            clearDrawPool()
        end
        return
    end
    espActive = true
    local cam = workspace.CurrentCamera
    local targets = collectTargets()
    aliveKeys = {}

    for _, entry in ipairs(targets) do
        local model = entry.model
        local key = entry.kind .. ":" .. tostring(model)
        aliveKeys[key] = true

        local t = getDraw(key)
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local hp = humanoid and math.floor(humanoid.Health + 0.5) or nil
        local maxHp = humanoid and humanoid.MaxHealth or nil
        local dist = getDistance(model)

        if entry.kind == "player" then
            local downed = isPlayerDowned(model)
            local disp = humanoid and humanoid.DisplayName or model.Name
            local name = (disp and disp ~= "" and disp ~= "(无)") and disp or model.Name
            safeDraw(t, cam, model, name, downed and Color3.fromRGB(255, 180, 0) or Color3.fromRGB(0, 255, 128), downed, hp, maxHp, dist)
        else
            local aiName = nil
            pcall(function()
                local ai = model:GetAttribute("AI")
                if type(ai) == "string" and ai ~= "" then
                    aiName = ai
                end
            end)
            safeDraw(t, cam, model, aiName or model.Name, Color3.fromRGB(255, 60, 60), false, hp, maxHp, dist)
        end
    end

    local toRemove = {}
    for key, t in pairs(drawPool) do
        if not aliveKeys[key] then
            table.insert(toRemove, key)
        end
    end
    for _, key in ipairs(toRemove) do
        local t = drawPool[key]
        pcall(function() t.box:Remove() end)
        pcall(function() t.text:Remove() end)
        pcall(function() t.hp:Remove() end)
        drawPool[key] = nil
    end
end

task.spawn(function()
    while true do
        pcall(update)
        task.wait(0.05)
    end
end)

local speedMultiplier = 1
local speedApplied = false
local moveBaseSpeed = nil
local jumpLevel = 1
local autoJumpEnabled = false

local JUMP_STEP = 0.25
local jumpBaseHeight = nil
local jumpBaseApplied = false

local function getJumpMultiplier()
    if jumpLevel <= 0 then
        return 0
    end
    return 1 + (jumpLevel - 1) * JUMP_STEP
end

local BaseStatsModule = nil
local cachedMoveStats = {}
local nextMoveStatsScan = os.clock() + 30

local function safeRequire(instance)
    if not instance then
        return nil
    end
    local ok, result = pcall(require, instance)
    if ok then
        return result
    end
    return nil
end

local function findMovementInstance()
    local objects = ReplicatedStorage:FindFirstChild("Objects")
    local gameFolder = objects and objects:FindFirstChild("Game")
    local characterFolder = gameFolder and gameFolder:FindFirstChild("Character")
    local clientFolder = characterFolder and characterFolder:FindFirstChild("Client")
    return clientFolder and clientFolder:FindFirstChild("Movement")
end

local function findBaseStats()
    local movement = findMovementInstance()
    if not movement then
        return nil
    end
    local moveStatsInstance = movement:FindFirstChild("MoveStats")
    if not moveStatsInstance then
        return nil
    end
    local module = safeRequire(moveStatsInstance:FindFirstChild("BaseStats"))
    if type(module) ~= "table" then
        local moveStatsModule = safeRequire(moveStatsInstance)
        if type(moveStatsModule) == "table" then
            module = moveStatsModule.BaseStats
        end
    end
    if type(module) == "table" then
        return module
    end
    return nil
end

local lastCharacterServiceAttempt = 0
local cachedCharacterObject = nil
local cachedCharacterObjectAt = 0

getLocalCharacterObject = function()
    local now = os.clock()
    if cachedCharacterObject and now - cachedCharacterObjectAt < 1 then
        return cachedCharacterObject
    end
    if not CharacterService then
        if CharacterService == nil or now - lastCharacterServiceAttempt >= 5 then
            lastCharacterServiceAttempt = now
            local services = ReplicatedStorage:FindFirstChild("Services")
            local asset = services and services:FindFirstChild("Asset")
            local characterService = safeRequire(asset and asset:FindFirstChild("CharacterService"))
            CharacterService = characterService or false
        end
    end
    if not CharacterService then
        return nil
    end
    local ok, characterObject = pcall(CharacterService.GetLocalCharacter, CharacterService)
    if ok and characterObject then
        cachedCharacterObject = characterObject
        cachedCharacterObjectAt = now
        return characterObject
    end
    cachedCharacterObject = nil
    return nil
end

local function isUsableMoveStats(tbl)
    return type(tbl) == "table" and type(rawget(tbl, "Speed")) == "number"
end

local function getMoveStatsFromCharacter()
    local characterObject = getLocalCharacterObject()
    if not characterObject then
        return nil
    end
    local movement = characterObject.Movement
    if not movement then
        return nil
    end
    local moveStatsObject = movement.MoveStats
    if not moveStatsObject then
        return nil
    end
    local ok, stats = pcall(function()
        return moveStatsObject:GetMoveStats()
    end)
    if ok and isUsableMoveStats(stats) then
        return stats
    end
    return nil
end

local function collectMoveStatsTables()
    local characterStats = getMoveStatsFromCharacter()
    if characterStats then
        return { characterStats }
    end

    local now = os.clock()
    if now < nextMoveStatsScan or not player.Character then
        return cachedMoveStats
    end

    cachedMoveStats = {}
    nextMoveStatsScan = now + 60
    return cachedMoveStats
end

local function setStatIfChanged(stats, key, value)
    if rawget(stats, key) ~= value then
        stats[key] = value
        return true
    end
    return false
end

local function resolveMoveBaseSpeed()
    if moveBaseSpeed then
        return moveBaseSpeed
    end
    if BaseStatsModule then
        local value = tonumber(BaseStatsModule.Speed)
        if value and value > 0 then
            moveBaseSpeed = value
            return moveBaseSpeed
        end
    end
    local stats = getMoveStatsFromCharacter()
    if stats then
        local value = tonumber(rawget(stats, "Speed")) or 0
        if value > 0 then
            moveBaseSpeed = value
            return moveBaseSpeed
        end
    end
    return nil
end

local SPEED_CHANGE_KEY = "AeroSpeed"

local function getMoveStatsObject()
    local characterObject = getLocalCharacterObject()
    local movement = characterObject and characterObject.Movement
    return movement and movement.MoveStats
end

local function applyMoveStats()
    local mult = speedMultiplier
    local object = getMoveStatsObject()
    if not object or type(object.SpeedChange) ~= "function" then
        return
    end
    if mult == 1 and not speedApplied then
        return
    end
    local ok = pcall(function()
        if mult == 1 then
            object:SpeedChange(SPEED_CHANGE_KEY, nil)
        else
            object:SpeedChange(SPEED_CHANGE_KEY, mult)
        end
    end)
    speedApplied = ok and mult ~= 1
end

local function getLiveMoveStats()
    local stats = getMoveStatsFromCharacter()
    if stats then
        return stats
    end
    for _, cachedStats in ipairs(collectMoveStatsTables()) do
        if isUsableMoveStats(cachedStats) then
            return cachedStats
        end
    end
    return nil
end

local function loadJumpBase()
    if BaseStatsModule then
        local value = tonumber(BaseStatsModule.JumpHeight)
        if value and value > 0 then
            jumpBaseHeight = value
            return value
        end
    end
    return jumpBaseHeight
end

local function captureJumpBase()
    if jumpBaseHeight then
        return
    end
    local stats = getLiveMoveStats()
    if not stats then
        return
    end
    local value = tonumber(rawget(stats, "JumpHeight")) or 0
    if value > 0 then
        jumpBaseHeight = value
    end
end

local function applyJumpState()
    local baseHeight = loadJumpBase()
    if not baseHeight then
        return
    end
    local targetHeight = baseHeight * getJumpMultiplier()
    local stats = getLiveMoveStats()

    if stats and jumpLevel > 1 then
        pcall(setStatIfChanged, stats, "JumpHeight", targetHeight)
    end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if humanoid and jumpLevel > 1 then
        pcall(function()
            if humanoid.UseJumpPower ~= false then
                humanoid.UseJumpPower = false
            end
            if humanoid.JumpHeight ~= targetHeight then
                humanoid.JumpHeight = targetHeight
            end
        end)
    end
    if stats then
        jumpBaseApplied = true
    end
end

local function setJumpLevel(value)
    jumpLevel = value
    pcall(applyJumpState)
end

local function applySpeed(value)
    speedMultiplier = value
    pcall(applyMoveStats)
end

local function characterAttemptJump()
    local character = player.Character
    if not character then
        return
    end
    local characterObject = getLocalCharacterObject()
    if characterObject then
        local ok = pcall(function()
            characterObject:AttemptJump()
        end)
        if ok then
            return
        end
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        pcall(function()
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end)
    end
end

local lastBaseStatsAttempt = 0
task.spawn(function()
    lastBaseStatsAttempt = os.clock()
    BaseStatsModule = findBaseStats()
    if not BaseStatsModule then
        lastBaseStatsAttempt = 0
        captureJumpBase()
    end
    pcall(applyMoveStats)
    pcall(applyJumpState)
    for _ = 1, 20 do
        if jumpBaseApplied then
            break
        end
        task.wait(0.25)
        pcall(applyMoveStats)
        pcall(applyJumpState)
    end
    while true do

        task.wait(5)
        if not BaseStatsModule then
            local now = os.clock()
            if now - lastBaseStatsAttempt >= 15 then
                lastBaseStatsAttempt = now
                BaseStatsModule = findBaseStats()
            end
        end
        pcall(applyMoveStats)
        if jumpLevel > 1 or not jumpBaseApplied then
            pcall(applyJumpState)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        pcall(applyMoveStats)
    end
end)

player.CharacterAdded:Connect(function()
    cachedCharacterObject = nil
    cachedCharacterObjectAt = 0
    task.delay(1, function()
        captureJumpBase()
        pcall(applyMoveStats)
        pcall(applyJumpState)
    end)
end)

local lastJumpTime = 0
local function hookAutoJump(char)
    local humanoid = char:WaitForChild("Humanoid")
    humanoid.StateChanged:Connect(function(_, new)
        if not autoJumpEnabled then return end
        if new == Enum.HumanoidStateType.Landed or new == Enum.HumanoidStateType.Running then
            task.delay(0.1, function()
                if not autoJumpEnabled then return end
                local now = tick()
                if now - lastJumpTime < 0.3 then return end
                lastJumpTime = now
                characterAttemptJump()
            end)
        end
    end)
end
player.CharacterAdded:Connect(hookAutoJump)
if player.Character then hookAutoJump(player.Character) end

task.spawn(function()
    while true do
        task.wait(0.1)
        if autoJumpEnabled then
            pcall(function()
                local characterObject = getLocalCharacterObject()
                local grounded = nil
                if characterObject then
                    local dataRegistry = characterObject.DataRegistry
                    if dataRegistry and dataRegistry.Get then
                        grounded = dataRegistry:Get("Grounded")
                    end
                end
                if grounded == nil then
                    local character = player.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    grounded = humanoid ~= nil and humanoid.FloorMaterial ~= Enum.Material.Air
                end
                if grounded then
                    local now = tick()
                    if now - lastJumpTime < 0.3 then
                        return
                    end
                    lastJumpTime = now
                    characterAttemptJump()
                end
            end)
        end
    end
end)

local autoRevive = false

local EvadeNet = {}

do
    local function isRemoteEvent(instance)
        if not instance then
            return false
        end
        local ok, result = pcall(function()
            return instance:IsA("RemoteEvent") or instance:IsA("UnreliableRemoteEvent")
        end)
        return ok and result
    end

    local function fireModeRemote(remote, argument)
        if not isRemoteEvent(remote) then
            return false
        end
        local ok = pcall(function()
            remote:FireServer(argument)
        end)
        return ok
    end

    local function tryPlayerModeRoot(root)
        if not root then
            return false
        end
        local playerFolder = root:FindFirstChild("Player")
        if playerFolder then
            if fireModeRemote(playerFolder:FindFirstChild("ChangePlayerMode"), true) then
                return true
            end
            if fireModeRemote(playerFolder:FindFirstChild("SetPlayerMode"), true) then
                return true
            end
        end
        for _, name in ipairs({ "ChangePlayerMode", "SetPlayerMode" }) do
            local ok, found = pcall(function()
                return root:FindFirstChild(name, true)
            end)
            if ok and fireModeRemote(found, true) then
                return true
            end
        end
        return false
    end

    local function findRoot(name)
        return ReplicatedStorage:FindFirstChild(name)
    end

    local function findRemote(remoteName, folderName)
        for _, rootName in ipairs({ "Events", "Remotes", "Shared" }) do
            local root = findRoot(rootName)
            if root then
                local parent = root
                if folderName then
                    parent = root:FindFirstChild(folderName)
                end
                if parent then
                    local remote = parent:FindFirstChild(remoteName)
                    if remote and isRemoteEvent(remote) then
                        return remote
                    end
                end
            end
        end
        return nil
    end

    EvadeNet.changeMode = findRemote("ChangePlayerMode", "Player") or findRemote("ChangePlayerMode")
    EvadeNet.respawn = findRemote("Respawn") or findRemote("Respawn", "Player") or findRemote("Respawn", "Character")
    EvadeNet.interact = findRemote("Interact", "Character") or findRemote("Revive", "Character")
    EvadeNet.compat = true

    function EvadeNet.FireRespawnCompat()
        local roots = {}
        for _, rootName in ipairs({ "Remotes", "Events" }) do
            local root = findRoot(rootName)
            if root then
                roots[#roots + 1] = root
            end
        end
        for _, root in ipairs(roots) do
            if tryPlayerModeRoot(root) then
                return true
            end
        end
        local services = ReplicatedStorage:FindFirstChild("Services")
        local ui = services and services:FindFirstChild("UI")
        for _, root in ipairs(roots) do
            local ok, remote = pcall(function()
                return root:FindFirstChild("SetPlayerMode", true)
            end)
            if ok and isRemoteEvent(remote) then
                local fired = pcall(function()
                    remote:FireServer(ui and ui.GameUIService)
                end)
                if fired then
                    return true
                end
            end
        end
        return false
    end

    function EvadeNet.FireRespawnSafe()
        -- 远端可能是进游戏后才创建的，这里再找一次
        if not EvadeNet.changeMode then
            EvadeNet.changeMode = findRemote("ChangePlayerMode", "Player") or findRemote("ChangePlayerMode")
        end
        if not EvadeNet.respawn then
            EvadeNet.respawn = findRemote("Respawn") or findRemote("Respawn", "Player") or findRemote("Respawn", "Character")
        end
        if EvadeNet.changeMode then
            local ok = pcall(function()
                EvadeNet.changeMode:FireServer(true)
            end)
            if ok then
                return true
            end
        end
        if EvadeNet.respawn then
            local ok = pcall(function()
                EvadeNet.respawn:FireServer()
            end)
            if ok then
                return true
            end
        end
        return false
    end
end

local function isDowned()
    return isPlayerDowned(player.Character)
end

-- 自动复活：只处理倒地
do
    local downedSince = 0
    local lastFire = 0

    local function fireRevive()
        local ok, fired = pcall(EvadeNet.FireRespawnCompat)
        if not ok or not fired then
            pcall(EvadeNet.FireRespawnSafe)
        end
    end

    local function tryAutoRevive()
        if not autoRevive then
            downedSince = 0
            return
        end
        if not isDowned() then
            downedSince = 0
            return
        end
        local now = tick()
        if downedSince == 0 then
            downedSince = now
            return
        end
        if now - downedSince < 0.05 then
            return
        end
        if now - lastFire < 1.5 then
            return
        end
        lastFire = now
        fireRevive()
    end

    task.spawn(function()
        while true do
            task.wait(0.05)
            pcall(tryAutoRevive)
        end
    end)
end
local platformEnabled = false
local platformHeight = 400
local platform = nil
local mapCenter = nil
local hasCenter = false
local cachedPartsCenter = nil
local lastFallbackScan = 0
local cachedSpawnCenter = nil
local lastSpawnScan = 0

local platformTeleportSuppressedUntil = 0

local function median(t)
    if #t == 0 then return nil end
    table.sort(t)
    return t[math.floor(#t / 2) + 1]
end

local function destroyPlatform()
    if platform then
        pcall(function() platform:Destroy() end)
        platform = nil
    end
end

local function buildPlatform()
    if not mapCenter then return end
    destroyPlatform()
    platform = Instance.new("Part")
    platform.Name = "SkyPlatform"
    platform.Size = Vector3.new(300, 4, 300)
    platform.Anchored = true
    platform.CanCollide = true
    platform.Material = Enum.Material.Glass
    platform.Transparency = 0.4
    platform.Color = Color3.fromRGB(200, 230, 255)
    platform.CastShadow = false
    platform.Reflectance = 0.1
    platform.Position = Vector3.new(mapCenter.X, mapCenter.Y + platformHeight, mapCenter.Z)
    platform.Parent = workspace
end

local function scanContainers(scan)
    local gameFolder = workspace:FindFirstChild("Game")
    if gameFolder then
        local result = scan(gameFolder)
        if result then
            return result
        end
    end
    return scan(workspace)
end

local function centerFromSpawns()
    return scanContainers(function(root)
        local xs, ys, zs = {}, {}, {}
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("SpawnLocation") then
                xs[#xs + 1] = obj.Position.X
                ys[#ys + 1] = obj.Position.Y
                zs[#zs + 1] = obj.Position.Z
            end
        end
        if #xs == 0 then
            return nil
        end
        return Vector3.new(median(xs), median(ys), median(zs))
    end)
end

local function centerFromParts()
    return scanContainers(function(root)
        local xs, zs = {}, {}
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Anchored then
                local sz = obj.Size
                if sz.X < 500 and sz.Z < 500 then
                    xs[#xs + 1] = obj.Position.X
                    zs[#zs + 1] = obj.Position.Z
                end
            end
        end
        if #xs == 0 then
            return nil
        end
        return Vector3.new(median(xs), 0, median(zs))
    end)
end

local function rescanCenter()
    local now = tick()

    if now - lastSpawnScan >= 10 then
        lastSpawnScan = now
        cachedSpawnCenter = centerFromSpawns()
    end

    local newCenter = nil
    local groundY = 0
    local spawnCenter = cachedSpawnCenter
    if spawnCenter then
        newCenter = spawnCenter
        groundY = spawnCenter.Y
    else
        if not cachedPartsCenter or (now - lastFallbackScan >= 60) then
            cachedPartsCenter = centerFromParts()
            lastFallbackScan = now
        end
        if not cachedPartsCenter then return end
        local char = player.Character
        local root = char and getRoot(char)
        groundY = (root and root.Position.Y > -1000) and root.Position.Y or 0
        newCenter = Vector3.new(cachedPartsCenter.X, groundY, cachedPartsCenter.Z)
    end

    if not hasCenter then
        mapCenter = Vector3.new(newCenter.X, groundY, newCenter.Z)
        hasCenter = true
        buildPlatform()
        return
    end

    local moved = Vector3.new(newCenter.X - mapCenter.X, 0, newCenter.Z - mapCenter.Z).Magnitude
    if moved > 150 then
        mapCenter = Vector3.new(newCenter.X, groundY, newCenter.Z)
        buildPlatform()
    end
end

local function clearForces(char)
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BodyVelocity") or v:IsA("BodyForce") or v:IsA("LinearVelocity") then
            pcall(function() v:Destroy() end)
        end
    end
end

local function teleportToPlatform()
    if not platformEnabled or not platform then return end
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    clearForces(char)

    local target = Vector3.new(platform.Position.X, platform.Position.Y + platform.Size.Y / 2 + 3, platform.Position.Z)
    char:PivotTo(CFrame.new(target))

    pcall(function()
        root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
    end)

    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        Camera.CameraSubject = humanoid
    end
    Camera.CFrame = CFrame.lookAt(target + Vector3.new(0, 5, 12), target)
end

local platformPinned = false

local function platformPinAnchor()
    if not platform then return nil end
    return Vector3.new(platform.Position.X, platform.Position.Y + platform.Size.Y / 2 + 3, platform.Position.Z)
end

local function setPlatformCollide(state)
    if platform and platform.Parent then
        pcall(function() platform.CanCollide = state end)
    end
end

local function snapCore(root, anchor)
    root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
    local current = root.CFrame
    root.CFrame = CFrame.new(anchor) * (current - current.Position)
end

local function snapToPlatformAnchor()
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local anchor = platformPinAnchor()
    if not root or not anchor then return end
    pcall(snapCore, root, anchor)
end

local function pinToPlatform()
    if not platformEnabled or not platform then
        platformPinned = false
        return
    end
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root or not platformPinAnchor() then
        platformPinned = false
        return
    end
    platformPinned = true
    setPlatformCollide(true)
    snapToPlatformAnchor()
end

local function unpinPlatform()
    platformPinned = false
    setPlatformCollide(false)
end

local function destroyPlatformPin()
    platformPinned = false
    setPlatformCollide(false)
end

local function returnToPlatform()
    if not platformEnabled then return end
    pcall(teleportToPlatform)
    platformTeleportSuppressedUntil = tick() + 0.5
    pcall(pinToPlatform)
end

RunService.Heartbeat:Connect(function()
    if not platformPinned or not platformEnabled then return end
    snapToPlatformAnchor()
end)

RunService.RenderStepped:Connect(function()
    if not platformPinned or not platformEnabled then return end
    snapToPlatformAnchor()
end)

task.spawn(function()
    local lastRescan = 0

    while true do
        task.wait(0.1)
        if not platformEnabled then
            destroyPlatformPin()
            continue
        end

        local char = player.Character
        if not char then
            destroyPlatformPin()
            continue
        end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then
            destroyPlatformPin()
            continue
        end

        local now = tick()
        if now - lastRescan >= 20 then
            lastRescan = now
            rescanCenter()
        end

        if not platform or not platform.Parent then
            if hasCenter then buildPlatform() end
        end

        if not platform then
            destroyPlatformPin()
            continue
        end

        local top = platform.Position.Y + platform.Size.Y / 2
        local anchor = Vector3.new(platform.Position.X, top + 3, platform.Position.Z)
        local dropped = root.Position.Y < (top - 25)
        local flat = Vector3.new(root.Position.X, 0, root.Position.Z)
        local flatAnchor = Vector3.new(anchor.X, 0, anchor.Z)
        local farAway = (flat - flatAnchor).Magnitude > math.max(platform.Size.X * 0.15, 20)

        if now < platformTeleportSuppressedUntil then
            destroyPlatformPin()
        elseif dropped or farAway then
            teleportToPlatform()
            pinToPlatform()
        elseif isDowned() then
            platformPinned = false
            setPlatformCollide(true)
        else
            pinToPlatform()
        end
    end
end)

player.CharacterAdded:Connect(function(char)
    task.wait(1)
    char:WaitForChild("HumanoidRootPart", 5)
    if platformEnabled then
        teleportToPlatform()
        pinToPlatform()
    end
end)

local rescueEnabled = false
local rescueCurrentTarget = nil
local rescueSelfDowned = false
local rescueVelocity = nil

local rescueCFG = {
    HoverHeight = 3,
    FlySpeed = 2500,
    ArriveDist = 3,
    HoldDistance = 15,
    PressE = true,
    PressInterval = 0.02,
    TargetSwitchDelay = 1.5,
    MaxDistance = 3000,
    UpdateInterval = 0.03,
}

local function findDownedPlayer()
    local container = getGamePlayersContainer()
    if not container then return nil end
    local best, bestDist = nil, math.huge
    local myChar = player.Character
    local myRoot = myChar and getRoot(myChar)
    for _, model in ipairs(container:GetChildren()) do
        if model:IsA("Model") and model ~= myChar and model:GetAttribute("Team") == "PlayerTeam" then
            if isPlayerDowned(model) then
                local root = getRoot(model)
                if root then
                    local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 0
                    if dist <= rescueCFG.MaxDistance and dist < bestDist then
                        best, bestDist = model, dist
                    end
                end
            end
        end
    end
    return best
end

local function getRescueVelocity(char)
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    if not rescueVelocity or rescueVelocity.Parent ~= root then
        if rescueVelocity then pcall(function() rescueVelocity:Destroy() end) end
        rescueVelocity = Instance.new("BodyVelocity")
        rescueVelocity.Name = "RescueVelocity"
        rescueVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        rescueVelocity.Velocity = Vector3.new(0, 0, 0)
        rescueVelocity.Parent = root
    end
    return rescueVelocity
end

local function destroyRescueVelocity(stop)
    if rescueVelocity then
        pcall(function() rescueVelocity:Destroy() end)
        rescueVelocity = nil
    end
    if stop then
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            end)
        end
    end
end

local function rescueRestoreMove()
    local char = player.Character
    if char then
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 16
            pcall(applyJumpState)
        end
    end
    destroyRescueVelocity()
end

local rescueKeyDown = false
local rescueNextTap = 0
local rescueNextRelease = 0

local function rescueSetKeyDown(down)
    if down == rescueKeyDown then
        return
    end
    rescueKeyDown = down
    pcall(function()
        VirtualInputManager:SendKeyEvent(down, Enum.KeyCode.E, false, game)
    end)
end

local function rescueTapE()
    local now = os.clock()
    if rescueKeyDown then
        if rescueNextRelease > 0 and now >= rescueNextRelease then
            rescueSetKeyDown(false)
            rescueNextRelease = 0
            rescueNextTap = now + 0.05
        end
        return
    end
    if now >= rescueNextTap then
        rescueSetKeyDown(true)
        rescueNextRelease = now + 0.04
        rescueNextTap = now + 0.09
    end
end

local function rescueReleaseKey()
    rescueSetKeyDown(false)
    rescueNextTap = 0
    rescueNextRelease = 0
end

local function handleSelfDowned()
    rescueSelfDowned = true
    rescueReleaseKey()
    rescueCurrentTarget = nil
    rescueRestoreMove()
end

task.spawn(function()
    while true do
        task.wait(rescueCFG.UpdateInterval)

        if not rescueEnabled then
            rescueReleaseKey()
            rescueCurrentTarget = nil
            destroyRescueVelocity()
            continue
        end

        local myChar = player.Character
        if not myChar then continue end

        if isDowned() then
            handleSelfDowned()
            continue
        end

        if rescueSelfDowned then
            rescueSelfDowned = false
        end

        if rescueCurrentTarget and not isPlayerDowned(rescueCurrentTarget) then
            rescueReleaseKey()
            rescueCurrentTarget = nil
            destroyRescueVelocity(true)
            if platformEnabled then
                returnToPlatform()
            end
            task.wait(rescueCFG.TargetSwitchDelay)
            continue
        end

        if not rescueCurrentTarget then
            rescueCurrentTarget = findDownedPlayer()
        end

        if not rescueCurrentTarget then
            rescueReleaseKey()
            destroyRescueVelocity()
            continue
        end

        local targetRoot = getRoot(rescueCurrentTarget)
        if not targetRoot then
            rescueReleaseKey()
            rescueCurrentTarget = nil
            destroyRescueVelocity(true)
            continue
        end

        local myRoot = myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot then continue end

        if platformEnabled then
            platformTeleportSuppressedUntil = tick() + 1.5
            unpinPlatform()
            if myRoot.Position.Y - targetRoot.Position.Y > 60 then
                local landing = targetRoot.Position + Vector3.new(0, rescueCFG.HoverHeight + 20, 0)
                pcall(function()
                    myChar:PivotTo(CFrame.new(landing))
                end)
            end
        end

        local targetPos = targetRoot.Position + Vector3.new(0, rescueCFG.HoverHeight, 0)
        local diff = targetPos - myRoot.Position
        local dist = diff.Magnitude

        local bv = getRescueVelocity(myChar)
        if bv then
            if dist > rescueCFG.ArriveDist then
                local speed = rescueCFG.FlySpeed
                local maxStep = dist / math.max(rescueCFG.UpdateInterval, 0.01)
                speed = math.min(speed, maxStep)
                bv.Velocity = diff.Unit * speed
            else
                bv.Velocity = Vector3.new(0, 0, 0)
            end
        end

        if dist < rescueCFG.HoldDistance then
            rescueTapE()
        else
            rescueReleaseKey()
        end
    end
end)

local itemFarmEnabled = false
local itemFarmPickupDelay = 0.15
local itemFarmBlacklist = {}

local function getEffectsFolder()
    local effects = workspace:FindFirstChild("Effects")
    if effects then
        return effects
    end
    local gameFolder = workspace:FindFirstChild("Game")
    return gameFolder and gameFolder:FindFirstChild("Effects")
end

local function getTicketContainer()
    local effects = getEffectsFolder()
    if not effects then
        return nil
    end
    return effects:FindFirstChild("Tickets")
end

local function itemPosition(item)
    if item:IsA("BasePart") then
        return item.Position
    end
    if item:IsA("Model") or item:IsA("Tool") then
        local primary = item.PrimaryPart
        if primary then
            return primary.Position
        end
        local part = item:FindFirstChildWhichIsA("BasePart", true)
        if part then
            return part.Position
        end
        local ok, pivot = pcall(function()
            return item:GetPivot().Position
        end)
        if ok then
            return pivot
        end
    end
    return nil
end

local function getVisiblePart(item)
    if item:IsA("BasePart") then
        if item.Transparency < 0.95 then
            return item
        end
        return nil
    end
    local primary = nil
    if item:IsA("Model") then
        primary = item.PrimaryPart
    end
    if primary and primary.Transparency < 0.95 then
        return primary
    end
    for _, descendant in ipairs(item:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Transparency < 0.95 then
            return descendant
        end
    end
    return nil
end

local function getTicketPosition(ticket, part)
    if ticket:IsA("BasePart") then
        return ticket.Position
    end
    if ticket:IsA("Model") then
        local ok, box = pcall(function()
            return ticket:GetBoundingBox()
        end)
        if ok and box then
            return box.Position
        end
    end
    if part then
        return part.Position
    end
    return itemPosition(ticket)
end

local function collectActiveTickets()
    local container = getTicketContainer()
    if not container then
        return {}
    end
    local result = {}
    local function walk(folder, depth)
        if depth > 4 then
            return
        end
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("Folder") then
                walk(child, depth + 1)
            elseif child:IsA("Model") or child:IsA("Tool") or child:IsA("BasePart") then
                local part = nil
                if child:IsA("BasePart") then
                    part = child
                else
                    part = getVisiblePart(child)
                end
                if part then
                    local position = getTicketPosition(child, part)
                    if position then
                        result[#result + 1] = { object = child, part = part, position = position }
                    end
                end
            end
        end
    end
    walk(container, 0)
    return result
end

local function pressE()
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    end)
    task.wait(0.05)
    pcall(function()
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
    end)
end

local function fireTouch(rootPart, part)
    if type(firetouchinterest) ~= "function" then
        return false
    end
    local ok = pcall(function()
        firetouchinterest(rootPart, part, false)
    end)
    task.wait(0.03)
    pcall(function()
        firetouchinterest(rootPart, part, true)
    end)
    return ok
end

local function interactTicket(rootPart, ticket, part)
    local prompt = ticket:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt and prompt.Enabled then
        if type(fireproximityprompt) == "function" then
            if pcall(fireproximityprompt, prompt) then
                return
            end
        end
        local ok = pcall(function()
            prompt:InputHoldBegin()
            task.wait(math.clamp(tonumber(prompt.HoldDuration) or 0, 0, 0.4))
            prompt:InputHoldEnd()
        end)
        if ok then
            return
        end
    end
    local clickDetector = ticket:FindFirstChildWhichIsA("ClickDetector", true)
    if clickDetector and type(fireclickdetector) == "function" then
        if pcall(fireclickdetector, clickDetector) then
            return
        end
    end
    if fireTouch(rootPart, part) then
        return
    end
    pressE()
end

task.spawn(function()
    while true do
        task.wait(0.1)
        if not itemFarmEnabled then
            itemFarmBlacklist = {}
            continue
        end
        local container = getTicketContainer()
        if not container then
            continue
        end
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then
            continue
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            continue
        end
        local downedOk, downedValue = pcall(function()
            return character:GetAttribute("Downed")
        end)
        if downedOk and downedValue == true then
            continue
        end

        local now = tick()
        local best = nil
        local bestDistance = math.huge
        for _, entry in ipairs(collectActiveTickets()) do
            local blacklistedUntil = itemFarmBlacklist[entry.object]
            if not blacklistedUntil or now >= blacklistedUntil then
                local distance = (entry.position - root.Position).Magnitude
                if distance < bestDistance then
                    best, bestDistance = entry, distance
                end
            end
        end
        if not best then
            continue
        end

        if platformEnabled then
            platformTeleportSuppressedUntil = tick() + 2
            unpinPlatform()
        end

        pcall(function()
            character:PivotTo(CFrame.new(best.position + Vector3.new(0, 3, 0)))
        end)
        task.wait(0.08)
        pcall(function()
            character:PivotTo(CFrame.new(best.position))
        end)
        task.wait(0.05)
        interactTicket(root, best.object, best.part)
        task.wait(itemFarmPickupDelay)

        local stillThere = best.object.Parent ~= nil and getVisiblePart(best.object) ~= nil
        if stillThere then
            itemFarmBlacklist[best.object] = tick() + 1.5
        end

        if platformEnabled then
            returnToPlatform()
        end
    end
end)

local boomboxEnabled = false
local bbCurrent = nil
local bbSongId = 1840041514
local bbVolume = 1
local bbPlaying = true

local bbSongs = {
    {"Getting Higher", 1840041514},
    {"Christmas Rock", 1839286325},
    {"21st Century", 1837367459},
    {"Clap", 1843663202},
    {"Moon King", 1842514702},
    {"Pull Over", 1839983980},
    {"Watcha Don", 1837908256},
    {"Jingle Bells", 1839286187},
    {"Funky Agent", 1839322710},
    {"Teach Me", 1836515657},
}

local bbSkin = nil
pcall(function()
    bbSkin = ReplicatedStorage.Items.BaseItems.Boomboxes.Boombox
end)

local function bbFindSound()
    local holders = {player.Character, getGamePlayersContainer()}
    for _, h in ipairs(holders) do
        if h then
            for _, d in ipairs(h:GetDescendants()) do
                if d:IsA("Sound") and d.Name == "LocalMusic" then return d end
            end
        end
    end
    return nil
end

local function bbApplySong(id)
    bbSongId = id
    local s = bbFindSound()
    if s then
        s.SoundId = "rbxassetid://" .. id
        if bbPlaying then s:Play() end
    end
end

local function bbSetVolume(v)
    bbVolume = v / 100
    local s = bbFindSound()
    if s then s.Volume = bbVolume end
end

local function bbFindPart(model)
    for _, d in ipairs(model:GetDescendants()) do
        if d.Name == "Boombox" and d:IsA("BasePart") then return d end
    end
    return nil
end

local function bbFindWeld(model)
    for _, d in ipairs(model:GetDescendants()) do
        if d.Name == "Boombox" and d:IsA("Weld") then return d end
    end
    return nil
end

local function bbGetModel()
    local pf = getGamePlayersContainer()
    if not pf then return nil end
    local fb = nil
    for _, m in ipairs(pf:GetChildren()) do
        if m:IsA("Model") then
            if m.Name == player.Name then return m end
            if not fb and m:GetAttribute("Team") == "PlayerTeam" then fb = m end
        end
    end
    return fb
end

local function bbFindAnchor(model)
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") and d.Name == "UpperTorso" then return d end
    end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") and d.Name == "Torso" then return d end
    end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") and d.Name == "HumanoidRootPart" then return d end
    end
    return nil
end

local function bbDestroy()
    if bbCurrent and bbCurrent.bb and bbCurrent.bb.Parent then
        pcall(function() bbCurrent.bb:Destroy() end)
    end
    bbCurrent = nil
end

local function bbBuild()
    if not bbSkin then return end
    local model = bbGetModel()
    local anchor = model and bbFindAnchor(model)
    if not model or not anchor then return end

    if bbCurrent and bbCurrent.bb and bbCurrent.bb.Parent and bbCurrent.anchor == anchor then
        return
    end

    local templateName = (anchor.Name == "Torso") and "CharacterClassic" or "Character"
    local template = bbSkin:FindFirstChild(templateName)
    if not template then return end
    local bbT = bbFindPart(template)
    if not bbT then return end

    bbDestroy()

    local bb = bbT:Clone()
    bb.Name = "LocalBoombox"
    bb.Anchored = false
    bb.CanCollide = false
    bb.Massless = true
    for _, c in ipairs(bb:GetChildren()) do
        if c:IsA("JointInstance") then c:Destroy() end
    end

    local weldT = bbFindWeld(template)
    local rel = weldT and (weldT.C0 * weldT.C1:Inverse()) or CFrame.new(0, 0, -1.2)
    bb.CFrame = anchor.CFrame * rel
    bb.Parent = model

    for _, d in ipairs(model:GetDescendants()) do
        if d.Name == "LocalBoombox" and d ~= bb then
            pcall(function() d:Destroy() end)
        end
    end

    local w = Instance.new("Weld")
    w.Part0 = anchor
    w.Part1 = bb
    w.C0 = rel
    w.C1 = CFrame.new()
    w.Parent = bb

    local s = Instance.new("Sound")
    s.Name = "LocalMusic"
    s.SoundId = "rbxassetid://" .. bbSongId
    s.Volume = bbVolume
    s.Looped = true
    s.Parent = bb
    if bbPlaying then s:Play() end

    bbCurrent = {bb = bb, anchor = anchor}
end

task.spawn(function()
    while true do
        task.wait(1)
        if not boomboxEnabled then continue end
        pcall(bbBuild)
    end
end)

local TabEsp = Window:Tab({
    Title = "ESP",
})
local TabMove = Window:Tab({
    Title = "Movement",
})
local TabRevive = Window:Tab({
    Title = "Revive",
})
local TabItems = Window:Tab({
    Title = "Farm",
})
local TabMusic = Window:Tab({
    Title = "Music",
})
local TabInfo = Window:Tab({
    Title = "Keys",
})

Window:SelectTab(1)

TabEsp:Toggle({
    Title = "Player Boxes",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        ESP.Players = state
    end
})

TabEsp:Toggle({
    Title = "Monster Boxes",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        ESP.Monsters = state
    end
})

TabEsp:Toggle({
    Title = "Show Self",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        ESP.Self = state
    end
})

TabEsp:Slider({
    Title = "Max Distance",
    Step = 1,
    Value = {
        Min = 100,
        Max = 5000,
        Default = 2500,
    },
    Callback = function(value)
        ESP.MaxDistance = value
    end
})

autoJumpToggleRef = TabMove:Toggle({
    Title = "Auto Jump",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        autoJumpEnabled = state
    end
})

TabMove:Slider({
    Title = "Speed Multiplier",
    Step = 0.1,
    Value = {
        Min = 1,
        Max = 10,
        Default = 1,
    },
    Callback = function(value)
        applySpeed(value)
    end
})

TabMove:Slider({
    Title = "Jump Height",
    Step = 1,
    Value = {
        Min = 1,
        Max = 100,
        Default = 1,
    },
    Callback = function(value)
        setJumpLevel(value)
    end
})

TabMove:Toggle({
    Title = "Sky Platform",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        platformEnabled = state
        if state then
            rescanCenter()
        else
            destroyPlatformPin()
            destroyPlatform()
        end
    end
})

TabMove:Slider({
    Title = "Platform Height",
    Step = 1,
    Value = {
        Min = 100,
        Max = 2000,
        Default = 400,
    },
    Callback = function(value)
        platformHeight = value
        if platform then
            buildPlatform()
        end
    end
})

TabMove:Button({
    Title = "Teleport to Platform",
    Callback = function()
        teleportToPlatform()
        pinToPlatform()
    end
})

TabRevive:Toggle({
    Title = "Auto Revive",
    Type = "Checkbox",
    Desc = "Automatically get up when downed",
    Value = false,
    Callback = function(state)
        autoRevive = state
    end
})

TabRevive:Toggle({
    Title = "Auto Revive (Compat)",
    Type = "Checkbox",
    Value = true,
    Callback = function(state)
        EvadeNet.compat = state
    end
})

TabRevive:Toggle({
    Title = "Auto Rescue",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        rescueEnabled = state
        if not state then
            rescueReleaseKey()
            rescueCurrentTarget = nil
            rescueSelfDowned = false
            rescueRestoreMove()
        end
    end
})

TabItems:Toggle({
    Title = "Auto Collect Event Items",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        itemFarmEnabled = state
    end
})

TabItems:Slider({
    Title = "Pickup Interval",
    Step = 0.01,
    Value = {
        Min = 0.05,
        Max = 0.6,
        Default = 0.15,
    },
    Callback = function(value)
        itemFarmPickupDelay = value
    end
})

TabMusic:Toggle({
    Title = "Equip Boombox",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        boomboxEnabled = state
        if not state then
            bbDestroy()
        end
    end
})

for _, v in ipairs(bbSongs) do
    TabMusic:Button({
        Title = v[1],
        Desc = tostring(v[2]),
        Callback = function()
            bbApplySong(v[2])
            WindUI:Notify({
                Title = "Now Playing",
                Content = v[1],
                Duration = 2
            })
        end
    })
end

TabMusic:Slider({
    Title = "Volume",
    Step = 1,
    Value = {
        Min = 0,
        Max = 100,
        Default = 100,
    },
    Callback = function(value)
        bbSetVolume(value)
    end
})

TabMusic:Toggle({
    Title = "Playing",
    Type = "Checkbox",
    Value = true,
    Callback = function(state)
        bbPlaying = state
        local s = bbFindSound()
        if s then
            if state then
                s:Play()
            else
                s:Pause()
            end
        end
    end
})

TabMusic:Button({
    Title = "Stop",
    Callback = function()
        local s = bbFindSound()
        if s then s:Stop() end
    end
})

TabMusic:Input({
    Title = "Custom ID",
    Placeholder = "Enter song ID",
    Callback = function(v)
        customId = tonumber(v)
    end
})

TabMusic:Button({
    Title = "Play Custom",
    Callback = function()
        if customId and customId > 0 then
            bbApplySong(customId)
            WindUI:Notify({
                Title = "Now Playing",
                Content = "ID " .. tostring(customId),
                Duration = 2
            })
        end
    end
})

TabInfo:Paragraph({
    Title = "Show / Hide UI",
    Desc = "Press Insert or F2"
})

TabInfo:Paragraph({
    Title = "Toggle Auto Jump",
    Desc = "Press Home or F3"
})

task.spawn(function()
    local brokenTicks = 0
    while true do
        task.wait(1)
        local ok = pcall(function()
            local pg = player:FindFirstChildOfClass("PlayerGui")
            if not pg then
                brokenTicks = 0
                return
            end
            local gameGui = pg:FindFirstChild("Game")
            local shared = pg:FindFirstChild("Shared")
            if not (gameGui and shared) then
                brokenTicks = 0
                return
            end
            local char = player.Character
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
            local downed = char and char:GetAttribute("Downed")
            local healthy = humanoid == nil or humanoid.Health > 0
            if (not gameGui.Enabled) and (not shared.Enabled) and healthy and not downed then
                brokenTicks = brokenTicks + 1
                if brokenTicks >= 2 then
                    gameGui.Enabled = true
                    shared.Enabled = true
                    brokenTicks = 0
                    local hud = gameGui:FindFirstChild("HUD")
                    local interactors = hud and hud:FindFirstChild("Interactors")
                    local popups = interactors and interactors:FindFirstChild("Popups")
                    if popups then
                        for _, child in ipairs(popups:GetChildren()) do
                            if child.Visible then
                                pcall(function()
                                    child.Visible = false
                                end)
                            end
                        end
                    end
                end
            else
                brokenTicks = 0
            end
        end)
        if not ok then
            brokenTicks = 0
        end
    end
end)

local UI_HIDE_KEYS = { Enum.KeyCode.Insert, Enum.KeyCode.F2 }
local AUTO_JUMP_KEYS = { Enum.KeyCode.Home, Enum.KeyCode.F3 }
local uiHidden = false

local UI_SCREEN_GUI_FIELDS = { "ScreenGui", "NotificationGui", "DropdownGui", "TooltipGui" }

local function setWindUiEnabled(enabled)
    for _, field in ipairs(UI_SCREEN_GUI_FIELDS) do
        local gui = WindUI[field]
        if gui then
            pcall(function()
                gui.Enabled = enabled
            end)
        end
    end
end

local function hideOpenButton()
    pcall(function()
        local openButton = Window.OpenButtonMain
        if openButton then
            openButton:Visible(false)
        end
    end)
end

local function setUiHidden(hidden)
    uiHidden = hidden
    pcall(function()
        Window.IsOpenButtonEnabled = not hidden
    end)
    if hidden then
        pcall(function()
            Window:Close()
        end)
        hideOpenButton()
        task.delay(0.5, hideOpenButton)
        setWindUiEnabled(false)
    else
        setWindUiEnabled(true)
        pcall(function()
            Window:Open()
        end)
        local elements = Window.UIElements
        if elements and elements.Main then
            pcall(function()
                elements.Main.Visible = true
            end)
        end
        hideOpenButton()
    end
end

local function matchesKeyCode(input, keyCodes)
    for _, keyCode in ipairs(keyCodes) do
        if input.KeyCode == keyCode then
            return true
        end
    end
    return false
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end
    if UserInputService:GetFocusedTextBox() then
        return
    end
    if matchesKeyCode(input, UI_HIDE_KEYS) then
        setUiHidden(not uiHidden)
        return
    end
    if matchesKeyCode(input, AUTO_JUMP_KEYS) then
        autoJumpEnabled = not autoJumpEnabled
        if autoJumpToggleRef then
            pcall(function()
                autoJumpToggleRef:Set(autoJumpEnabled)
            end)
        end
        pcall(function()
            WindUI:Notify({
                Title = "Auto Jump",
                Content = autoJumpEnabled and "ON" or "OFF",
                Duration = 1.5
            })
        end)
    end
end)

;(function()
    local dcTab = Window:Tab({
        Title = "Community",
        Locked = false,
    })

    local DC_LINK = "https://discord.gg/f3Cm63MDFk"

    dcTab:Paragraph({
        Title = "Join our Discord",
        Desc = "Get the latest scripts, updates and support",
    })

    dcTab:Paragraph({
        Title = "Invite link",
        Desc = DC_LINK,
    })

    dcTab:Button({
        Title = "Copy link",
        Desc = "Click to copy the invite link to your clipboard",
        Callback = function()
            local copied = false
            if type(setclipboard) == "function" then
                copied = pcall(setclipboard, DC_LINK)
            end
            if copied then
                WindUI:Notify({ Title = "Copied", Content = DC_LINK, Duration = 3 })
            else
                WindUI:Notify({ Title = "Copy failed", Content = "Please select and copy the link manually", Duration = 3 })
            end
        end,
    })
end)()

Window:SelectTab(1)
