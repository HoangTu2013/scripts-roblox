local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService") -- Thêm TweenService để làm Animation

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = newChar:WaitForChild("Humanoid")
    rootPart = newChar:WaitForChild("HumanoidRootPart")
end)

local speedEnabled, speedVal = false, 50
local jumpEnabled, jumpVal = false, 100
local flyEnabled, flyVal = false, 50
local gravityEnabled, gravityVal = false, 196.2
local noclipEnabled = false
local antiFlingEnabled = false
local fullBrightEnabled, fullBrightVal = false, 2
local infiniteJumpEnabled = false
local aimbotEnabled, aimbotFOV = false, 150
local espEnabled = false
local hitboxEnabled, hitboxVal = false, 5
local flyUpState, flyDownState = false, false

-- Xóa GUI cũ nếu chạy lại script
for _, gui in pairs(CoreGui:GetChildren()) do
    if gui.Name == "Tứ chó điên miền tây" then gui:Destroy() end
end

-- TẠO GUI TỔNG
local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "tứ xe bò"
ScreenGui.ResetOnSpawn = false

-- THIẾT LẬP HOẠT ẢNH (TWEEN INFO)
local fastTween = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local smoothTween = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

-- VÒNG TRÒN FOV
local FOVCircleFrame = Instance.new("Frame", ScreenGui)
FOVCircleFrame.Name = "FOVCircle"
FOVCircleFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircleFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
FOVCircleFrame.BackgroundTransparency = 1
FOVCircleFrame.Visible = false

local FOVCorner = Instance.new("UICorner", FOVCircleFrame)
FOVCorner.CornerRadius = UDim.new(1, 0)

local FOVStroke = Instance.new("UIStroke", FOVCircleFrame)
FOVStroke.Color = Color3.fromRGB(0, 255, 255) -- Màu viền FOV Cyan siêu đẹp
FOVStroke.Thickness = 1.5
FOVStroke.Transparency = 0.2

-- MAIN FRAME (Giao diện chính)
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 0, 0, 0) -- Bắt đầu với size 0 để làm hoạt ảnh mở lên
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20) -- Màu nền tối hiện đại
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true -- Để lúc thu nhỏ không bị tràn chữ
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

-- Viền phát sáng cho MainFrame
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(0, 170, 255)
MainStroke.Thickness = 2
MainStroke.Transparency = 0.1

-- TIÊU ĐỀ
local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "  ✨ TỨ XE BÒ - PREMIUM ✨"
Title.TextColor3 = Color3.fromRGB(0, 200, 255)
Title.TextSize = 15
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left

-- NÚT THU NHỎ (Hình Tròn Icon)
local MiniIcon = Instance.new("TextButton", ScreenGui)
MiniIcon.Size = UDim2.new(0, 0, 0, 0) -- Bắt đầu với size 0
MiniIcon.AnchorPoint = Vector2.new(0.5, 0.5)
MiniIcon.Position = UDim2.new(0.1, 0, 0.1, 0)
MiniIcon.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
MiniIcon.Text = "BBLLV"
MiniIcon.TextColor3 = Color3.fromRGB(0, 200, 255)
MiniIcon.Font = Enum.Font.GothamBold
MiniIcon.Visible = false
MiniIcon.Draggable = true
MiniIcon.ClipsDescendants = true
Instance.new("UICorner", MiniIcon).CornerRadius = UDim.new(1, 0)
local MiniStroke = Instance.new("UIStroke", MiniIcon)
MiniStroke.Color = Color3.fromRGB(0, 170, 255)
MiniStroke.Thickness = 2

-- KHUNG ĐIỀU KHIỂN FLY
local FlyControlFrame = Instance.new("Frame", ScreenGui)
FlyControlFrame.Size = UDim2.new(0, 120, 0, 60)
FlyControlFrame.Position = UDim2.new(0.8, -60, 0.6, 0)
FlyControlFrame.BackgroundTransparency = 1
FlyControlFrame.Visible = false

local function styleFlyBtn(btn, text, color)
    btn.Size = UDim2.new(0, 55, 1, 0)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
end

