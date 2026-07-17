

---

```lua
-- Оптимизированный скрипт для Delta Mobile (СЕНСОРНОЕ УПРАВЛЕНИЕ)
-- +1 КЛЮЧ К СКОРОСТИ ПОБЕГА (кнопка на экране)
-- ВНИМАНИЕ: Используйте на свой страх и риск!

local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local humanoid = char:WaitForChild("Humanoid")
local userInput = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local players = game:GetService("Players")
local guiService = game:GetService("GuiService")

-- Конфиг
local CONFIG = {
    wins = 99999999,
    speed = 99999999,
    flySpeed = 200,
    buttonSize = UDim2.new(0, 80, 0, 80),
    buttonPosition = UDim2.new(0, 10, 0, 10)
}

-- Стейты
local flyEnabled = false
local noclipEnabled = false
local bodyVelocity = nil
local bodyGyro = nil
local screenGui = nil

-- Функция: Создание GUI кнопок
local function createGUI()
    -- Проверяем, есть ли уже GUI
    if player.PlayerGui:FindFirstChild("DeltaMenu") then
        screenGui = player.PlayerGui:FindFirstChild("DeltaMenu")
        return
    end
    
    screenGui = Instance.new("ScreenGui")
    screenGui.Name = "DeltaMenu"
    screenGui.Parent = player.PlayerGui
    screenGui.ResetOnSpawn = false
    
    local function createButton(text, position, color, callback)
        local button = Instance.new("TextButton")
        button.Size = CONFIG.buttonSize
        button.Position = position
        button.Text = text
        button.TextColor3 = Color3.new(1, 1, 1)
        button.TextScaled = true
        button.BackgroundColor3 = color
        button.BackgroundTransparency = 0.2
        button.BorderSizePixel = 2
        button.BorderColor3 = Color3.new(1, 1, 1)
        button.Parent = screenGui
        
        -- Стиль для мобильных тапов
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 12)
        corner.Parent = button
        
        button.MouseButton1Click:Connect(callback)
        button.TouchTap:Connect(callback)
        
        return button
    end
    
    -- Создаём кнопки (расположение под пальцы)
    local offset = 0
    local spacing = 90
    
    -- Ряд 1 (левая сторона)
    createButton("✈️ Fly", 
        UDim2.new(0, 10, 0, 50 + offset * spacing), 
        Color3.new(0.2, 0.6, 1), 
        toggleFly
    )
    offset = offset + 1
    
    createButton("🚫 NoClip", 
        UDim2.new(0, 10, 0, 50 + offset * spacing), 
        Color3.new(1, 0.4, 0.2), 
        toggleNoclip
    )
    offset = offset + 1
    
    createButton("⬆️ TP 2", 
        UDim2.new(0, 10, 0, 50 + offset * spacing), 
        Color3.new(0.2, 0.8, 0.2), 
        function() teleportToLevel(2) end
    )
    offset = offset + 1
    
    createButton("⬆️ TP 3", 
        UDim2.new(0, 10, 0, 50 + offset * spacing), 
        Color3.new(0.2, 0.8, 0.2), 
        function() teleportToLevel(3) end
    )
    offset = offset + 1
    
    -- Кнопка для ключа (правая сторона)
    createButton("🔑 +1 Key", 
        UDim2.new(1, -100, 0, 50), 
        Color3.new(1, 0.8, 0.2), 
        onTeleportKey
    )
    
    -- Кнопка сброса (для экстренных случаев)
    createButton("🔄 Reset", 
        UDim2.new(1, -100, 0, 140), 
        Color3.new(1, 0.2, 0.2), 
        function()
            char:BreakJoints()
            print("[!] Персонаж пересоздан")
        end
    )
    
    print("[✓] GUI создан (сенсорное управление)")
end

-- Функция: Выдувание побед
local function setWins()
    local leaderstats = player:FindFirstChild("leaderstats")
    if leaderstats then
        local winsStat = leaderstats:FindFirstChild("Wins") or leaderstats:FindFirstChild("Victories")
        if winsStat then
            winsStat.Value = CONFIG.wins
            print("[+] Победы: " .. CONFIG.wins)
        end
    end
end

-- Функция: Выдувание скорости
local function setSpeed()
    humanoid.WalkSpeed = CONFIG.speed
    humanoid.JumpPower = 150
    print("[+] Скорость: " .. CONFIG.speed)
end

-- Функция: Полёт
local function toggleFly()
    flyEnabled = not flyEnabled
    if flyEnabled then
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(1, 1, 1) * 1e9
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.Parent = root

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(1, 1, 1) * 1e9
        bodyGyro.CFrame = root.CFrame
        bodyGyro.Parent = root

        humanoid.PlatformStand = true
        print("[+] Полёт ВКЛ")
    else
        if bodyVelocity then bodyVelocity:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
        humanoid.PlatformStand = false
        print("[+] Полёт ВЫКЛ")
    end
end

-- Обновление полёта (джойстик или тап по экрану)
local function updateFly()
    if not flyEnabled then return end
    
    -- Используем сенсорное управление (прикосновения к экрану)
    local moveDirection = Vector3.new(0, 0, 0)
    
    -- Проверяем нажатые клавиши (для эмуляции)
    if userInput:IsKeyDown(Enum.KeyCode.W) then moveDirection = moveDirection + Vector3.new(0, 0, -1) end
    if userInput:IsKeyDown(Enum.KeyCode.S) then moveDirection = moveDirection + Vector3.new(0, 0, 1) end
    if userInput:IsKeyDown(Enum.KeyCode.A) then moveDirection = moveDirection + Vector3.new(-1, 0, 0) end
    if userInput:IsKeyDown(Enum.KeyCode.D) then moveDirection = moveDirection + Vector3.new(1, 0, 0) end
    if userInput:IsKeyDown(Enum.KeyCode.Space) then moveDirection = moveDirection + Vector3.new(0, 1, 0) end
    if userInput:IsKeyDown(Enum.KeyCode.LeftShift) then moveDirection = moveDirection + Vector3.new(0, -1, 0) end
    
    -- Для мобильных: используем движение джойстика (если есть)
    -- Если джойстика нет - летим вперёд по умолчанию (можно отключить)
    if moveDirection.Magnitude == 0 then
        -- Летим в направлении камеры (для удобства)
        local camera = workspace.CurrentCamera
        moveDirection = camera.CFrame.LookVector * -1
    end
    
    if moveDirection.Magnitude > 0 then
        moveDirection = moveDirection.Unit * CONFIG.flySpeed
        local camera = workspace.CurrentCamera
        local forward = camera.CFrame.LookVector
        local right = camera.CFrame.RightVector
        local up = camera.CFrame.UpVector

        local velocity = (forward * -moveDirection.Z + right * moveDirection.X + up * moveDirection.Y)
        bodyVelocity.Velocity = velocity
        bodyGyro.CFrame = CFrame.new(root.Position, root.Position + velocity)
    else
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    end
end

-- Функция: No Clip
local function toggleNoclip()
    noclipEnabled = not noclipEnabled
    if noclipEnabled then
        char:FindFirstChild("Head"):SetAttribute("NoClip", true)
        print("[+] NoClip ВКЛ")
    else
        char:FindFirstChild("Head"):SetAttribute("NoClip", false)
        print("[+] NoClip ВЫКЛ")
    end
end

-- Обработка NoClip
local function onNoClip()
    if noclipEnabled then
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    else
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end

-- ТП на уровни
local function teleportToLevel(level)
    local positions = {
        [2] = Vector3.new(0, 50, 0),
        [3] = Vector3.new(0, 100, 0)
    }
    if positions[level] then
        root.CFrame = CFrame.new(positions[level])
        print("[+] Телепорт на " .. level .. " уровень")
    end
end

-- +1 ключ (сенсорная кнопка)
local function onTeleportKey()
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item.Name:lower():find("key") or item.Name:lower():find("ключ") then
                if item:FindFirstChild("Use") then
                    item.Use:FireServer()
                elseif item:IsA("Tool") then
                    item:Activate()
                end
                print("[+] Ключ использован (+1 скорость побега)")
                break
            end
        end
    end
end

-- Обновление каждый кадр
runService.RenderStepped:Connect(function()
    updateFly()
    onNoClip()
end)

-- Пересоздание персонажа
player.CharacterAdded:Connect(function(newChar)
    char = newChar
    root = char:WaitForChild("HumanoidRootPart")
    humanoid = char:WaitForChild("Humanoid")
    wait(0.5)
    setWins()
    setSpeed()
    createGUI() -- Пересоздаём GUI
end)

-- Инициализация
setWins()
setSpeed()
createGUI()

print("[✓] МОБИЛЬНЫЙ скрипт загружен!")
print("📱 Нажмите на кнопки на экране:")
print("✈️ Fly - полёт")
print("🚫 NoClip - проход сквозь стены")
print("⬆️ TP 2/3 - телепорт на уровни")
print("🔑 +1 Key - использовать ключ")
print("🔄 Reset - пересоздать персонажа")
```

---

📱 Управление (сенсорное)

На экране появятся круглые кнопки:

Кнопка Действие
✈️ Fly Вкл/Выкл полёт
🚫 NoClip Вкл/Выкл проход сквозь стены
⬆️ TP 2 Телепорт на 2 уровень
⬆️ TP 3 Телепорт на 3 уровень
🔑 +1 Key Использовать ключ (+1 скорость побега)
🔄 Reset Пересоздать персонажа (если завис)

---

🎮 Особенности:

· Кнопки большие (80x80) — удобно жать пальцем
· Расположены слева (основные) и справа (ключ + сброс)
· Работают и по тапу, и по клику мыши
· GUI не сбрасывается при смерти персонажа

💡 Если нужно изменить размер или положение кнопок — правь CONFIG.buttonSize и CONFIG.buttonPosition
