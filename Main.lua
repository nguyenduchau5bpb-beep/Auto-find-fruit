-- [[ CẤU HÌNH SCRIPT (GETGENV) ]]
repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer

getgenv().Team = "Marines"        -- Tự động chọn phe Hải quân
getgenv().team = "Marines"        -- Đồng bộ biến team Hải quân
getgenv().Hide_Menu = false      -- Hiển thị menu script
getgenv().Auto_Execute = true     -- Bật tự động chạy lại khi đổi server

-- [[ MRGHOST ENGINE - ANTI-AFK & AUTO-REJOIN GOD EDITION (PRO MAX) ]]
local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer

-- Notification
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "👻 GHOST PRO MAX LOADED",
        Text = "Chế độ Treo Máy Thần Thánh & Tiết Kiệm Phần Cứng đã bật!",
        Duration = 7
    })
end)

-- 1. HOOK METATABLE: Chống các Script Local của Game tự động Kick
local oldNamecall
if hookmetamethod then
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if not checkcaller() and (method == "Kick" or method == "kick") then
            print("[MrGhost Pro Max] Đã chặn yêu cầu Kick từ Game!")
            return nil
        end
        return oldNamecall(self, ...)
    end))
end

-- 2. DISABLE CONNECTIONS: Ngắt hoàn toàn sự kiện Idled gốc của Roblox
if getconnections then
    for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
        if conn.Disable then conn:Disable() elseif conn.Disconnect then conn:Disconnect() end
    end
end

-- 3. HARDWARE & GPU SAVER: Treo đêm mát máy (Tắt Render 3D & Giảm FPS khi tab ra ngoài)
local originalFps = 60
pcall(function()
    UserInputService.WindowFocused:Connect(function()
        RunService:Set3dRenderingEnabled(true)
        if setfpscap then setfpscap(originalFps) end
    end)

    UserInputService.WindowFocusReleased:Connect(function()
        RunService:Set3dRenderingEnabled(false) -- Tắt đồ họa 3D khi tab ra ngoài -> GPU về 0%
        if setfpscap then setfpscap(15) end       -- Hạ FPS xuống 15
    end)
end)

-- 4. MULTI-LAYER INPUT INJECTION: Giả lập thao tác ngẫu nhiên
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new(0, 0))
end)

task.spawn(function()
    while task.wait(math.random(10, 20)) do
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.RightShift, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.RightShift, false, game)

            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.new(10, 10), workspace.CurrentCamera.CFrame)
            task.wait(0.02)
            VirtualUser:Button2Up(Vector2.new(10, 10), workspace.CurrentCamera.CFrame)
        end)
    end
end)

-- 5. ULTIMATE AUTO-REJOIN: Tự động kết nối lại khi văng game
local function safeRejoin()
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "🚨 Mất Kết Nối!",
            Text = "Đang tự động kết nối lại Server sau 3 giây...",
            Duration = 10
        })
    end)
    task.wait(3)
    if #Players:GetPlayers() <= 1 then
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    else
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end
end

local promptOverlay = CoreGui:FindFirstChild("RobloxPromptGui") and CoreGui.RobloxPromptGui:FindFirstChild("promptOverlay")
if promptOverlay then
    promptOverlay.ChildAdded:Connect(function(child)
        if child.Name == "ErrorPrompt" then
            safeRejoin()
        end
    end)
end

GuiService.ErrorMessageChanged:Connect(function(errorMessage)
    if errorMessage and #errorMessage > 0 then
        safeRejoin()
    end
end)

-- 6. AUTO GARBAGE COLLECTOR & RAM CLEANER: Dọn dẹp RAM liên tục
task.spawn(function()
    while task.wait(180) do
        collectgarbage("collect")
    end
end)

print("[MrGhost PRO MAX] GOD EDITION ENGINE LOADED SUCCESSFULLY!")