local UpBtn = Instance.new("TextButton", FlyControlFrame)
styleFlyBtn(UpBtn, "UP", Color3.fromRGB(0, 170, 100))
local DownBtn = Instance.new("TextButton", FlyControlFrame)
styleFlyBtn(DownBtn, "DOWN", Color3.fromRGB(200, 50, 50))
DownBtn.Position = UDim2.new(0, 65, 0, 0)

UpBtn.MouseButton1Down:Connect(function() flyUpState = true end)
UpBtn.MouseButton1Up:Connect(function() flyUpState = false end)
DownBtn.MouseButton1Down:Connect(function() flyDownState = true end)
DownBtn.MouseButton1Up:Connect(function() flyDownState = false end)

-- NÚT MINIMIZE (-)
local MinBtn = Instance.new("TextButton", MainFrame)
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -35, 0, 5)
MinBtn.Text = "—"
MinBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
MinBtn.TextColor3 = Color3.new(1,1,1)
MinBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

-- HOẠT ẢNH THU NHỎ / MỞ RỘNG
MinBtn.MouseButton1Click:Connect(function()
    TweenService:Create(MainFrame, smoothTween, {Size = UDim2.new(0, 0, 0, 0)}):Play()
    task.wait(0.3)
    MainFrame.Visible = false
    MiniIcon.Visible = true
    TweenService:Create(MiniIcon, smoothTween, {Size = UDim2.new(0, 60, 0, 60)}):Play()
end)

MiniIcon.MouseButton1Click:Connect(function()
    TweenService:Create(MiniIcon, smoothTween, {Size = UDim2.new(0, 0, 0, 0)}):Play()
    task.wait(0.3)
    MiniIcon.Visible = false
    MainFrame.Visible = true
    TweenService:Create(MainFrame, smoothTween, {Size = UDim2.new(0, 320, 0, 420)}):Play()
end)

-- SCROLLING FRAME
local Scroll = Instance.new("ScrollingFrame", MainFrame)
Scroll.Size = UDim2.new(1, -16, 1, -50)
Scroll.Position = UDim2.new(0, 8, 0, 42)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 4
Scroll.CanvasSize = UDim2.new(0, 0, 0, 950)
local UIList = Instance.new("UIListLayout", Scroll)
UIList.Padding = UDim.new(0, 8)

-- HÀM TẠO CHỨC NĂNG VỚI HOẠT ẢNH (ANIMATION)
local function createFeatureInput(name, defaultNum, callbackToggle, callbackInput)
    local container = Instance.new("Frame", Scroll)
    container.Size = UDim2.new(1, -8, 0, 42)
    container.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 8)

    local btn = Instance.new("TextButton", container)
    btn.Size = UDim2.new(0.65, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = "   " .. name
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamSemibold
    btn.TextXAlignment = Enum.TextXAlignment.Left

    local box = Instance.new("TextBox", container)
    box.Size = UDim2.new(0.28, 0, 0.7, 0)
    box.Position = UDim2.new(0.68, 0, 0.15, 0)
    box.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    box.Text = tostring(defaultNum)
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.TextSize = 13
    box.Font = Enum.Font.Gotham
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
    local boxStroke = Instance.new("UIStroke", box)
    boxStroke.Color = Color3.fromRGB(80, 80, 100)
    boxStroke.Thickness = 1

    local active = false
    btn.MouseButton1Click:Connect(function()
        active = not active
        -- Hoạt ảnh đổi màu mượt mà
        local targetColor = active and Color3.fromRGB(40, 120, 255) or Color3.fromRGB(30, 30, 40)
        local targetTextColor = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
        
        TweenService:Create(container, fastTween, {BackgroundColor3 = targetColor}):Play()
        TweenService:Create(btn, fastTween, {TextColor3 = targetTextColor}):Play()
        callbackToggle(active)
    end)

    box.FocusLost:Connect(function()
        local num = tonumber(box.Text)
        if num then callbackInput(num) end
    end)
end

local function createToggle(name, callback)
    local btn = Instance.new("TextButton", Scroll)
    btn.Size = UDim2.new(1, -8, 0, 42)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    btn.Text = "   " .. name
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamSemibold
    btn.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local active = false
    btn.MouseButton1Click:Connect(function()
        active = not active
        -- Hoạt ảnh đổi màu mượt mà
        local targetColor = active and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(30, 30, 40)
        local targetTextColor = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)

        TweenService:Create(btn, fastTween, {BackgroundColor3 = targetColor}):Play()
        TweenService:Create(btn, fastTween, {TextColor3 = targetTextColor}):Play()
        callback(active)
    end)
