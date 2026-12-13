-- ALEX CONTROL BOT SCRIPT (Brookhaven Optimized - Delta Executor)
-- Execute on the bot account via Delta Executor in Brookhaven.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer

local ownerId = nil
local antiAFKEnabled = false
local antiFoldEnabled = false
local flyEnabled = false
local propInstance = nil

-- ==========================================
-- ANIMAL LIST (for spam engine)
-- ==========================================
local ANIMALS = {"Cat", "Dog", "Fox", "Bear", "Wolf", "Eagle", "Shark", "Tiger", "Lion", "Panda", "Koala", "Monkey", "Rabbit", "Deer", "Owl", "Hawk", "Snake", "Frog", "Elephant", "Giraffe"}

-- ==========================================
-- DANCE ANIMATION IDs (1-20) - Fallback if Brookhaven emotes fail
-- ==========================================
local DANCE_ANIMS = {
    [1]  = "rbxassetid://507771019", [2]  = "rbxassetid://507771043",
    [3]  = "rbxassetid://507770818", [4]  = "rbxassetid://507770453",
    [5]  = "rbxassetid://507770689", [6]  = "rbxassetid://507770967",
    [7]  = "rbxassetid://507770277", [8]  = "rbxassetid://507771187",
    [9]  = "rbxassetid://507769972", [10] = "rbxassetid://507769663",
    [11] = "rbxassetid://507766666", [12] = "rbxassetid://507766966",
    [13] = "rbxassetid://507767166", [14] = "rbxassetid://507767366",
    [15] = "rbxassetid://507767566", [16] = "rbxassetid://507767766",
    [17] = "rbxassetid://507767966", [18] = "rbxassetid://507768166",
    [19] = "rbxassetid://507768366", [20] = "rbxassetid://507768566",
}

-- ==========================================
-- GUI CREATION
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AlexControlGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 280, 0, 420)
MainFrame.Position = UDim2.new(0, 20, 0, 20)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Title.Text = "ALEX CONTROL - Brookhaven"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = MainFrame

local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -10, 1, -50)
ScrollFrame.Position = UDim2.new(0, 5, 0, 45)
ScrollFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
ScrollFrame.BorderSizePixel = 0
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.ScrollBarThickness = 6
ScrollFrame.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 5)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = ScrollFrame

local function updatePlayerList()
    for _, child in ipairs(ScrollFrame:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    local layoutOrder = 0
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local PlayerBtn = Instance.new("Frame")
            PlayerBtn.Size = UDim2.new(1, -10, 0, 30)
            PlayerBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            PlayerBtn.BorderSizePixel = 0
            PlayerBtn.LayoutOrder = layoutOrder
            layoutOrder = layoutOrder + 1
            PlayerBtn.Parent = ScrollFrame

            local NameLabel = Instance.new("TextLabel")
            NameLabel.Size = UDim2.new(0.65, 0, 1, 0)
            NameLabel.Position = UDim2.new(0, 5, 0, 0)
            NameLabel.BackgroundTransparency = 1
            NameLabel.Text = player.Name
            NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            NameLabel.Font = Enum.Font.Gotham
            NameLabel.TextSize = 14
            NameLabel.TextXAlignment = Enum.TextXAlignment.Left
            NameLabel.Parent = PlayerBtn

            local SetOwnerBtn = Instance.new("TextButton")
            SetOwnerBtn.Size = UDim2.new(0.35, -5, 0.8, 0)
            SetOwnerBtn.Position = UDim2.new(0.65, 0, 0.1, 0)
            SetOwnerBtn.BackgroundColor3 = (ownerId == player.UserId) and Color3.fromRGB(220, 0, 0) or Color3.fromRGB(0, 160, 0)
            SetOwnerBtn.Text = (ownerId == player.UserId) and "ACTIVE" or "Set Owner"
            SetOwnerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            SetOwnerBtn.Font = Enum.Font.GothamBold
            SetOwnerBtn.TextSize = 12
            SetOwnerBtn.Parent = PlayerBtn

            SetOwnerBtn.MouseButton1Click:Connect(function()
                ownerId = player.UserId
                Title.Text = "Owner: " .. player.Name
                for _, btn in ipairs(ScrollFrame:GetChildren()) do
                    if btn:IsA("Frame") and btn:FindFirstChild("TextButton") then
                        btn.TextButton.BackgroundColor3 = Color3.fromRGB(0, 160, 0)
                        btn.TextButton.Text = "Set Owner"
                    end
                end
                SetOwnerBtn.BackgroundColor3 = Color3.fromRGB(220, 0, 0)
                SetOwnerBtn.Text = "ACTIVE"
            end)
        end
    end
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 10)
end

