-- // KOZ HUB //
getgenv().oldprint  = getgenv().print
getgenv().oldwarn   = getgenv().warn
getgenv().olderror  = getgenv().error
getgenv().oldassert = getgenv().assert
getgenv().oldinfo   = getgenv().info
getgenv().print  = function(...) return end
getgenv().warn   = function(...) return end
getgenv().error  = function(...) return nil end
getgenv().assert = function(cond, ...) if not cond then return true end return cond end
getgenv().info   = function(...) return end

local HttpService          = game:GetService("HttpService")
local Players              = game:GetService("Players")
local ReplicatedStorage    = game:GetService("ReplicatedStorage")
local RunService           = game:GetService("RunService")
local UserInputService     = game:GetService("UserInputService")
local Workspace            = game:GetService("Workspace")
local ContextActionService = game:GetService("ContextActionService")
local VirtualInputManager  = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer

-- ── HTTP helper ──────────────────────────────────────────────
local function doRequest(opts)
    if syn and syn.request then return syn.request(opts)
    elseif http_request then return http_request(opts)
    elseif request      then return request(opts) end
end

-- ── Avatar ───────────────────────────────────────────────────
local function fetchAvatar(uid)
    local ok, res = pcall(doRequest, {
        Url    = ("https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%d&size=420x420&format=Png&isCircular=false"):format(uid),
        Method = "GET", Headers = {["Content-Type"] = "application/json"}
    })
    if not ok or not res or not res.Body then return nil end
    local s, p = pcall(HttpService.JSONDecode, HttpService, res.Body)
    return (s and p and p.data and p.data[1]) and p.data[1].imageUrl or nil
end

-- ── Webhook ──────────────────────────────────────────────────
local robloxName = player.Name
local userId     = player.UserId
local avatarUrl  = fetchAvatar(userId)
local wEmbed = {
    title       = "Executed the script",
    description = ("**Roblox name:** %s\n**Status:** logged in"):format(robloxName),
    color       = 3447003,
    fields      = {
        { name = "Roblox Name", value = robloxName,      inline = true  },
        { name = "User ID",     value = tostring(userId), inline = true  },
        { name = "Profile",     value = ("https://www.roblox.com/users/%d/profile"):format(userId), inline = false },
    },
    timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
}
if avatarUrl then wEmbed.image = { url = avatarUrl } end
pcall(doRequest, {
    Url     = "https://discord.com/api/webhooks/1480283354502009003/G4UfSn03mdU2WJ--yi99JvxcWcNtSFbIgZbOop89aDOFAoAvDXpQFjvW0UPF1H1lsnvR",
    Method  = "POST",
    Headers = { ["Content-Type"] = "application/json" },
    Body    = HttpService:JSONEncode({ username = "KOZ Hub", embeds = { wEmbed } }),
})

-- ── Auth ─────────────────────────────────────────────────────
local reqFn   = http_request or request or (syn and syn.request)
local getHWID = gethwid or get_hwid or (syn and syn.getexecutorinfo and function() return syn.getexecutorinfo().HWID end)
if not reqFn   then return player:Kick("No HTTP support!") end
if not getHWID then return player:Kick("No HWID support!") end

local hwidRes = reqFn({ Url = "https://raw.githubusercontent.com/akasar595-dot/oblivion-keysystem/refs/heads/main/clienthwids2", Method = "GET" })
local authorized = true
if hwidRes and hwidRes.Body then
    local hwid = tostring(getHWID())
    for line in hwidRes.Body:gmatch("[^\r\n]+") do
        if line:gsub("%s+",""):lower() == hwid:lower() then authorized = true break end
    end
end
if not authorized then return player:Kick("Not authorized.") end

-- ============================================================
-- LOAD LINORIA
-- ============================================================
local repo         = "https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/"
local Library      = loadstring(game:HttpGet("https://raw.githubusercontent.com/xReal-166/zaa/refs/heads/main/Library"))()
local ThemeManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/xReal-166/zaa/refs/heads/main/ThemeManager"))()
local SaveManager  = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

