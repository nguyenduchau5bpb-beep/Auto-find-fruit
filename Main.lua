-- [[ CẤU HÌNH SCRIPT (GETGENV) ]]
repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer

getgenv().Team = "Marines"
getgenv().team = "Marines"
getgenv().Hide_Menu = false
getgenv().Auto_Execute = true

-- [[ CẤU HÌNH DISCORD WEBHOOK (DÙNG CHUNG) ]]
getgenv().Webhook_URL = "https://discord.com/api/webhooks/1542997106426380288/Op_ommDV05_lwjHsuQSA2nGbRMh1N1HHORv2YN4MI4fQWoPiGQKhxUFGtc84J3DrXN5h"
getgenv().TotalFruitCollected = getgenv().TotalFruitCollected or 0
getgenv().ScriptName = "MrGhost Hub VIP (Find Fruit)"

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

local LocalPlayer = Players.LocalPlayer
local request = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

-- [[ HÀM GỬI WEBHOOK SIÊU XỊN (EMBED NÂNG CẤP) ]]
local function sendWebhookNotification(titleText, fieldsTable, colorCode)
    if getgenv().Webhook_URL and #getgenv().Webhook_URL > 10 and request then
        pcall(function()
            local pingVal = 0
            pcall(function() pingVal = math.floor(LocalPlayer:GetNetworkPing() * 1000) end)

            local enhancedFields = {
                {name = "📌 Tên Script", value = "`" .. tostring(getgenv().ScriptName) .. "`", inline = true},
                {name = "👤 Nhân vật", value = "`" .. LocalPlayer.Name .. "`", inline = true},
                {name = "📶 Ping", value = "`" .. pingVal .. " ms`", inline = true}
            }

            if fieldsTable then
                for _, f in ipairs(fieldsTable) do
                    table.insert(enhancedFields, f)
                end
            end

            request({
                Url = getgenv().Webhook_URL,
                Method = "POST",
                Headers = {["Content-Type"] = "application/json"},
                Body = HttpService:JSONEncode({
                    content = "",
                    embeds = {{
                        title = titleText or "⚡ MRGHOST NOTIFICATION",
                        color = colorCode or 65280,
                        fields = enhancedFields,
                        footer = {text = "MrGhost Hub VIP • JobID: " .. tostring(game.JobId)},
                        timestamp = DateTime.now():ToIsoDate()
                    }}
                })
            })
        end)
    end
end

-- Thông báo khởi động
sendWebhookNotification("👻 SCRIPT LOADED SUCCESSFULLY", {
    {name = "🟢 Trạng thái", value = "`Đã kích hoạt chế độ tự động săn trái, treo máy & báo cáo định kỳ 5 phút!`", inline = false}
}, 3066993)

pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "👻 GHOST PRO MAX LOADED",
        Text = "Chế độ Treo Máy & Webhook Săn Trái Đã Bật!",
        Duration = 7
    })
end)

-- 1. HOOK METATABLE: Chống Kick
local oldNamecall
if hookmetamethod then
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if not checkcaller() and (method == "Kick" or method == "kick") then return nil end
        return oldNamecall(self, ...)
    end))
end

-- 2. DISABLE IDLED
if getconnections then
    for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
        if conn.Disable then conn:Disable() elseif conn.Disconnect then conn:Disconnect() end
    end
end

-- 3. HARDWARE & GPU SAVER
local originalFps = 60
pcall(function()
    UserInputService.WindowFocused:Connect(function()
        RunService:Set3dRenderingEnabled(true)
        if setfpscap then setfpscap(originalFps) end
    end)
    UserInputService.WindowFocusReleased:Connect(function()
        RunService:Set3dRenderingEnabled(false)
        if setfpscap then setfpscap(15) end
    end)
end)

-- 4. INPUT INJECTION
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

-- 5. AUTO REJOIN
local function safeRejoin()
    sendWebhookNotification("🚨 CẢNH BÁO DISCONNECT", {
        {name = "⚠️ Lỗi", value = "`Tài khoản bị ngắt kết nối! Đang tiến hành kết nối lại...`", inline = false}
    }, 16711680)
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
        if child.Name == "ErrorPrompt" then safeRejoin() end
    end)
end

