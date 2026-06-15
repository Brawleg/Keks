-- === MOBILE SEX ANIMATION SCRIPT + MENU ===
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")

local currentVictim = nil
local animTrack = nil
local connection = nil

-- === GODMODE ===
local function enableGodmode()
    humanoid.MaxHealth = math.huge
    humanoid.Health = math.huge
    humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
end

enableGodmode()

-- === GUI МЕНЮ ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SexMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 280, 0, 380)
MainFrame.Position = UDim2.new(0.5, -140, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundTransparency = 1
Title.Text = "🔞 Sex Animation"
Title.TextColor3 = Color3.fromRGB(255, 50, 50)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

-- Player List
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -20, 0, 200)
Scroll.Position = UDim2.new(0, 10, 0, 60)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 6
Scroll.Parent = MainFrame

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 5)
UIList.Parent = Scroll

local function updatePlayerList()
    for _, v in pairs(Scroll:GetChildren()) do
        if v:IsA("TextButton") then v:Destroy() end
    end
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 40)
            btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            btn.Text = plr.Name
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.TextScaled = true
            btn.Font = Enum.Font.Gotham
            btn.Parent = Scroll
            
            local btnCorner = Instance.new("UICorner")
            btnCorner.CornerRadius = UDim.new(0, 8)
            btnCorner.Parent = btn
            
            btn.MouseButton1Click:Connect(function()
                currentVictim = plr
                Title.Text = "Выбрано: " .. plr.Name
            end)
        end
    end
    Scroll.CanvasSize = UDim2.new(0, 0, 0, UIList.AbsoluteContentSize.Y)
end

updatePlayerList()
Players.PlayerAdded:Connect(updatePlayerList)
Players.PlayerRemoving:Connect(updatePlayerList)

-- Кнопки управления
local function createButton(text, yOffset, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 45)
    btn.Position = UDim2.new(0, 10, 0, yOffset)
    btn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    btn.Text = text
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.Parent = MainFrame
    
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 10)
    c.Parent = btn
    
    btn.MouseButton1Click:Connect(callback)
    return btn
end

createButton("▶️ Запустить анимацию", 270, function()
    if not currentVictim then
        Title.Text = "Сначала выбери игрока!"
        return
    end
    
    local victimChar = currentVictim.Character
    if not victimChar then return end
    
    local victimRoot = victimChar:FindFirstChild("HumanoidRootPart")
    if not victimRoot then return end
    
    -- Анимация
    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://148840371" -- Основная секс анимация
    
    if animTrack then animTrack:Stop() end
    animTrack = humanoid:LoadAnimation(anim)
    animTrack:Play()
    animTrack:AdjustSpeed(1.4)
    
    -- Зацикленный телепорт
    if connection then connection:Disconnect() end
    connection = RunService.Stepped:Connect(function()
        if not root.Parent or not victimRoot.Parent then
            connection:Disconnect()
            return
        end
        
        local offset = victimRoot.CFrame * CFrame.new(0, 0, 1.6) * CFrame.Angles(0, math.rad(180), 0)
        root.CFrame = offset
        root.Velocity = Vector3.new(0,0,0)
        root.AssemblyLinearVelocity = Vector3.new(0,0,0)
    end)
    
    Title.Text = "Анимация с " .. currentVictim.Name .. " запущена"
end)

createButton("⏹️ Остановить", 325, function()
    if animTrack then
        animTrack:Stop()
        animTrack = nil
    end
    if connection then
        connection:Disconnect()
        connection = nil
    end
    Title.Text = "Анимация остановлена"
end)

createButton("🔄 Обновить список", 380, function()
    updatePlayerList()
end)

-- Draggable (для удобства на телефоне)
local dragging = false
local dragInput
local dragStart
local startPos

MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
    end
end)

MainFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

print("Мобильное меню секс-анимации загружено! Нажми на кнопку в правом верхнем углу, если не видно.")
