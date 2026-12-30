--// Rubber Ducky Spawn
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

--// ============================================
-- CONFIG
--// ============================================
local CONFIG = {
    TOOL_NAME = "RubberRingTool",
    DUCKY_NAME = "RubberDuckyCommander",
    DUCKY_INSTANCE = "RubberDucky",
    SPAWN_DISTANCE = 3,
    COOLDOWN = 3,
}

--// ============================================
-- ACHAR A TOOL (Backpack + Character)
--// ============================================
local function findTool()
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        local tool = backpack:FindFirstChild(CONFIG.TOOL_NAME)
        if tool then return tool end
    end
    local char = player.Character
    if char then
        local tool = char:FindFirstChild(CONFIG.TOOL_NAME)
        if tool then return tool end
    end
    return nil
end

local function findDucky(tool)
    if not tool then return nil end
    local commander = tool:FindFirstChild(CONFIG.DUCKY_NAME)
    if not commander then return nil end
    return commander:FindFirstChild(CONFIG.DUCKY_INSTANCE)
end

--// ============================================
-- SPAWNAR DUCKY
--// ============================================
local function spawnDucky()
    local tool = findTool()
    if not tool then
        warn("[Ducky] ❌ Tool não encontrada")
        return
    end

    local ducky = findDucky(tool)
    if not ducky then
        warn("[Ducky] ❌ RubberDucky não encontrado")
        return
    end

    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        warn("[Ducky] ❌ HumanoidRootPart não encontrado")
        return
    end

    local spawnCFrame = hrp.CFrame + hrp.CFrame.LookVector * CONFIG.SPAWN_DISTANCE

    local ok, err = pcall(function()
        ducky:InvokeServer(nil, spawnCFrame)
    end)

    if not ok then
        warn("[Ducky] ❌ Erro: " .. tostring(err))
        return
    end

    print(string.format("[Ducky] 🦆 Spawnado (%.1f, %.1f, %.1f)",
        spawnCFrame.Position.X, spawnCFrame.Position.Y, spawnCFrame.Position.Z))
end

--// ============================================
-- GUI
--// ============================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RubberDuckyGui"
screenGui.Parent = CoreGui
screenGui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 90)
frame.Position = UDim2.new(0, 20, 0.5, -60)
frame.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

-- ============================================
-- TÍTULO
-- ============================================
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Text = "Rubber Ducky Spawn"
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

-- ============================================
-- BOTÃO SPAWNAR
-- ============================================
local applyBtn = Instance.new("TextButton")
applyBtn.Size = UDim2.new(1, -20, 0, 40)
applyBtn.Position = UDim2.new(0, 10, 0, 34)
applyBtn.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
applyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyBtn.Text = "Spawn"
applyBtn.Font = Enum.Font.GothamBold
applyBtn.TextSize = 13
applyBtn.BorderSizePixel = 0
applyBtn.AutoButtonColor = false
applyBtn.Parent = frame
Instance.new("UICorner", applyBtn).CornerRadius = UDim.new(0, 8)

applyBtn.MouseEnter:Connect(function()
    TweenService:Create(applyBtn, TweenInfo.new(0.15), {
        BackgroundColor3 = Color3.fromRGB(255, 200, 0)
    }):Play()
end)

applyBtn.MouseLeave:Connect(function()
    TweenService:Create(applyBtn, TweenInfo.new(0.15), {
        BackgroundColor3 = Color3.fromRGB(255, 200, 0)
    }):Play()
end)

-- ============================================
-- COOLDOWN ROBUSTO
-- ============================================
local lastUsed = 0

local function isOnCooldown()
    return (os.clock() - lastUsed) < CONFIG.COOLDOWN
end

local function getRemainingCooldown()
    local remaining = CONFIG.COOLDOWN - (os.clock() - lastUsed)
    if remaining < 0 then remaining = 0 end
    return remaining
end

local function updateButtonVisual()
    if isOnCooldown() then
        applyBtn.Text = string.format("⏳ %.2fs", getRemainingCooldown())
        applyBtn.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
    else
        applyBtn.Text = "Spawn"
        applyBtn.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
    end
end

task.spawn(function()
    while true do
        if isOnCooldown() then
            updateButtonVisual()
            task.wait(0.05)
        else
            if applyBtn.Text ~= "Spawn)" then
                updateButtonVisual()
            end
            task.wait(0.1)
        end
    end
end)

-- ============================================
-- CLIQUE
-- ============================================
applyBtn.MouseButton1Click:Connect(function()
    if isOnCooldown() then return end

    -- Flash visual
    TweenService:Create(applyBtn, TweenInfo.new(0.08), {
        BackgroundColor3 = Color3.fromRGB(255, 200, 0)
    }):Play()
    task.delay(0.08, function()
        TweenService:Create(applyBtn, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(255, 200, 0)
        }):Play()
    end)

    lastUsed = os.clock()
    spawnDucky()
    updateButtonVisual()
end)

print("✅ Rubber Ducky Spawner carregado (visual Shark Impulse)")
