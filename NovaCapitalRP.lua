-- NOVA CAPITAL RP | MINI HUB
-- LocalScript para StarterPlayer > StarterPlayerScripts
-- Uso em seu proprio jogo no Roblox Studio.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local speedOn, jumpOn, flyOn, espOn = false, false, false, false
local normalSpeed, boostSpeed = 16, 32
local normalJump, boostJump = 50, 90
local flySpeed = 60
local highlights = {}
local flyConnection, flyVelocity, flyAttachment
local humanoid, root

local function setCharacter(char)
    humanoid = char:WaitForChild("Humanoid")
    root = char:WaitForChild("HumanoidRootPart")
    humanoid.UseJumpPower = true
    humanoid.WalkSpeed = speedOn and boostSpeed or normalSpeed
    humanoid.JumpPower = jumpOn and boostJump or normalJump
end

if player.Character then setCharacter(player.Character) end
player.CharacterAdded:Connect(setCharacter)

local gui = Instance.new("ScreenGui")
gui.Name = "NovaCapitalRP"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(270, 310)
main.Position = UDim2.new(0.5, -135, 0.5, -155)
main.BackgroundColor3 = Color3.fromRGB(20, 10, 35)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(180, 70, 255)
stroke.Thickness = 2

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.fromRGB(65, 25, 100)
header.Text = "NOVA CAPITAL RP"
header.TextColor3 = Color3.new(1, 1, 1)
header.Font = Enum.Font.GothamBold
header.TextSize = 18
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local buttonCount = 0
local function makeButton(label, callback)
    buttonCount += 1
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -24, 0, 38)
    button.Position = UDim2.fromOffset(12, 56 + (buttonCount - 1) * 46)
    button.BackgroundColor3 = Color3.fromRGB(65, 30, 95)
    button.Text = label .. "  OFF"
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Parent = main
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    button.MouseButton1Click:Connect(function()
        local enabled = callback()
        button.Text = label .. (enabled and "  ON" or "  OFF")
        button.BackgroundColor3 = enabled and Color3.fromRGB(115, 45, 175) or Color3.fromRGB(65, 30, 95)
    end)
end

makeButton("SPEED", function()
    speedOn = not speedOn
    if humanoid then humanoid.WalkSpeed = speedOn and boostSpeed or normalSpeed end
    return speedOn
end)

makeButton("JUMP BOOST", function()
    jumpOn = not jumpOn
    if humanoid then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = jumpOn and boostJump or normalJump
    end
    return jumpOn
end)

local function stopFly()
    flyOn = false
    if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
    if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
    if flyAttachment then flyAttachment:Destroy(); flyAttachment = nil end
    if humanoid then humanoid.AutoRotate = true end
end

makeButton("FLY", function()
    if flyOn then stopFly(); return false end
    if not root or not humanoid then return false end
    flyOn = true
    flyAttachment = Instance.new("Attachment")
    flyAttachment.Parent = root
    flyVelocity = Instance.new("LinearVelocity")
    flyVelocity.Attachment0 = flyAttachment
    flyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    flyVelocity.MaxForce = 100000
    flyVelocity.VectorVelocity = Vector3.zero
    flyVelocity.Parent = root
    humanoid.AutoRotate = false

    flyConnection = RunService.Heartbeat:Connect(function()
        if not flyOn or not root or not root.Parent then stopFly(); return end
        local camera = workspace.CurrentCamera
        local direction = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then direction += camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then direction -= camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then direction += camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then direction -= camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then direction += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then direction -= Vector3.yAxis end
        flyVelocity.VectorVelocity = direction.Magnitude > 0 and direction.Unit * flySpeed or Vector3.zero
    end)
    return true
end)

local function clearESP()
    for _, highlight in pairs(highlights) do highlight:Destroy() end
    table.clear(highlights)
end

local function refreshESP()
    clearESP()
    if not espOn then return end
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player and target.Character then
            local highlight = Instance.new("Highlight")
            highlight.Name = "NovaESP"
            highlight.Adornee = target.Character
            highlight.FillColor = Color3.fromRGB(170, 60, 255)
            highlight.OutlineColor = Color3.new(1, 1, 1)
            highlight.FillTransparency = 0.65
            highlight.Parent = target.Character
            highlights[target] = highlight
        end
    end
end

makeButton("PLAYER ESP", function()
    espOn = not espOn
    refreshESP()
    return espOn
end)

Players.PlayerAdded:Connect(function(target)
    target.CharacterAdded:Connect(function()
        task.wait(1)
        refreshESP()
    end)
end)
Players.PlayerRemoving:Connect(function(target)
    if highlights[target] then highlights[target]:Destroy(); highlights[target] = nil end
end)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(28, 28)
close.Position = UDim2.new(1, -34, 0, 8)
close.Text = "X"
close.BackgroundColor3 = Color3.fromRGB(140, 40, 70)
close.TextColor3 = Color3.new(1, 1, 1)
close.Parent = main
close.MouseButton1Click:Connect(function() main.Visible = false end)

local open = Instance.new("TextButton")
open.Size = UDim2.fromOffset(100, 35)
open.Position = UDim2.fromOffset(12, 12)
open.Text = "NOVA HUB"
open.Visible = false
open.Parent = gui
open.MouseButton1Click:Connect(function() main.Visible = true; open.Visible = false end)
close.MouseButton1Click:Connect(function() open.Visible = true end)

UIS.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
        open.Visible = not main.Visible
    end
end)

-- Arrastar o painel com o mouse
local dragging, dragStart, startPosition = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        main.Position = startPosition + UDim2.fromOffset(delta.X, delta.Y)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

print("NOVA CAPITAL RP carregado!")