-- ============================================================
-- WINDOW + TABS
-- ============================================================
local Window = Library:CreateWindow({
    Title        = "KOZ HUB",
    Center       = true,
    AutoShow     = true,
    TabPadding   = 8,
    MenuFadeTime = 0.2,
})

local Tabs = {
    Main            = Window:AddTab("Main"),
    AutoGK          = Window:AddTab("Auto GK"),
    ["UI Settings"] = Window:AddTab("UI Settings"),
}

-- ============================================================
-- SHARED CHARACTER
-- ============================================================
local character = player.Character or player.CharacterAdded:Wait()
local hrp       = character:WaitForChild("HumanoidRootPart")
local humanoid  = character:WaitForChild("Humanoid")
local animator  = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
local kickAnim  = ReplicatedStorage:WaitForChild("Anims"):WaitForChild("M2Kick")

player.CharacterAdded:Connect(function(char)
    character = char
    hrp       = char:WaitForChild("HumanoidRootPart")
    humanoid  = char:WaitForChild("Humanoid")
    animator  = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
end)

-- ============================================================
-- MAIN TAB  — left side
-- ============================================================
local autoForm       = false
local noJumpFatigue  = false
local noJumpCooldown = false
local autoFlick      = false
local AutoEmp        = false
local AutoDest       = false
local flickupper     = 0.95
local flickpower     = 0
local directionbuff  = 3

local function fireFlick()
    local ld  = hrp.CFrame.LookVector
    local fwd = ld * directionbuff
    local dir = (ld + Vector3.new(0, flickupper, 0) + Vector3.new(fwd.X, 0, fwd.Z)).Unit
    if character:FindFirstChild("CharacterHandler") then
        character.CharacterHandler.Remotes.RightClick:FireServer(
            { ["Riptide"]="Straight",["HitDirection"]=dir,["Power"]=flickpower,
              ["Genius"]=false,["MindsEye"]="Ati",["Ambidextrous"]=false,["Shiftlock"]=false },
            false
        )
        animator:LoadAnimation(kickAnim):Play()
    end
end

-- ── LEFT SIDE ────────────────────────────────────────────────
local LeftBox1 = Tabs.Main:AddLeftTabbox()

-- Acro Passive
local TabAcro = LeftBox1:AddTab("Acro Passive")
TabAcro:AddToggle("AcroPassive", { Text = "Enable" })

local function setupCharacter(char)
    local hum       = char:WaitForChild("Humanoid")
    local lastSpeed = hum.WalkSpeed
    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if hum.WalkSpeed > 0 then lastSpeed = hum.WalkSpeed
        else task.defer(function()
            if hum.WalkSpeed == 0 and Toggles.AcroPassive and Toggles.AcroPassive.Value then
                hum.WalkSpeed = lastSpeed
            end
        end) end
    end)
    hum.StateChanged:Connect(function(_, s)
        if s == Enum.HumanoidStateType.FallingDown or s == Enum.HumanoidStateType.PlatformStanding then
            task.defer(function()
                if hum and hum.Parent and Toggles.AcroPassive and Toggles.AcroPassive.Value then
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                end
            end)
        end
    end)
end
if player.Character then setupCharacter(player.Character) end
player.CharacterAdded:Connect(setupCharacter)

-- Speed Buffer
local TabSpeed     = LeftBox1:AddTab("Speed Buffer")
local speedValue   = 16
local speedEnabled = false
local speedBV      = nil

TabSpeed:AddToggle("SpeedBuff", { Text = "Enable Speed Buff", Default = false })
TabSpeed:AddSlider("SpeedAmount", {
    Text = "Walk Speed", Default = 16, Min = 0, Max = 500, Rounding = 0, Compact = false,
    Callback = function(v) speedValue = v end,
})
-- Keybind to toggle speed buff on/off
TabSpeed:AddLabel("Speed Toggle Key"):AddKeyPicker("SpeedKey", {
    Default = "G", Text = "Speed Buff Key", Mode = "Toggle",
    Callback = function()
        -- toggle the SpeedBuff toggle from the keybind
        if Toggles.SpeedBuff then
            Toggles.SpeedBuff:SetValue(not Toggles.SpeedBuff.Value)
        end
    end,
})
-- Warning label
TabSpeed:AddLabel("⚠ WARNING: Do NOT use with Nagi!")

