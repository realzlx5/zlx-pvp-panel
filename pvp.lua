-- BK's Blocker Panel Style (Remade for DenkoHub Logic)
-- FULL VERSION: FIXED AUTO-BLOCK AFTER STEAL + IMPROVED AUTO GRAB
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- CONFIG
local TargetToolName = "Flying Carpet" -- WICHTIG: Muss exakt so heißen wie das Item
-- Deine Koordinaten
local pos1 = Vector3.new(-352.94830322265625, -6.851264476776123, 117.0530776977539)
local pos2 = Vector3.new(-352.4216613769531, -6.778414249420166, 6.376840114593506)
local pos3 = Vector3.new(-331.0528869628906, -4.935468673706055, 17.368974685668945)

local autoStealBlockActive = false -- Variable für den Toggle
local autoSpamEnabled = false
local selectedTarget = nil

-- REMOTE INFO
local RemoteID = "78a772b6-9e1c-4827-ab8b-04a07838f298"
local RemotePath = game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Net"):WaitForChild("RE/352aad58-c786-4998-886b-3e4fa390721e")

local Commands = {
    {id = "rocket",      icon = "rbxassetid://16149159407"},
    {id = "balloon",     icon = "rbxassetid://15332135624"},
    {id = "inverse",     icon = "rbxassetid://13401321449"},
    {id = "nightvision", icon = "rbxassetid://100148515061030"},
    {id = "tiny",        icon = "rbxassetid://110364354340506"},
    {id = "jumpscare",   icon = "rbxassetid://14436167187"},
    {id = "morph",       icon = "rbxassetid://4773124577"}
}

-- KEYBIND VARIABLES
local Binds = {
    Teleport = Enum.KeyCode.F,
    Block = Enum.KeyCode.G,
    Friends = Enum.KeyCode.H
}

-- COLORS
local NEON_PURPLE = Color3.fromRGB(130, 0, 255)
local NEON_CYAN = Color3.fromRGB(130, 0, 255)
local BG_COLOR = Color3.fromRGB(25, 20, 35)
local BTN_COLOR = Color3.fromRGB(35, 25, 50)
local HOT_PINK = Color3.fromRGB(255, 20, 147)

-- AUTO GRAB CONFIG (Using new optimized system)
local CONFIG = { AUTO_STEAL_NEAREST = false }
local AUTO_STEAL_PROX_RADIUS = 100

-- AUTO GRAB VARIABLES (Optimized version)
local AnimalsData = require(ReplicatedStorage:WaitForChild("Datas"):WaitForChild("Animals"))
local allAnimalsCache = {}
local InternalStealCache = {}
local IsStealing = false
local StealProgress = 0

-- AUTO GRAB PROGRESS BAR UI
local autoGrabProgressBar = nil
local autoGrabProgressBarFill = nil
local autoGrabProgressBarFrame = nil

-- GUI SETUP
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BK_Blocker_Panel_Remake"
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

--// HELPER
local function makeStroke(parent, color, thickness)
    local stroke = Instance.new("UIStroke", parent)
    stroke.Thickness = thickness
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = color
    return stroke
end

local function makeCorner(parent, radius)
    local corner = Instance.new("UICorner", parent)
    corner.CornerRadius = UDim.new(0, radius)
    return corner
end

--// MAIN FRAME
local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 320, 0, 460)
mainFrame.Position = UDim2.new(0.5, -160, 0.4, -230)
mainFrame.BackgroundColor3 = BG_COLOR
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.ClipsDescendants = true 
makeCorner(mainFrame, 15)
makeStroke(mainFrame, NEON_PURPLE, 3)

--// PAGES CONTAINERS
local mainPage = Instance.new("Frame", mainFrame)
mainPage.Size = UDim2.new(1, 0, 1, 0)
mainPage.BackgroundTransparency = 1

local targetPage = Instance.new("Frame", mainFrame)
targetPage.Size = UDim2.new(1, 0, 1, 0)
targetPage.Position = UDim2.new(1, 0, 0, 0)
targetPage.BackgroundTransparency = 1

