local function loadAero()
    if type(readfile) == "function" then
        local ok, cached = pcall(function()
            return readfile("Aero_ui.lua")
        end)
        if ok and type(cached) == "string" and #cached > 1000 then
            local chunk = loadstring(cached)
            if chunk then
                local ok2, ui = pcall(chunk)
                if ok2 and type(ui) == "table" then
                    return ui
                end
            end
        end
    end
    local ok, remote = pcall(function()
        return game:HttpGet("https://raw.githubusercontent.com/Yisan886/Aero/refs/heads/main/ui.lua.txt")
    end)
    if ok and type(remote) == "string" and #remote > 1000 then
        local chunk = loadstring(remote)
        if chunk then
            local ok2, ui = pcall(chunk)
            if ok2 and type(ui) == "table" then
                return ui
            end
        end
    end
    return nil
end

local WindUI = loadAero()
if type(WindUI) ~= "table" then
    return
end

local THEME_NAME = "Fallen Aero"

WindUI:AddTheme({
    Name = THEME_NAME,
    Accent = Color3.fromHex("#7C3AED"),
    Background = Color3.fromHex("#09090B"),
    Dialog = Color3.fromHex("#09090B"),
    Outline = Color3.fromHex("#4C1D95"),
    Text = Color3.fromHex("#FFFFFF"),
    Placeholder = Color3.fromHex("#71717A"),
    Button = Color3.fromHex("#1E1B4B"),
    Icon = Color3.fromHex("#A78BFA"),
    Toggle = Color3.fromHex("#7C3AED"),
    ToggleBar = Color3.fromHex("#2E1065"),
    Checkbox = Color3.fromHex("#7C3AED"),
    CheckboxIcon = Color3.fromHex("#FFFFFF"),
    Slider = Color3.fromHex("#7C3AED"),
    SliderThumb = Color3.fromHex("#C4B5FD"),
})

local BACKGROUND_IMAGE = "rbxassetid://133423283880661"

local Window = WindUI:CreateWindow({
    Title = "Aero      ",
    Folder = "Aero",
    SideBarWidth = 180,
    Background = BACKGROUND_IMAGE,
    BackgroundImageTransparency = 0.35,
    Theme = THEME_NAME,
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
})

