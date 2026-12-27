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

local holder = make("ScrollingFrame", main, 5, 49, 240, 287)
holder.ScrollBarThickness, holder.CanvasSize = 3, UDim2.fromOffset(0, 16 * 48)
local function row(index, name, buttonText, size)
    local f = make("Frame", holder, 9, (index - 1) * 48, 222, 44, ROW, 22)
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

---------------- SLIDER ----------------
local active
local function isPress(i)
    return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
end
local function slider(index, label, low, high, value, apply)
    local f = row(index)
    local line = make("Frame", f, 22, 19, 178, 3, WHITE)
    local start = (value - low) / (high - low)
    local knob = make("Frame", f, 16 + start * 178, 14, 13, 13, rgb(215, 215, 215), 7)
    local info = text(make("TextLabel", f, 0, 29, 222, 12), label .. " " .. value, 10)
    local touch = make("TextButton", f, 8, 4, 206, 32)
    touch.Text = ""
    local function slide(x)
        local a = math.clamp((x - line.AbsolutePosition.X) / math.max(line.AbsoluteSize.X, 1), 0, 1)
        local v = math.floor(low + a * (high - low))
        knob.Position = UDim2.fromOffset(16 + a * 178, 14)
        info.Text = label .. " " .. v
        apply(v)
    end
    on(touch.InputBegan, function(i)
        if isPress(i) then
            active, main.Draggable, holder.ScrollingEnabled = slide, false, false
            slide(i.Position.X)
        end
    end)
end
slider(4, "fly speed", 16, 300, 50, function(v) speed = v end)

---------------- PLAYER ----------------
local target
local tpButton = row(5, "TP TO PLAYER", "CLICK", 11)
local selectButton = row(6, "PLAYER", "SELECT v")
local list = make("ScrollingFrame", main, 142, 330, 100, 110, BTN, 14)
list.ZIndex = 5
list.Visible, list.CanvasSize, list.ScrollBarThickness = false, UDim2.new(), 4
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
local layout = Instance.new("UIListLayout", list)
layout.Padding, layout.HorizontalAlignment = UDim.new(0, 3), Enum.HorizontalAlignment.Center