-- Header
local title = Instance.new("TextLabel", mainFrame)
title.Text = "Zlx PvP Panel"
title.Size = UDim2.new(1, 0, 0, 30)
title.Position = UDim2.new(0, 0, 0, 10)
title.BackgroundTransparency = 1
title.TextColor3 = NEON_CYAN
title.Font = Enum.Font.FredokaOne 
title.TextSize = 24

--// TOP BUTTONS
local minBtn = Instance.new("TextButton", mainFrame)
minBtn.Text = "-"
minBtn.Size = UDim2.new(0, 30, 0, 30)
minBtn.Position = UDim2.new(1, -40, 0, 10) 
minBtn.BackgroundColor3 = BTN_COLOR
minBtn.TextColor3 = NEON_CYAN
minBtn.Font = Enum.Font.FredokaOne
minBtn.TextSize = 20
makeCorner(minBtn, 8)
makeStroke(minBtn, NEON_PURPLE, 2)

local pageBtn = Instance.new("ImageButton", mainFrame)
pageBtn.Image = "rbxassetid://10747373176"
pageBtn.Size = UDim2.new(0, 30, 0, 30)
pageBtn.Position = UDim2.new(1, -75, 0, 10)
pageBtn.BackgroundColor3 = BTN_COLOR
pageBtn.ImageColor3 = NEON_CYAN
makeCorner(pageBtn, 8)
makeStroke(pageBtn, NEON_PURPLE, 2)

--// PAGE SWITCH LOGIC
local onMain = true
pageBtn.MouseButton1Click:Connect(function()
    onMain = not onMain
    if onMain then
        mainPage:TweenPosition(UDim2.new(0,0,0,0), "Out", "Quad", 0.3, true)
        targetPage:TweenPosition(UDim2.new(1,0,0,0), "Out", "Quad", 0.3, true)
        pageBtn.Image = "rbxassetid://10747373176"
    else
        mainPage:TweenPosition(UDim2.new(-1,0,0,0), "Out", "Quad", 0.3, true)
        targetPage:TweenPosition(UDim2.new(0,0,0,0), "Out", "Quad", 0.3, true)
        pageBtn.Image = "rbxassetid://10747384394"
    end
end)

--// MINIMIZE LOGIC
local isMinimized = false
minBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    mainFrame:TweenSize(isMinimized and UDim2.new(0, 320, 0, 60) or UDim2.new(0, 320, 0, 460), "Out", "Quad", 0.3, true)
    minBtn.Text = isMinimized and "+" or "-"
end)

--// MAIN PAGE CONTENT
local function createStyledBtn(text, pos, size, textSize, parent)
    local btn = Instance.new("TextButton", parent or mainPage)
    btn.Text = text
    btn.Position = pos
    btn.Size = size
    btn.BackgroundColor3 = BTN_COLOR
    btn.TextColor3 = Color3.fromRGB(180, 100, 255) 
    btn.Font = Enum.Font.FredokaOne
    btn.TextSize = textSize or 16
    makeCorner(btn, 8)
    local s = makeStroke(btn, NEON_PURPLE, 2)
    btn.MouseEnter:Connect(function() s.Color = NEON_CYAN end)
    btn.MouseLeave:Connect(function() s.Color = NEON_PURPLE end)
    return btn
end

local btnBlock = createStyledBtn("Block Nearest", UDim2.new(0, 15, 0, 70), UDim2.new(0, 140, 0, 50))
local btnLag = createStyledBtn("Anti-Lag: OFF", UDim2.new(0, 165, 0, 70), UDim2.new(0, 140, 0, 50))
local btnTele = createStyledBtn("Teleport To Brainrot", UDim2.new(0, 15, 0, 130), UDim2.new(0, 290, 0, 50), 18)
local btnSteal = createStyledBtn("Auto-Block After Steal: OFF", UDim2.new(0, 15, 0, 190), UDim2.new(0, 290, 0, 50))
local btnFriends = createStyledBtn("Friends: BLOCKED", UDim2.new(0, 15, 0, 250), UDim2.new(0, 290, 0, 50), 18)
local btnAutoGrab = createStyledBtn("Auto Grab: OFF", UDim2.new(0, 15, 0, 310), UDim2.new(0, 290, 0, 50), 18)

