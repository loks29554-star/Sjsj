-- VorMonster v2.0 :: Delta Ready :: С кнопкой меню
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")

-- Глобальные переменные
local menuVisible = false
local isMonster = false
local fogActive = false
local mainGui = nil
local menuFrame = nil

-- Функция превращения в монстра
local function becomeMonster()
    if isMonster then return end
    isMonster = true
    for _, part in ipairs(Character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Color = Color3.new(0,0,0)
            part.Material = Enum.Material.Neon
            part.Transparency = 0
        end
    end
    for _, part in ipairs(Character:GetDescendants()) do
        if part:IsA("BasePart") then
            local size = part.Size
            part.Size = size * 1.8
        end
    end
    Humanoid.WalkSpeed = 60
    Humanoid.JumpPower = 120
    local aura = Instance.new("Part")
    aura.Name = "MonsterAura"
    aura.Size = Vector3.new(12,12,12)
    aura.BrickColor = BrickColor.new("Black")
    aura.Material = Enum.Material.Neon
    aura.Transparency = 0.5
    aura.Anchored = true
    aura.CanCollide = false
    local weld = Instance.new("Weld")
    weld.Part0 = Character.HumanoidRootPart
    weld.Part1 = aura
    weld.C0 = CFrame.new(0,0,0)
    weld.Parent = aura
    aura.Parent = Character
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local otherChar = player.Character
            if otherChar and otherChar:FindFirstChild("Humanoid") then
                local touchPart = Instance.new("Part")
                touchPart.Name = "KillTouch"
                touchPart.Size = Vector3.new(6,6,6)
                touchPart.BrickColor = BrickColor.new("Black")
                touchPart.Material = Enum.Material.Neon
                touchPart.Transparency = 0.7
                touchPart.Anchored = false
                touchPart.CanCollide = false
                local touchWeld = Instance.new("Weld")
                touchWeld.Part0 = Character.HumanoidRootPart
                touchWeld.Part1 = touchPart
                touchWeld.C0 = CFrame.new(0,0,0)
                touchWeld.Parent = touchPart
                touchPart.Parent = Character
                touchPart.Touched:Connect(function(hit)
                    if hit.Parent and hit.Parent:FindFirstChild("Humanoid") and hit.Parent ~= Character then
                        hit.Parent.Humanoid.Health = 0
                    end
                end)
            end
        end
    end
end

local function revertMonster()
    isMonster = false
    for _, part in ipairs(Character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Color = Color3.new(1,1,1)
            part.Material = Enum.Material.Plastic
            part.Transparency = 0
        end
    end
    for _, part in ipairs(Character:GetDescendants()) do
        if part:IsA("BasePart") and part.Size.Magnitude > 5 then
            part.Size = part.Size / 1.8
        end
    end
    Humanoid.WalkSpeed = 16
    Humanoid.JumpPower = 50
    local aura = Character:FindFirstChild("MonsterAura")
    if aura then aura:Destroy() end
    local killParts = Character:GetChildren()
    for _, v in ipairs(killParts) do
        if v.Name == "KillTouch" then v:Destroy() end
    end
end

local function toggleFog()
    fogActive = not fogActive
    if fogActive then
        Lighting.FogEnd = 20
        Lighting.FogStart = 0
        Lighting.FogColor = Color3.new(0,0,0)
        Lighting.Brightness = 0.1
        Lighting.Ambient = Color3.new(0.1,0.1,0.1)
    else
        Lighting.FogEnd = 1000
        Lighting.FogStart = 0
        Lighting.FogColor = Color3.new(0.5,0.5,0.5)
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.new(0.5,0.5,0.5)
    end
end

-- СОЗДАНИЕ МЕНЮ С КНОПКОЙ
local function createMenu()
    -- Удаляем старое меню если есть
    if mainGui then mainGui:Destroy() end
    
    mainGui = Instance.new("ScreenGui")
    mainGui.Name = "VorMainGUI"
    mainGui.Parent = LocalPlayer.PlayerGui
    mainGui.ResetOnSpawn = false

    -- ===== КНОПКА МЕНЮ (всегда висит в углу) =====
    local menuButton = Instance.new("ImageButton")
    menuButton.Size = UDim2.new(0, 60, 0, 60)
    menuButton.Position = UDim2.new(0.92, 0, 0.05, 0)
    menuButton.BackgroundColor3 = Color3.new(0.2, 0, 0)
    menuButton.BackgroundTransparency = 0.2
    menuButton.BorderSizePixel = 2
    menuButton.BorderColor3 = Color3.new(1, 0, 0)
    menuButton.Image = "rbxassetid://6023420472" -- иконка шестеренки
    menuButton.ImageColor3 = Color3.new(1, 1, 1)
    menuButton.Parent = mainGui
    
    -- Добавляем текст поверх кнопки
    local btnLabel = Instance.new("TextLabel")
    btnLabel.Size = UDim2.new(1, 0, 1, 0)
    btnLabel.BackgroundTransparency = 1
    btnLabel.Text = "V"
    btnLabel.TextColor3 = Color3.new(1, 0, 0)
    btnLabel.Font = Enum.Font.SourceSansBold
    btnLabel.TextScaled = true
    btnLabel.Parent = menuButton

    -- ===== ОСНОВНОЕ МЕНЮ (появляется по кнопке) =====
    menuFrame = Instance.new("Frame")
    menuFrame.Size = UDim2.new(0, 350, 0, 250)
    menuFrame.Position = UDim2.new(0.5, -175, 0.3, 0)
    menuFrame.BackgroundColor3 = Color3.new(0.05, 0.05, 0.05)
    menuFrame.BackgroundTransparency = 0.15
    menuFrame.BorderSizePixel = 3
    menuFrame.BorderColor3 = Color3.new(0.5, 0, 0)
    menuFrame.Visible = false
    menuFrame.Active = true
    menuFrame.Draggable = true
    menuFrame.Parent = mainGui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.Text = "VOR MONSTER"
    title.TextColor3 = Color3.new(1, 0, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.SourceSansBold
    title.TextScaled = true
    title.Parent = menuFrame

    local btnMonster = Instance.new("TextButton")
    btnMonster.Size = UDim2.new(0.8, 0, 0, 45)
    btnMonster.Position = UDim2.new(0.1, 0, 0.25, 0)
    btnMonster.Text = "СТАТЬ МОНСТРОМ [ВЫКЛ]"
    btnMonster.BackgroundColor3 = Color3.new(0.15, 0.15, 0.15)
    btnMonster.TextColor3 = Color3.new(1, 1, 1)
    btnMonster.BorderSizePixel = 1
    btnMonster.BorderColor3 = Color3.new(0.5, 0, 0)
    btnMonster.Font = Enum.Font.SourceSansBold
    btnMonster.TextScaled = true
    btnMonster.Parent = menuFrame
    btnMonster.MouseButton1Click:Connect(function()
        if not isMonster then
            becomeMonster()
            btnMonster.Text = "СТАТЬ МОНСТРОМ [ВКЛ]"
            btnMonster.BackgroundColor3 = Color3.new(0.3, 0, 0)
        else
            revertMonster()
            btnMonster.Text = "СТАТЬ МОНСТРОМ [ВЫКЛ]"
            btnMonster.BackgroundColor3 = Color3.new(0.15, 0.15, 0.15)
        end
    end)

    local btnFog = Instance.new("TextButton")
    btnFog.Size = UDim2.new(0.8, 0, 0, 45)
    btnFog.Position = UDim2.new(0.1, 0, 0.48, 0)
    btnFog.Text = "ТУМАН [ВЫКЛ]"
    btnFog.BackgroundColor3 = Color3.new(0.15, 0.15, 0.15)
    btnFog.TextColor3 = Color3.new(1, 1, 1)
    btnFog.BorderSizePixel = 1
    btnFog.BorderColor3 = Color3.new(0.5, 0, 0)
    btnFog.Font = Enum.Font.SourceSansBold
    btnFog.TextScaled = true
    btnFog.Parent = menuFrame
    btnFog.MouseButton1Click:Connect(function()
        toggleFog()
        btnFog.Text = fogActive and "ТУМАН [ВКЛ]" or "ТУМАН [ВЫКЛ]"
        btnFog.BackgroundColor3 = fogActive and Color3.new(0.3, 0, 0) or Color3.new(0.15, 0.15, 0.15)
    end)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0.15, 0, 0, 30)
    closeBtn.Position = UDim2.new(0.82, 0, 0.02, 0)
    closeBtn.Text = "X"
    closeBtn.BackgroundColor3 = Color3.new(0.5, 0, 0)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.BorderSizePixel = 0
    closeBtn.Font = Enum.Font.SourceSansBold
    closeBtn.TextScaled = true
    closeBtn.Parent = menuFrame
    closeBtn.MouseButton1Click:Connect(function()
        menuFrame.Visible = false
        menuVisible = false
    end)

    -- Открытие/закрытие меню по кнопке
    menuButton.MouseButton1Click:Connect(function()
        menuVisible = not menuVisible
        menuFrame.Visible = menuVisible
        -- Анимация появления
        if menuVisible then
            menuFrame.BackgroundTransparency = 0.3
            game:GetService("TweenService"):Create(menuFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.15}):Play()
        end
    end)

    return mainGui
end

-- Создаем меню сразу
createMenu()

-- F9 тоже открывает
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F9 then
        if mainGui then
            local frame = mainGui:FindFirstChild("Frame")
            if frame then
                menuVisible = not menuVisible
                frame.Visible = menuVisible
            end
        end
    end
end)

-- Сброс при респе
LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = Character:WaitForChild("Humanoid")
    isMonster = false
    fogActive = false
    Lighting.FogEnd = 1000
    Lighting.FogStart = 0
    Lighting.FogColor = Color3.new(0.5,0.5,0.5)
    Lighting.Brightness = 2
    Lighting.Ambient = Color3.new(0.5,0.5,0.5)
    -- Обновляем текст кнопок если меню открыто
    if mainGui then
        local frame = mainGui:FindFirstChild("Frame")
        if frame then
            local btnM = frame:FindFirstChild("TextButton")
            if btnM then btnM.Text = "СТАТЬ МОНСТРОМ [ВЫКЛ]" end
        end
    end
end)

print("[Vor] Скрипт с кнопкой меню загружен. Кнопка V в правом верхнем углу. F9 тоже работает.")
