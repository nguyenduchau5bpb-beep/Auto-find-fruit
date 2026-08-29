-- [[ CẤU HÌNH GETGENV ]]
repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer

getgenv().Team = "Marines"
getgenv().team = "Marines"
getgenv().Hide_Menu = false
getgenv().Auto_Execute = true

-- [[ CẤU HÌNH DISCORD WEBHOOK ]]
getgenv().Webhook_URL = "https://discord.com/api/webhooks/1542997106426380288/Op_ommDV05_lwjHsuQSA2nGbRMh1N1HHORv2YN4MI4fQWoPiGQKhxUFGtc84J3DrXN5h"
getgenv().TotalFruitCollected = getgenv().TotalFruitCollected or 0
getgenv().ScriptName = "MrGhost Hub VIP (God Find Fruit)"
getgenv().VisitedServers = getgenv().VisitedServers or {}

-- [[ SERVICES ]]
local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local request = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

-- [[ HÀM GỬI WEBHOOK DISCORD ULTRA ]]
local function sendWebhookNotification(titleText, fieldsTable, colorCode, thumbUrl)
    if getgenv().Webhook_URL and #getgenv().Webhook_URL > 10 and request then
        task.spawn(function()
            pcall(function()
                local pingVal = 0
                pcall(function() pingVal = math.floor(LocalPlayer:GetNetworkPing() * 1000) end)

                local enhancedFields = {
                    {name = "📌 SCRIPT", value = "`" .. tostring(getgenv().ScriptName) .. "`", inline = true},
                    {name = "👤 PLAYER", value = "`" .. LocalPlayer.Name .. "`", inline = true},
                    {name = "📶 PING", value = "`" .. pingVal .. " ms`", inline = true}
                }

                if fieldsTable then
                    for _, f in ipairs(fieldsTable) do
                        table.insert(enhancedFields, f)
                    end
                end

                local embedData = {
                    title = titleText or "⚡ MRGHOST NOTIFICATION",
                    color = colorCode or 65280,
                    fields = enhancedFields,
                    footer = {text = "MrGhost Hub God Edition • JobID: " .. tostring(game.JobId)},
                    timestamp = DateTime.now():ToIsoDate()
                }

                if thumbUrl then
                    embedData.thumbnail = {url = thumbUrl}
                end

                request({
                    Url = getgenv().Webhook_URL,
                    Method = "POST",
                    Headers = {["Content-Type"] = "application/json"},
                    Body = HttpService:JSONEncode({
                        content = "",
                        embeds = {embedData}
                    })
                })
            end)
        end)
    end
end

-- Thông báo khởi động Webhook
sendWebhookNotification("👻 SUPER GOD EDITION - READY FOR FARMING", {
    {name = "🟢 Trạng Thái", value = "`Tự chọn Hải Quân, Auto Săn Trái Siêu Tốc & Báo cáo định kỳ 5p!`", inline = false}
}, 3066993, "https://i.imgur.com/8N4X0ZK.png")

-- Anti Kick & Anti AFK Tuyệt Đối
local oldNamecall
if hookmetamethod then
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if not checkcaller() and (method == "Kick" or method == "kick") then return nil end
        return oldNamecall(self, ...)
    end))
end

if getconnections then
    for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
        if conn.Disable then conn:Disable() elseif conn.Disconnect then conn:Disconnect() end
    end
end

LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new(0, 0))
end)

-- Auto Rejoin Chống Văng
local function safeRejoin()
    sendWebhookNotification("🚨 CẢNH BÁO DISCONNECT", {
        {name = "⚠️ Lỗi", value = "`Đã bị mất kết nối! Đang tự động Rejoin lại ngay...`", inline = false}
    }, 16711680)
    task.wait(2)
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end

local promptOverlay = CoreGui:FindFirstChild("RobloxPromptGui") and CoreGui.RobloxPromptGui:FindFirstChild("promptOverlay")
if promptOverlay then
    promptOverlay.ChildAdded:Connect(function(child)
        if child.Name == "ErrorPrompt" then safeRejoin() end
    end)
end

GuiService.ErrorMessageChanged:Connect(function(msg)
    if msg and #msg > 0 then safeRejoin() end
end)

-- Báo cáo Status 5 Phút
task.spawn(function()
    while true do
        task.wait(300)
        pcall(function()
            sendWebhookNotification("⏰ BÁO CÁO STATUS ĐỊNH KỲ (5 PHÚT)", {
                {name = "🟢 Tình Trạng", value = "`Acc vẫn đang săn trái siêu mượt, không lỗi!`", inline = false},
                {name = "📊 Tổng Trái Lụm Tích Lũy", value = "`" .. tostring(getgenv().TotalFruitCollected) .. " Trái`", inline = true}
            }, 3447003)
        end)
    end
end)

-- Auto Chọn Hải Quân (Marines)
local function GetCommF()
    return ReplicatedStorage:FindFirstChild("CommF_") or (ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_"))
end

task.spawn(function()
    pcall(function()
        repeat task.wait(0.3) until LocalPlayer.PlayerGui:FindFirstChild("Main") or LocalPlayer.PlayerGui:FindFirstChild("LoadingScreen")
        task.wait(1)
        local commF = GetCommF()
        if commF then commF:InvokeServer("SetTeam", "Marines") end
    end)
end)

-- Giao diện Dynamic Island Chuẩn IP ULTRA
local function createDynamicIsland()
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui") or Instance.new("ScreenGui", LocalPlayer)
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
    island.Position = UDim2.new(0.5, 0, 0, 10)
    island.Size = UDim2.new(0, 220, 0, 32)
    island.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    island.BackgroundTransparency = 0.2
    island.BorderSizePixel = 0
    island.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = island

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = 0.8
    stroke.Thickness = 1
    stroke.Parent = island

    local label = Instance.new("TextLabel")
    label.Name = "StatusLabel"
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 1, 0)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.Text = "MrGhost Hub God Edition"
    label.Parent = island

    return function(text, color)
        pcall(function()
            label.Text = text
            if color then label.TextColor3 = color else label.TextColor3 = Color3.fromRGB(255, 255, 255) end
        end)
    end