--// KEYBIND SECTION
local kbTitle = Instance.new("TextLabel", mainPage)
kbTitle.Text = "KEYBINDS (Click to Edit)"
kbTitle.Size = UDim2.new(1, 0, 0, 20)
kbTitle.Position = UDim2.new(0, 0, 0, 370)
kbTitle.BackgroundTransparency = 1
kbTitle.TextColor3 = NEON_CYAN
kbTitle.Font = Enum.Font.FredokaOne
kbTitle.TextSize = 14

local function createBindBtn(bindName, defaultKey, labelText, xPos)
    local box = Instance.new("TextButton", mainPage)
    box.Size = UDim2.new(0, 90, 0, 40)
    box.Position = UDim2.new(0, xPos, 0, 390)
    box.BackgroundColor3 = BTN_COLOR
    box.Text = defaultKey.Name
    box.TextColor3 = NEON_CYAN
    box.Font = Enum.Font.GothamBold
    box.TextSize = 18
    makeCorner(box, 10)
    local stroke = makeStroke(box, NEON_PURPLE, 2)
      
    local desc = Instance.new("TextLabel", mainPage)
    desc.Text = labelText
    desc.Size = UDim2.new(0, 90, 0, 20)
    desc.Position = UDim2.new(0, xPos, 0, 435)
    desc.BackgroundTransparency = 1
    desc.TextColor3 = Color3.new(1,1,1)
    desc.Font = Enum.Font.GothamBold
    desc.TextSize = 11

    box.MouseButton1Click:Connect(function()
        box.Text = "..."
        local conn; conn = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard then
                Binds[bindName] = input.KeyCode
                box.Text = input.KeyCode.Name
                conn:Disconnect()
            end
        end)
    end)
end

createBindBtn("Teleport", Binds.Teleport, "TP", 15)
createBindBtn("Block", Binds.Block, "Block", 115)
createBindBtn("Friends", Binds.Friends, "Friends", 215)

--// TARGET PAGE CONTENT
local targetTitle = Instance.new("TextLabel", targetPage)
targetTitle.Text = "AUTO-SPAM TARGET"
targetTitle.Size = UDim2.new(1, 0, 0, 20)
targetTitle.Position = UDim2.new(0, 0, 0, 60)
targetTitle.BackgroundTransparency = 1
targetTitle.TextColor3 = NEON_CYAN
targetTitle.Font = Enum.Font.FredokaOne
targetTitle.TextSize = 18

local btnAutoSpam = createStyledBtn("Auto-Spam on TP: OFF", UDim2.new(0, 15, 0, 85), UDim2.new(0, 290, 0, 40), 14, targetPage)
local selectedLabel = Instance.new("TextLabel", targetPage)
selectedLabel.Text = "Selected: NONE"
selectedLabel.Position = UDim2.new(0, 0, 0, 130)
selectedLabel.Size = UDim2.new(1, 0, 0, 20)
selectedLabel.TextColor3 = Color3.new(1,1,1)
selectedLabel.BackgroundTransparency = 1
selectedLabel.Font = Enum.Font.GothamBold

local playerScroll = Instance.new("ScrollingFrame", targetPage)
playerScroll.Size = UDim2.new(0, 290, 0, 220)
playerScroll.Position = UDim2.new(0, 15, 0, 155)
playerScroll.BackgroundTransparency = 0.8
playerScroll.BackgroundColor3 = Color3.new(0,0,0)
playerScroll.CanvasSize = UDim2.new(0,0,0,0)
playerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
makeCorner(playerScroll, 10)
Instance.new("UIListLayout", playerScroll).Padding = UDim.new(0, 5)