-- [[ SCRIPT AUTO FIND FRUIT - MRGHOST HUB VIP ]]
local SeaIDs = {
    [1] = {2753915549, 85211729168715},
    [2] = {4442272183, 79091703265657},
    [3] = {7449423635, 100117331123089},
    [4] = {73902483975735},
}
local SeaNames = {[1]="Main", [2]="Dressrosa", [3]="Zou", [4]="NewSea"}

local function GetCurrentSea()
    local placeId = game.PlaceId
    for sea, ids in pairs(SeaIDs) do
        for _, id in ipairs(ids) do
            if placeId == id then return sea end
        end
    end
    return 0
end

local Settings = {
    StoreF_Save = true,
    DesiredTeam = getgenv().Team or "Marines",
    MaxBringAttempts = 10,
    BringDistance = 60,
    AutoHop = true,
    HopDelay = 20,
    UseBypassTeleport = true,
    Noclip = true,
    TeleportSpeed = 350,
    CollectDistance = 8,
    AutoSwitchSea = false,
    SwitchSeaDelay = 300,
    TargetSea = 3,
    AutoReconnect = true,
}

if _G.SaveData then
    for key, value in pairs(_G.SaveData) do
        if Settings[key] ~= nil then
            Settings[key] = value
        end
    end
end

_G.StoreF = Settings.StoreF_Save
_G.MaxBringAttempts = Settings.MaxBringAttempts

local function SaveSettings()
    _G.SaveData = _G.SaveData or {}
    for key, value in pairs(Settings) do
        _G.SaveData[key] = value
    end
end

_G.SetConfig = function(key, value)
    if Settings[key] ~= nil then
        Settings[key] = value
        if key == "StoreF_Save" then
            _G.StoreF = value
        elseif key == "MaxBringAttempts" then
            _G.MaxBringAttempts = value
        end
        SaveSettings()
        print("[Config] Đã cập nhật", key, "=", value)
        return true
    else
        warn("[Config] Không tìm thấy key:", key)
        return false
    end
end

_G.GetConfig = function(key)
    return Settings[key]
end

local function createDynamicIsland()
    local player = Players.LocalPlayer
    local playerGui = player:FindFirstChild("PlayerGui")
    if not playerGui then
        playerGui = Instance.new("ScreenGui")
        playerGui.Parent = player
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "DynamicIslandGui"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = playerGui

    local island = Instance.new("Frame")
    island.Name = "Island"
    island.AnchorPoint = Vector2.new(0.5, 0)
    island.Position = UDim2.new(0.5, 0, 0, 10)
    island.Size = UDim2.new(0, 36, 0, 36)
    island.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    island.BackgroundTransparency = 0.2
    island.BorderSizePixel = 0
    island.ClipsDescendants = true
    island.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = island

    local COLOR_IDLE = Color3.fromRGB(255, 69, 58)
    local COLOR_ACTIVE = Color3.fromRGB(52, 199, 89)

    local dot = Instance.new("Frame")
    dot.Name = "StatusDot"
    dot.AnchorPoint = Vector2.new(0, 0.5)
    dot.Position = UDim2.new(0, 13, 0.5, 0)
    dot.Size = UDim2.new(0, 10, 0, 10)
    dot.BackgroundColor3 = COLOR_IDLE
    dot.BorderSizePixel = 0
    dot.Parent = island
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    local label = Instance.new("TextLabel")
    label.Name = "StatusLabel"
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -45, 1, 0)
    label.Position = UDim2.new(0, 31, 0, 0)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 16
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextTransparency = 1
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = ""
    label.Parent = island

    local COMPACT_SIZE = UDim2.new(0, 36, 0, 36)
    local COMPACT_RADIUS = UDim.new(1, 0)
    local EXPANDED_HEIGHT = 36
    local EXPANDED_RADIUS = UDim.new(0, 18)
    local HORIZONTAL_PADDING = 64
    local MIN_WIDTH = 150

    local isAnimating = false

    local function getExpandedSize(text)
        local textSize = TextService:GetTextSize(
            text, label.TextSize, label.Font, Vector2.new(1000, EXPANDED_HEIGHT)
        )
        local width = math.max(textSize.X + HORIZONTAL_PADDING, MIN_WIDTH)
        return UDim2.new(0, width, 0, EXPANDED_HEIGHT)
    end

    local function popStatus(text, holdTime)
        holdTime = holdTime or 1.5
        if isAnimating then return end
        isAnimating = true

        label.Text = text
        local expandedSize = getExpandedSize(text)

        TweenService:Create(island, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = expandedSize,
        }):Play()
        TweenService:Create(corner, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            CornerRadius = EXPANDED_RADIUS,
        }):Play()

        task.wait(0.15)
        TweenService:Create(label, TweenInfo.new(0.2), { TextTransparency = 0 }):Play()
        TweenService:Create(dot, TweenInfo.new(0.2), { BackgroundColor3 = COLOR_ACTIVE }):Play()

        task.wait(0.2)
        task.wait(holdTime)

        TweenService:Create(label, TweenInfo.new(0.15), { TextTransparency = 1 }):Play()
        TweenService:Create(dot, TweenInfo.new(0.15), { BackgroundColor3 = COLOR_IDLE }):Play()
        task.wait(0.1)

        TweenService:Create(island, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = COMPACT_SIZE,
        }):Play()
        TweenService:Create(corner, TweenInfo.new(0.3), {
            CornerRadius = COMPACT_RADIUS,
        }):Play()

        task.wait(0.3)
        label.Text = ""
        isAnimating = false
    end

    _G.popStatus = popStatus
    _G.islandUI = island
    return popStatus
