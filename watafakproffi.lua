if _G.PrideHubUnload then
    pcall(_G.PrideHubUnload)
    _G.PrideHubUnload = nil
end
if _G.PrideWindow then
    pcall(function() _G.PrideWindow:Destroy() end)
    _G.PrideWindow = nil
end
if _G.PrideGui then
    pcall(function() _G.PrideGui:Destroy() end)
    _G.PrideGui = nil
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local Drawing = Drawing or {}

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

if game.PlaceId ~= 2809202155 then
    warn("[Pride Hub] Внимание! Ты инжектишь скрипт не в YBA.")
    task.spawn(function()
        task.wait(2)
        if Window and Window.Notify then
            Window:Notify({ Title = "Pride Hub", Content = "Ты инжектишь скрипт не в YBA! (ID: " .. game.PlaceId .. ")", Duration = 5 })
        end
    end)
end

local config = {
    Key = "C",
    HideGuiKey = "K",
    FlyKey = "Z",
    Cooldown = 1.5,
    Enabled = false,
    RequireGloves = false,
    IdleEnabled = false,
    IdleTime = 3,
    IdleAnimId = "rbxassetid://104415085160740",
    SP_T_Enabled = false,
    OldSP_Enabled = false,
    OldBoxing_Enabled = false,
    Fly_Enabled = false,
    Fly_Speed = 0.5,
    Fly_NoClip = true,
    Invis_Enabled = false,
    SyncStand_Enabled = false,
    ESP_Enabled = false,
    ESP_ShowHP = true,
    ESP_ShowStand = true,
    ESP_ShowSpec = true,
    ESP_Chams = false,
    ESP_ChamsOutline = true,
    ESP_StunnedIndicator = true,
    HideNick_Enabled = false,
    HideNick_Text = "Pride Hub",
    Watermark_Enabled = true,
    AutoBarrage_Enabled = false,
    AutoBarrage_Dist = 3,
    AutoBarrage_Ping = 15,
    AutoBarrage_Time = 2,
    AutoBarrage_AutoAim = true,
    FOV_Enabled = false,
    AutoBlock_Radius = 15,
    FOV_Value = 70,
    AspectRatio_Enabled = false,
    AspectRatio_Value = 0.8,
    OldWater_Enabled = false,
    AutoBlock_Enabled = false,
    Tracker_Enabled = false,
    ItemESP_Enabled = false,
    Circle_Enabled = false,
    Circle_Color = Color3.fromRGB(255, 255, 255),
    SkyboxColor = "255, 255, 255",
    SFE_Enabled = false,
    SFE_Spam = false,
    SFE_Targets = {},
    InfJump_Enabled = false,
    BloodSeeker_Enabled = false,
    LowHpSound_Enabled = false
}

local configPath = "PrideHub_V12_Config.json"

local function saveConfig()
    if writefile then
        pcall(function()
            local toSave = {}
            for k, v in pairs(config) do
                if k ~= "Circle_Color" and k ~= "SFE_Targets" then
                    toSave[k] = v
                end
            end
            toSave.Circle_Color = {config.Circle_Color.R, config.Circle_Color.G, config.Circle_Color.B}
            writefile(configPath, HttpService:JSONEncode(toSave))
        end)
    end
end

local function loadConfig()
    if isfile and isfile(configPath) then
        pcall(function()
            local decoded = HttpService:JSONDecode(readfile(configPath))
            for k, v in pairs(decoded) do
                if k == "Circle_Color" and type(v) == "table" then
                    config.Circle_Color = Color3.fromRGB(v[1], v[2], v[3])
                elseif config[k] ~= nil then
                    config[k] = v
                end
            end
        end)
    end
end
loadConfig()

local OldSP_StandAnimId = "rbxassetid://6048287469"
local OldSP_UserAnimId = "rbxassetid://6048287117"
local InvisAnimId = "rbxassetid://72675993856360"
local SP_T_KEY = "T"
local DEFAULT_WALKSPEED = 16
local randomTag = tostring(math.random(100000, 999999))
local currentWeatherIndex = 1
local weatherValues = {"Sunny", "Rainy", "Foggy", "Snowy"}
local originalFOV = camera.FieldOfView

local OldBoxing_AnimId1 = "rbxassetid://11886827025"
local OldBoxing_AnimId2 = "rbxassetid://11886825775"
local OldBoxing_Replacement1 = "rbxassetid://4211804997"
local OldBoxing_Replacement2 = "rbxassetid://4095625816"
local oldBoxingTracks = {}

local AutoBlockTimings = {
    ["4812642386"] = { delay = 462, hold = 500 },
    ["4096014941"] = { delay = 295, hold = 500 },
    ["4095625816"] = { delay = 205, hold = 500 },
    ["4139919881"] = { delay = 205, hold = 500 },
    ["4211804997"] = { delay = 258, hold = 500 },
    ["11886826413"] = { delay = 0, hold = 500 },
    ["10444683732"] = { delay = 76, hold = 500 },
    ["12733014191"] = { delay = 300, hold = 500 },
    ["5227558947"] = { delay = 424, hold = 500 },
    ["6049426097"] = { delay = 242, hold = 500 },
    ["6704817082"] = { delay = 212, hold = 500 },
    ["7250792726"] = { delay = 242, hold = 500 },
    ["6835249882"] = { delay = 205, hold = 500 },
    ["4608512208"] = { delay = 242, hold = 970 },
    ["4595562165"] = { delay = 205, hold = 500 },
    ["11886825775"] = { delay = 121, hold = 500 },
    ["12733014191"] = { delay = 394, hold = 500 },
    ["10443021814"] = { delay = 242, hold = 500 },
}

local StunAnimIds = {
    ["12583470482"] = true,
    ["11887114574"] = true,
}

local lastDashTime = 0
local lastSPTTime = 0
local spTSpinning = false
local shuffleBlockUntil = 0
local oldSPTrack = nil
local oldSPStandTrack = nil
local invisTrack = nil
local idleTrack = nil
local idleTimer = 0
local idlePlaying = false
local connections = {}
local autoBlocking = false
local autoBlockEnd = 0
local isPlayerHoldingE = false
local isDelayActive = false
local barrageTarget = nil
local originalAutoRotate = true
local blockConn = nil
local barrageRestartCount = 0
local oldWaterOriginalColor = Color3.fromRGB(0, 0, 0)
local autoBlockBusy = false
local autoBlockLastTime = 0
local autoBlockCooldown = 1
local autoBlockPlayedAnims = {}
local skyboxOriginalColor = nil
local infJumpConn = nil
local circlePart = nil
local aspectConn = nil
local bloodRainParts = {}
local bloodSound = nil
local originalStandColors = {}
local lowHpSoundPlayed = false

local bloodSound_Death = nil
local bloodSeekerConnections = {}
local bloodDeathConn = nil
local bloodSeekerLoop = nil
local bloodRainLoop = nil
local skyboxOriginalBrightness = nil
local bloodMinuteLoop = nil
local bloodFogReloadConn = nil
local bloodSound_Minute = nil
local skyboxOriginalFogEnd = nil
local skyboxOriginalFogStart = nil

local trackers = {}
local itemESPObjects = {}
local sfeTargets = {}

local friendsList = {}
local friendsLoaded = false

task.spawn(function()
    pcall(function()
        local success, pages = pcall(function()
            return Players:GetFriendsAsync(player.UserId)
        end)
        if success and pages then
            while true do
                for _, friend in ipairs(pages:GetCurrentPage()) do
                    friendsList[friend.Id] = true
                end
                if pages.IsFinished then break end
                pages:AdvanceToNextPageAsync()
            end
        end
        friendsLoaded = true
    end)
end)

Players.PlayerAdded:Connect(function(newPlayer)
    if not friendsLoaded then return end
    pcall(function()
        local success, isFriend = pcall(function()
            return player:IsFriendsWith(newPlayer.UserId)
        end)
        if success and isFriend then
            friendsList[newPlayer.UserId] = true
        end
    end)
end)

local OldNamecallTP
OldNamecallTP = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    local Arguments = {...}
    local Method = getnamecallmethod()
    if Method == "InvokeServer" and Arguments[1] == "idklolbrah2de" then
        return "  ___XP DE KEY"
    end
    return OldNamecallTP(self, ...)
end))

if not _G.PrideAbilityBlocker then
    _G.PrideAbilityBlocker = true
end

local function hasBoxingGloves()
    local character = player.Character
    if not character then return false end
    for _, tool in ipairs(character:GetChildren()) do
        if tool:IsA("Tool") then
            local name = tostring(tool.Name):lower()
            if name:find("boxing") or name:find("glove") then return true end
        end
    end
    return false
end

local function getStandMorph()
    local living = Workspace:FindFirstChild("Living")
    if not living then return nil end
    local livingPlayer = living:FindFirstChild(player.Name)
    if not livingPlayer then return nil end
    return livingPlayer:FindFirstChild("StandMorph")
end

local function doShuffle()
    if not config.Enabled then return end
    if config.RequireGloves and not hasBoxingGloves() then return end
    if tick() - lastDashTime < config.Cooldown then return end
    local character = player.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    lastDashTime = tick()
    shuffleBlockUntil = tick() + 0.15
    
    if _G.PrideCreateCooldown then
        _G.PrideCreateCooldown("MOVE STACKING SHUFFLE", config.Cooldown, config.Cooldown, false)
        task.delay(0.2, function() _G.PrideCreateCooldown("Shuffle Repair", 0.1, 0.1, true) end)
    end
    
    firesignal(ReplicatedStorage.ClientFX.OnClientEvent, 
        "Boxing Shuffle",
        {
            Windup_Speed = 1,
            ExtraDashPower = 1.5,
            Windup_Duration = 0.3,
            Origin = hrp
        }
    )
end

