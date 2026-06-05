-- LOST ESP Script for Roblox
-- LocalScript, place in StarterGui or any ScreenGui

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- Create GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LOST_ESP_GUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = localPlayer:WaitForChild("PlayerGui")

-- Main window
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 220, 0, 280)
mainFrame.Position = UDim2.new(0, 100, 0, 100)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = false
mainFrame.Parent = screenGui

-- Title bar
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -40, 1, 0)
titleText.Position = UDim2.new(0, 10, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "LOST ESP"
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.Font = Enum.Font.SourceSansBold
titleText.TextSize = 18
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

-- Minimize button (cross)
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
minimizeBtn.Position = UDim2.new(1, -30, 0, 0)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
minimizeBtn.Text = "✕"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.Font = Enum.Font.SourceSansBold
minimizeBtn.TextSize = 18
minimizeBtn.Parent = titleBar

-- Content frame (will be toggled)
local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, 0, 1, -30)
contentFrame.Position = UDim2.new(0, 0, 0, 30)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

-- Scroll frame for toggles
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -10, 1, -10)
scrollFrame.Position = UDim2.new(0, 5, 0, 5)
scrollFrame.BackgroundTransparency = 1
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 200)
scrollFrame.ScrollBarThickness = 4
scrollFrame.Parent = contentFrame

-- Create toggles function
local toggles = {}
local function createToggle(name, default, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 25)
    holder.BackgroundTransparency = 1
    holder.Parent = scrollFrame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 140, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.SourceSans
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local check = Instance.new("TextButton")
    check.Size = UDim2.new(0, 20, 0, 20)
    check.Position = UDim2.new(1, -25, 0.5, -10)
    check.BackgroundColor3 = default and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    check.Text = default and "ON" or "OFF"
    check.TextColor3 = Color3.fromRGB(255, 255, 255)
    check.Font = Enum.Font.SourceSansBold
    check.TextSize = 12
    check.Parent = holder

    local state = default
    check.MouseButton1Click:Connect(function()
        state = not state
        check.BackgroundColor3 = state and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
        check.Text = state and "ON" or "OFF"
        if callback then callback(state) end
    end)
    toggles[name] = {button = check, state = state}
    return state
end

-- ESP Settings (global)
local espEnabled = true
local wallCheck = false
local teamCheck = false
local distanceCheck = false
local npcESP = true
local usernameESP = true
local distanceLimit = 1000

-- Build UI toggles
createToggle("ESP Enabled", espEnabled, function(v) espEnabled = v end)
createToggle("Wall Check", wallCheck, function(v) wallCheck = v end)
createToggle("Team Check", teamCheck, function(v) teamCheck = v end)
createToggle("Distance Check", distanceCheck, function(v) distanceCheck = v end)
createToggle("NPC ESP", npcESP, function(v) npcESP = v end)
createToggle("Username ESP", usernameESP, function(v) usernameESP = v end)

-- Distance limit input
local distHolder = Instance.new("Frame")
distHolder.Size = UDim2.new(1, 0, 0, 25)
distHolder.BackgroundTransparency = 1
distHolder.Parent = scrollFrame

local distLabel = Instance.new("TextLabel")
distLabel.Size = UDim2.new(0, 100, 1, 0)
distLabel.BackgroundTransparency = 1
distLabel.Text = "Max Distance:"
distLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
distLabel.Font = Enum.Font.SourceSans
distLabel.TextSize = 14
distLabel.TextXAlignment = Enum.TextXAlignment.Left
distLabel.Parent = distHolder

local distInput = Instance.new("TextBox")
distInput.Size = UDim2.new(0, 50, 0, 20)
distInput.Position = UDim2.new(1, -55, 0.5, -10)
distInput.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
distInput.TextColor3 = Color3.fromRGB(255, 255, 255)
distInput.Text = tostring(distanceLimit)
distInput.Font = Enum.Font.SourceSans
distInput.TextSize = 14
distInput.Parent = distHolder
distInput.FocusLost:Connect(function(enterPressed)
    local num = tonumber(distInput.Text)
    if num then distanceLimit = num end
    distInput.Text = tostring(distanceLimit)
end)

scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 220)

-- Minimize function
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    contentFrame.Visible = not minimized
    if minimized then
        mainFrame.Size = UDim2.new(0, 220, 0, 30)
    else
        mainFrame.Size = UDim2.new(0, 220, 0, 280)
    end
end)

-- Dragging functionality
local dragging = false
local dragInput, dragStart, startPos

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

titleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- ESP Drawing Logic
local drawings = {} -- table of per-target frames
local pool = {} -- object pool for reuse