end

local popStatus = createDynamicIsland()
if not popStatus then
    popStatus = function(text, hold) print("[mrghost hub VIP]", text) end
end

local function GetCommF()
    if ReplicatedStorage:FindFirstChild("CommF_") then
        return ReplicatedStorage:FindFirstChild("CommF_")
    elseif ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_") then
        return ReplicatedStorage.Remotes:FindFirstChild("CommF_")
    end
    return nil
end

local function Convert_CFrame(x)
    if not x then return nil end
    if typeof(x) == "Vector3" then return CFrame.new(x) end
    if typeof(x) == "CFrame" then return x end
    if typeof(x) == "Model" then return x:GetPivot() end
    if x:IsA("BasePart") then return x.CFrame end
    return nil
end

local function GetDistance(pos1, pos2, noY)
    local character = LocalPlayer.Character
    if not character then return 9e9 end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return 9e9 end
    local p1 = Convert_CFrame(pos1)
    local p2 = Convert_CFrame(pos2 or root)
    if not p1 or not p2 then return 9e9 end
    if noY then
        return (Vector3.new(p1.X, 0, p1.Z) - Vector3.new(p2.X, 0, p2.Z)).Magnitude
    end
    return (p1.Position - p2.Position).Magnitude
end

local function InArea(pos)
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    if not worldOrigin or not worldOrigin:FindFirstChild("Locations") then return nil end
    local posVec = typeof(pos) == "CFrame" and pos.Position or pos
    local best, bestScale = nil, 0
    for _, v in ipairs(worldOrigin.Locations:GetChildren()) do
        if v:FindFirstChild("Mesh") then
            local dist = (posVec - v.Position).Magnitude
            if dist <= (v.Mesh.Scale.X / 2) + 500 then
                if v.Mesh.Scale.X > bestScale then
                    bestScale = v.Mesh.Scale.X
                    best = v
                end
            end
        end
    end
    return best
end

local function GetSpawnPoint(pos)
    local spawns = Workspace:FindFirstChild("_WorldOrigin") and
                   Workspace._WorldOrigin:FindFirstChild("PlayerSpawns") and
                   Workspace._WorldOrigin.PlayerSpawns:FindFirstChild(LocalPlayer.Team and LocalPlayer.Team.Name or Settings.DesiredTeam)
    if not spawns then return nil end
    local posVec = typeof(pos) == "CFrame" and pos.Position or pos
    for _, v in ipairs(spawns:GetChildren()) do
        if v:FindFirstChild("Part") and (v.Part.Position - posVec).Magnitude <= 2500 then
            return v
        end
    end
    return nil