local function applySpeedBV(char)
    if speedBV then pcall(function() speedBV:Destroy() end) speedBV = nil end
    if not speedEnabled then return end
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local bv    = Instance.new("BodyVelocity")
    bv.Name     = "_KOZ_SpeedBV"
    bv.MaxForce = Vector3.new(1e5, 0, 1e5)
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.Parent   = root
    speedBV = bv
end

Toggles.SpeedBuff:OnChanged(function()
    speedEnabled = Toggles.SpeedBuff.Value
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = speedEnabled and speedValue or 16 end
        applySpeedBV(char)
    end
end)

player.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if not speedEnabled then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = speedValue end
    applySpeedBV(char)
end)

-- IY-style: lock WalkSpeed + steer BodyVelocity every frame
RunService.Heartbeat:Connect(function()
    if not speedEnabled then return end
    local char = player.Character if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum  = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    if hum.WalkSpeed ~= speedValue then hum.WalkSpeed = speedValue end
    if not speedBV or not speedBV.Parent then applySpeedBV(char) return end
    local md = hum.MoveDirection
    speedBV.Velocity = md.Magnitude > 0.1 and md * speedValue or Vector3.new(0,0,0)
end)

-- ── LEFT BOX 2 ───────────────────────────────────────────────
local LeftBox2 = Tabs.Main:AddLeftTabbox()

-- Jump Boost
local TabJump = LeftBox2:AddTab("Jump Boost")
local jpboost = 0.5
TabJump:AddToggle("JP", { Text = "Enable" })
TabJump:AddSlider("JPSlider", {
    Text = "Boost Amount", Default = 0.5, Min = 0, Max = 5, Rounding = 4, Compact = false,
    Callback = function(v) jpboost = math.floor(v * 10 + 0.5) / 10 end,
})

local canJump = true
UserInputService.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.Space and Toggles.JP.Value and canJump then
        canJump = false
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local pushed = 0
            while pushed < jpboost do
                root.CFrame = root.CFrame + Vector3.new(0, jpboost / 2, 0)
                pushed = pushed + jpboost / 2
                task.wait(0.05)
            end
        end
        task.wait(0.5)
        canJump = true
    end
end)

-- Auto Form
local TabForm = LeftBox2:AddTab("Auto Form")
TabForm:AddToggle("AutoForm", { Text = "Enable" })
Toggles.AutoForm:OnChanged(function() autoForm = Toggles.AutoForm.Value end)

-- ── LEFT BOX 3 ───────────────────────────────────────────────
local LeftBox3 = Tabs.Main:AddLeftTabbox()

-- Fatigue & Cooldown
local TabFatigue = LeftBox3:AddTab("Fatigue")
TabFatigue:AddToggle("NoJumpFatigue",  { Text = "No Jump Fatigue"  })
TabFatigue:AddToggle("NoJumpCooldown", { Text = "No Jump Cooldown" })
Toggles.NoJumpFatigue:OnChanged(function()  noJumpFatigue  = Toggles.NoJumpFatigue.Value  end)
Toggles.NoJumpCooldown:OnChanged(function() noJumpCooldown = Toggles.NoJumpCooldown.Value end)

task.spawn(function()
    while true do
        task.wait(0.1)
        local c = player.Character if not c then continue end
        local h = c:FindFirstChildOfClass("Humanoid") if not h then continue end
        if noJumpFatigue  then
            local jf = c:FindFirstChild("JumpFatigue") if jf then jf:Destroy() end
        end
        if noJumpCooldown then
            h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
            if h:GetState() == Enum.HumanoidStateType.Landed then h:ChangeState(Enum.HumanoidStateType.Running) end
            if h.Jump then h.Jump = false end
        end
    end
end)