local function createDrawingObject()
    local folder = Instance.new("Folder")
    -- Line drawing elements
    local line = Instance.new("Frame")
    line.Name = "Line"
    line.BackgroundColor3 = Color3.new(1,1,1)
    line.BorderSizePixel = 0
    line.Size = UDim2.new(0,0,0,1)
    line.AnchorPoint = Vector2.new(0,0)
    line.Parent = folder

    -- Box container
    local box = Instance.new("Frame")
    box.Name = "Box"
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Parent = folder

    -- Box edges
    local top = Instance.new("Frame")
    top.Name = "Top"
    top.Size = UDim2.new(1,0,0,1)
    top.BackgroundColor3 = Color3.new(1,1,1)
    top.BorderSizePixel = 0
    top.Parent = box
    local bottom = top:Clone(); bottom.Name = "Bottom"; bottom.Parent = box
    local left = top:Clone(); left.Name = "Left"; left.Size = UDim2.new(0,1,1,0); left.Parent = box
    local right = left:Clone(); right.Name = "Right"; right.Parent = box

    -- Name label
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "NameLabel"
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextColor3 = Color3.new(1,1,1)
    nameLabel.Font = Enum.Font.SourceSansBold
    nameLabel.TextSize = 14
    nameLabel.TextXAlignment = Enum.TextXAlignment.Center
    nameLabel.TextStrokeTransparency = 0
    nameLabel.TextStrokeColor3 = Color3.new(0,0,0)
    nameLabel.Parent = folder

    folder.Parent = screenGui
    return folder
end

local function getDrawing(target)
    if drawings[target] then return drawings[target] end
    local folder = createDrawingObject()
    drawings[target] = folder
    return folder
end

local function removeDrawing(target)
    if drawings[target] then
        drawings[target]:Destroy()
        drawings[target] = nil
    end
end

local function getTeamColor(player)
    if not player or not player.Team then return Color3.fromRGB(255,255,0) end -- NPC yellow
    if player.Team == localPlayer.Team then
        return Color3.fromRGB(0,255,0) -- Ally green
    else
        return Color3.fromRGB(255,0,0) -- Enemy red
    end
end

local function getTargetTeamColor(target)
    local player = Players:GetPlayerFromCharacter(target)
    if player then
        return getTeamColor(player)
    else
        return Color3.fromRGB(255,255,0) -- NPC yellow
    end
end

local function updateLine(folder, startPos2D, endPos2D, color)
    local line = folder:FindFirstChild("Line")
    local dx = endPos2D.X - startPos2D.X
    local dy = endPos2D.Y - startPos2D.Y
    local length = math.sqrt(dx*dx + dy*dy)
    if length < 1 then
        line.Visible = false
        return
    end
    local midX = (startPos2D.X + endPos2D.X)/2
    local midY = (startPos2D.Y + endPos2D.Y)/2
    local angle = math.atan2(dy, dx)

    line.Visible = true
    line.Size = UDim2.new(0, length, 0, 1) -- 1 pixel thick
    line.Position = UDim2.new(0, startPos2D.X, 0, startPos2D.Y)
    line.Rotation = math.deg(angle)
    line.BackgroundColor3 = color
end

local function updateBox(folder, minX, minY, maxX, maxY, color)
    local box = folder:FindFirstChild("Box")
    if not box then return end
    if minX > maxX or minY > maxY then
        box.Visible = false
        return
    end
    box.Visible = true
    box.Position = UDim2.new(0, minX, 0, minY)
    box.Size = UDim2.new(0, maxX - minX, 0, maxY - minY)

    for _, edge in pairs(box:GetChildren()) do
        edge.BackgroundColor3 = color
    end
    -- Adjust bottom and right edges positions
    box.Top.Position = UDim2.new(0,0,0,0)
    box.Top.Size = UDim2.new(1,0,0,1)
    box.Bottom.Position = UDim2.new(0,0,1,-1)
    box.Bottom.Size = UDim2.new(1,0,0,1)
    box.Left.Position = UDim2.new(0,0,0,0)
    box.Left.Size = UDim2.new(0,1,1,0)
    box.Right.Position = UDim2.new(1,-1,0,0)
    box.Right.Size = UDim2.new(0,1,1,0)
end

local function updateNameLabel(folder, screenPos, text, color)
    local label = folder:FindFirstChild("NameLabel")
    if not label then return end
    label.Position = UDim2.new(0, screenPos.X - 50, 0, screenPos.Y - 20)
    label.Size = UDim2.new(0, 100, 0, 20)
    label.Text = text
    label.TextColor3 = color
    label.Visible = true
end