local function updatePlayerList()
    for _, v in pairs(playerScroll:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local pBtn = Instance.new("TextButton", playerScroll)
            pBtn.Size = UDim2.new(1, -10, 0, 35)
            pBtn.BackgroundColor3 = BTN_COLOR
            pBtn.Text = p.DisplayName .. " (@" .. p.Name .. ")"
            pBtn.TextColor3 = Color3.new(1,1,1)
            pBtn.Font = Enum.Font.GothamBold
            pBtn.TextSize = 12
            makeCorner(pBtn, 5)
            pBtn.MouseButton1Click:Connect(function()
                selectedTarget = p
                selectedLabel.Text = "Selected: " .. p.DisplayName
                selectedLabel.TextColor3 = NEON_CYAN
            end)
        end
    end
end
updatePlayerList()
Players.PlayerAdded:Connect(updatePlayerList)
Players.PlayerRemoving:Connect(updatePlayerList)

--// LOGIC FUNCTIONS
local function spamTarget(target)
    if target and target.Parent then
        for _, cmd in ipairs(Commands) do
            task.spawn(function() RemotePath:FireServer(RemoteID, target, cmd.id) end)
        end
    end
end

local function doComboTP()
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if backpack then
            local tool = backpack:FindFirstChild(TargetToolName)
            if tool then
                tool.Parent = char
            end
        end

        local root = char.HumanoidRootPart
        if autoSpamEnabled and selectedTarget then spamTarget(selectedTarget) end
        root.CFrame = CFrame.new(pos1) task.wait(0.2)
        root.CFrame = CFrame.new(pos2) task.wait(0.2)
        root.CFrame = CFrame.new(pos3)
    end
end

-- BLOCK NEAREST FUNCTION
local isBlocking = false
local function doBlock()
    if isBlocking then return end
    isBlocking = true
    
    -- Finde nächsten Spieler
    local target = nil; local dist = 100
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = (LocalPlayer.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if d < dist then dist = d; target = p end
        end
    end

    if target then
        -- Versuche zu blocken
        local success, err = pcall(function()
            StarterGui:SetCore("PromptBlockPlayer", target)
        end)
        
        task.wait(0.1)
        
        -- Simulierte Klicks (Bestätigung)
        local vp = workspace.CurrentCamera.ViewportSize
        local clickX, clickY = vp.X / 2, vp.Y / 2 + 50
        
        VirtualInputManager:SendMouseMoveEvent(clickX, clickY, game)
        task.wait()
        VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, true, game, 0)
        task.wait()
        VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, false, game, 0)
        task.wait()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
        task.wait()
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
    end
    
    task.wait(0.5)
    isBlocking = false
end

local friendsAllowed = false
local function toggleFriends()
    friendsAllowed = not friendsAllowed
    btnFriends.Text = friendsAllowed and "Friends: ALLOWED" or "Friends: BLOCKED"
    btnFriends.TextColor3 = friendsAllowed and Color3.new(0,1,0) or Color3.fromRGB(180, 100, 255)
    if friendsAllowed then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") and (obj.ObjectText .. obj.ActionText):lower():find("allow") then fireproximityprompt(obj) end
        end
    end
end

-- AUTO GRAB FUNCTIONS (Optimized from second script)
local function getHRP()
    local char = LocalPlayer.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso")
end

local function isMyBase(plotName)
    local plot = workspace.Plots:FindFirstChild(plotName)
    if not plot then return false end
    
    local sign = plot:FindFirstChild("PlotSign")
    if sign then
        local yourBase = sign:FindFirstChild("YourBase")
        if yourBase and yourBase:IsA("BillboardGui") then
            return yourBase.Enabled == true
        end
    end
    return false
end

local function scanSinglePlot(plot)
    if not plot or not plot:IsA("Model") then return end
    if isMyBase(plot.Name) then return end
    
    local podiums = plot:FindFirstChild("AnimalPodiums")
    if not podiums then return end
    
    for _, podium in ipairs(podiums:GetChildren()) do
        if podium:IsA("Model") and podium:FindFirstChild("Base") then
            local animalName = "Unknown"
            local spawn = podium.Base:FindFirstChild("Spawn")
            if spawn then
                for _, child in ipairs(spawn:GetChildren()) do
                    if child:IsA("Model") and child.Name ~= "PromptAttachment" then
                        animalName = child.Name
                        local animalInfo = AnimalsData[animalName]
                        if animalInfo and animalInfo.DisplayName then
                            animalName = animalInfo.DisplayName
                        end
                        break
                    end
                end
            end
            
            table.insert(allAnimalsCache, {
                name = animalName,
                plot = plot.Name,
                slot = podium.Name,
                worldPosition = podium:GetPivot().Position,
                uid = plot.Name .. "_" .. podium.Name,
            })
        end
    end
end