end

local function CheckItem(itemName)
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and (tool.Name == itemName or string.find(tool.Name, itemName)) then
                return tool
            end
        end
    end
    local char = LocalPlayer.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and (tool.Name == itemName or string.find(tool.Name, itemName)) then
                return tool
            end
        end
    end
    return false
end

local function CheckLegendaryItems()
    return CheckItem("God's Chalice") or CheckItem("Fist of Darkness") or
           CheckItem("Sweet Chalice") or CheckItem("Hallow Essence") or CheckItem("Flower1")
end

local function CanBypassTeleport(targetPos)
    if not Settings.UseBypassTeleport then return false end
    local area = InArea(targetPos)
    if not area then return false end
    local areaName = area.Name
    if areaName:find("Dimension") or areaName:find("Submerged") or areaName == "Sealed Cavern" or areaName:lower():find("under") then
        return false
    end
    if CheckLegendaryItems() then return false end
    local data = LocalPlayer:FindFirstChild("Data")
    local lso = data and data:FindFirstChild("LastSpawnPoint")
    if lso and lso.Value == "SubmergedIsland" then return false end
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    if (Convert_CFrame(targetPos).Position - hrp.Position).Magnitude <= 3500 then return false end
    return true
end

local function GetBypassCFrame(targetPos)
    local bestVal, bestSpawn = math.huge, nil
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local spawns = Workspace:FindFirstChild("_WorldOrigin") and
                   Workspace._WorldOrigin:FindFirstChild("PlayerSpawns") and
                   Workspace._WorldOrigin.PlayerSpawns:FindFirstChild(LocalPlayer.Team and LocalPlayer.Team.Name or Settings.DesiredTeam)
    if not spawns then return nil end
    local currentSpawn = GetSpawnPoint(hrp)
    local targetVec = Convert_CFrame(targetPos).Position
    for _, v in ipairs(spawns:GetChildren()) do
        if v:FindFirstChild("Part") then
            local spawnPoint = GetSpawnPoint(v.Part)
            if spawnPoint ~= currentSpawn then
                local distToTarget = (v.Part.Position - targetVec).Magnitude
                local distToPlayer = (v.Part.Position - hrp.Position).Magnitude
                if distToTarget < bestVal and distToPlayer <= 10000 then
                    bestVal = distToTarget
                    bestSpawn = v
                end
            end
        end
    end
    return bestSpawn
end

local function BypassTP(targetPos)
    if not CanBypassTeleport(targetPos) then return false end
    local targetSpawn = GetBypassCFrame(targetPos)
    if not targetSpawn then return false end
    local char = LocalPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local commF = GetCommF()
    if commF then
        pcall(function()
            char.LastSpawnPoint.Disabled = true
            commF:InvokeServer("SetLastSpawnPoint", targetSpawn.Name)
            commF:InvokeServer("SetSpawnPoint")
        end)
    end
    char:PivotTo(targetSpawn.Part.CFrame)
    hum:ChangeState(15)
    local start = tick()
    repeat
        task.wait()
    until (LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") and
           LocalPlayer.Character.Humanoid.Health > 0) or tick() - start > 5
    return true
end

local tweenInstance = nil
local tweenDebounce = false

function TP(targetPos)
    if tweenDebounce then return end
    local target = Convert_CFrame(targetPos)
    if not target then return end
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local distance = GetDistance(target, root, true)

    if distance >= 5000 then
        local bypassed = BypassTP(target)
        if bypassed then
            task.wait(0.5)
            return
        end
    end

    if tweenInstance then
        pcall(function() tweenInstance:Cancel() end)
        tweenInstance = nil
    end

    local noclipCon
    if Settings.Noclip then
        noclipCon = RunService.Stepped:Connect(function()
            if char and char.Parent then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end)
    end

    local bv = root:FindFirstChild("TweenBV")
    if not bv then
        bv = Instance.new("BodyVelocity")
        bv.Name = "TweenBV"
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Velocity = Vector3.zero
        bv.Parent = root
    end

    local speed = math.clamp(distance / Settings.TeleportSpeed, 0.1, 10)
    tweenInstance = TweenService:Create(root, TweenInfo.new(speed, Enum.EasingStyle.Linear), {
        CFrame = target
    })
    tweenInstance:Play()
    tweenInstance.Completed:Wait()

    if noclipCon then noclipCon:Disconnect() end
    pcall(function()
        if root:FindFirstChild("TweenBV") then root.TweenBV:Destroy() end
        if Settings.Noclip then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end)
    tweenInstance = nil
