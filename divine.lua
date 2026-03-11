-- Divine Hub | Cresca Beanstalk para Brainrots!
-- Credits: DivineTheGoat

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local lp = Players.LocalPlayer
local char = lp.Character or lp.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

lp.CharacterAdded:Connect(function(c)
    char = c
    hrp = c:WaitForChild("HumanoidRootPart")
    hum = c:WaitForChild("Humanoid")
end)

local toggles = {
    speedhack     = false,
    infjump       = false,
    instantInteract = false,
    instantSteal  = false,
    antiRagdoll   = false,
    x30multi      = false,
}

-- ===================== UTIL =====================

local PEGAR_KEYWORDS = {"pegar", "pick", "collect", "grab", "apanhar", "pega"}

local function isPegarPrompt(prompt)
    local a = prompt.ActionText:lower()
    local o = prompt.ObjectText:lower()
    for _, kw in ipairs(PEGAR_KEYWORDS) do
        if a:find(kw) or o:find(kw) then return true end
    end
    return false
end

-- Verifica se o prompt esta no mundo (nao no inventario/UI do player)
-- Prompts de inventario normalmente ficam dentro do Character ou de um GUI
-- Prompts do mundo ficam dentro de BaseParts/Models no workspace
local function isWorldPrompt(prompt)
    local obj = prompt
    while obj do
        if obj == workspace then return true end
        -- Se chegou no character do player, nao e do mundo
        if obj == char then return false end
        -- Se chegou em PlayerGui ou backpack, nao e do mundo
        if obj == lp.PlayerGui then return false end
        if obj == lp.Backpack then return false end
        obj = obj.Parent
    end
    return false
end

-- Prompt do chao: esta no mundo E longe o suficiente do player (nao e da mao)
-- Prompts que estao muito perto (< 8 studs) provavelmente sao da mao/inventario
local function isGroundPrompt(prompt)
    if not isWorldPrompt(prompt) then return false end
    local parent = prompt.Parent
    local pos = nil
    if parent and parent:IsA("BasePart") then
        pos = parent.Position
    elseif parent and parent:IsA("Model") and parent.PrimaryPart then
        pos = parent.PrimaryPart.Position
    end
    if pos then
        local dist = (hrp.Position - pos).Magnitude
        -- Muito perto = provavelmente da mao ou base propria, ignora
        if dist < 8 then return false end
    end
    return true
end

-- ===================== FIND BASE =====================
local function getMyBase()
    local lowestY = math.huge
    local basePos = nil
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            local pn = obj.Parent and obj.Parent.Name or ""
            if n:find("base") or n:find("spawn") or n:find("home") or pn == lp.Name then
                if obj.Position.Y < lowestY then
                    lowestY = obj.Position.Y
                    basePos = obj.Position
                end
            end
        end
    end
    if not basePos then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj ~= hrp then
                local dx = obj.Position.X - hrp.Position.X
                local dz = obj.Position.Z - hrp.Position.Z
                if math.sqrt(dx*dx + dz*dz) < 80 and obj.Position.Y < lowestY then
                    lowestY = obj.Position.Y
                    basePos = obj.Position
                end
            end
        end
    end
    return basePos
end

-- ===================== FIND TOP BEANSTALK =====================
local function getMyBeanstalkTop()
    local highestY = -math.huge
    local topPart = nil
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj ~= hrp then
            local dx = obj.Position.X - hrp.Position.X
            local dz = obj.Position.Z - hrp.Position.Z
            if math.sqrt(dx*dx + dz*dz) < 80 and obj.Position.Y > highestY then
                highestY = obj.Position.Y
                topPart = obj
            end
        end
    end
    return topPart, highestY
end

-- ===================== TELEPORT TO TOP =====================
local function teleportToTop()
    local topPart, topY = getMyBeanstalkTop()
    if topPart then
        hrp.CFrame = CFrame.new(topPart.Position.X, topY + 5, topPart.Position.Z)
    else
        hrp.CFrame = hrp.CFrame + Vector3.new(0, 300, 0)
    end
end

-- ===================== X30 MULTI =====================
local flyConnection
local function enableX30Multi()
    local bp = Instance.new("BodyPosition")
    bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bp.D = 1000; bp.P = 10000; bp.Name = "DivineFlyer"
    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bg.D = 400; bg.Name = "DivineGyro"
    hrp.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y + 1500, hrp.Position.Z)
    bp.Position = hrp.Position
    bg.CFrame = hrp.CFrame
    bp.Parent = hrp; bg.Parent = hrp
    flyConnection = RunService.Heartbeat:Connect(function()
        if not toggles.x30multi then
            flyConnection:Disconnect()
            pcall(function()
                hrp:FindFirstChild("DivineFlyer") and hrp.DivineFlyer:Destroy()
                hrp:FindFirstChild("DivineGyro") and hrp.DivineGyro:Destroy()
            end)
            return
        end
        local m = Vector3.zero
        local cam = workspace.CurrentCamera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then m = m + cam.LookVector * Vector3.new(1,0,1) end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then m = m - cam.LookVector * Vector3.new(1,0,1) end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then m = m - cam.RightVector * Vector3.new(1,0,1) end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then m = m + cam.RightVector * Vector3.new(1,0,1) end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then m = m + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then m = m - Vector3.new(0,1,0) end
        bp.Position = bp.Position + m * 2
        bg.CFrame = cam
    end)