local function doSpin()
    if not config.SP_T_Enabled then return end
    if spTSpinning then return end
    
    local hud = player.PlayerGui:FindFirstChild("HUD")
    if hud and hud:FindFirstChild("Cooldowns") and hud.Cooldowns:FindFirstChild("Frame") then
        local sfCD = hud.Cooldowns.Frame:FindFirstChild("STAR FINGER")
        if sfCD then
            local cdVal = sfCD:FindFirstChild("Cooldown")
            if cdVal and cdVal.Value > 0 then return end
        end
    end

    local character = player.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not hrp or not humanoid then return end
    
    spTSpinning = true
    lastSPTTime = tick()
    local originalAutoRotate = humanoid.AutoRotate
    humanoid.AutoRotate = false
    local startTime = tick()
    
    local spinConn
    spinConn = RunService.Heartbeat:Connect(function()
        if tick() - startTime >= 1.2 then
            spinConn:Disconnect()
            spTSpinning = false
            if humanoid and humanoid.Parent then humanoid.AutoRotate = originalAutoRotate end
            return
        end
        local hrpNow = character:FindFirstChild("HumanoidRootPart")
        if not hrpNow then spinConn:Disconnect() return end
        local pos = hrpNow.Position
        local currentYaw = math.atan2(-hrpNow.CFrame.LookVector.X, -hrpNow.CFrame.LookVector.Z)
        hrpNow.CFrame = CFrame.new(pos) * CFrame.Angles(0, currentYaw + math.rad(150), 0)
    end)
    table.insert(connections, spinConn)
end

local FlyState = { Keys = {W = 0, A = 0, S = 0, D = 0}, Connections = {} }
local KeyInfo = {
    W = {Operator = "+", Direction = "LookVector"},
    A = {Operator = "-", Direction = "RightVector"},
    S = {Operator = "-", Direction = "LookVector"},
    D = {Operator = "+", Direction = "RightVector"},
}

local function getCharacter() return player.Character or player.CharacterAdded:Wait() end
local function getHRP() local ch = getCharacter() return ch and ch:FindFirstChild("HumanoidRootPart") end
local function getHumanoid() local ch = getCharacter() return ch and ch:FindFirstChildWhichIsA("Humanoid") end
local function getHorse() return Workspace:FindFirstChild(player.Name .. "'s Horse") end
local function getMass(model) local mass = 0 for _, v in pairs(model:GetDescendants()) do if v:IsA("BasePart") then mass = mass + v:GetMass() end end return mass end
local function mathOp(op, a, b) if op == "-" then return a - b elseif op == "+" then return a + b end end

local function clearFlyConnections()
    for _, c in pairs(FlyState.Connections) do pcall(function() c:Disconnect() end) end
    FlyState.Connections = {}
end

local function enableFlyNoClip()
    local ch = player.Character
    if not ch then return end
    FlyState.NoClipConnection = RunService.Stepped:Connect(function()
        local char = player.Character
        if not char then return end
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
    end)
end

local function disableFlyNoClip()
    if FlyState.NoClipConnection then
        pcall(function() FlyState.NoClipConnection:Disconnect() end)
        FlyState.NoClipConnection = nil
    end
    local char = player.Character
    if char then
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = true end
        end
    end
end

local function enableFly()
    if FlyState.Enabled then return end
    FlyState.Enabled = true
    for key in pairs(FlyState.Keys) do
        if UserInputService:IsKeyDown(Enum.KeyCode[key]) then FlyState.Keys[key] = 1 end
    end
    table.insert(FlyState.Connections, UserInputService.InputBegan:Connect(function(key, typing)
        if typing then return end
        local name = key.KeyCode.Name
        if FlyState.Keys[name] ~= nil then FlyState.Keys[name] = 1 end
    end))
    table.insert(FlyState.Connections, UserInputService.InputEnded:Connect(function(key, typing)
        if typing then return end
        local name = key.KeyCode.Name
        if FlyState.Keys[name] ~= nil then FlyState.Keys[name] = 0 end
    end))
    if config.Fly_NoClip then enableFlyNoClip() end
    table.insert(FlyState.Connections, RunService.RenderStepped:Connect(function()
        if not FlyState.Enabled then return end
        local char = player.Character
        local hum = getHumanoid()
        local hrp = getHRP()
        if not char or not hum or not hrp then return end
        local horse = getHorse()
        local onHorse = horse and horse:FindFirstChild("Seat") and horse.Seat.Occupant == hum
        if not onHorse then
            hum.WalkSpeed = 0
            hum.JumpPower = 0
            hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + Workspace.CurrentCamera.CFrame.LookVector)
            local mass = getMass(char)
            local velocity = Vector3.new(0, mass / Workspace.Gravity, 0)
            for key, pressed in pairs(FlyState.Keys) do
                if pressed ~= 0 then
                    velocity = mathOp(KeyInfo[key].Operator, velocity, hrp.CFrame[KeyInfo[key].Direction] * (config.Fly_Speed * 25) * mass)
                end
            end
            hrp.Velocity = velocity
        else
            local horseHum = horse:FindFirstChildWhichIsA("Humanoid")
            local primary = horse.PrimaryPart
            if horseHum then horseHum.WalkSpeed = 0 horseHum.JumpPower = 0 end
            local speedVal = horse:FindFirstChild("Speed")
            if speedVal then speedVal.Value = 0 end
            if primary then
                primary.CFrame = CFrame.new(primary.Position, primary.Position + Workspace.CurrentCamera.CFrame.LookVector)
                local mass = getMass(horse)
                local velocity = Vector3.new(0, mass / Workspace.Gravity, 0)
                for key, pressed in pairs(FlyState.Keys) do
                    if pressed ~= 0 then
                        velocity = mathOp(KeyInfo[key].Operator, velocity, primary.CFrame[KeyInfo[key].Direction] * (config.Fly_Speed * 25) * mass)
                    end
                end
                primary.Velocity = velocity
            end
        end
    end))
end

local function disableFly()
    if not FlyState.Enabled then return end
    FlyState.Enabled = false
    clearFlyConnections()
    disableFlyNoClip()
    local hum = getHumanoid()
    if hum then hum.WalkSpeed = DEFAULT_WALKSPEED end
end