local COLOR_SCHEMES = {
    ["Fallen Aero"] = {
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
    if not mainFrame then return nil end
    local existingStroke = mainFrame:FindFirstChild("RainbowStroke")
    if existingStroke then existingStroke:Destroy() end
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
    local schemeData = COLOR_SCHEMES[colorScheme or "Fallen Aero"]
    glowEffect.Color = schemeData and schemeData[1] or COLOR_SCHEMES["Fallen Aero"][1]
    glowEffect.Rotation = 0
    glowEffect.Parent = rainbowStroke
    local outerGlow = Instance.new("UIStroke")
    outerGlow.Name = "OuterGlow"
    outerGlow.Thickness = 8
    outerGlow.Transparency = 0.85
    outerGlow.Color = Color3.fromHex("A78BFA")
    outerGlow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    outerGlow.Parent = mainFrame
    return rainbowStroke
end

local function startBorderAnimation(window, speed)
    local mainFrame = window.UIElements.Main
    if not mainFrame then return nil end
    local rainbowStroke = mainFrame:FindFirstChild("RainbowStroke")
    if not rainbowStroke then return nil end
    local glowEffect = rainbowStroke:FindFirstChild("GlowEffect")
    if not glowEffect then return nil end
    return game:GetService("RunService").Heartbeat:Connect(function()
        if not rainbowStroke or rainbowStroke.Parent == nil then return end
        glowEffect.Rotation = (tick() * speed * 10) % 360
    end)
end

local rainbowStroke = createRainbowBorder(Window, "Fallen Aero")
if rainbowStroke then
    startBorderAnimation(Window, animationSpeed)
end

local Lighting = game:GetService("Lighting")
local TweenServiceBlur = game:GetService("TweenService")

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
            TweenServiceBlur:Create(blur, TweenInfo.new(0.3), {
                Size = isOpen and 20 or 0
            }):Play()
        end
    end
end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local client = player:FindFirstChild("PlayerScripts") and player.PlayerScripts:FindFirstChild("Client")

local CarInput = nil
local CarController = nil
do
    local mod = client and client:FindFirstChild("CarInput")
    if mod then
        local ok, result = pcall(require, mod)
        if ok and type(result) == "table" then
            CarInput = result
        end
    end
    mod = client and client:FindFirstChild("CarController")
    if mod then
        local ok, result = pcall(require, mod)
        if ok and type(result) == "table" then
            CarController = result
        end
    end
end

local Shared = ReplicatedStorage:FindFirstChild("Shared")
local Config = Shared and Shared:FindFirstChild("Config")
local Rules = Shared and Shared:FindFirstChild("Rules")
local CountdownSeconds = 3
do
    local mod = Config and Config:FindFirstChild("Run")
    if mod then
        local ok, result = pcall(require, mod)
        if ok and type(result) == "table" and type(result.CountdownSeconds) == "number" then
            CountdownSeconds = result.CountdownSeconds
        end
    end
end

local RoadPath = nil
do
    local mod = Rules and Rules:FindFirstChild("RoadPath")
    if mod then
        local ok, result = pcall(require, mod)
        if ok and type(result) == "table" then
            RoadPath = result
        end
    end
end

local enabled = false
local autoStopAtFinish = false
local targetSpeed = 300
local path = nil
local mapId = nil
local finishS = nil
local forceCache = nil
local forceCar = nil
local lockSince = nil

local function getCar()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    return seat and seat:FindFirstAncestorOfClass("Model"), seat
end

local function getChassis(car)
    if not car then
        return nil
    end
    local chassis = car:FindFirstChild("Chassis")
    if chassis and chassis:IsA("BasePart") then
        return chassis
    end
    if car.PrimaryPart then
        return car.PrimaryPart
    end
    for _, desc in ipairs(car:GetDescendants()) do
        if desc:IsA("BasePart") then
            return desc
        end
    end
    return nil
end

local function flat(v)
    local f = Vector3.new(v.X, 0, v.Z)
    if f.Magnitude < 0.01 then
        return Vector3.new(0, 0, -1)
    end
    return f.Unit
end

local function yawOf(cf)
    local look = flat(cf.LookVector)
    return math.atan2(-look.X, -look.Z)
end

local function wrapAngle(a)
    while a > math.pi do
        a = a - math.pi * 2
    end
    while a < -math.pi do
        a = a + math.pi * 2
    end
    return a
end

local function currentMapId()
    if not Config then
        return nil
    end
    local mapMod = Config:FindFirstChild("Map")
    if not mapMod then
        return nil
    end
    local ok, cfg = pcall(require, mapMod)
    if ok and type(cfg) == "table" then
        return cfg.Id
    end
    return nil
end

local function buildPath(id)
    if not RoadPath or not Config or not id then
        return false
    end
    local world = Config:FindFirstChild("World")
    local worldMod = world and world:FindFirstChild(tostring(id))
    if not worldMod then
        return false
    end
    local ok, cfg = pcall(require, worldMod)
    if not ok or type(cfg) ~= "table" then
        return false
    end
    local ok2, result = pcall(RoadPath.build, cfg)
    if not ok2 or type(result) ~= "table" then
        return false
    end
    path = result
    mapId = id
    finishS = tonumber(cfg.FinishS) or tonumber(result.length)
    return true
end

local function ensurePath()
    local id = currentMapId()
    if id and id ~= mapId then
        buildPath(id)
    end
    if not path and id then
        buildPath(id)
    end
    return path ~= nil
end

local function project(pos)
    if not path or not RoadPath then
        return nil, nil
    end
    local ok, s, side = pcall(RoadPath.project, path, pos.X, pos.Z)
    if ok and type(s) == "number" then
        return s, side
    end
    return nil, nil
end

local function pointAt(distance)
    if not path or not RoadPath then
        return nil
    end
    local ok, x, y, z = pcall(RoadPath.pointAt, path, distance)
    if ok and type(x) == "number" and type(z) == "number" then
        return Vector3.new(x, y or 0, z)
    end
    return nil
end

local function refreshForces(car)
    if car == forceCar and forceCache then
        return
    end
    forceCar = car
    forceCache = {}
    for _, desc in ipairs(car:GetDescendants()) do
        local cls = desc.ClassName
        if cls == "VectorForce" or cls == "Torque" then
            forceCache[#forceCache + 1] = desc
        end
    end
end

local function silenceGameForces(car)
    refreshForces(car)
    for _, desc in ipairs(forceCache) do
        if desc.ClassName == "VectorForce" then
            desc.Force = Vector3.zero
        else
            desc.Torque = Vector3.zero
        end
    end
    if CarInput and CarInput.Touch then
        local touch = CarInput.Touch
        touch.Active = false
        touch.Steering = false
        touch.Throttle = 0
        touch.Steer = 0
        touch.Brake = 0
        touch.Handbrake = false
    end
end

local function drive(chassis, car)
    if not ensurePath() then
        return
    end
    if CarController and type(CarController.state) == "table" and CarController.state.locked == true then
        lockSince = lockSince or os.clock()
        if os.clock() - lockSince < CountdownSeconds + 0.4 then
            return
        end
    else
        lockSince = nil
    end
    local pos = chassis.Position
    local s, side = project(pos)
    if not s then
        path = nil
        return
    end
    if autoStopAtFinish and finishS and s >= finishS - 8 then
        chassis.AssemblyLinearVelocity = Vector3.new(0, chassis.AssemblyLinearVelocity.Y, 0)
        chassis.AssemblyAngularVelocity = Vector3.zero
        return
    end
    local ahead = pointAt(s + 10)
    local behind = pointAt(s - 10)
    if not ahead or not behind then
        return
    end
    local tangent = flat(ahead - behind)
    local desiredYaw = math.atan2(-tangent.X, -tangent.Z)
    local err = wrapAngle(desiredYaw - yawOf(chassis.CFrame))
    chassis.AssemblyAngularVelocity = Vector3.new(0, math.clamp(err * 9, -8, 8), 0)
    local speed = targetSpeed
    local rightDir = Vector3.new(-tangent.Z, 0, tangent.X)
    local lateral = 0
    if type(side) == "number" then
        lateral = math.clamp(-side * 2.5, -18, 18)
    end
    local y = chassis.AssemblyLinearVelocity.Y
    chassis.AssemblyLinearVelocity = Vector3.new(
        tangent.X * speed + rightDir.X * lateral,
        y,
        tangent.Z * speed + rightDir.Z * lateral
    )
    silenceGameForces(car)
end

local AutoTab = Window:Tab({
    Title = "Auto Drive",
    Icon = "car",
    Locked = false,
})

AutoTab:Toggle({
    Title = "Enable Auto Drive",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        enabled = state
        lockSince = nil
        if state then
            ensurePath()
        end
    end,
})

AutoTab:Toggle({
    Title = "Stop at Finish",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        autoStopAtFinish = state
    end,
})

AutoTab:Slider({
    Title = "Speed",
    Step = 10,
    Value = {
        Min = 50,
        Max = 300,
        Default = 300,
    },
    Callback = function(value)
        targetSpeed = value
    end,
})

local statusParagraph = AutoTab:Paragraph({
    Title = "Status",
    Desc = "Idle",
})

AutoTab:Paragraph({
    Title = "Note",
    Desc = "At the finish, if your mileage target is not reached yet, the server will put you back on the track. This is normal; ignore the mileage display, the race ends by itself once the target is met.",
})

task.spawn(function()
    while true do
        task.wait(0.5)
        local car = getCar()
        local chassis = getChassis(car)
        if chassis and path then
            local s = project(chassis.Position)
            local lockedText = "?"
            if CarController and type(CarController.state) == "table" then
                lockedText = tostring(CarController.state.locked)
            end
            pcall(function()
                local remain = 0
                if lockSince then
                    remain = math.max(0, CountdownSeconds - (os.clock() - lockSince))
                end
                statusParagraph:SetDesc(string.format("s=%s locked=%s countdown=%.1f path=%s",
                    s and string.format("%.0f", s) or "无", lockedText, remain, path and "ready" or "无"))
            end)
        end
    end
end)

local CommunityTab = Window:Tab({
    Title = "Community",
    Icon = "users",
    Locked = false,
})

local DC_LINK = "https://discord.gg/f3Cm63MDFk"

CommunityTab:Paragraph({
    Title = "Join our Discord",
    Desc = "Latest scripts, update notices and support",
})

CommunityTab:Paragraph({
    Title = "Invite link",
    Desc = DC_LINK,
})

CommunityTab:Button({
    Title = "Copy link",
    Desc = "Copy the invite link to clipboard",
    Callback = function()
        local copied = false
        if type(setclipboard) == "function" then
            copied = pcall(setclipboard, DC_LINK)
        end
        if copied then
            WindUI:Notify({ Title = "Copied", Content = DC_LINK, Duration = 3 })
        else
            WindUI:Notify({ Title = "Copy failed", Content = "Please select and copy manually", Duration = 3 })
        end
    end,
})

Window:SelectTab(1)

RunService.Heartbeat:Connect(function()
    if not enabled then
        return
    end
    local car = getCar()
    local chassis = getChassis(car)
    if chassis then
        drive(chassis, car)
    end
end)