on(selectButton.MouseButton1Click, function()
    list.Visible = not list.Visible
    if not list.Visible then return end
    for _, c in ipairs(list:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local b = text(make("TextButton", list, 0, 0, 86, 22, ROW, 11), other.DisplayName, 10)
            b.ZIndex = 6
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

---------------- FITUR TAMBAHAN ----------------
local cleanups = {}
local function toggle(index, name, apply)
    local b = row(index, name, "OFF", 13)
    local state = false
    local function set(value)
        state = value
        b.Text = state and "ON" or "OFF"
        b.BackgroundColor3 = state and rgb(60, 170, 90) or BTN
        apply(state)
    end
    on(b.MouseButton1Click, function() set(not state) end)
    table.insert(cleanups, function() if state then set(false) end end)
end

-- ESP
local COLOR_LIST = {
    {"PUTIH", WHITE}, {"MERAH", rgb(255, 40, 40)}, {"JINGGA", rgb(255, 140, 0)},
    {"KUNING", rgb(255, 230, 0)}, {"HIJAU", rgb(40, 255, 80)}, {"CYAN", rgb(0, 230, 255)},
    {"BIRU", rgb(40, 110, 255)}, {"UNGU", rgb(170, 60, 255)}, {"PINK", rgb(255, 80, 200)},
    {"HITAM", Color3.new(0, 0, 0)}, {"PELANGI"},
}
local color, esp, marks = 1, false, {}
local function clear(other)
    if marks[other] then
        marks[other].h:Destroy()
        marks[other].tag:Destroy()
        marks[other] = nil
    end
end
toggle(7, "ESP PLAYER", function(value)
    esp = value
    if not esp then
        for other in pairs(marks) do clear(other) end
    end
end)
local colorButton = row(8, "WARNA ESP", "PUTIH", 13)
on(colorButton.MouseButton1Click, function()
    color = color % #COLOR_LIST + 1
    colorButton.Text = COLOR_LIST[color][1]
end)
on(Players.PlayerRemoving, clear)
on(RunService.RenderStepped, function()
    if not esp then return end
    local c = COLOR_LIST[color][2] or Color3.fromHSV(os.clock() * 0.3 % 1, 1, 1)
    for _, other in ipairs(Players:GetPlayers()) do
        local char = other ~= player and other.Character
        local head = char and char:FindFirstChild("Head")
        if head then
            local m = marks[other]
            if not m or m.h.Adornee ~= char or m.tag.Adornee ~= head then
                clear(other)
                local h = Instance.new("Highlight", gui)
                h.Adornee, h.DepthMode = char, Enum.HighlightDepthMode.AlwaysOnTop
                local tag = Instance.new("BillboardGui", gui)
                tag.Adornee, tag.AlwaysOnTop = head, true
                tag.Size, tag.StudsOffset = UDim2.fromOffset(220, 26), Vector3.new(0, 2.5, 0)
                local t = text(make("TextLabel", tag, 0, 0, 220, 26), other.DisplayName, 20)
                t.TextStrokeTransparency = 0
                m = {h = h, tag = tag, name = t}
                marks[other] = m
            end
            m.h.FillColor, m.h.OutlineColor, m.name.TextColor3 = c, c, c
        end
    end
end)

-- NoClip
local noclip, changed = false, {}
toggle(9, "NOCLIP", function(value)
    noclip = value
    if not noclip then
        for part in pairs(changed) do part.CanCollide = true end
        changed = {}
    end
end)
on(RunService.Stepped, function()
    local char = noclip and player.Character
    for _, o in ipairs(char and char:GetDescendants() or {}) do
        if o:IsA("BasePart") and o.CanCollide then
            changed[o] = true
            o.CanCollide = false
        end
    end
end)

-- WalkSpeed
local walk, walkOn, normal = 50, false, 16
toggle(10, "WALKSPEED", function(value)
    local _, hum = character()
    if value and hum then normal = hum.WalkSpeed end
    walkOn = value
    if not value and hum then hum.WalkSpeed = normal end
end)
slider(11, "walkspeed", 16, 300, 50, function(v) walk = v end)

-- Inf Jump
local infJump = false
toggle(12, "INF JUMP", function(value) infJump = value end)
on(Input.JumpRequest, function()
    local _, hum = character()
    if infJump and hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

-- Invisible (metode kursi)
local seat
toggle(13, "INVISIBLE", function(value)
    local char, _, root = character()
    if seat then seat:Destroy() seat = nil end
    if char then
        for _, o in ipairs(char:GetDescendants()) do
            if (o:IsA("BasePart") or o:IsA("Decal")) and o ~= root then
                o.LocalTransparencyModifier = value and 0.5 or 0
            end
        end
    end
    local torso = char and (char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
    if value and torso then
        local back = root.CFrame
        local away = Vector3.new(0, 5000, 0)
        char:PivotTo(CFrame.new(away))
        task.wait(0.2)
        seat = Instance.new("Seat")
        seat.Transparency, seat.CanCollide, seat.Position = 1, false, away
        seat.Parent = workspace
        local weld = Instance.new("Weld", seat)
        weld.Part0, weld.Part1 = seat, torso
        task.wait()
        seat.CFrame = back
    end
end)

-- Anti Knockback
local anti = false
toggle(14, "ANTI KNOCKBACK", function(value)
    anti = value
    local _, hum = character()
    if hum then
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, not value)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, not value)
    end
end)
on(RunService.Heartbeat, function()
    local _, hum, root = character()
    if not hum then return end
    if walkOn then hum.WalkSpeed = walk end
    if anti and not flying then
        local v = root.AssemblyLinearVelocity
        if Vector3.new(v.X, 0, v.Z).Magnitude > hum.WalkSpeed * 1.3 + 5 then
            root.AssemblyLinearVelocity = Vector3.new(0, math.min(v.Y, 0), 0)
        end
    end
end)

-- Jalan melayang: pijakan tak terlihat setinggi lantai terakhir
local floor, floorY
toggle(15, "JALAN MELAYANG", function(value)
    if floor then floor:Destroy() floor = nil end
    local _, hum, root = character()
    if value and root then
        floorY = root.Position.Y - hum.HipHeight - root.Size.Y / 2
        if hum.HipHeight == 0 then floorY = root.Position.Y - 3 end
        floor = Instance.new("Part")
        floor.Anchored, floor.Transparency, floor.Size = true, 1, Vector3.new(8, 1, 8)
        floor.Parent = workspace
    end
end)
on(RunService.Stepped, function()
    local char, hum, root = character()
    if not (floor and hum) then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char, floor}
    local hit = workspace:Raycast(root.Position, Vector3.new(0, -4.5, 0), params)
    if hit and hit.Instance.CanCollide then floorY = hit.Position.Y end
    floor.Position = Vector3.new(root.Position.X, floorY - 0.55, root.Position.Z)
end)
holder.CanvasSize = UDim2.fromOffset(0, 15 * 48)

---------------- UBAH UKURAN ----------------
local grip = text(make("TextButton", main, 3, 322, 22, 22), "✥", 20)
grip.TextColor3, grip.ZIndex = Color3.new(0, 0, 0), 7
local from, startScale
on(grip.InputBegan, function(i)
    if isPress(i) then from, startScale, main.Draggable = i.Position, scale.Scale, false end
end)
on(Input.InputChanged, function(i)
    if i.UserInputType ~= Enum.UserInputType.Touch
        and i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
    if active then active(i.Position.X) end
    if from then
        local d = i.Position - from
        scale.Scale = math.clamp(startScale + (d.Y - d.X) / 400, 0.5, 1.8)
    end
end)
on(Input.InputEnded, function(i)
    if isPress(i) then
        active, from, main.Draggable, holder.ScrollingEnabled = nil, nil, true, true
    end
end)

local function shutdown()
    setFly(false)
    for _, fn in ipairs(cleanups) do pcall(fn) end
    for _, c in ipairs(connections) do c:Disconnect() end
    gui:Destroy()
end
env.SCFALL_CLOSE = shutdown
on(close.MouseButton1Click, shutdown)