local function ToggleBloodSeeker(state)
    config.BloodSeeker_Enabled = state

    local function clearBloodConnections()
        for _, c in ipairs(bloodSeekerConnections) do pcall(function() c:Disconnect() end) end
        bloodSeekerConnections = {}
        if bloodDeathConn then pcall(function() bloodDeathConn:Disconnect() end) bloodDeathConn = nil end
        if bloodSeekerLoop then bloodSeekerLoop:Disconnect() bloodSeekerLoop = nil end
        if bloodRainLoop then bloodRainLoop:Disconnect() bloodRainLoop = nil end
        if bloodMinuteLoop then bloodMinuteLoop:Disconnect() bloodMinuteLoop = nil end
        if bloodFogReloadConn then bloodFogReloadConn:Disconnect() bloodFogReloadConn = nil end
    end

    local function PaintStand()
        local living = Workspace:FindFirstChild("Living")
        if not living then return end
        local standMorph = living:FindFirstChild(player.Name) and living[player.Name]:FindFirstChild("StandMorph")
        if not standMorph then return end

        for _, part in ipairs(standMorph:GetDescendants()) do
            if part:IsA("BasePart") then
                if originalStandColors[part] == nil then
                    originalStandColors[part] = part.Color
                end
                part.Color = Color3.fromRGB(255, 0, 0)
            end
        end
    end

    local function restoreStandColors()
        local living = Workspace:FindFirstChild("Living")
        if living and living:FindFirstChild(player.Name) and living[player.Name]:FindFirstChild("StandMorph") then
            local standMorph = living[player.Name].StandMorph
            for part, color in pairs(originalStandColors) do
                if part and part.Parent then
                    part.Color = color
                end
            end
        end
        originalStandColors = {}
    end

    local function renameGloves()
        local containers = {}
        if player.Character then table.insert(containers, player.Character) end
        local backpack = player:FindFirstChild("Backpack")
        if backpack then table.insert(containers, backpack) end
        for _, container in ipairs(containers) do
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") then
                    local name = tostring(tool.Name):lower()
                    if name:find("boxing") or name:find("glove") then
                        tool.Name = "Blades of the Flayed Twins"
                    end
                end
            end
        end
    end

    local function playDeathSound()
        if not bloodSound_Death then return end
        pcall(function()
            bloodSound_Death:Stop()
            bloodSound_Death:Play()
        end)
    end

    local function applyFog()
        local lighting = game:GetService("Lighting")
        lighting.FogColor = Color3.fromRGB(100, 0, 0)
        lighting.FogEnd = 250
        lighting.FogStart = 0
        lighting.Brightness = 0.5
    end

    if state then
        local lighting = game:GetService("Lighting")
        skyboxOriginalColor = lighting.FogColor
        skyboxOriginalFogEnd = lighting.FogEnd
        skyboxOriginalFogStart = lighting.FogStart
        skyboxOriginalBrightness = lighting.Brightness
        applyFog()

        local map = Workspace:FindFirstChild("Map")
        if map and map:FindFirstChild("IMPORTANT") and map.IMPORTANT:FindFirstChild("Ocean") then
            local ocean = map.IMPORTANT.Ocean
            oldWaterOriginalColor = ocean.Color
            ocean.Color = Color3.fromRGB(120, 0, 0)
        end

        if bloodSound then bloodSound:Destroy() bloodSound = nil end
        bloodSound = Instance.new("Sound")
        bloodSound.SoundId = "rbxassetid://98363551266089"
        bloodSound.Volume = 0.8
        bloodSound.Looped = false
        bloodSound.Parent = game:GetService("SoundService")
        bloodSound:Play()

        if bloodSound_Death then bloodSound_Death:Destroy() bloodSound_Death = nil end
        bloodSound_Death = Instance.new("Sound")
        bloodSound_Death.Name = "BloodSeekerDeathSound"
        bloodSound_Death.SoundId = "rbxassetid://99668121598953"
        bloodSound_Death.Volume = 2
        bloodSound_Death.Parent = game:GetService("SoundService")

        if bloodSound_Minute then bloodSound_Minute:Destroy() bloodSound_Minute = nil end
        bloodSound_Minute = Instance.new("Sound")
        bloodSound_Minute.Name = "BloodSeekerMinuteSound"
        bloodSound_Minute.SoundId = "rbxassetid://81121056202434"
        bloodSound_Minute.Volume = 0.9
        bloodSound_Minute.Looped = false
        bloodSound_Minute.Parent = game:GetService("SoundService")

        if bloodMinuteLoop then bloodMinuteLoop:Disconnect() end
        bloodMinuteLoop = task.spawn(function()
            while config.BloodSeeker_Enabled do
                task.wait(60)
                if not config.BloodSeeker_Enabled then break end
                if bloodSound_Minute and bloodSound_Minute.Parent then
                    pcall(function()
                        bloodSound_Minute:Stop()
                        bloodSound_Minute:Play()
                    end)
                end
            end
        end)

        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                local hl = Chams[p]
                if hl then
                    hl.FillColor = Color3.fromRGB(200, 0, 0)
                end
            end
        end

        originalStandColors = {}
        PaintStand()

        local oldRain = workspace:FindFirstChild("BloodRainModel")
        if oldRain then oldRain:Destroy() end

        local rainModel = Instance.new("Model")
        rainModel.Name = "BloodRainModel"
        
        local adorneePart = Instance.new("Part")
        adorneePart.Name = "RainAdornee"
        adorneePart.Size = Vector3.new(1, 1, 1)
        adorneePart.Transparency = 1
        adorneePart.CanCollide = false
        adorneePart.Anchored = true
        adorneePart.Parent = rainModel

        local attach = Instance.new("Attachment")
        attach.Parent = adorneePart

        local bbg = Instance.new("BillboardGui")
        bbg.Name = "BloodRainGui"
        bbg.Size = UDim2.new(1, 0, 1, 0) 
        bbg.AlwaysOnTop = true
        bbg.LightInfluence = 0
        bbg.Adornee = attach
        bbg.Parent = adorneePart
        
        rainModel.Parent = workspace
        bloodRainParts = {}

        for i = 1, 75 do
            local drop = Instance.new("Frame")
            drop.Size = UDim2.fromOffset(math.random(1, 3), math.random(8, 24))
            drop.Position = UDim2.new(math.random(), 0, math.random(-1, 0), 0)
            drop.BackgroundColor3 = Color3.fromRGB(math.random(120, 255), 0, 0)
            drop.BackgroundTransparency = 0
            drop.BorderSizePixel = 0
            drop.ZIndex = 2
            drop.Parent = bbg
            table.insert(bloodRainParts, {frame = drop, speed = math.random(4, 9) / 100})
        end

        if bloodRainLoop then bloodRainLoop:Disconnect() end
        bloodRainLoop = RunService.RenderStepped:Connect(function()
            if not config.BloodSeeker_Enabled then return end
            if not adorneePart or not adorneePart.Parent then return end
            
            local cam = workspace.CurrentCamera
            if cam then
                adorneePart.CFrame = cam.CFrame * CFrame.new(0, 0, -5)
            end
            
            for _, data in ipairs(bloodRainParts) do
                local drop = data.frame
                if drop and drop.Parent then
                    local p = drop.Position
                    local newY = p.Y.Scale + data.speed
                    if newY > 1 then
                        newY = -0.1
                        drop.Position = UDim2.new(math.random(), 0, newY, 0)
                        drop.BackgroundColor3 = Color3.fromRGB(math.random(120, 255), 0, 0)
                    else
                        drop.Position = UDim2.new(p.X.Scale, p.X.Offset, newY, p.Y.Offset)
                    end
                end
            end
        end)
        table.insert(bloodSeekerConnections, bloodRainLoop)

        if bloodSeekerLoop then bloodSeekerLoop:Disconnect() end
        bloodSeekerLoop = RunService.Heartbeat:Connect(function()
            if not config.BloodSeeker_Enabled then return end
            PaintStand()
            renameGloves()
            local lighting = game:GetService("Lighting")
            if lighting.FogColor ~= Color3.fromRGB(100, 0, 0) then
                applyFog()
            end
        end)
        table.insert(bloodSeekerConnections, bloodSeekerLoop)

        if bloodDeathConn then bloodDeathConn:Disconnect() end
        bloodDeathConn = RunService.Heartbeat:Connect(function()
            if not config.BloodSeeker_Enabled then return end
            local myChar = player.Character
            local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if not myHrp then return end
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= player and p.Character then
                    local hum = p.Character:FindFirstChildOfClass("Humanoid")
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if hum and hrp then
                        if hum.Health <= 0 then
                            if (hrp.Position - myHrp.Position).Magnitude <= 50 then
                                if not p:GetAttribute("BloodSeekerDeathPlayed") then
                                    p:SetAttribute("BloodSeekerDeathPlayed", true)
                                    playDeathSound()
                                end
                            end
                        else
                            p:SetAttribute("BloodSeekerDeathPlayed", nil)
                        end
                    end
                end
            end
        end)
        table.insert(bloodSeekerConnections, bloodDeathConn)

        if bloodFogReloadConn then bloodFogReloadConn:Disconnect() end
        bloodFogReloadConn = player.CharacterAdded:Connect(function()
            if not config.BloodSeeker_Enabled then return end
            task.delay(3, function()
                if config.BloodSeeker_Enabled then
                    applyFog()
                end
            end)
        end)
        table.insert(bloodSeekerConnections, bloodFogReloadConn)

        if Window then Window:Notify({Title="Blood Seeker", Content="Mode Enabled"}) end
    else
        clearBloodConnections()

        local lighting = game:GetService("Lighting")
        lighting.FogColor = skyboxOriginalColor or Color3.fromRGB(255, 255, 255)
        lighting.FogEnd = skyboxOriginalFogEnd or 100000
        lighting.FogStart = skyboxOriginalFogStart or 0
        lighting.Brightness = skyboxOriginalBrightness or 2

        local map = Workspace:FindFirstChild("Map")
        if map and map:FindFirstChild("IMPORTANT") and map.IMPORTANT:FindFirstChild("Ocean") then
            local ocean = map.IMPORTANT.Ocean
            ocean.Color = oldWaterOriginalColor
        end

        if bloodSound then bloodSound:Destroy() bloodSound = nil end
        if bloodSound_Death then bloodSound_Death:Destroy() bloodSound_Death = nil end
        if bloodSound_Minute then bloodSound_Minute:Destroy() bloodSound_Minute = nil end

        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                local hl = Chams[p]
                if hl then
                    hl.FillColor = Color3.fromRGB(160, 80, 255)
                end
            end
            p:SetAttribute("BloodSeekerDeathPlayed", nil)
        end

        restoreStandColors()

        local rainModel = workspace:FindFirstChild("BloodRainModel")
        if rainModel then rainModel:Destroy() end
        bloodRainParts = {}
    end
end