end

--================ LOGIC CHỨC NĂNG (GIỮ NGUYÊN HOÀN TOÀN) ================--

createFeatureInput("Chạy Nhanh (Speed)", 50, function(state)
    speedEnabled = state
    if not state and humanoid then humanoid.WalkSpeed = 16 end
end, function(val) speedVal = val end)

createFeatureInput("Nhảy Cao (Jump)", 100, function(state)
    jumpEnabled = state
    if not state and humanoid then 
        humanoid.JumpPower = 50 
        humanoid.UseJumpPower = true
    end
end, function(val) jumpVal = val end)

createFeatureInput("Bay (Fly)", 50, function(state)
    flyEnabled = state
    FlyControlFrame.Visible = state
    if rootPart then
        local bv = rootPart:FindFirstChild("MobileFlyBV")
        local bg = rootPart:FindFirstChild("MobileFlyBG")
        if state then
            bv = Instance.new("BodyVelocity", rootPart)
            bv.Name = "MobileFlyBV"
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.new(0, 0, 0)
            
            bg = Instance.new("BodyGyro", rootPart)
            bg.Name = "MobileFlyBG"
            bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bg.CFrame = rootPart.CFrame
        else
            if bv then bv:Destroy() end
            if bg then bg:Destroy() end
            flyUpState, flyDownState = false, false
        end
    end
end, function(val) flyVal = val end)

createFeatureInput("Trọng Lực (Gravity)", 196.2, function(state)
    gravityEnabled = state
    if not state then workspace.Gravity = 196.2 end
end, function(val) gravityVal = val end)

createFeatureInput("Mở Rộng Hitbox", 5, function(state)
    hitboxEnabled = state
end, function(val) hitboxVal = val end)

createFeatureInput("Aimbot (FOV)", 150, function(state)
    aimbotEnabled = state
end, function(val)
    aimbotFOV = val
end)

createFeatureInput("Nhìn Sáng (FullBright)", 2, function(state)
    fullBrightEnabled = state
    local lighting = game:GetService("Lighting")
    if not state then
        lighting.Brightness = 1
        lighting.GlobalShadows = true
    end
end, function(val)
    fullBrightVal = val
end)

createToggle("Nhảy Vô Hạn (Infinite Jump)", function(state)
    infiniteJumpEnabled = state
end)

createToggle("Định Vị ESP ([Tên] Máu & Viền)", function(state)
    espEnabled = state
end)

createToggle("Lấy Tool Click Teleport", function(state)
    if state then
        local tool = Instance.new("Tool", player.Backpack)
        tool.Name = "Click Teleport"
        tool.RequiresHandle = false
        tool.Activated:Connect(function()
            local mouse = player:GetMouse()
            if mouse.Hit then rootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0)) end
        end)
    else
        for _, t in pairs(player.Backpack:GetChildren()) do
            if t.Name == "Click Teleport" then t:Destroy() end
        end
    end
end)

createToggle("Anti Fling (Xuyên người khác)", function(state)
    antiFlingEnabled = state
end)

createToggle("Noclip (Xuyên tường)", function(state)
    noclipEnabled = state
end)