Players.PlayerAdded:Connect(updatePlayerList)
Players.PlayerRemoving:Connect(updatePlayerList)
updatePlayerList()

-- ==========================================
-- CHAT SENDER (TextChatService + Legacy Fallback)
-- ==========================================
local function sendChatMessage(msg)
    if type(msg) ~= "string" or msg == "" then return end

    if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
        local channels = TextChatService:FindFirstChild("TextChannels")
        local rbxGeneral = channels and (channels:FindFirstChild("RBXGeneral") or channels:FindFirstChildWhichIsA("TextChannel", true))
        if rbxGeneral and rbxGeneral.SendAsync then
            local ok = pcall(function()
                rbxGeneral:SendAsync(msg)
            end)
            if ok then return end
        end
    end

    local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    if chatEvents and chatEvents:FindFirstChild("SayMessageRequest") then
        pcall(function()
            chatEvents.SayMessageRequest:FireServer(msg, "All")
        end)
    else
        pcall(function()
            LocalPlayer:Chat(msg)
        end)
    end
end

-- ==========================================
-- ANTI-AFK (Virtual Input every 60s)
-- ==========================================
task.spawn(function()
    while true do
        task.wait(60)
        if antiAFKEnabled then
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
                task.wait(0.1)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
            end)
        end
    end
end)

-- ==========================================
-- ANTI-FOLD & FLIGHT LOOP
-- ==========================================
local function stopFly()
    flyEnabled = false
    local char = LocalPlayer.Character
    if char then
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.PlatformStand = false
        end
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            local bv = root:FindFirstChild("FlyVelocity")
            if bv then bv:Destroy() end
            local bg = root:FindFirstChild("FlyGyro")
            if bg then bg:Destroy() end
        end
    end
end

local function startFly()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid then return false end

    stopFly()
    flyEnabled = true
    humanoid.PlatformStand = true

    local bv = Instance.new("BodyVelocity")
    bv.Name = "FlyVelocity"
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bv.Velocity = Vector3.zero
    bv.Parent = root

    local bg = Instance.new("BodyGyro")
    bg.Name = "FlyGyro"
    bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    bg.P = 3000
    bg.CFrame = root.CFrame
    bg.Parent = root
    return true
end

RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    if antiFoldEnabled and not flyEnabled then
        local cf = root.CFrame
        local pos = cf.Position
        local _, y, _ = cf:ToEulerAnglesYXZ()
        root.CFrame = CFrame.new(pos) * CFrame.Angles(0, y, 0)
    end

    if flyEnabled then
        local bv = root:FindFirstChild("FlyVelocity")
        local bg = root:FindFirstChild("FlyGyro")
        local cam = workspace.CurrentCamera
        if bv and bg and cam then
            local moveDir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.yAxis end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.yAxis end

            if moveDir.Magnitude > 0 then
                moveDir = moveDir.Unit * 50
            end
            bv.Velocity = moveDir
            bg.CFrame = cam.CFrame
        end
    end
end)