local function initializeScanner()
    task.wait(2)
    
    local plots = workspace:WaitForChild("Plots", 10)
    if not plots then return end
    
    for _, plot in ipairs(plots:GetChildren()) do
        if plot:IsA("Model") then
            scanSinglePlot(plot)
        end
    end
    
    task.spawn(function()
        while task.wait(5) do
            allAnimalsCache = {}
            for _, plot in ipairs(plots:GetChildren()) do
                if plot:IsA("Model") then
                    scanSinglePlot(plot)
                end
            end
        end
    end)
end

local function findProximityPromptForAnimal(animalData)
    local plot = workspace.Plots:FindFirstChild(animalData.plot)
    local podiums = plot and plot:FindFirstChild("AnimalPodiums")
    local podium = podiums and podiums:FindFirstChild(animalData.slot)
    local spawn = podium and podium.Base:FindFirstChild("Spawn")
    local attach = spawn and spawn:FindFirstChild("PromptAttachment")
    if attach then
        for _, p in ipairs(attach:GetChildren()) do 
            if p:IsA("ProximityPrompt") then 
                return p 
            end 
        end
    end
    return nil
end

local function buildStealCallbacks(prompt)
    if InternalStealCache[prompt] then return end
    
    local data = {
        holdCallbacks = {},
        triggerCallbacks = {},
        ready = true,
    }
    
    local ok1, conns1 = pcall(getconnections, prompt.PromptButtonHoldBegan)
    if ok1 and type(conns1) == "table" then
        for _, conn in ipairs(conns1) do
            if type(conn.Function) == "function" then
                table.insert(data.holdCallbacks, conn.Function)
            end
        end
    end
    
    local ok2, conns2 = pcall(getconnections, prompt.Triggered)
    if ok2 and type(conns2) == "table" then
        for _, conn in ipairs(conns2) do
            if type(conn.Function) == "function" then
                table.insert(data.triggerCallbacks, conn.Function)
            end
        end
    end
    
    if (#data.holdCallbacks > 0) or (#data.triggerCallbacks > 0) then
        InternalStealCache[prompt] = data
    end
end

-- Optimized stealing function (1.3 seconds from second script)
local function executeInternalStealAsync(prompt)
    local data = InternalStealCache[prompt]
    if not data or not data.ready then return end
    
    data.ready = false
    IsStealing = true
    
    task.spawn(function()
        for _, fn in ipairs(data.holdCallbacks) do 
            task.spawn(fn) 
        end
        
        local startTime = tick()
        local stealDuration = 1.3 -- Optimized duration from second script
        while tick() - startTime < stealDuration do
            StealProgress = (tick() - startTime) / stealDuration
            task.wait(0.05)
        end
        StealProgress = 1
        
        for _, fn in ipairs(data.triggerCallbacks) do 
            task.spawn(fn) 
        end
        
        task.wait(0.1)
        data.ready = true
        
        task.wait(0.3)
        IsStealing = false
        StealProgress = 0
    end)
end

-- Function to create auto grab progress bar (SMALLER AND CLEARER)
local function createAutoGrabProgressBar()
    if autoGrabProgressBarFrame then
        autoGrabProgressBarFrame:Destroy()
    end
    
    -- Main frame at top of screen - SMALLER SIZE
    autoGrabProgressBarFrame = Instance.new("Frame", screenGui)
    autoGrabProgressBarFrame.Name = "AutoGrabProgressBar"
    autoGrabProgressBarFrame.Size = UDim2.new(0.5, 0, 0, 15)
    autoGrabProgressBarFrame.Position = UDim2.new(0.25, 0, 0.02, 0)
    autoGrabProgressBarFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
    autoGrabProgressBarFrame.BackgroundTransparency = 0.3
    autoGrabProgressBarFrame.BorderSizePixel = 0
    autoGrabProgressBarFrame.Visible = false
    
    makeCorner(autoGrabProgressBarFrame, 4)
    local frameStroke = makeStroke(autoGrabProgressBarFrame, NEON_PURPLE, 2)
    
    -- Simple progress bar background
    local progressBarBg = Instance.new("Frame", autoGrabProgressBarFrame)
    progressBarBg.Name = "ProgressBarBg"
    progressBarBg.Size = UDim2.new(0.96, 0, 0.5, 0)
    progressBarBg.Position = UDim2.new(0.02, 0, 0.25, 0)
    progressBarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    progressBarBg.BorderSizePixel = 0
    
    makeCorner(progressBarBg, 2)
    
    -- Progress bar fill - THICKER AND CLEARER
    autoGrabProgressBarFill = Instance.new("Frame", progressBarBg)
    autoGrabProgressBarFill.Name = "ProgressBarFill"
    autoGrabProgressBarFill.Size = UDim2.new(0, 0, 1, 0)
    autoGrabProgressBarFill.Position = UDim2.new(0, 0, 0, 0)
    autoGrabProgressBarFill.BackgroundColor3 = NEON_CYAN
    autoGrabProgressBarFill.BorderSizePixel = 0
    
    makeCorner(autoGrabProgressBarFill, 2)
    
    -- Add a bright outline to make it clearly visible
    local fillStroke = Instance.new("UIStroke", autoGrabProgressBarFill)
    fillStroke.Color = Color3.new(1, 1, 1)
    fillStroke.Thickness = 1.5
    fillStroke.Transparency = 0
    
    -- Simple text label
    local label = Instance.new("TextLabel", autoGrabProgressBarFrame)
    label.Name = "Label"
    label.Size = UDim2.new(1, 0, 1, 0)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = "AUTO GRAB"
    label.TextColor3 = Color3.new(1, 1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 10
    label.ZIndex = 2
end

-- SLOWER progress bar update function (0.2 seconds instead of 0.1)
local function updateProgressBar()
    if not CONFIG.AUTO_STEAL_NEAREST or not autoGrabProgressBarFill then return end
    
    if IsStealing then
        -- Smooth progress update
        autoGrabProgressBarFill.Size = UDim2.new(StealProgress, 0, 1, 0)
        
        -- Make the fill very clear with bright colors
        if StealProgress >= 0.95 then
            autoGrabProgressBarFill.BackgroundColor3 = Color3.fromRGB(0, 255, 0) -- Bright green when complete
            autoGrabProgressBarFill.UIStroke.Color = Color3.fromRGB(0, 200, 0)
        elseif StealProgress >= 0.7 then
            autoGrabProgressBarFill.BackgroundColor3 = Color3.fromRGB(255, 165, 0) -- Orange
            autoGrabProgressBarFill.UIStroke.Color = Color3.fromRGB(200, 130, 0)
        else
            autoGrabProgressBarFill.BackgroundColor3 = NEON_CYAN -- Cyan
            autoGrabProgressBarFill.UIStroke.Color = Color3.new(1, 1, 1)
        end
    else
        -- Reset to zero when not stealing
        autoGrabProgressBarFill.Size = UDim2.new(0, 0, 1, 0)
        autoGrabProgressBarFill.BackgroundColor3 = NEON_CYAN
        autoGrabProgressBarFill.UIStroke.Color = Color3.new(1, 1, 1)
    end
end

local function toggleAutoGrab()
    CONFIG.AUTO_STEAL_NEAREST = not CONFIG.AUTO_STEAL_NEAREST
    
    if CONFIG.AUTO_STEAL_NEAREST then
        btnAutoGrab.Text = "Auto Grab: ON"
        btnAutoGrab.TextColor3 = NEON_CYAN
        
        -- Create progress bar if it doesn't exist
        if not autoGrabProgressBarFrame then
            createAutoGrabProgressBar()
        end
        
        -- Show progress bar
        autoGrabProgressBarFrame.Visible = true
        
        -- Start progress bar update loop (SLOWER: 0.2 seconds)
        task.spawn(function()
            while CONFIG.AUTO_STEAL_NEAREST do
                updateProgressBar()
                task.wait(0.2) -- SLOWER: 0.2 seconds instead of 0.1
            end
        end)
    else
        btnAutoGrab.Text = "Auto Grab: OFF"
        btnAutoGrab.TextColor3 = Color3.fromRGB(180, 100, 255)
        
        -- Hide progress bar
        if autoGrabProgressBarFrame then
            autoGrabProgressBarFrame.Visible = false
        end
    end
end

-- BUTTON CONNECTIONS
btnTele.MouseButton1Click:Connect(doComboTP)
btnBlock.MouseButton1Click:Connect(doBlock)
btnFriends.MouseButton1Click:Connect(toggleFriends)
btnAutoGrab.MouseButton1Click:Connect(toggleAutoGrab)

-- *** AUTO BLOCK AFTER STEAL LOOP ***
local hasBlockedForThisItem = false

RunService.RenderStepped:Connect(function()
    if not autoStealBlockActive then return end
    
    local char = LocalPlayer.Character
    if not char then return end
    
    local tool = char:FindFirstChild(TargetToolName)

    if tool then
        if not hasBlockedForThisItem then
            hasBlockedForThisItem = true
            doBlock()
        end
    else
        hasBlockedForThisItem = false
    end
end)

-- *** AUTO STEAL AFTER STEAL TOGGLE ***
btnSteal.MouseButton1Click:Connect(function()
    autoStealBlockActive = not autoStealBlockActive
    if autoStealBlockActive then
        btnSteal.Text = "Auto-Block After Steal: ON"
        btnSteal.TextColor3 = NEON_CYAN
    else
        btnSteal.Text = "Auto-Block After Steal: OFF"
        btnSteal.TextColor3 = Color3.fromRGB(180, 100, 255)
    end
end)

btnAutoSpam.MouseButton1Click:Connect(function()
    autoSpamEnabled = not autoSpamEnabled
    btnAutoSpam.Text = autoSpamEnabled and "Auto-Spam on TP: ON" or "Auto-Spam on TP: OFF"
    btnAutoSpam.TextColor3 = autoSpamEnabled and NEON_CYAN or Color3.fromRGB(180, 100, 255)
end)

-- ==========================================
-- TEIL 2: COMPACT SPAMMER (PINK)
-- ==========================================

local ScreenGui2 = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
ScreenGui2.Name = "Denko_Pink_Spammer"
ScreenGui2.ResetOnSpawn = false

local MainFrame2 = Instance.new("Frame", ScreenGui2)
MainFrame2.Size = UDim2.new(0, 300, 0, 380)
MainFrame2.Position = UDim2.new(1, -320, 1, -400) 
MainFrame2.BackgroundColor3 = Color3.fromRGB(10, 5, 12)
makeCorner(MainFrame2, 12)
local MainStroke2 = makeStroke(MainFrame2, HOT_PINK, 3)

task.spawn(function()
    while true do
        local ti = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        TweenService:Create(MainStroke2, ti, {Color = Color3.new(1,1,1)}):Play()
        task.wait(2)
        TweenService:Create(MainStroke2, ti, {Color = HOT_PINK}):Play()
        task.wait(2)
    end
end)

local Title2 = Instance.new("TextLabel", MainFrame2)
Title2.Text = "Zlx Spammer"; Title2.Size = UDim2.new(1, 0, 0, 40); Title2.BackgroundTransparency = 1; Title2.TextColor3 = HOT_PINK; Title2.Font = Enum.Font.LuckiestGuy; Title2.TextSize = 22

local Scroll2 = Instance.new("ScrollingFrame", MainFrame2)
Scroll2.Size = UDim2.new(1, -16, 1, -55); Scroll2.Position = UDim2.new(0, 8, 0, 45); Scroll2.BackgroundTransparency = 1; Scroll2.ScrollBarThickness = 2; Scroll2.ScrollBarImageColor3 = HOT_PINK; Scroll2.CanvasSize = UDim2.new(0,0,0,0); Scroll2.AutomaticCanvasSize = Enum.AutomaticSize.Y
Instance.new("UIListLayout", Scroll2).Padding = UDim.new(0, 6)

local function createCard(player)
    local Card = Instance.new("Frame", Scroll2)
    Card.Size = UDim2.new(1, -5, 0, 85); Card.BackgroundColor3 = Color3.fromRGB(25, 15, 30); makeCorner(Card, 8); makeStroke(Card, Color3.fromRGB(200, 80, 150), 1)

    local ClickArea = Instance.new("TextButton", Card)
    ClickArea.Size = UDim2.new(1, 0, 1, -30); ClickArea.BackgroundTransparency = 1; ClickArea.Text = ""; ClickArea.ZIndex = 5

    local Avatar = Instance.new("ImageLabel", Card)
    Avatar.Size = UDim2.new(0, 40, 0, 40); Avatar.Position = UDim2.new(0, 8, 0, 8); makeCorner(Avatar, 100); makeStroke(Avatar, HOT_PINK, 1)
    pcall(function() Avatar.Image = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)

    local NameLabel = Instance.new("TextLabel", Card)
    NameLabel.Text = player.DisplayName; NameLabel.Size = UDim2.new(1, -60, 0, 18); NameLabel.Position = UDim2.new(0, 55, 0, 10); NameLabel.BackgroundTransparency = 1; NameLabel.TextColor3 = Color3.new(1,1,1); NameLabel.Font = Enum.Font.GothamBold; NameLabel.TextSize = 15; NameLabel.TextXAlignment = Enum.TextXAlignment.Left

    ClickArea.MouseButton1Click:Connect(function()
        spamTarget(player)
        TweenService:Create(Card, TweenInfo.new(0.15), {BackgroundColor3 = HOT_PINK}):Play()
        task.delay(0.15, function() TweenService:Create(Card, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(25, 15, 30)}):Play() end)
    end)

    local Icons = Instance.new("Frame", Card)
    Icons.Size = UDim2.new(1, -16, 0, 26); Icons.Position = UDim2.new(0, 8, 1, -32); Icons.BackgroundTransparency = 1
    local IL = Instance.new("UIListLayout", Icons); IL.FillDirection = Enum.FillDirection.Horizontal; IL.Padding = UDim.new(0, 5)

    for _, cmd in ipairs(Commands) do
        local b = Instance.new("ImageButton", Icons)
        b.Size = UDim2.new(0, 24, 0, 24); b.Image = cmd.icon; b.BackgroundColor3 = Color3.fromRGB(45, 25, 50); makeCorner(b, 4)
        b.MouseButton1Click:Connect(function() RemotePath:FireServer(RemoteID, player, cmd.id); b.BackgroundColor3 = HOT_PINK; task.wait(0.1); b.BackgroundColor3 = Color3.fromRGB(45, 25, 50) end)
    end
end

local function updatePinkList()
    for _, v in pairs(Scroll2:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
    for _, p in pairs(Players:GetPlayers()) do if p ~= LocalPlayer then createCard(p) end end
end
updatePinkList(); Players.PlayerAdded:Connect(updatePinkList); Players.PlayerRemoving:Connect(updatePinkList)

-- Dragging Pink Spammer
local d2, ds2, sp2
MainFrame2.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then d2 = true; ds2 = i.Position; sp2 = MainFrame2.Position end end)
UserInputService.InputChanged:Connect(function(i) if d2 and i.UserInputType == Enum.UserInputType.MouseMovement then local del = i.Position - ds2; MainFrame2.Position = UDim2.new(sp2.X.Scale, sp2.X.Offset + del.X, sp2.Y.Scale, sp2.Y.Offset + del.Y) end end)
MainFrame2.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then d2 = false end end)