local AIRFLOW_LIBRARY_URL = "https://raw.githubusercontent.com/VoidYBA/gulya/refs/heads/main/airflownewrep"
local libraryOk, AirflowLibrary = pcall(function()
    local source = game:HttpGet(AIRFLOW_LIBRARY_URL)
    assert(type(source) == "string" and #source > 0, "The Airflow library returned an empty response")

    if not source:find("function Window:_revealCards", 1, true)
        and not source:find("function Window._revealCards", 1, true) then
        local fallback = [[
if type(Window) == "table" and type(Window._revealCards) ~= "function" then
    function Window:_revealCards(tab, delay)
        if type(tab) ~= "table" or not tab.List then return end
        local list = tab.List
        pcall(function() list.CanvasPosition = Vector2.new(0, 0) end)
        for _, item in ipairs(list:GetChildren()) do
            if item:IsA("GuiObject") then
                item.Visible = true
                local scale = item:FindFirstChildOfClass("UIScale")
                if scale then scale.Scale = 1 end
            end
        end
    end
end
]]
        local patched, count = source:gsub("return%s+Library%s*$", fallback .. "\nreturn Library")
        if count > 0 then source = patched end
    end

    if not source:find("AF_ROBUST_VIEWPORT_PAIRING", 1, true) then
        local pairStart = source:find("local function viewerPair(a, b, list)", 1, true)
        local pairEnd = pairStart and source:find("local function wrapAngle", pairStart, true)
        if pairStart and pairEnd then
            local pairPatch = [[local AF_ROBUST_VIEWPORT_PAIRING = true
local function viewerPair(a, b, list)
    if not a or not b then return end
    if b:IsA("BasePart") then
        pcall(function() b.Anchored = true end)
        if a:IsA("BasePart") then list[#list + 1] = { a, b } end
    end
    local sourceChildren, cloneChildren = a:GetChildren(), b:GetChildren()
    local used = {}
    for _, sourceChild in ipairs(sourceChildren) do
        local matchIndex
        for index, cloneChild in ipairs(cloneChildren) do
            if not used[index] and cloneChild.Parent
                and cloneChild.Name == sourceChild.Name
                and cloneChild.ClassName == sourceChild.ClassName then
                matchIndex = index
                break
            end
        end
        if matchIndex then
            used[matchIndex] = true
            local cloneChild = cloneChildren[matchIndex]
            if VIEWER_STRIP[cloneChild.ClassName] then
                cloneChild:Destroy()
            else
                viewerPair(sourceChild, cloneChild, list)
            end
        end
    end
end
]]
            source = source:sub(1, pairStart - 1) .. pairPatch .. source:sub(pairEnd)
        end
    end

    if not source:find("AF_SAFE_VIEWPORT_BOUNDS", 1, true) then
        local boundsStart, boundsEnd = source:find("local cf, size = model:GetBoundingBox()", 1, true)
        if boundsStart and boundsEnd then
            local boundsPatch = [[local AF_SAFE_VIEWPORT_BOUNDS = true
local cf, size
local boundsOk = pcall(function() cf, size = model:GetBoundingBox() end)
if (not boundsOk or not cf or not size) and src:IsA("Model") then
    pcall(function() cf, size = src:GetBoundingBox() end)
end
if not cf or not size then
    local fallbackPart = list[1] and list[1][2]
    if fallbackPart and fallbackPart.Parent then
        cf, size = fallbackPart.CFrame, fallbackPart.Size
    else
        clone:Destroy()
        setEmpty(true, "Nothing to show")
        return
    end
end
]]
            source = source:sub(1, boundsStart - 1) .. boundsPatch .. source:sub(boundsEnd + 1)
        end
    end

    local toggleMarker = 'cfg, card, st = baseCard(self, cfg, { Title = "Name", Description = "Desc", CurrentValue = "Default", Value = "Default" }, "TextButton", 56, "Toggle")'
    local toggleStart, toggleEnd = source:find(toggleMarker, 1, true)
    if toggleStart and toggleEnd and not source:find('Text = "LOCKED"', toggleEnd, true) then
        local lockVisual = [[
    if cfg.Locked == true then
        local lockedLabel = mkText {
            AnchorPoint = Vector2.new(1, .5),
            Position = UDim2.new(1, -58, .5, 0),
            Size = UDim2.fromOffset(48, 14),
            Text = "LOCKED",
            TextSize = 9,
            TextColor3 = Theme.Warning,
            TextXAlignment = Enum.TextXAlignment.Center,
            FontFace = Fonts.Bold,
            ZIndex = card.ZIndex + 3,
            Parent = card,
        }
    end
]]
        source = source:sub(1, toggleEnd) .. lockVisual .. source:sub(toggleEnd + 1)
    end
    local setMarker = 'function obj:Set(v, silent)\n\t\tv = v == true'
    local setReplacement = 'function obj:Set(v, silent)\n\t\tif cfg.Locked == true then return end\n\t\tv = v == true'
    local setStart, setEnd = source:find(setMarker, 1, true)
    if setStart and setEnd and not source:find('if cfg.Locked == true then return end', setStart, true) then
        source = source:sub(1, setStart - 1) .. setReplacement .. source:sub(setEnd + 1)
    end

    local initialToggleCallback = 'if obj.Value then fire(cfg.Callback, true) end'
    local guardedInitialCallback = 'if obj.Value and cfg.Locked ~= true then fire(cfg.Callback, true) end'
    local initialStart, initialEnd = source:find(initialToggleCallback, 1, true)
    if initialStart and initialEnd then
        source = source:sub(1, initialStart - 1) .. guardedInitialCallback .. source:sub(initialEnd + 1)
    end

    local chunk, compileError = loadstring(source)
    assert(chunk, compileError or "Could not compile Airflow library")
    return chunk()
end)

if not libraryOk or type(AirflowLibrary) ~= "table" then
    warn("[Pride Hub] Could not load the Airflow library: " .. tostring(AirflowLibrary))
    return
end

pcall(function()
    AirflowLibrary:PreloadIcons()
end)

local Window = AirflowLibrary:CreateWindow({
    Name = "Pride Hub",
    Title = "Pride Hub",
    Theme = "Default",
    LoadingSubtitle = "script by Profi",
    Icon = "",
    Size = UDim2.fromOffset(800, 600),
    MinSize = Vector2.new(700, 500),
    MaxSize = Vector2.new(1400, 1000),
    ToggleUIKeybind = "RightControl",
    OpenButton = { Title = "Pride Hub", Icon = "" },
    KeepOnScreen = true,
    MaxNotifications = 4,
    Loading = {
        Enabled = true,
        Duration = 1.1,
        Title = "Pride Hub",
        Text = "Preparing Pride Hub",
        Steps = { "Loading components", "Building controls", "Ready" },
    },
    ConfigurationSaving = {
        Enabled = false,
    },
    Parent = game:GetService("CoreGui"),
})
_G.PrideWindow = Window

if type(Window) == "table" and type(Window.SetTheme) == "function" then
    pcall(function() Window:SetTheme("Default") end)
elseif type(Window) == "table" and type(Window.Raw) == "table" and type(Window.Raw.SetTheme) == "function" then
    pcall(function() Window.Raw:SetTheme("Default") end)
end
if type(Window) == "table" and type(Window.Raw) == "table" and type(Window.Raw.ApplyTheme) == "function" then
    pcall(function() Window.Raw:ApplyTheme("Default") end)
end
if type(Window) == "table" and type(Window.Raw) == "table" and type(Window.Raw.Options) == "table" then
    pcall(function() Window.Raw.Options.Theme = "Default" end)
end
if type(AirflowLibrary) == "table" and type(AirflowLibrary.Themes) == "table" and AirflowLibrary.Themes.Default then
    pcall(function()
        local Theme = AirflowLibrary.Themes.Default
        if type(Theme) == "table" then
            for k, v in pairs(Theme) do
                if type(AirflowLibrary.Theme) == "table" then AirflowLibrary.Theme[k] = v end
            end
        end
    end)
end

local PlayerTab = Window:Tab({ Title = "Player 🏃", Icon = "user" })
local ModifiersTab = Window:Tab({ Title = "Modifiers ✨", Icon = "sparkles" })
local VisualsTab = Window:Tab({ Title = "Visuals 👁", Icon = "eye" })
local SettingsTab = Window:Tab({ Title = "Settings ⚙", Icon = "settings" })

local PlayerSection1 = PlayerTab:Section({ Title = "Move Stacking Boxing Shuffle" })
PlayerSection1:Toggle({ Title = "Enable MS Shuffle", Value = config.Enabled, Callback = function(v) config.Enabled = v saveConfig() end })
PlayerSection1:Toggle({ Title = "Require Gloves", Value = config.RequireGloves, Callback = function(v) config.RequireGloves = v saveConfig() end })
PlayerSection1:Slider({ Title = "Cooldown", Min = 0.1, Max = 5, Step = 0.1, Default = config.Cooldown, Callback = function(v) config.Cooldown = v saveConfig() end })
PlayerSection1:Input({ Title = "Shuffle Keybind", Value = config.Key, Placeholder = "Key", Callback = function(v) config.Key = v saveConfig() end })

local PlayerSection2 = PlayerTab:Section({ Title = "Fly" })
PlayerSection2:Toggle({ Title = "Enable Fly", Value = config.Fly_Enabled, Callback = function(v) config.Fly_Enabled = v if v then enableFly() else disableFly() end saveConfig() end })
PlayerSection2:Input({ Title = "Fly Keybind", Value = config.FlyKey, Placeholder = "Key", Callback = function(v) config.FlyKey = v saveConfig() end })
PlayerSection2:Toggle({ Title = "Fly NoClip", Value = config.Fly_NoClip, Callback = function(v) config.Fly_NoClip = v saveConfig() end })
PlayerSection2:Slider({ Title = "Fly Speed", Min = 0.1, Max = 5, Step = 0.1, Default = config.Fly_Speed, Callback = function(v) config.Fly_Speed = v saveConfig() end })

local PlayerSection3 = PlayerTab:Section({ Title = "Instant Jump (No CD)" })
PlayerSection3:Toggle({ Title = "Enable Instant Jump", Value = config.InfJump_Enabled, Callback = function(v)
    config.InfJump_Enabled = v
    if v then
        if infJumpConn then infJumpConn:Disconnect() end
        infJumpConn = RunService.Heartbeat:Connect(function()
            local char = player.Character
            if char and config.InfJump_Enabled then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.UseJumpPower = true
                    hum.JumpPower = 50
                    if hum:GetState() == Enum.HumanoidStateType.Landed or hum:GetState() == Enum.HumanoidStateType.Running then
                        hum.JumpPower = 50
                    end
                end
            end
        end)
    else
        if infJumpConn then infJumpConn:Disconnect() infJumpConn = nil end
    end
    saveConfig()
end })

local PlayerSection4 = PlayerTab:Section({ Title = "Invisible" })
PlayerSection4:Toggle({ Title = "Enable Invis", Value = config.Invis_Enabled, Callback = function(v)
    config.Invis_Enabled = v
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if v then
        local anim = Instance.new("Animation")
        anim.AnimationId = InvisAnimId
        invisTrack = hum:LoadAnimation(anim)
        invisTrack.Looped = true
        invisTrack:Play()
        invisTrack.TimePosition = 0.3
        invisTrack:AdjustWeight(1, 0.2)
        hum.WalkSpeed = 0
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    else
        if invisTrack then invisTrack:Stop() invisTrack = nil end
        hum.WalkSpeed = DEFAULT_WALKSPEED
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = true end
        end
    end
    saveConfig()
end })

local PlayerSection5 = PlayerTab:Section({ Title = "Auto Barrage" })
PlayerSection5:Toggle({ Title = "Enable Auto Barrage", Value = config.AutoBarrage_Enabled, Callback = function(v) config.AutoBarrage_Enabled = v saveConfig() end })
PlayerSection5:Toggle({ Title = "Auto-Aim to Enemy", Value = config.AutoBarrage_AutoAim, Callback = function(v) config.AutoBarrage_AutoAim = v saveConfig() end })
PlayerSection5:Slider({ Title = "Distance (Studs)", Min = 1, Max = 7, Step = 1, Default = config.AutoBarrage_Dist, Callback = function(v) config.AutoBarrage_Dist = v saveConfig() end })
PlayerSection5:Slider({ Title = "Ping/Delay (ms)", Min = 0, Max = 100, Step = 1, Default = config.AutoBarrage_Ping, Callback = function(v) config.AutoBarrage_Ping = v saveConfig() end })
PlayerSection5:Slider({ Title = "Barrage Time (s)", Min = 0, Max = 6, Step = 0.1, Default = config.AutoBarrage_Time, Callback = function(v) config.AutoBarrage_Time = v saveConfig() end })

local PlayerSection6 = PlayerTab:Section({ Title = "Auto Block (F)" })
PlayerSection6:Toggle({ Title = "Enable Auto Block", Value = config.AutoBlock_Enabled, Callback = function(v) config.AutoBlock_Enabled = v saveConfig() end })
PlayerSection6:Slider({ Title = "Scan Radius (Studs)", Min = 5, Max = 50, Step = 1, Default = config.AutoBlock_Radius, Callback = function(v) config.AutoBlock_Radius = v saveConfig() end })

local ModSection1 = ModifiersTab:Section({ Title = "Star Finger 360" })
ModSection1:Toggle({ Title = "Enable Star Finger 360", Value = config.SP_T_Enabled, Callback = function(v) config.SP_T_Enabled = v saveConfig() end })

local ModSection2 = ModifiersTab:Section({ Title = "OLD YBA" })
ModSection2:Toggle({ Title = "Old SP Enabled", Value = config.OldSP_Enabled, Callback = function(v) 
    config.OldSP_Enabled = v 
    if not v then
        if oldSPTrack then oldSPTrack:Stop() oldSPTrack = nil end
        if oldSPStandTrack then oldSPStandTrack:Stop() oldSPStandTrack = nil end
    end
    saveConfig()
end })
ModSection2:Toggle({ Title = "Old Boxing Move's", Value = config.OldBoxing_Enabled, Callback = function(v)
    config.OldBoxing_Enabled = v
    if not v then
        for _, track in ipairs(oldBoxingTracks) do
            pcall(function() track:Stop() end)
        end
        oldBoxingTracks = {}
    end
    saveConfig()
end })

local ModSection4 = ModifiersTab:Section({ Title = "BM After Kill" })
ModSection4:Toggle({ Title = "Idle Enabled", Value = config.IdleEnabled, Callback = function(v) 
    config.IdleEnabled = v 
    if not v then
        if idleTrack then idleTrack:Stop() idleTrack = nil end
        idlePlaying = false
    end
    saveConfig()
end })
ModSection4:Slider({ Title = "Idle Time", Min = 0, Max = 10, Step = 1, Default = config.IdleTime, Callback = function(v) config.IdleTime = v saveConfig() end })

local PlayerSection7 = PlayerTab:Section({ Title = "Sticky Fingers Exploit" })
PlayerSection7:Toggle({ Title = "Enable SFE", Value = config.SFE_Enabled, Callback = function(v) 
    config.SFE_Enabled = v 
    if not v then
        for p, _ in pairs(sfeTargets) do
            if p.Character then
                local lt = p.Character:FindFirstChild("LowerTorso")
                if lt then
                    lt.Size = Vector3.new(2, 2, 1)
                    lt.Massless = false
                end
            end
        end
    end
    saveConfig()
end })
PlayerSection7:Toggle({ Title = "Auto Spam T, Z, X", Value = config.SFE_Spam, Callback = function(v) config.SFE_Spam = v saveConfig() end })

local sfePlayerList = PlayerSection7:Dropdown({
    Title = "Select Players",
    Values = {},
    Multi = true,
    Callback = function(selected)
        sfeTargets = {}
        for _, name in ipairs(selected) do
            local p = Players:FindFirstChild(name)
            if p then sfeTargets[p] = true end
        end
    end
})

local function refreshSfeDropdown()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then table.insert(names, p.Name) end
    end
    pcall(function() sfePlayerList:Refresh(names, true) end)
end
refreshSfeDropdown()
Players.PlayerAdded:Connect(refreshSfeDropdown)
Players.PlayerRemoving:Connect(refreshSfeDropdown)

local VisSection1 = VisualsTab:Section({ Title = "Player ESP" })
VisSection1:Toggle({ Title = "Enable ESP", Value = config.ESP_Enabled, Callback = function(v) config.ESP_Enabled = v saveConfig() end })
VisSection1:Toggle({ Title = "Show HP", Value = config.ESP_ShowHP, Callback = function(v) config.ESP_ShowHP = v saveConfig() end })
VisSection1:Toggle({ Title = "Show Stand", Value = config.ESP_ShowStand, Callback = function(v) config.ESP_ShowStand = v saveConfig() end })
VisSection1:Toggle({ Title = "Show Spec", Value = config.ESP_ShowSpec, Callback = function(v) config.ESP_ShowSpec = v saveConfig() end })
VisSection1:Toggle({ Title = "Stunned Indicator", Value = config.ESP_StunnedIndicator, Callback = function(v) config.ESP_StunnedIndicator = v saveConfig() end })
VisSection1:Toggle({ Title = "Chams", Value = config.ESP_Chams, Callback = function(v) config.ESP_Chams = v saveConfig() end })
VisSection1:Toggle({ Title = "Chams Outline", Value = config.ESP_ChamsOutline, Callback = function(v) 
    config.ESP_ChamsOutline = v
    for p, hl in pairs(Chams) do
        if hl then hl.OutlineTransparency = v and 0 or 1 end
    end
    saveConfig()
end })

local VisSection2 = VisualsTab:Section({ Title = "Hide Name" })
VisSection2:Toggle({ Title = "Enable Hide Name", Value = config.HideNick_Enabled, Callback = function(v) config.HideNick_Enabled = v saveConfig() end })
VisSection2:Input({ Title = "Replacement Text", Value = config.HideNick_Text, Callback = function(text) config.HideNick_Text = text saveConfig() end })

local VisSection3 = VisualsTab:Section({ Title = "Camera FOV" })
VisSection3:Toggle({ Title = "Enable FOV", Value = config.FOV_Enabled, Callback = function(v) 
    config.FOV_Enabled = v 
    camera.FieldOfView = v and config.FOV_Value or originalFOV
    saveConfig()
end })
VisSection3:Slider({ Title = "FOV Value", Min = 50, Max = 120, Step = 1, Default = config.FOV_Value, Callback = function(v) 
    config.FOV_Value = v 
    if config.FOV_Enabled then camera.FieldOfView = v end
    saveConfig()
end })

local VisSection4 = VisualsTab:Section({ Title = "Aspect Ratio" })
VisSection4:Toggle({ Title = "Enable Aspect Ratio", Value = config.AspectRatio_Enabled, Callback = function(v) 
    config.AspectRatio_Enabled = v
    if aspectConn then aspectConn:Disconnect() aspectConn = nil end
    if v then
        aspectConn = RunService.RenderStepped:Connect(function()
            camera.CFrame = camera.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, config.AspectRatio_Value, 0, 0, 0, 1)
        end)
        table.insert(connections, aspectConn)
    end
    saveConfig()
end })
VisSection4:Slider({ Title = "Aspect Ratio Value", Min = 0.1, Max = 1, Step = 0.01, Default = config.AspectRatio_Value, Callback = function(v) 
    config.AspectRatio_Value = v
    saveConfig()
end })

local VisSection5 = VisualsTab:Section({ Title = "Player Tracker" })
VisSection5:Toggle({ Title = "Enable Tracker", Value = config.Tracker_Enabled, Callback = function(v) config.Tracker_Enabled = v saveConfig() end })

local VisSection6 = VisualsTab:Section({ Title = "Item ESP" })
VisSection6:Toggle({ Title = "Enable Item ESP", Value = config.ItemESP_Enabled, Callback = function(v) config.ItemESP_Enabled = v saveConfig() end })

local VisSection7 = VisualsTab:Section({ Title = "Circle Visual" })
VisSection7:Toggle({ Title = "Enable Circle", Value = config.Circle_Enabled, Callback = function(v) 
    config.Circle_Enabled = v
    if circlePart then circlePart:Destroy() circlePart = nil end
    if v then
        circlePart = Instance.new("Part")
        circlePart.Shape = Enum.PartType.Cylinder
        circlePart.Size = Vector3.new(0.1, 5, 5)
        circlePart.Anchored = true
        circlePart.CanCollide = false
        circlePart.Material = Enum.Material.Neon
        circlePart.Color = config.Circle_Color
        circlePart.Transparency = 0.5
        circlePart.Parent = Workspace
    end
    saveConfig()
end })
VisSection7:Input({ Title = "Color (R,G,B)", Value = tostring(config.Circle_Color), Callback = function(text)
    local r, g, b = text:match("(%d+),%s*(%d+),%s*(%d+)")
    if r and g and b then
        config.Circle_Color = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
        if circlePart then circlePart.Color = config.Circle_Color end
        saveConfig()
    end
end })

local VisSection8 = VisualsTab:Section({ Title = "Watermark" })
VisSection8:Toggle({ Title = "Enable Watermark", Value = config.Watermark_Enabled, Callback = function(v) 
    config.Watermark_Enabled = v
    WatermarkGui.Enabled = v
    saveConfig()
end })

local VisSection9 = VisualsTab:Section({ Title = "Map" })
VisSection9:Toggle({ Title = "Old Water", Value = config.OldWater_Enabled, Callback = function(v)
    config.OldWater_Enabled = v
    local map = Workspace:FindFirstChild("Map")
    if map and map:FindFirstChild("IMPORTANT") and map.IMPORTANT:FindFirstChild("Ocean") then
        local ocean = map.IMPORTANT.Ocean
        if v then
            local wtm = ocean:FindFirstChild("WaterTextMaterial")
            if wtm then wtm:Destroy() end
            local oldColor = ocean.Color
            oldWaterOriginalColor = Color3.fromRGB(oldColor.R, oldColor.G, oldColor.B)
            ocean.Color = Color3.fromRGB(88, 177, 255)
        else
            ocean.Color = oldWaterOriginalColor
        end
    end
    saveConfig()
end })
VisSection9:Input({ Title = "Skybox Color", Value = config.SkyboxColor, Callback = function(text)
    config.SkyboxColor = text
    local r, g, b = text:match("(%d+),%s*(%d+),%s*(%d+)")
    if r and g and b then
        local lighting = game:GetService("Lighting")
        if not skyboxOriginalColor then skyboxOriginalColor = lighting.FogColor end
        lighting.FogColor = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
    end
    saveConfig()
end })
VisSection9:Button({ Title = "Delete Event Decore", Callback = function()
    local map = Workspace:FindFirstChild("Map")
    if map then
        local deleted = false
        local hallow = map:FindFirstChild("Halloween_Parts")
        if hallow then hallow:Destroy() deleted = true end
        local xmas = map:FindFirstChild("Christmas_Parts")
        if xmas then xmas:Destroy() deleted = true end
        if deleted then
            Window:Notify({ Title = "Pride Hub", Content = "Deleted Decor!", Duration = 3 })
        else
            Window:Notify({ Title = "Pride Hub", Content = "NO EVENT NOW", Duration = 3 })
        end
    end
end })
VisSection9:Button({ Title = "Change Weather", Callback = function()
    local weatherVal = Workspace:FindFirstChild("Weather")
    if weatherVal and weatherVal:IsA("StringValue") then
        currentWeatherIndex = currentWeatherIndex + 1
        if currentWeatherIndex > #weatherValues then currentWeatherIndex = 1 end
        weatherVal.Value = weatherValues[currentWeatherIndex]
    end
end })

local VisSection10 = VisualsTab:Section({ Title = "Blood Seeker Mode" })
VisSection10:Toggle({ Title = "Enable Blood Seeker", Value = config.BloodSeeker_Enabled, Callback = function(v)
    ToggleBloodSeeker(v)
    saveConfig()
end })

local SettingsSection = SettingsTab:Section({ Title = "GUI Settings" })
SettingsSection:Input({ Title = "Hide GUI Keybind", Value = config.HideGuiKey, Callback = function(k) config.HideGuiKey = k saveConfig() end })

local ESP = {}
local Chams = {}

local function updateESP(p)
    if p == player then return end
    
    if not config.ESP_Enabled then
        if ESP[p] then ESP[p]:Destroy() ESP[p] = nil end
        if Chams[p] then Chams[p]:Destroy() Chams[p] = nil end
        return
    end

    local char = p.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end

    if not ESP[p] or not ESP[p].Parent then
        if ESP[p] then ESP[p]:Destroy() end
        local box = Instance.new("BillboardGui")
        box.Name = "PrideESP"
        box.Size = UDim2.new(0, 200, 0, 50)
        box.StudsOffset = Vector3.new(0, 3, 0)
        box.AlwaysOnTop = true
        box.Parent = head
        
        local text = Instance.new("TextLabel")
        text.Size = UDim2.new(1, 0, 1, 0)
        text.BackgroundTransparency = 1
        text.Text = ""
        text.TextColor3 = Color3.new(1, 1, 1)
        text.TextSize = 14
        text.Font = Enum.Font.GothamBold
        text.Parent = box
        
        local stunFrame = Instance.new("Frame")
        stunFrame.Name = "StunIndicator"
        stunFrame.Size = UDim2.new(0, 20, 0, 20)
        stunFrame.Position = UDim2.new(0.5, -10, 0.5, -30)
        stunFrame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        stunFrame.Visible = false
        stunFrame.Parent = box
        
        ESP[p] = box
    end

    if config.ESP_Chams then
        if not Chams[p] or not Chams[p].Parent then
            if Chams[p] then Chams[p]:Destroy() end
            local hl = Instance.new("Highlight")
            hl.Parent = char
            hl.FillColor = config.BloodSeeker_Enabled and Color3.fromRGB(200, 0, 0) or Color3.fromRGB(160, 80, 255)
            hl.FillTransparency = 0.5
            hl.OutlineTransparency = config.ESP_ChamsOutline and 0 or 1
            Chams[p] = hl
            
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    local decal = part:FindFirstChild("PrideChamDecal")
                    if not decal then
                        decal = Instance.new("Decal")
                        decal.Name = "PrideChamDecal"
                        decal.Texture = "rbxassetid://13297209241"
                        decal.Face = Enum.NormalId.Front
                        decal.Parent = part
                    end
                end
            end
        end
    else
        if Chams[p] then Chams[p]:Destroy() Chams[p] = nil end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                local d = part:FindFirstChild("PrideChamDecal")
                if d then d:Destroy() end
            end
        end
    end
end

local function updateESPText()
    for p, box in pairs(ESP) do
        if p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local txt = box:FindFirstChild("TextLabel")
            local stunFrame = box:FindFirstChild("StunIndicator")
            if hum and txt then
                local s = p.Name
                if config.ESP_ShowHP and hum.Health > 0 then s = s .. " | HP: " .. math.floor(hum.Health) end
                local stats = p:FindFirstChild("PlayerStats")
                if stats then
                    if config.ESP_ShowStand then
                        local stand = stats:FindFirstChild("Stand")
                        if stand and stand.Value ~= "" then s = s .. " | " .. stand.Value end
                    end
                    if config.ESP_ShowSpec then
                        local spec = stats:FindFirstChild("Spec")
                        if spec and spec.Value ~= "" then s = s .. " | " .. spec.Value end
                    end
                end
                txt.Text = s

                if config.ESP_StunnedIndicator and stunFrame then
                    local isStunned = false
                    local tHum = p.Character:FindFirstChildOfClass("Humanoid")
                    if tHum then
                        for _, track in ipairs(tHum:GetPlayingAnimationTracks()) do
                            local id = tostring(track.Animation.AnimationId)
                            for stunId, _ in pairs(StunAnimIds) do
                                if id:find(stunId) then
                                    isStunned = true
                                    break
                                end
                            end
                            if isStunned then break end
                        end
                    end
                    
                    if not isStunned then
                        local standMorph = p.Character:FindFirstChild("StandMorph") or (Workspace:FindFirstChild("Living") and Workspace.Living:FindFirstChild(p.Name) and Workspace.Living[p.Name]:FindFirstChild("StandMorph"))
                        if standMorph then
                            local sHum = standMorph:FindFirstChildOfClass("Humanoid")
                            if sHum then
                                for _, track in ipairs(sHum:GetPlayingAnimationTracks()) do
                                    local id = tostring(track.Animation.AnimationId)
                                    for stunId, _ in pairs(StunAnimIds) do
                                        if id:find(stunId) then
                                            isStunned = true
                                            break
                                        end
                                    end
                                    if isStunned then break end
                                end
                            end
                        end
                    end
                    
                    stunFrame.Visible = true
                    stunFrame.BackgroundColor3 = isStunned and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 255, 0)
                elseif stunFrame then
                    stunFrame.Visible = false
                end
            end
        end
    end