-- Xử lý Nhảy vô hạn
UserInputService.JumpRequest:Connect(function()
    if infiniteJumpEnabled and humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Hàm tìm người chơi cho Aimbot
local function getClosestPlayerInFOV(maxFov)
    local target = nil
    local shortestDist = maxFov
    local cam = workspace.CurrentCamera
    local mousePos = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            local head = p.Character.Head
            local screenPoint, onScreen = cam:WorldToScreenPoint(head.Position)
            if onScreen then
                local dist = (Vector2.new(screenPoint.X, screenPoint.Y) - mousePos).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    target = head
                end
            end
        end
    end
    return target
end

-- Vòng lặp cập nhật chính
RunService.RenderStepped:Connect(function()
    if speedEnabled and humanoid then humanoid.WalkSpeed = speedVal end
    if jumpEnabled and humanoid then humanoid.UseJumpPower = true humanoid.JumpPower = jumpVal end
    if gravityEnabled then workspace.Gravity = gravityVal end
    
    if noclipEnabled and character then
        for _, p in pairs(character:GetChildren()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    
    if antiFlingEnabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                for _, part in pairs(p.Character:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end
    end
    
    if fullBrightEnabled then
        local lighting = game:GetService("Lighting")
        lighting.Brightness = fullBrightVal
        lighting.ClockTime = 14
        lighting.GlobalShadows = false
    end
    
    FOVCircleFrame.Visible = aimbotEnabled
    FOVCircleFrame.Size = UDim2.new(0, aimbotFOV * 2, 0, aimbotFOV * 2)
    
    if aimbotEnabled then
        local targetHead = getClosestPlayerInFOV(aimbotFOV)
        if targetHead then
            local cam = workspace.CurrentCamera
            local targetCFrame = CFrame.new(cam.CFrame.Position, targetHead.Position)
            cam.CFrame = cam.CFrame:Lerp(targetCFrame, 0.85)
        end
    end
    
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = p.Character.HumanoidRootPart
            if hitboxEnabled then
                hrp.Size = Vector3.new(hitboxVal, hitboxVal, hitboxVal)
                hrp.Transparency = 0.7
                hrp.CanCollide = false
            else
                hrp.Size = Vector3.new(2, 2, 1)
                hrp.Transparency = 1
            end
        end
    end
    
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player then
            if espEnabled and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") then
                local char = p.Character
                local root = char.HumanoidRootPart
                local hum = char.Humanoid
                
                local gui = char:FindFirstChild("DeltaESP")
                if not gui then
                    gui = Instance.new("BillboardGui", char)
                    gui.Name = "DeltaESP"
                    gui.Size = UDim2.new(0, 200, 0, 50)
                    gui.StudsOffset = Vector3.new(0, 3, 0)
                    gui.AlwaysOnTop = true
                    
                    local textLabel = Instance.new("TextLabel", gui)
                    textLabel.Name = "Text"
                    textLabel.Size = UDim2.new(1, 0, 1, 0)
                    textLabel.BackgroundTransparency = 1
                    textLabel.TextColor3 = Color3.fromRGB(0, 255, 255)
                    textLabel.TextStrokeTransparency = 0
                    textLabel.TextSize = 14
                    textLabel.Font = Enum.Font.GothamBold
                end
                
                local textLabel = gui:FindFirstChild("Text")
                if textLabel and rootPart then
                    local dist = math.floor((rootPart.Position - root.Position).Magnitude)
                    textLabel.Text = string.format("[%s] Máu: %d (%dm)", p.Name, math.floor(hum.Health), dist)
                end
                
                local hl = char:FindFirstChild("DeltaHighlight")
                if not hl then
                    hl = Instance.new("Highlight", char)
                    hl.Name = "DeltaHighlight"
                    hl.Adornee = char
                    hl.FillTransparency = 1
                    hl.OutlineColor = Color3.fromRGB(0, 255, 255)
                    hl.OutlineTransparency = 0
                end
            else
                if p.Character and p.Character:FindFirstChild("DeltaESP") then p.Character.DeltaESP:Destroy() end
                if p.Character and p.Character:FindFirstChild("DeltaHighlight") then p.Character.DeltaHighlight:Destroy() end
            end
        end
    end
    
    if flyEnabled and rootPart then
        local cam = workspace.CurrentCamera
        local bv = rootPart:FindFirstChild("MobileFlyBV")
        local bg = rootPart:FindFirstChild("MobileFlyBG")
        
        if bv and bg then
            bg.CFrame = cam.CFrame
            local moveDir = humanoid.MoveDirection * flyVal
            local ySpeed = 0
            if flyUpState then ySpeed = flyVal elseif flyDownState then ySpeed = -flyVal end
            bv.Velocity = Vector3.new(moveDir.X, ySpeed, moveDir.Z)
        end
    end
end)

-- PHÁT HOẠT ẢNH MỞ MENU LẦN ĐẦU KHI CHẠY SCRIPT
TweenService:Create(MainFrame, smoothTween, {Size = UDim2.new(0, 320, 0, 420)}):Play()
