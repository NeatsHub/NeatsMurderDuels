local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Configuration
local CORRECT_KEY = "YuanIsCool"
local KEY_LINK = "https://link-target.net/8487373/rbm2RHgBZtsD"

-- Dynamic Colors & Aim Settings
local LIGHT_BLUE = Color3.fromRGB(120, 190, 250)
local DARK_BLUE = Color3.fromRGB(0, 102, 204)
local BLUE_ESP = Color3.fromRGB(30, 144, 255)

local FOV_SIZE = 200
local MAX_DISTANCE = 600
local AIM_SMOOTHNESS = 0.15 -- Adjust between 0.01 (very smooth) to 1.0 (instant snap)
local AIM_KEY = Enum.UserInputType.MouseButton2 -- Hold Right Click to Aimlock

local isAiming = false
local drawingWorks = pcall(function() return Drawing.new("Line") end)

-- Key System GUI
local function createKeySystem(onSuccess)
    local keyGui = Instance.new("ScreenGui")
    keyGui.Name = "NeatsHubKeySystem"
    keyGui.ResetOnSpawn = false
    keyGui.Parent = game:GetService("CoreGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 340, 0, 210)
    frame.Position = UDim2.new(0.5, -170, 0.5, -105)
    frame.BackgroundColor3 = Color3.fromRGB(15, 20, 28)
    frame.BorderSizePixel = 0
    frame.Parent = keyGui

    local frameCorner = Instance.new("UICorner", frame)
    frameCorner.CornerRadius = UDim.new(0, 10)

    local frameStroke = Instance.new("UIStroke", frame)
    frameStroke.Color = LIGHT_BLUE
    frameStroke.Thickness = 1.5

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 45)
    title.BackgroundTransparency = 1
    title.Text = "NeatsHub(Yuan)"
    title.TextColor3 = LIGHT_BLUE
    title.TextSize = 18
    title.Font = Enum.Font.GothamBold
    title.Parent = frame

    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(0, 280, 0, 38)
    textBox.Position = UDim2.new(0.5, -140, 0, 55)
    textBox.BackgroundColor3 = Color3.fromRGB(25, 33, 45)
    textBox.BorderSizePixel = 0
    textBox.PlaceholderText = "Paste Key Here..."
    textBox.PlaceholderColor3 = Color3.fromRGB(120, 150, 180)
    textBox.Text = ""
    textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    textBox.TextSize = 14
    textBox.Font = Enum.Font.Gotham
    textBox.Parent = frame

    local boxCorner = Instance.new("UICorner", textBox)
    boxCorner.CornerRadius = UDim.new(0, 6)

    local submitBtn = Instance.new("TextButton")
    submitBtn.Size = UDim2.new(0, 135, 0, 36)
    submitBtn.Position = UDim2.new(0, 30, 0, 108)
    submitBtn.BackgroundColor3 = DARK_BLUE
    submitBtn.BorderSizePixel = 0
    submitBtn.Text = "Submit Key"
    submitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    submitBtn.TextSize = 13
    submitBtn.Font = Enum.Font.GothamBold
    submitBtn.Parent = frame

    local submitCorner = Instance.new("UICorner", submitBtn)
    submitCorner.CornerRadius = UDim.new(0, 6)

    local getKeyBtn = Instance.new("TextButton")
    getKeyBtn.Size = UDim2.new(0, 135, 0, 36)
    getKeyBtn.Position = UDim2.new(0, 175, 0, 108)
    getKeyBtn.BackgroundColor3 = Color3.fromRGB(45, 60, 80)
    getKeyBtn.BorderSizePixel = 0
    getKeyBtn.Text = "Get Key Link"
    getKeyBtn.TextColor3 = LIGHT_BLUE
    getKeyBtn.TextSize = 13
    getKeyBtn.Font = Enum.Font.GothamBold
    getKeyBtn.Parent = frame

    local getCorner = Instance.new("UICorner", getKeyBtn)
    getCorner.CornerRadius = UDim.new(0, 6)

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, 0, 0, 30)
    statusLabel.Position = UDim2.new(0, 0, 0, 162)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = ""
    statusLabel.TextColor3 = LIGHT_BLUE
    statusLabel.TextSize = 12
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.Parent = frame

    getKeyBtn.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard(KEY_LINK)
            statusLabel.TextColor3 = LIGHT_BLUE
            statusLabel.Text = "Link copied to clipboard!"
        else
            statusLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
            statusLabel.Text = "Clipboard function unavailable."
        end
    end)

    submitBtn.MouseButton1Click:Connect(function()
        if textBox.Text == CORRECT_KEY then
            statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
            statusLabel.Text = "Key Verified! Loading..."
            task.wait(0.8)
            keyGui:Destroy()
            onSuccess()
        else
            statusLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
            statusLabel.Text = "Incorrect key! Please try again."
        end
    end)
end