GuiService.ErrorMessageChanged:Connect(function(errorMessage)
    if errorMessage and #errorMessage > 0 then safeRejoin() end
end)

-- [[ BÁO CÁO STATUS ĐỊNH KỲ MỖI 5 PHÚT ]]
task.spawn(function()
    while true do
        task.wait(300)
        pcall(function()
            sendWebhookNotification("⏰ BÁO CÁO STATUS ĐỊNH KỲ (5 PHÚT)", {
                {name = "🟢 Tình trạng", value = "`Acc vẫn đang treo máy săn trái bình thường!`", inline = false},
                {name = "📊 Tổng số trái đã lụm", value = "`" .. tostring(getgenv().TotalFruitCollected) .. " Trái`", inline = true}
            }, 3447003)
        end)
    end
end)

-- [[ SCRIPT AUTO FIND FRUIT - MRGHOST HUB VIP ]]
local Settings = {
    StoreF_Save = true,
    DesiredTeam = getgenv().Team or "Marines",
    MaxBringAttempts = 10,
    BringDistance = 60,
    AutoHop = true,
    HopDelay = 10, -- Đã chỉnh 10 giây chuẩn
    UseBypassTeleport = true,
    Noclip = true,
    TeleportSpeed = 350,
    CollectDistance = 8,
    AutoReconnect = true,
}

if _G.SaveData then
    for key, value in pairs(_G.SaveData) do
        if Settings[key] ~= nil then Settings[key] = value end
    end
end

_G.StoreF = Settings.StoreF_Save
_G.MaxBringAttempts = Settings.MaxBringAttempts

-- [[ KHÔI PHỤC THANH DYNAMIC ISLAND HIỂN THỊ TRẠNG THÁI TRÊN MÀN HÌNH ]]
local function createDynamicIsland()
    local player = Players.LocalPlayer
    local playerGui = player:FindFirstChild("PlayerGui") or Instance.new("ScreenGui", player)
    
    if playerGui:FindFirstChild("DynamicIslandGui") then
        playerGui.DynamicIslandGui:Destroy()
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "DynamicIslandGui"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = playerGui

    local island = Instance.new("Frame")
    island.Name = "Island"
    island.AnchorPoint = Vector2.new(0.5, 0)
    island.Position = UDim2.new(0.5, 0, 0, 15)
    island.Size = UDim2.new(0, 240, 0, 36) -- Đủ rộng để hiện chữ dài
    island.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    island.BackgroundTransparency = 0.2
    island.BorderSizePixel = 0
    island.ClipsDescendants = true
    island.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 18)
    corner.Parent = island

    local dot = Instance.new("Frame")
    dot.Name = "StatusDot"
    dot.AnchorPoint = Vector2.new(0, 0.5)
    dot.Position = UDim2.new(0, 12, 0.5, 0)
    dot.Size = UDim2.new(0, 10, 0, 10)
    dot.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    dot.BorderSizePixel = 0
    dot.Parent = island
    
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    local label = Instance.new("TextLabel")
    label.Name = "StatusLabel"
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -30, 1, 0)
    label.Position = UDim2.new(0, 28, 0, 0)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = "MrGhost Hub Loaded..."
    label.Parent = island

    local function updateStatus(text, color)
        pcall(function()
            label.Text = text
            if color then
                dot.BackgroundColor3 = color
            end
        end)
    end
    return updateStatus
end

local updateStatus = createDynamicIsland()

local function GetCommF()
    if ReplicatedStorage:FindFirstChild("CommF_") then
        return ReplicatedStorage:FindFirstChild("CommF_")
    elseif ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_") then
        return ReplicatedStorage.Remotes:FindFirstChild("CommF_")
    end
    return nil
end