-- Auto Emp / Dest
local TabEmpDest = LeftBox3:AddTab("Emp & Dest")
local goaldistance = "Close Goal"
TabEmpDest:AddToggle("AutoEmp",  { Text = "Auto Emp"         })
TabEmpDest:AddToggle("AutoDest", { Text = "Auto Destruction" })
TabEmpDest:AddDropdown("GoalDistanceSettings", {
    Values = { "Close Goal", "Far Goal" }, Default = 0, Multi = false, Text = "Select Goal",
    Callback = function(v) goaldistance = v end,
})
Toggles.AutoDest:OnChanged(function() AutoDest = Toggles.AutoDest.Value end)
Toggles.AutoEmp:OnChanged(function()  AutoEmp  = Toggles.AutoEmp.Value  end)

-- ── RIGHT SIDE ───────────────────────────────────────────────
local RightBox1 = Tabs.Main:AddRightTabbox()

-- Auto Flick
local TabFlick = RightBox1:AddTab("Auto Flick")
TabFlick:AddToggle("AutoFlick", { Text = "Enable" })
TabFlick:AddSlider("FHeight",        { Text = "Flick Height",   Default = 0.95, Min = 0,  Max = 8,  Rounding = 1, Compact = false, Callback = function(v) flickupper    = v end })
TabFlick:AddSlider("FPower",         { Text = "Flick Power",    Default = 0,    Min = -4, Max = 8,  Rounding = 3, Compact = false, Callback = function(v) flickpower    = v end })
TabFlick:AddSlider("FDirectionBuff", { Text = "Direction Buff", Default = 3,    Min = -4, Max = 20, Rounding = 2, Compact = false, Callback = function(v) directionbuff = v end })
TabFlick:AddDropdown("FlickConfig", {
    Values = { "5'3 - 5'5", "5'8 - 5'11", "6'0 - 6'3" }, Default = 0, Multi = false, Text = "Flick Config",
    Callback = function(v)
        if     v == "5'3 - 5'5"  then Options.FHeight:SetValue("1.2") Options.FPower:SetValue("0.034")  Options.FDirectionBuff:SetValue("0")
        elseif v == "6'0 - 6'3"  then Options.FHeight:SetValue("8")   Options.FPower:SetValue("-1.115") Options.FDirectionBuff:SetValue("4.38")
        elseif v == "5'8 - 5'11" then Options.FHeight:SetValue("2")   Options.FPower:SetValue("0.034")  Options.FDirectionBuff:SetValue("0.14") end
    end,
})
Toggles.AutoFlick:OnChanged(function() autoFlick = Toggles.AutoFlick.Value end)
TabFlick:AddLabel("Keybind"):AddKeyPicker("FlickKey", {
    Default = "Z", SyncToggleState = false, Mode = "Toggle", Text = "Auto Flick Key",
    Callback = function() if autoFlick then fireFlick() end end,
})

-- Ego & Stam
local TabStam = RightBox1:AddTab("Ego & Stam")
TabStam:AddSlider("MaxStam", {
    Text = "Max Stamina", Default = 0, Min = 100, Max = 7000, Rounding = 3, Compact = false,
    Callback = function(v)
        local c = player.Character if not c then return end
        local s = c:FindFirstChild("Stamina") if s then s:SetAttribute("Max", v) end
    end,
})
TabStam:AddSlider("MaxEgo", {
    Text = "Max Ego", Default = 100, Min = 100, Max = 600, Rounding = 3, Compact = false,
    Callback = function(v)
        local c = player.Character if not c then return end
        local e = c:FindFirstChild("Ego") if e then e:SetAttribute("Max", v) end
    end,
})
TabStam:AddButton({
    Text = "Set Stamina Full",
    Func = function()
        local c = player.Character if not c then return end
        local h = c:FindFirstChild("Humanoid") if not h then return end
        local acc = Instance.new("Accessory") acc.Name = "FullStamina"
        local prt = Instance.new("Part")
        prt.Name = "Handle" prt.Size = Vector3.new(1,1,1)
        prt.Color = Color3.fromRGB(0,255,0) prt.Anchored = false prt.CanCollide = false prt.Parent = acc
        local att = Instance.new("Attachment") att.Name = "HatAttachment" att.Parent = prt
        acc.Parent = c h:AddAccessory(acc)
    end,
    DoubleClick = false,
})