-- Main Hub Logic
local function initHub()
    -- ESP & Visuals Setup
    local function createESP(player)
        if player == LocalPlayer then return end

        local tracer = Drawing.new("Line")
        local distanceText = drawingWorks and Drawing.new("Text") or nil
        local highlight = Instance.new("Highlight")

        tracer.Color = BLUE_ESP
        tracer.Thickness = 1.5

        if distanceText then
            distanceText.Color = BLUE_ESP
            distanceText.Size = 13
            distanceText.Center = true
            distanceText.Outline = true
        end

        highlight.FillColor = BLUE_ESP
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = 0.75
        highlight.OutlineTransparency = 0.2
        highlight.Parent = game:GetService("CoreGui")

        local function setAllVisibility(visible)
            tracer.Visible = visible
            if distanceText then distanceText.Visible = visible end
            highlight.Enabled = visible
        end

        local connection
        connection = RunService.RenderStepped:Connect(function()
            local character = player.Character
            if not character or not character:IsDescendantOf(workspace) or not LocalPlayer.Character then
                setAllVisibility(false)
                if not player:IsDescendantOf(Players) then
                    tracer:Remove()
                    if distanceText then distanceText:Remove() end
                    highlight:Destroy()
                    connection:Disconnect()
                end
                return
            end

            local rootPart = character:FindFirstChild("HumanoidRootPart")
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            local head = character:FindFirstChild("Head")

            -- Basic Team Check
            if player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
                setAllVisibility(false)
                return
            end

            if rootPart and humanoid and humanoid.Health > 0 and head then
                local headPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                local localRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local distance = localRoot and (rootPart.Position - localRoot.Position).Magnitude or 0

                if onScreen and distance <= MAX_DISTANCE then
                    highlight.Adornee = character
                    highlight.Enabled = true

                    tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    tracer.To = Vector2.new(headPos.X, headPos.Y)
                    tracer.Visible = true

                    if distanceText then
                        distanceText.Text = player.Name .. " [" .. math.floor(distance) .. "m]"
                        distanceText.Position = Vector2.new(headPos.X, headPos.Y - 22)
                        distanceText.Visible = true
                    end
                else
                    setAllVisibility(false)
                end
            else
                setAllVisibility(false)
            end
        end)
    end

    for _, player in ipairs(Players:GetPlayers()) do createESP(player) end
    Players.PlayerAdded:Connect(createESP)

    -- FOV Drawing
    local fovCircle = drawingWorks and (function()
        local circle = Drawing.new("Circle")
        circle.Color = LIGHT_BLUE
        circle.Thickness = 1
        circle.Transparency = 0.7
        circle.Radius = FOV_SIZE
        circle.NumSides = 60
        circle.Filled = false
        circle.ZIndex = 999
        return circle
    end)() or nil

    -- Target Acquisition
    local function getClosestHead()
        local character = LocalPlayer.Character
        if not character or not character:FindFirstChild("HumanoidRootPart") then return nil end

        local centerPos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        local closestHead = nil
        local closestScreenDist = FOV_SIZE

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                -- Skip Teammates
                if not (player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team) then
                    local head = player.Character:FindFirstChild("Head")
                    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
                    local hum = player.Character:FindFirstChildOfClass("Humanoid")

                    if head and rootPart and hum and hum.Health > 0 then
                        local distance = (rootPart.Position - character.HumanoidRootPart.Position).Magnitude
                        if distance <= MAX_DISTANCE then
                            local screenPoint, onScreen = Camera:WorldToViewportPoint(head.Position)
                            if onScreen then
                                local screenPos = Vector2.new(screenPoint.X, screenPoint.Y)
                                local dist = (screenPos - centerPos).Magnitude
                                if dist < closestScreenDist then
                                    -- Raycast Check for wall obstruction
                                    local ray = Ray.new(Camera.CFrame.Position, (head.Position - Camera.CFrame.Position).Unit * distance)
                                    local hit = workspace:FindPartOnWithIgnoreList(ray, {LocalPlayer.Character, player.Character})
                                    if not hit then
                                        closestScreenDist = dist
                                        closestHead = head
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        return closestHead
    end

    -- Aim Toggle Inputs
    UserInputService.InputBegan:Connect(function(input, gpe)
        if not gpe and input.UserInputType == AIM_KEY then
            isAiming = true
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == AIM_KEY then
            isAiming = false
        end
    end)

    -- Render Loop for FOV & Smooth Aimlock
    RunService.RenderStepped:Connect(function()
        if fovCircle then
            fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            fovCircle.Visible = true
        end

        if isAiming then
            local targetHead = getClosestHead()
            if targetHead then
                -- Basic Velocity Prediction
                local targetVel = targetHead.Parent:FindFirstChild("HumanoidRootPart") and targetHead.Parent.HumanoidRootPart.Velocity or Vector3.new(0, 0, 0)
                local predictedPos = targetHead.Position + (targetVel * 0.033)
                
                -- Smooth Interpolation to Target
                local targetCFrame = CFrame.new(Camera.CFrame.Position, predictedPos)
                Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, AIM_SMOOTHNESS)
            end
        end
    end)

    -- Bullet Modification Hook
    local success, BulletHandler = pcall(function()
        return require(game:GetService("ReplicatedStorage").ModuleScripts.GunModules.BulletHandler)
    end)

    if success and BulletHandler and BulletHandler.Fire then
        local oldFire = BulletHandler.Fire
        BulletHandler.Fire = function(p6)
            local targetHead = getClosestHead()
            if targetHead then
                p6.Direction = (targetHead.Position - p6.Origin).Unit
            end
            return oldFire(p6)
        end
    end
end

-- Initialize System
createKeySystem(initHub)

