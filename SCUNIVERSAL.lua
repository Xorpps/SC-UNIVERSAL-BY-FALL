-- SC FALL | Universal
repeat task.wait() until game:IsLoaded()
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.SCFALL_CLOSE then pcall(env.SCFALL_CLOSE) end

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn, gui.DisplayOrder = false, 50
gui.Parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
local connections = {}
local function on(signal, fn) table.insert(connections, signal:Connect(fn)) end

local function notify(text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {Title = "SC FALL", Text = text, Duration = 4})
    end)
end
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local BG, ROW, BTN = rgb(64, 73, 134), rgb(39, 48, 115), rgb(176, 183, 249)
local WHITE, RED = Color3.new(1, 1, 1), rgb(244, 67, 54)

local function make(class, parent, x, y, w, h, color, radius)
    local o = Instance.new(class, parent)
    o.Position, o.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
    o.BorderSizePixel = 0
    if color then o.BackgroundColor3 = color else o.BackgroundTransparency = 1 end
    if radius then Instance.new("UICorner", o).CornerRadius = UDim.new(0, radius) end
    return o
end
local function text(o, value, size)
    o.Text, o.TextColor3, o.Font, o.TextSize = value, WHITE, Enum.Font.Arcade, size
    return o
end
local function character()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if hum and root then return char, hum, root end
end

---------------- PANEL ----------------
local main = make("Frame", gui, 0, 0, 250, 346, Color3.new(0, 0, 0))
main.Position = UDim2.new(0.5, -125, 0, 20)
main.Active, main.Draggable = true, true
local scale = Instance.new("UIScale", main)
scale.Scale = math.min(1, workspace.CurrentCamera.ViewportSize.Y * 0.85 / 346)
make("Frame", main, 5, 5, 240, 336, BG)
text(make("TextLabel", main, 20, 16, 110, 24), "SC FALL", 22).TextXAlignment = Enum.TextXAlignment.Left
local mini = make("TextButton", main, 178, 14, 26, 28)
mini.Text = ""
make("Frame", mini, 5, 19, 16, 5, WHITE)
local close = text(make("TextButton", main, 208, 14, 28, 28), "X", 28)
close.TextColor3 = rgb(255, 50, 60)

local function row(index, name, buttonText, size)
    local f = make("Frame", main, 14, 49 + (index - 1) * 48, 222, 44, ROW, 22)
    if not name then return f end
    text(make("TextLabel", f, 14, 0, 115, 44), name, size or 15).TextXAlignment = Enum.TextXAlignment.Left
    return text(make("TextButton", f, 131, 10, 78, 23, BTN, 12), buttonText, 14)
end

---------------- SET POSITION DAN TELEPORT ----------------
local saved
on(row(1, "SET POSITION", "SAVE", 13).MouseButton1Click, function()
    local _, _, root = character()
    if root then saved = root.CFrame notify("Posisi disimpan") end
end)
on(row(2, "TELEPORT", "CLICK").MouseButton1Click, function()
    local char = character()
    if not saved then return notify("Tekan SAVE dulu") end
    if char then char:PivotTo(saved) end
end)

---------------- FLY ----------------
local speed, flying = 50, false
local velocity, gyro
local flyButton = row(3, "FLY", "CLICK")
local function setFly(value)
    flying = value
    if velocity then velocity:Destroy() velocity = nil end
    if gyro then gyro:Destroy() gyro = nil end
    local _, hum, root = character()
    if hum then hum.PlatformStand = flying end
    if flying and root then
        velocity = Instance.new("BodyVelocity", root)
        velocity.MaxForce, velocity.Velocity = Vector3.new(1, 1, 1) * 1e6, Vector3.zero
        gyro = Instance.new("BodyGyro", root)
        gyro.MaxTorque, gyro.P = Vector3.new(1, 1, 1) * 1e6, 1e4
    end
    flyButton.Text = flying and "ON" or "CLICK"
    flyButton.BackgroundColor3 = flying and rgb(60, 170, 90) or BTN
end
on(flyButton.MouseButton1Click, function() setFly(not flying) end)
on(player.CharacterAdded, function() setFly(false) end)
on(RunService.RenderStepped, function()
    local _, hum = character()
    if not (flying and hum and velocity) then return end
    local cam = workspace.CurrentCamera.CFrame
    local look = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z)
    local move = Vector3.zero
    if look.Magnitude > 0.01 then
        -- arah joystick relatif terhadap kamera, naik turun ikut pandangan
        local rel = CFrame.lookAt(Vector3.zero, look):VectorToObjectSpace(hum.MoveDirection)
        move = cam.LookVector * -rel.Z + cam.RightVector * rel.X
    end
    velocity.Velocity = move * speed
    gyro.CFrame = cam