-- Main ESP Loop
RunService.Heartbeat:Connect(function()
    -- Clean up drawings for destroyed targets
    for target, folder in pairs(drawings) do
        if not target.Parent or not target:FindFirstChild("Humanoid") or target.Humanoid.Health <= 0 then
            folder:Destroy()
            drawings[target] = nil
        end
    end

    if not espEnabled then
        -- hide all
        for _, folder in pairs(drawings) do
            folder.Visible = false
        end
        return
    end

    local localChar = localPlayer.Character
    if not localChar or not localChar:FindFirstChild("HumanoidRootPart") then return end
    local localTeam = localPlayer.Team

    -- Collect potential targets (all models with Humanoid and HRP)
    local targets = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= localChar then
            local humanoid = obj:FindFirstChildOfClass("Humanoid")
            local hrp = obj:FindFirstChild("HumanoidRootPart")
            local head = obj:FindFirstChild("Head")
            if humanoid and hrp and head and humanoid.Health > 0 then
                table.insert(targets, obj)
            end
        end
    end

    for _, target in ipairs(targets) do
        local player = Players:GetPlayerFromCharacter(target)
        local isNPC = (player == nil)

        -- Distance check
        local hrp = target:FindFirstChild("HumanoidRootPart")
        local head = target:FindFirstChild("Head")
        local distance = (hrp.Position - localChar.HumanoidRootPart.Position).Magnitude
        if distanceCheck and distance > distanceLimit then
            removeDrawing(target)
            continue
        end

        -- Team check
        if teamCheck then
            if not isNPC and player.Team == localTeam then
                removeDrawing(target)
                continue
            end
        end

        -- NPC check
        if isNPC and not npcESP then
            removeDrawing(target)
            continue
        end

        -- Wall check
        local visible = true
        if wallCheck then
            local rayOrigin = camera.CFrame.Position
            local rayDir = (hrp.Position - rayOrigin).Unit * (distance - 2)
            local rayParams = RaycastParams.new()
            rayParams.FilterType = Enum.RaycastFilterType.Blacklist
            rayParams.FilterDescendantsInstances = {localChar, target}
            local rayResult = Workspace.Raycast(rayOrigin, rayDir, rayParams)
            if rayResult and rayResult.Instance then
                -- If the hit is not part of the target (including its descendants) => behind wall
                local hitDescendant = rayResult.Instance:IsDescendantOf(target)
                if not hitDescendant then
                    visible = false
                end
            end
        end

        -- Determine color
        local color
        if isNPC then
            color = Color3.fromRGB(255,255,0)
        else
            color = getTargetTeamColor(target)
        end

        -- Get 2D screen positions
        local headPos, onScreenHead = camera:WorldToViewportPoint(head.Position)
        local hrpPos, onScreenHRP = camera:WorldToViewportPoint(hrp.Position)
        if not onScreenHead and not onScreenHRP then
            removeDrawing(target)
            continue
        end

        -- Get or create drawing folder
        local folder = getDrawing(target)
        folder.Visible = true

        -- Line from bottom center to HRP
        local bottomCenter = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y)
        if onScreenHRP then
            updateLine(folder, bottomCenter, Vector2.new(hrpPos.X, hrpPos.Y), color)
        else
            folder.Line.Visible = false
        end

        -- Box (hitbox)
        if visible then
            -- Compute 3D bounding box corners
            local cf, size = target:GetBoundingBox()
            local corners = {
                (cf * CFrame.new( size.X/2, size.Y/2, size.Z/2)).Position,
                (cf * CFrame.new(-size.X/2, size.Y/2, size.Z/2)).Position,
                (cf * CFrame.new( size.X/2,-size.Y/2, size.Z/2)).Position,
                (cf * CFrame.new( size.X/2, size.Y/2,-size.Z/2)).Position,
                (cf * CFrame.new(-size.X/2,-size.Y/2, size.Z/2)).Position,
                (cf * CFrame.new( size.X/2,-size.Y/2,-size.Z/2)).Position,
                (cf * CFrame.new(-size.X/2, size.Y/2,-size.Z/2)).Position,
                (cf * CFrame.new(-size.X/2,-size.Y/2,-size.Z/2)).Position,
            }
            local minX, minY = math.huge, math.huge
            local maxX, maxY = -math.huge, -math.huge
            local allBehind = true
            for _, corner in ipairs(corners) do
                local screenPos, onScreen = camera:WorldToViewportPoint(corner)
                if onScreen then
                    allBehind = false
                    if screenPos.X < minX then minX = screenPos.X end
                    if screenPos.X > maxX then maxX = screenPos.X end
                    if screenPos.Y < minY then minY = screenPos.Y end
                    if screenPos.Y > maxY then maxY = screenPos.Y end
                end
            end
            if not allBehind and minX < maxX and minY < maxY then
                updateBox(folder, minX, minY, maxX, maxY, color)
            else
                folder.Box.Visible = false
            end
        else
            folder.Box.Visible = false
        end

        -- Username / NPC label
        if usernameESP and visible then
            local labelText
            if isNPC then
                labelText = "NPC"
            else
                labelText = player.DisplayName
            end
            -- Use head position for label anchor, slightly above
            if onScreenHead then
                updateNameLabel(folder, Vector2.new(headPos.X, headPos.Y - 30), labelText, color)
            elseif onScreenHRP then
                updateNameLabel(folder, Vector2.new(hrpPos.X, hrpPos.Y - 30), labelText, color)
            else
                folder.NameLabel.Visible = false
            end
        else
            folder.NameLabel.Visible = false
        end

        -- If not visible but wallcheck on, maybe we still draw transparent? We skip entirely.
    end

    -- Hide drawings for targets not in current set
    for target, folder in pairs(drawings) do
        if not table.find(targets, target) then
            folder.Visible = false
        end
    end
end)