-- ── TARGET HELPERS ───────────────────────────────────────────
local rightClickHeld = false
UserInputService.InputBegan:Connect(function(i,_) if i.UserInputType == Enum.UserInputType.MouseButton2 then rightClickHeld = true  end end)
UserInputService.InputEnded:Connect(function(i,_) if i.UserInputType == Enum.UserInputType.MouseButton2 then rightClickHeld = false end end)

local function getTargets()
    local c = player.Character if not c then return {}, nil end
    local h = c:FindFirstChild("HumanoidRootPart") if not h then return {}, nil end
    local t = {}
    for _, fn in ipairs({"AIGKRED","AIGKWHITE"}) do
        local f = Workspace:FindFirstChild(fn)
        if f then local p = f:FindFirstChild("Torso") or f:FindFirstChild("HumanoidRootPart") if p then table.insert(t, p) end end
    end
    local gdf = Workspace:FindFirstChild("GoalDetector")
    if gdf then for _, g in ipairs(gdf:GetChildren()) do if g:IsA("BasePart") then table.insert(t, g) end end end
    return t, h
end

local function findFarthest()
    local t, h = getTargets() if not h then return nil end
    local b, d = nil, 0
    for _, v in ipairs(t) do local x = (v.Position - h.Position).Magnitude if x > d then d=x b=v end end
    return b
end

local function findClosest()
    local t, h = getTargets() if not h then return nil end
    local b, d = nil, math.huge
    for _, v in ipairs(t) do local x = (v.Position - h.Position).Magnitude if x < d then d=x b=v end end
    return b
end

local function isDestOpen()
    local c = player.Character if not c or not c:FindFirstChild("ActivationT") then return false end
    local ok, mt = pcall(function() return player.PlayerGui.Main.DribblingStyle.MetavisionStyleText end)
    return ok and mt and mt.Text == "Genius Style: Destruction"
end

local function getRiptide()
    local ok, mg = pcall(function() return player.PlayerGui.Main end) if not ok or not mg then return nil end
    local cv = mg:FindFirstChild("Curve") if not cv then return nil end
    if cv:FindFirstChild("Left") and cv.Left.Visible then return "Left"
    elseif cv:FindFirstChild("Right") and cv.Right.Visible then return "Right" end
end

RunService.RenderStepped:Connect(function()
    if not AutoDest or not rightClickHeld then return end
    local cs = getRiptide() if not cs then return end
    if not isDestOpen() then return end
    local tgt = goaldistance == "Far Goal" and findFarthest() or findClosest() if not tgt then return end
    local cam = workspace.CurrentCamera local cp = cam.CFrame.Position
    local d   = (tgt.Position - cp).Magnitude
    local yo  = goaldistance == "Far Goal" and (math.clamp(d/5,150,600)+370) or (math.clamp(d/7,50,200)-20)
    local tp  = tgt.Position + Vector3.new(2, 0, 2)
    cam.CFrame = CFrame.lookAt(cp, tp + Vector3.new(0, yo, 0))
    local rl = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if rl then
        local tc = CFrame.lookAt(rl.Position, tp)
        if cs == "Right" then tc = tc * CFrame.Angles(0, math.rad(90),  0)
        elseif cs == "Left" then tc = tc * CFrame.Angles(0, math.rad(-90), 0) end
        rl.CFrame = tc
    end
end)

RunService.RenderStepped:Connect(function()
    if not AutoEmp or not rightClickHeld then return end
    local c = player.Character if not c then return end
    if not (c:FindFirstChild("ActivationW") and player:GetAttribute("Weapon") == "Emperor") then return end
    local tgt = findClosest() if not tgt then return end
    local cam = workspace.CurrentCamera local cp = cam.CFrame.Position
    cam.CFrame = CFrame.lookAt(cp, tgt.Position + Vector3.new(2, math.clamp((tgt.Position-cp).Magnitude/6,2,6), 2))
end)

local function instantTurn(_, state)
    if state == Enum.UserInputState.Begin and autoForm then
        local tgt = findClosest() local c = player.Character
        if tgt and c then
            local r = c:FindFirstChild("HumanoidRootPart")
            if r then
                r.CFrame = CFrame.lookAt(r.Position, Vector3.new(tgt.Position.X, tgt.Position.Y-4, tgt.Position.Z))
                          * CFrame.Angles(0, math.rad(180), 0)
            end
        end
    end
    return Enum.ContextActionResult.Pass
