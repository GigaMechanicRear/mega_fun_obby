--[[
    Mega Fun Obby Hub | Rayfield UI
    Auto Complete Stage / Noclip / Infinite Jump / Speed / Teleport to Checkpoint
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

local Window = Rayfield:CreateWindow({
    Name = "Mega Fun Obby Hub",
    LoadingTitle = "NightmareHub",
    LoadingSubtitle = "Enjoy!",
    Theme = "Default",
    ConfigurationSaving = { Enabled = false }
})

local State = {
    AutoComplete = false,
    AutoDelay = 1.0,
    Noclip = false,
    InfJump = false,
    SpeedEnabled = false,
    WalkSpeed = 16,
    TeleportStage = 1,
}

-- ================= Helpers =================
local function getRoot()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hrp and hum and hum.Health > 0 then return hrp, hum end
    return nil
end

-- current stage from leaderstats (Mega Fun Obby stores it as "Stage")
local function getCurrentStage()
    local ok, stage = pcall(function()
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        if ls then
            local s = ls:FindFirstChild("Stage") or ls:FindFirstChild("Level") or ls:FindFirstChild("Checkpoint")
            if s then return s.Value end
        end
        return nil
    end)
    return (ok and stage) or 0
end

-- find checkpoint part in workspace by stage number.
-- checkpoints are usually parts named after the number ("1", "2"...) inside
-- a Checkpoints/Stages folder, or named "Checkpoint<N>" / "Stage<N>".
local function findCheckpoint(num)
    local numStr = tostring(num)
    local containers = {}
    for _, name in ipairs({"Checkpoints", "CheckPoints", "Stages", "Obby"}) do
        local f = workspace:FindFirstChild(name)
        if f then table.insert(containers, f) end
    end
    table.insert(containers, workspace)

    for _, container in ipairs(containers) do
        for _, obj in ipairs(container:GetChildren()) do
            if obj:IsA("BasePart") or obj:IsA("Model") then
                local n = obj.Name
                if n == numStr
                    or n == "Checkpoint" .. numStr
                    or n == "Stage" .. numStr
                    or n == "Checkpoint " .. numStr
                    or n == "Stage " .. numStr then
                    if obj:IsA("Model") then
                        return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                    end
                    return obj
                end
            end
        end
    end
    return nil
end

local function teleportToStage(num)
    local hrp = getRoot()
    if not hrp then return false end
    local cp = findCheckpoint(num)
    if not cp then return false end
    local ok = pcall(function()
        hrp.CFrame = cp.CFrame + Vector3.new(0, 4, 0)
    end)
    return ok
end

-- ================= Auto Complete Stage =================
task.spawn(function()
    while true do
        if State.AutoComplete then
            local current = getCurrentStage()
            local nextStage = current + 1
            local ok = pcall(teleportToStage, nextStage)
            if not ok or not findCheckpoint(nextStage) then
                -- reached the end or checkpoint not streamed in yet; small backoff
                task.wait(2)
            end
            task.wait(State.AutoDelay)
        else
            task.wait(0.3)
        end
    end
end)

-- ================= Noclip =================
RunService.Stepped:Connect(function()
    if State.Noclip then
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- ================= Infinite Jump =================
UserInputService.JumpRequest:Connect(function()
    if State.InfJump then
        local _, hum = getRoot()
        if hum then
            pcall(function()
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end)
        end
    end
end)

-- ================= Speed =================
RunService.Heartbeat:Connect(function()
    if State.SpeedEnabled then
        local _, hum = getRoot()
        if hum and hum.WalkSpeed ~= State.WalkSpeed then
            hum.WalkSpeed = State.WalkSpeed
        end
    end
end)

-- ================= UI =================
local MainTab = Window:CreateTab("Main", 4483362458)

MainTab:CreateToggle({
    Name = "Auto Complete Stage",
    CurrentValue = false,
    Callback = function(Value) State.AutoComplete = Value end
})

MainTab:CreateSlider({
    Name = "Auto Complete Delay (s)",
    Range = {0.2, 5},
    Increment = 0.1,
    CurrentValue = 1,
    Callback = function(Value) State.AutoDelay = Value end
})

local PlayerTab = Window:CreateTab("Player", 4483362458)

PlayerTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Callback = function(Value)
        State.Noclip = Value
        if not Value then
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                        part.CanCollide = true
                    end
                end
            end
        end
    end
})

PlayerTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Callback = function(Value) State.InfJump = Value end
})

PlayerTab:CreateToggle({
    Name = "Speed Hack",
    CurrentValue = false,
    Callback = function(Value)
        State.SpeedEnabled = Value
        if not Value then
            local _, hum = getRoot()
            if hum then hum.WalkSpeed = 16 end
        end
    end
})

PlayerTab:CreateSlider({
    Name = "Walk Speed",
    Range = {16, 150},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(Value) State.WalkSpeed = Value end
})

local TeleportTab = Window:CreateTab("Teleport", 4483362458)

TeleportTab:CreateSlider({
    Name = "Stage Number",
    Range = {1, 1000},
    Increment = 1,
    CurrentValue = 1,
    Callback = function(Value) State.TeleportStage = Value end
})

TeleportTab:CreateInput({
    Name = "Stage Number (manual)",
    PlaceholderText = "e.g. 250",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        local n = tonumber(Text)
        if n and n >= 1 then State.TeleportStage = math.floor(n) end
    end
})

TeleportTab:CreateButton({
    Name = "Teleport to Stage",
    Callback = function()
        local ok = teleportToStage(State.TeleportStage)
        Rayfield:Notify({
            Title = "Teleport",
            Content = ok and ("Teleported to stage " .. State.TeleportStage)
                or ("Checkpoint " .. State.TeleportStage .. " not found"),
            Duration = 3
        })
    end
})

TeleportTab:CreateButton({
    Name = "Teleport to Next Stage",
    Callback = function()
        teleportToStage(getCurrentStage() + 1)
    end
})

-- Anti AFK
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

Rayfield:Notify({Title = "Mega Fun Obby Hub", Content = "Loaded successfully!", Duration = 4})
