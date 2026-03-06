-- W15 Hub Loading Screen
-- Black rounded-corner panel, white particles, draggable, 15s realistic loading bar

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

-- ──────────────────────────────────────────────
-- CONFIG
-- ──────────────────────────────────────────────
local LOAD_DURATION    = 15
local PARTICLE_COUNT   = 60
local BACKGROUND_COLOR = Color3.fromRGB(8, 8, 10)
local ACCENT_COLOR     = Color3.fromRGB(255, 255, 255)
local DIM_COLOR        = Color3.fromRGB(180, 180, 180)
local TRACK_COLOR      = Color3.fromRGB(30, 30, 33)

local MESSAGES = {
    "Initializing core modules...",
    "Loading user interface...",
    "Fetching remote configurations...",
    "Verifying script integrity...",
    "Connecting to remote server...",
    "Compiling execution environment...",
    "Loading asset registry...",
    "Applying user preferences...",
    "Injecting runtime patches...",
    "Finalizing setup...",
}

-- ──────────────────────────────────────────────
-- SCREEN GUI
-- ──────────────────────────────────────────────
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "W15HubLoadingScreen"
ScreenGui.ResetOnSpawn   = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder   = 9999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent         = PlayerGui

-- Dim backdrop
local Backdrop = Instance.new("Frame")
Backdrop.Size                   = UDim2.fromScale(1, 1)
Backdrop.BackgroundColor3       = Color3.fromRGB(0, 0, 0)
Backdrop.BackgroundTransparency = 0.35
Backdrop.BorderSizePixel        = 0
Backdrop.ZIndex                 = 1
Backdrop.Parent                 = ScreenGui

-- ──────────────────────────────────────────────
-- MAIN PANEL  (starts fully invisible)
-- ──────────────────────────────────────────────
local Panel = Instance.new("Frame")
Panel.Name                   = "Panel"
Panel.Size                   = UDim2.new(0, 520, 0, 280)
Panel.AnchorPoint            = Vector2.new(0.5, 0.5)
Panel.Position               = UDim2.new(0.5, 0, 0.55, 0)
Panel.BackgroundColor3       = BACKGROUND_COLOR
Panel.BackgroundTransparency = 1        -- hidden until entrance tween
Panel.BorderSizePixel        = 0
Panel.ClipsDescendants       = true
Panel.ZIndex                 = 2
Panel.Parent                 = ScreenGui

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 22)
PanelCorner.Parent       = Panel

local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color        = Color3.fromRGB(55, 55, 60)
PanelStroke.Thickness    = 1.2
PanelStroke.Transparency = 1            -- hidden until entrance tween
PanelStroke.Parent       = Panel

-- ──────────────────────────────────────────────
-- PARTICLE CANVAS
-- ──────────────────────────────────────────────
local ParticleCanvas = Instance.new("Frame")
ParticleCanvas.Size                   = UDim2.fromScale(1, 1)
ParticleCanvas.BackgroundTransparency = 1
ParticleCanvas.BorderSizePixel        = 0
ParticleCanvas.ZIndex                 = 3
ParticleCanvas.Parent                 = Panel

-- ──────────────────────────────────────────────
-- LABELS  (start invisible)
-- ──────────────────────────────────────────────
local Title = Instance.new("TextLabel")
Title.Size                   = UDim2.new(1, -60, 0, 56)
Title.Position               = UDim2.new(0, 30, 0, 38)
Title.BackgroundTransparency = 1
Title.Text                   = "W15 Hub"
Title.TextColor3             = ACCENT_COLOR
Title.TextSize               = 38
Title.Font                   = Enum.Font.GothamBold
Title.TextXAlignment         = Enum.TextXAlignment.Left
Title.TextTransparency       = 1
Title.ZIndex                 = 5
Title.Parent                 = Panel

local Subtitle = Instance.new("TextLabel")
Subtitle.Size                   = UDim2.new(1, -60, 0, 20)
Subtitle.Position               = UDim2.new(0, 32, 0, 92)
Subtitle.BackgroundTransparency = 1
Subtitle.Text                   = "LOADING  ·  PLEASE WAIT"
Subtitle.TextColor3             = DIM_COLOR
Subtitle.TextSize               = 11
Subtitle.Font                   = Enum.Font.GothamSemibold
Subtitle.TextXAlignment         = Enum.TextXAlignment.Left
Subtitle.TextTransparency       = 1
Subtitle.ZIndex                 = 5
Subtitle.Parent                 = Panel

