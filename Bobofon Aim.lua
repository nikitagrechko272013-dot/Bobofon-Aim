-- Combined Aimbot & ESP (Fixed Notifications + Closest Player Target)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer

-- Настройки
local AimbotEnabled = false
local ESPEnabled = false
local FOV = 150
local ImageAsset = "rbxassetid://122276699206707"

-- Инициализация ScreenGui с высоким ZIndex
local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "BobofonUI"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Функция уведомлений
local function showNotification(titleText, subText, soundId)
    -- Небольшая задержка, чтобы UI успел прогрузиться
    task.wait(0.5) 
    
    local Snd = Instance.new("Sound", SoundService)
    Snd.SoundId = "rbxassetid://" .. soundId
    Snd:Play()
    task.delay(3, function() Snd:Destroy() end)

    local NotifFrame = Instance.new("Frame", ScreenGui)
    NotifFrame.Size = UDim2.new(0, 200, 0, 70)
    NotifFrame.Position = UDim2.new(1, 10, 1, -100)
    NotifFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    NotifFrame.BorderSizePixel = 0
    NotifFrame.ZIndex = 100 -- Высокий приоритет слоя
    Instance.new("UICorner", NotifFrame).CornerRadius = UDim.new(0, 10)

    local NotifTitle = Instance.new("TextLabel", NotifFrame)
    NotifTitle.Size = UDim2.new(1, 0, 0.5, 0); NotifTitle.Position = UDim2.new(0, 0, 0, 5)
    NotifTitle.Text = titleText; NotifTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    NotifTitle.Font = Enum.Font.GothamBold; NotifTitle.TextSize = 14; NotifTitle.BackgroundTransparency = 1; NotifTitle.ZIndex = 101

    local NotifSub = Instance.new("TextLabel", NotifFrame)
    NotifSub.Size = UDim2.new(1, 0, 0.5, 0); NotifSub.Position = UDim2.new(0, 0, 0.5, -5)
    NotifSub.Text = subText; NotifSub.TextColor3 = Color3.fromRGB(180, 180, 180)
    NotifSub.Font = Enum.Font.Gotham; NotifSub.TextSize = 12; NotifSub.BackgroundTransparency = 1; NotifSub.ZIndex = 101

    -- Анимация появления
    TweenService:Create(NotifFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Position = UDim2.new(1, -210, 1, -100)}):Play()
    
    -- Время отображения и исчезновение
    task.wait(2.5)
    TweenService:Create(NotifFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Position = UDim2.new(1, 10, 1, -100)}):Play()
    task.delay(0.6, function() NotifFrame:Destroy() end)
end

-- Показ первой таблички при запуске
task.spawn(function()
    showNotification("Script made by Bobozhir", "Сделано бобожиром", "139556951801001")
end)

-- Основное меню
local function animate(object, properties, time)
    TweenService:Create(object, TweenInfo.new(time or 0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), properties):Play()
end

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 200, 0, 160)
MainFrame.Position = UDim2.new(0.5, -100, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 15)

local UIList = Instance.new("UIListLayout", MainFrame)
UIList.Padding = UDim.new(0, 10)
UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIList.SortOrder = Enum.SortOrder.LayoutOrder
Instance.new("UIPadding", MainFrame).PaddingTop = UDim.new(0, 10)

local Header = Instance.new("Frame", MainFrame)
Header.Size = UDim2.new(1, 0, 0, 30); Header.BackgroundTransparency = 1; Header.LayoutOrder = 0

local TitleLabel = Instance.new("TextLabel", Header)
TitleLabel.Size = UDim2.new(1, -70, 1, 0); TitleLabel.Position = UDim2.new(0, 10, 0, 0)
TitleLabel.Text = "Bobofon Aim"; TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255); TitleLabel.TextSize = 16
TitleLabel.BackgroundTransparency = 1; TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

local CloseBtn = Instance.new("TextButton", Header)
CloseBtn.Size = UDim2.new(0, 30, 0, 30); CloseBtn.Position = UDim2.new(1, -35, 0, 0)
CloseBtn.Text = "X"; CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50); Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 5)

local MinBtn = Instance.new("TextButton", Header)
MinBtn.Size = UDim2.new(0, 30, 0, 30); MinBtn.Position = UDim2.new(1, -70, 0, 0)
MinBtn.Text = "-"; MinBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 5)

local AimbotBtn = Instance.new("TextButton", MainFrame)
AimbotBtn.Size = UDim2.new(0, 160, 0, 40); AimbotBtn.Text = "Aimbot: OFF"; AimbotBtn.LayoutOrder = 1
AimbotBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45); Instance.new("UICorner", AimbotBtn).CornerRadius = UDim.new(0, 8)

local ESPBtn = Instance.new("TextButton", MainFrame)
ESPBtn.Size = UDim2.new(0, 160, 0, 40); ESPBtn.Text = "ESP: OFF"; ESPBtn.LayoutOrder = 2
ESPBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45); Instance.new("UICorner", ESPBtn).CornerRadius = UDim.new(0, 8)

local SliderFrame = Instance.new("Frame", MainFrame)
SliderFrame.Size = UDim2.new(0, 160, 0, 30); SliderFrame.BackgroundTransparency = 1; SliderFrame.Visible = false; SliderFrame.LayoutOrder = 3
local SliderBar = Instance.new("Frame", SliderFrame)
SliderBar.Size = UDim2.new(1, 0, 0, 6); SliderBar.Position = UDim2.new(0, 0, 0.5, -3)
SliderBar.BackgroundColor3 = Color3.fromRGB(60, 60, 60); Instance.new("UICorner", SliderBar).CornerRadius = UDim.new(0, 3)
local SliderBtn = Instance.new("TextButton", SliderBar)
SliderBtn.Size = UDim2.new(0, 12, 0, 12); SliderBtn.Position = UDim2.new((FOV-50)/450, -6, 0.5, -6)
SliderBtn.Text = ""; SliderBtn.BackgroundColor3 = Color3.fromRGB(200, 200, 200); Instance.new("UICorner", SliderBtn).CornerRadius = UDim.new(1, 0)

