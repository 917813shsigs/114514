local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")

local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

local BLACKHOLE_RANGE = 100000000

local Folder = Instance.new("Folder", Workspace)
local Part = Instance.new("Part", Folder)
local Attachment1 = Instance.new("Attachment", Part)
Part.Anchored = true
Part.CanCollide = false
Part.Transparency = 1

if not getgenv().Network then
    getgenv().Network = {
        BaseParts = {},
        Velocity = Vector3.new(14.46262424,14.46262424,14.46262424)
    }

    Network.RetainPart = function(Part)
        if typeof(Part) == "Instance" and Part:IsA("BasePart") and Part:IsDescendantOf(Workspace) then
            table.insert(Network.BaseParts, Part)
            Part.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)
            Part.CanCollide = false
        end
    end

    local function EnablePartControl()
        LocalPlayer.ReplicationFocus = Workspace
        RunService.Heartbeat:Connect(function()
            pcall(function() sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge) end)
            for _, Part in pairs(Network.BaseParts) do
                if Part:IsDescendantOf(Workspace) then
                    Part.Velocity = Network.Velocity
                end
            end
        end)
    end

    EnablePartControl()
end

local function ForcePart(v)
    if v:IsA("BasePart") and not v.Anchored 
       and not v:IsDescendantOf(character)
       and v.Name ~= "Handle"
       and (v.Position - humanoidRootPart.Position).Magnitude < BLACKHOLE_RANGE
    then
        for _, x in next, v:GetChildren() do
            if x:IsA("BodyAngularVelocity") or x:IsA("BodyForce") or x:IsA("BodyGyro") or x:IsA("BodyPosition") or x:IsA("BodyThrust") or x:IsA("BodyVelocity") or x:IsA("RocketPropulsion") then
                x:Destroy()
            end
        end
        if v:FindFirstChild("Attachment") then v:FindFirstChild("Attachment"):Destroy() end
        if v:FindFirstChild("AlignPosition") then v:FindFirstChild("AlignPosition"):Destroy() end
        if v:FindFirstChild("Torque") then v:FindFirstChild("Torque"):Destroy() end
        
        v.CanCollide = false
        local Torque = Instance.new("Torque", v)
        Torque.Torque = Vector3.new(100000,100000,100000)
        local AlignPosition = Instance.new("AlignPosition", v)
        local Attachment2 = Instance.new("Attachment", v)
        
        Torque.Attachment0 = Attachment2
        AlignPosition.MaxForce = 9999999999999999
        AlignPosition.MaxVelocity = math.huge
        AlignPosition.Responsiveness = 200
        AlignPosition.Attachment0 = Attachment2
        AlignPosition.Attachment1 = Attachment1

        Network.RetainPart(v)
    end
end

local blackHoleActive = false
local blackHoleConnection = nil
local updateConnection = nil

local function toggleBlackHole()
    blackHoleActive = not blackHoleActive
    if blackHoleActive then
        for _, v in next, Workspace:GetDescendants() do
            ForcePart(v)
        end

        if blackHoleConnection then blackHoleConnection:Disconnect() end
        blackHoleConnection = Workspace.DescendantAdded:Connect(function(v)
            if blackHoleActive then
                ForcePart(v)
            end
        end)

        if updateConnection then updateConnection:Disconnect() end
        updateConnection = RunService.RenderStepped:Connect(function()
            if blackHoleActive then
                Attachment1.WorldCFrame = humanoidRootPart.CFrame * CFrame.new(0, 0, -8)
            end
        end)
    else
        if blackHoleConnection then blackHoleConnection:Disconnect() end
        if updateConnection then updateConnection:Disconnect() end
    end
end

-- 全新UI
local function createModernUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BlackHoleUI"
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = LocalPlayer.PlayerGui

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 260, 0, 120)
    mainFrame.Position = UDim2.new(0.5, -130, 0.5, -60)
    mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    mainFrame.BackgroundTransparency = 0.15
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Parent = screenGui

    -- 圆角
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = mainFrame

    -- 阴影
    local shadow = Instance.new("UIShadow")
    shadow.Parent = mainFrame

    -- 标题
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "⚫ 黑洞控制器"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame

    -- 开关按钮
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 100, 0, 40)
    toggleBtn.Position = UDim2.new(0.5, -110, 0.5, -10)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 200)
    toggleBtn.Text = "开启"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.TextScaled = true
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.BorderSizePixel = 0
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = toggleBtn
    toggleBtn.Parent = mainFrame

    -- 销毁按钮
    local destroyBtn = Instance.new("TextButton")
    destroyBtn.Size = UDim2.new(0, 100, 0, 40)
    destroyBtn.Position = UDim2.new(0.5, 10, 0.5, -10)
    destroyBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    destroyBtn.Text = "销毁UI"
    destroyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    destroyBtn.TextScaled = true
    destroyBtn.Font = Enum.Font.GothamBold
    destroyBtn.BorderSizePixel = 0
    local btnCorner2 = Instance.new("UICorner")
    btnCorner2.CornerRadius = UDim.new(0, 8)
    btnCorner2.Parent = destroyBtn
    destroyBtn.Parent = mainFrame

    -- 拖动功能
    local dragging = false
    local dragInput, dragStart, frameStart

    local function updateDrag(input)
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            frameStart.X.Scale,
            frameStart.X.Offset + delta.X,
            frameStart.Y.Scale,
            frameStart.Y.Offset + delta.Y
        )
    end

    mainFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            frameStart = mainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    mainFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            updateDrag(input)
        end
    end)

    -- 按钮逻辑
    toggleBtn.MouseButton1Click:Connect(function()
        toggleBlackHole()
        toggleBtn.Text = blackHoleActive and "关闭" or "开启"
        toggleBtn.BackgroundColor3 = blackHoleActive and Color3.fromRGB(200, 80, 80) or Color3.fromRGB(80, 80, 200)
    end)

    destroyBtn.MouseButton1Click:Connect(function()
        if blackHoleActive then
            toggleBlackHole()  -- 先关闭黑洞
        end
        screenGui:Destroy()
    end)
end

createModernUI()