local StatusText = Instance.new("TextLabel")
StatusText.Size                   = UDim2.new(1, -120, 0, 18)
StatusText.Position               = UDim2.new(0, 30, 0, 182)
StatusText.BackgroundTransparency = 1
StatusText.Text                   = MESSAGES[1]
StatusText.TextColor3             = DIM_COLOR
StatusText.TextSize               = 12
StatusText.Font                   = Enum.Font.Gotham
StatusText.TextXAlignment         = Enum.TextXAlignment.Left
StatusText.TextTransparency       = 1
StatusText.ZIndex                 = 5
StatusText.Parent                 = Panel

local PercentLabel = Instance.new("TextLabel")
PercentLabel.Size                   = UDim2.new(0, 60, 0, 18)
PercentLabel.Position               = UDim2.new(1, -90, 0, 182)
PercentLabel.BackgroundTransparency = 1
PercentLabel.Text                   = "0%"
PercentLabel.TextColor3             = ACCENT_COLOR
PercentLabel.TextSize               = 12
PercentLabel.Font                   = Enum.Font.GothamSemibold
PercentLabel.TextXAlignment         = Enum.TextXAlignment.Right
PercentLabel.TextTransparency       = 1
PercentLabel.ZIndex                 = 5
PercentLabel.Parent                 = Panel

-- ──────────────────────────────────────────────
-- BAR TRACK  (starts invisible — this is the gray groove)
-- ──────────────────────────────────────────────
local BarTrack = Instance.new("Frame")
BarTrack.Name                   = "BarTrack"
BarTrack.Size                   = UDim2.new(1, -60, 0, 10)
BarTrack.Position               = UDim2.new(0, 30, 0, 207)
BarTrack.BackgroundColor3       = TRACK_COLOR
BarTrack.BackgroundTransparency = 1    -- hidden until entrance tween
BarTrack.BorderSizePixel        = 0
BarTrack.ZIndex                 = 5
BarTrack.Parent                 = Panel

local BarTrackCorner = Instance.new("UICorner")
BarTrackCorner.CornerRadius = UDim.new(1, 0)
BarTrackCorner.Parent       = BarTrack

-- White fill (always opaque — grows via Size)
local BarFill = Instance.new("Frame")
BarFill.Name                   = "BarFill"
BarFill.Size                   = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3       = ACCENT_COLOR
BarFill.BackgroundTransparency = 0
BarFill.BorderSizePixel        = 0
BarFill.ZIndex                 = 6
BarFill.Parent                 = BarTrack

local BarFillCorner = Instance.new("UICorner")
BarFillCorner.CornerRadius = UDim.new(1, 0)
BarFillCorner.Parent       = BarFill

-- Shimmer sweep
local Shimmer = Instance.new("Frame")
Shimmer.Size                   = UDim2.new(0.35, 0, 1, 0)
Shimmer.Position               = UDim2.fromScale(-0.4, 0)
Shimmer.BackgroundColor3       = Color3.fromRGB(255, 255, 255)
Shimmer.BackgroundTransparency = 0.72
Shimmer.BorderSizePixel        = 0
Shimmer.ZIndex                 = 7
Shimmer.Parent                 = BarFill

local ShimmerCorner = Instance.new("UICorner")
ShimmerCorner.CornerRadius = UDim.new(1, 0)
ShimmerCorner.Parent       = Shimmer

-- ──────────────────────────────────────────────
-- PARTICLES  (start invisible)
-- ──────────────────────────────────────────────
local particles = {}

for i = 1, PARTICLE_COUNT do
    local d = {
        x     = math.random(0, 1000) / 1000,
        y     = math.random(0, 1000) / 1000,
        vx    = (math.random(-100, 100) / 100) * 0.00015,
        vy    = (math.random(-100, 100) / 100) * 0.00015,
        size  = math.random(2, 5),
        alpha = math.random(15, 55) / 100,
    }
    local dot = Instance.new("Frame")
    dot.Size                   = UDim2.new(0, d.size, 0, d.size)
    dot.Position               = UDim2.fromScale(d.x, d.y)
    dot.BackgroundColor3       = ACCENT_COLOR
    dot.BackgroundTransparency = 1      -- hidden until entrance tween
    dot.BorderSizePixel        = 0
    dot.ZIndex                 = 4
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent       = dot
    dot.Parent     = ParticleCanvas
    particles[i]   = { frame = dot, data = d }
end

-- ──────────────────────────────────────────────
-- DRAG SUPPORT
-- ──────────────────────────────────────────────
local dragging      = false
local dragStart     = nil
local panelStartPos = nil

Panel.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging      = true
        dragStart     = input.Position
        panelStartPos = Panel.Position
    end
end)

Panel.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        Panel.Position = UDim2.new(
            panelStartPos.X.Scale,
            panelStartPos.X.Offset + delta.X,
            panelStartPos.Y.Scale,
            panelStartPos.Y.Offset + delta.Y
        )
    end
end)

