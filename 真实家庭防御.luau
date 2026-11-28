local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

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
    if type(readfile) == "function" then
        local okCache, cached = pcall(readfile, WINDUI_CACHE)
        if okCache and type(cached) == "string" and #cached > 1000 then
            local ui = buildWindUI(cached)
            if ui then
                return ui
            end
        end
    end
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
    return nil
end

local WindUI = loadWindUI()
local uiReady = type(WindUI) == "table" and type(WindUI.AddTheme) == "function"
if not uiReady then
    local proxy
    proxy = setmetatable({}, {
        __index = function()
            return proxy
        end,
        __call = function()
            return proxy
        end,
    })
    WindUI = proxy
end
local Window = nil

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
        Title = "打开脚本",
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

Window = WindUI:CreateWindow(windowOptions)

task.spawn(function()
    if not uiReady then
        return
    end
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

    local title = "打开脚本"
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

local rainbowStroke = nil
if uiReady then
    rainbowStroke = createRainbowBorder(Window, "Fallen Purple")
end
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
    if not uiReady then
        return
    end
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

local engine = ReplicatedStorage:FindFirstChild("ACS_Engine")
local events = engine and engine:FindFirstChild("Events")
local damageEvent = events and events:FindFirstChild("Damage")
local fireEvent = events and events:FindFirstChild("Atirar")
local TeleportService = game:GetService("TeleportService")
local voteFolder = ReplicatedStorage:FindFirstChild("VoteKick")
local voteStateRemote = voteFolder and voteFolder:FindFirstChild("State")
if not voteStateRemote then
    voteStateRemote = ReplicatedStorage:FindFirstChild("VoteState")
end
if not voteStateRemote and voteFolder then
    for _, c in ipairs(voteFolder:GetChildren()) do
        if c:IsA("RemoteEvent") then
            voteStateRemote = c
            break
        end
    end
end
local voteGuardEnabled = true
local voteGuardHopping = false

local realNamecall = nil
local signature = nil
local warnedSignature = false
local lastHitNote = 0
local autoAttack = false
local multiAttack = true
local lastAttack = setmetatable({}, { __mode = "k" })

local showPlayers = false
local showNames = true
local showTeammates = true
local showDistance = 1200
local espObjects = setmetatable({}, { __mode = "k" })
local espTimer = 0

local aimEnabled = false
local aimShoot = false
local aimSmooth = 0.35
local aimFov = 60
local aimDistance = 600
local aimWallCheck = true
local aimTimer = 0
local recoilComp = false

local tpSpin = false
local tpSpinSpeed = 540

local tpEnabled = false
local tpDistance = 6
local tpSens = 0.004
local tpYaw = 0
local tpPitch = 0
local tpDeactivate
local invisEnabled = false
local invisTrack = nil
local invisConn = nil
local invisSavedCF = nil
local invisAnim = Instance.new("Animation")
invisAnim.AnimationId = "rbxassetid://282574440"
local invisEnable, invisDisable

local forceLock = false
local recoilTimer = 0

local HIT_KEYS = {
    "gunName",
    "Type",
    "ShootRate",
    "Bullets",
    "LimbDamage",
    "TorsoDamage",
    "HeadDamage",
    "MinDamage",
    "DamageFallOf",
    "FalloffStart",
    "FalloffEnd",
    "FalloffMin",
    "BulletPenetration",
    "IgnoreProtection",
}

local function notify(text)
    pcall(function()
        WindUI:Notify({
            Title = "RHD",
            Content = text,
            Duration = 2,
        })
    end)
end

local function disableClientAC()
    local ps = player:FindFirstChild("PlayerScripts")
    if not ps then
        return
    end
    local targets = { "ClientGuard", "MangoMango", "ReachClient" }
    for _, d in ipairs(ps:GetDescendants()) do
        if d:IsA("LocalScript") then
            for _, name in ipairs(targets) do
                if d.Name == name then
                    pcall(function()
                        d.Disabled = true
                        d:Destroy()
                    end)
                end
            end
        end
    end
end

disableClientAC()

local function currentTool()
    local character = player.Character
    if not character then
        return nil
    end
    return character:FindFirstChildOfClass("Tool")
end

local function getSettings(tool)
    local moduleScript = tool and tool:FindFirstChild("ACS_Settings")
    if not moduleScript then
        return nil
    end
    local ok, result = pcall(require, moduleScript)
    if ok and type(result) == "table" then
        return result
    end
    return nil
end

local function buildStats(settings)
    local stats = {}
    for _, key in ipairs(HIT_KEYS) do
        stats[key] = settings[key]
    end
    return stats
end

local RECOIL_KEYS = {
    camRecoilUp = true, camRecoilTilt = true, camRecoilLeft = true, camRecoilRight = true, camRecoil = true,
    gunRecoilUp = true, gunRecoilTilt = true, gunRecoilLeft = true, gunRecoilRight = true, gunRecoil = true,
    MinRecoilPower = true, MaxRecoilPower = true, RecoilPowerStepAmount = true,
    Climb = true, Side = true, Cap = true, Bias = true, Weave = true, Period = true, Wander = true,
    Punch = true, PunchSide = true, PunchRoll = true, Jolt = true, Shake = true, Rumble = true,
    Kick = true, KickHip = true, KickSide = true, KickRoll = true, Kickback = true,
    Flick = true, Snap = true, GunSnap = true, ShakeSnap = true, Recovery = true, Recoil = true,
    MinSpread = true, MaxSpread = true,
}

local function zeroRecoil(tbl)
    if type(tbl) ~= "table" then
        return
    end
    for k, v in pairs(tbl) do
        if type(v) == "number" and RECOIL_KEYS[k] then
            tbl[k] = 0
        elseif type(v) == "table" then
            zeroRecoil(v)
        end
    end
end

local hipKickHooked = false

local function hookModuleFunctions(module, label, onlyNames)
    local hooked = 0
    for name, fn in pairs(module) do
        if type(fn) == "function" and (onlyNames == nil or onlyNames[name]) then
            local ok = false
            if type(hookfunction) == "function" then
                ok = pcall(hookfunction, fn, function()
                    return nil
                end)
            end
            if not ok then
                module[name] = function()
                    return nil
                end
                ok = true
            end
            if ok then
                hooked = hooked + 1
            end
        end
    end
    return hooked
end

local function applyNoRecoil(tool)
    if not recoilComp then
        return
    end
    local settings = getSettings(tool)
    if settings then
        zeroRecoil(settings)
    end
    if tool then
        pcall(function()
            for key in pairs(RECOIL_KEYS) do
                if tool:GetAttribute(key) ~= nil then
                    tool:SetAttribute(key, 0)
                end
            end
        end)
    end
    if not hipKickHooked then
        local modules = ReplicatedStorage.ACS_Engine:FindFirstChild("Modules")
        if modules then
            local hip = modules:FindFirstChild("HipKick")
            if hip then
                local okRequire, mod = pcall(require, hip)
                if okRequire and type(mod) == "table" then
                    local n = hookModuleFunctions(mod, "HipKick", { Shot = true, Step = true, Reset = true })
                    if n > 0 then
                        hipKickHooked = true
                    end
                else
                end
            end
            local wfx = modules:FindFirstChild("WeaponFX")
            if wfx then
                local okRequire, mod = pcall(require, wfx)
                if okRequire and type(mod) == "table" then
                    hookModuleFunctions(mod, "WeaponFX.Shot", { Shot = true })
                end
            end
        end
    end
    pcall(function()
        local cfg = ReplicatedStorage.ACS_Engine.GameRules:FindFirstChild("Config")
        if cfg then
            local okRequire, conf = pcall(require, cfg)
            if okRequire then
                zeroRecoil(conf)
            end
        end
    end)
end

local function stripSettingsRecoil(settings)
    if recoilComp and type(settings) == "table" then
        zeroRecoil(settings)
    end
end

local BODY_PART_ORDER = {
    "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart", "Head",
    "LeftUpperArm", "RightUpperArm", "LeftArm", "RightArm",
    "LeftUpperLeg", "RightUpperLeg", "LeftLeg", "RightLeg",
    "LeftFoot", "RightFoot", "LeftHand", "RightHand",
}

local function getSamplePoints(part)
    local points = { part.Position }
    pcall(function()
        local half = part.Size * 0.35
        local cf = part.CFrame
        points[#points + 1] = (cf * CFrame.new(half.X, half.Y, 0)).Position
        points[#points + 1] = (cf * CFrame.new(-half.X, half.Y, 0)).Position
        points[#points + 1] = (cf * CFrame.new(0, half.Y, half.Z)).Position
        points[#points + 1] = (cf * CFrame.new(0, -half.Y, -half.Z)).Position
        points[#points + 1] = (cf * CFrame.new(half.X, -half.Y, half.Z)).Position
        points[#points + 1] = (cf * CFrame.new(-half.X, -half.Y, -half.Z)).Position
        points[#points + 1] = (cf * CFrame.new(half.X, 0, half.Z)).Position
        points[#points + 1] = (cf * CFrame.new(-half.X, 0, -half.Z)).Position
    end)
    return points
end

local function getVisibleTarget(character)
    local camera = workspace.CurrentCamera
    if not camera or not character then
        return nil, nil
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { player.Character, camera, character }
    params.IgnoreWater = true
    local origin = camera.CFrame.Position
    for _, name in ipairs(BODY_PART_ORDER) do
        local part = character:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            for _, point in ipairs(getSamplePoints(part)) do
                local result = workspace:Raycast(origin, point - origin, params)
                if (not result) or result.Instance:IsDescendantOf(character) then
                    return point, name
                end
            end
        end
    end
    return nil, nil
end

local function getEnemy(needVisible, maxDistance, fov)
    local camera = workspace.CurrentCamera
    local limit = maxDistance or 1500
    local bestPoint, bestHumanoid, bestDistance, bestDot = nil, nil, nil, -2
    local bestHeadVisible = false
    local myCharacter = player.Character
    local myHead = myCharacter and myCharacter:FindFirstChild("Head")
    if not myHead then
        return nil, nil, nil
    end
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local character = other.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local head = character and character:FindFirstChild("Head")
            if humanoid and humanoid.Health > 0 and head then
                local sameTeam = false
                if player.Team and other.Team then
                    sameTeam = player.Team == other.Team
                end
                if not sameTeam then
                    local distance = (head.Position - myHead.Position).Magnitude
                    if distance <= limit then
                        local targetPoint, targetPart = nil, nil
                        if needVisible then
                            targetPoint, targetPart = getVisibleTarget(character)
                        else
                            local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or head
                            targetPoint, targetPart = torso.Position, torso.Name
                        end
                        if targetPoint then
                            local inView = true
                            local dot = 1
                            if fov and camera then
                                local direction = (targetPoint - camera.CFrame.Position).Unit
                                dot = direction:Dot(camera.CFrame.LookVector)
                                inView = dot >= math.cos(math.rad(fov))
                            end
                            if inView then
                                local isHead = (targetPart == "Head")
                                local better
                                if bestPoint == nil then
                                    better = true
                                elseif isHead and not bestHeadVisible then
                                    better = true
                                elseif (not isHead) and bestHeadVisible then
                                    better = false
                                elseif fov then
                                    better = dot > bestDot
                                else
                                    better = bestDistance == nil or distance < bestDistance
                                end
                                if better then
                                    bestPoint = targetPoint
                                    bestHumanoid = humanoid
                                    bestDistance = distance
                                    bestDot = dot
                                    bestHeadVisible = isHead
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return bestPoint, bestHumanoid, bestDistance
end

local function getAimTarget()
    if forceLock then
        return getEnemy(true, 100000, nil)
    end
    return getEnemy(aimWallCheck, aimDistance, aimFov)
end

local function hit(humanoid, point, distance)
    local tool = currentTool()
    if not tool or not humanoid or not point then
        return false
    end
    if not signature then
        return false
    end
    local settings = getSettings(tool)
    if not settings then
        return false
    end
    stripSettingsRecoil(settings)
    local camera = workspace.CurrentCamera
    local hitPos = point
    if typeof(point) == "Instance" then
        hitPos = point.Position
    end
    if fireEvent and camera then
        local fireCF = camera.CFrame
        if hitPos then
            fireCF = CFrame.lookAt(camera.CFrame.Position, hitPos)
        end
        pcall(function()
            fireEvent:FireServer(tool, false, false, fireCF, os.clock())
        end)
        task.wait(0.01)
    end
    local stats = buildStats(settings)
    local mods = {
        DamageMod = 1,
        minDamageMod = 1,
    }
    local ok = pcall(function()
        damageEvent:InvokeServer(tool, humanoid, distance or 0, 1, stats, mods, nil, nil, signature, hitPos)
    end)
    return ok
end

local RAPID_INTERVAL = 0.02
local MAX_RAPID_HITS = 500

local function rapidKill(humanoid, point, distance)
    local attempts = 0
    while humanoid and humanoid.Parent and humanoid.Health > 0 and attempts < MAX_RAPID_HITS do
        if not hit(humanoid, point, distance) then
            break
        end
        attempts = attempts + 1
        if attempts % 6 == 0 then
            local character = humanoid.Parent
            local newPoint = getVisibleTarget(character)
            if newPoint then
                point = newPoint
                local myHead = player.Character and player.Character:FindFirstChild("Head")
                if myHead then
                    distance = (point - myHead.Position).Magnitude
                end
            end
        end
        task.wait(RAPID_INTERVAL)
    end
    return attempts
end

local function attackNearest()
    local point, humanoid, distance = getEnemy(true, 1500, 70)
    if not point or not humanoid then
        return false
    end
    if not signature then
        if not warnedSignature then
            warnedSignature = true
            notify("先打中敌人一次")
        end
        return false
    end
    local before = humanoid.Health
    rapidKill(humanoid, point, distance)
    task.delay(0.2, function()
        if humanoid and humanoid.Health < before and os.clock() - lastHitNote >= 2 then
            lastHitNote = os.clock()
            notify("命中")
        end
    end)
    return true
end

local function attackAll()
    if not signature then
        return false
    end
    local count = 0
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local character = other.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local head = character and character:FindFirstChild("Head")
            if humanoid and humanoid.Health > 0 and head then
                local sameTeam = false
                if player.Team and other.Team then
                    sameTeam = player.Team == other.Team
                end
                local targetPoint = nil
                if not sameTeam then
                    targetPoint = getVisibleTarget(character)
                end
                if targetPoint then
                    local now = os.clock()
                    if now - (lastAttack[character] or 0) < 0.4 then
                        continue
                    end
                    lastAttack[character] = now
                    local myHead = player.Character and player.Character:FindFirstChild("Head")
                    local distance = myHead and (targetPoint - myHead.Position).Magnitude or 0
                    local targetHumanoid = humanoid
                    local before = humanoid.Health
                    task.spawn(function()
                        rapidKill(targetHumanoid, targetPoint, distance)
                        task.delay(0.2, function()
                            if targetHumanoid and targetHumanoid.Health < before and os.clock() - lastHitNote >= 2 then
                                lastHitNote = os.clock()
                                notify("命中")
                            end
                        end)
                    end)
                    task.wait(0.04)
                    count = count + 1
                end
            end
        end
    end
    return count > 0
end

local function removeEsp(character)
    local info = espObjects[character]
    if not info then
        return
    end
    pcall(function()
        info.highlight:Destroy()
    end)
    pcall(function()
        info.billboard:Destroy()
    end)
    espObjects[character] = nil
end

local function createEsp(character, other)
    local head = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
    if not head then
        return nil
    end
    local sameTeam = false
    if player.Team and other.Team then
        sameTeam = player.Team == other.Team
    end
    local fillColor = sameTeam and Color3.fromRGB(60, 255, 140) or Color3.fromRGB(255, 60, 60)
    local outlineColor = sameTeam and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(255, 0, 0)

    local highlight = Instance.new("Highlight")
    highlight.Name = "PlayerHighlight"
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = fillColor
    highlight.OutlineColor = outlineColor
    highlight.FillTransparency = 0.62
    highlight.OutlineTransparency = 0
    highlight.Parent = character

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "PlayerTag"
    billboard.Size = UDim2.fromOffset(170, 20)
    billboard.StudsOffset = Vector3.new(0, 1.9, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 2500
    billboard.Parent = head

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextColor3 = fillColor
    label.TextStrokeTransparency = 0.3
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.Text = other.Name
    label.Parent = billboard

    espObjects[character] = {
        highlight = highlight,
        billboard = billboard,
        label = label,
    }
    return espObjects[character]
end

local function updateEsp()
    if not showPlayers then
        return
    end
    local localHead = player.Character and player.Character:FindFirstChild("Head")
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local character = other.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if character and humanoid and humanoid.Health > 0 then
                local sameTeam = false
                if player.Team and other.Team then
                    sameTeam = player.Team == other.Team
                end
                if showTeammates or not sameTeam then
                    local head = character:FindFirstChild("Head")
                    local distance = (localHead and head) and (head.Position - localHead.Position).Magnitude or 0
                    if distance <= showDistance then
                        local info = espObjects[character]
                        if not info or not info.highlight.Parent then
                            info = createEsp(character, other)
                        end
                        if info then
                            if showNames and localHead and head then
                                info.label.Text = string.format("%s  %d", other.Name, math.floor((head.Position - localHead.Position).Magnitude))
                                info.label.Visible = true
                            else
                                info.label.Visible = false
                            end
                        end
                    else
                        removeEsp(character)
                    end
                else
                    removeEsp(character)
                end
            end
        end
    end
end

local function clearEsp()
    for character in pairs(espObjects) do
        removeEsp(character)
    end
end

local function voteUiTargetsMe()
    local playerGui = player:FindFirstChild("PlayerGui")
    if not playerGui then
        return false
    end
    for _, gui in ipairs(playerGui:GetChildren()) do
        local gname = string.lower(gui.Name)
        if string.find(gname, "vote", 1, true) or string.find(gname, "kick", 1, true) then
            for _, item in ipairs(gui:GetDescendants()) do
                if item:IsA("TextLabel") or item:IsA("TextButton") then
                    local text = string.lower(tostring(item.Text))
                    if string.find(text, "against you", 1, true) or string.find(text, "针对你", 1, true)
                        or string.find(text, "反对你", 1, true) or string.find(text, "踢出你", 1, true) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function tryLeave()
    local attempts = {
        function()
            TeleportService:TeleportAsync(game.PlaceId, { player })
        end,
        function()
            TeleportService:Teleport(game.PlaceId, player)
        end,
        function()
            TeleportService:Teleport(game.PlaceId)
        end,
        function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
        end,
        function()
            game:Shutdown()
        end,
    }
    local exitFunction = nil
    pcall(function()
        exitFunction = rawget(os, "exit")
    end)
    if type(exitFunction) == "function" then
        attempts[#attempts + 1] = function()
            exitFunction()
        end
    end
    for _, attempt in ipairs(attempts) do
        local ok = pcall(attempt)
        if ok then
            return true
        end
    end
    return false
end

local function hopServer()
    if voteGuardHopping then
        return
    end
    voteGuardHopping = true
    pcall(tryLeave)
    task.delay(6, function()
        voteGuardHopping = false
    end)
end

local function handleVoteState(state)
    if type(state) ~= "table" or not voteGuardEnabled then
        return
    end
    local myId = tostring(player.UserId)
    local targeted = false
    if type(state.MyRequest) == "table" and state.MyRequest.TargetId ~= nil and tostring(state.MyRequest.TargetId) == myId then
        targeted = true
    end
    if state.TargetId ~= nil and tostring(state.TargetId) == myId then
        targeted = true
    end
    if type(state.Target) == "table" and state.Target.UserId ~= nil and tostring(state.Target.UserId) == myId then
        targeted = true
    end
    if targeted then
        hopServer()
    end
end

task.spawn(function()
    while true do
        task.wait(0.2)
        if voteGuardEnabled and not voteGuardHopping and voteUiTargetsMe() then
            hopServer()
        end
    end
end)


local function dispatch(self, ...)
    if self == damageEvent then
        local method = getnamecallmethod()
        if method == "InvokeServer" then
            local value = select(9, ...)
            if type(value) == "string" then
                signature = value
            end
        end
    end
    return realNamecall(self, ...)
end

local function installHook()
    local ok = pcall(function()
        realNamecall = hookmetamethod(game, "__namecall", dispatch)
    end)
    if not ok then
        ok = pcall(function()
            local gameMT = getrawmetatable(game)
            setreadonly(gameMT, false)
            realNamecall = gameMT.__namecall
            gameMT.__namecall = dispatch
            setreadonly(gameMT, true)
        end)
    end
    return ok
end

local TabDisplay = Window:Tab({
    Title = "人物",
})
local TabDamage = Window:Tab({
    Title = "伤害",
})
local TabAim = Window:Tab({
    Title = "瞄准",
})
local TabProtect = Window:Tab({
    Title = "防踢",
})
local TabVisual = Window:Tab({
    Title = "视觉",
})


TabVisual:Toggle({
    Title = "第三人称",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        tpEnabled = state
        if not state then
            tpDeactivate()
        end
    end,
})

TabVisual:Toggle({
    Title = "自动旋转人物",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        tpSpin = state
    end,
})

TabVisual:Slider({
    Title = "旋转速度(度/秒)",
    Step = 30,
    Value = {
        Min = 30,
        Max = 3600,
        Default = 540,
    },
    Callback = function(value)
        tpSpinSpeed = value
    end,
})

TabVisual:Toggle({
    Title = "隐身(本地)",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        if state then
            invisEnable()
        else
            invisDisable()
        end
    end,
})

TabVisual:Paragraph({
    Title = "隐身注意事项",
    Desc = "1) 开启后本局伤害可能全部无效（打不掉血），下一局可能恢复；\n2) 画面会上下抽动；\n3) 可能卡在地下或视角异常，关闭后若未恢复请重新进对局；\n4) 其他玩家仍然能看见你，无法真正隐身。",
})


Window:SelectTab(1)

TabDisplay:Toggle({
    Title = "显示玩家",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        showPlayers = state
        if not state then
            clearEsp()
        end
    end,
})

TabDisplay:Toggle({
    Title = "显示名字与距离",
    Type = "Checkbox",
    Value = true,
    Callback = function(state)
        showNames = state
    end,
})

TabDisplay:Toggle({
    Title = "显示队友",
    Type = "Checkbox",
    Value = true,
    Callback = function(state)
        showTeammates = state
    end,
})

TabDisplay:Slider({
    Title = "显示距离",
    Step = 1,
    Value = {
        Min = 100,
        Max = 2500,
        Default = 1200,
    },
    Callback = function(value)
        showDistance = value
    end,
})

TabDamage:Button({
    Title = "最近目标",
    Callback = function()
        notify(attackNearest() and "已执行" or "没有可用目标")
    end,
})

TabDamage:Button({
    Title = "全体目标",
    Callback = function()
        notify(attackAll() and "已执行" or "没有可用目标")
    end,
})

TabDamage:Toggle({
    Title = "自动攻击",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        autoAttack = state
    end,
})

TabDamage:Toggle({
    Title = "同时攻击多个目标",
    Type = "Checkbox",
    Value = true,
    Callback = function(state)
        multiAttack = state
    end,
})

TabDamage:Slider({
    Title = "连发间隔(毫秒)",
    Step = 1,
    Value = {
        Min = 10,
        Max = 120,
        Default = 20,
    },
    Callback = function(value)
        RAPID_INTERVAL = math.clamp(value / 1000, 0.01, 0.12)
    end,
})

TabDamage:Paragraph({
    Title = "第一步",
    Desc = "用枪打中敌人一次，记录伤害签名",
})

TabDamage:Paragraph({
    Title = "第二步",
    Desc = "按 Z 打最近目标，按 X 打全部目标",
})

TabAim:Toggle({
    Title = "启用瞄准",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        aimEnabled = state
    end,
})

TabAim:Toggle({
    Title = "忽略遮挡",
    Type = "Checkbox",
    Value = true,
    Callback = function(state)
        aimWallCheck = state
    end,
})

TabAim:Toggle({
    Title = "强制锁定",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        forceLock = state
    end,
})

TabAim:Slider({
    Title = "平滑",
    Step = 0.01,
    Value = {
        Min = 0.05,
        Max = 1,
        Default = 0.35,
    },
    Callback = function(value)
        aimSmooth = value
    end,
})

TabAim:Slider({
    Title = "范围",
    Step = 1,
    Value = {
        Min = 10,
        Max = 120,
        Default = 60,
    },
    Callback = function(value)
        aimFov = value
    end,
})

TabAim:Slider({
    Title = "距离",
    Step = 1,
    Value = {
        Min = 50,
        Max = 1000,
        Default = 600,
    },
    Callback = function(value)
        aimDistance = value
    end,
})

TabAim:Paragraph({
    Title = "用法",
    Desc = "开启后准星会跟随最近的目标",
})

TabAim:Paragraph({
    Title = "遮挡",
    Desc = "关闭忽略遮挡后，被挡住的目标不会被锁定",
})

TabProtect:Toggle({
    Title = "被投票时自动跳服",
    Type = "Checkbox",
    Value = true,
    Callback = function(state)
        voteGuardEnabled = state
    end,
})

TabProtect:Paragraph({
    Title = "说明",
    Desc = "发现有人投票踢你时，自动跳到新服务器，避免被踢出",
})

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.Z then
        notify(attackNearest() and "已执行" or "没有可用目标")
    elseif input.KeyCode == Enum.KeyCode.X then
        notify(attackAll() and "已执行" or "没有可用目标")
    end
end)

player.CharacterAdded:Connect(function()
    signature = nil
    warnedSignature = false
end)

RunService.Heartbeat:Connect(function()
    local now = os.clock()
    if recoilComp and now - recoilTimer >= 1 then
        recoilTimer = now
        pcall(function()
            applyNoRecoil(currentTool())
        end)
    end
    if showPlayers and now - espTimer >= 0.2 then
        espTimer = now
        pcall(updateEsp)
    end
    if aimEnabled then
        local targetPoint = getAimTarget()
        local camera = workspace.CurrentCamera
        if targetPoint and camera then
            local desired = CFrame.lookAt(camera.CFrame.Position, targetPoint)
            if recoilComp or forceLock then
                camera.CFrame = desired
            else
                camera.CFrame = camera.CFrame:Lerp(desired, math.clamp(aimSmooth, 0.05, 1))
            end
            if aimShoot and now - aimTimer >= 0.15 then
                aimTimer = now
                local tool = currentTool()
                if tool and fireEvent then
                    local fireCF = camera.CFrame
                    if recoilComp or forceLock then
                        fireCF = desired
                    end
                    pcall(function()
                        fireEvent:FireServer(tool, false, false, fireCF, os.clock())
                    end)
                end
            end
        end
    end
end)

pcall(function()
    RunService:BindToRenderStep("RHD_Stabilize", Enum.RenderPriority.Last.Value - 1, function()
        if (not recoilComp and not forceLock) or not aimEnabled then
            return
        end
        local camera = workspace.CurrentCamera
        if not camera then
            return
        end
        local targetPoint = getAimTarget()
        if targetPoint then
            camera.CFrame = CFrame.lookAt(camera.CFrame.Position, targetPoint)
        end
    end)
end)

RunService.RenderStepped:Connect(function()
    if (not recoilComp and not forceLock) or not aimEnabled then
        return
    end
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local targetPoint = getAimTarget()
    if targetPoint then
        camera.CFrame = CFrame.lookAt(camera.CFrame.Position, targetPoint)
    end
end)

task.spawn(function()
    while true do
        task.wait(0.05)
        if autoAttack then
            if multiAttack then
                attackAll()
            else
                attackNearest()
            end
        end
    end
end)

local voteRemotes = {}
local voteStateTop = ReplicatedStorage:FindFirstChild("VoteState")
if voteStateTop and voteStateTop:IsA("RemoteEvent") then
    table.insert(voteRemotes, voteStateTop)
end
if voteStateRemote and voteStateRemote:IsA("RemoteEvent") and voteStateRemote ~= voteStateTop then
    table.insert(voteRemotes, voteStateRemote)
end
for _, remote in ipairs(voteRemotes) do
    pcall(function()
        remote.OnClientEvent:Connect(function(...)
            for _, arg in ipairs(table.pack(...)) do
                pcall(handleVoteState, arg)
            end
        end)
    end)
end

installHook()
notify("反作弊已启动")

;(function()
    local dcTab = Window:Tab({
        Title = "社区",
        Locked = false,
    })

    local DC_LINK = "https://discord.gg/f3Cm63MDFk"

    dcTab:Paragraph({
        Title = "加入 Discord 社区",
        Desc = "获取最新脚本、更新通知与问题反馈",
    })

    dcTab:Paragraph({
        Title = "邀请链接",
        Desc = DC_LINK,
    })

    dcTab:Button({
        Title = "复制链接",
        Desc = "点击把邀请链接复制到剪贴板",
        Callback = function()
            local copied = false
            if type(setclipboard) == "function" then
                copied = pcall(setclipboard, DC_LINK)
            end
            if copied then
                WindUI:Notify({ Title = "已复制", Content = DC_LINK, Duration = 3 })
            else
                WindUI:Notify({ Title = "复制失败", Content = "请手动选中链接复制", Duration = 3 })
            end
        end,
    })
end)()

Window:SelectTab(1)

local tpGui = Instance.new("ScreenGui")
tpGui.Name = "TP_Crosshair"
tpGui.ResetOnSpawn = false
tpGui.IgnoreGuiInset = true
tpGui.DisplayOrder = 999
tpGui.Enabled = false
pcall(function()
    local hui = gethui and gethui()
    tpGui.Parent = hui or game:GetService("CoreGui")
end)
if not tpGui.Parent then
    tpGui.Parent = player:WaitForChild("PlayerGui")
end

local function tpLine(size, pos, color, transparency)
    local l = Instance.new("Frame")
    l.Size = size
    l.Position = pos
    l.AnchorPoint = Vector2.new(0.5, 0.5)
    l.BackgroundColor3 = color
    l.BackgroundTransparency = transparency or 0
    l.BorderSizePixel = 0
    l.Parent = tpGui
end

tpLine(UDim2.new(0, 3, 0, 14), UDim2.new(0.5, 0, 0.5, -13), Color3.fromRGB(0, 0, 0), 0.4)
tpLine(UDim2.new(0, 3, 0, 14), UDim2.new(0.5, 0, 0.5, 13), Color3.fromRGB(0, 0, 0), 0.4)
tpLine(UDim2.new(0, 14, 0, 3), UDim2.new(0.5, -13, 0.5, 0), Color3.fromRGB(0, 0, 0), 0.4)
tpLine(UDim2.new(0, 14, 0, 3), UDim2.new(0.5, 13, 0.5, 0), Color3.fromRGB(0, 0, 0), 0.4)
tpLine(UDim2.new(0, 2, 0, 12), UDim2.new(0.5, 0, 0.5, -12), Color3.fromRGB(255, 255, 255), 0)
tpLine(UDim2.new(0, 2, 0, 12), UDim2.new(0.5, 0, 0.5, 12), Color3.fromRGB(255, 255, 255), 0)
tpLine(UDim2.new(0, 12, 0, 2), UDim2.new(0.5, -12, 0.5, 0), Color3.fromRGB(255, 255, 255), 0)
tpLine(UDim2.new(0, 12, 0, 2), UDim2.new(0.5, 12, 0.5, 0), Color3.fromRGB(255, 255, 255), 0)
tpLine(UDim2.new(0, 3, 0, 3), UDim2.new(0.5, 0, 0.5, 0), Color3.fromRGB(255, 60, 60), 0)

local tpActive = false

local function tpIsLobby()
    if player.CameraMode == Enum.CameraMode.LockFirstPerson then
        return false
    end
    if player.CameraMaxZoomDistance <= 1 then
        return false
    end
    local status = ReplicatedStorage:FindFirstChild("GameStatus")
    if status and status:IsA("StringValue") then
        local v = string.lower(tostring(status.Value))
        if string.find(v, "lobby", 1, true) or string.find(v, "wait", 1, true) or string.find(v, "idle", 1, true) or string.find(v, "prematch", 1, true) then
            return true
        end
        if string.find(v, "play", 1, true) or string.find(v, "match", 1, true) or string.find(v, "round", 1, true) or string.find(v, "active", 1, true) then
            return false
        end
    end
    return true
end

local function tpShowCharacter()
    local char = player.Character
    if not char then
        return
    end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            d.LocalTransparencyModifier = 0
        elseif d:IsA("Decal") or d:IsA("Texture") then
            d.Transparency = 0
        end
    end
end

local function tpViewmodel(visible)
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    local vm = cam:FindFirstChild("Viewmodel")
    if not vm then
        return
    end
    for _, d in ipairs(vm:GetDescendants()) do
        if d:IsA("BasePart") then
            d.LocalTransparencyModifier = visible and 0 or 1
        end
    end
end

tpDeactivate = function()
    tpGui.Enabled = false
    local cam = workspace.CurrentCamera
    local needsReset = tpActive or (cam and cam.CameraType == Enum.CameraType.Scriptable)
    tpActive = false
    if not needsReset then
        return
    end
    tpViewmodel(true)
    local function reset()
        pcall(function()
            local currentCam = workspace.CurrentCamera
            local char = player.Character
            local head = char and char:FindFirstChild("Head")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if currentCam then
                currentCam.CameraType = Enum.CameraType.Custom
                if hum then
                    currentCam.CameraSubject = hum
                end
                if head then
                    local look = currentCam.CFrame.LookVector
                    local eye = head.Position + Vector3.new(0, 0.5, 0)
                    currentCam.CFrame = CFrame.lookAt(eye, eye + look * 100)
                end
            end
            local inMatch = player.CameraMode == Enum.CameraMode.LockFirstPerson or player.CameraMaxZoomDistance <= 1
            if inMatch then
                player.CameraMode = Enum.CameraMode.LockFirstPerson
                UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
                UserInputService.MouseIconEnabled = false
            else
                UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                UserInputService.MouseIconEnabled = true
            end
        end)
    end
    reset()
    task.delay(0.1, reset)
    task.delay(0.35, reset)
end

RunService.RenderStepped:Connect(function()
    if not tpEnabled or tpIsLobby() then
        tpDeactivate()
        return
    end
    local cam = workspace.CurrentCamera
    local char = player.Character
    if not cam or not char then
        return
    end
    local head = char:FindFirstChild("Head")
    if not head then
        return
    end
    if not tpActive then
        tpActive = true
        local look = cam.CFrame.LookVector
        tpPitch = math.asin(math.clamp(look.Y, -1, 1))
        tpYaw = math.atan2(-look.X, -look.Z)
    end
    pcall(function()
        cam.CameraType = Enum.CameraType.Scriptable
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        UserInputService.MouseIconEnabled = false
    end)
    if aimEnabled then
        local target = getAimTarget()
        if target then
            local dir = (target - head.Position).Unit
            tpPitch = math.asin(math.clamp(dir.Y, -1, 1))
            tpYaw = math.atan2(-dir.X, -dir.Z)
        end
    end
    local rot = CFrame.fromEulerAnglesYXZ(tpPitch, tpYaw, 0)
    local look = rot.LookVector
    local camPos = head.Position - look * tpDistance + Vector3.new(0, 1.2, 0)
    cam.CFrame = CFrame.lookAt(camPos, camPos + look * 100)
    tpShowCharacter()
    tpViewmodel(false)
    tpGui.Enabled = true
end)

UserInputService.InputChanged:Connect(function(input)
    if not tpEnabled or not tpActive then
        return
    end
    if aimEnabled and getAimTarget() then
        return
    end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Delta
        if delta and (delta.X ~= 0 or delta.Y ~= 0) then
            tpYaw = tpYaw - delta.X * tpSens
            tpPitch = math.clamp(tpPitch - delta.Y * tpSens, -1.45, 1.45)
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end
    if input.KeyCode == Enum.KeyCode.F10 then
        tpEnabled = not tpEnabled
        if not tpEnabled then
            tpDeactivate()
        end
    elseif input.KeyCode == Enum.KeyCode.F8 then
        tpDistance = tpDistance + 2
        if tpDistance > 16 then
            tpDistance = 4
        end
    end
end)

local spinAngle = 0

local function spinUpdate(dt)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not tpSpin then
        if hum and not hum.AutoRotate then
            hum.AutoRotate = true
        end
        return
    end
    if not char then
        return
    end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end
    if hum then
        hum.AutoRotate = false
    end
    spinAngle = spinAngle + math.rad(tpSpinSpeed) * math.min(dt, 0.1)
    local pos = root.Position
    root.CFrame = CFrame.new(pos) * CFrame.Angles(0, spinAngle, 0)
end

pcall(function()
    RunService:BindToRenderStep("AutoSpinChar", Enum.RenderPriority.Last.Value - 1, spinUpdate)
end)

local invisRenderName = "RHD_InvisFix"

local function invisHeartbeat()
    if not invisEnabled then
        return
    end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (hrp and hum) or hum.Health <= 0 then
        return
    end
    if not invisTrack then
        local animator = hum:FindFirstChildOfClass("Animator") or hum
        pcall(function()
            invisTrack = animator:LoadAnimation(invisAnim)
            invisTrack.Priority = Enum.AnimationPriority.Action
        end)
    end
    if invisTrack then
        pcall(function()
            if not invisTrack.IsPlaying then
                invisTrack:Play()
            end
            invisTrack:AdjustSpeed(0)
            invisTrack.TimePosition = 0.3
        end)
    end
    invisSavedCF = hrp.CFrame
    hrp.CFrame = invisSavedCF + Vector3.new(0, -2, 0)
end

local function invisRender()
    if not invisEnabled then
        invisSavedCF = nil
        return
    end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp and invisSavedCF then
        hrp.CFrame = invisSavedCF
        invisSavedCF = nil
    end
    if invisTrack then
        pcall(function()
            invisTrack:Stop()
        end)
    end
    if char then
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") and (part.Name == "Head" or part.Name == "Torso" or part.Name:match("Arm") or part.Name:match("Leg")) then
                if part.Transparency ~= 0.5 then
                    part.Transparency = 0.5
                end
            end
        end
    end
end

invisEnable = function()
    if invisEnabled then
        return
    end
    invisEnabled = true
    invisTrack = nil
    invisSavedCF = nil
    if invisConn then
        invisConn:Disconnect()
    end
    invisConn = RunService.Heartbeat:Connect(invisHeartbeat)
    pcall(function()
        RunService:BindToRenderStep(invisRenderName, 199, invisRender)
    end)
end

invisDisable = function()
    if not invisEnabled then
        return
    end
    invisEnabled = false
    if invisConn then
        invisConn:Disconnect()
        invisConn = nil
    end
    pcall(function()
        RunService:UnbindFromRenderStep(invisRenderName)
    end)
    if invisTrack then
        pcall(function()
            invisTrack:Stop()
        end)
        invisTrack = nil
    end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    pcall(function()
        if hrp and invisSavedCF then
            hrp.CFrame = invisSavedCF
        end
        if char then
            for _, part in ipairs(char:GetChildren()) do
                if part:IsA("BasePart") and part.Transparency == 0.5 then
                    part.Transparency = 0
                end
            end
        end
    end)
    invisSavedCF = nil
end

player.CharacterAdded:Connect(function()
    invisTrack = nil
    invisSavedCF = nil
end)