end

local function disableX30Multi()
    toggles.x30multi = false
    if flyConnection then flyConnection:Disconnect() end
    pcall(function()
        hrp:FindFirstChild("DivineFlyer") and hrp.DivineFlyer:Destroy()
        hrp:FindFirstChild("DivineGyro") and hrp.DivineGyro:Destroy()
    end)
end

-- ===================== SPEED HACK =====================
RunService.Heartbeat:Connect(function()
    if not (char and hum) then return end
    if toggles.speedhack then
        hum.WalkSpeed = 350
    elseif hum.WalkSpeed == 350 then
        hum.WalkSpeed = 16
    end
end)

-- ===================== INFINITE JUMP =====================
UserInputService.JumpRequest:Connect(function()
    if toggles.infjump and char and hum then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ===================== ANTI RAGDOLL =====================
-- Trava posicao e rotacao quando atingido, mantem em pe, segura brainrot na mao
local lockedCFrame = nil
local antiRagdollConn = nil

local function enableAntiRagdoll()
    antiRagdollConn = RunService.Heartbeat:Connect(function()
        if not (char and hum and hrp) then return end

        local state = hum:GetState()

        -- Cancela ragdoll/knockback/fisica forcada
        if state == Enum.HumanoidStateType.FallingDown
        or state == Enum.HumanoidStateType.Ragdoll
        or state == Enum.HumanoidStateType.Physics then
            -- Trava na posicao atual
            if not lockedCFrame then
                lockedCFrame = hrp.CFrame
            end
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            hrp.CFrame = lockedCFrame
        else
            -- Atualiza posicao travada quando em pe normalmente
            lockedCFrame = nil
        end

        -- Remove qualquer BodyVelocity/BodyForce externo (knockback dos NPCs)
        for _, inst in ipairs(hrp:GetChildren()) do
            if (inst:IsA("BodyVelocity") or inst:IsA("BodyForce") or inst:IsA("VectorForce"))
            and inst.Name ~= "DivineFlyer" then
                inst.Velocity = Vector3.zero
                inst:Destroy()
            end
        end

        -- Mantem brainrot na mao: cancela AnimationTracks de hit que soltam o item
        for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
            local n = track.Name:lower()
            if n:find("hit") or n:find("hurt") or n:find("ragdoll") or n:find("knock") or n:find("stun") then
                track:Stop(0)
            end
        end

        -- MantÃ©m o personagem sempre em pe (sem inclinar)
        hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, math.rad(select(2, hrp.CFrame:ToEulerAnglesXYZ())), 0)
    end)
end

local function disableAntiRagdoll()
    if antiRagdollConn then
        antiRagdollConn:Disconnect()
        antiRagdollConn = nil
    end
    lockedCFrame = nil
end

-- ===================== INSTANT INTERACT (sem cooldown, manual) =====================
RunService.Heartbeat:Connect(function()
    if not toggles.instantInteract then return end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") and isPegarPrompt(v) and isGroundPrompt(v) then
            v.HoldDuration = 0
        end
    end
end)

-- ===================== INSTANT STEAL =====================
-- Ao acionar prompt "Pegar" do chao (nao do inventario), TP pra base
local stealConnections = {}

local function connectInstantSteal()
    for _, c in ipairs(stealConnections) do c:Disconnect() end
    stealConnections = {}

    local function hookPrompt(prompt)
        if not isPegarPrompt(prompt) then return end
        local c = prompt.Triggered:Connect(function(player)
            if player ~= lp then return end
            if not toggles.instantSteal then return end
            -- So ativa se for prompt do chao, nao do inventario
            if not isGroundPrompt(prompt) then return end
            task.wait(0.05)
            local basePos = getMyBase()
            if basePos then
                hrp.CFrame = CFrame.new(basePos.X, basePos.Y + 5, basePos.Z)
            end
        end)
        table.insert(stealConnections, c)
    end

    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") then hookPrompt(v) end
    end

    table.insert(stealConnections, workspace.DescendantAdded:Connect(function(v)
        if v:IsA("ProximityPrompt") then
            task.wait(0.1)
            hookPrompt(v)
        end
    end))
end

connectInstantSteal()

-- ===================== GUI =====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DivineHub"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = gethui and gethui() or lp.PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 280, 0, 500)
mainFrame.Position = UDim2.new(0.5, -140, 0.5, -250)
mainFrame.BackgroundColor3 = Color3.fromRGB(10, 5, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(140, 0, 255)
stroke.Thickness = 2
stroke.Parent = mainFrame

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 46)
header.BackgroundColor3 = Color3.fromRGB(60, 0, 120)
header.BorderSizePixel = 0
header.Parent = mainFrame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