local OpenBtn = Instance.new("ImageButton", ScreenGui)
OpenBtn.Size = UDim2.new(0, 50, 0, 50); OpenBtn.Position = UDim2.new(0, 10, 0.5, 0)
OpenBtn.Image = ImageAsset; OpenBtn.Visible = false; OpenBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 10)

local dragging = false
MinBtn.Activated:Connect(function() dragging = false; MainFrame.Visible = false; OpenBtn.Visible = true end)
OpenBtn.Activated:Connect(function() MainFrame.Visible = true; OpenBtn.Visible = false end)

CloseBtn.Activated:Connect(function()
    showNotification("Thanks for using!", "Спасибо за использование!", "111374385359349")
    task.wait(3)
    ScreenGui:Destroy()
end)

AimbotBtn.Activated:Connect(function()
    AimbotEnabled = not AimbotEnabled
    AimbotBtn.Text = AimbotEnabled and "Aimbot: ON" or "Aimbot: OFF"
    AimbotBtn.BackgroundColor3 = AimbotEnabled and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(45, 45, 45)
    if AimbotEnabled then
        SliderFrame.Visible = true; animate(MainFrame, {Size = UDim2.new(0, 200, 0, 200)})
    else
        dragging = false; animate(MainFrame, {Size = UDim2.new(0, 200, 0, 160)}); task.wait(0.2); SliderFrame.Visible = false
    end
end)

ESPBtn.Activated:Connect(function()
    ESPEnabled = not ESPEnabled
    ESPBtn.Text = ESPEnabled and "ESP: ON" or "ESP: OFF"
    ESPBtn.BackgroundColor3 = ESPEnabled and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(45, 45, 45)
end)

SliderBtn.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end end)
UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)

local lines, labels = {}, {}
local Circle = Drawing.new("Circle"); Circle.Thickness = 1; Circle.Visible = false; Circle.Filled = false

RunService.RenderStepped:Connect(function()
    if not MainFrame.Visible then dragging = false end
    if dragging and MainFrame.Visible then
        local mousePos = UserInputService:GetMouseLocation()
        local relativeX = math.clamp((mousePos.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
        SliderBtn.Position = UDim2.new(relativeX, -6, 0.5, -6)
        FOV = 50 + (relativeX * 450)
    end
    
    local cam = workspace.CurrentCamera
    Circle.Radius = FOV; Circle.Visible = AimbotEnabled
    Circle.Position = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
    Circle.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1)

    -- ЛОГИКА НАВЕДЕНИЯ НА БЛИЖАЙШЕГО ИГРОКА
    if AimbotEnabled and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        local closest, minDistance = nil, 9999 -- Очень большое число
        local myPos = LP.Character.HumanoidRootPart.Position

        for _, v in pairs(Players:GetPlayers()) do
            if v ~= LP and (not LP.Team or v.Team ~= LP.Team) and v.Character and v.Character:FindFirstChild("HumanoidRootPart") and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
                local dist = (myPos - v.Character.HumanoidRootPart.Position).Magnitude
                if dist < minDistance then
                    minDistance = dist
                    closest = v.Character.Head -- Наводимся на голову
                end
            end
        end
        if closest then cam.CFrame = CFrame.lookAt(cam.CFrame.Position, closest.Position) end
    end
    
    if ESPEnabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p == LP then continue end
            if not lines[p] then lines[p] = {Drawing.new("Line"), Drawing.new("Line"), Drawing.new("Line"), Drawing.new("Line"), Drawing.new("Line")} end
            if not labels[p] then labels[p] = Drawing.new("Text"); labels[p].Size = 18; labels[p].Center = true end
            local char = p.Character
            if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                local head = char:FindFirstChild("Head")
                local pos, onScreen = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2, 0))
                if onScreen then labels[p].Visible = true; labels[p].Position = Vector2.new(pos.X, pos.Y); labels[p].Text = p.Name; labels[p].Color = p.TeamColor and p.TeamColor.Color or Color3.new(1, 1, 1) else labels[p].Visible = false end
                local parts = {head, char:FindFirstChild("LeftHand") or char:FindFirstChild("LeftArm"), char:FindFirstChild("RightHand") or char:FindFirstChild("RightArm"), char:FindFirstChild("LeftFoot") or char:FindFirstChild("LeftLeg"), char:FindFirstChild("RightFoot") or char:FindFirstChild("RightLeg")}
                for i = 1, 5 do
                    if parts[i] then
                        local s1, v1 = cam:WorldToViewportPoint(hrp.Position); local s2, v2 = cam:WorldToViewportPoint(parts[i].Position)
                        if v1 and v2 then lines[p][i].Visible = true; lines[p][i].From = Vector2.new(s1.X, s1.Y); lines[p][i].To = Vector2.new(s2.X, s2.Y); lines[p][i].Color = Color3.fromHSV(tick() % 5 / 5, 1, 1) else lines[p][i].Visible = false end
                    end
                end
            else for _, l in pairs(lines[p]) do l.Visible = false end labels[p].Visible = false end
        end
    else
        for p in pairs(lines) do for _, l in pairs(lines[p]) do l.Visible = false end end
        for p in pairs(labels) do labels[p].Visible = false end
    end
end)