end)

---------------- SLIDER KECEPATAN ----------------
local slider = row(4)
local line = make("Frame", slider, 22, 21, 178, 3, WHITE)
local knob = make("Frame", slider, 16, 16, 13, 13, rgb(215, 215, 215), 7)
local speedLabel = text(make("TextLabel", slider, 0, 29, 222, 12), "speed 50", 10)
local touch = make("TextButton", slider, 8, 6, 206, 32)
touch.Text = ""
local sliding = false
local function slide(x)
    local a = math.clamp((x - line.AbsolutePosition.X) / math.max(line.AbsoluteSize.X, 1), 0, 1)
    speed = math.floor(16 + a * 284)
    knob.Position = UDim2.fromOffset(16 + a * 178, 16)
    speedLabel.Text = "speed " .. speed
end
local function isPress(i)
    return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
end
on(touch.InputBegan, function(i)
    if isPress(i) then sliding, main.Draggable = true, false slide(i.Position.X) end
end)
on(Input.InputChanged, function(i)
    if sliding and (i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseMovement) then
        slide(i.Position.X)
    end
end)
on(Input.InputEnded, function(i)
    if isPress(i) then sliding, main.Draggable = false, true end
end)

---------------- PLAYER ----------------
local target
local tpButton = row(5, "TP TO PLAYER", "CLICK", 11)
local selectButton = row(6, "PLAYER", "SELECT v")
local list = make("ScrollingFrame", main, 254, 180, 140, 166, ROW, 10)
list.Visible, list.CanvasSize, list.ScrollBarThickness = false, UDim2.new(), 4
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
Instance.new("UIListLayout", list).Padding = UDim.new(0, 3)

on(selectButton.MouseButton1Click, function()
    list.Visible = not list.Visible
    if not list.Visible then return end
    for _, c in ipairs(list:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local b = text(make("TextButton", list, 0, 0, 134, 26, BTN, 8), other.DisplayName, 12)
            b.TextTruncate = Enum.TextTruncate.AtEnd
            b.MouseButton1Click:Connect(function()
                target, list.Visible = other, false
                selectButton.Text = string.sub(other.Name, 1, 8) .. " v"
            end)
        end
    end
end)
on(tpButton.MouseButton1Click, function()
    local char = character()
    local other = target and target.Parent and target.Character
    if not other then return notify("Pilih player dulu") end
    if char then char:PivotTo(other:GetPivot() * CFrame.new(0, 0, 4)) end
end)

---------------- LOGO ----------------
local logo = make("TextButton", gui, 20, 90, 60, 60)
logo.Text, logo.Visible, logo.Draggable = "", false, true
local PIXELS = {
    ".....BBBBB.....", "...BBRRRRRBB...", "..BRRRRRRRRRB..", ".BRRRRRRRRRRRB.",
    ".BRRWWRRRWWRRB.", "BRRRWWWRWWWRRRB", "BRRRRWWWWWRRRRB", "BRRRRRWWWRRRRRB",
    "BRRRRWWWWWRRRRB", "BRRRWWWRWWWRRRB", ".BRRWWRRRWWRRB.", ".BRRRRRRRRRRRB.",
    "..BRRRRRRRRRB..", "...BBRRRRRBB...", ".....BBBBB.....",
}
local COLORS = {B = Color3.new(0, 0, 0), R = RED, W = WHITE}
for y, line_ in ipairs(PIXELS) do
    for x = 1, #line_ do
        local color = COLORS[line_:sub(x, x)]
        if color then make("Frame", logo, (x - 1) * 4, (y - 1) * 4, 4, 4, color) end
    end
end
on(mini.MouseButton1Click, function() main.Visible, logo.Visible = false, true end)
on(logo.MouseButton1Click, function() main.Visible, logo.Visible = true, false end)

local function shutdown()
    setFly(false)
    for _, c in ipairs(connections) do c:Disconnect() end
    gui:Destroy()
end
env.SCFALL_CLOSE = shutdown
on(close.MouseButton1Click, shutdown)
