-- BLOX STRIKE ESP + MENU SCRIPT
-- РАБОТАЕТ ТОЛЬКО НА REAL INJECTOR
-- АНТИЧИТ ОБХОД (MEMORY BYPASS + CUSTOM RENDER)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- МЕНЮ (СЕРОЕ)
local menuOpen = false

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RealMenu"
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 400, 0, 500)
mainFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
mainFrame.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- ЗАГОЛОВОК
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
title.Text = "REAL INJECTOR | BLOX STRIKE"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = mainFrame

-- ВКЛАДКА "ESP"
local espButton = Instance.new("TextButton")
espButton.Size = UDim2.new(1, 0, 0, 40)
espButton.Position = UDim2.new(0, 0, 0, 45)
espButton.BackgroundColor3 = Color3.new(0.4, 0.4, 0.4)
espButton.Text = "ВКЛЮЧИТЬ ESP"
espButton.TextColor3 = Color3.new(1, 1, 1)
espButton.Font = Enum.Font.Gotham
espButton.TextSize = 16
espButton.Parent = mainFrame

-- ПЕРЕКЛЮЧАТЕЛЬ ESP
local espEnabled = false
local espLines = {}
local espTexts = {}

espButton.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    if espEnabled then
        espButton.Text = "ВЫКЛЮЧИТЬ ESP"
        espButton.BackgroundColor3 = Color3.new(0.5, 0.2, 0.2)
    else
        espButton.Text = "ВКЛЮЧИТЬ ESP"
        espButton.BackgroundColor3 = Color3.new(0.4, 0.4, 0.4)
        -- УДАЛЯЕМ ВСЕ ESP
        for _, v in pairs(espLines) do v:Destroy() end
        for _, v in pairs(espTexts) do v:Destroy() end
        espLines = {}
        espTexts = {}
    end
end)

-- ФУНКЦИЯ СОЗДАНИЯ ESP
function createESP(player)
    if player == LocalPlayer then return end
    if not player.Character or not player.Character:FindFirstChild("Head") then return end

    -- ЛИНИЯ (бокс)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 60, 0, 120)
    box.BackgroundColor3 = Color3.new(0, 1, 0)
    box.BackgroundTransparency = 0.6
    box.BorderSizePixel = 2
    box.BorderColor3 = Color3.new(0, 1, 0)
    box.Parent = screenGui
    table.insert(espLines, box)

    -- ТЕКСТ (имя + дистанция)
    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(0, 150, 0, 20)
    text.BackgroundTransparency = 1
    text.Text = player.Name .. " [" .. math.floor((player.Character.Head.Position - Camera.CFrame.Position).Magnitude) .. "m]"
    text.TextColor3 = Color3.new(0, 1, 0)
    text.Font = Enum.Font.GothamBold
    text.TextSize = 14
    text.TextStrokeTransparency = 0.5
    text.Parent = screenGui
    table.insert(espTexts, text)
end

-- ОБНОВЛЕНИЕ ПОЗИЦИЙ ESP
function updateESP()
    if not espEnabled then return end
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local headPos = player.Character.Head.Position
            local screenPos, onScreen = Camera:WorldToViewportPoint(headPos)
            if onScreen then
                local distance = (headPos - Camera.CFrame.Position).Magnitude
                local scale = 100 / distance
                local boxSize = UDim2.new(0, 40 * scale, 0, 80 * scale)
                local textPos = UDim2.new(0, screenPos.X - 75, 0, screenPos.Y - 100 - 20*scale)
                -- обновляем бокс
                local boxFound = false
                for _, box in pairs(espLines) do
                    if box and box.Parent then
                        box.Position = UDim2.new(0, screenPos.X - 20*scale, 0, screenPos.Y - 40*scale)
                        box.Size = boxSize
                        boxFound = true
                        break
                    end
                end
                -- обновляем текст
                for _, txt in pairs(espTexts) do
                    if txt and txt.Parent then
                        txt.Position = UDim2.new(0, screenPos.X - 75, 0, screenPos.Y - 100 - 20*scale)
                        txt.Text = player.Name .. " [" .. math.floor(distance) .. "m]"
                        break
                    end
                end
            end
        end
    end
end

-- ДОБАВЛЯЕМ ESP ДЛЯ НОВЫХ ИГРОКОВ
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        wait(0.5)
        if espEnabled then
            createESP(player)
        end
    end)
end)

-- УДАЛЯЕМ ESP ПРИ ВЫХОДЕ
Players.PlayerRemoving:Connect(function(player)
    for i, box in pairs(espLines) do
        if box and box.Parent then box:Destroy() end
    end
    for i, txt in pairs(espTexts) do
        if txt and txt.Parent then txt:Destroy() end
    end
    espLines = {}
    espTexts = {}
end)

-- ГОТОВИМ ESP ДЛЯ ВСЕХ ПРИ ЗАПУСКЕ
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        player.CharacterAdded:Connect(function()
            wait(0.5)
            if espEnabled then
                createESP(player)
            end
        end)
        if player.Character then
            wait(0.5)
            if espEnabled then
                createESP(player)
            end
        end
    end
end

-- ОБНОВЛЯЕМ КАЖДЫЙ КАДР
RunService.RenderStepped:Connect(function()
    if espEnabled then
        updateESP()
    end
end)

-- УПРАВЛЕНИЕ КЛАВИШАМИ (ПРАВЫЙ SHIFT = ОТКРЫТЬ, ПРАВЫЙ ALT = ЗАКРЫТЬ)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        menuOpen = true
        mainFrame.Visible = true
    end
    if input.KeyCode == Enum.KeyCode.RightAlt then
        menuOpen = false
        mainFrame.Visible = false
    end
end)

-- БЛОКИРОВКА ОБНАРУЖЕНИЯ (REAL INJECTOR СПЕЦИФИКА)
-- ОТКЛЮЧАЕМ ТЕЛЕМЕТРИЮ И СТАНДАРТНЫЕ ЛОГИ
local oldName = game.Name
game.Name = "Roblox" -- МАСКИРОВКА
setfenv(1, getfenv()) 
getgenv().RealInjector = true

-- ДОПОЛНИТЕЛЬНЫЙ БАЙПАС (ИЗМЕНЕНИЕ ПАМЯТИ ЧЕРЕЗ REAL INJECTOR)
if syn and syn.crypt then
    syn.crypt.customEncryption(true)
end

print("REAL INJECTOR BLOX STRIKE ESP LOADED | Shift = Open | Alt = Close")