end

Players.PlayerAdded:Connect(function(p) 
    p.CharacterAdded:Connect(function() 
        task.wait(0.1)
        updateESP(p) 
    end) 
end)

Players.PlayerRemoving:Connect(function(p) 
    if ESP[p] then ESP[p]:Destroy() ESP[p] = nil end
    if Chams[p] then Chams[p]:Destroy() Chams[p] = nil end
end)

local function hideNick()
    for _, gui in ipairs(player.PlayerGui:GetDescendants()) do
        if gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox") then
            if gui.Text == player.Name then gui.Text = config.HideNick_Text end
        end
    end
    for _, gui in ipairs(Workspace:GetDescendants()) do
        if gui:IsA("BillboardGui") or gui:IsA("SurfaceGui") then
            for _, txt in ipairs(gui:GetDescendants()) do
                if txt:IsA("TextLabel") and txt.Text == player.Name then txt.Text = config.HideNick_Text end
            end
        end
    end
end

local WatermarkGui = Instance.new("ScreenGui")
WatermarkGui.Name = "PrideWatermark"
WatermarkGui.ResetOnSpawn = false
WatermarkGui.Enabled = config.Watermark_Enabled
WatermarkGui.Parent = player:WaitForChild("PlayerGui")
_G.PrideGui = WatermarkGui

