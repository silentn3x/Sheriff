local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Services
local VirtualUser = game:GetService("VirtualUser")

-- Config
local Config = {
    Aimbot = {
        Enabled = true,
        TargetPart = "Head",
        FOV = 350,
        Prediction = 0.165,
        TeamCheck = true,
        Wallbang = true
    },
    Triggerbot = {
        Enabled = true,
        Delay = 0.05,
    },
    Hitbox = {
        Enabled = true,
        Size = 15
    },
    Protection = {
        AntiHitbox = true, -- Prevents others from enlarging YOU
        SpoofSize = true   -- Lies to other scripts about your size
    },
    ESP = {
        Enabled = true,
        Color = Color3.fromRGB(0, 255, 120)
    },
    UI = {
        Accent = Color3.fromRGB(255, 0, 150),
        Visible = true
    }
}

-- UI Setup
local ScreenGui = Instance.new("ScreenGui", CoreGui)
local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 420, 0, 450)
Main.Position = UDim2.new(0.5, -210, 0.5, -225)
Main.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
Main.BorderSizePixel = 0
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local TopBar = Instance.new("Frame", Main)
TopBar.Size = UDim2.new(1, 0, 0, 45)
TopBar.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
TopBar.BorderSizePixel = 0
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel", TopBar)
Title.Size = UDim2.new(1, -20, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "ANTIGRAVITY | SUPREME SHIELD"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left

-- Dragging logic
local d, di, ds, sp
TopBar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then d = true ds = i.Position sp = Main.Position end end)
UserInputService.InputChanged:Connect(function(i) if d and i.UserInputType == Enum.UserInputType.MouseMovement then local dl = i.Position - ds Main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + dl.X, sp.Y.Scale, sp.Y.Offset + dl.Y) end end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then d = false end end)

local Content = Instance.new("ScrollingFrame", Main)
Content.Size = UDim2.new(1, -20, 1, -60)
Content.Position = UDim2.new(0, 10, 0, 55)
Content.BackgroundTransparency = 1
Content.CanvasSize = UDim2.new(0, 0, 0, 650)
Content.ScrollBarThickness = 1
Instance.new("UIListLayout", Content).Padding = UDim.new(0, 6)

local function AddToggle(n, c, k)
    local f = Instance.new("Frame", Content)
    f.Size = UDim2.new(1, -10, 0, 35)
    f.BackgroundTransparency = 1
    local l = Instance.new("TextLabel", f)
    l.Size = UDim2.new(0.7, 0, 1, 0)
    l.Text = n
    l.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    l.Font = Enum.Font.Gotham
    l.TextSize = 13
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

AddToggle("Aimbot Master", Config.Aimbot, "Enabled")
AddToggle("Wallbang Mode", Config.Aimbot, "Wallbang")
AddToggle("Quick trigger (Wallbang)", Config.Triggerbot, "Enabled")
AddToggle("Enemy Hitbox Expand", Config.Hitbox, "Enabled")
AddToggle("Anti-Hitbox (Protection)", Config.Protection, "AntiHitbox")
AddToggle("Property Spoofing", Config.Protection, "SpoofSize")
AddToggle("ESP Visuals", Config.ESP, "Enabled")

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
    local t, tp, md = nil, nil, Config.Aimbot.FOV
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 and IsEnemy(p) then
            local pt = p.Character:FindFirstChild(Config.Aimbot.TargetPart) or p.Character.PrimaryPart
            if pt then
                local ps, os = Camera:WorldToViewportPoint(pt.Position)
                if os then
                    local d = (Vector2.new(ps.X, ps.Y) - UserInputService:GetMouseLocation()).Magnitude
                    if d < md then
                        local visible = true
                        if not Config.Aimbot.Wallbang then
                            local hit = workspace:FindPartOnRayWithIgnoreList(Ray.new(Camera.CFrame.Position, (pt.Position - Camera.CFrame.Position).Unit * 1000), {LocalPlayer.Character, p.Character})
                            if hit then visible = false end
                        end
                        if visible then md, t, tp = d, p, pt end
                    end
                end
            end
        end
    end
    return t, tp
end

-- Spoofing (Metatable Logic)
if getrawmetatable then
    local mt = getrawmetatable(game)
    setreadonly(mt, false)
    local oldIndex = mt.__index
    local oldNewIndex = mt.__newindex

    mt.__index = newcclosure(function(self, key)
        if Config.Protection.SpoofSize and self:IsDescendantOf(LocalPlayer.Character or workspace) and self.ClassName == "Part" then
            if key == "Size" then
                if self.Name == "HumanoidRootPart" then return Vector3.new(2, 2, 1) end
                if self.Name == "Head" then return Vector3.new(1.2, 1.2, 1.2) end
            end
        end
        return oldIndex(self, key)
    end)

    mt.__newindex = newcclosure(function(self, key, value)
        if Config.Protection.AntiHitbox and self:IsDescendantOf(LocalPlayer.Character or workspace) and self.ClassName == "Part" then
            if key == "Size" and (self.Name == "Head" or self.Name == "HumanoidRootPart") then
                return -- Block modification
            end
        end
        return oldNewIndex(self, key, value)
    end)
end

-- Core Loop
RunService.Heartbeat:Connect(function()
    -- Character Protection
    if Config.Protection.AntiHitbox then
        local char = LocalPlayer.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            if hrp and hrp.Size ~= Vector3.new(2, 2, 1) then hrp.Size = Vector3.new(2, 2, 1) end
            if head and head.Size ~= Vector3.new(1.2, 1.2, 1.2) then head.Size = Vector3.new(1.2, 1.2, 1.2) end
        end
    end

    -- Enemy Hitbox Expansion
    if Config.Hitbox.Enabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and IsEnemy(p) then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Size = Vector3.new(Config.Hitbox.Size, Config.Hitbox.Size, Config.Hitbox.Size)
                    hrp.Transparency = 1
                    hrp.CanCollide = false
                end
            end
        end
    end

    -- Wallbang Trigger
    if Config.Triggerbot.Enabled then
        local t, p = GetTarget()
        if t and p then
            local ps, os = Camera:WorldToViewportPoint(p.Position)
            if os and (Vector2.new(ps.X, ps.Y) - UserInputService:GetMouseLocation()).Magnitude < 60 then
                local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool then 
                    VirtualUser:Button1Down(Vector2.new(0,0)) VirtualUser:Button1Up(Vector2.new(0,0))
                    tool:Activate() 
                end
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    local t, p = GetTarget()
    if Config.Aimbot.Enabled and (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)) then
        if t and p then Camera.CFrame = CFrame.new(Camera.CFrame.Position, p.Position + (p.Velocity * Config.Aimbot.Prediction)) end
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
        RunService.RenderStepped:Connect(function()
            if not c.Parent or not player.Parent then return end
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
