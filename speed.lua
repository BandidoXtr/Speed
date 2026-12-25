--[[ VENICE SPEED · escribe el número y pulsa APLICAR · QUITAR vuelve a 16 ]]
local Players    = game:GetService("Players")
local UIS        = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LP         = Players.LocalPlayer

if getgenv().VeniceSpeedCleanup then pcall(getgenv().VeniceSpeedCleanup) end

local conns = {}
local function track(c) conns[#conns + 1] = c return c end
local gui

getgenv().VeniceSpeedCleanup = function()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    if gui then gui:Destroy() end
end

local parent = (gethui and gethui()) or game:GetService("CoreGui")

gui = Instance.new("ScreenGui")
gui.Name = "VeniceSpeed"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 175, 0, 122)
frame.Position = UDim2.new(0, 12, 0.5, -61)
frame.BackgroundColor3 = Color3.fromRGB(17, 17, 21)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 9)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(60, 60, 70)

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 28)
bar.BackgroundColor3 = Color3.fromRGB(26, 26, 33)
bar.BorderSizePixel = 0
bar.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextColor3 = Color3.fromRGB(235, 235, 245)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "SPEED"
title.Parent = bar

local dragging, dragStart, startPos
bar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging, dragStart, startPos = true, input.Position, frame.Position
    end
end)
track(UIS.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseMovement then
        local d = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y
        )
    end
end))
track(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end))

local box = Instance.new("TextBox")
box.Size = UDim2.new(1, -16, 0, 26)
box.Position = UDim2.new(0, 8, 0, 34)
box.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
box.TextColor3 = Color3.fromRGB(240, 240, 245)
box.Font = Enum.Font.Gotham
box.TextSize = 13
box.BorderSizePixel = 0
box.ClearTextOnFocus = false
box.Text = "50"
box.PlaceholderText = "número"
box.Parent = frame
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
Instance.new("UIPadding", box).PaddingLeft = UDim.new(0, 8)

local apply = Instance.new("TextButton")
apply.Size = UDim2.new(1, -86, 0, 26)
apply.Position = UDim2.new(0, 8, 0, 66)
apply.BackgroundColor3 = Color3.fromRGB(40, 90, 160)
apply.TextColor3 = Color3.new(1, 1, 1)
apply.Font = Enum.Font.GothamBold
apply.TextSize = 12
apply.Text = "APLICAR"
apply.BorderSizePixel = 0
apply.Parent = frame
Instance.new("UICorner", apply).CornerRadius = UDim.new(0, 6)

local reset = Instance.new("TextButton")
reset.Size = UDim2.new(0, 62, 0, 26)
reset.Position = UDim2.new(1, -70, 0, 66)
reset.BackgroundColor3 = Color3.fromRGB(120, 45, 45)
reset.TextColor3 = Color3.new(1, 1, 1)
reset.Font = Enum.Font.GothamBold
reset.TextSize = 12
reset.Text = "QUITAR"
reset.BorderSizePixel = 0
reset.Parent = frame
Instance.new("UICorner", reset).CornerRadius = UDim.new(0, 6)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -16, 0, 18)
status.Position = UDim2.new(0, 8, 0, 98)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextColor3 = Color3.fromRGB(150, 150, 165)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Text = "Inactivo"
status.Parent = frame

local enabled = false
local value = 50

apply.MouseButton1Click:Connect(function()
    local n = tonumber(box.Text)
    if not n then box.Text = tostring(value) return end
    value = math.clamp(math.floor(n), 1, 5000)
    box.Text = tostring(value)
    enabled = true
    status.Text = "Activo: " .. value
    status.TextColor3 = Color3.fromRGB(90, 220, 140)
end)

reset.MouseButton1Click:Connect(function()
    enabled = false
    status.Text = "Inactivo"
    status.TextColor3 = Color3.fromRGB(150, 150, 165)
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = 16 end
end)

track(RunService.RenderStepped:Connect(function()
    if not enabled then return end
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum and hum.WalkSpeed ~= value then hum.WalkSpeed = value end
end))

track(LP.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and enabled then hum.WalkSpeed = value end
end))

print("[Venice Speed] Listo.")