local WMFrame = Instance.new("Frame")
WMFrame.Size = UDim2.new(0, 250, 0, 30)
WMFrame.Position = UDim2.new(0.5, -125, 0, 0)
WMFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
WMFrame.BackgroundTransparency = 0.5
WMFrame.BorderSizePixel = 0
WMFrame.Parent = WatermarkGui
local wmCorner = Instance.new("UICorner")
wmCorner.CornerRadius = UDim.new(0, 15)
wmCorner.Parent = WMFrame

local WMText = Instance.new("TextLabel")
WMText.Size = UDim2.new(1, 0, 1, 0)
WMText.BackgroundTransparency = 1
WMText.Text = "Pride Hub | 00:00 | 0ms | 60 FPS"
WMText.TextColor3 = Color3.new(1, 1, 1)
WMText.Font = Enum.Font.GothamBold
WMText.TextSize = 12
WMText.Parent = WMFrame

local BlockTimerGui = Instance.new("ScreenGui")
BlockTimerGui.Name = "PrideBlockTimer"
BlockTimerGui.ResetOnSpawn = false
BlockTimerGui.Parent = player:WaitForChild("PlayerGui")

local BTRect = Instance.new("Frame")
BTRect.Size = UDim2.new(0, 150, 0, 30)
BTRect.Position = UDim2.new(0.5, -75, 0, 35)
BTRect.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
BTRect.BackgroundTransparency = 0.5
BTRect.BorderSizePixel = 0
BTRect.Visible = false
BTRect.Parent = BlockTimerGui
local btCorner = Instance.new("UICorner")
btCorner.CornerRadius = UDim.new(0, 15)
btCorner.Parent = BTRect

local BTText = Instance.new("TextLabel")
BTText.Size = UDim2.new(1, 0, 1, 0)
BTText.BackgroundTransparency = 1
BTText.Text = "Barrage"
BTText.TextColor3 = Color3.new(1, 0.3, 0.3)
BTText.Font = Enum.Font.GothamBold
BTText.TextSize = 14
BTText.Parent = BTRect

task.spawn(function()
    while task.wait(1) do
        if config.Watermark_Enabled then
            local time = os.date("%H:%M")
            local ping = player:GetNetworkPing() * 1000
            local fps = math.floor(1 / RunService.RenderStepped:Wait())
            WMText.Text = string.format("Pride Hub | %s | %dms | %d FPS", time, math.floor(ping), fps)
        end
    end
end)

task.spawn(function()
    while task.wait(0.1) do
        if config.SyncStand_Enabled then
            local char = player.Character
            local standMorph = getStandMorph()
            if char and standMorph then
                local hum = char:FindFirstChildOfClass("Humanoid")
                local standHum = standMorph:FindFirstChildOfClass("Humanoid")
                if hum and standHum then
                    for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
                        local id = track.Animation.AnimationId
                        local standTrack = nil
                        for _, st in ipairs(standHum:GetPlayingAnimationTracks()) do
                            if st.Animation.AnimationId == id then standTrack = st break end
                        end
                        if not standTrack then
                            local anim = Instance.new("Animation")
                            anim.AnimationId = id
                            local newTrack = standHum:LoadAnimation(anim)
                            newTrack:Play()
                            newTrack.TimePosition = track.TimePosition
                        end
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(1) do
        if config.ESP_Enabled then 
            for _, p in ipairs(Players:GetPlayers()) do updateESP(p) end
            updateESPText()
        else
            for _, p in ipairs(Players:GetPlayers()) do updateESP(p) end
        end
        if config.HideNick_Enabled then hideNick() end
    end
end)

task.spawn(function()
    while task.wait(0.1) do
        local char = player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                if hum.Health / hum.MaxHealth < 0.2 and not lowHpSoundPlayed then
                    lowHpSoundPlayed = true
                    local s = Instance.new("Sound")
                    s.SoundId = "rbxassetid://91265646712549"
                    s.Volume = 1
                    s.Looped = false
                    s.Parent = Workspace
                    s:Play()
                    s.Ended:Connect(function() s:Destroy() end)
                elseif hum.Health / hum.MaxHealth >= 0.2 then
                    lowHpSoundPlayed = false
                end
            end
        end
    end
end)

local function forceHoldE()
    pcall(function()
        if VirtualInputManager then VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game) else keypress(0x45) end
    end)
end

local function forceReleaseE()
    pcall(function()
        if VirtualInputManager then VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game) else keyrelease(0x45) end
    end)
end

local function pressKey(keyStr)
    pcall(function()
        local keyCode = Enum.KeyCode[keyStr]
        if VirtualInputManager then
            VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
        else
            keypress(keyCode)
            task.wait(0.05)
            keyrelease(keyCode)
        end
    end)
end

