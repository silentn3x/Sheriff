local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Check for Drawing Library (FOV Circle)
local Drawing = Drawing or {}
local FOVCircle = nil
if Drawing.new then
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Thickness = 1
    FOVCircle.NumSides = 100
    FOVCircle.Filled = false
    FOVCircle.Transparency = 1
end

-- Ultimate Configuration (Trigger-Focused)
local Config = {
    Aimbot = {
        Enabled = true,
        TargetPart = "Head",
        FOV = 400,
        Prediction = 0.165,
        TeamCheck = true,
        ShowFOV = true,
        LockOn = true -- Keep target locked
    },
    Triggerbot = {
        Enabled = true,
        Delay = 0, -- Instant
        TeamCheck = true,
        Radius = 5 -- Trigger area around crosshair
    },
    Hitbox = {
        Enabled = true,
        Size = 15
    },
    ESP = {
        Enabled = true,
        Color = Color3.fromRGB(255, 0, 100)
    },
    UI = {
        Accent = Color3.fromRGB(0, 255, 150), -- High-visibility neon
        Visible = true
    }
}

local CurrentTarget = nil

-- UI System
local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "PureRageV4"

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 420, 0, 400)
Main.Position = UDim2.new(0.5, -210, 0.5, -200)
Main.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
Main.BorderSizePixel = 0
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local TopBar = Instance.new("Frame", Main)
TopBar.Size = UDim2.new(1, 0, 0, 45)
TopBar.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
TopBar.BorderSizePixel = 0
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel", TopBar)
Title.Size = UDim2.new(1, -20, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "ANTIGRAVITY | TRIGGER GOD"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left

-- UI Logic
local d, di, ds, sp
TopBar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then d = true ds = i.Position sp = Main.Position end end)
UserInputService.InputChanged:Connect(function(i) if d and i.UserInputType == Enum.UserInputType.MouseMovement then local dl = i.Position - ds Main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + dl.X, sp.Y.Scale, sp.Y.Offset + dl.Y) end end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then d = false end end)

local Content = Instance.new("ScrollingFrame", Main)
Content.Size = UDim2.new(1, -20, 1, -60)
Content.Position = UDim2.new(0, 10, 0, 50)
Content.BackgroundTransparency = 1
Content.CanvasSize = UDim2.new(0, 0, 0, 600)
Content.ScrollBarThickness = 1
Instance.new("UIListLayout", Content).Padding = UDim.new(0, 5)

local function AddToggle(n, c, k)
    local f = Instance.new("Frame", Content)
    f.Size = UDim2.new(1, -10, 0, 35)
    f.BackgroundTransparency = 1
    local l = Instance.new("TextLabel", f)
    l.Size = UDim2.new(0.7, 0, 1, 0)
    l.Text = n
    l.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    l.Font = Enum.Font.Gotham
    l.TextSize = 14
    l.BackgroundTransparency = 1
    l.TextXAlignment = Enum.TextXAlignment.Left
    
    local b = Instance.new("TextButton", f)
    b.Size = UDim2.new(0, 40, 0, 20)
    b.Position = UDim2.new(1, -45, 0.5, -10)
    b.BackgroundColor3 = c[k] and Config.UI.Accent or Color3.fromRGB(40, 40, 40)
    b.Text = ""
    Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
    b.MouseButton1Click:Connect(function()
        c[k] = not c[k]
        b.BackgroundColor3 = c[k] and Config.UI.Accent or Color3.fromRGB(40, 40, 40)
    end)
end

local function AddSlider(n, c, k, min, max)
    local f = Instance.new("Frame", Content)
    f.Size = UDim2.new(1, -10, 0, 45)
    f.BackgroundTransparency = 1
    local l = Instance.new("TextLabel", f)
    l.Size = UDim2.new(1, 0, 0, 20)
    l.Text = n .. ": " .. c[k]
    l.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    l.Font = Enum.Font.Gotham
    l.TextSize = 14
    l.BackgroundTransparency = 1
    l.TextXAlignment = Enum.TextXAlignment.Left
    
    local sb = Instance.new("Frame", f)
    sb.Size = UDim2.new(1, -10, 0, 4)
    sb.Position = UDim2.new(0, 5, 0, 25)
    sb.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    local fl = Instance.new("Frame", sb)
    fl.Size = UDim2.new((c[k] - min) / (max - min), 0, 1, 0)
    fl.BackgroundColor3 = Config.UI.Accent
    
    local function up(i)
        local p = math.clamp((i.Position.X - sb.AbsolutePosition.X) / sb.AbsoluteSize.X, 0, 1)
        local v = math.floor(min + (max - min) * p)
        fl.Size = UDim2.new(p, 0, 1, 0)
        l.Text = n .. ": " .. v
        c[k] = v
    end
    local s = false
    sb.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then s = true up(i) end end)
    UserInputService.InputChanged:Connect(function(i) if s and i.UserInputType == Enum.UserInputType.MouseMovement then up(i) end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then s = false end end)
end

AddToggle("Supreme Aimbot", Config.Aimbot, "Enabled")
AddToggle("Auto-Shoot (God Mode)", Config.Triggerbot, "Enabled")
AddToggle("Big Hitboxes", Config.Hitbox, "Enabled")
AddSlider("Aimbot Range", Config.Aimbot, "FOV", 10, 800)
AddSlider("Hitbox Size", Config.Hitbox, "Size", 1, 30)
AddToggle("Team Check", Config.Aimbot, "TeamCheck")
AddToggle("Show ESP", Config.ESP, "Enabled")