-- ==========================================
-- DANCE FUNCTION (Brookhaven Emotes + Fallback)
-- ==========================================
local function playDance(danceNum)
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if not animator then return end

    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        track:Stop()
    end

    local emoteCommands = {"/e dance", "/e dance2", "/e dance3", "/e wave", "/e cheer", "/e laugh"}
    local emoteIdx = ((danceNum - 1) % #emoteCommands) + 1
    sendChatMessage(emoteCommands[emoteIdx])

    local animId = DANCE_ANIMS[danceNum] or DANCE_ANIMS[math.random(1, 20)]
    local anim = Instance.new("Animation")
    anim.AnimationId = animId
    pcall(function()
        local track = animator:LoadAnimation(anim)
        track.Looped = true
        track:Play()
    end)
    anim:Destroy()
end

-- ==========================================
-- BROOKHAVEN HOUSE TELEPORT
-- ==========================================
local function findPlayerHouse(playerName)
    local target = Players:FindFirstChild(playerName)
    local targetRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if not targetRoot then return nil end

    local bestPart = nil
    local bestDist = math.huge

    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") and (obj.Name:lower():find("house") or obj.Name:lower():find("home")) then
            local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
            if primary then
                local dist = (primary.Position - targetRoot.Position).Magnitude
                if dist < 80 and dist < bestDist then
                    bestDist = dist
                    bestPart = primary
                end
            end
        end
    end
    return bestPart
end

-- ==========================================
-- PROP SYSTEM (Local client prop)
-- ==========================================
local function spawnProp()
    if propInstance and propInstance.Parent then
        propInstance:Destroy()
        propInstance = nil
        sendChatMessage("Prop removed.")
        return
    end

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local prop = Instance.new("Model")
    prop.Name = "AlexProp"

    local body = Instance.new("Part")
    body.Name = "Body"
    body.Size = Vector3.new(4, 2, 8)
    body.BrickColor = BrickColor.new("Really blue")
    body.Material = Enum.Material.SmoothPlastic
    body.CanCollide = true
    body.CFrame = root.CFrame * CFrame.new(0, 3, -6)
    body.Parent = prop

    local seat = Instance.new("VehicleSeat")
    seat.Name = "Seat"
    seat.Size = Vector3.new(2, 1, 2)
    seat.BrickColor = BrickColor.new("Really red")
    seat.Material = Enum.Material.Fabric
    seat.CFrame = body.CFrame * CFrame.new(0, 1.5, 0)
    seat.MaxSpeed = 50
    seat.Torque = 50
    seat.Parent = prop

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = body
    weld.Part1 = seat
    weld.Parent = body

    prop.PrimaryPart = body
    prop.Parent = workspace
    propInstance = prop
    sendChatMessage("Prop spawned locally.")
end

-- ==========================================
-- COMMAND PARSER
-- ==========================================
local function processCommand(sender, message)
    if not ownerId or not sender or sender.UserId ~= ownerId then return end
    if type(message) ~= "string" then return end

    local args = {}
    for word in message:gmatch("%S+") do table.insert(args, word) end
    if #args == 0 then return end

    local cmd = args[1]:lower()

    if cmd == "!spam" and #args >= 2 then
        local targetName = args[2]
        local count = math.clamp(tonumber(args[3]) or 15, 1, 25)
        local atSymbols = string.rep("@", 40)

        sendChatMessage("Starting spam engine on: " .. targetName)
        for _ = 1, count do
            local randomAnimal = ANIMALS[math.random(1, #ANIMALS)]
            sendChatMessage(atSymbols .. targetName .. " TMX ME " .. randomAnimal)
            task.wait(0.8)
        end
        sendChatMessage("Spam engine finished.")

    elseif cmd == "!bang" and #args >= 2 then
        local targetName = table.concat(args, " ", 2)
        local target = Players:FindFirstChild(targetName)
        local targetRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        local botRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

        if targetRoot and botRoot then
            sendChatMessage("Moving behind " .. target.Name)
            for i = 1, 8 do
                if not targetRoot.Parent or not botRoot.Parent then break end
                local zOffset = (i % 2 == 0) and 3 or 2.2
                botRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, zOffset)
                task.wait(0.12)
            end
        else
            sendChatMessage("Player '" .. targetName .. "' not found.")
        end

    elseif cmd == "!fly" then
        if flyEnabled then
            stopFly()
            sendChatMessage("Flight mode DISABLED")
        elseif startFly() then
            sendChatMessage("Flight mode ENABLED (WASD + Space/Ctrl)")
        end

    elseif cmd == "!goto" and #args >= 2 then
        local targetName = table.concat(args, " ", 2)
        local target = Players:FindFirstChild(targetName)
        local targetRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        local botRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

        if targetRoot and botRoot then
            botRoot.CFrame = CFrame.new(targetRoot.Position + Vector3.new(0, 5, 0))
            sendChatMessage("Teleported to " .. target.Name)
        else
            sendChatMessage("Player '" .. targetName .. "' not found.")
        end

    elseif cmd == "!house" and #args >= 2 then
        local targetName = table.concat(args, " ", 2)
        local housePart = findPlayerHouse(targetName)
        local botRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

        if housePart and botRoot then
            botRoot.CFrame = CFrame.new(housePart.Position + Vector3.new(0, 5, 0))
            sendChatMessage("Teleported near " .. targetName .. "'s house")
        else
            sendChatMessage("Could not find house for '" .. targetName .. "'")
        end

    elseif cmd == "!car" or cmd == "!prop" then
        spawnProp()

    elseif cmd == "!dance" then
        local num = tonumber(args[2])
        if num and num >= 1 and num <= 20 then
            playDance(num)
            sendChatMessage("Dancing #" .. num)
        else
            local randomNum = math.random(1, 20)
            playDance(randomNum)
            sendChatMessage("Random dance #" .. randomNum)
        end

    elseif cmd == "!stopdance" then
        local char = LocalPlayer.Character
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                track:Stop()
            end
        end
        sendChatMessage("Dance stopped.")

    elseif cmd == "!antifold" then
        antiFoldEnabled = not antiFoldEnabled
        sendChatMessage(antiFoldEnabled and "Anti-Fold ENABLED" or "Anti-Fold DISABLED")

    elseif cmd == "!antiafk" then
        antiAFKEnabled = not antiAFKEnabled
        sendChatMessage(antiAFKEnabled and "Anti-AFK ENABLED (60s pulse)" or "Anti-AFK DISABLED")

    elseif cmd == "!help" then
        sendChatMessage("Cmds: !spam !bang !fly !goto !house !car !prop !dance !stopdance !antifold !antiafk")
    end
end

-- ==========================================
-- CHAT HOOKS (TextChatService + Chatted)
-- ==========================================
local lastProcessed = {}

local function handleIncoming(player, msg)
    if not player or player == LocalPlayer or type(msg) ~= "string" then return end
    local now = os.clock()
    local key = tostring(player.UserId) .. ":" .. msg
    if lastProcessed[key] and (now - lastProcessed[key]) < 0.25 then
        return
    end
    lastProcessed[key] = now
    processCommand(player, msg)
end

if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
    TextChatService.MessageReceived:Connect(function(textChatMessage)
        local source = textChatMessage.TextSource
        if source then
            local sender = Players:GetPlayerByUserId(source.UserId)
            handleIncoming(sender, textChatMessage.Text)
        end
    end)
end

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        player.Chatted:Connect(function(msg)
            handleIncoming(player, msg)
        end)
    end
end

Players.PlayerAdded:Connect(function(player)
    if player ~= LocalPlayer then
        player.Chatted:Connect(function(msg)
            handleIncoming(player, msg)
        end)
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    flyEnabled = false
    if propInstance and propInstance.Parent then
        propInstance:Destroy()
        propInstance = nil
    end
end)

print("[ALEX CONTROL] Brookhaven build loaded. Waiting for owner selection via GUI.")
print("[ALEX CONTROL] Commands: !spam !bang !fly !goto !house !car !prop !dance !stopdance !antifold !antiafk")