end

local updateStatus = createDynamicIsland()

-- [[ CORE AUTO FIND & ULTRA TWEEN FRUIT ]]
local function runMainScript()
    -- Fly Tween Tốc Độ Cao
    local function flyTo(cframe)
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local hrp = char.HumanoidRootPart
            local dist = (hrp.Position - cframe.Position).Magnitude
            local tweenInfo = TweenInfo.new(dist / 400, Enum.EasingStyle.Linear)
            local tween = TweenService:Create(hrp, tweenInfo, {CFrame = cframe})
            
            local noclipConn = RunService.Stepped:Connect(function()
                for _, part in ipairs(char:GetChildren()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end)
            
            tween:Play()
            tween.Completed:Wait()
            noclipConn:Disconnect()
        end
    end

    -- Tìm Trái trên Bản Đồ
    local function FindFruit()
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj:IsA("Tool") or (obj:IsA("Model") and string.find(obj.Name, "Fruit")) then
                local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildOfClass("Part") or obj:FindFirstChildOfClass("MeshPart")
                if handle then return obj, handle end
            end
        end
        return nil, nil
    end

    -- Cất Trái vào Kho Siêu Tốc
    local function Store(tool)
        if not tool or not tool:IsA("Tool") then return end
        pcall(function()
            local commF = GetCommF()
            if commF then
                local eatRemote = tool:FindFirstChild("EatRemote", true)
                local fruitName = (eatRemote and eatRemote.Parent:GetAttribute("OriginalName")) or tool.Name
                commF:InvokeServer("StoreFruit", fruitName, tool)
                
                getgenv().TotalFruitCollected = getgenv().TotalFruitCollected + 1
                updateStatus("Stored: " .. fruitName, Color3.fromRGB(85, 255, 127))
                sendWebhookNotification("🍎 LỤM VÀ CẤT TRÁI THÀNH CÔNG!", {
                    {name = "📦 Trái Ác Quỷ", value = "`" .. tostring(fruitName) .. "`", inline = true},
                    {name = "📊 Tổng Trái Đã Lụm", value = "`" .. getgenv().TotalFruitCollected .. " Trái`", inline = true}
                }, 16776960, "https://i.imgur.com/8N4X0ZK.png")
            end
        end)
    end

    -- Smart Hop Server (Không Lặp Lại)
    local function SmartHop()
        updateStatus("Smart Hopping...", Color3.fromRGB(255, 170, 0))
        table.insert(getgenv().VisitedServers, game.JobId)
        
        local success, data = pcall(function()
            return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        end)
        
        if success and data and data.data then
            local validServers = {}
            for _, s in ipairs(data.data) do
                if s.id ~= game.JobId and s.playing > 0 and s.playing < s.maxPlayers and not table.find(getgenv().VisitedServers, s.id) then
                    table.insert(validServers, s.id)
                end
            end
            
            if #validServers > 0 then
                local targetServer = validServers[math.random(1, #validServers)]
                sendWebhookNotification("🔄 ĐANG CHUYỂN SERVER (HOP)", {
                    {name = "🌐 Trạng Thái", value = "`Đang sang Server mới tìm trái...`", inline = false}
                }, 3447003)
                TeleportService:TeleportToPlaceInstance(game.PlaceId, targetServer, LocalPlayer)
            else
                getgenv().VisitedServers = {game.JobId}
                TeleportService:Teleport(game.PlaceId, LocalPlayer)
            end
        end
    end

    -- Loop Farm Chính
    while task.wait(0.2) do
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            -- Tự động cất nếu có trái trong Túi
            local backpack = LocalPlayer:FindFirstChild("Backpack")
            if backpack then
                for _, item in ipairs(backpack:GetChildren()) do
                    if item:IsA("Tool") and string.find(string.lower(item.Name), "fruit") then
                        Store(item)
                    end
                end
            end

            -- Tìm và Bay đến Nhặt Trái
            local fruit, handle = FindFruit()
            if fruit and handle then
                updateStatus("Found: " .. fruit.Name, Color3.fromRGB(255, 255, 0))
                
                -- Thử Bring Trái trước
                pcall(function()
                    local commF = GetCommF()
                    if commF then commF:InvokeServer("BringFruit", fruit) end
                end)
                
                flyTo(handle.CFrame + Vector3.new(0, 1.5, 0))
                task.wait(0.1)
                
                if LocalPlayer.Character:FindFirstChild("Humanoid") then
                    firetouchinterest(LocalPlayer.Character.HumanoidRootPart, handle, 0)
                    task.wait(0.05)
                    firetouchinterest(LocalPlayer.Character.HumanoidRootPart, handle, 1)
                end
                task.wait(0.3)
            else
                -- Không có trái -> Đếm ngược 10s rồi Hop
                for i = 10, 1, -1 do
                    updateStatus("No fruit... hopping (" .. i .. ")", Color3.fromRGB(255, 100, 100))
                    task.wait(1)
                end
                SmartHop()
            end
        end
    end
end

task.spawn(runMainScript)
 