-- Feature Logic
local function IsEnemy(p)
    if not Config.Aimbot.TeamCheck then return true end
    if p == LocalPlayer then return false end
    if p.Team and LocalPlayer.Team then return p.Team ~= LocalPlayer.Team end
    local function r(u)
        local c = u.Character
        if not c then return "I" end
        return (c:FindFirstChild("Knife") or u.Backpack:FindFirstChild("Knife")) and "M" or (c:FindFirstChild("Gun") or u.Backpack:FindFirstChild("Gun")) and "S" or "I"
    end
    local m, t = r(LocalPlayer), r(p)
    return m == "M" or t == "M" or (m == "S" and t == "M")
end

local function GetTarget()
    if Config.Aimbot.LockOn and CurrentTarget and CurrentTarget.Character and CurrentTarget.Character:FindFirstChild("Humanoid") and CurrentTarget.Character.Humanoid.Health > 0 then
        local pt = CurrentTarget.Character:FindFirstChild(Config.Aimbot.TargetPart) or CurrentTarget.Character.PrimaryPart
        if pt then
            local ps, os = Camera:WorldToViewportPoint(pt.Position)
            if os and (Vector2.new(ps.X, ps.Y) - UserInputService:GetMouseLocation()).Magnitude < Config.Aimbot.FOV then return CurrentTarget, pt end
        end
    end
    local t, tp, md = nil, nil, Config.Aimbot.FOV
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 and IsEnemy(p) then
            for _, n in ipairs({"Head", "HumanoidRootPart"}) do
                local part = p.Character:FindFirstChild(n)
                if part then
                    local ps, os = Camera:WorldToViewportPoint(part.Position)
                    if os then
                        local d = (Vector2.new(ps.X, ps.Y) - UserInputService:GetMouseLocation()).Magnitude
                        if d < md then md, t, tp = d, p, part end
                    end
                end
            end
        end
    end
    CurrentTarget = t
    return t, tp
end

-- Ultimate Triggerbot & Loop
RunService.Heartbeat:Connect(function()
    if FOVCircle then
        FOVCircle.Visible = Config.Aimbot.ShowFOV
        FOVCircle.Radius = Config.Aimbot.FOV
        FOVCircle.Position = UserInputService:GetMouseLocation()
        FOVCircle.Color = Config.UI.Accent
    end

    -- Hitbox Expansion
    if Config.Hitbox.Enabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and IsEnemy(p) then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Size = Vector3.new(Config.Hitbox.Size, Config.Hitbox.Size, Config.Hitbox.Size)
                    hrp.Transparency = 0.8
                    hrp.CanCollide = false
                end
            end
        end
    end

    -- Ultra Triggerbot (High Frequency)
    if Config.Triggerbot.Enabled then
        local ray = Camera:ViewportPointToRay(UserInputService:GetMouseLocation().X, UserInputService:GetMouseLocation().Y)
        local hit, pos = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
        if hit and hit.Parent then
            local char = hit.Parent:FindFirstChild("Humanoid") and hit.Parent or (hit.Parent.Parent and hit.Parent.Parent:FindFirstChild("Humanoid") and hit.Parent.Parent)
            if char then
                local pl = Players:GetPlayerFromCharacter(char)
                if pl and IsEnemy(pl) then
                    local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                    if tool then tool:Activate() end
                end
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    local t, p = GetTarget()
    if Config.Aimbot.Enabled and (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)) then
        if t and p then
            local tPos = p.Position + (p.Velocity * Config.Aimbot.Prediction)
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, tPos) -- Hard Instant Lock
        end
    end
end)

-- ESP
local function CreateESP(player)
    local function Setup()
        local c = player.Character or player.CharacterAdded:Wait()
        local h = Instance.new("Highlight", c)
        h.FillColor = Config.ESP.Color
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        local bg = Instance.new("BillboardGui", c)
        bg.Size = UDim2.new(0, 200, 0, 50)
        bg.StudsOffset = Vector3.new(0, 3, 0)
        bg.AlwaysOnTop = true
        local l = Instance.new("TextLabel", bg)
        l.Size = UDim2.new(1, 0, 1, 0)
        l.BackgroundTransparency = 1
        l.TextColor3 = Config.ESP.Color
        l.Font = Enum.Font.GothamBold
        l.TextSize = 14
        local conn
        conn = RunService.RenderStepped:Connect(function()
            if not c.Parent or not player.Parent then conn:Disconnect() return end
            h.Enabled = Config.ESP.Enabled and IsEnemy(player)
            bg.Enabled = h.Enabled
            if h.Enabled then l.Text = player.Name .. " [" .. math.floor((c.WorldPivot.Position - Camera.CFrame.Position).Magnitude) .. "m]" end
        end)
    end
    player.CharacterAdded:Connect(Setup)
    if player.Character then Setup() end
end

for _, p in pairs(Players:GetPlayers()) do if p ~= LocalPlayer then CreateESP(p) end end
Players.PlayerAdded:Connect(function(p) if p ~= LocalPlayer then CreateESP(p) end end)

UserInputService.InputBegan:Connect(function(i, g) if not g and i.KeyCode == Enum.KeyCode.Insert then Config.UI.Visible = not Config.UI.Visible Main.Visible = Config.UI.Visible end end)