-- ──────────────────────────────────────────────
-- REALISTIC PROGRESS CURVE
-- ──────────────────────────────────────────────
local function realisticProgress(t)
    if     t < 0.10 then return t / 0.10 * 0.18
    elseif t < 0.30 then return 0.18 + (t - 0.10) / 0.20 * 0.14
    elseif t < 0.45 then return 0.32 + (t - 0.30) / 0.15 * 0.20
    elseif t < 0.60 then return 0.52 + (t - 0.45) / 0.15 * 0.08
    elseif t < 0.75 then return 0.60 + (t - 0.60) / 0.15 * 0.18
    elseif t < 0.90 then return 0.78 + (t - 0.75) / 0.15 * 0.10
    else                  return 0.88 + (t - 0.90) / 0.10 * 0.12
    end
end

-- ──────────────────────────────────────────────
-- MAIN LOOP
-- ──────────────────────────────────────────────
local startTime         = nil   -- assigned after entrance finishes
local lastMsgChange     = 0
local messageIndex      = 1
local shimmerOffset     = 0
local running           = false
local loopConn

loopConn = RunService.RenderStepped:Connect(function(dt)
    if not running then return end

    local elapsed = tick() - startTime
    local t       = math.clamp(elapsed / LOAD_DURATION, 0, 1)
    local pct     = realisticProgress(t)

    -- grow white bar
    BarFill.Size      = UDim2.new(pct, 0, 1, 0)
    PercentLabel.Text = math.floor(pct * 100) .. "%"

    -- shimmer
    shimmerOffset    = (shimmerOffset + dt * 0.55) % 1.35
    Shimmer.Position = UDim2.fromScale(shimmerOffset - 0.35, 0)

    -- status messages
    local interval = LOAD_DURATION / #MESSAGES
    if elapsed - lastMsgChange >= interval then
        lastMsgChange = elapsed
        messageIndex  = math.min(messageIndex + 1, #MESSAGES)
        StatusText.Text = MESSAGES[messageIndex]
    end

    -- float particles
    for _, p in ipairs(particles) do
        local d = p.data
        d.x = d.x + d.vx
        d.y = d.y + d.vy
        if d.x < -0.02 then d.x = 1.02 end
        if d.x >  1.02 then d.x = -0.02 end
        if d.y < -0.02 then d.y = 1.02 end
        if d.y >  1.02 then d.y = -0.02 end
        p.frame.Position = UDim2.fromScale(d.x, d.y)
    end

    -- finish
    if t >= 1 then
        running = false
        loopConn:Disconnect()
        task.delay(0.4, function()
            TweenService:Create(Panel,    TweenInfo.new(0.55, Enum.EasingStyle.Quad), {BackgroundTransparency = 1}):Play()
            TweenService:Create(Backdrop, TweenInfo.new(0.55, Enum.EasingStyle.Quad), {BackgroundTransparency = 1}):Play()
            for _, child in ipairs(Panel:GetDescendants()) do
                if child:IsA("TextLabel") then
                    TweenService:Create(child, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {TextTransparency = 1}):Play()
                elseif child:IsA("Frame") then
                    TweenService:Create(child, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {BackgroundTransparency = 1}):Play()
                end
            end
            task.delay(0.65, function() ScreenGui:Destroy() end)
        end)
    end
end)

-- ──────────────────────────────────────────────
-- ENTRANCE ANIMATION
-- Everything starts invisible; we tween each piece in.
-- The loading timer only starts AFTER the entrance completes.
-- ──────────────────────────────────────────────
task.delay(0.05, function()
    TweenService:Create(Panel, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position             = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundTransparency = 0,
    }):Play()

    task.delay(0.25, function()
        TweenService:Create(PanelStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {Transparency = 0}):Play()
        TweenService:Create(BarTrack,    TweenInfo.new(0.3, Enum.EasingStyle.Quad), {BackgroundTransparency = 0}):Play()
        TweenService:Create(Title,        TweenInfo.new(0.4, Enum.EasingStyle.Quad), {TextTransparency = 0}):Play()
        TweenService:Create(Subtitle,     TweenInfo.new(0.4, Enum.EasingStyle.Quad), {TextTransparency = 0.3}):Play()
        TweenService:Create(StatusText,   TweenInfo.new(0.4, Enum.EasingStyle.Quad), {TextTransparency = 0.25}):Play()
        TweenService:Create(PercentLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {TextTransparency = 0}):Play()

        for _, p in ipairs(particles) do
            TweenService:Create(p.frame, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
                BackgroundTransparency = 1 - p.data.alpha,
            }):Play()
        end

        -- start loading timer once entrance is settled
        task.delay(0.45, function()
            startTime = tick()
            running   = true
        end)
    end)
end)