end
ContextActionService:BindActionAtPriority("KOZInstantTurn", instantTurn, false, 9999, Enum.KeyCode.R)

-- ============================================================
-- AUTO GK TAB
-- ============================================================
local GKRootPart    = (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
local GKBallsFolder = Workspace:WaitForChild("Balls")
local gkTracked     = {}
local gkCooldown    = false

player.CharacterAdded:Connect(function(char)
    GKRootPart = char:WaitForChild("HumanoidRootPart")
end)

-- ── GK LEFT ─────────────────────────────────────────────────
local GKLeftBox = Tabs.AutoGK:AddLeftTabbox()
local TabGKMain = GKLeftBox:AddTab("Enable & Keys")

TabGKMain:AddToggle("AutoGKEnabled", { Text = "Enable Auto GK", Default = false })
TabGKMain:AddLabel("Activation Key (hold)"):AddKeyPicker("GKActivationKey", { Default = "X", Text = "Activation",  Mode = "Toggle", SyncToggleState = false })
TabGKMain:AddLabel("Center Catch"):AddKeyPicker("GKCatchKey",               { Default = "R", Text = "Catch",       Mode = "Toggle", SyncToggleState = false })
TabGKMain:AddLabel("Dive Left"):AddKeyPicker("GKLeftKey",                   { Default = "Q", Text = "Dive Left",   Mode = "Toggle", SyncToggleState = false })
TabGKMain:AddLabel("Dive Right"):AddKeyPicker("GKRightKey",                 { Default = "E", Text = "Dive Right",  Mode = "Toggle", SyncToggleState = false })

-- ── GK RIGHT ────────────────────────────────────────────────
local GKRightBox  = Tabs.AutoGK:AddRightTabbox()
local TabGKConfig = GKRightBox:AddTab("Settings")

TabGKConfig:AddSlider("GKProximity",     { Text = "Proximity Range",      Default = 20,   Min = 5,   Max = 50,  Rounding = 0 })
TabGKConfig:AddSlider("GKReaction",      { Text = "Reaction Time",        Default = 0.55, Min = 0.1, Max = 1.5, Rounding = 2 })
TabGKConfig:AddSlider("GKCenterWidth",   { Text = "Center Width (studs)", Default = 2.5,  Min = 0.5, Max = 10,  Rounding = 1 })
TabGKConfig:AddSlider("GKJumpThreshold", { Text = "Jump Threshold",       Default = -5.0, Min = -15, Max = 5,   Rounding = 1 })
TabGKConfig:AddSlider("GKMinVelocity",   { Text = "Min Ball Velocity",    Default = 20,   Min = 1,   Max = 80,  Rounding = 0 })

-- ── GK LOGIC ────────────────────────────────────────────────
local GK_ANIM = {
    ["rbxassetid://103851292047365"] = 12,
    ["rbxassetid://131233496960522"] = 22,
}

local function GKKey(name, default)
    local ok, opt = pcall(function() return Options[name] end)
    if ok and opt then local kc = Enum.KeyCode[opt.Value] if kc then return kc end end
    return default
end

local function GKDoAction(aType, dirKey)
    if gkCooldown then return end
    gkCooldown = true
    task.spawn(function()
        local catchKey = GKKey("GKCatchKey", Enum.KeyCode.R)
        if aType == "JumpCatch" or aType == "JumpDive" then
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
            task.wait(0.02)
        end
        if aType == "CenterCatch" or aType == "JumpCatch" then
            VirtualInputManager:SendKeyEvent(true,  catchKey, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, catchKey, false, game)
        elseif aType == "SideDive" or aType == "JumpDive" then
            VirtualInputManager:SendKeyEvent(true,  dirKey, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, dirKey, false, game)
        end
        if aType == "JumpCatch" or aType == "JumpDive" then
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
        end
        task.wait(0.4)
        gkCooldown = false
    end)
end

local function GKCheckAnim(ball)
    for _, op in pairs(Players:GetPlayers()) do
        if op == player then continue end
        local ch  = op.Character
        local hum = ch and ch:FindFirstChild("Humanoid")
        if not hum then continue end
        local hrpOp = ch:FindFirstChild("HumanoidRootPart")
        if not hrpOp then continue end
        if (hrpOp.Position - ball.Position).Magnitude < 10 then
            for _, t in pairs(hum:GetPlayingAnimationTracks()) do
                local r = GK_ANIM[t.Animation.AnimationId]
                if r and (ball.Position - GKRootPart.Position).Magnitude <= r then return true end
            end
        end
    end
    return false
end

local function GKPredict(ball)
    if not Toggles.AutoGKEnabled.Value then return end
    if GKBallsFolder:FindFirstChild("ActionImmortal") then return end

    local vel = ball.AssemblyLinearVelocity
    local pos = ball.Position + vel * player:GetNetworkPing()
    local cf  = GKRootPart.CFrame
    local rel = cf:PointToObjectSpace(pos)
    local L   = GKKey("GKLeftKey",  Enum.KeyCode.Q)
    local R   = GKKey("GKRightKey", Enum.KeyCode.E)

    local prox  = Options.GKProximity.Value
    local cw    = Options.GKCenterWidth.Value
    local react = Options.GKReaction.Value
    local jt    = Options.GKJumpThreshold.Value
    local mv    = Options.GKMinVelocity.Value

    -- PATH A: panic
    if rel.Magnitude <= prox then
        GKDoAction(math.abs(rel.X) < cw and "CenterCatch" or "SideDive", rel.X > 0 and R or L)
        return
    end

    -- PATH B: anim trigger
    if GKCheckAnim(ball) then
        GKDoAction("JumpDive", rel.X > 0 and R or L)
        return
    end

    -- PATH C: trajectory
    if vel.Magnitude < mv then return end
    local sP, sV = pos, vel
    local lZ     = rel.Z
    local dt     = 0.015

    for i = 1, 60 do
        sV = sV + Vector3.new(0, -160, 0) * dt
        sP = sP + sV * dt
        local fR = cf:PointToObjectSpace(sP)
        if lZ * fR.Z <= 0 then
            if i*dt <= react and math.abs(fR.X) < 30 and fR.Y < 20 then
                local high = fR.Y > jt
                if math.abs(fR.X) < cw then
                    GKDoAction(high and "JumpCatch" or "CenterCatch", nil)
                else
                    GKDoAction(high and "JumpDive" or "SideDive", fR.X > 0 and R or L)
                end
            end
            break
        end
        lZ = fR.Z
    end
end

local function GKAddBall(ball)
    if not ball:IsA("BasePart") then return end
    gkTracked[ball] = true
    ball.AncestryChanged:Connect(function()
        if not ball:IsDescendantOf(Workspace) then gkTracked[ball] = nil end
    end)
end

for _, b in pairs(GKBallsFolder:GetChildren()) do GKAddBall(b) end
GKBallsFolder.ChildAdded:Connect(GKAddBall)

RunService.RenderStepped:Connect(function()
    if not GKRootPart then return end
    if not Toggles.AutoGKEnabled.Value then return end
    if not UserInputService:IsKeyDown(GKKey("GKActivationKey", Enum.KeyCode.X)) then return end
    for ball in pairs(gkTracked) do GKPredict(ball) end
end)

-- ============================================================
-- UI SETTINGS TAB
-- ============================================================
Library:OnUnload(function() Library.Unloaded = true end)

local UISettingsBox = Tabs["UI Settings"]:AddLeftTabbox()
local TabMenu       = UISettingsBox:AddTab("Menu")
TabMenu:AddButton("Unload", function() Library:Unload() end)
TabMenu:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", { Default = "End", NoUI = true, Text = "Menu keybind" })
Library.ToggleKeybind = Options.MenuKeybind

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
ThemeManager:SetFolder("KOZHUB")
SaveManager:SetFolder("KOZHUB/game")
SaveManager:BuildConfigSection(Tabs["UI Settings"])
ThemeManager:ApplyToTab(Tabs["UI Settings"])
SaveManager:LoadAutoloadConfig()