local function triggerBarrageRestart()
    barrageRestartCount = barrageRestartCount + 1
    if autoBlocking then
        autoBlockEnd = tick() + config.AutoBarrage_Time
        forceHoldE()
        if barrageRestartCount % 2 == 0 then
            if blockConn then blockConn:Disconnect() end
            blockConn = RunService.Heartbeat:Connect(function()
                if autoBlocking and not isPlayerHoldingE then
                    forceHoldE()
                end
            end)
        end
    end
end

local function checkBarrage()
    if not config.AutoBarrage_Enabled then return end
    if isPlayerHoldingE or isDelayActive or autoBlocking then return end
    
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    local dist = config.AutoBarrage_Dist
    local blockTime = config.AutoBarrage_Time

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local tHrp = p.Character:FindFirstChild("HumanoidRootPart")
            if tHrp and (tHrp.Position - hrp.Position).Magnitude <= dist then
                local isBarrage = false
                local tHum = p.Character:FindFirstChildOfClass("Humanoid")
                
                if tHum then
                    for _, track in ipairs(tHum:GetPlayingAnimationTracks()) do
                        if tostring(track.Animation.AnimationId):find("6696150108") then isBarrage = true break end
                    end
                end
                
                local standMorph = p.Character:FindFirstChild("StandMorph") or (Workspace:FindFirstChild("Living") and Workspace.Living:FindFirstChild(p.Name) and Workspace.Living[p.Name]:FindFirstChild("StandMorph"))
                if standMorph and not isBarrage then
                    local sHum = standMorph:FindFirstChildOfClass("Humanoid")
                    if sHum then
                        for _, track in ipairs(sHum:GetPlayingAnimationTracks()) do
                            if tostring(track.Animation.AnimationId):find("11154840409") then isBarrage = true break end
                        end
                    end
                end

                if isBarrage then
                    barrageTarget = tHrp
                    isDelayActive = true
                    
                    task.delay(config.AutoBarrage_Ping / 1000, function()
                        if isPlayerHoldingE or not config.AutoBarrage_Enabled then
                            isDelayActive = false
                            return
                        end
                        
                        autoBlocking = true
                        autoBlockEnd = tick() + blockTime
                        BTRect.Visible = true
                        
                        pcall(function() firetouchinterest(hrp, char.HumanoidRootPart, 0) end)
                        
                        if config.AutoBarrage_AutoAim and barrageTarget then
                            originalAutoRotate = hum.AutoRotate
                            hum.AutoRotate = false
                            local aimConn
                            aimConn = RunService.RenderStepped:Connect(function()
                                local myHrp = char:FindFirstChild("HumanoidRootPart")
                                if myHrp and barrageTarget and barrageTarget.Parent then
                                    local pos = myHrp.Position
                                    local targetPos = barrageTarget.Position
                                    myHrp.CFrame = CFrame.lookAt(pos, Vector3.new(targetPos.X, pos.Y, targetPos.Z))
                                else
                                    aimConn:Disconnect()
                                end
                            end)
                            table.insert(connections, aimConn)
                        end
                        
                        if blockConn then blockConn:Disconnect() end
                        blockConn = RunService.Heartbeat:Connect(function()
                            if autoBlocking and not isPlayerHoldingE then
                                forceHoldE()
                            end
                        end)
                        
                        task.delay(blockTime, function()
                            if blockConn then blockConn:Disconnect() blockConn = nil end
                            if not isPlayerHoldingE then
                                forceReleaseE()
                            end
                            autoBlocking = false
                            isDelayActive = false
                            BTRect.Visible = false
                            
                            if config.AutoBarrage_AutoAim and hum then
                                hum.AutoRotate = originalAutoRotate
                            end
                            
                            if aimConn then aimConn:Disconnect() end
                            barrageTarget = nil
                        end)
                    end)
                    return
                end
            end
        end
    end
end

local function checkAutoBlock()
    if not config.AutoBlock_Enabled then return end
    if autoBlockBusy then return end
    if tick() - autoBlockLastTime < autoBlockCooldown then return end

    local char = player.Character
    if not char then return end
    local myHrp = char:FindFirstChild("HumanoidRootPart")
    if not myHrp then return end

    local scanRadius = config.AutoBlock_Radius or 15

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character and not friendsList[p.UserId] then
            local tHrp = p.Character:FindFirstChild("HumanoidRootPart")
            if tHrp and (tHrp.Position - myHrp.Position).Magnitude <= scanRadius then
                local matched = nil
                local matchedId = nil

                local tHum = p.Character:FindFirstChildOfClass("Humanoid")
                if tHum then
                    for _, track in ipairs(tHum:GetPlayingAnimationTracks()) do
                        local id = tostring(track.Animation.AnimationId)
                        for animId, timing in pairs(AutoBlockTimings) do
                            if id:find(animId) then
                                matched = timing
                                matchedId = animId
                                break
                            end
                        end
                        if matched then break end
                    end
                end

                if not matched then
                    local standMorph = p.Character:FindFirstChild("StandMorph") or (Workspace:FindFirstChild("Living") and Workspace.Living:FindFirstChild(p.Name) and Workspace.Living[p.Name]:FindFirstChild("StandMorph"))
                    if standMorph then
                        local sHum = standMorph:FindFirstChildOfClass("Humanoid")
                        if sHum then
                            for _, track in ipairs(sHum:GetPlayingAnimationTracks()) do
                                local id = tostring(track.Animation.AnimationId)
                                for animId, timing in pairs(AutoBlockTimings) do
                                    if id:find(animId) then
                                        matched = timing
                                        matchedId = animId
                                        break
                                    end
                                end
                                if matched then break end
                            end
                        end
                    end
                end

                if matched and matchedId then
                    local key = p.UserId .. "_" .. matchedId
                    if not autoBlockPlayedAnims[key] then
                        autoBlockPlayedAnims[key] = true
                        autoBlockBusy = true

                        task.spawn(function()
                            if matched.delay > 0 then
                                task.wait(matched.delay / 1000)
                            end

                            pcall(function()
                                if VirtualInputManager then
                                    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
                                else
                                    keypress(0x46)
                                end
                            end)

                            task.wait(matched.hold / 1000)

                            pcall(function()
                                if VirtualInputManager then
                                    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
                                else
                                    keyrelease(0x46)
                                end
                            end)

                            task.wait(0.05)
                            autoBlockBusy = false
                            autoBlockLastTime = tick()

                            task.delay(matched.hold / 1000 + 0.2, function()
                                autoBlockPlayedAnims[key] = nil
                            end)
                        end)

                        return
                    end
                end
            end
        end
    end
end

task.spawn(function()
    while task.wait(0.05) do
        checkBarrage()
        checkAutoBlock()
        if autoBlocking then
            local rem = autoBlockEnd - tick()
            if rem > 0 then
                BTText.Text = string.format("Barrage %.1fs", rem)
            else
                BTRect.Visible = false
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.1) do
        if config.OldBoxing_Enabled then
            local char = player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
                        local id = tostring(track.Animation.AnimationId)
                        local replacement = nil
                        local speed = 0.85
                        if id:find("11886827025") then
                            replacement = OldBoxing_Replacement1
                        elseif id:find("11886825775") then
                            replacement = OldBoxing_Replacement2
                        end
                        if replacement then
                            track:Stop(0)
                            local found = false
                            for _, data in ipairs(oldBoxingTracks) do
                                if data.id == replacement and data.track.IsPlaying then
                                    data.track:AdjustSpeed(speed)
                                    found = true
                                    break
                                end
                            end
                            if not found then
                                local anim = Instance.new("Animation")
                                anim.AnimationId = replacement
                                local newTrack = hum:LoadAnimation(anim)
                                newTrack:Play()
                                newTrack:AdjustSpeed(speed)
                                newTrack.Stopped:Connect(function()
                                    for i, data in ipairs(oldBoxingTracks) do
                                        if data.track == newTrack then
                                            table.remove(oldBoxingTracks, i)
                                            break
                                        end
                                    end
                                end)
                                table.insert(oldBoxingTracks, {track = newTrack, id = replacement})
                            end
                        end
                    end
                end
            end
        else
            if #oldBoxingTracks > 0 then
                for _, data in ipairs(oldBoxingTracks) do
                    pcall(function() data.track:Stop() end)
                end
                oldBoxingTracks = {}
            end
        end
    end
end)