-- Initialize auto grab system
initializeScanner()
createAutoGrabProgressBar()

-- OPTIMIZED AUTO GRAB HEARTBEAT (from second script)
RunService.Heartbeat:Connect(function()
    if not CONFIG.AUTO_STEAL_NEAREST or IsStealing then return end
    
    local hrp = getHRP()
    if not hrp then return end
    
    local nearest, minDist = nil, math.huge
    for _, animalData in ipairs(allAnimalsCache) do
        local dist = (hrp.Position - animalData.worldPosition).Magnitude
        if dist < minDist and dist <= AUTO_STEAL_PROX_RADIUS then
            minDist = dist
            nearest = animalData
        end
    end
    
    if nearest then
        local prompt = findProximityPromptForAnimal(nearest)
        if prompt then 
            buildStealCallbacks(prompt)
            executeInternalStealAsync(prompt)
        end
    end
end)

-- Global Input Handler
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Binds.Teleport then doComboTP()
    elseif input.KeyCode == Binds.Block then doBlock()
    elseif input.KeyCode == Binds.Friends then toggleFriends()
    elseif input.KeyCode == Enum.KeyCode.RightShift then 
        mainFrame.Visible = not mainFrame.Visible
        MainFrame2.Visible = not MainFrame2.Visible
        if autoGrabProgressBarFrame then
            autoGrabProgressBarFrame.Visible = CONFIG.AUTO_STEAL_NEAREST
        end
    end
end)