local headerFix = Instance.new("Frame")
headerFix.Size = UDim2.new(1, 0, 0.5, 0)
headerFix.Position = UDim2.new(0, 0, 0.5, 0)
headerFix.BackgroundColor3 = Color3.fromRGB(60, 0, 120)
headerFix.BorderSizePixel = 0
headerFix.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -55, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Divine Hub"
title.TextColor3 = Color3.fromRGB(220, 160, 255)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local creditsLbl = Instance.new("TextLabel")
creditsLbl.Size = UDim2.new(1, -14, 0, 14)
creditsLbl.Position = UDim2.new(0, 12, 1, 3)
creditsLbl.BackgroundTransparency = 1
creditsLbl.Text = "by DivineTheGoat"
creditsLbl.TextColor3 = Color3.fromRGB(160, 100, 220)
creditsLbl.TextSize = 10
creditsLbl.Font = Enum.Font.Gotham
creditsLbl.TextXAlignment = Enum.TextXAlignment.Left
creditsLbl.Parent = mainFrame

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 28, 0, 28)
minimizeBtn.Position = UDim2.new(1, -38, 0, 9)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(100, 0, 180)
minimizeBtn.Text = "-"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.TextSize = 16
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Parent = header
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 8)

local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, 0, 1, -66)
content.Position = UDim2.new(0, 0, 0, 66)
content.BackgroundTransparency = 1
content.ScrollBarThickness = 3
content.ScrollBarImageColor3 = Color3.fromRGB(140, 0, 255)
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 7)
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.Parent = content

local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 8)
pad.PaddingBottom = UDim.new(0, 10)
pad.Parent = content

local function createSection(text)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 250, 0, 18)
    lbl.BackgroundTransparency = 1
    lbl.Text = "-- " .. text .. " --"
    lbl.TextColor3 = Color3.fromRGB(160, 80, 255)
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.Parent = content
end

local function createToggle(labelText, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 250, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(25, 10, 45)
    btn.Text = ""
    btn.BorderSizePixel = 0
    btn.Parent = content
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(100, 0, 180)
    s.Thickness = 1.5
    s.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -55, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(210, 180, 255)
    lbl.TextSize = 13
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    local ind = Instance.new("Frame")
    ind.Size = UDim2.new(0, 34, 0, 18)
    ind.Position = UDim2.new(1, -44, 0.5, -9)
    ind.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    ind.BorderSizePixel = 0
    ind.Parent = btn
    Instance.new("UICorner", ind).CornerRadius = UDim.new(1, 0)

    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 12, 0, 12)
    circle.Position = UDim2.new(0, 3, 0.5, -6)
    circle.BackgroundColor3 = Color3.fromRGB(180, 180, 200)
    circle.BorderSizePixel = 0
    circle.Parent = ind
    Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

    local on = false
    btn.MouseButton1Click:Connect(function()
        on = not on
        if on then
            TweenService:Create(ind, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(130, 0, 255)}):Play()
            TweenService:Create(circle, TweenInfo.new(0.2), {Position = UDim2.new(0, 19, 0.5, -6), BackgroundColor3 = Color3.fromRGB(255,255,255)}):Play()
        else
            TweenService:Create(ind, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60, 60, 80)}):Play()
            TweenService:Create(circle, TweenInfo.new(0.2), {Position = UDim2.new(0, 3, 0.5, -6), BackgroundColor3 = Color3.fromRGB(180,180,200)}):Play()
        end
        callback(on)
    end)
end

local function createAction(labelText, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 250, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(80, 0, 160)
    btn.Text = labelText
    btn.TextColor3 = Color3.fromRGB(240, 200, 255)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.Parent = content
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(140, 0, 255)}):Play()
        task.delay(0.15, function()
            TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(80, 0, 160)}):Play()
        end)
        callback()
    end)
end

-- Build menu
createSection("BEANSTALK")
createAction("Teleport to Top", teleportToTop)
createToggle("X30 Multi - Fly High", function(state)
    toggles.x30multi = state
    if state then enableX30Multi() else disableX30Multi() end
end)

createSection("PLAYER")
createToggle("Speed Hack 350", function(state)
    toggles.speedhack = state
    if not state and hum then hum.WalkSpeed = 16 end
end)
createToggle("Infinite Jump", function(state)
    toggles.infjump = state
end)
createToggle("Anti Ragdoll - Segura Brainrot", function(state)
    toggles.antiRagdoll = state
    if state then enableAntiRagdoll() else disableAntiRagdoll() end
end)

createSection("INTERACT")
createToggle("Instant Interact - Sem Cooldown", function(state)
    toggles.instantInteract = state
end)
createToggle("Instant Steal - TP para Base", function(state)
    toggles.instantSteal = state
end)

-- Minimize
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 280, 0, 46)}):Play()
        minimizeBtn.Text = "+"
    else
        TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 280, 0, 500)}):Play()
        minimizeBtn.Text = "-"
    end
end)

-- Mobile drag
local dragging, dragStart, startPos = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)
header.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)