local function runMainScript()
    local player = Players.LocalPlayer

    local function Store(tool)
        if not tool or not tool:IsA("Tool") then return false end
        local eatRemote = tool:FindFirstChild("EatRemote", true)
        if not eatRemote then return false end
        local success = false
        pcall(function()
            local commF = GetCommF()
            if commF and commF:IsA("RemoteFunction") then
                local originalName = eatRemote.Parent:GetAttribute("OriginalName") or tool.Name
                commF:InvokeServer("StoreFruit", originalName, tool)
                success = true
                
                getgenv().TotalFruitCollected = getgenv().TotalFruitCollected + 1
                updateStatus("Stored: " .. originalName, Color3.fromRGB(255, 200, 0))
                sendWebhookNotification("🍎 LỤM TRÁI THÀNH CÔNG!", {
                    {name = "📦 Tên Trái", value = "`" .. tostring(originalName) .. "`", inline = true},
                    {name = "📊 Tổng Đã Lụm", value = "`" .. getgenv().TotalFruitCollected .. " Trái`", inline = true}
                }, 16776960)
            end
        end)
        return success
    end

    local function BringFruit(fruit)
        if not fruit then return false end
        pcall(function()
            local bringRemote = ReplicatedStorage:FindFirstChild("BringFruit") or ReplicatedStorage:FindFirstChild("FruitBring")
            if bringRemote then bringRemote:FireServer(fruit) end
            local commF = GetCommF()
            if commF then commF:InvokeServer("BringFruit", fruit) end
        end)
        return true
    end

    local function CollectFruit(fruit)
        if not fruit then return false end
        local character = player.Character
        if not character or not character:FindFirstChildOfClass("Humanoid") then return false end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        pcall(function()
            if fruit:IsA("Tool") then
                humanoid:EquipTool(fruit)
                task.wait(0.05)
                humanoid:UnequipTool(fruit)
            end
            local collectRemote = ReplicatedStorage:FindFirstChild("CollectFruit") or ReplicatedStorage:FindFirstChild("PickupFruit")
            if collectRemote then collectRemote:FireServer(fruit) end
            local commF = GetCommF()
            if commF then commF:InvokeServer("CollectFruit", fruit) end
        end)
        return true
    end

    local function FindFruit()
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj and (obj:IsA("Tool") or obj:IsA("Model")) then
                local name = obj.Name or ""
                if string.find(name, "Fruit") or string.find(name, "Item") then
                    local handle = obj:FindFirstChild("Handle")
                    if handle and handle:IsA("BasePart") and obj.Parent == workspace then
                        return obj
                    end
                end
            end
        end
        return nil
    end

    local function Hop()
        updateStatus("Finding new server...", Color3.fromRGB(0, 150, 255))
        local success, data = pcall(function()
            return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        end)
        if not success or not data or not data.data then return false end
        local servers = {}
        for _, s in ipairs(data.data) do
            if s.id ~= game.JobId and s.playing > 0 and s.playing < s.maxPlayers then
                table.insert(servers, s.id)
            end
        end
        if #servers > 0 then
            local targetServer = servers[math.random(1, #servers)]
            sendWebhookNotification("🔄 ĐANG CHUYỂN SERVER (HOP)", {
                {name = "🌐 Trạng thái", value = "`Không tìm thấy trái, đang đổi sang Server mới...`", inline = false}
            }, 3447003)
            TeleportService:TeleportToPlaceInstance(game.PlaceId, targetServer, player)
            return true
        end
        return false
    end

    while true do
        task.wait(0.5)
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            pcall(function()
                local backpack = player:FindFirstChild("Backpack")
                if backpack then
                    for _, tool in ipairs(backpack:GetChildren()) do
                        if tool:IsA("Tool") and (string.find(string.lower(tool.Name), "fruit") or tool:FindFirstChild("EatRemote", true)) then
                            Store(tool)
                        end
                    end
                end
            end)

            local fruit = FindFruit()
            if fruit and fruit:FindFirstChild("Handle") then
                updateStatus("Found: " .. fruit.Name, Color3.fromRGB(0, 255, 0))
                local hrp = player.Character.HumanoidRootPart
                hrp.CFrame = fruit.Handle.CFrame + Vector3.new(0, 3, 0)
                task.wait(0.5)
                BringFruit(fruit)
                task.wait(0.3)
                CollectFruit(fruit)
                task.wait(0.5)
            else
                if Settings.AutoHop then
                    -- Đếm ngược chuẩn phong cách video cũ (hiện lên màn hình)
                    for i = Settings.HopDelay, 1, -1 do
                        updateStatus("No fruit... hopping (" .. i .. ")", Color3.fromRGB(255, 69, 58))
                        task.wait(1)
                    end
                    Hop()
                end
            end
        end
    end
end

task.spawn(runMainScript)
 