RunService.Heartbeat:Connect(function(dt)
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        
        if config.Invis_Enabled and hum then
            for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
                if track.Animation.AnimationId ~= InvisAnimId then
                    track:Stop(0)
                end
            end
            if not invisTrack or not invisTrack.IsPlaying then
                local anim = Instance.new("Animation")
                anim.AnimationId = InvisAnimId
                invisTrack = hum:LoadAnimation(anim)
                invisTrack.Looped = true
                invisTrack:Play()
                invisTrack:AdjustWeight(1, 0)
            end
            invisTrack.TimePosition = 0.3
        end
        
        if config.IdleEnabled and hum then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                if hum.MoveDirection.Magnitude > 0.1 or hum.JumpPower > 0 then
                    idleTimer = 0
                    if idleTrack then idleTrack:Stop() idleTrack = nil idlePlaying = false end
                else
                    idleTimer = idleTimer + dt
                    if idleTimer >= config.IdleTime and not idlePlaying then
                        if not idleTrack then
                            local anim = Instance.new("Animation")
                            anim.AnimationId = config.IdleAnimId
                            idleTrack = hum:LoadAnimation(anim)
                            idleTrack.Looped = true
                        end
                        idleTrack:Play()
                        idleTrack:AdjustWeight(1, 0)
                        idlePlaying = true
                    end
                    if idlePlaying and idleTrack then
                        idleTrack:AdjustWeight(1, 0)
                        if not idleTrack.IsPlaying then idleTrack:Play() end
                    end
                end
            end
        else
            if idlePlaying and idleTrack then
                idleTrack:Stop() idleTrack = nil idlePlaying = false
            end
        end
    
        if config.OldSP_Enabled then
            local standMorph = getStandMorph()
            if standMorph then
                local hum = standMorph:FindFirstChildOfClass("Humanoid")
                if hum then
                    if not oldSPStandTrack or not oldSPStandTrack.IsPlaying then
                        if oldSPStandTrack then oldSPStandTrack:Stop() end
                        local anim = Instance.new("Animation")
                        anim.AnimationId = OldSP_StandAnimId
                        oldSPStandTrack = hum:LoadAnimation(anim)
                        oldSPStandTrack.Looped = true
                        oldSPStandTrack:Play()
                        oldSPStandTrack:AdjustWeight(1, 0)
                    end
                end
                if char then
                    local hum2 = char:FindFirstChildOfClass("Humanoid")
                    if hum2 then
                        if not oldSPTrack or not oldSPTrack.IsPlaying then
                            if oldSPTrack then oldSPTrack:Stop() end
                            local anim = Instance.new("Animation")
                            anim.AnimationId = OldSP_UserAnimId
                            oldSPTrack = hum2:LoadAnimation(anim)
                            oldSPTrack.Looped = true
                            oldSPTrack:Play()
                            oldSPTrack:AdjustWeight(1, 0)
                        end
                    end
                end
            else
                if oldSPTrack then oldSPTrack:Stop() oldSPTrack = nil end
                if oldSPStandTrack then oldSPStandTrack:Stop() oldSPStandTrack = nil end
            end
        end
    end
    
    if config.Tracker_Enabled then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local screenPos, onScreen = camera:WorldToViewportPoint(hrp.Position)
                    if onScreen then
                        if not trackers[p] then
                            trackers[p] = Drawing.new("Line")
                            trackers[p].Thickness = 2
                            trackers[p].Color = Color3.fromRGB(160, 80, 255)
                            trackers[p].Transparency = 1
                        end
                        trackers[p].From = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)
                        trackers[p].To = Vector2.new(screenPos.X, screenPos.Y)
                        trackers[p].Visible = true
                    else
                        if trackers[p] then trackers[p].Visible = false end
                    end
                end
            end
        end
        for p, line in pairs(trackers) do
            if not p.Character or not p.Character:FindFirstChild("HumanoidRootPart") then
                line.Visible = false
            end
        end
    else
        for p, line in pairs(trackers) do
            line:Remove()
            trackers[p] = nil
        end
    end

    if config.ItemESP_Enabled then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Tool") or obj:IsA("Accessory") or obj.Name:find("Spawn") then
                if not itemESPObjects[obj] then
                    local box = Instance.new("BoxHandleAdornment")
                    box.Size = obj:IsA("BasePart") and obj.Size or Vector3.new(2,2,2)
                    box.Adornee = obj
                    box.AlwaysOnTop = true
                    box.ZIndex = 5
                    box.Transparency = 0.5
                    box.Color3 = Color3.fromRGB(255, 255, 0)
                    box.Parent = obj
                    itemESPObjects[obj] = box
                end
            end
        end
    else
        for obj, box in pairs(itemESPObjects) do
            box:Destroy()
            itemESPObjects[obj] = nil
        end
    end

    if config.SFE_Enabled then
        for p, _ in pairs(sfeTargets) do
            if p.Character then
                local lt = p.Character:FindFirstChild("LowerTorso")
                if lt then
                    lt.Size = Vector3.new(300000, 300000, 300000)
                    lt.Massless = true
                    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        p.Character:SetPrimaryPartCFrame(hrp.CFrame * CFrame.new(0, 5, 0))
                    end
                end
            end
        end
    end

    if config.Circle_Enabled and circlePart then
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local rayOrigin = Vector3.new(hrp.Position.X, hrp.Position.Y + 50, hrp.Position.Z)
            local rayDirection = Vector3.new(0, -100, 0)
            local rayParams = RaycastParams.new()
            rayParams.FilterDescendantsInstances = {char, circlePart}
            rayParams.FilterType = Enum.RaycastFilterType.Exclude
            
            local result = Workspace:Raycast(rayOrigin, rayDirection, rayParams)
            if result then
                circlePart.CFrame = CFrame.new(result.Position + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.rad(90))
            else
                circlePart.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y - 3, hrp.Position.Z) * CFrame.Angles(0, 0, math.rad(90))
            end
        end
    end
end)

task.spawn(function()
    while task.wait(3) do
        if config.SFE_Enabled and config.SFE_Spam then
            pressKey("T")
            task.wait(0.1)
            pressKey("Z")
            task.wait(0.1)
            pressKey("X")
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.E then
        isPlayerHoldingE = true
        triggerBarrageRestart()
    end
    if input.KeyCode == Enum.KeyCode[config.HideGuiKey] then
        Window:Toggle()
        return
    end
    if input.KeyCode == Enum.KeyCode[config.Key] then doShuffle() end
    if input.KeyCode == Enum.KeyCode[SP_T_KEY] then doSpin() end
    if input.KeyCode == Enum.KeyCode[config.FlyKey] and config.Fly_Enabled then
        if FlyState.Enabled then disableFly() else enableFly() end
    end
end)

UserInputService.InputEnded:Connect(function(input, gp)
    if input.KeyCode == Enum.KeyCode.E then
        isPlayerHoldingE = false
    end
end)

_G.PrideCreateCooldown = function(abilityName, cooldownDuration, duration, isFake)
    local playerGui = player:WaitForChild("PlayerGui")
    local hud = playerGui:WaitForChild("HUD", 5)
    if not hud then return end
    local cooldowns = hud:WaitForChild("Cooldowns", 5)
    if not cooldowns then return end
    local cooldownsFrame = cooldowns:WaitForChild("Frame", 5)
    if not cooldownsFrame then return end
    local existing = cooldownsFrame:FindFirstChild(abilityName)
    if existing then existing:Destroy() end
    local moveStack = Instance.new("ImageButton")
    moveStack.Name = abilityName
    moveStack.Size = UDim2.new(0.193, 0, 0.076, 0)
    moveStack.Position = UDim2.new(0.806, 0, 0.796, 0)
    moveStack.BackgroundTransparency = 1
    moveStack.Image = "rbxassetid://10041182185"
    moveStack.ImageColor3 = Color3.new(1, 1, 1)
    moveStack.ScaleType = Enum.ScaleType.Stretch
    moveStack.SliceCenter = Rect.new(190, 78, 504, 78)
    moveStack.Parent = cooldownsFrame
    local skillName = Instance.new("TextLabel")
    skillName.Name = "SkillName"
    skillName.Size = UDim2.new(0.973, 0, 0.41, 0)
    skillName.Position = UDim2.new(0.174, 0, 0.1, 0)
    skillName.AnchorPoint = Vector2.new(0.5, 0)
    skillName.BackgroundTransparency = 1
    skillName.Text = abilityName
    skillName.TextColor3 = Color3.new(1, 1, 1)
    skillName.Font = Enum.Font.TitilliumWeb
    skillName.TextSize = 27
    skillName.TextXAlignment = Enum.TextXAlignment.Right
    skillName.Parent = moveStack
    local cooldownText = Instance.new("TextLabel")
    cooldownText.Name = "CooldownText"
    cooldownText.Size = UDim2.new(0.195, 0, 0.41, 0)
    cooldownText.Position = UDim2.new(0.785, 0, 0.1, 0)
    cooldownText.AnchorPoint = Vector2.new(0.5, 0)
    cooldownText.BackgroundTransparency = 1
    cooldownText.Text = ""
    cooldownText.TextColor3 = Color3.new(1, 0.384, 0.341)
    cooldownText.Font = Enum.Font.TitilliumWeb
    cooldownText.TextSize = 35
    cooldownText.TextXAlignment = Enum.TextXAlignment.Left
    cooldownText.Parent = moveStack
    local indicatorShadow = Instance.new("ImageLabel")
    indicatorShadow.Size = UDim2.new(0.675, 0, 0.148, 0)
    indicatorShadow.Position = UDim2.new(0.487, 0, 0.748, 0)
    indicatorShadow.AnchorPoint = Vector2.new(0.5, 1)
    indicatorShadow.BackgroundTransparency = 1
    indicatorShadow.Image = "rbxassetid://10041197582"
    indicatorShadow.ImageColor3 = Color3.new(0, 0, 0)
    indicatorShadow.ScaleType = Enum.ScaleType.Stretch
    indicatorShadow.Parent = moveStack
    local indicatorFrame = Instance.new("ImageLabel")
    indicatorFrame.Size = UDim2.new(0.675, 0, 0.148, 0)
    indicatorFrame.Position = UDim2.new(0.487, 0, 0.748, 0)
    indicatorFrame.AnchorPoint = Vector2.new(0.5, 1)
    indicatorFrame.BackgroundTransparency = 1
    indicatorFrame.ImageColor3 = Color3.new(0, 0, 0)
    indicatorFrame.ImageTransparency = 1
    indicatorFrame.Parent = moveStack
    local indicator = Instance.new("ImageLabel")
    indicator.Size = UDim2.new(1, 0, 1, 0)
    indicator.BackgroundTransparency = 1
    indicator.Image = "rbxassetid://10041197582"
    indicator.ImageColor3 = Color3.new(1, 1, 1)
    indicator.ScaleType = Enum.ScaleType.Slice
    indicator.SliceCenter = Rect.new(3, 6, 497, 6)
    indicator.Parent = indicatorFrame
    local startTime = tick()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        local elapsed = tick() - startTime
        local alpha = 1 - math.clamp(elapsed / cooldownDuration, 0, 1)
        indicator.Size = UDim2.new(alpha, 0, 1, 0)
        local remTime = math.clamp(cooldownDuration - elapsed, 0, cooldownDuration)
        if remTime > 0 then
            cooldownText.Text = tostring(math.ceil(remTime))
        else
            cooldownText.Text = ""
        end
        if alpha <= 0 then
            conn:Disconnect()
            moveStack:Destroy()
        end
    end)
    table.insert(connections, conn)
    if isFake then
        task.delay(duration, function()
            if moveStack and moveStack.Parent then moveStack:Destroy() end
        end)
    end
end

_G.PrideHubUnload = function()
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    if Window then Window:Destroy() end
    if WatermarkGui then WatermarkGui:Destroy() end
    if BlockTimerGui then BlockTimerGui:Destroy() end
    if circlePart then circlePart:Destroy() end
    if bloodSound then bloodSound:Destroy() end
    for p, line in pairs(trackers) do line:Remove() end
    local rainGui = player.PlayerGui:FindFirstChild("BloodRainGui")
    if rainGui then rainGui:Destroy() end
    for _, data in ipairs(oldBoxingTracks) do pcall(function() data.track:Stop() end) end
    oldBoxingTracks = {}
end
