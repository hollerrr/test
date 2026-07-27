-- Server Hop GUI + Auto Re-execute + RShift Toggle
-- Press Right Shift to show/hide the GUI

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- ========== CONFIG ==========
local DELAY_SECONDS = 3600          -- 1 hour
local PLACE_ID = game.PlaceId
local TOGGLE_KEY = Enum.KeyCode.RightShift
-- ============================

if getgenv().ServerHopGUILoaded then
    return
end
getgenv().ServerHopGUILoaded = true

-- ========== ORIGINAL HOP MODULE ==========
local AllIDs = {}
local foundAnything = ""
local actualHour = os.date("!*t").hour
local S_T = TeleportService
local S_H = HttpService

local File = pcall(function()
    AllIDs = S_H:JSONDecode(readfile("server-hop-temp.json"))
end)
if not File then
    table.insert(AllIDs, actualHour)
    pcall(function()
        writefile("server-hop-temp.json", S_H:JSONEncode(AllIDs))
    end)
end

local function TPReturner(placeId)
    local Site
    if foundAnything == "" then
        Site = S_H:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100"))
    else
        Site = S_H:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100&cursor=" .. foundAnything))
    end

    if Site.nextPageCursor and Site.nextPageCursor ~= "null" and Site.nextPageCursor ~= nil then
        foundAnything = Site.nextPageCursor
    end

    local num = 0
    for i, v in pairs(Site.data) do
        local Possible = true
        local ID = tostring(v.id)

        if tonumber(v.maxPlayers) > tonumber(v.playing) then
            for _, Existing in pairs(AllIDs) do
                if num ~= 0 then
                    if ID == tostring(Existing) then
                        Possible = false
                    end
                else
                    if tonumber(actualHour) ~= tonumber(Existing) then
                        pcall(function()
                            delfile("server-hop-temp.json")
                            AllIDs = {}
                            table.insert(AllIDs, actualHour)
                        end)
                    end
                end
                num = num + 1
            end

            if Possible then
                table.insert(AllIDs, ID)
                task.wait()
                pcall(function()
                    writefile("server-hop-temp.json", S_H:JSONEncode(AllIDs))
                    task.wait()
                    S_T:TeleportToPlaceInstance(placeId, ID, LocalPlayer)
                end)
                task.wait(4)
            end
        end
    end
end

local function DoServerHop()
    while task.wait() do
        pcall(function()
            TPReturner(PLACE_ID)
            if foundAnything ~= "" then
                TPReturner(PLACE_ID)
            end
        end)
    end
end
-- ========================================

-- ========== GUI ==========
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ServerHopGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 280, 0, 180)
Main.Position = UDim2.new(0.5, -140, 0.3, 0)
Main.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Visible = true          -- starts visible
Main.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
Title.BorderSizePixel = 0
Title.Text = "Server Hop  |  RShift to toggle"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.Parent = Main

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

local Status = Instance.new("TextLabel")
Status.Name = "Status"
Status.Size = UDim2.new(1, -20, 0, 40)
Status.Position = UDim2.new(0, 10, 0, 45)
Status.BackgroundTransparency = 1
Status.Text = "Status: Idle"
Status.TextColor3 = Color3.fromRGB(200, 200, 200)
Status.Font = Enum.Font.Gotham
Status.TextSize = 13
Status.TextWrapped = true
Status.Parent = Main

local DelayLabel = Instance.new("TextLabel")
DelayLabel.Size = UDim2.new(1, -20, 0, 20)
DelayLabel.Position = UDim2.new(0, 10, 0, 90)
DelayLabel.BackgroundTransparency = 1
DelayLabel.Text = "Delay: " .. DELAY_SECONDS .. "s (1 hour)"
DelayLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
DelayLabel.Font = Enum.Font.Gotham
DelayLabel.TextSize = 12
DelayLabel.Parent = Main

local StartBtn = Instance.new("TextButton")
StartBtn.Size = UDim2.new(0.45, 0, 0, 35)
StartBtn.Position = UDim2.new(0.05, 0, 0, 120)
StartBtn.BackgroundColor3 = Color3.fromRGB(40, 140, 70)
StartBtn.Text = "Start"
StartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
StartBtn.Font = Enum.Font.GothamBold
StartBtn.TextSize = 14
StartBtn.Parent = Main

local StartCorner = Instance.new("UICorner")
StartCorner.CornerRadius = UDim.new(0, 6)
StartCorner.Parent = StartBtn

local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.new(0.45, 0, 0, 35)
StopBtn.Position = UDim2.new(0.5, 0, 0, 120)
StopBtn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
StopBtn.Text = "Stop"
StopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
StopBtn.Font = Enum.Font.GothamBold
StopBtn.TextSize = 14
StopBtn.Parent = Main

local StopCorner = Instance.new("UICorner")
StopCorner.CornerRadius = UDim.new(0, 6)
StopCorner.Parent = StopBtn

-- ========== RSHIFT TOGGLE ==========
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == TOGGLE_KEY then
        Main.Visible = not Main.Visible
    end
end)

-- ========== LOGIC ==========
local running = false
local hopThread = nil

local function setStatus(text)
    Status.Text = "Status: " .. text
end

local function startHopping()
    if running then return end
    running = true
    setStatus("Waiting " .. DELAY_SECONDS .. " seconds...")

    hopThread = task.spawn(function()
        local remaining = DELAY_SECONDS
        while remaining > 0 and running do
            setStatus(string.format("Waiting... %dm %ds left", math.floor(remaining / 60), remaining % 60))
            task.wait(1)
            remaining = remaining - 1
        end

        if not running then return end

        setStatus("Hopping servers...")

        -- Re-execute after hop (simple version)
        if queue_on_teleport then
            queue_on_teleport([[
                local m = loadstring(game:HttpGet("https://raw.githubusercontent.com/LeoKholYt/roblox/main/lk_serverhop.lua"))()
                m:Teleport(game.PlaceId)
            ]])
        end

        DoServerHop()
    end)
end

local function stopHopping()
    running = false
    if hopThread then
        task.cancel(hopThread)
        hopThread = nil
    end
    setStatus("Stopped")
end

StartBtn.MouseButton1Click:Connect(startHopping)
StopBtn.MouseButton1Click:Connect(stopHopping)
