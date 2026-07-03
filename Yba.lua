local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")

local Settings = {
    AutoTWOH = { Enabled = false },
    AutoMiH = { Enabled = false },
    ESP = { Enabled = true }
}

-- НАДЕЖНЫЙ ПОИСК REMOTE ДЛЯ АТАКИ
local function findAttackRemote()
    local remoteNames = {"AttackRemote", "Attack", "M1Remote", "Combat"}
    for _, name in ipairs(remoteNames) do
        local remote = ReplicatedStorage:FindFirstChild(name)
        if remote then return remote end
        remote = workspace:FindFirstChild(name)
        if remote then return remote end
    end

    -- Если ничего не нашли, пробуем перебрать все ReplicatedStorage
    for _, v in ipairs(ReplicatedStorage:GetChildren()) do
        if v:IsA("RemoteEvent") then
            return v
        end
    end
    return nil
end

local attackRemote = findAttackRemote()

-- ПОИСК DIO (БОЛЕЕ ГИБКИЙ)
local function findDIO()
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            local name = v.Name:lower()
            if name:find("dio") or name:find("heaven") or name:find("deo") then
                if v.Humanoid.Health > 0 then
                    return v
                end
            end
        end
    end
    return nil
end

-- АТАКА (БОЛЕЕ ПРИДИРЧИВАЯ)
local function attackTarget(target)
    if not target or not attackRemote then return end

    local hrp = target:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    -- Подходим к цели
    local tween = TweenService:Create(rootPart, TweenInfo.new(0.5), { CFrame = CFrame.new(hrp.Position + Vector3.new(0, 0, 5)) })
    tween:Play()
    task.wait(0.6)

    -- Пытаемся атаковать правильно
    local success = false
    local attacks = {"M1", "Click", "Attack"}

    pcall(function()
        -- Вариант 1: просто FireServer без аргументов
        attackRemote:FireServer()
        success = true
    end)

    if not success then
        pcall(function()
            -- Вариант 2: с аргументом "Attack"
            attackRemote:FireServer("Attack")
            success = true
        end)
    end

    if not success then
        pcall(function()
            -- Вариант 3: с аргументом "M1"
            attackRemote:FireServer("M1")
            success = true
        end)
    end

    -- Если ничего не сработало, пробуем нажать левую кнопку мыши (имитация)
    if not success then
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end

    task.wait(0.3)
end

-- ... (GUI и циклы остаются без изменений, как у тебя в скрипте) ...

-- Для циклов используй тот же код, но с вызовом attackTarget
-- Пример цикла для Auto TWOH:
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoTWOH.Enabled then
            local dio = findDIO()
            if dio then
                attackTarget(dio)
            else
                -- Если DIO не найден, делаем рандомное перемещение
                local randomPos = Vector3.new(math.random(-50, 50), 0, math.random(-50, 50))
                rootPart.CFrame = CFrame.new(randomPos)
            end
        end
    end
end)