end

local function TeleportToSea(seaIndex)
    if seaIndex == GetCurrentSea() then return true end
    local name = SeaNames[seaIndex]
    if not name then return false end
    local commF = GetCommF()
    if not commF then return false end
    local success = pcall(function()
        commF:InvokeServer("Travel" .. name)
    end)
    if success then
        popStatus("Traveling to " .. name .. "...", 1.5)
        task.wait(5)
    end
    return success
end

local function runMainScript()
    print("mrghost hub VIP LOADED!")
    popStatus("mrghost hub VIP Loaded", 1.5)

    local player = Players.LocalPlayer

    local function Store(tool)
        if not tool or not tool:IsA("Tool") then return false end
        local eatRemote = tool:FindFirstChild("EatRemote", true)
        if not eatRemote then return false end
        local success = false
        pcall(function()
            local commF = GetCommF()
            if commF and commF:IsA("RemoteFunction") then
                local originalName = eatRemote.Parent:GetAttribute("OriginalName")
                if originalName then
                    commF:InvokeServer("StoreFruit", originalName, tool)
                    success = true
                end
            end
        end)
        return success
    end

    local function BringFruit(fruit)
        if not fruit then return false end
        local character = player.Character
        if not character then return false end
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if not rootPart then return false end
        local handle = fruit:FindFirstChild("Handle")
        if not handle or not handle:IsA("BasePart") then return false end
        if fruit.Parent ~= Workspace then return false end
        local distance = (rootPart.Position - handle.Position).Magnitude
        if distance > Settings.BringDistance then return false end
        local brought = false

        pcall(function()
            local bringRemote = ReplicatedStorage:FindFirstChild("BringFruit") or
                               ReplicatedStorage:FindFirstChild("FruitBring") or
                               ReplicatedStorage:FindFirstChild("GrabFruit") or
                               ReplicatedStorage:FindFirstChild("CollectFruit")
            if bringRemote then
                if bringRemote:IsA("RemoteEvent") then
                    bringRemote:FireServer(fruit)
                elseif bringRemote:IsA("RemoteFunction") then
                    bringRemote:InvokeServer(fruit)
                end
                brought = true
            end
        end)

        if not brought then
            pcall(function()
                local commF = GetCommF()
                if commF and commF:IsA("RemoteFunction") then
                    commF:InvokeServer("BringFruit", fruit)
                    brought = true
                end
            end)
        end

        if not brought then
            pcall(function()
                if distance < 40 then
                    local newPos = rootPart.Position + Vector3.new(0, 1, 3)
                    handle.Position = newPos
                    if fruit:IsA("Model") and fruit.PrimaryPart then
                        fruit:SetPrimaryPartCFrame(CFrame.new(newPos))
                    end
                    if fruit:IsA("Tool") then
                        local humanoid = character:FindFirstChildOfClass("Humanoid")
                        if humanoid then
                            humanoid:EquipTool(fruit)
                            task.wait(0.05)
                            humanoid:UnequipTool(fruit)
                        end
                    end
                    brought = true
                end
            end)
        end

        if not brought then
            pcall(function()
                local clickDetector = handle:FindFirstChildOfClass("ClickDetector")
                if clickDetector then
                    clickDetector:FireClick(character)
                    brought = true
                end
            end)
        end

        return brought
    end

    local function CollectFruit(fruit)
        if not fruit then return false end
        local character = player.Character
        if not character then return false end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return false end
        local handle = fruit:FindFirstChild("Handle")
        if not handle or not handle:IsA("BasePart") then return false end
        if fruit.Parent ~= Workspace then return false end
        local collected = false

        pcall(function()
            local clickDetector = handle:FindFirstChildOfClass("ClickDetector")
            if clickDetector then
                clickDetector:FireClick(character)
                collected = true
            end
        end)

        if not collected then
            pcall(function()
                if fruit:IsA("Tool") then
                    humanoid:EquipTool(fruit)
                    task.wait(0.05)
                    humanoid:UnequipTool(fruit)
                    collected = true
                elseif fruit:IsA("Model") then
                    for _, child in ipairs(fruit:GetChildren()) do
                        if child:IsA("Tool") then
                            humanoid:EquipTool(child)
                            task.wait(0.05)
                            humanoid:UnequipTool(child)
                            collected = true
                            break
                        end
                    end
                end
            end)
        end

        if not collected then
            pcall(function()
                local collectRemote = ReplicatedStorage:FindFirstChild("CollectFruit") or
                                     ReplicatedStorage:FindFirstChild("FruitCollect") or
                                     ReplicatedStorage:FindFirstChild("PickupFruit") or
                                     ReplicatedStorage:FindFirstChild("GrabFruit")
                if collectRemote then
                    if collectRemote:IsA("RemoteEvent") then
                        collectRemote:FireServer(fruit)
                    elseif collectRemote:IsA("RemoteFunction") then
                        collectRemote:InvokeServer(fruit)
                    end
                    collected = true
                end
            end)
        end

        if not collected then
            pcall(function()
                local commF = GetCommF()
                if commF and commF:IsA("RemoteFunction") then
                    commF:InvokeServer("CollectFruit", fruit)
                    collected = true
                end
            end)
        end

        return collected
    end

    local function AutoJoinTeam()
        local desiredTeam = Settings.DesiredTeam
        if player.Team and player.Team.Name == desiredTeam then
            return true
        end
        local success = false
        pcall(function()
            local commF = GetCommF()
            if commF and commF:IsA("RemoteFunction") then
                commF:InvokeServer("SetTeam", desiredTeam)
                success = true
                popStatus("Joined team: " .. desiredTeam, 1.5)
            else
                local teamRemote = ReplicatedStorage:FindFirstChild("TeamSelect") or
                                  ReplicatedStorage:FindFirstChild("Team")
                if teamRemote then
                    if teamRemote:IsA("RemoteFunction") then
                        teamRemote:InvokeServer(desiredTeam)
                    elseif teamRemote:IsA("RemoteEvent") then
                        teamRemote:FireServer(desiredTeam)
                    end
                    success = true
                    popStatus("Joined team: " .. desiredTeam, 1.5)
                end
            end
        end)
        task.wait(1)
        return success
    end

    local function TeleportTo(position)
        TP(position)
        return true
    end

    local function AddLabel(part)
        pcall(function()
            if part:FindFirstChild("BillboardGui") then
                return
            end
            local billboard = Instance.new("BillboardGui")
            billboard.Name = "BillboardGui"
            billboard.Size = UDim2.new(0, 150, 0, 30)
            billboard.AlwaysOnTop = true
            billboard.StudsOffset = Vector3.new(0, 2, 0)
            billboard.Parent = part

            local label = Instance.new("TextLabel")
            label.Size = UDim2.fromScale(1, 1)
            label.BackgroundTransparency = 1
            label.TextScaled = true
            label.TextColor3 = Color3.fromRGB(255, 0, 0)
            label.Text = "FRUIT"
            label.Parent = billboard

            coroutine.wrap(function()
                while part and part.Parent do
                    task.wait(0.1)
                    local character = player.Character
                    local hrp = character and character:FindFirstChild("HumanoidRootPart")
                    if hrp and part then
                        local distance = math.floor((hrp.Position - part.Position).Magnitude)
                        label.Text = distance .. "m"
                    end
                end
            end)()
        end)
    end

    task.spawn(function()
        while task.wait(0.5) do
            if _G.StoreF then
                pcall(function()
                    local storedCount = 0
                    local backpack = player:FindFirstChild("Backpack")
                    if backpack then
                        for _, tool in ipairs(backpack:GetChildren()) do
                            if Store(tool) then storedCount = storedCount + 1 end
                        end
                    end
                    if player.Character then
                        for _, tool in ipairs(player.Character:GetChildren()) do
                            if tool:IsA("Tool") and Store(tool) then
                                storedCount = storedCount + 1
                            end
                        end
                    end
                    if storedCount > 0 then
                        popStatus("Stored " .. storedCount .. " fruit(s)", 1.5)
                    end
                end)
            end
        end
    end)

    AutoJoinTeam()

    local function GetFruitName(fruit)
        if not fruit then return nil end
        local name = fruit.Name
        if string.find(name, "Fruit") or string.find(name, "Item") then
            local fruitName = nil
            local eatRemote = fruit:FindFirstChild("EatRemote", true)
            if eatRemote then
                fruitName = eatRemote.Parent:GetAttribute("OriginalName")
            end
            if not fruitName then
                local value = fruit:FindFirstChild("Value")
                if value and value:IsA("StringValue") then
                    fruitName = value.Value
                end
            end
            if not fruitName then
                fruitName = string.gsub(name, "Fruit", "")
                fruitName = string.gsub(fruitName, "Item", "")
                fruitName = string.gsub(fruitName, "_", " ")
                fruitName = string.gsub(fruitName, "%d+", "")
            end
            return fruitName or "Unknown Fruit"
        end
        return nil
    end

    local function FindFruit()
        local found = nil
        pcall(function()
            for _, obj in ipairs(workspace:GetChildren()) do
                if obj and (obj:IsA("Tool") or obj:IsA("Model")) then
                    local name = obj.Name or ""
                    if string.find(name, "Fruit") or string.find(name, "Item") then
                        local handle = obj:FindFirstChild("Handle")
                        if handle and handle:IsA("BasePart") and obj.Parent == workspace then
                            found = obj
                            break
                        end
                    end
                end
            end
        end)
        return found
    end

    local function Hop()
        popStatus("Finding server...", 1.5)
        local data = nil
        pcall(function()
            data = HttpService:JSONDecode(
                game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
            )
        end)
        if not data or not data.data then return false end
        local servers = {}
        for _, s in ipairs(data.data) do
            if s.id ~= game.JobId and s.playing > 0 and s.playing < s.maxPlayers then
                table.insert(servers, s)
            end
        end
        if #servers == 0 then return false end
        local serverBrowser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
        if serverBrowser and serverBrowser:IsA("RemoteFunction") then
            while #servers > 0 do
                local index = math.random(1, #servers)
                local server = servers[index]
                local ok = pcall(function()
                    serverBrowser:InvokeServer("teleport", server.id)
                end)
                if ok then return true end
                table.remove(servers, index)
                task.wait(0.2)
            end
        end
        return false
    end

    repeat task.wait() until player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    task.wait(2)

    local lastFruit, lastFruitPosition = nil, nil
    local bringAttempts = 0
    local hopCount = 0
    local seaEnterTime = os.time()

    while true do
        task.wait(0.3)
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
            popStatus("Waiting for character...", 1.5)
            task.wait(1)
            continue
        end

        if Settings.AutoSwitchSea and Settings.TargetSea > 0 then
            local currentSea = GetCurrentSea()
            if currentSea ~= Settings.TargetSea and os.time() - seaEnterTime > Settings.SwitchSeaDelay then
                popStatus("Auto switching to Sea " .. Settings.TargetSea, 1.5)
                if TeleportToSea(Settings.TargetSea) then
                    seaEnterTime = os.time()
                    hopCount = 0
                    task.wait(5)
                    continue
                end
            end
        end

        local fruit = FindFruit()
        if fruit and fruit:FindFirstChild("Handle") then
            hopCount = 0
            seaEnterTime = os.time()
            local handle = fruit.Handle
            local fruitPosition = handle.Position

            if lastFruit == fruit and lastFruitPosition and (fruitPosition - lastFruitPosition).Magnitude < 5 then
                popStatus("Waiting...", 1.5)
                task.wait(1)
                continue
            end

            lastFruit, lastFruitPosition = fruit, fruitPosition
            bringAttempts = 0
            local fruitName = GetFruitName(fruit) or fruit.Name

            popStatus("Found: " .. fruitName, 1.5)
            AddLabel(handle)

            popStatus("Teleporting to: " .. fruitName, 1.5)
            TeleportTo(fruitPosition)
            popStatus("Teleported to: " .. fruitName, 1.5)
            task.wait(0.3)

            local collected = false
            local attempt = 0

            while not collected and attempt < Settings.MaxBringAttempts do
                attempt = attempt + 1
                if not fruit or fruit.Parent ~= Workspace then
                    popStatus("Fruit disappeared!", 1.5)
                    break
                end

                local inInventory = false
                local backpack = player:FindFirstChild("Backpack")
                if backpack then
                    for _, tool in ipairs(backpack:GetChildren()) do
                        if tool == fruit or tool.Name == fruit.Name then
                            inInventory = true
                            break
                        end
                    end
                end
                if inInventory then
                    popStatus("Fruit already in inventory!", 1.5)
                    collected = true
                    break
                end

                local brought = BringFruit(fruit)
                if brought then
                    popStatus("Brought " .. fruitName .. " closer (" .. attempt .. "/" .. Settings.MaxBringAttempts .. ")", 1.5)
                else
                    popStatus("Bringing " .. fruitName .. " (" .. attempt .. "/" .. Settings.MaxBringAttempts .. ")", 1.5)
                end
                task.wait(0.3)

                if CollectFruit(fruit) then
                    collected = true
                    popStatus("Collected: " .. fruitName, 2)
                    break
                end

                local rootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                if rootPart and handle then
                    local distance = (rootPart.Position - handle.Position).Magnitude
                    if distance < Settings.CollectDistance and CollectFruit(fruit) then
                        collected = true
                        popStatus("Collected: " .. fruitName, 2)
                        break
                    end
                end
                task.wait(0.2)
            end

            if collected and _G.StoreF then
                task.wait(0.2)
                local backpack = player:FindFirstChild("Backpack")
                if backpack then
                    for _, tool in ipairs(backpack:GetChildren()) do
                        if tool:IsA("Tool") and string.find(string.lower(tool.Name), "fruit") then
                            Store(tool)
                        end
                    end
                end
            elseif not collected then
                popStatus("Failed to collect after " .. Settings.MaxBringAttempts .. " attempts", 1.5)
            end
            task.wait(0.5)
        else
            lastFruit, lastFruitPosition = nil, nil
            bringAttempts = 0

            if not Settings.AutoHop then
                popStatus("No fruit (AutoHop OFF)", 1.5)
                task.wait(5)
            else
                hopCount = hopCount + 1
                popStatus("No fruit... hopping (" .. hopCount .. ")", 1.5)
                task.wait(2)

                if Settings.AutoSwitchSea and hopCount >= 3 then
                    local currentSea = GetCurrentSea()
                    local nextSea = (currentSea % 3) + 1
                    popStatus("Auto switching to Sea " .. nextSea, 1.5)
                    if TeleportToSea(nextSea) then
                        seaEnterTime = os.time()
                        hopCount = 0
                        task.wait(5)
                        continue
                    end
                end

                for i = Settings.HopDelay, 1, -1 do
                    popStatus("Hop in " .. i, 0.8)
                    task.wait(1)
                end

                if Hop() then
                    popStatus("Hopped!", 1.5)
                    task.wait(2)
                    AutoJoinTeam()
                else
                    popStatus("Hop failed", 1.5)
                end
                task.wait(3)
            end
        end
    end
end

task.spawn(runMainScript)
