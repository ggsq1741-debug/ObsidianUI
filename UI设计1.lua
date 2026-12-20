-- =================== 全局屏蔽日志（兼容版） ===================
do
    local ok1 = pcall(function() print = function() end end)
    local ok2 = pcall(function() warn = function() end end)
    local ok3 = pcall(function() printidentity = function() end end)

    if not ok1 and hookfunction then
        pcall(function() hookfunction(print, function() end) end)
    end
    if not ok2 and hookfunction then
        pcall(function() hookfunction(warn, function() end) end)
    end
    if not ok3 and hookfunction then
        pcall(function() hookfunction(printidentity, function() end) end)
    end
end
-- ===========================================================
local function JD_NOTIFY(title, message)
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = title,
        Text = message,
        Duration = 5,
    })
end

local hookVelocity = false -- 默认关闭
local hookVelocity = false -- 默认关闭
local mt = getrawmetatable(game)
local old = mt.__index
setreadonly(mt, false)

mt.__index = newcclosure(function(self, key)
    if hookVelocity and (key == "AssemblyLinearVelocity" or key == "Velocity") and self:IsA("BasePart") then
        return Vector3.new(0, 0, 0)
    end
    return old(self, key)
end)

setreadonly(mt, true)
-- ============================================
-- 检测多个指定玩家加入服务器并提示（纯源码）
-- ============================================

local TARGET_NAMES = {
    "Suponjibobu00",
    "YK666308",
    "某某某3",
} -- 需要监控的玩家名字，随意增加

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- 快速查表
local targetSet = {}
for _, name in ipairs(TARGET_NAMES) do
    targetSet[string.lower(name)] = name
end

-- 创建提示界面
local function showNotification(playerName)
    local oldGui = LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("TargetJoinNotify")
    if oldGui then oldGui:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "TargetJoinNotify"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 400, 0, 80)
    frame.Position = UDim2.new(0.5, -200, 0, 50)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 80, 80)
    stroke.Thickness = 2
    stroke.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Position = UDim2.new(0, 0, 0, 8)
    title.BackgroundTransparency = 1
    title.Text = "目标玩家加入不是脚本作者就是管理员"
    title.TextColor3 = Color3.fromRGB(255, 80, 80)
    title.TextSize = 20
    title.Font = Enum.Font.GothamBold
    title.Parent = frame

    local content = Instance.new("TextLabel")
    content.Size = UDim2.new(1, 0, 0, 28)
    content.Position = UDim2.new(0, 0, 0, 40)
    content.BackgroundTransparency = 1
    content.Text = playerName .. " 加入了服务器！"
    content.TextColor3 = Color3.fromRGB(255, 255, 255)
    content.TextSize = 16
    content.Font = Enum.Font.Gotham
    content.Parent = frame

    -- 淡入
    frame.BackgroundTransparency = 1
    title.TextTransparency = 1
    content.TextTransparency = 1
    task.spawn(function()
        for i = 0, 20 do
            local t = i / 20
            frame.BackgroundTransparency = 0.8 - 0.6 * t
            title.TextTransparency = 1 - t
            content.TextTransparency = 1 - t
            task.wait(0.01)
        end
    end)

    -- 30 秒后淡出
    task.delay(30, function()
        for i = 0, 20 do
            local t = i / 20
            frame.BackgroundTransparency = 0.2 + 0.8 * t
            title.TextTransparency = t
            content.TextTransparency = t
            task.wait(0.01)
        end
        gui:Destroy()
    end)

    -- 提示音
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://4590662766"
    sound.Volume = 0.9
    sound.Parent = gui
    sound:Play()
end

-- 检查玩家是否在监控列表里
local function checkPlayer(player)
    if targetSet[string.lower(player.Name)] then
        showNotification(player.Name)
    end
end

-- 检查已经在服务器里的玩家
for _, player in ipairs(Players:GetPlayers()) do
    checkPlayer(player)
end

-- 监听后续加入的玩家
Players.PlayerAdded:Connect(checkPlayer)
-- ==================== 服务 ====================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ==================== 加载 Obsidian UI（代理链接） ====================
local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = Library.Options
local Toggles = Library.Toggles

-- N：原文件调了 8 次但从未定义，补上；兼容 Obsidian 两种 Notify 签名
local function N(a, b, c)
    pcall(function()
        if type(a) == "table" then
            Library:Notify(a)
        else
            Library:Notify({ Title = tostring(a), Content = tostring(b), Duration = c or 3 })
        end
    end)
end
-- ==================== 紫色主题 ====================
Library.Scheme.FontColor = Color3.fromRGB(190, 120, 255)
Library.Scheme.SecondaryFontColor = Color3.fromRGB(160, 95, 220)
Library.Scheme.AccentColor = Color3.fromRGB(155, 60, 225)
Library.Scheme.WhiteColor = Library.Scheme.FontColor
Library:UpdateColorsUsingRegistry()

Library.ForceCheckbox = false
Library.ShowToggleFrameInKeybinds = true

-- ==================== 创建窗口 ====================
local Window = Library:CreateWindow({
    Title = "港猫的通缉中国希望",
    Footer = "欢迎使用",
    Icon = "rbxassetid://139998751488080",
    NotifySide = "Right",
    ShowCustomCursor = false,
    Center = true,
    AutoShow = true,
    Resizable = true,
    MobileButtonsSide = "F",
})

Window:SetBackgroundImage("https://raw.githubusercontent.com/ggsq1741-debug/cQ/refs/heads/main/6979f443-2573-4441-a216-64c1eb2ee5df.png")
Window.BackgroundTransparency = 0.9
Window:SetCornerRadius(100) 
-- ==================== 创建所有标签页 ====================
local Tabs = {
    gg   = Window:AddTab("公告", "megaphone"),
    wj   = Window:AddTab("玩家", "users"),
    tanke   = Window:AddTab("坦克+地下堡垒", "car"),
    flup   = Window:AddTab("防录屏设置选项", "rbxassetid://7733655834"),
    qiang   = Window:AddTab("枪无全部属性修改", "rbxassetid://140713420056179"),
    hunhuan   = Window:AddTab("太极魂环", "badge"),
    zx   = Window:AddTab("准心设置", "rbxassetid://7733666258"),
    yy   = Window:AddTab("音乐 Music", "rbxassetid://7734020554"),
    sf   = Window:AddTab("甩飞", "rbxassetid://7733799371"),
    fc   = Window:AddTab("车辆控制", "rbxassetid://7733708835"),
    jx   = Window:AddTab("远程击杀", "crown"),
    fz  = Window:AddTab("辅助瞄准进阶", "crosshair"),
    gh   = Window:AddTab("光环设置", "crown"),
    zj  = Window:AddTab("子追静默瞄准", "target"),
    ESP  = Window:AddTab("ESP", "eye"),
    ESPP = Window:AddTab("ESP2", "eye"),
    wb   = Window:AddTab("ESP物品", "box"),
    lc   = Window:AddTab("自动化农场", "rbxassetid://7733920117"),
    qq   = Window:AddTab("删除", "trash-2"),
    rsao = Window:AddTab("娱乐功能+大肥鱼小宠物", "zap"),
    gm   = Window:AddTab("购买", "shopping-cart"),
    FPS   = Window:AddTab("FPS优化", "rbxassetid://94212016861936"),
    UI   = Window:AddTab("UI 设置", "settings"),
}
-----公告-------
-- ==================== 公告标签页 ====================
local ggLeft  = Tabs.gg:AddLeftGroupbox(" 公告栏")
local ggRight = Tabs.gg:AddRightGroupbox("使用说明")

ggLeft:AddLabel("欢迎使用 港猫的通缉中国希望")
ggLeft:AddDivider()
ggLeft:AddLabel("2026.12.11更新军事基地和研究所功能")
ggLeft:AddLabel("售后1109337389🟢")

-- ⭐ 复制售后群（放在售后信息下方，醒目位置）
ggLeft:AddButton({
    Text = "🟢复制售后群🟢",
    Func = function()
        if setclipboard then
            setclipboard("1109337389")
            Library:Notify({Title = "已复制", Text = "纸飞机：@you25801", Duration = 3})
        else
            Library:Notify({Title = "提示", Text = "纸飞机：@you25801", Duration = 5})
        end
    end,
})

ggLeft:AddButton({
    Text = "🟢复制dc🟢",
    Func = function()
        if setclipboard then
            setclipboard("https://discord.gg/rEAd5RdNe")
            Library:Notify({Title = "已复制", Text = "纸飞机：@you25801", Duration = 3})
        else
            Library:Notify({Title = "提示", Text = "纸飞机：@you25801", Duration = 5})
        end
    end,
})
ggLeft:AddDivider()
ggLeft:AddLabel("更新内容：")
ggLeft:AddLabel("• 新版本")
ggLeft:AddLabel("• 由于前面光环等功能失效现已修复")
ggLeft:AddLabel("• 2026/12/13/不知道")
ggLeft:AddDivider()

-- ==================== 右侧：使用说明 ====================
ggRight:AddLabel("使用提示")
ggRight:AddDivider()
ggRight:AddLabel("1. 跑步拉回时")
ggRight:AddLabel("   请连续跳跃再奔跑")
ggRight:AddDivider()
ggRight:AddLabel("2.添加新功能")
ggRight:AddLabel("优化辅助瞄准")
ggRight:AddDivider()
ggRight:AddLabel("3. ESP 如果没显示")
ggRight:AddLabel("   先把总开关打开")
ggRight:AddDivider()
ggRight:AddLabel("4. 子弹追踪问题")
ggRight:AddLabel("尽量拿自动步枪")

ggRight:AddDivider()

ggRight:AddButton({
    Text = "重新显示公告",
    Func = function()
        Library:Notify({Title = "公告", Text = "脚本已加载，祝你使用愉快！", Duration = 5})
    end,
})
-- ==================== 通用工具函数 ====================
local function getCharacter()
    if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        return LocalPlayer.Character
    end
    return nil
end

-- ==================== 玩家页：超级快跑 ====================
local speedConn, currentSpeed = nil, 1
local function updateChar()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if speedConn then speedConn:Disconnect() speedConn = nil end
    if not hum or currentSpeed <= 1 then return end
    speedConn = RunService.Heartbeat:Connect(function()
        if not LocalPlayer.Character then
            speedConn:Disconnect() speedConn = nil
            return
        end
        local h = LocalPlayer.Character.Humanoid
        if h.MoveDirection.Magnitude > 0 then
            LocalPlayer.Character:TranslateBy(h.MoveDirection * currentSpeed / 10)
        end
    end)
end
LocalPlayer.CharacterAdded:Connect(updateChar)
task.spawn(updateChar)

local speedGroup = Tabs.wj:AddLeftGroupbox("超级快跑")

speedGroup:AddInput("Speed_Input", {
    Text = "超级快跑 (输入1~200数字)",
    Default = "1",
    Numeric = true,
    Finished = true,
    Placeholder = "输入1~200",
    Callback = function(val)
        local num = tonumber(val)
        if not num then return end
        currentSpeed = math.clamp(num, 1, 200)
        updateChar()
    end,
})

speedGroup:AddSlider("Speed_Slider", {
    Text = "超级快跑(滑块)",
    Default = 1,
    Min = 1,
    Max = 200,
    Rounding = 0,
    Suffix = " studs",
    Callback = function(val)
        currentSpeed = val
        updateChar()
    end,
})

-- ==================== 玩家页：无限跳 ====================
local isInfiniteJumpEnabled = false
UserInputService.JumpRequest:Connect(function()
    if isInfiniteJumpEnabled then
        local character = getCharacter()
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end
end)

-- ==================== 玩家页：飞行（防检测优化版） ====================
local FlyingEnabled = false
local FlightSpeed = 180 -- 建议不要超过 200，太快会触发坐标瞬移检测
local CurrentAO, CurrentLV, CurrentMoverAttachment, FlightConnection
local flyHumanoid = nil

-- ⭐ 升级 Hook：当开启飞行时，欺骗服务器你的速度永远是 0
local mt_hook = getrawmetatable(game)
local old_hook = mt_hook.__index
setreadonly(mt_hook, false)
mt_hook.__index = newcclosure(function(self, key)
    -- 如果正在飞行，并且服务器试图读取你的速度，直接返回 0
    if FlyingEnabled and (key == "AssemblyLinearVelocity" or key == "Velocity") and self:IsA("BasePart") then
        return Vector3.new(0, 0, 0)
    end
    -- 原有的防摔落 Hook
    if hookVelocity and (key == "AssemblyLinearVelocity" or key == "Velocity") and self:IsA("BasePart") then
        return Vector3.new(0, 0, 0)
    end
    return old_hook(self, key)
end)
setreadonly(mt_hook, true)

local function getFlyControlModule()
    local PlayerModule = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")
    return require(PlayerModule:WaitForChild("ControlModule"))
end

local function setupFlyBodyMovers(character)
    local hrp = character:WaitForChild("HumanoidRootPart")
    local humanoid = character:WaitForChild("Humanoid")
    local moverParent = workspace:FindFirstChildOfClass("Terrain") or workspace

    local moverAttachment = Instance.new("Attachment", hrp)
    moverAttachment.Name = "FlightAttachment"

    local alignOrientation = Instance.new("AlignOrientation")
    alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    alignOrientation.RigidityEnabled = true
    alignOrientation.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    alignOrientation.CFrame = hrp.CFrame
    alignOrientation.Attachment0 = moverAttachment
    alignOrientation.Parent = moverParent

    local linearVelocity = Instance.new("LinearVelocity")
    linearVelocity.VectorVelocity = Vector3.new(0, 0, 0)
    linearVelocity.MaxForce = 9e9
    linearVelocity.Attachment0 = moverAttachment
    linearVelocity.Parent = moverParent

    return alignOrientation, linearVelocity, moverAttachment, humanoid
end

local function startFlying()
    if FlyingEnabled then return end
    local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    if not character then return end

    CurrentAO, CurrentLV, CurrentMoverAttachment, flyHumanoid = setupFlyBodyMovers(character)
    FlyingEnabled = true -- 开启后，上面的 Hook 就会生效

    -- 强行夺取网络所有权，防止服务器乱动你
    pcall(function() character.HumanoidRootPart:SetNetworkOwner(LocalPlayer) end)

    local controlModule = getFlyControlModule()

    FlightConnection = RunService.Heartbeat:Connect(function()
        if not FlyingEnabled or not CurrentLV or not CurrentAO then
            if FlightConnection then
                FlightConnection:Disconnect()
                FlightConnection = nil
            end
            return
        end

        local moveVector = controlModule:GetMoveVector()
        local cam = workspace.CurrentCamera

        local F, B, L, R, Q, E = 0, 0, 0, 0, 0, 0
        F = -moveVector.Z
        B = moveVector.Z
        L = -moveVector.X
        R = moveVector.X

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then F = 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then B = 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then L = 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then R = 1 end
        -- 手机端跳跃上升
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then Q = 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then E = 1 end

        local flightVector = (cam.CFrame.LookVector * (F - B) +
                              cam.CFrame.RightVector * (R - L) +
                              Vector3.new(0, 1, 0) * (Q - E))

        if flightVector.Magnitude > 0 then
            CurrentLV.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
            CurrentLV.VectorVelocity = flightVector.Unit * FlightSpeed
        else
            -- ⭐ 如果松开摇杆，速度设为 0，悬停在原地
            CurrentLV.VectorVelocity = Vector3.new(0, 0, 0)
        end

        CurrentAO.CFrame = workspace.CurrentCamera.CFrame
        if character and character:FindFirstChild("Humanoid") then
            character.Humanoid.PlatformStand = true
        end
    end)

    print("飞行已开启，速度:", FlightSpeed)
end

local function stopFlying()
    if not FlyingEnabled then return end
    FlyingEnabled = false

    if FlightConnection then
        FlightConnection:Disconnect()
        FlightConnection = nil
    end

    local character = LocalPlayer.Character
    if character and character:FindFirstChild("Humanoid") then
        character.Humanoid.PlatformStand = false
    end

    if CurrentAO then CurrentAO:Destroy() CurrentAO = nil end
    if CurrentLV then CurrentLV:Destroy() CurrentLV = nil end
    if CurrentMoverAttachment then CurrentMoverAttachment:Destroy() CurrentMoverAttachment = nil end

    print("飞行已关闭")
end

local flyGroup = Tabs.wj:AddLeftGroupbox("飞行")

flyGroup:AddToggle("Fly_Toggle", {
    Text = "飞行模式",
    Default = false,
    Tooltip = "",
    Callback = function(v)
        if v then startFlying() else stopFlying() end
    end,
})

flyGroup:AddSlider("Fly_Speed", {
    Text = "飞行速度",
    Default = 120,
    Min = 50,
    Max = 400, 
    Rounding = 0,
    Callback = function(val) FlightSpeed = val end,
})
-- ==================== 玩家页：高跳（防检测·无下压） ====================
local JumpState = {
    JumpOn = false,
    JumpVel = 300,
}
local jumpConn

local function highJump()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then return end

    -- 核心：修改垂直速度，不碰 JumpPower 和 WalkSpeed
    hum:ChangeState(Enum.HumanoidStateType.Jumping)
    hrp.AssemblyLinearVelocity = Vector3.new(
        hrp.AssemblyLinearVelocity.X,
        JumpState.JumpVel,
        hrp.AssemblyLinearVelocity.Z
    )
end

local function startJump()
    if jumpConn then jumpConn:Disconnect() end
    jumpConn = UserInputService.JumpRequest:Connect(function()
        if JumpState.JumpOn then highJump() end
    end)
end

-- 创建黑曜石 UI 控件
local jumpGroup = Tabs.wj:AddRightGroupbox("高跳功能")

jumpGroup:AddToggle("HighJump_On", {
    Text = "启用高跳",
    Default = false,
    Callback = function(v)
        JumpState.JumpOn = v
        if v then 
            startJump() 
        else
            if jumpConn then jumpConn:Disconnect(); jumpConn = nil end
        end
    end,
})

jumpGroup:AddSlider("HighJump_Vel", {
    Text = "跳跃力度",
    Default = 300,
    Min = 40,
    Max = 400,
    Rounding = 0,
    Suffix = " 速度",
    Callback = function(v) 
        JumpState.JumpVel = v 
    end,
})
-- ==================== 玩家页：人物自转 ====================
local SpinEnabled, SpinSpeed = false, 5
local SpinConnection = nil
local function StartSpin()
    if SpinConnection then return end
    SpinConnection = RunService.RenderStepped:Connect(function(dt)
        if not SpinEnabled then return end
        local char = LocalPlayer.Character
        if not char then return end
        local hrp2 = char:FindFirstChild("HumanoidRootPart")
        if not hrp2 then return end
        hrp2.CFrame = hrp2.CFrame * CFrame.Angles(0, math.rad(SpinSpeed) * dt * 60, 0)
    end)
end
local function StopSpin()
    SpinEnabled = false
    if SpinConnection then SpinConnection:Disconnect() SpinConnection = nil end
end
LocalPlayer.CharacterAdded:Connect(function()
    if SpinEnabled then task.wait(0.5) StartSpin() end
end)

local spinGroup = Tabs.wj:AddRightGroupbox("人物自转")

spinGroup:AddToggle("Spin_Toggle", {
    Text = "人物自转",
    Default = false,
    Callback = function(v)
        SpinEnabled = v
        if v then StartSpin() else StopSpin() end
    end,
})

spinGroup:AddSlider("Spin_Speed", {
    Text = "旋转速度",
    Default = 5,
    Min = 1,
    Max = 200,
    Rounding = 0,
    Callback = function(v) SpinSpeed = v end,
})

-- ==================== 玩家页：修改别人头部大小 ====================
local CONFIG = {
    defaultSize = 1,
    minSize = 1,
    maxSize = 5000,
    loadDelay = 0.15,
}

local HeadScaler = {
    enabled = false,
    headSize = CONFIG.defaultSize,
    heartbeatConn = nil,
    playerAddedConn = nil,
    charBindings = {},
    _initialized = false,
}

function HeadScaler:UpdateAllHeads()
    local size = Vector3.new(self.headSize, self.headSize, self.headSize)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local head = player.Character:FindFirstChild("Head")
            if head then
                pcall(function()
                    head.Size = size
                    head.CanCollide = false
                end)
            end
        end
    end
end

function HeadScaler:BindPlayer(player)
    if self.charBindings[player] then return end
    self.charBindings[player] = player.CharacterAdded:Connect(function()
        task.wait(CONFIG.loadDelay)
        self:UpdateAllHeads()
    end)
    task.spawn(function()
        task.wait(CONFIG.loadDelay)
        self:UpdateAllHeads()
    end)
end

function HeadScaler:UnbindPlayer(player)
    if self.charBindings[player] then
        self.charBindings[player]:Disconnect()
        self.charBindings[player] = nil
    end
end

function HeadScaler:ClearAll()
    if self.heartbeatConn then self.heartbeatConn:Disconnect() self.heartbeatConn = nil end
    if self.playerAddedConn then self.playerAddedConn:Disconnect() self.playerAddedConn = nil end
    for player, conn in pairs(self.charBindings) do
        conn:Disconnect()
        self.charBindings[player] = nil
    end
end

function HeadScaler:SetEnabled(enable)
    if self.enabled == enable then return end
    self:ClearAll()
    self.enabled = enable
    if not enable then return end
    self.heartbeatConn = RunService.Heartbeat:Connect(function() self:UpdateAllHeads() end)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then self:BindPlayer(player) end
    end
    self.playerAddedConn = Players.PlayerAdded:Connect(function(player)
        if player ~= LocalPlayer then self:BindPlayer(player) end
    end)
    self:UpdateAllHeads()
end

function HeadScaler:SetSize(newSize)
    local clamped = math.clamp(newSize, CONFIG.minSize, CONFIG.maxSize)
    self.headSize = clamped
    if self.enabled then self:UpdateAllHeads() end
end

Players.PlayerRemoving:Connect(function(player)
    HeadScaler:UnbindPlayer(player)
end)

local headGroup = Tabs.wj:AddRightGroupbox("头部缩放")

headGroup:AddToggle("Head_Toggle", {
    Text = "修改别人头部大小",
    Default = false,
    Callback = function(value) HeadScaler:SetEnabled(value) end,
})

headGroup:AddInput("Head_Size_Input", {
    Text = "别人头部尺寸",
    Default = "1",
    Numeric = true,
    Finished = true,
    Placeholder = "输入1-5000",
    Callback = function(value)
        local num = tonumber(value)
        if num then HeadScaler:SetSize(num) end
    end,
})
---------？？？-----

local laokGroup = Tabs.wj:AddRightGroupbox("坠落功能")

laokGroup:AddToggle("AntiDetect_Enable", {
    Text = "防摔落",
    Default = false,
    Tooltip = "防摔死",
    Callback = function(v)
        hookVelocity = v -- 直接把开关状态赋给顶部的变量
        
        if v then
            print("防检测：已开启")
        else
            print("防检测：已关闭")
        end
    end,
})
-- ==================== 玩家页：通用功能 ====================
local clipConn = nil
local miscGroup = Tabs.wj:AddRightGroupbox("通用功能")

miscGroup:AddToggle("Inf_Jump", {
    Text = "无限跳",
    Default = false,
    Callback = function(state) isInfiniteJumpEnabled = state end,
})

miscGroup:AddToggle("Noclip", {
    Text = "穿墙",
    Default = false,
    Callback = function(enabled)
        if clipConn then clipConn:Disconnect() clipConn = nil end
        if enabled then
            clipConn = RunService.Stepped:Connect(function()
                local char = LocalPlayer.Character
                if not char then return end
                for _, part in ipairs(char:GetChildren()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end)
        else
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetChildren()) do
                    if part:IsA("BasePart") then part.CanCollide = true end
                end
            end
        end
    end,
})

miscGroup:AddButton({
    Text = "踏空行走",
    Tooltip = "点击加载踏空行走",
    Func = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/GhostPlayer352/Test4/main/Float"))()
    end,
})

miscGroup:AddButton({
    Text = "定 (空中定住)",
    Tooltip = "弹出悬浮GUI，开启后角色悬浮空中",
    Func = function()
        local player = LocalPlayer
        local freeze, lockY = false, nil
        local character, root
        local function LoadCharacter()
            character = player.Character or player.CharacterAdded:Wait()
            root = character:WaitForChild("HumanoidRootPart")
        end
        LoadCharacter()
        player.CharacterAdded:Connect(function() task.wait(1) LoadCharacter() end)
        local gui = Instance.new("ScreenGui")
        gui.Name = "AirFreezeUI"; gui.ResetOnSpawn = false
        gui.Parent = player:WaitForChild("PlayerGui")
        local main = Instance.new("Frame")
        main.Size = UDim2.new(0,90,0,90); main.Position = UDim2.new(0.5,-70,0.65,0)
        main.BackgroundColor3 = Color3.fromRGB(25,25,30); main.Parent = gui
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,12); c.Parent = main
        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1,0,0,26); title.BackgroundTransparency = 1
        title.Text = "定"; title.TextColor3 = Color3.new(1,1,1); title.TextSize = 16; title.Parent = main
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0,100,0,32); btn.Position = UDim2.new(0.5,-50,0.48,0)
        btn.BackgroundColor3 = Color3.fromRGB(0,170,255); btn.Text = "开启"
        btn.TextColor3 = Color3.new(1,1,1); btn.TextSize = 14; btn.Parent = main
        local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0,8); tc.Parent = btn
        btn.MouseButton1Click:Connect(function()
            freeze = not freeze
            if freeze then
                btn.Text = "关闭"; btn.BackgroundColor3 = Color3.fromRGB(255,70,70)
                if root then lockY = root.Position.Y end
            else
                btn.Text = "开启"; btn.BackgroundColor3 = Color3.fromRGB(0,170,255); lockY = nil
            end
        end)
        RunService.Heartbeat:Connect(function()
            if freeze and root and lockY then
                local pos = root.Position
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                root.CFrame = CFrame.new(pos.X, lockY, pos.Z) * root.CFrame.Rotation
            end
        end)
    end,
})

local flupLeft = Tabs.flup:AddLeftGroupbox("核心功能")

flupLeft:AddButton({
    Text = "删除目标菜单",
    Func = function()
        task.spawn(function()
            if getgenv()._DK then N("提示", "清理脚本已在运行中", 3); return end
            getgenv()._DK = true

            local function hui()
                if type(gethui) == "function" then
                    local ok, r = pcall(gethui)
                    if ok and r then return r end
                end
                for _, n in ipairs({"get_hidden_gui", "get_hidden_ui", "getprotectedui"}) do
                    local f = rawget(getfenv(), n)
                    if type(f) == "function" then
                        local ok, r = pcall(f)
                        if ok and r then return r end
                    end
                end
                return nil
            end

            local H = hui()
            if not H then
                N("清理失败", "当前执行器不支持隐藏UI读取", 4)
                return
            end

            local function bad(c)
                if not c:IsA("ScreenGui") then return false end
                local n = c.Name
                if n == "TopbarStandard" or n == "TopbarCentered" then return false end
                if n == "NinjaManager" then return false end
                for i = 1, #n do
                    if string.byte(n, i) > 127 then return true end
                end
                return n:match("^[^%w_%s]") ~= nil
            end

            local function clean()
                if not H then return 0 end
                local k = 0
                for _, c in ipairs(H:GetChildren()) do
                    if bad(c) then
                        pcall(function() c:Destroy() end)
                        k = k + 1
                    end
                end
                return k
            end

            local n = clean()
            N("清理成功", "首次清理了 " .. n .. " 个隐藏UI", 3)

            if H then
                H.ChildAdded:Connect(function()
                    task.wait(0.1)
                    clean()
                end)
            end

            task.spawn(function()
                while getgenv()._DK do
                    task.wait(1)
                    clean()
                end
            end)
        end)
    end,
})

-- ==========================================
-- 范围模块（Obsidian 版 · 双样式 + 原始属性备份 + 白名单）
-- ==========================================
-- ==========================================
-- 范围模块（Obsidian 版 · 双样式 + 颜色预设 + 原始属性备份 + 白名单）
-- ==========================================
local _rangeOK, _rangeErr = pcall(function()
    local RangeA = {
        Enabled = false, Size = 8, Transparency = 1,
        Color = Color3.fromRGB(190,190,190), Material = Enum.Material.ForceField,
        Camp = "全部", DebugAlpha = nil,
    } -- 全体生效
    local RangeB = {
        Enabled = false, Size = 8, Transparency = 0.85,
        Color = Color3.fromRGB(190,190,190), Material = Enum.Material.Neon,
        Camp = "全部", DebugAlpha = nil,
    } -- 仅白名单生效

    -- ===== 阵营判定 =====
    local CAMP_OPTIONS = { "全部", "仅警察", "仅辛迪加", "仅平民" }
    local function campMatch(p, camp)
        if camp == nil or camp == "全部" then return true end
        local want = ({ ["仅警察"] = "police", ["仅辛迪加"] = "syndicate", ["仅平民"] = "civilian" })[camp]
        if want == nil then return true end
        if not p then return false end
        local t
        pcall(function() t = p:GetAttribute("currentTeam") end)
        local got = "civilian"
        if t == "police" or t == "cop" then
            got = "police"
        elseif t == "syndicate" or t == "gang" or t == "criminal" then
            got = "syndicate"
        elseif type(t) == "string" and t ~= "" then
            local low = string.lower(t)
            if string.find(low, "police", 1, true) or string.find(low, "cop", 1, true) then
                got = "police"
            elseif string.find(low, "syndicate", 1, true) or string.find(low, "gang", 1, true) or string.find(low, "criminal", 1, true) then
                got = "syndicate"
            end
        end
        return got == want
    end

    local function effectiveTransparency(cfg)
        if type(cfg.DebugAlpha) == "number" then
            return math.clamp(cfg.DebugAlpha, 0, 1)
        end
        return cfg.Transparency
    end

    -- 颜色预设
    local RANGE_COLORS = {
        ["透明"] = { Color = Color3.fromRGB(190,190,190), Transparency = 1,    Material = Enum.Material.ForceField },
        ["红色"] = { Color = Color3.fromRGB(255, 60, 60), Transparency = 0.5, Material = Enum.Material.Neon },
        ["绿色"] = { Color = Color3.fromRGB(60, 255, 60),  Transparency = 0.5, Material = Enum.Material.Neon },
        ["蓝色"] = { Color = Color3.fromRGB(60, 120, 255), Transparency = 0.5, Material = Enum.Material.Neon },
        ["黄色"] = { Color = Color3.fromRGB(255, 230, 60), Transparency = 0.5, Material = Enum.Material.Neon },
        ["紫色"] = { Color = Color3.fromRGB(180, 60, 255), Transparency = 0.5, Material = Enum.Material.Neon },
        ["白色"] = { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.5, Material = Enum.Material.Neon },
    }
    local RANGE_COLOR_OPTIONS = { "透明", "红色", "绿色", "蓝色", "黄色", "紫色", "白色" }

    local function applyRangeColorPreset(cfg, colorName)
        local c = RANGE_COLORS[colorName]
        if not c then return end
        cfg.Color        = c.Color
        cfg.Transparency = c.Transparency
        cfg.Material     = c.Material
    end

    local rangeConns = {}
    local RangeOrig  = {}
    _G.RangeWL = _G.RangeWL or {}

    local function isWL(p)
        return p ~= nil and _G.RangeWL[p.Name] == true
    end

    local function saveOrig(hrp)
        if RangeOrig[hrp] then return end
        RangeOrig[hrp] = {
            Size         = hrp.Size,
            Transparency = hrp.Transparency,
            Color        = hrp.Color,
            Material     = hrp.Material,
            CanCollide   = hrp.CanCollide,
        }
    end

    -- 写入状态缓存：属性一致就不重写
    local AppliedState = {}

    local function applyRangePart(hrp, s, cfg)
        saveOrig(hrp)
        local t = effectiveTransparency(cfg)
        local c = cfg.Color or Color3.fromRGB(190, 190, 190)
        local m = cfg.Material
        local st = AppliedState[hrp]
        if st and st.s == s and st.t == t and st.c == c and st.m == m then
            return
        end
        AppliedState[hrp] = { s = s, t = t, c = c, m = m }
        hrp.Size         = Vector3.new(s, s, s)
        hrp.Transparency = t
        hrp.Color        = c
        hrp.Material     = m
        hrp.CanCollide   = false
    end

    local function resetRangePart(hrp)
        AppliedState[hrp] = nil
        local o = RangeOrig[hrp]
        if not o then return end
        hrp.Size         = o.Size
        hrp.Transparency = o.Transparency
        hrp.Color        = o.Color
        hrp.Material     = o.Material
        hrp.CanCollide   = o.CanCollide
        RangeOrig[hrp]   = nil
    end

    local function applyRangeToPlayer(p, cfg)
        if not p or p == LocalPlayer or not p.Character then return end
        local h = p.Character:FindFirstChild("HumanoidRootPart")
        if h then pcall(applyRangePart, h, math.clamp(cfg.Size, 1, 100), cfg) end
    end

    local function resetRangeToPlayer(p)
        if not p or p == LocalPlayer or not p.Character then return end
        local h = p.Character:FindFirstChild("HumanoidRootPart")
        if h then pcall(resetRangePart, h) end
    end

    local function applyRangeAll(cfg)
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local pass = campMatch(p, cfg.Camp)
                if cfg == RangeB then
                    pass = pass and isWL(p)
                end
                if pass then
                    applyRangeToPlayer(p, cfg)
                else
                    resetRangeToPlayer(p)
                end
            end
        end
    end

    local function resetRangeAll()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then resetRangeToPlayer(p) end
        end
    end

    -- 对单个玩家应用当前生效的范围（含阵营判定 + 不符则还原）
        local function applyForPlayer(p)
            if not p or p == LocalPlayer then return end
            local ch = p.Character
            local h = ch and ch:FindFirstChild("HumanoidRootPart")
            if not h then return end
            if RangeA.Enabled and campMatch(p, RangeA.Camp) then
                pcall(applyRangePart, h, math.clamp(RangeA.Size, 1, 100), RangeA)
            elseif RangeB.Enabled and isWL(p) and campMatch(p, RangeB.Camp) then
                pcall(applyRangePart, h, math.clamp(RangeB.Size, 1, 100), RangeB)
            else
                pcall(resetRangePart, h)
            end
        end

        local teamConns = {}
        local function bindTeamWatch(p)
            if p == LocalPlayer then return end
            if teamConns[p] then
                pcall(function() teamConns[p]:Disconnect() end)
                teamConns[p] = nil
            end
            pcall(function()
                teamConns[p] = p:GetAttributeChangedSignal("currentTeam"):Connect(function()
                    task.wait(0.15)
                    applyForPlayer(p)
                end)
            end)
        end

        local function bindRangePlayer(p)
            if p == LocalPlayer then return end
            if rangeConns[p] then pcall(function() rangeConns[p]:Disconnect() end) end
            -- 重生：三拍重试
            rangeConns[p] = p.CharacterAdded:Connect(function()
                task.wait(1.0)
                applyForPlayer(p)
                task.wait(0.8)
                applyForPlayer(p)
                task.wait(1.2)
                applyForPlayer(p)
            end)
            bindTeamWatch(p)
            -- 关键：新玩家加入时 Character 已存在，CharacterAdded 不会再触发
            task.spawn(function()
                task.wait(0.4)
                applyForPlayer(p)
                task.wait(1.0)
                applyForPlayer(p)
                task.wait(1.5)
                applyForPlayer(p)
                task.wait(2.5)
                applyForPlayer(p)
            end)
        end

        local rangeSweep = nil
        local function startRangeSweep()
        if rangeSweep then return end
        rangeSweep = task.spawn(function()
            while true do
                task.wait(2)
                if RangeA.Enabled or RangeB.Enabled then
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LocalPlayer then applyForPlayer(p) end
                    end
                end
            end
        end)
    end

    for _, p in ipairs(Players:GetPlayers()) do bindRangePlayer(p) end
    Players.PlayerAdded:Connect(function(p)
        bindRangePlayer(p)
        startRangeSweep()
    end)
    Players.PlayerRemoving:Connect(function(p)
        if teamConns[p] then pcall(function() teamConns[p]:Disconnect() end); teamConns[p] = nil end
        if rangeConns[p] then pcall(function() rangeConns[p]:Disconnect() end); rangeConns[p] = nil end
        if p.Character then
            local h = p.Character:FindFirstChild("HumanoidRootPart")
            if h then RangeOrig[h] = nil; AppliedState[h] = nil end
        end
    end)

    startRangeSweep()

    local function setRangeA(on)
        if on == RangeA.Enabled then return end
        RangeA.Enabled = on
        if on then
            RangeB.Enabled = false
            applyRangeAll(RangeA)
        else
            resetRangeAll()
        end
    end

    local function setRangeB(on)
        if on == RangeB.Enabled then return end
        RangeB.Enabled = on
        if on then
            RangeA.Enabled = false
            local cnt = 0
            for _ in pairs(_G.RangeWL) do cnt = cnt + 1 end
            if cnt == 0 then
                Library:Notify("白名单为空，请先勾选玩家", 4)
            end
            applyRangeAll(RangeB)
        else
            resetRangeAll()
        end
    end

    -- ==========================================
    -- 防录屏 Tab：范围（全体生效）
    -- ==========================================
    local flupRangeA = Tabs.flup:AddRightGroupbox("范围 (全体)")

    flupRangeA:AddToggle("RangeA_Enable", {
        Text = "开启范围",
        Default = false,
        Tooltip = "全体玩家碰撞箱放大，作用于所有人",
        Callback = function(state)
            setRangeA(state)
            if state then
                local isClear = (RangeA.Transparency == 1)
                Library:Notify("范围已开启（" .. (isClear and "透明" or "上色") .. "·全体）", 3)
            else
                Library:Notify("范围已关闭", 3)
            end
        end,
    })

    flupRangeA:AddSlider("RangeA_Size", {
        Text = "范围大小",
        Default = 8, Min = 1, Max = 100, Rounding = 0,
        Callback = function(v)
            RangeA.Size = v
            if RangeA.Enabled then applyRangeAll(RangeA) end
        end,
    })

    flupRangeA:AddDropdown("RangeA_Color", {
        Text = "范围颜色",
        Values = RANGE_COLOR_OPTIONS,
        Default = "透明",
        Multi = false,
        Callback = function(v)
            applyRangeColorPreset(RangeA, v)
            if RangeA.Enabled then applyRangeAll(RangeA) end
            if v == "透明" then
                Library:Notify("范围颜色 → 透明", 3)
            else
                Library:Notify("范围颜色 → " .. v .. "", 3)
            end
        end,
    })

    flupRangeA:AddDropdown("RangeA_Camp", {
        Text = "生效阵营",
        Values = CAMP_OPTIONS,
        Default = "全部",
        Multi = false,
        Callback = function(v)
            RangeA.Camp = v
            if RangeA.Enabled then applyRangeAll(RangeA) end
            N("范围阵营", "防录屏范围 → " .. v, 3)
        end,
    })

    flupRangeA:AddToggle("RangeA_DbgTgl", {
        Text = "调试透明度",
        Default = false,
        Tooltip = "开后忽略颜色预设的透明度",
        Callback = function(on)
            RangeA.DebugAlpha = on and 0.5 or nil
            if RangeA.Enabled then applyRangeAll(RangeA) end
            if on then
                N("调试透明度", "已开启，当前 50%", 3)
            else
                N("调试透明度", "已关闭，回到颜色预设", 3)
            end
        end,
    })

    flupRangeA:AddSlider("RangeA_DbgVal", {
        Text = "透明度数值",
        Default = 50, Min = 0, Max = 100, Rounding = 0,
        Callback = function(v)
            if RangeA.DebugAlpha ~= nil then
                RangeA.DebugAlpha = v / 100
                if RangeA.Enabled then applyRangeAll(RangeA) end
            end
        end,
    })

    -- ==========================================
    -- 防录屏 Tab：范围白名单（仅勾选生效）
    -- ==========================================
    local flupRangeB = Tabs.flup:AddRightGroupbox("范围白名单 (仅勾选生效)")

    flupRangeB:AddToggle("RangeB_Enable", {
        Text = "开启范围",
        Default = false,
        Tooltip = "仅对白名单勾选的玩家生效",
        Callback = function(state)
            setRangeB(state)
        end,
    })

    flupRangeB:AddSlider("RangeB_Size", {
        Text = "范围大小",
        Default = 8, Min = 1, Max = 100, Rounding = 0,
        Callback = function(v)
            RangeB.Size = v
            if RangeB.Enabled then applyRangeAll(RangeB) end
        end,
    })

    flupRangeB:AddDropdown("RangeB_Color", {
        Text = "范围颜色",
        Values = RANGE_COLOR_OPTIONS,
        Default = "透明",
        Multi = false,
        Callback = function(v)
            applyRangeColorPreset(RangeB, v)
            if RangeB.Enabled then applyRangeAll(RangeB) end
            Library:Notify("白名单范围颜色 → " .. v, 3)
        end,
    })

    flupRangeB:AddDropdown("RangeB_Camp", {
        Text = "生效阵营",
        Values = CAMP_OPTIONS,
        Default = "全部",
        Multi = false,
        Callback = function(v)
            RangeB.Camp = v
            if RangeB.Enabled then applyRangeAll(RangeB) end
            N("范围阵营", "白名单范围 → " .. v, 3)
        end,
    })

    flupRangeB:AddToggle("RangeB_DbgTgl", {
        Text = "调试透明度",
        Default = false,
        Tooltip = "开后忽略颜色预设的透明度",
        Callback = function(on)
            RangeB.DebugAlpha = on and 0.5 or nil
            if RangeB.Enabled then applyRangeAll(RangeB) end
            if on then
                N("调试透明度", "已开启，当前 50%", 3)
            else
                N("调试透明度", "已关闭，回到颜色预设", 3)
            end
        end,
    })

    flupRangeB:AddSlider("RangeB_DbgVal", {
        Text = "透明度数值",
        Default = 50, Min = 0, Max = 100, Rounding = 0,
        Callback = function(v)
            if RangeB.DebugAlpha ~= nil then
                RangeB.DebugAlpha = v / 100
                if RangeB.Enabled then applyRangeAll(RangeB) end
            end
        end,
    })

    flupRangeB:AddDivider()

    local RangeWL_Toggles = {}

    local function RangeWL_AddFor(plr)
        local name = plr.Name
        if RangeWL_Toggles[name] then return end

        local isAlreadyWL = (_G.RangeWL and _G.RangeWL[name] == true)
        local dn = plr.DisplayName
        local display = (dn ~= "" and dn ~= name)
            and (dn .. " (@" .. name .. ")")
            or name

        local t = flupRangeB:AddToggle("RangeWL_" .. name, {
            Text = display,
            Default = isAlreadyWL,
            Tooltip = "勾选后范围对该玩家生效",
            Callback = function(v)
                _G.RangeWL = _G.RangeWL or {}
                if v then
                    _G.RangeWL[name] = true
                    if RangeB.Enabled then applyRangeToPlayer(plr, RangeB) end
                else
                    _G.RangeWL[name] = nil
                    resetRangeToPlayer(plr)
                end
            end,
        })
        RangeWL_Toggles[name] = t
    end

    local function RangeWL_RemoveFor(name)
        local t = RangeWL_Toggles[name]
        if t then pcall(function() t:Destroy() end); RangeWL_Toggles[name] = nil end
        if _G.RangeWL then _G.RangeWL[name] = nil end
    end

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then RangeWL_AddFor(p) end
    end

    Players.PlayerAdded:Connect(function(p)
        if p ~= LocalPlayer then task.wait(0.3); RangeWL_AddFor(p) end
    end)

    Players.PlayerRemoving:Connect(function(p)
        if p ~= LocalPlayer then RangeWL_RemoveFor(p.Name) end
    end)

    flupRangeB:AddButton({
        Text = "刷新白名单列表",
        Func = function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then RangeWL_AddFor(p) end
            end
            Library:Notify("范围白名单已刷新", 2)
        end,
    })
end)
if not _rangeOK then
    pcall(function()
        warn("[范围模块] " .. tostring(_rangeErr))
        task.spawn(function()
            Library:Notify({
                Title = "范围模块加载失败",
                Content = tostring(_rangeErr),
                Duration = 10,
            })
        end)
    end)
end
-- ==================== 枪械增强 (完全原版移植) ====================
do
    --// ================= 模块 =================
    local Devv, ClientTools
    pcall(function()
        Devv = require(game:GetService("ReplicatedStorage"):WaitForChild("Devv"))
        ClientTools = Devv.load("ClientTools")
    end)
    
    local function getTool()
        if not ClientTools then return nil end
        local okT, t = pcall(function() return ClientTools.GetLocalEquippedTool() end)
        return okT and t or nil
    end

    local function getShooter(tool)
        if not tool or type(tool.GetComponent) ~= "function" then return nil end
        local okS, s = pcall(function() return tool:GetComponent("Shooter") end)
        return okS and s or nil
    end

    --// ================= 配置 =================
    local W = {
        InfAmmo      = false,
        AutoData     = false,
        AutoValue    = "自动推导",
        RateMult     = 1,
        RateOverride = 0,
        UnlockFire    = false,
        NoRecoil      = false,
        Rapid         = false,
        RapidPerFrame = 10,
        SkipChamber   = true,
        RapidStat     = 0,
    }

    --// ================= 射速字段 =================
    local rateOrigin = setmetatable({}, { __mode = "k" })

    local RATE_INTERVAL = {
        "fireDebounce", "pumpFireDebounce", "fireDelay", "fireInterval",
        "shootDelay", "shotDelay", "cooldown", "delay", "timeBetweenShots",
        "fireTime", "cooldownTime", "delayBetweenShots",
    }

    local RATE_SPEED = {
        "fireRate", "rate", "rpm", "cadence", "burstRate",
        "shotsPerSecond", "shotsPerMinute", "roundsPerMinute", "firePerSecond",
    }

    local function applyRate(tbl)
        if type(tbl) ~= "table" then return end
        if not rateOrigin[tbl] then rateOrigin[tbl] = {} end
        local o = rateOrigin[tbl]

        for _, k in ipairs(RATE_INTERVAL) do
            local v = tbl[k]
            if type(v) == "number" and v > 0 then
                if o[k] == nil then o[k] = v end
                local target = (W.RateOverride > 0) and W.RateOverride or (o[k] / W.RateMult)
                if target < 0.002 then target = 0.002 end
                pcall(function() tbl[k] = target end)
            end
        end

        for _, k in ipairs(RATE_SPEED) do
            local v = tbl[k]
            if type(v) == "number" and v > 0 then
                if o[k] == nil then o[k] = v end
                local base = o[k]
                local perMinute = base > 60

                local target
                if W.RateOverride > 0 then
                    local perSec = 1 / math.max(W.RateOverride, 0.002)
                    target = perMinute and (perSec * 60) or perSec
                else
                    target = base * W.RateMult
                end

                pcall(function() tbl[k] = target end)
            end
        end
    end

    --// ================= 全自动 =================
    local morphed = setmetatable({}, { __mode = "k" })

    local AUTO_MAP = {
        semi = "Auto", single = "Auto", pump = "Auto",
        burst = "Auto", bolt = "Auto", boltaction = "Auto",
        singleshot = "Auto", pumpaction = "Auto",
    }

    local function resolveTarget(tool, origMode)
        if W.AutoValue ~= "自动推导" then return W.AutoValue end
        local m = origMode or tool.fireMode
        if type(m) == "string" then
            local key = m:lower():gsub("%s", "")
            if AUTO_MAP[key] then return AUTO_MAP[key] end
            if key == "auto" or key == "automatic" or key == "fullauto" then return m end
        end
        return "Auto"
    end

    local function capture(tool)
        local rec = morphed[tool]
        if rec then return rec end

        local sh = getShooter(tool)
        rec = {
            fireMode     = tool.fireMode,
            isPumpAction = tool.isPumpAction,
            stateFire    = (type(tool.toolState) == "table") and tool.toolState.fireMode or nil,
            shooterFire  = sh and sh.fireMode or nil,
            shooterPump  = sh and sh.isPumpAction or nil,
            target       = nil,
        }
        rec.target = resolveTarget(tool, tool.fireMode)
        morphed[tool] = rec
        return rec
    end

    local function applyAuto(tool)
        local rec = capture(tool)
        local value = (W.AutoValue ~= "自动推导") and W.AutoValue or rec.target

        if tool.fireMode ~= value then
            pcall(function() tool.fireMode = value end)
        end
        if tool.isPumpAction then
            pcall(function() tool.isPumpAction = false end)
        end
        if type(tool.toolState) == "table" and tool.toolState.fireMode ~= value then
            pcall(function() tool.toolState.fireMode = value end)
        end

        pcall(function() tool.overrideChamber = true end)
        if type(tool.toolState) == "table" then
            pcall(function() tool.toolState.chambered = true end)
        end

        local sh = getShooter(tool)
        if sh then
            if sh.fireMode ~= value then
                pcall(function() sh.fireMode = value end)
            end
            if sh.isPumpAction then
                pcall(function() sh.isPumpAction = false end)
            end
        end
    end

    local function restoreOne(tool, rec)
        pcall(function() tool.fireMode = rec.fireMode end)
        pcall(function() tool.isPumpAction = rec.isPumpAction end)
        if type(tool.toolState) == "table" and rec.stateFire ~= nil then
            pcall(function() tool.toolState.fireMode = rec.stateFire end)
        end
        local sh = getShooter(tool)
        if sh then
            if rec.shooterFire ~= nil then pcall(function() sh.fireMode = rec.shooterFire end) end
            if rec.shooterPump ~= nil then pcall(function() sh.isPumpAction = rec.shooterPump end) end
        end
    end

    local function restoreAll()
        local list = {}
        for tool, rec in pairs(morphed) do
            table.insert(list, { tool = tool, rec = rec })
        end
        for _, e in ipairs(list) do
            if e.tool then restoreOne(e.tool, e.rec) end
            morphed[e.tool] = nil
        end
    end

    --// ================= 暴力解锁开火冷却 =================
    local function unlockShooter(sh)
        if not sh then return end
        for _, k in ipairs({ "shooting", "firing", "isFiring", "canFire", "canShoot", "isReloading" }) do
            if type(sh[k]) == "boolean" then
                pcall(function() sh[k] = false end)
            end
        end
        for _, k in ipairs({ "lastFire", "lastShot", "lastShotTime", "nextFire", "nextShotTime", "fireTimer", "cooldownTimer" }) do
            if type(sh[k]) == "number" then
                pcall(function() sh[k] = 0 end)
            end
        end
    end

    --// ================= 瞬发（按住开火键才连打） =================
    -- tool.shooting 就是玩家开火键的按下状态（MS-Input#7 / _inputPrimary 写它）
    -- 只有它为 true 才连打，松手立刻停。不写这个值。
    local rapidOrigin = setmetatable({}, { __mode = "k" })

    local function rapidPrep(tool)
        if type(tool) ~= "table" then return end
        if not rapidOrigin[tool] then
            rapidOrigin[tool] = { overrideChamber = tool.overrideChamber }
        end
        if W.SkipChamber then
            pcall(function() tool.overrideChamber = true end)
            pcall(function()
                if type(tool.toolState) == "table" then
                    tool.toolState.chambered = true
                end
            end)
        end
    end

    local function rapidRestore(tool)
        if type(tool) ~= "table" then return end
        local o2 = rapidOrigin[tool]
        if not o2 then return end
        pcall(function() tool.overrideChamber = o2.overrideChamber end)
        rapidOrigin[tool] = nil
    end

    local function rapidBurst(tool, shooter, count)
        if type(shooter) ~= "table" then return 0 end
        if type(tool) ~= "table" then return 0 end
        -- 闸门：玩家必须自己按着开火键
        if tool.shooting ~= true then return 0 end

        local fn = shooter._shoot
        if type(fn) ~= "function" then return -1 end

        local maxChamber = tonumber(count) or 1
        if maxChamber < 1 then maxChamber = 1 end
        if maxChamber > 60 then maxChamber = 60 end

        if type(tool.toolState) == "table" and W.SkipChamber then
            tool.toolState.chambered = true
        end

        local fired = 0
        local mag = tool.ammoData and tool.ammoData.magSize

        for i = 1, maxChamber do
            -- 每轮重读，松手立刻停
            if tool.shooting ~= true then break end
            local a = shooter.ammo
            if type(a) == "number" and a <= 0 and not W.InfAmmo then break end

            shooter.lastShot = 0
            if type(shooter.lastFire) == "number" then shooter.lastFire = 0 end
            if type(tool.toolState) == "table" and W.SkipChamber then
                tool.toolState.chambered = true
            end

            local ok = pcall(fn, shooter)
            if not ok then break end
            fired = fired + 1

            if W.InfAmmo and type(mag) == "number" and mag > 0 then
                shooter.ammo = mag
                if type(tool.toolState) == "table" then
                    pcall(function() tool.toolState.ammo = mag end)
                end
            end
        end

        -- 不写 tool.shooting，完全交给玩家按键
        return fired
    end

    --// ================= 每帧维护 =================
    local wasAuto = false

    RunService.Heartbeat:Connect(function()
        if wasAuto and not W.AutoData then
            restoreAll()
            N("全自动", "已还原所有枪械模式", 3)
        end
        wasAuto = W.AutoData

        local tool = getTool()
        if not tool then return end

        if W.AutoData then
            applyAuto(tool)
        end

        local rateOn = (W.RateMult ~= 1) or (W.RateOverride > 0)
        if rateOn then
            applyRate(tool)
            applyRate(tool.ammoData)
        end

        local shooter = getShooter(tool)
        if not shooter then return end

        if rateOn then applyRate(shooter) end
        if W.UnlockFire then unlockShooter(shooter) end

        -- 瞬发：仅在按住开火键时一帧内连打；松手不动作
        if W.Rapid then
            rapidPrep(tool)
            local firedN = rapidBurst(tool, shooter, W.RapidPerFrame)
            W.RapidStat = (type(firedN) == "number") and firedN or 0
        else
            rapidRestore(tool)
        end

        if W.NoRecoil then
            pcall(function()
                if type(shooter.spread) == "number" then shooter.spread = 0 end
                if type(shooter.recoilMod) == "number" then shooter.recoilMod = 0 end
            end)
            if type(tool.aim) == "table" then
                pcall(function() tool.aim.spreadAngle = 0.0001 end)
            end
            if type(tool.recoil) == "table" then
                for k, v in pairs(tool.recoil) do
                    if type(v) == "number" then
                        pcall(function() tool.recoil[k] = 0.0001 end)
                    end
                end
            end
        end

        if not W.InfAmmo then return end

        local mag = tool.ammoData and tool.ammoData.magSize
        if type(mag) == "number" and mag > 0 then
            pcall(function() shooter.ammo = mag end)
        end
        pcall(function() shooter.totalAmmo = -1 end)

        if type(tool.toolState) == "table" then
            pcall(function()
                tool.toolState.ammo = mag or tool.toolState.ammo
                tool.toolState.totalAmmo = -1
            end)
        end
    end)

    --// ================= UI (完全使用 N 函数弹通知) =================
    local AmmoBox = Tabs.qiang:AddLeftGroupbox("弹药")

    AmmoBox:AddToggle("W_InfAmmo", {
        Text = "无限子弹娱乐",
        Default = false,
        Callback = function(v)
            W.InfAmmo = v
            N("无限子弹", v and "已开启" or "已关闭", 3)
        end,
    })

    local AutoBox = Tabs.qiang:AddLeftGroupbox("全自动")

    AutoBox:AddToggle("W_AutoData", {
        Text = "单发改全自动",
        Default = false,
        Callback = function(v)
            W.AutoData = v
            if not v then restoreAll() end
            N("全自动", v and "已开启" or "已关闭", 3)
        end,
    })

    AutoBox:AddDropdown("W_AutoValue", {
        Text = "模式值",
        Values = { "自动推导", "Auto", "Automatic", "FullAuto", "AutoFire" },
        Default = "自动推导",
        Multi = false,
        Callback = function(v)
            W.AutoValue = v
            if W.AutoData then restoreAll() end
        end,
    })

    local RateBox = Tabs.qiang:AddRightGroupbox("射速")

    RateBox:AddSlider("W_RateMult", {
        Text = "射速倍率",
        Min = 1, Max = 30, Default = 1, Rounding = 0,
        Callback = function(v) W.RateMult = math.max(1, v) end,
    })

    RateBox:AddSlider("W_RateOverride", {
        Text = "射速强制(ms)",
        Min = 0, Max = 200, Default = 0, Rounding = 0,
        Callback = function(v)
            W.RateOverride = v > 0 and (v / 1000) or 0
            N("射速强制", v > 0 and (v .. " ms") or "已关闭", 3)
        end,
    })

    RateBox:AddToggle("W_UnlockFire", {
        Text = "自动清理开火残留",
        Default = false,
        Callback = function(v)
            W.UnlockFire = v
            N("解锁冷却", v and "已开启" or "已关闭", 3)
        end,
    })

    RateBox:AddToggle("W_Rapid", {
        Text = "瞬发·按住清空",
        Default = false,
        Tooltip = "按住开火键一帧内把弹匣打空，松手立刻停",
        Callback = function(v)
            W.Rapid = v
            if not v then
                local t = getTool()
                if t then rapidRestore(t) end
                N("瞬发", "已关闭，射速还原", 3)
            else
                N("瞬发", "已开启 · 按住开火键清空（每帧 " .. tostring(W.RapidPerFrame) .. " 发）", 4)
            end
        end,
    })

    RateBox:AddSlider("W_RapidPerFrame", {
        Text = "每帧弹数",
        Min = 1, Max = 10, Default = 10, Rounding = 0,
        Tooltip = "引擎每帧最多放 10 个弹丸命中判定，超过丢弃",
        Callback = function(v)
            W.RapidPerFrame = math.clamp(math.floor(v), 1, 10)
            N("瞬发", "每帧 " .. W.RapidPerFrame .. " 发", 2)
        end,
    })

    RateBox:AddToggle("W_NoRecoil", {
        Text = "无后座",
        Default = false,
        Callback = function(v) W.NoRecoil = v end,
    })
end
-- ======================================================
-- ==================== 屏幕准星（黑曜石UI · Tabs.zx） ====================
do
    local RS  = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local PLR = game:GetService("Players").LocalPlayer

    -- ==================== 配置 ====================
    local CFG = {
        Enabled      = true,
        Style        = "十字",
        Color        = Color3.fromRGB(0, 255, 160),
        Size         = 12,
        Thickness    = 2,
        Gap          = 4,
        Transparency = 0,
        DotSize      = 2,
        FollowMouse  = false,
        Rotate       = false,
        RotateSpeed  = 60,
        Rotation     = 0,
        AutoColor    = true,
        ColorSpeed   = 0.3,
        ColorHue     = 0,
    }

    -- ==================== ScreenGui ====================
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "CustomCrosshairZX"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.DisplayOrder = 9999

    local okGui = pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
    if not okGui or not ScreenGui.Parent then
        ScreenGui.Parent = PLR:WaitForChild("PlayerGui")
    end

    local Container = Instance.new("Frame")
    Container.AnchorPoint = Vector2.new(0.5, 0.5)
    Container.Position    = UDim2.fromScale(0.5, 0.5)
    Container.Size        = UDim2.fromOffset(100, 100)
    Container.BackgroundTransparency = 1
    Container.Parent = ScreenGui

    local Lines = Instance.new("Frame")
    Lines.AnchorPoint = Vector2.new(0.5, 0.5)
    Lines.Position    = UDim2.fromScale(0.5, 0.5)
    Lines.Size        = UDim2.fromOffset(0, 0)
    Lines.BackgroundTransparency = 1
    Lines.Parent = Container

    local Elements = {}

    local function ClearAll()
        for i = #Elements, 1, -1 do
            local el = Elements[i]
            if el and el.Parent then el:Destroy() end
            Elements[i] = nil
        end
    end

    local function AddLine(w, h, ox, oy)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position    = UDim2.new(0.5, ox, 0.5, oy)
        f.Size        = UDim2.fromOffset(w, h)
        f.BackgroundColor3 = CFG.Color
        f.BackgroundTransparency = CFG.Transparency
        f.BorderSizePixel = 0
        f.Parent = Lines
        table.insert(Elements, f)
        return f
    end

    local function AddDot(sz)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position    = UDim2.fromScale(0.5, 0.5)
        f.Size        = UDim2.fromOffset(sz, sz)
        f.BackgroundColor3 = CFG.Color
        f.BackgroundTransparency = CFG.Transparency
        f.BorderSizePixel = 0
        f.Parent = Lines
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = f
        table.insert(Elements, f)
        return f
    end

    local function AddCircle(sz, thick)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position    = UDim2.fromScale(0.5, 0.5)
        f.Size        = UDim2.fromOffset(sz, sz)
        f.BackgroundTransparency = 1
        f.Parent = Lines
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = f
        local s = Instance.new("UIStroke")
        s.Color = CFG.Color
        s.Thickness = thick
        s.Transparency = CFG.Transparency
        s.Parent = f
        table.insert(Elements, f)
        return f
    end

    local function ApplyColor()
        for _, el in ipairs(Elements) do
            if el and el:IsA("Frame") then
                local stroke = el:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Color = CFG.Color
                    stroke.Transparency = CFG.Transparency
                else
                    el.BackgroundColor3 = CFG.Color
                    el.BackgroundTransparency = CFG.Transparency
                end
            end
        end
    end

    local function Draw()
        ClearAll()
        if not CFG.Enabled then return end

        local S, T, G = CFG.Size, CFG.Thickness, CFG.Gap
        local st = CFG.Style

        if st == "十字" then
            AddLine(T, S, 0, -(G + S/2))
            AddLine(T, S, 0, (G + S/2))
            AddLine(S, T, -(G + S/2), 0)
            AddLine(S, T, (G + S/2), 0)

        elseif st == "点" then
            AddDot(CFG.DotSize * 2)

        elseif st == "圆" then
            AddCircle(S * 2, T)

        elseif st == "十字+点" then
            AddLine(T, S, 0, -(G + S/2))
            AddLine(T, S, 0, (G + S/2))
            AddLine(S, T, -(G + S/2), 0)
            AddLine(S, T, (G + S/2), 0)
            AddDot(CFG.DotSize * 2)

        elseif st == "圆+点" then
            AddCircle(S * 2, T)
            AddDot(CFG.DotSize * 2)

        elseif st == "X形" then
            local list = { {G + S/2, 0}, {-(G + S/2), 0}, {0, G + S/2}, {0, -(G + S/2)} }
            for _, off in ipairs(list) do
                local l = AddLine(T, S, off[1], off[2])
                l.Rotation = 45
            end

        elseif st == "括号" then
            local B = S
            AddLine(B, T, 0, -(G + B))
            AddLine(T, T*3, -(B/2), -(G + B) + T*1.5)
            AddLine(T, T*3, (B/2),  -(G + B) + T*1.5)
            AddLine(B, T, 0, (G + B))
            AddLine(T, T*3, -(B/2), (G + B) - T*1.5)
            AddLine(T, T*3, (B/2),  (G + B) - T*1.5)
            AddLine(T, B, -(G + B), 0)
            AddLine(T*3, T, -(G + B) + T*1.5, -(B/2))
            AddLine(T*3, T, -(G + B) + T*1.5, (B/2))
            AddLine(T, B, (G + B), 0)
            AddLine(T*3, T, (G + B) - T*1.5, -(B/2))
            AddLine(T*3, T, (G + B) - T*1.5, (B/2))
        end

        ApplyColor()
    end

    -- ==================== 主循环 ====================
    RS.RenderStepped:Connect(function(dt)
        if CFG.FollowMouse then
            local m = UIS:GetMouseLocation()
            Container.Position = UDim2.fromOffset(m.X, m.Y)
        else
            Container.Position = UDim2.fromScale(0.5, 0.5)
        end

        if CFG.Rotate then
            CFG.Rotation = (CFG.Rotation + CFG.RotateSpeed * dt) % 360
            Container.Rotation = CFG.Rotation
        end

        if CFG.AutoColor then
            CFG.ColorHue = (CFG.ColorHue + CFG.ColorSpeed * dt) % 1
            CFG.Color = Color3.fromHSV(CFG.ColorHue, 1, 1)
            ApplyColor()
        end
    end)

    -- ==================== 黑曜石 UI 控件 ====================
    local zxLeft  = Tabs.zx:AddLeftGroupbox("准星控制")
    local zxRight = Tabs.zx:AddRightGroupbox("外观调节")

    zxLeft:AddToggle("CR_Enable", {
        Text      = "启用准星",
        Default   = true,
        Tooltip   = "关闭后隐藏准星",
        Callback  = function(v)
            CFG.Enabled = v
            Container.Visible = v
            Draw()
        end,
    })

    zxLeft:AddDropdown("CR_Style", {
        Text      = "准星样式",
        Values    = { "十字", "点", "圆", "十字+点", "圆+点", "X形", "括号" },
        Default   = "十字",
        Multi     = false,
        Callback  = function(v)
            CFG.Style = v
            Draw()
        end,
    })

    zxLeft:AddToggle("CR_FollowMouse", {
        Text      = "跟随鼠标",
        Default   = false,
        Tooltip   = "关 = 固定在屏幕中心",
        Callback  = function(v) CFG.FollowMouse = v end,
    })

    zxLeft:AddDivider()

    zxLeft:AddToggle("CR_Rotate", {
        Text      = "启用旋转",
        Default   = false,
        Tooltip   = "准星自动旋转",
        Callback  = function(v)
            CFG.Rotate = v
            if not v then
                CFG.Rotation = 0
                Container.Rotation = 0
            end
        end,
    })

    zxLeft:AddSlider("CR_RotateSpeed", {
        Text      = "旋转速度",
        Default   = 60,
        Min       = 5,
        Max       = 360,
        Rounding  = 0,
        Suffix    = " °/s",
        Callback  = function(v) CFG.RotateSpeed = v end,
    })

    zxLeft:AddDivider()

    zxLeft:AddToggle("CR_AutoColor", {
        Text      = "启用自动变色",
        Default   = true,
        Tooltip   = "色相循环流动（彩虹效果）",
        Callback  = function(v) CFG.AutoColor = v end,
    })

    zxLeft:AddSlider("CR_ColorSpeed", {
        Text      = "变色速度",
        Default   = 0.3,
        Min       = 0.05,
        Max       = 2,
        Rounding  = 2,
        Callback  = function(v) CFG.ColorSpeed = v end,
    })

    zxRight:AddSlider("CR_Size", {
        Text      = "准星大小",
        Default   = 12,
        Min       = 2,
        Max       = 40,
        Rounding  = 0,
        Callback  = function(v) CFG.Size = v; Draw() end,
    })

    zxRight:AddSlider("CR_Thickness", {
        Text      = "线条厚度",
        Default   = 2,
        Min       = 1,
        Max       = 8,
        Rounding  = 0,
        Callback  = function(v) CFG.Thickness = v; Draw() end,
    })

    zxRight:AddSlider("CR_Gap", {
        Text      = "中心间隙",
        Default   = 4,
        Min       = 0,
        Max       = 30,
        Rounding  = 0,
        Callback  = function(v) CFG.Gap = v; Draw() end,
    })

    zxRight:AddSlider("CR_DotSize", {
        Text      = "中心点大小",
        Default   = 2,
        Min       = 1,
        Max       = 10,
        Rounding  = 0,
        Callback  = function(v) CFG.DotSize = v; Draw() end,
    })

    zxRight:AddSlider("CR_Transparency", {
        Text      = "透明度",
        Default   = 0,
        Min       = 0,
        Max       = 1,
        Rounding  = 2,
        Callback  = function(v) CFG.Transparency = v; ApplyColor() end,
    })

    Draw()
end

-- ============================================================
-- 音乐播放器（Obsidian UI · 多曲目版 · 带日志）
-- ============================================================
do
    local SoundService = game:GetService("SoundService")

    local TRACKS = {
        ["挂哥进行曲"] = { url = "https://raw.githubusercontent.com/ggsq1741-debug/cQ/refs/heads/main/beibeibei.ogg", file = "挂哥进行曲.ogg" },
        ["10年老兵进行曲"]      = { url = "https://raw.githubusercontent.com/ggsq1741-debug/cQ/refs/heads/main/nklw.ogg",      file = "10年老兵进行曲.ogg"      },
        ["美国人"]     = { url = "https://raw.githubusercontent.com/ggsq1741-debug/BAL/refs/heads/main/%E7%BE%8E%E5%9B%BD%E4%BA%BA.ogg", file = "track_4.ogg" },
        ["游京"]       = { url = "https://raw.githubusercontent.com/ggsq1741-debug/cQ/refs/heads/main/youjin.ogg", file = "track_5.ogg" },
        ["不知名"]       = { url = "https://raw.githubusercontent.com/ggsq1741-debug/cQ/refs/heads/main/bzm.ogg", file = "track_6.ogg" },
    }
    
    local DEFAULT_TRACK = "游京"

    local trackNames = {}
    for name in pairs(TRACKS) do table.insert(trackNames, name) end
    table.sort(trackNames)

    local MusicVolume  = 0.5
    local MusicLoop    = true
    local currentSound = nil

    -- 下载
    local function download(url)
        if request then
            local ok, res = pcall(request, { Url = url, Method = "GET" })
            if ok and res and res.Body and #res.Body > 10000 then return res.Body end
        end
        if syn and syn.request then
            local ok, res = pcall(syn.request, { Url = url, Method = "GET" })
            if ok and res and res.Body and #res.Body > 10000 then return res.Body end
        end
        local ok, c = pcall(function() return game:HttpGet(url) end)
        if ok and c and #c > 10000 then return c end
        return nil
    end

    -- 加载并播放某首
    local function loadTrack(trackName, autoPlay)
        local track = TRACKS[trackName]
        if not track then return end

        if currentSound then
            pcall(function() currentSound:Stop() end)
            pcall(function() currentSound:Destroy() end)
            currentSound = nil
        end

        print("[Music] 开始加载: " .. trackName)

        task.spawn(function()
            local content = download(track.url)
            if not content then
                warn("[Music] 下载失败: " .. trackName .. "（链接可能 404 或被墙）")
                return
            end
            if string.sub(content, 1, 4) ~= "OggS" then
                warn("[Music] 不是有效 ogg: " .. trackName)
                return
            end

            if writefile then writefile(track.file, content) end

            local okAsset, assetId = pcall(function()
                return (getcustomasset or getsynasset)(track.file)
            end)
            if not okAsset or not assetId then
                warn("[Music]  getcustomasset 失败: " .. trackName)
                return
            end

            local snd = Instance.new("Sound")
            snd.Name = "ObsidianMusicPlayer"
            snd.Volume = MusicVolume
            snd.Looped = MusicLoop
            snd.SoundId = assetId
            snd.Parent = SoundService
            currentSound = snd

            local t0 = os.clock()
            while snd.TimeLength <= 0 and os.clock() - t0 < 5 do
                task.wait(0.05)
            end
            print("[Music]加载完成: " .. trackName .. " | 时长 " .. math.floor(snd.TimeLength) .. "s")

            if autoPlay then snd:Play() end
        end)
    end

    loadTrack(DEFAULT_TRACK, true)

    local musicLeft = Tabs.yy:AddLeftGroupbox("播放控制")

    musicLeft:AddDropdown("Music_Track", {
        Text    = "选择曲目",
        Values  = trackNames,
        Default = DEFAULT_TRACK,
        Multi   = false,
        Callback = function(name)
            loadTrack(name, true)
        end,
    })

    musicLeft:AddToggle("Music_Play", {
        Text = " 播放 / 暂停",
        Default = true,
        Callback = function(v)
            if not currentSound then return end
            if v then currentSound:Play() else currentSound:Pause() end
        end,
    })

    musicLeft:AddSlider("Music_Volume", {
        Text = "音量",
        Default = 5, Min = 0, Max = 10, Rounding = 1,
        Callback = function(v)
            MusicVolume = v / 10
            if currentSound then currentSound.Volume = MusicVolume end
        end,
    })

    musicLeft:AddToggle("Music_Loop", {
        Text = "循环播放",
        Default = true,
        Callback = function(v)
            MusicLoop = v
            if currentSound then currentSound.Looped = v end
        end,
    })

    musicLeft:AddButton({
        Text = "⏮ 重新播放",
        Func = function()
            if currentSound then
                currentSound.TimePosition = 0
                currentSound:Play()
            end
        end,
    })

    musicLeft:AddButton({
        Text = "停止",
        Func = function()
            if currentSound then currentSound:Stop() end
        end,
    })

    local musicRight = Tabs.yy:AddRightGroupbox("说明")
    musicRight:AddLabel("脚本执行后自动播放")
    musicRight:AddLabel("顶部可切换曲目")
    musicRight:AddLabel("我也不知道")
end
--═══════════════════════════════════════════
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

-- ═══════════════════════════════════════════════════
-- 参数配置
-- ═══════════════════════════════════════════════════
local CONFIG = {
    SwingRange         = 8,
    SwingFreq          = 20,
    SwingSpeed         = 0.03,
    TeleportPerTick    = 8,
    AngularForce       = 200000,
    VelocityMultiplier = 3.0,
    TargetForce        = 2000,
    TargetAngular      = 500000,
    TeleportDuration   = 4,
    CameraOffset       = Vector3.new(0, 3, 15),
}

-- ═══════════════════════════════════════════════════
-- 工具函数
-- ═══════════════════════════════════════════════════
local function SafeGetCharacter(player)
    if not player or not player.Parent then return nil end
    local char = player.Character
    if not char or not char.Parent then return nil end
    return char
end

local function SafeGetHRP(char)
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
end

local function SafeGetHum(char)
    if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end

-- ═══════════════════════════════════════════════════
-- 相机锁定
-- ═══════════════════════════════════════════════════
local cameraLock = { Subject = nil, Conn = nil }

local function LockCamera(subject)
    cameraLock.Subject = subject
    Camera.CameraType = Enum.CameraType.Scriptable
    Camera.CameraSubject = subject

    if cameraLock.Conn then cameraLock.Conn:Disconnect() end

    cameraLock.Conn = RunService.RenderStepped:Connect(function()
        local subj = cameraLock.Subject
        if not subj or not subj.Parent then return end
        local targetPos = subj.Position
        local camPos = targetPos + CONFIG.CameraOffset
        Camera.CFrame = CFrame.new(camPos, targetPos)
        Camera.Focus = CFrame.new(targetPos)
    end)
end

local function UnlockCamera()
    if cameraLock.Conn then
        cameraLock.Conn:Disconnect()
        cameraLock.Conn = nil
    end
    cameraLock.Subject = nil

    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            Camera.CameraSubject = hum
            Camera.CameraType = Enum.CameraType.Custom
        end
    end
end

-- ═══════════════════════════════════════════════════
-- 自甩飞
-- ═══════════════════════════════════════════════════
local selfFlingConn = nil
local selfFlingStepConn = nil

local function EnableSelfFling()
    if selfFlingConn then return end

    selfFlingConn = RunService.Heartbeat:Connect(function()
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = SafeGetHRP(char)
        local hum = SafeGetHum(char)
        if not hrp or not hum then return end

        pcall(function()
            hum.PlatformStand = false
            hum.Sit = false
            hum.AutoRotate = true

            local state = hum:GetState()
            if state == Enum.HumanoidStateType.Physics
                or state == Enum.HumanoidStateType.FallingDown
                or state == Enum.HumanoidStateType.Ragdoll then
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end

            hum:ChangeState(Enum.HumanoidStateType.Running)

            local vel = hrp.AssemblyLinearVelocity
            local safeY = math.clamp(vel.Y, -40, 40)

            hrp.AssemblyAngularVelocity = Vector3.new(
                CONFIG.AngularForce, CONFIG.AngularForce, CONFIG.AngularForce)
            hrp.AssemblyLinearVelocity = Vector3.new(
                vel.X * CONFIG.VelocityMultiplier, safeY, vel.Z * CONFIG.VelocityMultiplier)

            RunService.RenderStepped:Wait()

            if hrp and hrp.Parent then
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
        end)
    end)

    selfFlingStepConn = RunService.Stepped:Connect(function()
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                for _, part in pairs(p.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        pcall(function() part.CanCollide = false end)
                    end
                end
            end
        end
    end)
end

local function DisableSelfFling()
    if selfFlingConn then selfFlingConn:Disconnect() selfFlingConn = nil end
    if selfFlingStepConn then selfFlingStepConn:Disconnect() selfFlingStepConn = nil end
end

-- ═══════════════════════════════════════════════════
-- 给目标施力
-- ═══════════════════════════════════════════════════
local function ForceTarget(targetPlayer)
    if not targetPlayer then return end
    local char = SafeGetCharacter(targetPlayer)
    if not char then return end
    local hrp = SafeGetHRP(char)
    if not hrp then return end

    pcall(function() hrp:SetNetworkOwner(LocalPlayer) end)

    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.new(
            CONFIG.TargetForce, CONFIG.TargetForce, CONFIG.TargetForce)
        hrp.AssemblyAngularVelocity = Vector3.new(
            CONFIG.TargetAngular, CONFIG.TargetAngular, CONFIG.TargetAngular)
    end)

    local hum = SafeGetHum(char)
    if hum then
        pcall(function()
            hum.PlatformStand = true
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end)
    end
end

-- ═══════════════════════════════════════════════════
-- 传送甩飞
-- ═══════════════════════════════════════════════════
local isTeleportFlying = false

local function TeleportFly(targetPlayer, duration)
    if isTeleportFlying then
        Library:Notify("正在执行中，请稍候", 2)
        return false
    end

    duration = duration or CONFIG.TeleportDuration

    if not targetPlayer then
        Library:Notify("目标为空", 2)
        return false
    end

    local targetChar = SafeGetCharacter(targetPlayer)
    if not targetChar then
        Library:Notify("目标不在游戏中", 2)
        return false
    end

    local myChar = SafeGetCharacter(LocalPlayer)
    local myHrp = SafeGetHRP(myChar)
    if not myHrp then
        Library:Notify("自己没有角色", 2)
        return false
    end

    isTeleportFlying = true
    Library:Notify("开始甩飞: " .. targetPlayer.Name, 2)

    local originalPosition = myHrp.Position

    LockCamera(myHrp)
    EnableSelfFling()

    local startTime = tick()
    local direction = 1
    local lastSwitch = tick()
    local detected = false

    while tick() - startTime < duration do
        local targetChar2 = SafeGetCharacter(targetPlayer)
        if not targetChar2 then break end

        local targetHrp = SafeGetHRP(targetChar2)
        if targetHrp then
            if tick() - lastSwitch > CONFIG.SwingSpeed then
                direction = direction * -1
                lastSwitch = tick()
            end

            local currentMyChar = SafeGetCharacter(LocalPlayer)
            local currentMyHrp = SafeGetHRP(currentMyChar)
            if currentMyHrp then
                for i = 1, CONFIG.TeleportPerTick do
                    local offset = direction * CONFIG.SwingRange * (i / CONFIG.TeleportPerTick)
                    local targetPos = targetHrp.Position
                        + targetHrp.CFrame.LookVector * offset
                    pcall(function()
                        currentMyHrp.CFrame = CFrame.new(targetPos)
                    end)
                end

                ForceTarget(targetPlayer)
            end

            if not detected then
                local speed = targetHrp.AssemblyLinearVelocity.Magnitude
                if speed > 30 then
                    detected = true
                    Library:Notify(" 甩飞成功: " .. targetPlayer.Name, 3)
                end
            end
        end

        task.wait(0.02)
    end

    local finalMyChar = SafeGetCharacter(LocalPlayer)
    local finalHrp = SafeGetHRP(finalMyChar)
    if finalHrp then
        pcall(function()
            finalHrp.CFrame = CFrame.new(originalPosition)
            finalHrp.AssemblyAngularVelocity = Vector3.zero
            finalHrp.AssemblyLinearVelocity = Vector3.zero
        end)
    end

    DisableSelfFling()
    UnlockCamera()

    isTeleportFlying = false
    Library:Notify(detected and "甩飞完成" or "甩飞失败", 3)
    return detected
end

-- ═══════════════════════════════════════════════════
-- 循环甩飞
-- ═══════════════════════════════════════════════════
local LoopFly = {
    Running = false,
    Target = nil,
    OriginalPosition = nil,
    LoopConn = nil,
    LeaveConn = nil,
}

local function LoopFly_Start(targetPlayer)
    if LoopFly.Running then
        LoopFly_Stop()
        task.wait(0.2)
    end

    if not targetPlayer then
        Library:Notify("目标为空", 2)
        return false
    end

    local targetChar = SafeGetCharacter(targetPlayer)
    if not targetChar then
        Library:Notify("目标不在游戏中", 2)
        return false
    end

    local myChar = SafeGetCharacter(LocalPlayer)
    local myHrp = SafeGetHRP(myChar)
    if not myHrp then
        Library:Notify("自己没有角色", 2)
        return false
    end

    LoopFly.Running = true
    LoopFly.Target = targetPlayer
    LoopFly.OriginalPosition = myHrp.Position

    Library:Notify("开始循环甩飞: " .. targetPlayer.Name, 2)

    LockCamera(myHrp)
    EnableSelfFling()

    LoopFly.LoopConn = RunService.Heartbeat:Connect(function()
        if not LoopFly.Running then return end

        local currentTargetChar = SafeGetCharacter(LoopFly.Target)
        if not currentTargetChar then
            LoopFly_Stop()
            return
        end

        local currentTargetHrp = SafeGetHRP(currentTargetChar)
        if not currentTargetHrp then return end

        local dir = math.sin(tick() * CONFIG.SwingFreq)
        local offset = dir * CONFIG.SwingRange

        local currentMyChar = SafeGetCharacter(LocalPlayer)
        local currentMyHrp = SafeGetHRP(currentMyChar)
        if currentMyHrp then
            for i = 1, CONFIG.TeleportPerTick do
                local subOffset = offset * (i / CONFIG.TeleportPerTick)
                local targetPos = currentTargetHrp.Position
                    + currentTargetHrp.CFrame.LookVector * subOffset
                pcall(function()
                    currentMyHrp.CFrame = CFrame.new(targetPos)
                end)
            end
            ForceTarget(LoopFly.Target)
        end
    end)

    LoopFly.LeaveConn = Players.PlayerRemoving:Connect(function(p)
        if p == LoopFly.Target and LoopFly.Running then
            LoopFly_Stop()
        end
    end)

    return true
end

function LoopFly_Stop()
    if not LoopFly.Running then return end
    LoopFly.Running = false

    if LoopFly.LoopConn then
        LoopFly.LoopConn:Disconnect()
        LoopFly.LoopConn = nil
    end
    if LoopFly.LeaveConn then
        LoopFly.LeaveConn:Disconnect()
        LoopFly.LeaveConn = nil
    end

    local myChar = SafeGetCharacter(LocalPlayer)
    local myHrp = SafeGetHRP(myChar)
    if myHrp and LoopFly.OriginalPosition then
        pcall(function()
            myHrp.CFrame = CFrame.new(LoopFly.OriginalPosition)
            myHrp.AssemblyAngularVelocity = Vector3.zero
            myHrp.AssemblyLinearVelocity = Vector3.zero
        end)
    end

    DisableSelfFling()
    UnlockCamera()

    LoopFly.Target = nil
    LoopFly.OriginalPosition = nil
    Library:Notify("已停止循环甩飞", 2)
end

-- ═══════════════════════════════════════════════════
-- 选中玩家状态
-- ═══════════════════════════════════════════════════
local selectedPlayer = nil

-- ═══════════════════════════════════════════════════
-- ⭐ Obsidian UI 部分 —— 在你的 sf 标签里添加功能
-- ═══════════════════════════════════════════════════

-- 左侧：主要功能
local sfLeft = Tabs.sf:AddLeftGroupbox("甩飞功能")

-- ── 玩家选择 ──
sfLeft:AddDropdown("Sf_PlayerSelect", {
    Text = "选择目标玩家",
    Values = (function()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                table.insert(list, p.Name)
            end
        end
        return list
    end)(),
    Default = nil,
    Callback = function(value)
        if value then
            selectedPlayer = Players:FindFirstChild(value)
            if selectedPlayer then
                Library:Notify("已选择: " .. selectedPlayer.Name, 2)
                if LoopFly.Running then
                    LoopFly_Stop()
                    task.wait(0.2)
                    LoopFly_Start(selectedPlayer)
                end
            end
        end
    end,
})

-- ── 刷新玩家列表 ──
sfLeft:AddButton({
    Text = "刷新玩家列表",
    Func = function()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                table.insert(list, p.Name)
            end
        end
        local dropdown = Options.Sf_PlayerSelect
        if dropdown and dropdown.SetValues then
            dropdown:SetValues(list)
        end
        Library:Notify("已刷新，共 " .. #list .. " 个玩家", 2)
    end,
})

sfLeft:AddDivider()

-- ── 传送甩飞 ──
sfLeft:AddButton({
    Text = " 传送甩飞（一次）",
    Func = function()
        if not selectedPlayer then
            Library:Notify(" 请先选择玩家", 2)
            return
        end
        if isTeleportFlying then
            Library:Notify(" 正在执行中", 2)
            return
        end
        task.spawn(function()
            TeleportFly(selectedPlayer)
        end)
    end,
})

-- ── 循环甩飞开关 ──
sfLeft:AddToggle("Sf_LoopFly", {
    Text = " 循环甩飞",
    Default = false,
    Callback = function(state)
        if state then
            if not selectedPlayer then
                Library:Notify("请先选择玩家", 2)
                Toggles.Sf_LoopFly:SetValue(false)
                return
            end
            LoopFly_Start(selectedPlayer)
        else
            LoopFly_Stop()
        end
    end,
})

-- 右侧：参数调节
local sfRight = Tabs.sf:AddRightGroupbox("参数设置")

sfRight:AddSlider("Sf_SwingRange", {
    Text = "摆动幅度",
    Min = 1, Max = 20, Default = 8, Rounding = 0,
    Suffix = " 米",
    Callback = function(v) CONFIG.SwingRange = v end,
})

sfRight:AddSlider("Sf_SwingFreq", {
    Text = "摆动频率",
    Min = 1, Max = 50, Default = 20, Rounding = 0,
    Suffix = " Hz",
    Callback = function(v) CONFIG.SwingFreq = v end,
})

sfRight:AddSlider("Sf_TeleportPerTick", {
    Text = "每次传送次数",
    Min = 1, Max = 20, Default = 8, Rounding = 0,
    Callback = function(v) CONFIG.TeleportPerTick = v end,
})

sfRight:AddSlider("Sf_AngularForce", {
    Text = "自甩角速度",
    Min = 10000, Max = 500000, Default = 200000, Rounding = 0,
    Callback = function(v) CONFIG.AngularForce = v end,
})

sfRight:AddSlider("Sf_VelocityMultiplier", {
    Text = "速度倍率",
    Min = 1, Max = 10, Default = 3, Rounding = 1,
    Suffix = " x",
    Callback = function(v) CONFIG.VelocityMultiplier = v end,
})

sfRight:AddSlider("Sf_TargetForce", {
    Text = "目标施力",
    Min = 100, Max = 10000, Default = 2000, Rounding = 0,
    Callback = function(v) CONFIG.TargetForce = v end,
})

sfRight:AddSlider("Sf_TargetAngular", {
    Text = "目标角速度",
    Min = 10000, Max = 2000000, Default = 500000, Rounding = 0,
    Callback = function(v) CONFIG.TargetAngular = v end,
})

sfRight:AddSlider("Sf_Duration", {
    Text = "传送甩飞时长",
    Min = 1, Max = 10, Default = 4, Rounding = 0,
    Suffix = " 秒",
    Callback = function(v) CONFIG.TeleportDuration = v end,
})

sfRight:AddInput("Sf_CameraOffsetY", {
    Text = "相机Y偏移",
    Default = "3",
    Placeholder = "3",
    Numeric = true,
    Callback = function(v)
        local n = tonumber(v)
        if n then CONFIG.CameraOffset = Vector3.new(0, n, CONFIG.CameraOffset.Z) end
    end,
})

sfRight:AddInput("Sf_CameraOffsetZ", {
    Text = "相机Z偏移",
    Default = "15",
    Placeholder = "15",
    Numeric = true,
    Callback = function(v)
        local n = tonumber(v)
        if n then CONFIG.CameraOffset = Vector3.new(0, CONFIG.CameraOffset.Y, n) end
    end,
})

sfRight:AddDivider()

-- 快速预设
sfRight:AddButton({
    Text = "安全模式",
    Func = function()
        CONFIG.SwingRange = 4
        CONFIG.SwingFreq = 10
        CONFIG.TeleportPerTick = 4
        CONFIG.AngularForce = 80000
        CONFIG.VelocityMultiplier = 1.5
        CONFIG.TargetForce = 1000
        CONFIG.TargetAngular = 200000
        Library:Notify("已应用保守模式", 2)
    end,
})

sfRight:AddButton({
    Text = "暴力模式",
    Func = function()
        CONFIG.SwingRange = 15
        CONFIG.SwingFreq = 30
        CONFIG.TeleportPerTick = 15
        CONFIG.AngularForce = 500000
        CONFIG.VelocityMultiplier = 5.0
        CONFIG.TargetForce = 5000
        CONFIG.TargetAngular = 1000000
        Library:Notify("已应用暴力模式", 2)
    end,
})
-- 玩家进出自动刷新
Players.PlayerAdded:Connect(function()
    task.wait(0.2)
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            table.insert(list, p.Name)
        end
    end
    local dropdown = Options.Sf_PlayerSelect
    if dropdown and dropdown.SetValues then
        pcall(function() dropdown:SetValues(list) end)
    end
end)

Players.PlayerRemoving:Connect(function(p)
    task.wait(0.2)
    local list = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LocalPlayer then
            table.insert(list, pl.Name)
        end
    end
    local dropdown = Options.Sf_PlayerSelect
    if dropdown and dropdown.SetValues then
        pcall(function() dropdown:SetValues(list) end)
    end

    if p == selectedPlayer then
        selectedPlayer = nil
    end
    if LoopFly.Target == p and LoopFly.Running then
        LoopFly_Stop()
    end
end)

-- 角色重生清理
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if LoopFly.Running then
        LoopFly_Stop()
    end
    UnlockCamera()
end)

-- ==================== 亚洲车王：视角稳定（防晃动） ====================
local CamStab = {
    Enabled = false,
    Mode = "稳定跟随",
    Smoothness = 0.3,
    LastCFrame = nil,
    Connection = nil,
    SubjectConn = nil,
}

local function getCam()
    return workspace.CurrentCamera
end

local function restoreCamera()
    local cam = getCam()
    if not cam then return end
    if CamStab.SubjectConn then
        CamStab.SubjectConn:Disconnect()
        CamStab.SubjectConn = nil
    end
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            cam.CameraSubject = hum
        end
    end
    cam.CameraType = Enum.CameraType.Custom
end

local function startStabilize()
    local cam = getCam()
    if not cam then return end

    if CamStab.Connection then CamStab.Connection:Disconnect() CamStab.Connection = nil end
    if CamStab.SubjectConn then CamStab.SubjectConn:Disconnect() CamStab.SubjectConn = nil end

    -- 模式 1：稳定跟随
    if CamStab.Mode == "稳定跟随" then
        local function setSubject()
            local char = LocalPlayer.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then cam.CameraSubject = hrp end
            end
        end
        setSubject()
        CamStab.SubjectConn = RunService.Heartbeat:Connect(function()
            if not CamStab.Enabled then return end
            local char = LocalPlayer.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp and cam.CameraSubject ~= hrp then
                    cam.CameraSubject = hrp
                end
            end
        end)
    end

    -- 模式 2：固定朝向
    if CamStab.Mode == "固定朝向" then
        cam.CameraType = Enum.CameraType.Scriptable
        local lockedRot = cam.CFrame - cam.CFrame.Position

        CamStab.Connection = RunService.RenderStepped:Connect(function()
            if not CamStab.Enabled then return end
            local c = getCam()
            if not c then return end
            local char = LocalPlayer.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local pos = hrp.Position + Vector3.new(0, 2, 0)
                    c.CFrame = CFrame.new(pos) * lockedRot
                end
            end
        end)
    end

    -- 模式 3：抗抖动
    if CamStab.Mode == "抗抖动" then
        cam.CameraType = Enum.CameraType.Custom
        CamStab.LastCFrame = nil

        CamStab.Connection = RunService.RenderStepped:Connect(function()
            if not CamStab.Enabled then return end
            local c = getCam()
            if not c then return end

            local currentCF = c.CFrame
            if not CamStab.LastCFrame then
                CamStab.LastCFrame = currentCF
            else
                local smooth = math.clamp(CamStab.Smoothness, 0, 0.95)
                local newCF = CamStab.LastCFrame:Lerp(currentCF, 1 - smooth)
                c.CFrame = CFrame.new(newCF.Position) * (currentCF - currentCF.Position)
                CamStab.LastCFrame = c.CFrame
            end
        end)
    end
end

local function stopStabilize()
    if CamStab.Connection then CamStab.Connection:Disconnect() CamStab.Connection = nil end
    if CamStab.SubjectConn then CamStab.SubjectConn:Disconnect() CamStab.SubjectConn = nil end
    restoreCamera()
    CamStab.LastCFrame = nil
end

-- 角色重生后自动重挂
LocalPlayer.CharacterAdded:Connect(function()
    if CamStab.Enabled then
        task.wait(1)
        stopStabilize()
        CamStab.Enabled = true
        startStabilize()
    end
end)

-- ==================== UI 控件（Tabs.fc） ====================
local fcCamLeft  = Tabs.fc:AddLeftGroupbox("视角稳定")
local fcCamRight = Tabs.fc:AddRightGroupbox("视角参数")
-- ==================== 亚洲车王：飞车加载器 ====================
local fcFlyLeft = Tabs.fc:AddLeftGroupbox("飞车脚本")

fcFlyLeft:AddButton({
    Text = "启动飞车脚本",
    Func = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ggsq1741-debug/cQ/refs/heads/main/GUI.lua"))()
        Library:Notify({
            Title = "飞车脚本",
            Text = "已加载，请查看新出现的浮按钮",
            Duration = 3,
        })
    end,
})

-- ==================== 车辆加速（移植） ====================
local fcVehLeft  = Tabs.fc:AddLeftGroupbox("车辆加速")
local fcVehRight = Tabs.fc:AddRightGroupbox("加速参数")
do
    local VEH = { on = true, mul = 1.6, resp = 4, cap = 170, strict = true }
    ;(getgenv and getgenv() or _G).VehBoost = VEH

    local function findMySeat()
        local ch = LocalPlayer.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local seat = hum and hum.SeatPart
        if not seat or not seat:IsA("VehicleSeat") then return nil end
        if not VEH.strict then return seat end
        local cur = seat.Parent
        while cur do
            if cur:IsA("Model") and cur:GetAttribute("ownerId") == LocalPlayer.UserId then return seat end
            cur = cur.Parent
        end
        return nil
    end

    local function setForwardSpeed(target)
        local seat = findMySeat()
        if not seat then return false end
        local look = seat.CFrame.LookVector
        local v = seat.AssemblyLinearVelocity
        local cur = look:Dot(v)
        seat.AssemblyLinearVelocity = v + look * (target - cur)
        return true
    end

    RunService.Heartbeat:Connect(function(dt)
        if not VEH.on then return end
        local seat = findMySeat()
        if not seat then return end
        local look = seat.CFrame.LookVector
        local v = seat.AssemblyLinearVelocity
        local cur = look:Dot(v)
        local want
        if VEH.mul <= 1 then
            want = cur
        else
            if cur <= 1 then return end
            want = math.min(cur * VEH.mul, VEH.cap)
        end
        local delta = (want - cur) * math.min(1, dt * VEH.resp)
        if math.abs(delta) > 0.05 then
            seat.AssemblyLinearVelocity = v + look * delta
        end
    end)

    fcVehLeft:AddToggle("VehBoost_On", {
        Text = "开启车辆加速",
        Default = true,
        Tooltip = "只推自己名下的车（ownerId）",
        Callback = function(v) VEH.on = v end,
    })
    fcVehLeft:AddButton("VehBoost_Reset", {
        Text = "恢复默认（车速降到 30）",
        Func = function()
            VEH.mul, VEH.resp, VEH.cap = 1.6, 4, 170
            local seat = findMySeat()
            if seat then
                local look = seat.CFrame.LookVector
                local v = seat.AssemblyLinearVelocity
                local cur = look:Dot(v)
                seat.AssemblyLinearVelocity = v + look * (math.min(cur, 30) - cur)
            end
        end,
    })
    fcVehLeft:AddButton("VehBoost_Stop", {
        Text = "停车（车速归零）",
        Func = function() setForwardSpeed(0) end,
    })

    fcVehRight:AddSlider("VehBoost_Mul", {
        Text = "速度倍率",
        Default = 1.6, Min = 1, Max = 3, Rounding = 1,
        Callback = function(v) VEH.mul = math.clamp(tonumber(v) or 1.6, 1, 3) end,
    })
    fcVehRight:AddSlider("VehBoost_Resp", {
        Text = "加速响应",
        Default = 4, Min = 1, Max = 10, Rounding = 0,
        Callback = function(v) VEH.resp = math.clamp(tonumber(v) or 4, 1, 10) end,
    })
    fcVehRight:AddSlider("VehBoost_Cap", {
        Text = "速度上限",
        Default = 170, Min = 60, Max = 400, Rounding = 0,
        Callback = function(v) VEH.cap = math.clamp(tonumber(v) or 170, 60, 400) end,
    })
    fcVehRight:AddToggle("VehBoost_Strict", {
        Text = "只加速自己的车（严格）",
        Default = true,
        Callback = function(v) VEH.strict = v end,
    })
end

fcCamLeft:AddToggle("CamStab_Enable", {
    Text = "启用视角稳定（防晃动）",
    Default = false,
    Tooltip = "开启后视角不再晃动",
    Callback = function(v)
        CamStab.Enabled = v
        if v then
            startStabilize()
        else
            stopStabilize()
        end
    end,
})

fcCamLeft:AddDropdown("CamStab_Mode", {
    Text = "防抖模式",
    Values = { "稳定跟随", "固定朝向", "抗抖动" },
    Default = "稳定跟随",
    Callback = function(v)
        CamStab.Mode = v
        if CamStab.Enabled then
            stopStabilize()
            CamStab.Enabled = true
            startStabilize()
        end
    end,
})

fcCamLeft:AddButton("CamStab_Reapply", {
    Text = "重新应用稳定",
    Func = function()
        if not CamStab.Enabled then
            Library:Notify({Title = "提示", Text = "请先开启主开关", Duration = 2})
            return
        end
        stopStabilize()
        CamStab.Enabled = true
        startStabilize()
        Library:Notify({Title = "已重新应用", Text = "视角稳定已生效", Duration = 2})
    end,
})

fcCamRight:AddSlider("CamStab_Smooth", {
    Text = "平滑程度（抗抖动模式）",
    Desc = "越大越稳，但转向越迟钝",
    Default = 0.3, Min = 0, Max = 0.9, Rounding = 2,
    Callback = function(v)
        CamStab.Smoothness = v
    end,
})

--******-------
--******-------
local jxGroup = Tabs.jx:AddLeftGroupbox("远程击杀")

jxGroup:AddButton({
    Text = "远程传送击杀",
    Tooltip = "加载远程传送击杀脚本",
    Func = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ggsq1741-debug/cQ/refs/heads/main/%E8%BF%9C%E7%A8%8B%E5%87%BB%E6%9D%80.lua"))()
    end,
})

-- ==================== 远程传送玩家 ====================
local selectedPlayerName = "无"
local isLoopTeleport = false

local function getHRP(plr)
    if plr and plr.Character then
        return plr.Character:FindFirstChild("HumanoidRootPart")
    end
    return nil
end

local function getPlayerNames()
    local names = {"无"}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(names, plr.Name)
        end
    end
    return names
end

local function teleportTargetToMe()
    if selectedPlayerName == "无" then return end
    local localHRP = getHRP(LocalPlayer)
    if not localHRP then return end
    local targetPlr = Players:FindFirstChild(selectedPlayerName)
    local targetHRP = getHRP(targetPlr)
    if not targetHRP then return end
    local frontPosition = localHRP.CFrame * CFrame.new(0, 0, -4)
    pcall(function()
        targetHRP.CFrame = frontPosition
    end)
end

local tpGroup = Tabs.jx:AddRightGroupbox("玩家传送")

local PlayerDropdown = tpGroup:AddDropdown("TP_Dropdown", {
    Text = "选择服务器玩家",
    Values = getPlayerNames(),
    Default = 1,
    Multi = false,
    Callback = function(option)
        selectedPlayerName = option
    end,
})

tpGroup:AddButton({
    Text = "刷新玩家列表",
    Func = function()
        pcall(function() PlayerDropdown:SetValues(getPlayerNames()) end)
        Library:Notify({Title = "刷新成功", Text = "玩家列表已更新", Duration = 3})
    end,
})

local searchKeyword = ""
tpGroup:AddInput("TP_Search", {
    Text = "搜索玩家",
    Default = "",
    Numeric = false,
    Finished = true,
    Placeholder = "输入名字...",
    Callback = function(text)
        searchKeyword = text
    end,
})

tpGroup:AddButton({
    Text = " 搜索并选中",
    Func = function()
        pcall(function() PlayerDropdown:SetValues(getPlayerNames()) end)
        if searchKeyword == "" then
            Library:Notify({Title = "提示", Text = "请先输入玩家名字", Duration = 3})
            return
        end
        local lowerKeyword = string.lower(searchKeyword)
        local found = nil
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and string.find(string.lower(plr.Name), lowerKeyword, 1, true) then
                found = plr.Name
                break
            end
        end
        if found then
            selectedPlayerName = found
            Library:Notify({Title = "搜索成功", Text = "已选中: " .. found, Duration = 3})
        else
            Library:Notify({Title = "搜索失败", Text = "没找到包含「" .. searchKeyword .. "」的玩家", Duration = 3})
        end
    end,
})

tpGroup:AddButton({
    Text = "传送到我面前",
    Func = function()
        if selectedPlayerName == "无" then
            Library:Notify({Title = "提示", Text = "请先选择玩家", Duration = 3})
            return
        end
        teleportTargetToMe()
    end,
})

tpGroup:AddToggle("TP_Loop", {
    Text = "循环传送 (锁死前方)",
    Default = false,
    Callback = function(state)
        isLoopTeleport = state
    end,
})

RunService.RenderStepped:Connect(function()
    if isLoopTeleport and selectedPlayerName ~= "无" then
        teleportTargetToMe()
    end
end)

Players.PlayerRemoving:Connect(function(plr)
    if plr.Name == selectedPlayerName then
        selectedPlayerName = "无"
    end
    pcall(function()
        PlayerDropdown:SetValues(getPlayerNames())
    end)
end)

local function SetupAimAssist()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local UserInputService  = game:GetService("UserInputService")
    local RunService        = game:GetService("RunService")
    local Players           = game:GetService("Players")
    local LocalPlayer       = Players.LocalPlayer
    local Camera            = workspace.CurrentCamera

    if not Tabs or not Tabs.fz then
        warn("[辅助瞄准] Tabs.fz 不存在，请先创建 fz 标签页")
        return
    end

    -- ========================================
    -- 加载 Wanted 内部模块
    -- ========================================
    local ClientSettings, SettingsData, AimAssistModule
    local modulesOk = pcall(function()
        local DevvFolder = ReplicatedStorage:FindFirstChild("Devv") or ReplicatedStorage:FindFirstChild("devv")
        if not DevvFolder then error("Devv 不存在") end
        local DevvModule = require(DevvFolder)
        local load = DevvModule.load

        ClientSettings  = load("ClientSettings")
        SettingsData    = require(ReplicatedStorage.Shared.Wanted.Indicies.SettingsData)
        AimAssistModule = require(ReplicatedStorage.Client.Wanted.Objects.ClientTool.Components.Tools.Guns.AimAssist)
    end)

    if not modulesOk or not AimAssistModule then
        warn("[辅助瞄准] Wanted 模块加载失败，功能不可用")
        return
    end

    -- ========================================
    -- 状态
    -- ========================================
    local AA = {
        Enabled = false, Part = "Body",
        SpeedX = 2.7, SpeedY = 1,
        PredictionX = 2.8, PredictionY = 2.6,
        IgnoreTeammate = true, CampFilter = "全部",
        WallCheck = true,
        ShowFOV = false, FOVRadius = 250, FOVFixed = true,
        FOVColor = Color3.fromRGB(190, 120, 255),
        FOVThickness = 1.5, FOVTransparency = 0.3, FOVSides = 64,
        IgCivilian = false,                            -- ⭐ 平民不瞄
        IgLowHealth = false, LowHealthMin = 200,       -- ⭐ 低血量不瞄（倒地的人血量已到底，这一条一并覆盖）
    }
    local originalAimStep = AimAssistModule.Step
    if type(originalAimStep) ~= "function" then originalAimStep = function() end end

    -- ========================================
    -- 工具函数
    -- ========================================
    local function getChar() return LocalPlayer.Character end
    local function getHRP()
        local c = getChar()
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function getPlayerList()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then table.insert(list, p) end
        end
        return list
    end

    -- ========================================
    -- ⭐ 阵营 / 队伍判定（超强扫描防漏）
    -- ========================================
    local function getCamp(plr)
        if not plr then return "civilian" end

        -- 1. 查 Attribute
        local team = plr:GetAttribute("currentTeam")
        if type(team) == "string" and team ~= "" then
            return string.lower(team)
        end

        -- 2. 查原生 Team
        if plr.Team then
            local t = string.lower(plr.Team.Name)
            if t:find("police") then return "police" end
            if t:find("syndicate") or t:find("criminal") or t:find("gang") then return "syndicate" end
            return "civilian"
        end

        -- 3. 兜底当平民
        return "civilian"
    end

    local function getMyCamp() return getCamp(LocalPlayer) end

    local function isTeammate(plr)
        if plr == LocalPlayer then return true end
        local myCamp = getMyCamp()
        local pCamp  = getCamp(plr)

        -- 如果大家都是平民，或者阵营一致，算队友
        if myCamp == pCamp then return true end
        return false
    end

    -- ========================================
    -- 掩体检测
    -- ========================================
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.IgnoreWater = true

    local function checkWall(targetPart)
        if not targetPart or not targetPart.Parent then return true end
        local char = getChar()
        if not char then return true end

        local origin    = Camera.CFrame.Position
        local targetPos = targetPart.Position
        local dir       = targetPos - origin
        local dist      = dir.Magnitude
        if dist < 0.1 then return false end

        rayParams.FilterDescendantsInstances = { char, Camera }
        local result = workspace:Raycast(origin, dir, rayParams)
        if not result then return false end

        if result.Instance and result.Instance:IsDescendantOf(targetPart.Parent) then
            return false
        end
        if (result.Position - targetPos).Magnitude <= 0.6 then
            return false
        end
        return true
    end

    -- ⭐ 白名单及阵营过滤
    local function isAllowedTarget(plr)
        if _G.WL and _G.WL[plr.Name] == true then return false end

        local camp = getCamp(plr)
        local isPolice = (camp == "police")
        local isSyndicate = (camp == "syndicate")
        local isCriminal = (camp == "criminal")
        -- 如果三个都不是，肯定就是平民
        local isCivilian = not (isPolice or isSyndicate or isCriminal)

        -- ⭐ 平民不瞄（严格拦截）
        if AA.IgCivilian and isCivilian then
            return false
        end

        -- ⭐ 低血量不瞄（倒地目标血量已到底，这一条同时覆盖倒地）
        if AA.IgLowHealth then
            local pchar = plr.Character
            local phum  = pchar and pchar:FindFirstChildOfClass("Humanoid")
            local hp
            if phum then
                hp = phum.Health
            else
                -- 兜底：有些游戏血量挂在 Attribute 上
                local a = plr:GetAttribute("Health") or plr:GetAttribute("health") or plr:GetAttribute("hp")
                if type(a) == "number" then hp = a end
            end
            -- 拿不到血量就当它满血，照常瞄（避免整个功能废掉）
            if type(hp) == "number" and hp < AA.LowHealthMin then
                return false
            end
        end

        -- 指定阵营过滤
        if AA.CampFilter ~= "全部" then
            if AA.CampFilter == "仅警察" and not isPolice then return false end
            if AA.CampFilter == "仅帮派" and not isSyndicate then return false end
            if AA.CampFilter == "仅平民" and not isCivilian then return false end
            return true
        end

        -- 忽略队友
        if AA.IgnoreTeammate and isTeammate(plr) then
            return false
        end

        return true
    end

    -- ========================================
    -- 同步游戏辅助灵敏度
    -- ========================================
    local function setAssistSensitivity(v)
        pcall(function()
            local setting = SettingsData.settingDataByName and SettingsData.settingDataByName.assistSensitivity
            if type(setting) == "table" then setting.defaultValue = v end
            if type(ClientSettings.Set) == "function" then
                ClientSettings.Set("assistSensitivity", v)
            end
        end)
    end

    local function getViewportCenter(cam)
        if UserInputService.TouchEnabled then
            return cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5
        end
        local m = UserInputService:GetMouseLocation()
        return m.X, m.Y
    end

    -- ========================================
    -- FOV 圈
    -- ========================================
    local fovCircle = Drawing.new("Circle")
    fovCircle.Visible       = false
    fovCircle.Filled        = false
    fovCircle.NumSides      = AA.FOVSides
    fovCircle.Radius        = AA.FOVRadius
    fovCircle.Thickness     = AA.FOVThickness
    fovCircle.Transparency  = AA.FOVTransparency
    fovCircle.Color         = AA.FOVColor
    fovCircle.Position      = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    local function updateFOVCircle()
        if not fovCircle then return end
        fovCircle.Visible      = AA.ShowFOV and AA.Enabled
        fovCircle.Radius       = AA.FOVRadius
        fovCircle.Thickness    = AA.FOVThickness
        fovCircle.Transparency = AA.FOVTransparency
        fovCircle.Color        = AA.FOVColor
        fovCircle.NumSides     = AA.FOVSides

        if AA.ShowFOV and AA.Enabled then
            if AA.FOVFixed then
                fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            else
                local m = UserInputService:GetMouseLocation()
                fovCircle.Position = Vector2.new(m.X, m.Y)
            end
        end
    end

    RunService.RenderStepped:Connect(function()
        pcall(updateFOVCircle)
    end)

    local function aimStep(self, dt)
        local tool = self and self.tool
        local ts = tool and tool.toolState
        if not ts or (ts.ammo or 0) <= 0 then
            return originalAimStep(self, dt)
        end
        local char, hrp, cam = getChar(), getHRP(), workspace.CurrentCamera
        if not char or not hrp or not cam then
            return originalAimStep(self, dt)
        end

        local cFrame = cam.CFrame
        local sx, sy = getViewportCenter(cam)
        local bestScore, bestYaw, bestPitch = math.huge, nil, nil

        for _, plr in ipairs(getPlayerList()) do
            if isAllowedTarget(plr) then
                local pchar = plr.Character
                local phum  = pchar and pchar:FindFirstChildOfClass("Humanoid")
                local phrp  = pchar and pchar:FindFirstChild("HumanoidRootPart")
                local phead = pchar and pchar:FindFirstChild("Head")
                if pchar and phum and phum.Health > 0 and phrp then
                    local target
                    if AA.Part == "Head" then
                        target = phead or phrp
                    else
                        target = pchar:FindFirstChild("UpperTorso")
                            or pchar:FindFirstChild("Torso")
                            or phrp
                    end

                    local blocked = AA.WallCheck and checkWall(target) or false
                    if not blocked then
                        local predict = target.Position
                            + (target.AssemblyLinearVelocity or Vector3.zero) * (AA.PredictionX * 0.01)
                        local rel = cFrame:PointToObjectSpace(predict)
                        local mag = rel.Magnitude
                        if mag > 0.35 then
                            local inv = 1 / mag
                            local fwd = -rel.Z * inv
                            if fwd > 0.02 then
                                local sp = cam:WorldToViewportPoint(predict)
                                local dx = sp.X - sx
                                local dy = sp.Y - sy
                                local pixDist = math.sqrt(dx * dx + dy * dy)
                                if pixDist <= AA.FOVRadius then
                                    local score = pixDist * pixDist
                                    if score < bestScore then
                                        local yaw = math.atan2(rel.X * inv, fwd)
                                        local pitch = math.atan2(rel.Y * inv, fwd)
                                        bestYaw, bestPitch = math.deg(yaw), math.deg(pitch)
                                        bestScore = score
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        if bestYaw then
            local mod = 1
            if tool and tool.GetData then
                local ok, data = pcall(tool.GetData, tool)
                if ok and data and data.aimAssistMod then mod = data.aimAssistMod end
            end
            local spX = AA.SpeedX * mod * dt * 10
            local spY = AA.SpeedY * mod * dt * 10
            local curX = LocalPlayer:GetAttribute("xAngle") or 0
            local curY = LocalPlayer:GetAttribute("yAngle") or 0
            LocalPlayer:SetAttribute("xAngle", (curX - bestYaw * spX) % 360)
            LocalPlayer:SetAttribute("yAngle", math.clamp(curY + bestPitch * spY, -80, 80))
        end
    end


    local aaMain  = Tabs.fz:AddLeftGroupbox("辅助瞄准")
    local aaRight = Tabs.fz:AddRightGroupbox("参数")
    local aaFov   = Tabs.fz:AddLeftGroupbox("FOV 圈")
    local aaTeam  = Tabs.fz:AddRightGroupbox("队伍阵营过滤")
    local aaWall  = Tabs.fz:AddLeftGroupbox("掩体检测")

    -- ⭐ 统一开关函数（UI + 快捷键共用）
    local aaToggleObj = nil
    local applying = false
    local function setAim(on)
        if AA.Enabled == on then return end
        AA.Enabled = on
        AimAssistModule.Step = on and aimStep or originalAimStep
        updateFOVCircle()
        if aaToggleObj and not applying then
            applying = true
            pcall(function() aaToggleObj:SetValue(on) end)
            applying = false
        end
    end

    aaToggleObj = aaMain:AddToggle("AA_Enable", {
        Text = "启用辅助瞄准",
        Default = false,
        Tooltip = "开启后准星自动吸附敌人",
    })
    aaToggleObj:OnChanged(function(v)
        if applying then return end
        if AA.Enabled == v then return end
        AA.Enabled = v
        AimAssistModule.Step = v and aimStep or originalAimStep
        updateFOVCircle()
    end)

    aaMain:AddDropdown("AA_Part", {
        Text = "瞄准部位",
        Values = { "Head", "Body" },
        Default = "Body",
        Multi = false,
    }):OnChanged(function(v)
        AA.Part = v
    end)

    -- ⭐ 快捷键开关
    local hotkeyMap = {
        ["无"]=nil,
        ["R"]=Enum.KeyCode.R, ["T"]=Enum.KeyCode.T, ["Y"]=Enum.KeyCode.Y,
        ["G"]=Enum.KeyCode.G, ["H"]=Enum.KeyCode.H, ["B"]=Enum.KeyCode.B,
        ["N"]=Enum.KeyCode.N, ["M"]=Enum.KeyCode.M, ["J"]=Enum.KeyCode.J,
        ["K"]=Enum.KeyCode.K, ["L"]=Enum.KeyCode.L, ["P"]=Enum.KeyCode.P,
        ["U"]=Enum.KeyCode.U, ["O"]=Enum.KeyCode.O,
        ["F1"]=Enum.KeyCode.F1, ["F2"]=Enum.KeyCode.F2, ["F3"]=Enum.KeyCode.F3,
        ["F4"]=Enum.KeyCode.F4,
    }
    local currentHotkey = nil
    aaMain:AddDropdown("AA_Hotkey", {
        Text = "快捷键开关",
        Values = { "无","R","T","Y","G","H","B","N","M","J","K","L","P","U","O","F1","F2","F3","F4" },
        Default = "无",
        Multi = false,
    }):OnChanged(function(v)
        currentHotkey = hotkeyMap[v]
    end)
    UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if currentHotkey and input.KeyCode == currentHotkey then
            setAim(not AA.Enabled)
        end
    end)

    -- 参数
    aaRight:AddSlider("AA_SpeedX", {
        Text = "水平速度",
        Min = 0.1, Max = 5, Default = 2.7, Rounding = 1,
    }):OnChanged(function(v)
        AA.SpeedX = v
        setAssistSensitivity(v)
    end)

    aaRight:AddSlider("AA_SpeedY", {
        Text = "垂直速度",
        Min = 0.1, Max = 5, Default = 1, Rounding = 1,
    }):OnChanged(function(v) AA.SpeedY = v end)

    aaRight:AddSlider("AA_PredictionX", {
        Text = "水平预判",
        Min = 0, Max = 7, Default = 2.8, Rounding = 2,
    }):OnChanged(function(v) AA.PredictionX = v end)

    aaRight:AddSlider("AA_PredictionY", {
        Text = "垂直预判",
        Min = 0, Max = 7, Default = 2.6, Rounding = 2,
    }):OnChanged(function(v) AA.PredictionY = v end)

    -- FOV 圈
    aaFov:AddToggle("AA_ShowFOV", {
        Text = "显示 FOV 圈",
        Default = false,
        Tooltip = "只有圈内目标会被吸附",
    }):OnChanged(function(v)
        AA.ShowFOV = v
        updateFOVCircle()
    end)

    aaFov:AddToggle("AA_FOVFixed", {
        Text = "固定在屏幕中心",
        Default = true,
    }):OnChanged(function(v)
        AA.FOVFixed = v
        updateFOVCircle()
    end)

    aaFov:AddSlider("AA_FOVRadius", {
        Text = "FOV 圈半径",
        Min = 20, Max = 1000, Default = 250, Rounding = 0, Suffix = " px",
    }):OnChanged(function(v)
        AA.FOVRadius = v
        updateFOVCircle()
    end)

    aaFov:AddSlider("AA_FOVThickness", {
        Text = "线条粗细",
        Min = 1, Max = 8, Default = 2, Rounding = 0,
    }):OnChanged(function(v)
        AA.FOVThickness = v
        updateFOVCircle()
    end)

    aaFov:AddSlider("AA_FOVTransparency", {
        Text = "透明度",
        Min = 0, Max = 1, Default = 0.3, Rounding = 2,
    }):OnChanged(function(v)
        AA.FOVTransparency = v
        updateFOVCircle()
    end)

    aaFov:AddDropdown("AA_FOVColor", {
        Text = "圈颜色",
        Values = { "紫色", "红色", "绿色", "蓝色", "白色", "黄色" },
        Default = "紫色",
        Multi = false,
    }):OnChanged(function(v)
        local map = {
            ["紫色"] = Color3.fromRGB(190, 120, 255),
            ["红色"] = Color3.fromRGB(255, 80, 80),
            ["绿色"] = Color3.fromRGB(80, 255, 120),
            ["蓝色"] = Color3.fromRGB(80, 160, 255),
            ["白色"] = Color3.fromRGB(255, 255, 255),
            ["黄色"] = Color3.fromRGB(255, 220, 80),
        }
        AA.FOVColor = map[v] or map["紫色"]
        updateFOVCircle()
    end)

    aaFov:AddDropdown("AA_FOVSides", {
        Text = "圆的边数（越大越圆）",
        Values = { "32", "48", "64", "96", "128" },
        Default = "64",
        Multi = false,
    }):OnChanged(function(v)
        AA.FOVSides = tonumber(v) or 64
        updateFOVCircle()
    end)

    -- 队伍阵营过滤
    aaTeam:AddToggle("AA_IgnoreTeam", {
        Text = "忽略队友 仅全部阵营时生效",
        Default = true,
        Tooltip = "选了具体阵营后此开关自动失效",
    }):OnChanged(function(v) AA.IgnoreTeammate = v end)

    aaTeam:AddToggle("AA_IgCivilian", {
        Text = "平民不瞄准（强力扫描）",
        Default = false,
    }):OnChanged(function(v) AA.IgCivilian = v end)

    -- ⭐ 低血量不瞄（替代原「倒地不瞄」）
    aaTeam:AddToggle("AA_IgLowHealth", {
        Text = "血量低于阈值不瞄准",
        Default = false,
        Tooltip = "目标血量低于阈值时不吸附",
    }):OnChanged(function(v) AA.IgLowHealth = v end)

    aaTeam:AddSlider("AA_LowHealthMin", {
        Text = "血量阈值",
        Min = 1, Max = 400, Default = 200, Rounding = 0,
    }):OnChanged(function(v) AA.LowHealthMin = v end)

    aaTeam:AddDropdown("AA_CampFilter", {
        Text = "只吸附指定阵营",
        Values = { "全部", "仅警察", "仅帮派", "仅平民" },
        Default = "全部",
        Multi = false,
    }):OnChanged(function(v) AA.CampFilter = v end)

    -- 掩体检测
    aaWall:AddToggle("AA_WallCheck", {
        Text = "启用掩体检测",
        Default = true,
        Tooltip = "被墙 / 掩体挡住的敌人不吸附",
    }):OnChanged(function(v) AA.WallCheck = v end)

    -- ========================================
    -- 白名单（显示 昵称 (@用户名)）
    -- ========================================
    _G.WL = _G.WL or {}

    local aaWL = Tabs.fz:AddRightGroupbox("白名单")
    local AA_WL_Toggles = {}

    local function AA_WL_AddFor(plr)
        local playerName = plr.Name
        if AA_WL_Toggles[playerName] then return end

        local isAlreadyWL = (_G.WL and _G.WL[playerName] == true)
        local displayName = plr.DisplayName
        local display = (displayName ~= "" and displayName ~= playerName)
            and (displayName .. " (@" .. playerName .. ")")
            or playerName

        local t = aaWL:AddToggle("AAWL_" .. playerName, {
            Text = display,
            Default = isAlreadyWL,
            Tooltip = "勾选后辅助瞄准不会吸附该玩家",
        })
        t:OnChanged(function(v)
            _G.WL = _G.WL or {}
            if v then
                _G.WL[playerName] = true
            else
                _G.WL[playerName] = nil
            end
        end)
        AA_WL_Toggles[playerName] = t
    end

    local function AA_WL_RemoveFor(playerName)
        local t = AA_WL_Toggles[playerName]
        if t then
            pcall(function() t:Destroy() end)
            AA_WL_Toggles[playerName] = nil
        end
        if _G.WL then _G.WL[playerName] = nil end
    end

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then AA_WL_AddFor(p) end
    end

    Players.PlayerAdded:Connect(function(p)
        if p ~= LocalPlayer then
            task.wait(0.3)
            AA_WL_AddFor(p)
        end
    end)

    Players.PlayerRemoving:Connect(function(p)
        if p ~= LocalPlayer then AA_WL_RemoveFor(p.Name) end
    end)

    aaWL:AddButton({
        Text = "刷新白名单列表",
        Func = function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then AA_WL_AddFor(p) end
            end
        end,
    })
end

-- ============================================
-- 调用初始化
-- ============================================
local aaOk, aaErr = pcall(SetupAimAssist)
if not aaOk then
    warn("[辅助瞄准] 初始化失败: " .. tostring(aaErr))
end
-- ==================== 光环设置页 ====================
do
    local Players           = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer       = Players.LocalPlayer

    local DevvFolder = ReplicatedStorage:FindFirstChild("Devv") or ReplicatedStorage:FindFirstChild("devv")

    if not DevvFolder then
        local ghLeft  = Tabs.gh:AddLeftGroupbox("踩踏 / 逮捕")
        local ghRight = Tabs.gh:AddRightGroupbox("抓取 / 救援")
        ghLeft:AddLabel("需在《通缉》游戏内使用")
        ghRight:AddLabel("当前不在游戏内，光环功能不可用")
    else
        local DevvModule = require(DevvFolder)
        local Network    = DevvModule.load("Network")
        local FireServer = Network.FireServer

        local AuraConfig = {
            Stomp  = { Enabled=false, Interval=0.5, Range=50, Event="finish", SkipTeam=true  },
            Arrest = { Enabled=false, Interval=0.5, Range=50, Event="arrest", SkipTeam=false },
            Grab   = { Enabled=false, Interval=0.5, Range=50, Event="grab",   SkipTeam=true  },
            Revive = { Enabled=false, Interval=0.5, Range=50, Event="revive", SkipTeam=false },
        }

        -- ⭐ 白名单过滤 + 找最近目标
        local function getClosestTarget(range, skipTeam)
            local myChar = LocalPlayer.Character
            if not myChar then return nil end
            local myHRP = myChar:FindFirstChild("HumanoidRootPart")
            if not myHRP then return nil end

            local closest, minDist = nil, math.huge

            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer
                    and plr.Character
                    and not (_G.WL and _G.WL[plr.Name]) then
                    local isTeammate = plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team
                    if not (skipTeam and isTeammate) then
                        local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                        local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                        if hrp and hum and hum.Health > 0 then
                            local isDowned = plr:GetAttribute("isDowned")
                                or plr:GetAttribute("knocked")
                                or plr:GetAttribute("crawling")
                            local dist = (hrp.Position - myHRP.Position).Magnitude
                            if dist <= range and dist < minDist and isDowned ~= false then
                                minDist = dist
                                closest = plr
                            end
                        end
                    end
                end
            end
            return closest
        end

        -- ⭐ 合并调度器：一个循环分发四个光环，关闭时不空转
        task.spawn(function()
            local acc = { Stomp=0, Arrest=0, Grab=0, Revive=0 }
            while true do
                local dt = task.wait(0.05)
                for k, cfg in pairs(AuraConfig) do
                    if cfg.Enabled then
                        acc[k] = acc[k] + dt
                        if acc[k] >= cfg.Interval then
                            acc[k] = 0
                            local target = getClosestTarget(cfg.Range, cfg.SkipTeam)
                            if target then
                                pcall(function() FireServer(cfg.Event, target.UserId) end)
                            end
                        end
                    end
                end
            end
        end)

        -- ==================== UI ====================
        local ghLeft  = Tabs.gh:AddLeftGroupbox("踩踏 / 逮捕")
        local ghRight = Tabs.gh:AddRightGroupbox("抓取 / 救援")

        ghLeft:AddToggle("Aura_Stomp_Enable", {
            Text = "启用踩踏光环",
            Default = false,
            Tooltip = "自动寻找 50 格内最近的敌人并踩踏",
            Callback = function(v) AuraConfig.Stomp.Enabled = v end,
        })
        ghLeft:AddSlider("Aura_Stomp_Interval", {
            Text = "踩踏间隔",
            Default = 0.5, Min = 0.01, Max = 5, Rounding = 2, Suffix = "s",
            Callback = function(v) AuraConfig.Stomp.Interval = v end,
        })

        ghLeft:AddDivider()

        ghLeft:AddToggle("Aura_Arrest_Enable", {
            Text = "启用逮捕光环",
            Default = false,
            Tooltip = "自动寻找 50 格内最近的倒地敌人并逮捕",
            Callback = function(v) AuraConfig.Arrest.Enabled = v end,
        })
        ghLeft:AddSlider("Aura_Arrest_Interval", {
            Text = "逮捕间隔",
            Default = 0.5, Min = 0.01, Max = 5, Rounding = 2, Suffix = "s",
            Callback = function(v) AuraConfig.Arrest.Interval = v end,
        })

        ghRight:AddToggle("Aura_Grab_Enable", {
            Text = "启用抓取光环",
            Default = false,
            Tooltip = "自动寻找 50 格内最近的敌人并抓取",
            Callback = function(v) AuraConfig.Grab.Enabled = v end,
        })
        ghRight:AddSlider("Aura_Grab_Interval", {
            Text = "抓取间隔",
            Default = 0.5, Min = 0.01, Max = 5, Rounding = 2, Suffix = "s",
            Callback = function(v) AuraConfig.Grab.Interval = v end,
        })

        ghRight:AddDivider()

        ghRight:AddToggle("Aura_Revive_Enable", {
            Text = "启用救援光环",
            Default = false,
            Tooltip = "自动寻找 50 格内最近的倒地玩家并救援",
            Callback = function(v) AuraConfig.Revive.Enabled = v end,
        })
        ghRight:AddSlider("Aura_Revive_Interval", {
            Text = "救援间隔",
            Default = 0.5, Min = 0.01, Max = 5, Rounding = 2, Suffix = "s",
            Callback = function(v) AuraConfig.Revive.Interval = v end,
        })

        ghRight:AddDivider()   -- ⭐ 分隔线移到块内

        -- ⭐ 光环白名单（显示 昵称 (@用户名)）
        _G.WL = _G.WL or {}
        local ghWL = Tabs.gh:AddRightGroupbox("光环白名单")
        local AuraWL_Created = {}

        local function AuraWL_AddFor(plr)
            local name = plr.Name
            if AuraWL_Created[name] then return end

            local displayName = plr.DisplayName
            local display = (displayName ~= "" and displayName ~= name)
                and (displayName .. " (@" .. name .. ")")
                or name

            local isAlreadyWL = (_G.WL and _G.WL[name] == true)
            ghWL:AddToggle("AuraWL_" .. name, {
                Text = display,
                Default = isAlreadyWL,
                Tooltip = "勾上后光环不会对该玩家生效",
                Callback = function(v)
                    _G.WL = _G.WL or {}
                    if v then
                        _G.WL[name] = true
                    else
                        _G.WL[name] = nil
                    end
                end,
            })
            AuraWL_Created[name] = true
        end

        local function AuraWL_RemoveFor(name)
            AuraWL_Created[name] = nil
            if _G.WL then _G.WL[name] = nil end
        end

        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                pcall(AuraWL_AddFor, p)
            end
        end

        Players.PlayerAdded:Connect(function(p)
            if p ~= LocalPlayer then
                task.wait(0.3)
                pcall(AuraWL_AddFor, p)
            end
        end)

        Players.PlayerRemoving:Connect(function(p)
            if p ~= LocalPlayer then AuraWL_RemoveFor(p.Name) end
        end)

        ghWL:AddButton({
            Text = "刷新光环白名单",
            Func = function()
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then pcall(AuraWL_AddFor, p) end
                end
                Library:Notify({ Title = "光环白名单", Text = "已刷新", Duration = 2 })
            end,
        })
    end
end
-- ==================== 瞄准页（仅子弹追踪） ====================
-- ==================== 瞄准页（仅子弹追踪） ====================
local Players     = game:GetService("Players")
local RunService  = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local btHbSize = 8
local btHbConn = nil

local function btExpandPlayer(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end
    local hrpX = char:FindFirstChild("HumanoidRootPart")
    if not hrpX then return end
    local size = math.clamp(btHbSize, 0, 100)
    pcall(function()
        hrpX.Size = Vector3.new(size, size, size)
        hrpX.Transparency = 0.85
        hrpX.Color = Color3.fromRGB(190, 190, 190)
        hrpX.Material = Enum.Material.Neon
        hrpX.CanCollide = false
    end)
end

local function btResetPlayer(player)
    local char = player.Character
    if not char then return end
    local hrpX = char:FindFirstChild("HumanoidRootPart")
    if not hrpX then return end
    pcall(function()
        hrpX.Size = Vector3.new(2, 2, 1)
        hrpX.Transparency = 0
        hrpX.Color = Color3.fromRGB(163, 162, 165)
        hrpX.Material = Enum.Material.Plastic
        hrpX.CanCollide = true
    end)
end

-- ==================== zj 标签：子追静默瞄准（Obsidian 格式） ====================

-- 全局白名单，jqr/bot/fz 也读这个
_G.WL = _G.WL or {}

local SilentAimSettings = {
    Enabled = false,
    TeamCheck = false,
    VisibleCheck = false,
    TargetPart = "HumanoidRootPart",
    FOVRadius = 130,
    FOVVisible = false,
    ShowSilentAimTarget = false,
    HitChance = 100,
    FixedFOV = true,
    TargetIndicatorRadius = 20,
    MaxDistance = 500,
    PriorityMode = "准星最近",
    Wallbang = false,
    ShowTracer = false,
    TracerFromBottom = true,
    TracerThickness = 1,
    TracerTransparency = 0.3,
}

local sa_currentTargetPart = nil
local sa_lastTargetCharacter = nil

-- 目标指示器（红色）
local sa_target_circle = Drawing.new("Circle")
sa_target_circle.Visible = false
sa_target_circle.Thickness = 2
sa_target_circle.Filled = false
sa_target_circle.Color = Color3.fromRGB(255, 0, 0)

-- 瞄准射线（红色）
local sa_tracer = Drawing.new("Line")
sa_tracer.Visible = false
sa_tracer.Thickness = 1
sa_tracer.Transparency = 0.3
sa_tracer.Color = Color3.fromRGB(255, 0, 0)
sa_tracer.ZIndex = 999

-- FOV 圈（蓝色）
local sa_FOVGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
sa_FOVGui.Name = "SA_FOVGui"
sa_FOVGui.ResetOnSpawn = false
sa_FOVGui.IgnoreGuiInset = true
sa_FOVGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sa_FOVGui.Enabled = false

local sa_FOVFrame = Instance.new("Frame", sa_FOVGui)
sa_FOVFrame.AnchorPoint = Vector2.new(0.5, 0.5)
sa_FOVFrame.Position = UDim2.fromScale(0.5, 0.5)
sa_FOVFrame.BackgroundTransparency = 1
sa_FOVFrame.Size = UDim2.fromOffset(260, 260)

local sa_FOVStroke = Instance.new("UIStroke", sa_FOVFrame)
sa_FOVStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
sa_FOVStroke.Thickness = 1
sa_FOVStroke.Transparency = 0.5
sa_FOVStroke.Color = Color3.fromRGB(255, 0, 0)

local sa_FOVCorner = Instance.new("UICorner", sa_FOVFrame)
sa_FOVCorner.CornerRadius = UDim.new(1, 0)

-- 工具函数
local function SA_getScreenPos(v)
    local p, on = Camera:WorldToViewportPoint(v)
    return Vector2.new(p.X, p.Y), on
end

local function SA_isVisible(part, origin)
    if not part then return false end
    local char = LocalPlayer.Character
    if not char then return false end
    local o = origin or Camera.CFrame.Position
    local dir = part.Position - o
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = {char, part.Parent}
    return not workspace:Raycast(o, dir.Unit * dir.Magnitude, rp)
end

local function SA_getClosestPlayer()
    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return nil end
    local myRoot = myChar.HumanoidRootPart
    local aimPoint = SilentAimSettings.FixedFOV and (Camera.ViewportSize / 2) or UserInputService:GetMouseLocation()
    local list = {}

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer
           and not (_G.WL and _G.WL[p.Name])                                -- ⭐ 白名单过滤
           and not (SilentAimSettings.TeamCheck and p.Team == LocalPlayer.Team) then
            local c = p.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if c and h and h.Health > 0 then
                local part = c:FindFirstChild(SilentAimSettings.TargetPart) or c:FindFirstChild("HumanoidRootPart")
                if part then
                    if not (SilentAimSettings.VisibleCheck and not SA_isVisible(part, myChar.Head.Position)) then
                        local dist = (myRoot.Position - part.Position).Magnitude
                        if dist <= SilentAimSettings.MaxDistance then
                            local sp, on = SA_getScreenPos(part.Position)
                            if on then
                                local fovDist = (aimPoint - sp).Magnitude
                                if fovDist <= SilentAimSettings.FOVRadius then
                                    table.insert(list, {char = c, fov = fovDist, dist = dist, health = h.Health})
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if #list == 0 then return nil end
    table.sort(list, function(a, b)
        if SilentAimSettings.PriorityMode == "最低血量" then return a.health < b.health
        elseif SilentAimSettings.PriorityMode == "距离最近" then return a.dist < b.dist
        else return a.fov < b.fov end
    end)
    return list[1].char
end

-- ═══════════════════════════════════════════════════
-- Obsidian UI：全部挂在 Tabs.zj
-- ═══════════════════════════════════════════════════
local zjLeft   = Tabs.zj:AddLeftGroupbox("主设置")
local zjRight  = Tabs.zj:AddRightGroupbox("目标")
local zjFov    = Tabs.zj:AddLeftGroupbox("FOV 圈")
local zjInd    = Tabs.zj:AddRightGroupbox("目标指示器")
local zjTracer = Tabs.zj:AddRightGroupbox("瞄准射线")

-- 主设置
zjLeft:AddToggle("SA_Enabled", {
    Text = "启用静默瞄准",
    Default = false,
    Tooltip = "开启后子弹自动打向敌人",
}):OnChanged(function(v)
    SilentAimSettings.Enabled = v
end)

zjLeft:AddToggle("SA_TeamCheck", {
    Text = "队伍检查",
    Default = false,
}):OnChanged(function(v)
    SilentAimSettings.TeamCheck = v
end)

zjLeft:AddToggle("SA_VisibleCheck", {
    Text = "可见性检查",
    Default = false,
}):OnChanged(function(v)
    SilentAimSettings.VisibleCheck = v
end)

zjLeft:AddToggle("SA_Wallbang", {
    Text = "穿墙",
    Default = false,
}):OnChanged(function(v)
    SilentAimSettings.Wallbang = v
end)

zjLeft:AddSlider("SA_HitChance", {
    Text = "命中率",
    Default = 100, Min = 0, Max = 100, Rounding = 1,
    Suffix = "%",
}):OnChanged(function(v)
    SilentAimSettings.HitChance = v
end)

-- ⭐ 白名单（每个玩家一个开关，自由勾选/取消）
zjLeft:AddDivider()

local WL_Group = Tabs.zj:AddRightGroupbox("白名单（勾上=不攻击）")
local WL_Created = {}

local function WL_AddFor(plr)
    local name = plr.Name
    if WL_Created[name] then return end

    local displayName = plr.DisplayName
    local display = (displayName ~= "" and displayName ~= name)
        and (displayName .. " (@" .. name .. ")")
        or name

    local t = WL_Group:AddToggle("WL_" .. name, {
        Text = display,
        Default = false,
        Callback = function(v)
            _G.WL = _G.WL or {}
            if v then
                _G.WL[name] = true
            else
                _G.WL[name] = nil
            end
        end,
    })
    WL_Created[name] = t
end

-- 当前所有玩家
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then
        WL_AddFor(p)
    end
end

-- 新玩家加入自动加开关
Players.PlayerAdded:Connect(function(p)
    if p ~= LocalPlayer then
        WL_AddFor(p)
    end
end)

-- 手动刷新
WL_Group:AddButton({
    Text = "刷新白名单列表",
    Func = function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                WL_AddFor(p)
            end
        end
        Library:Notify({ Title = "白名单", Text = "已刷新", Duration = 2 })
    end,
})
-- 目标
zjRight:AddDropdown("SA_TargetPart", {
    Text = "目标部位",
    Values = { "Head", "HumanoidRootPart" },
    Default = "HumanoidRootPart",
}):OnChanged(function(v)
    SilentAimSettings.TargetPart = v
end)

zjRight:AddDropdown("SA_Priority", {
    Text = "优先模式",
    Values = { "准星最近", "距离最近", "最低血量" },
    Default = "准星最近",
}):OnChanged(function(v)
    SilentAimSettings.PriorityMode = v
end)

zjRight:AddSlider("SA_MaxDist", {
    Text = "最大距离",
    Default = 500, Min = 10, Max = 2000, Rounding = 0,
    Suffix = " studs",
}):OnChanged(function(v)
    SilentAimSettings.MaxDistance = v
end)

-- FOV 圈
zjFov:AddToggle("SA_FOVVisible", {
    Text = "显示 FOV 圈",
    Default = false,
}):OnChanged(function(v)
    sa_FOVGui.Enabled = v
end)

zjFov:AddSlider("SA_FOVRadius", {
    Text = "FOV 圈半径",
    Default = 130, Min = 10, Max = 1000, Rounding = 0,
}):OnChanged(function(v)
    sa_FOVFrame.Size = UDim2.fromOffset(v * 2, v * 2)
    SilentAimSettings.FOVRadius = v
end)

zjFov:AddToggle("SA_FixedFOV", {
    Text = "固定 FOV（屏幕中心）",
    Default = true,
}):OnChanged(function(v)
    SilentAimSettings.FixedFOV = v
end)

-- 目标指示器
zjInd:AddToggle("SA_ShowTarget", {
    Text = "显示指示器",
    Default = false,
}):OnChanged(function(v)
    SilentAimSettings.ShowSilentAimTarget = v
end)

zjInd:AddSlider("SA_TargetRadius", {
    Text = "指示器大小",
    Default = 20, Min = 5, Max = 50, Rounding = 0,
}):OnChanged(function(v)
    SilentAimSettings.TargetIndicatorRadius = v
end)

-- 瞄准射线
zjTracer:AddToggle("SA_ShowTracer", {
    Text = "显示瞄准射线",
    Default = false,
}):OnChanged(function(v)
    SilentAimSettings.ShowTracer = v
end)

zjTracer:AddToggle("SA_TracerBottom", {
    Text = "从屏幕底部发射",
    Default = true,
}):OnChanged(function(v)
    SilentAimSettings.TracerFromBottom = v
end)

zjTracer:AddSlider("SA_TracerThick", {
    Text = "射线粗细",
    Default = 1, Min = 1, Max = 10, Rounding = 0,
}):OnChanged(function(v)
    SilentAimSettings.TracerThickness = v
    sa_tracer.Thickness = v
end)

zjTracer:AddSlider("SA_TracerAlpha", {
    Text = "射线透明度",
    Default = 0.3, Min = 0, Max = 1, Rounding = 2,
}):OnChanged(function(v)
    SilentAimSettings.TracerTransparency = v
    sa_tracer.Transparency = v
end)

-- ═══════════════════════════════════════════════════
-- 主循环
-- ═══════════════════════════════════════════════════
RunService.RenderStepped:Connect(function()
    sa_currentTargetPart = nil
    local target = nil

    if SilentAimSettings.Enabled then
        target = SA_getClosestPlayer()
    end

    sa_lastTargetCharacter = target

    if target then
        local h = target:FindFirstChildOfClass("Humanoid")
        if h and h.Health > 0 then
            sa_currentTargetPart = target:FindFirstChild(SilentAimSettings.TargetPart) or target:FindFirstChild("HumanoidRootPart")
        end
    end

    -- 目标指示器
    if sa_target_circle then
        sa_target_circle.Visible = false
        if sa_currentTargetPart and SilentAimSettings.ShowSilentAimTarget then
            local sp, on = SA_getScreenPos(sa_currentTargetPart.Position)
            if on then
                sa_target_circle.Visible = true
                sa_target_circle.Position = sp
                sa_target_circle.Radius = SilentAimSettings.TargetIndicatorRadius
            end
        end
    end

    -- 瞄准射线
    sa_tracer.Visible = false
    if sa_currentTargetPart and SilentAimSettings.ShowTracer and SilentAimSettings.Enabled then
        local sp, on = SA_getScreenPos(sa_currentTargetPart.Position)
        if on then
            local fromPos
            if SilentAimSettings.TracerFromBottom then
                fromPos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
            else
                fromPos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            end
            sa_tracer.From = fromPos
            sa_tracer.To = sp
            sa_tracer.Thickness = SilentAimSettings.TracerThickness
            sa_tracer.Transparency = SilentAimSettings.TracerTransparency
            sa_tracer.Visible = true
        end
    end

    -- FOV 圈位置
    if sa_FOVGui.Enabled then
        if SilentAimSettings.FixedFOV then
            sa_FOVFrame.Position = UDim2.fromScale(0.5, 0.5)
        else
            local m = UserInputService:GetMouseLocation()
            sa_FOVFrame.Position = UDim2.fromOffset(m.X, m.Y)
        end
    end
end)

-- Hook Raycast（含相机避障过滤）
local sa_oldNamecall
sa_oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(...)
    local Method = getnamecallmethod()
    local Args = {...}
    local self = Args[1]
    if SilentAimSettings.Enabled and not checkcaller() and sa_currentTargetPart then
        if math.random() <= SilentAimSettings.HitChance / 100 then
            if Method == "Raycast" then
                if #Args >= 3 and typeof(Args[2]) == "Vector3" and typeof(Args[3]) == "Vector3" then
                    local origin = Args[2]
                    local direction = Args[3]

                    -- 相机避障过滤：direction 长度 < 100 放过
                    if direction.Magnitude < 100 then
                        return sa_oldNamecall(...)
                    end

                    Args[3] = (sa_currentTargetPart.Position - origin).Unit * 1000
                    return sa_oldNamecall(unpack(Args))
                end
            end
        end
    end
    return sa_oldNamecall(...)
end))

print("[静默瞄准] 已加载到 Tabs.zj（Obsidian 格式）")
-- ============================================================
-- 完整 ESP（黑曜石 UI · 挂载到 Tabs.ESP）
-- ============================================================
do
    local Players     = game:GetService("Players")
    local RunService  = game:GetService("RunService")
    local LocalPlayer = Players.LocalPlayer
    local Camera      = workspace.CurrentCamera

    local CFG = {
        Enabled       = false,
        MaxDistance   = 5000,
        ShowBox       = false,
        ShowName      = false,
        ShowHealth    = false,
        BoxThickness  = 1,

        ShowTracer          = false,
        TracerOrigin        = "bottom",
        TracerThickness     = 1,
        TracerTransparency  = 0.35,

        W_ShowRank    = false,
        W_ShowWanted  = false,
        W_ShowCash    = false,
        W_ShowStates  = false,

        Color_Police    = Color3.fromRGB(80, 180, 255),
        Color_Syndicate = Color3.fromRGB(255, 80, 80),
        Color_Neutral   = Color3.fromRGB(200, 200, 200),
        Color_Wanted    = Color3.fromRGB(255, 60, 60),
    }

    local function fmtMoney(n)
        if type(n) ~= "number" then return "?" end
        if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
        if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
        return tostring(math.floor(n))
    end

    local function getTeam(plr)
        if not plr then return "civilian", nil end
        local team = plr:GetAttribute("currentTeam")
        if team == "police"    then return "police",    plr:GetAttribute("policeRank") end
        if team == "syndicate" then return "syndicate", plr:GetAttribute("syndicateRank") end
        return "civilian", nil
    end

    local function getColor(plr)
        if not plr then return CFG.Color_Neutral end
        local wanted = plr:GetAttribute("wantedLevel") or 0
        if wanted > 0 then return CFG.Color_Wanted end
        local team = plr:GetAttribute("currentTeam")
        if team == "police"    then return CFG.Color_Police end
        if team == "syndicate" then return CFG.Color_Syndicate end
        return CFG.Color_Neutral
    end

    -- ==================== ScreenGui ====================
    local gui = Instance.new("ScreenGui")
    gui.Name = "FullESP_" .. tostring(math.random(1000, 9999))
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 9998

    local ok = pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not ok or not gui.Parent then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end

    local ESP = {}

    local function createESP()
        local o = {}

        -- 射线
        local tracer = Drawing.new("Line")
        tracer.Thickness = 1
        tracer.Transparency = 0.35
        tracer.Color = Color3.new(1, 1, 1)
        tracer.Visible = false
        o.tracer = tracer

        -- 方框
        local box = Instance.new("Frame")
        box.BackgroundTransparency = 1
        box.BorderSizePixel = 0
        box.ClipsDescendants = false
        box.Visible = false
        box.ZIndex = 2
        box.Parent = gui
        o.box = box

        local stroke = Instance.new("UIStroke")
        stroke.Thickness = CFG.BoxThickness
        stroke.Color = Color3.new(1, 1, 1)
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = box
        o.stroke = stroke

        -- 血条
        local hpBack = Instance.new("Frame")
        hpBack.AnchorPoint = Vector2.new(1, 0)
        hpBack.Position = UDim2.new(0, -1, 0, 0)
        hpBack.Size = UDim2.new(0, 3, 1, 0)
        hpBack.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
        hpBack.BackgroundTransparency = 0.15
        hpBack.BorderSizePixel = 0
        hpBack.Parent = box
        o.hpBack = hpBack

        local hpFill = Instance.new("Frame")
        hpFill.AnchorPoint = Vector2.new(0, 1)
        hpFill.Position = UDim2.new(0, 0, 1, 0)
        hpFill.Size = UDim2.new(1, 0, 1, 0)
        hpFill.BackgroundColor3 = Color3.fromRGB(80, 255, 80)
        hpFill.BorderSizePixel = 0
        hpFill.Parent = hpBack
        o.hpFill = hpFill

        -- 名字
        local name = Instance.new("TextLabel")
        name.AnchorPoint = Vector2.new(0.5, 1)
        name.Position = UDim2.new(0.5, 0, 0, -2)
        name.Size = UDim2.new(1, 20, 0, 14)
        name.BackgroundTransparency = 1
        name.Font = Enum.Font.GothamBold
        name.TextSize = 12
        name.TextColor3 = Color3.new(1, 1, 1)
        name.TextStrokeTransparency = 0
        name.TextStrokeColor3 = Color3.new(0, 0, 0)
        name.TextXAlignment = Enum.TextXAlignment.Center
        name.Parent = box
        o.name = name

        -- 3 行信息
        local line1 = Instance.new("TextLabel")
        line1.AnchorPoint = Vector2.new(0.5, 0)
        line1.Position = UDim2.new(0.5, 0, 1, 2)
        line1.Size = UDim2.new(2, 0, 0, 13)
        line1.BackgroundTransparency = 1
        line1.Font = Enum.Font.GothamBold
        line1.TextSize = 11
        line1.TextColor3 = Color3.fromRGB(255, 220, 100)
        line1.TextStrokeTransparency = 0
        line1.TextStrokeColor3 = Color3.new(0, 0, 0)
        line1.TextXAlignment = Enum.TextXAlignment.Center
        line1.Parent = box
        o.line1 = line1

        local line2 = Instance.new("TextLabel")
        line2.AnchorPoint = Vector2.new(0.5, 0)
        line2.Position = UDim2.new(0.5, 0, 1, 16)
        line2.Size = UDim2.new(2, 0, 0, 12)
        line2.BackgroundTransparency = 1
        line2.Font = Enum.Font.GothamMedium
        line2.TextSize = 10
        line2.TextColor3 = Color3.fromRGB(200, 200, 200)
        line2.TextStrokeTransparency = 0
        line2.TextStrokeColor3 = Color3.new(0, 0, 0)
        line2.TextXAlignment = Enum.TextXAlignment.Center
        line2.Parent = box
        o.line2 = line2

        local line3 = Instance.new("TextLabel")
        line3.AnchorPoint = Vector2.new(0.5, 0)
        line3.Position = UDim2.new(0.5, 0, 1, 28)
        line3.Size = UDim2.new(2, 0, 0, 12)
        line3.BackgroundTransparency = 1
        line3.Font = Enum.Font.GothamMedium
        line3.TextSize = 10
        line3.TextColor3 = Color3.fromRGB(150, 220, 255)
        line3.TextStrokeTransparency = 0
        line3.TextStrokeColor3 = Color3.new(0, 0, 0)
        line3.TextXAlignment = Enum.TextXAlignment.Center
        line3.Parent = box
        o.line3 = line3

        return o
    end

    local function destroyESP(o)
        if not o then return end
        if o.box and o.box.Parent then pcall(function() o.box:Destroy() end) end
        if o.tracer then pcall(function() o.tracer:Remove() end) end
    end

    local function hideESP(o)
        o.box.Visible = false
        if o.tracer then o.tracer.Visible = false end
    end

    -- ==================== 主循环 ====================
    RunService.RenderStepped:Connect(function()
        local list = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                table.insert(list, { char = plr.Character, plr = plr })
            end
        end

        local seen = {}
        for _, item in ipairs(list) do seen[item.char] = true end
        for char, o in pairs(ESP) do
            if not seen[char] or not char.Parent then
                destroyESP(o)
                ESP[char] = nil
            end
        end

        if not CFG.Enabled then
            for _, o in pairs(ESP) do hideESP(o) end
            return
        end

        local myChar = LocalPlayer.Character
        local myHrp  = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local viewport = Camera.ViewportSize

        for _, item in ipairs(list) do
            local char = item.char
            local plr  = item.plr

            if not ESP[char] then ESP[char] = createESP() end
            local o = ESP[char]

            local hum  = char:FindFirstChildOfClass("Humanoid")
            local hrp  = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            if not hum or not hrp or not head or hum.Health <= 0 then
                hideESP(o); continue
            end

            local dist = myHrp and (myHrp.Position - hrp.Position).Magnitude or 9999
            if dist > CFG.MaxDistance then hideESP(o); continue end

            local topPos, topOn = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
            local botPos, botOn = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.8, 0))
            if not topOn or not botOn then hideESP(o); continue end

            -- ★ 修复：去掉 < 10 像素的过滤，远处玩家也能显示
            local height = math.abs(botPos.Y - topPos.Y)
            if height < 1 then hideESP(o); continue end
            local width = math.max(height * 0.55, 4)
            local x = topPos.X - width / 2
            local y = topPos.Y

            local color = getColor(plr)

            -- 射线
            if CFG.ShowTracer then
                local fromX, fromY
                if CFG.TracerOrigin == "top" then
                    fromX, fromY = viewport.X / 2, 0
                elseif CFG.TracerOrigin == "bottom" then
                    fromX, fromY = viewport.X / 2, viewport.Y
                else
                    fromX, fromY = viewport.X / 2, viewport.Y / 2
                end
                o.tracer.From         = Vector2.new(fromX, fromY)
                o.tracer.To           = Vector2.new(topPos.X, topPos.Y)
                o.tracer.Color        = color
                o.tracer.Thickness    = CFG.TracerThickness
                o.tracer.Transparency = CFG.TracerTransparency
                o.tracer.Visible      = true
            else
                o.tracer.Visible = false
            end

            -- 方框
            o.box.Position = UDim2.fromOffset(x, y)
            o.box.Size     = UDim2.fromOffset(width, height)
            o.box.Visible  = CFG.ShowBox
            o.stroke.Color    = color
            o.stroke.Thickness = CFG.BoxThickness
            o.stroke.Transparency = CFG.ShowBox and 0 or 1

            -- 血条
            if CFG.ShowHealth then
                local ratio = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
                o.hpBack.Visible = true
                o.hpFill.Size = UDim2.new(1, 0, ratio, 0)
                if ratio > 0.6 then o.hpFill.BackgroundColor3 = Color3.fromRGB(80, 255, 80)
                elseif ratio > 0.3 then o.hpFill.BackgroundColor3 = Color3.fromRGB(255, 200, 60)
                else o.hpFill.BackgroundColor3 = Color3.fromRGB(255, 60, 60) end
            else
                o.hpBack.Visible = false
            end

            -- 名字
            if CFG.ShowName then
                o.name.Text = plr.DisplayName
                o.name.TextColor3 = color
                o.name.Visible = true
            else
                o.name.Visible = false
            end

            -- 第 1 行
            local row1 = {}
            local team, rank = getTeam(plr)
            if CFG.W_ShowRank then
                if team == "police" then
                    table.insert(row1, rank and ("警察·" .. rank) or "警察")
                elseif team == "syndicate" then
                    table.insert(row1, rank and ("帮派·" .. rank) or "帮派")
                else
                    table.insert(row1, "平民")
                end
            end
            if CFG.W_ShowWanted then
                local wanted = plr:GetAttribute("wantedLevel") or 0
                local stars  = plr:GetAttribute("stars") or 0
                if wanted > 0 then
                    local s = math.floor(stars)
                    local starStr = s > 0 and (" " .. string.rep("★", math.min(s, 5))) or ""
                    table.insert(row1, "通缉" .. math.floor(wanted) .. starStr)
                end
            end
            o.line1.Text = table.concat(row1, "  ·  ")
            o.line1.TextColor3 = color
            o.line1.Visible = CFG.W_ShowRank or CFG.W_ShowWanted

            -- 第 2 行
            local row2 = {}
            if CFG.W_ShowCash then
                local cash = plr:GetAttribute("cash")
                if type(cash) == "number" then
                    table.insert(row2, "$" .. fmtMoney(cash))
                end
            end
            table.insert(row2, string.format("%dm", math.floor(dist)))
            o.line2.Text = table.concat(row2, "  ·  ")
            o.line2.Visible = CFG.W_ShowCash

            -- 第 3 行
            local row3 = {}
            if CFG.W_ShowStates then
                if plr:GetAttribute("isDriving") then
                    local vt = plr:GetAttribute("vehicleType")
                    table.insert(row3, "驾驶·" .. (vt or "车"))
                end
                if plr:GetAttribute("aiming") then table.insert(row3, "瞄准") end
                if plr:GetAttribute("isTyping") then table.insert(row3, "打字") end
                if plr:GetAttribute("hasLootBag") then table.insert(row3, "带赃物") end
            end
            if #row3 > 0 then
                o.line3.Text = table.concat(row3, "  ·  ")
                o.line3.Visible = true
            else
                o.line3.Visible = false
            end
        end
    end)

    -- ============================================================
    -- 黑曜石 UI 控件
    -- ============================================================
    local espLeft  = Tabs.ESP:AddLeftGroupbox("ESP 主设置")
    local espRight = Tabs.ESP:AddRightGroupbox("显示内容")
    local espInfo  = Tabs.ESP:AddLeftGroupbox("Wanted 属性")
    local espTracer= Tabs.ESP:AddRightGroupbox("射线")

    -- 主开关
    espLeft:AddToggle("ESP_Enable", {
        Text = "启用 ESP",
        Default = false,
        Tooltip = "开启后才会绘制",
        Callback = function(v) CFG.Enabled = v end,
    })

    espLeft:AddSlider("ESP_MaxDist", {
        Text = "最大显示距离",
        Default = 5000,
        Min = 100,
        Max = 10000,
        Rounding = 0,
        Suffix = " studs",
        Callback = function(v) CFG.MaxDistance = v end,
    })

    -- 显示内容
    espRight:AddToggle("ESP_Box", {
        Text = "方框",
        Default = false,
        Callback = function(v) CFG.ShowBox = v end,
    })

    espRight:AddToggle("ESP_Name", {
        Text = "名字",
        Default = false,
        Callback = function(v) CFG.ShowName = v end,
    })

    espRight:AddToggle("ESP_Health", {
        Text = "血量条",
        Default = false,
        Callback = function(v) CFG.ShowHealth = v end,
    })

    espRight:AddSlider("ESP_BoxThick", {
        Text = "方框线条粗细",
        Default = 1,
        Min = 1,
        Max = 4,
        Rounding = 0,
        Callback = function(v)
            CFG.BoxThickness = v
            for _, o in pairs(ESP) do o.stroke.Thickness = v end
        end,
    })

    -- Wanted 属性
    espInfo:AddToggle("ESP_WRank", {
        Text = "显示阵营·等级",
        Default = false,
        Callback = function(v) CFG.W_ShowRank = v end,
    })

    espInfo:AddToggle("ESP_WWanted", {
        Text = "显示通缉星数",
        Default = false,
        Callback = function(v) CFG.W_ShowWanted = v end,
    })

    espInfo:AddToggle("ESP_WCash", {
        Text = "显示金钱 $",
        Default = false,
        Callback = function(v) CFG.W_ShowCash = v end,
    })

    espInfo:AddToggle("ESP_WStates", {
        Text = "显示状态",
        Default = false,
        Callback = function(v) CFG.W_ShowStates = v end,
    })

    -- 射线
    espTracer:AddToggle("ESP_Tracer", {
        Text = "显示射线",
        Default = false,
        Callback = function(v) CFG.ShowTracer = v end,
    })

    espTracer:AddDropdown("ESP_TracerOrigin", {
        Text = "射线起点",
        Values = { "屏幕底部", "屏幕中心", "屏幕顶部" },
        Default = "屏幕底部",
        Callback = function(v)
            if v == "屏幕底部" then CFG.TracerOrigin = "bottom"
            elseif v == "屏幕中心" then CFG.TracerOrigin = "center"
            else CFG.TracerOrigin = "top" end
        end,
    })

    espTracer:AddSlider("ESP_TracerThick", {
        Text = "射线粗细",
        Default = 1,
        Min = 1,
        Max = 5,
        Rounding = 0,
        Callback = function(v) CFG.TracerThickness = v end,
    })

    espTracer:AddSlider("ESP_TracerAlpha", {
        Text = "射线透明度",
        Default = 0.35,
        Min = 0,
        Max = 1,
        Rounding = 2,
        Callback = function(v) CFG.TracerTransparency = v end,
    })

    -- 玩家离开清理
    Players.PlayerRemoving:Connect(function(plr)
        if plr.Character and ESP[plr.Character] then
            destroyESP(ESP[plr.Character])
            ESP[plr.Character] = nil
        end
    end)
end
-- ==================== ESP2 页 ====================
local P_FONT_SIZE = 16
local P_FONT_NAME = Drawing.Fonts.Monospace
local P_MAX_DISTANCE = 1500
local P_BOX_THICKNESS = 1
local P_BOX_SCALE = 2.2

local P_Enabled = false
local P_DrawBox, P_DrawDistance, P_DrawName, P_DrawTracer, P_DrawHealth = false, false, false, false, false

local P_Objects = {}
local P_Initialized = false
local P_RenderConn = nil

local function P_WorldToScreen(worldPos)
    local sp, onScreen = Camera:WorldToViewportPoint(worldPos)
    if not onScreen then return nil end
    return Vector2.new(sp.X, sp.Y)
end

local function P_GetCharData(player)
    local char = player.Character
    if not char then return nil end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    local head = char:FindFirstChild("Head")
    if not humanoid or not root or not head then return nil end
    return char, humanoid, root, head
end

local function P_CreateObjects()
    local objs = {}
    objs.Box = Drawing.new("Square")
    objs.Box.Filled = false
    objs.Box.Transparency = 1
    objs.Name = Drawing.new("Text")
    objs.Name.Size = P_FONT_SIZE
    objs.Name.Center = true
    objs.Name.Outline = true
    objs.Name.Font = P_FONT_NAME
    objs.Distance = Drawing.new("Text")
    objs.Distance.Size = P_FONT_SIZE - 2
    objs.Distance.Center = true
    objs.Distance.Outline = true
    objs.Distance.Font = P_FONT_NAME
    objs.Health = Drawing.new("Text")
    objs.Health.Size = P_FONT_SIZE - 2
    objs.Health.Center = true
    objs.Health.Outline = true
    objs.Health.Font = P_FONT_NAME
    objs.Tracer = Drawing.new("Line")
    objs.Tracer.Thickness = 1
    objs.Tracer.Transparency = 0.5
    return objs
end

local function P_DestroyObjects(objs)
    if not objs then return end
    for _, obj in pairs(objs) do
        if obj and obj.Remove then pcall(function() obj:Remove() end) end
    end
end

local function P_UpdatePlayer(player, objs)
    if player == LocalPlayer then return end
    local char, humanoid, root, head = P_GetCharData(player)
    if not char or not humanoid or humanoid.Health <= 0 then
        for _, obj in pairs(objs) do obj.Visible = false end
        return
    end
    local distance = (Camera.CFrame.Position - root.Position).Magnitude
    if distance > P_MAX_DISTANCE then
        for _, obj in pairs(objs) do obj.Visible = false end
        return
    end
    local headScreen = P_WorldToScreen(head.Position + Vector3.new(0, 0.5, 0))
    local rootScreen = P_WorldToScreen(root.Position)
    if not headScreen or not rootScreen then
        for _, obj in pairs(objs) do obj.Visible = false end
        return
    end
    local height = math.abs(headScreen.Y - rootScreen.Y) * P_BOX_SCALE
    local width = height * 0.65
    height = math.max(height, 15)
    width = math.max(width, 10)
    local topLeft = Vector2.new(headScreen.X - width / 2, headScreen.Y - height * 0.2)
    local bottomRight = Vector2.new(headScreen.X + width / 2, topLeft.Y + height)

    if P_DrawBox then
        objs.Box.Visible = true
        objs.Box.Size = bottomRight - topLeft
        objs.Box.Position = topLeft
        objs.Box.Thickness = P_BOX_THICKNESS
        local hp = humanoid.Health / humanoid.MaxHealth
        if hp > 0.5 then objs.Box.Color = Color3.fromRGB(0, 255, 0)
        elseif hp > 0.25 then objs.Box.Color = Color3.fromRGB(255, 165, 0)
        else objs.Box.Color = Color3.fromRGB(255, 0, 0) end
    else objs.Box.Visible = false end

    if P_DrawName then
        objs.Name.Visible = true
        objs.Name.Text = player.Name
        objs.Name.Color = Color3.fromRGB(255, 255, 255)
        objs.Name.Position = Vector2.new(headScreen.X, topLeft.Y - P_FONT_SIZE - 2)
    else objs.Name.Visible = false end

    if P_DrawDistance then
        objs.Distance.Visible = true
        objs.Distance.Text = string.format("[%d m]", math.floor(distance))
        objs.Distance.Color = Color3.fromRGB(200, 200, 200)
        objs.Distance.Position = Vector2.new(headScreen.X, bottomRight.Y + 2)
    else objs.Distance.Visible = false end

    if P_DrawHealth then
        objs.Health.Visible = true
        objs.Health.Text = string.format("HP: %d/%d", math.floor(humanoid.Health), math.floor(humanoid.MaxHealth))
        objs.Health.Color = Color3.fromRGB(0, 255, 0)
        objs.Health.Position = Vector2.new(headScreen.X, bottomRight.Y + P_FONT_SIZE + 2)
    else objs.Health.Visible = false end

    if P_DrawTracer then
        objs.Tracer.Visible = true
        objs.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, 0)
        objs.Tracer.To = Vector2.new(headScreen.X, bottomRight.Y)
        objs.Tracer.Color = Color3.fromRGB(255, 255, 255)
    else objs.Tracer.Visible = false end
end

local function P_InitPlayer(player)
    if player == LocalPlayer then return end
    if P_Objects[player] then P_DestroyObjects(P_Objects[player]) end
    P_Objects[player] = P_CreateObjects()
end

local esp2Group = Tabs.ESPP:AddLeftGroupbox("ESP2 控制")

esp2Group:AddButton({
    Text = "🔧 初始化 ESP2 (必先点击)",
    Func = function()
        if P_Initialized then
            Library:Notify({Title = "提示", Text = "ESP2 已经初始化过了", Duration = 3})
            return
        end
        P_Initialized = true
        for _, player in ipairs(Players:GetPlayers()) do P_InitPlayer(player) end
        Players.PlayerAdded:Connect(P_InitPlayer)
        Players.PlayerRemoving:Connect(function(player)
            if P_Objects[player] then
                P_DestroyObjects(P_Objects[player])
                P_Objects[player] = nil
            end
        end)
        P_RenderConn = RunService.RenderStepped:Connect(function()
            if not P_Enabled then return end
            for player, objs in pairs(P_Objects) do
                if player.Parent then
                    pcall(P_UpdatePlayer, player, objs)
                else
                    P_DestroyObjects(objs)
                    P_Objects[player] = nil
                end
            end
        end)
        Library:Notify({Title = "成功", Text = "ESP2 初始化完成", Duration = 3})
    end,
})

esp2Group:AddToggle("ESP2_Master", {
    Text = "ESP2 总开关", Default = false,
    Callback = function(s)
        P_Enabled = s
        if not s then
            for _, objs in pairs(P_Objects) do
                for _, obj in pairs(objs) do obj.Visible = false end
            end
        end
    end,
})

esp2Group:AddToggle("ESP2_Box", { Text = "玩家方框", Default = false,
    Callback = function(s) P_DrawBox = s end })
esp2Group:AddToggle("ESP2_Name", { Text = "玩家名字", Default = false,
    Callback = function(s) P_DrawName = s end })
esp2Group:AddToggle("ESP2_Distance", { Text = "玩家距离", Default = false,
    Callback = function(s) P_DrawDistance = s end })
esp2Group:AddToggle("ESP2_Health", { Text = "生命值", Default = false,
    Callback = function(s) P_DrawHealth = s end })
esp2Group:AddToggle("ESP2_Tracer", { Text = "射线 (从屏幕顶部)", Default = false,
    Callback = function(s) P_DrawTracer = s end })

local esp2SetGroup = Tabs.ESPP:AddRightGroupbox("ESP2 参数")

esp2SetGroup:AddSlider("ESP2_MaxDist", {
    Text = "最大渲染距离",
    Default = 1500, Min = 500, Max = 5000, Rounding = 0,
    Callback = function(value) P_MAX_DISTANCE = value end,
})

esp2SetGroup:AddSlider("ESP2_BoxScale", {
    Text = "方框大小倍数",
    Default = 2.2, Min = 1.5, Max = 3.0, Rounding = 2,
    Callback = function(value) P_BOX_SCALE = value end,
})

esp2SetGroup:AddSlider("ESP2_BoxThick", {
    Text = "方框线条粗细",
    Default = 1, Min = 1, Max = 5, Rounding = 0,
    Callback = function(value) P_BOX_THICKNESS = value end,
})

-- ==================== ESP 物品页 ====================
local wbLeft = Tabs.wb:AddLeftGroupbox("变卖物")
local wbRight = Tabs.wb:AddRightGroupbox("枪械显示")

local function addItemESP(groupbox, toggleId, targetName, color, label)
    groupbox:AddToggle(toggleId, {
        Text = label,
        Default = false,
        Callback = function(state)
            if not state then return end
            for _, obj in ipairs(workspace:GetDescendants()) do
                if (obj:IsA("BasePart") or obj:IsA("Model")) and obj.Name == targetName then
                    if not obj:FindFirstChild("ESP_Highlight") then
                        local h = Instance.new("Highlight")
                        h.Name = "ESP_Highlight"
                        h.FillColor = color
                        h.OutlineColor = color
                        h.FillTransparency = 0.2
                        h.OutlineTransparency = 0.05
                        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        h.Parent = obj

                        local attachPart
                        if obj:IsA("BasePart") then
                            attachPart = obj
                        elseif obj:IsA("Model") then
                            attachPart = obj.PrimaryPart
                            if not attachPart then
                                for _, d in ipairs(obj:GetDescendants()) do
                                    if d:IsA("BasePart") then attachPart = d; break end
                                end
                            end
                        end

                        if attachPart then
                            local billboard = Instance.new("BillboardGui")
                            billboard.Name = "ESP_Tag"
                            billboard.Size = UDim2.new(0, 200, 0, 40)
                            billboard.StudsOffset = Vector3.new(0, 3, 0)
                            billboard.AlwaysOnTop = true
                            billboard.MaxDistance = 0
                            billboard.Adornee = attachPart
                            billboard.Parent = attachPart

                            local nameLbl = Instance.new("TextLabel")
                            nameLbl.Size = UDim2.new(1, 0, 0.5, 0)
                            nameLbl.BackgroundTransparency = 1
                            nameLbl.Text = label
                            nameLbl.TextColor3 = color
                            nameLbl.TextScaled = true
                            nameLbl.Font = Enum.Font.GothamBold
                            nameLbl.TextStrokeTransparency = 0.3
                            nameLbl.Parent = billboard

                            local distLbl = Instance.new("TextLabel")
                            distLbl.Size = UDim2.new(1, 0, 0.5, 0)
                            distLbl.Position = UDim2.new(0, 0, 0.5, 0)
                            distLbl.BackgroundTransparency = 1
                            distLbl.Text = "--m"
                            distLbl.TextColor3 = Color3.new(1, 1, 1)
                            distLbl.TextScaled = true
                            distLbl.Font = Enum.Font.GothamBold
                            distLbl.TextStrokeTransparency = 0.3
                            distLbl.Parent = billboard

                            task.spawn(function()
                                while distLbl.Parent do
                                    local char = LocalPlayer.Character
                                    local root = char and char:FindFirstChild("HumanoidRootPart")
                                    if root and attachPart.Parent then
                                        local d = (root.Position - attachPart.Position).Magnitude
                                        distLbl.Text = string.format("%.1fm", d)
                                    end
                                    task.wait(0.2)
                                end
                            end)
                        end
                    end
                end
            end
        end,
    })
end

addItemESP(wbLeft, "Item_MoneyPrinter", "MoneyPrinter", Color3.new(0, 0.8, 0.2), " 印钞机检测")
addItemESP(wbLeft, "Item_GoldBar", "Gold Bar", Color3.new(1, 0.8, 0), " 金块")
addItemESP(wbLeft, "Item_Bitcoin", "Bitcoin", Color3.new(1, 0.6, 0), "₿ BTC")
addItemESP(wbLeft, "Item_Sapphire", "Sapphire", Color3.new(0.6, 0, 1), " 紫宝石")
addItemESP(wbLeft, "Item_SafeDoor", "SafeDoor", Color3.new(1, 0.7, 0), " 保险箱")
addItemESP(wbLeft, "Item_Ruby", "Ruby", Color3.new(1, 0, 0), " 红宝石")
addItemESP(wbLeft, "Item_RubyRing", "Ruby Ring", Color3.new(1, 0, 0), " 红宝石戒指")
addItemESP(wbLeft, "Item_GPU", "GPU", Color3.new(0, 0.8, 1), " GPU")
addItemESP(wbLeft, "Item_MilitaryChest", "MilitaryChest", Color3.new(0.3, 0.5, 0.2), "军需箱")
addItemESP(wbLeft, "Item_Amethyst", "Amethyst Ring", Color3.new(0.7, 0.2, 1), " 紫水晶")

addItemESP(wbRight, "Item_AK47", "AK-47", Color3.new(1, 0.2, 0), " AK47")
addItemESP(wbRight, "Item_AUG", "AUG A1", Color3.new(0.6, 0.2, 1), " AUG A1")
addItemESP(wbRight, "Item_AWM", "AWM", Color3.new(0.3, 0.3, 0.3), " AWM")
addItemESP(wbRight, "Item_M4A1", "M4A1", Color3.new(0, 0.5, 1), " M4A1")
addItemESP(wbRight, "Item_RPG", "RPG-7", Color3.new(1, 0.5, 0), " RPG")
addItemESP(wbRight, "Item_ARX160", "ARX-160", Color3.new(0.2, 0.5, 1), " ARX-160")

wbRight:AddToggle("Item_CargoCard", {
    Text = "货物卡", Default = false,
    Callback = function(state)
        if not state then return end
        local cc = workspace.Local and workspace.Local:FindFirstChild("Tools")
        cc = cc and cc:FindFirstChild("Cargo Card")
        if cc and not cc:FindFirstChild("ESP_Highlight") then
            local h = Instance.new("Highlight")
            h.Name = "ESP_Highlight"
            h.FillColor = Color3.new(0.2, 0.4, 1)
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Parent = cc
        end
    end,
})

-- ============================================
local function SetupFarmFull()
    local Players           = game:GetService("Players")
    local RunService        = game:GetService("RunService")
    local TweenService      = game:GetService("TweenService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer       = Players.LocalPlayer

    if not Tabs or not Tabs.lc then
        warn("[农场] Tabs.lc 不存在")
        return
    end

    -- ========================================
    local Network, ClientPlayers, ClientTools, ClientGizmos, ClientProps
    local fireServer, invokeServer

    local ok = pcall(function()
        local DevvFolder = ReplicatedStorage:FindFirstChild("Devv") or ReplicatedStorage:FindFirstChild("devv")
        if not DevvFolder then error("Devv 不存在") end
        local DevvModule = require(DevvFolder)
        if type(DevvModule.load) ~= "function" then error("Devv.load 异常") end
        local load = DevvModule.load
        Network       = load("Network")
        ClientPlayers = load("ClientPlayers")
        ClientTools   = require(ReplicatedStorage.Client.Wanted.Modules.ClientTools)
        ClientGizmos  = require(ReplicatedStorage.Client.Wanted.Modules.ClientGizmos)
        ClientProps   = require(ReplicatedStorage.Client.Wanted.Modules.ClientProps)
        fireServer    = Network.FireServer
        invokeServer  = Network.InvokeServer
    end)

    if not ok then
        warn("[农场] Wanted 模块加载失败，功能不可用")
        Library:Notify({ Title = "农场", Text = "Wanted 模块加载失败", Duration = 6 })
        return
    end

    -- ========================================
    local GIZMO_NAME_MAP = {
        ["GasStationSafe"] = "加油站保险箱",
        ["ATM"]            = "ATM 机",
        ["Register"]       = "收银机",
        ["Lootable"]       = "可搜刮物品",
        ["WorldItem"]      = "世界物品",
        ["WorldBag"]       = "世界背包",
        ["MainCashPile"]   = "主钱堆",
        ["CashPallet"]     = "现金托盘",
        ["Cash"]           = "现金",
        ["MilitaryChest"]  = "军事箱",
        ["PelicanCase"]    = "箱",
        ["WorldSafe"]      = "世界保险箱",
        ["PC Block"]       = "PC机箱",
        ["WorldItemSpawn"] = "物品刷新点",
        ["Break Glass"]    = "电锯打玻璃",
        ["AutoBreakJewel"] = "自动打玻璃（无需电锯）", -- ⭐ 新加
    }

    -- ========================================
    -- 工具函数
    -- ========================================
    local function getChar() return LocalPlayer.Character end
    local function getHRP()
        local c = getChar()
        return c and c:FindFirstChild("HumanoidRootPart")
    end
    local function getHum()
        local c = getChar()
        return c and c:FindFirstChildOfClass("Humanoid")
    end

    local function getGizmos(hrp)
        local list = {}
        if not ClientGizmos then return list end
        local ok2, a, b = pcall(debug.getupvalue, ClientGizmos.Get, 1)
        local source = type(a) == "table" and a or (type(b) == "table" and b or nil)
        if not ok2 or not source then return list end
        for k, v in pairs(source) do
            if k and type(v) == "table" and v.position then
                v.objectId = v.objectId or k
                v.dist = hrp and (hrp.Position - v.position).Magnitude or math.huge
                table.insert(list, v)
            end
        end
        table.sort(list, function(a, b) return a.dist < b.dist end)
        return list
    end

    local function isCash(g)
        if type(g) ~= "table" then return false end
        if g.isCurrency == true then return true end
        local t = g.gizmoType
        return t == "Cash" or t == "CashPallet" or t == "MainCashPile"
    end

    local function getCashLeft(g)
        if type(g) ~= "table" then return nil end
        if type(g.cashLeft) == "number" then return g.cashLeft end
        if g.gizmoState and type(g.gizmoState.amount) == "number" then
            return g.gizmoState.amount
        end
        return nil
    end

    local function canInteract(g)
        if type(g) ~= "table" or not g.gizmoType then return false end
        local gs = g.gizmoState
        if gs and (gs.broken or gs.searched or gs.robbed or gs.used or gs.isDestroyed) then
            return false
        end
        if g.broken or g.searched or g.robbed or g.isCollected then return false end
        if isCash(g) then
            local left = getCashLeft(g)
            if left ~= nil and left <= 0 then return false end
            return g.objectId ~= nil
        end
        if g.gizmoType == "ATM" or g.gizmoType == "Register" then
            return g.position ~= nil
        end
        if g.gizmoType == "WorldSafe" or g.gizmoType == "GasStationSafe" then
            return g.objectId ~= nil
        end
        if g.gizmoType == "PC Block" then
            return g.objectId ~= nil
        end
        if type(g.AttemptCollect) == "function" or type(g.Interact) == "function" then
            return true
        end
        return false
    end

    local function interact(g)
        if type(g) ~= "table" then return false end
        local t = g.gizmoType
        if t == "ATM" or t == "Register" then
            local CP = ClientPlayers and ClientPlayers.Get()
            if CP and g.position then
                pcall(function() CP:Melee(g.position) end)
                return true
            end
            return false
        end
        if t == "WorldSafe" or t == "GasStationSafe" then
            if g.objectId then
                fireServer("gizmoInteraction", g.objectId, "OpenSafe")
                return true
            end
            return false
        end
        if t == "PC Block" then
            if g.objectId then
                fireServer("gizmoInteraction", g.objectId, "Search")
                return true
            end
            return false
        end
        if isCash(g) then
            if not g.objectId then return false end
            local count = (t == "CashPallet" or t == "MainCashPile") and 10 or 1
            local ids = table.create(count, g.objectId)
            pcall(invokeServer, "collectCurrency", ids)
            return true
        end
        if type(g.AttemptCollect) == "function" then
            pcall(g.AttemptCollect, g); return true
        end
        if type(g.Interact) == "function" then
            pcall(g.Interact, g); return true
        end
        return false
    end

    local BUZZSAW_NAME = "Buzzsaw"
    local function findBuzzsaw()
        if not ClientTools then return nil end
        local ok2, items = pcall(ClientTools.GetItems)
        if not ok2 or type(items) ~= "table" then return nil end
        for _, category in pairs(items) do
            if type(category) == "table" then
                for guid, data in pairs(category) do
                    if data and (data.name == BUZZSAW_NAME or data.isBuzzSaw) then
                        return { guid = guid, data = data }
                    end
                end
            end
        end
        return nil
    end

    local function equipBuzzsaw()
        local saw = findBuzzsaw()
        if not saw then return false end
        fireServer("equip", saw.guid)
        local CP = ClientPlayers and ClientPlayers.Get()
        if CP then
            pcall(function()
                if setthreadidentity then setthreadidentity(2) end
                CP:SetEquipped({ toolId = saw.guid, toolState = true })
                if setthreadidentity then setthreadidentity(8) end
            end)
        end
        return true
    end

    local function findJewelCase(hrp, maxDist)
        if not ClientProps or type(ClientProps.worldPropsById) ~= "table" then return nil end
        local best, bestD = nil, maxDist or 10
        for _, prop in pairs(ClientProps.worldPropsById) do
            if type(prop) == "table" and prop.name == "JewelSpawn" and not prop.isShattered then
                local pos = (prop.GetPosition and prop:GetPosition())
                    or (prop.model and prop.model.PrimaryPart and prop.model.PrimaryPart.Position)
                if pos then
                    local d = (hrp.Position - pos).Magnitude
                    if d < bestD then bestD = d; best = prop end
                end
            end
        end
        return best, bestD
    end

    local function breakGlass(hrp)
        local jewel = findJewelCase(hrp, 12)
        if not jewel then return false end
        equipBuzzsaw()
        local CP = ClientPlayers and ClientPlayers.Get()
        if not CP then return false end
        local pos = (jewel.GetPosition and jewel:GetPosition())
            or (jewel.model and jewel.model.PrimaryPart and jewel.model.PrimaryPart.Position)
        if pos then
            pcall(function() CP:Melee(pos) end)
            return true
        end
        return false
    end

    -- ⭐ 新增：自动远程打玻璃（无需电锯，使用远程名 breakJewelCase）
    local lastAutoBreakTime = 0
    local function tryAutoBreakJewel()
        local now = tick()
        if now - lastAutoBreakTime < 0.5 then return end -- 防止请求过快

        local myChar = LocalPlayer.Character
        if not myChar then return end
        local myHRP = myChar:FindFirstChild("HumanoidRootPart")
        if not myHRP then return end

        if not ClientProps or type(ClientProps.worldPropsById) ~= "table" then return end

        local bestGuid = nil
        local bestDist = math.huge

        for guid, prop in pairs(ClientProps.worldPropsById) do
            if type(prop) == "table" and prop.name == "JewelSpawn" and not prop.isShattered then
                local pos = (prop.GetPosition and prop:GetPosition())
                    or (prop.model and prop.model.PrimaryPart and prop.model.PrimaryPart.Position)
                if pos then
                    local d = (myHRP.Position - pos).Magnitude
                    if d < bestDist then
                        bestDist = d
                        bestGuid = guid
                    end
                end
            end
        end

        if bestGuid then
            lastAutoBreakTime = now
            pcall(function()
                fireServer("breakJewelCase", bestGuid)
            end)
            print("[自动打玻璃] 已远程打破最近玻璃柜，距离: " .. math.floor(bestDist) .. " 格")
        end
    end

    -- ========================================
    -- 配置
    -- ========================================
    local FarmConfig = {
        Enabled = false,
        Range   = 10,
        Options = {},
    }

    local AutoFarmConfig = {
        Enabled = false,
        Options = {
            "GasStationSafe", "ATM", "Register", "Lootable", "WorldItem",
            "WorldBag", "MainCashPile", "CashPallet", "Cash", "MilitaryChest",
            "PelicanCase", "WorldSafe", "PC Block", "WorldItemSpawn", "AutoBreakJewel",
        },
        SellPos = Vector3.new(-2826, 37, 1738),
        BagFullThreshold = 0.8,
    }

    local FARM_SPOTS = {
        CFrame.new(-616.021240234375, 42.37424087524414, -2855.274169921875),
        CFrame.new(-517.3259887695312, 65.89241027832031, -2836.2841796875),
        CFrame.new(-571.81005859375, 42.467185974121094, -2864.800048828125),
        CFrame.new(-386.13,   617.44, -1193.07),
        CFrame.new(-3139,     36,      1638),
        CFrame.new(212,       39.7,   -2917.9),
        CFrame.new(-1677.8,   181,     3336.4),
        CFrame.new(-490.5,    128,    -1677.2),
        CFrame.new(-940.7,    73.9,   -1541.6),
        CFrame.new(-484.2,    44.1,   -1956.6),
        CFrame.new(1873.72,   171.63,  -537.64),
        CFrame.new(-1394.89,  272.13,   3204.58),
        CFrame.new(-1389.94,  272.13,   3188.34),
        CFrame.new(-3185.39,  36.72,    1715.80),
    }

    local function matchesOption(g, options)
        for _, opt in ipairs(options) do
            if opt == g.gizmoType then return true end
            if opt == "Break Glass" and g.isJewelry then return true end
        end
        return false
    end

    local function tweenTo(hrp, duration, targetCF)
        if not hrp or not hrp.Parent then return end
        if not FarmConfig.Enabled and not AutoFarmConfig.Enabled then return end

        local tw = TweenService:Create(
            hrp,
            TweenInfo.new(duration, Enum.EasingStyle.Linear),
            { CFrame = targetCF }
        )
        tw:Play()

        while tw.PlaybackState == Enum.PlaybackState.Playing do
            if not FarmConfig.Enabled and not AutoFarmConfig.Enabled then
                tw:Cancel()
                return
            end
            task.wait(0.05)
        end
    end

    -- ========================================
    -- 农场光环 主循环
    -- ========================================
    local function tickFarmAura()
        local hrp = getHRP()
        if not hrp then return end

        -- ⭐ 检查是否开启自动打玻璃
        if table.find(FarmConfig.Options, "AutoBreakJewel") then
            tryAutoBreakJewel()
        end

        local hasBuzz = findBuzzsaw() ~= nil
        for _, opt in ipairs(FarmConfig.Options) do
            if opt == "Break Glass" and hasBuzz then
                breakGlass(hrp)
                break
            end
        end

        local gizmos = getGizmos(hrp)
        local cashList, otherList = {}, {}
        for _, g in ipairs(gizmos) do
            if g.dist < FarmConfig.Range and canInteract(g) and matchesOption(g, FarmConfig.Options) then
                if isCash(g) then
                    table.insert(cashList, g)
                else
                    table.insert(otherList, g)
                end
            end
        end
        for i = 1, #cashList do interact(cashList[i]) end
        table.sort(otherList, function(a, b) return a.dist < b.dist end)
        for i = 1, math.min(3, #otherList) do interact(otherList[i]) end
    end

    task.spawn(function()
        while true do
            if FarmConfig.Enabled then
                pcall(tickFarmAura)
            end
            task.wait(0.03)
        end
    end)

    -- ========================================
    -- 背包 / 出售
    -- ========================================
    local function getBagFullPercent()
        local ok2, data = pcall(function()
            return require(ReplicatedStorage.Devv).load("ClientData").Get()
        end)
        if not ok2 or type(data) ~= "table" or type(data.bag) ~= "table" then return 0 end

        local totalWeight = 0
        if type(data.bag.contents) == "table" then
            local Objects = require(ReplicatedStorage.Shared.Wanted.Indicies.Objects)
            for _, itemName in pairs(data.bag.contents) do
                if type(itemName) == "string" then
                    local w = Objects.GetDataProperty(itemName, "weight")
                    if type(w) == "number" then totalWeight += w end
                end
            end
        end

        local UpgradeUtil = require(ReplicatedStorage.Shared.Wanted.Modules.UpgradeUtil)
        local cap = UpgradeUtil.GetBagCapacity()
        if type(cap) ~= "number" or cap <= 0 then
            cap = type(data.bag.capacity) == "number" and data.bag.capacity or 1
        end
        return totalWeight / cap
    end

    local function isBagFull(threshold)
        threshold = threshold or 0.8
        if LocalPlayer:GetAttribute("isBagFull") then return true end
        if not LocalPlayer:GetAttribute("hasLootBag") then return false end
        return getBagFullPercent() >= threshold
    end

    local function sellLoot()
        local hrp = getHRP()
        if not hrp then return false end
        tweenTo(hrp, 1, hrp.CFrame + Vector3.new(0, 150, 0))
        if not AutoFarmConfig.Enabled then return true end
        hrp = getHRP()
        if not hrp then return true end
        local dest = Vector3.new(AutoFarmConfig.SellPos.X, hrp.Position.Y, AutoFarmConfig.SellPos.Z)
        tweenTo(hrp, (hrp.Position - dest).Magnitude / 150, CFrame.new(dest))
        if not AutoFarmConfig.Enabled then return true end
        hrp = getHRP()
        if not hrp then return true end
        tweenTo(hrp, 3, CFrame.new(AutoFarmConfig.SellPos))
        if not AutoFarmConfig.Enabled then return true end
        pcall(invokeServer, "sellLoot", "Ofy")
        return true
    end

    local autoFarmRunning = false
    local currentSpotIndex = 1

    local function startAutoFarm()
        if autoFarmRunning then return end
        autoFarmRunning = true
        task.spawn(function()
            while AutoFarmConfig.Enabled do
                pcall(function()
                    local hrp = getHRP()
                    if not hrp or not getHum() then return end

                    if isBagFull(AutoFarmConfig.BagFullThreshold) then
                        sellLoot()
                        return
                    end

                    -- ⭐ 检查是否开启自动打玻璃
                    if table.find(AutoFarmConfig.Options, "AutoBreakJewel") then
                        tryAutoBreakJewel()
                    end

                    local spot = FARM_SPOTS[currentSpotIndex]
                    currentSpotIndex = currentSpotIndex + 1
                    if currentSpotIndex > #FARM_SPOTS then
                        currentSpotIndex = 1
                    end

                    local dist = (hrp.Position - spot.Position).Magnitude
                    tweenTo(hrp, math.max(dist / 100, 0.3), spot)
                    if not AutoFarmConfig.Enabled then return end

                    local hasBuzz = findBuzzsaw() ~= nil
                    local gizmos = getGizmos(getHRP())
                    local targets = {}
                    for _, g in ipairs(gizmos) do
                        if canInteract(g) and matchesOption(g, AutoFarmConfig.Options) then
                            table.insert(targets, g)
                        end
                    end
                    table.sort(targets, function(a, b) return a.dist < b.dist end)

                    for _, g in ipairs(targets) do
                        if not AutoFarmConfig.Enabled then return end
                        if isBagFull(AutoFarmConfig.BagFullThreshold) then sellLoot(); return end

                        hrp = getHRP()
                        if not hrp then return end
                        local targetCF = g.cframe and (g.cframe * CFrame.new(0, 1, -1)) or CFrame.new(g.position)
                        tweenTo(hrp, math.max((hrp.Position - targetCF.Position).Magnitude / 60, 0.05), targetCF)

                        if g.isJewelry and hasBuzz then
                            breakGlass(hrp)
                            task.wait(0.35)
                        end
                        interact(g)

                        local waitTime = (g.gizmoType == "ATM" or g.gizmoType == "Register") and 2.5 or 0.6
                        task.wait(waitTime)
                    end
                end)
                task.wait(0.1)
            end
            autoFarmRunning = false
        end)
    end

    -- ========================================
    -- UI：Obsidian 格式
    -- ========================================
    local lcLeft  = Tabs.lc:AddLeftGroupbox("农场光环")
    local lcRight = Tabs.lc:AddRightGroupbox("交互类型")
    local lcAuto  = Tabs.lc:AddRightGroupbox("自动农场")

    -- 农场光环主开关
    lcLeft:AddToggle("FarmAura_Enable", {
        Text = "开启农场光环",
        Default = false,
        Tooltip = "开启后自动交互范围内的指定目标",
        Callback = function(v) FarmConfig.Enabled = v end,
    })

    lcLeft:AddSlider("FarmAura_Range", {
        Text = "触发距离",
        Default = 10,
        Min = 5,
        Max = 50,
        Rounding = 0,
        Suffix = " 格",
        Callback = function(v) FarmConfig.Range = v end,
    })

    -- 交互类型（含鹈鹕箱、PC 方块、自动打玻璃）
    local optionListFarm = {
        "GasStationSafe", "ATM", "Register", "Lootable", "WorldItem",
        "WorldBag", "MainCashPile", "CashPallet", "Cash", "MilitaryChest",
        "PelicanCase", "WorldSafe", "PC Block", "WorldItemSpawn", "AutoBreakJewel", -- ⭐ 自动打玻璃在这里！
        "Break Glass",
    }
    for _, opt in ipairs(optionListFarm) do
        lcRight:AddToggle("Farm_" .. opt:gsub("[^%w]", "_"), {
            Text = GIZMO_NAME_MAP[opt] or opt,
            Default = (opt == "AutoBreakJewel"), -- 默认开启自动打玻璃
            Callback = function(v)
                if v then
                    if not table.find(FarmConfig.Options, opt) then
                        table.insert(FarmConfig.Options, opt)
                    end
                    if not table.find(AutoFarmConfig.Options, opt) then
                        table.insert(AutoFarmConfig.Options, opt)
                    end
                else
                    for i = #FarmConfig.Options, 1, -1 do
                        if FarmConfig.Options[i] == opt then
                            table.remove(FarmConfig.Options, i)
                        end
                    end
                    for i = #AutoFarmConfig.Options, 1, -1 do
                        if AutoFarmConfig.Options[i] == opt then
                            table.remove(AutoFarmConfig.Options, i)
                        end
                    end
                end
            end,
        })
    end

    -- 自动农场
    lcAuto:AddToggle("AutoFarm_Enable", {
        Text = "开启自动农场",
        Default = false,
        Tooltip = "自动跑图捡东西，背包满自动出售",
        Callback = function(v)
            AutoFarmConfig.Enabled = v
            if v then startAutoFarm() else stopAutoFarm() end
        end,
    })

    lcAuto:AddSlider("AutoFarm_BagThreshold", {
        Text = "背包出售阈值",
        Default = 0.8,
        Min = 0.5,
        Max = 1,
        Rounding = 2,
        Callback = function(v) AutoFarmConfig.BagFullThreshold = v end,
    })
end

local farmOk, farmErr = pcall(SetupFarmFull)
if not farmOk then
    warn("[自动化农场] 初始化失败: " .. tostring(farmErr))
end
-- ==================== 删除页 ====================
local qqGroup = Tabs.qq:AddLeftGroupbox("删除环境物")

qqGroup:AddButton({
    Text = "删除炮台",
    Func = function()
        local l = workspace:FindFirstChild("Local")
        if l then
            local g = l:FindFirstChild("Gizmos")
            if g then
                local t = g:FindFirstChild("Turret")
                if t then t:Destroy(); print("已删除炮台") end
            end
        end
    end,
})

qqGroup:AddButton({
    Text = "删除红外线",
    Func = function()
        local p = workspace:FindFirstChild("Props")
        if p then
            if p:FindFirstChild("Laser") then p.Laser:Destroy() end
            if p:FindFirstChild("LaserAssembly") then p.LaserAssembly:Destroy() end
        end
    end,
})

qqGroup:AddButton({
    Text = "删除红色屏障",
    Func = function()
        local p = workspace:FindFirstChild("Props")
        if p and p:FindFirstChild("LaserForcefield") then p.LaserForcefield:Destroy() end
    end,
})

-- ==================== 娱乐功能 ====================
local rsaoGroup = Tabs.rsao:AddLeftGroupbox("娱乐功能+环境+创造魔法")

-- ==================== 烈焰战士（真实函数名 replicatePlayerProperty） ====================
local burningActive   = false
local burningInterval = 0.2

rsaoGroup:AddToggle("Burning", {
    Text = " 烈焰战士",
    Default = false,
    Tooltip = "开启后循环维持自身的燃烧状态",
    Callback = function(state)
        burningActive = state

        if not state then return end

        task.spawn(function()
            local ReplicatedStorage = game:GetService("ReplicatedStorage")

            local DevvFolder = ReplicatedStorage:FindFirstChild("Devv")
                or ReplicatedStorage:FindFirstChild("devv")
            if not DevvFolder then
                burningActive = false
                return
            end

            local DevvModule = require(DevvFolder)
            local Network    = DevvModule.load("Network")
            local FireServer = Network.FireServer

            local BURNING_ACTION = "replicatePlayerProperty"

            while burningActive do
                pcall(function()
                    FireServer(BURNING_ACTION, "burning", true)
                end)
                task.wait(burningInterval)
            end
        end)
    end,
})

rsaoGroup:AddSlider("Burning_Interval", {
    Text = "燃烧间隔",
    Desc = "每次发送燃烧请求后的等待时间",
    Default = 0.2,
    Min = 0.05,
    Max = 2,
    Rounding = 2,
    Suffix = " 秒",
    Callback = function(v)
        burningInterval = tonumber(v) or 0.2
    end,
})
rsaoGroup:AddButton({
    Text = "刷印钞机",
    Func = function()
        LocalPlayer:Kick("给我重进吧，老弟")
    end,
})

rsaoGroup:AddButton({
    Text = "天黑1",
    Func = function()
        local Lighting = game:GetService("Lighting")
        task.spawn(function()
            while task.wait(0.3) do
                Lighting.ClockTime = 2
                Lighting.Brightness = 0.45
                Lighting.Ambient = Color3.new(0.18, 0.18, 0.25)
                Lighting.OutdoorAmbient = Color3.new(0.16, 0.16, 0.22)
                Lighting.GlobalShadows = true
                local skybox = Lighting:FindFirstChild("Realistic Skybox")
                if skybox then
                    skybox.TimeOfDay = 0.15
                    skybox.StarsVisible = true
                    skybox.MoonBrightness = 1.0
                    skybox.SunBrightness = 0
                end
            end
        end)
    end,
})

rsaoGroup:AddButton({
    Text = "天黑2",
    Func = function()
        local Lighting = game:GetService("Lighting")
        Lighting.ClockTime = 2
        Lighting.Brightness = 0.35
        Lighting.Ambient = Color3.new(0.12, 0.12, 0.18)
        Lighting.OutdoorAmbient = Color3.new(0.10, 0.10, 0.15)
        Lighting.GlobalShadows = true
        local skybox = Lighting:FindFirstChild("Realistic Skybox")
        if skybox then
            skybox.TimeOfDay = 0.15
            skybox.StarsVisible = true
            skybox.MoonBrightness = 1.0
            skybox.SunBrightness = 0
        end
    end,
})

-- ==================== 娱乐功能：外部脚本面板（右栏） ====================
local rsaoExternal = Tabs.rsao:AddRightGroupbox("环境、大肥鱼")

rsaoExternal:AddButton({
    Text = "创造与魔法",
    Tooltip = "加载创造与魔法",
    Func = function()
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/ggsq1741-debug/Saint-Orry/refs/heads/main/3.lua"))()
        end)
    end,
})

rsaoExternal:AddButton({
    Text = "天气",
    Tooltip = "通缉天气",
    Func = function()
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/ggsq1741-debug/Saint-Orry/refs/heads/main/%E9%80%9A%E7%BC%89%E5%A4%A9%E6%B0%94.lua"))()
        end)
    end,
})
rsaoExternal:AddButton({
    Text = "大肥鱼小宠物",
    Tooltip = "DeepSeek",
    Func = function()
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/ggsq1741-debug/cQ/refs/heads/main/%E5%8A%A8%E7%94%BB%E5%BC%B9%E8%B7%B3.lua"))()
        end)
    end,
})
-- ==================== 购买页（纯开关版） ====================
do
    local RS = game:GetService("ReplicatedStorage")
    local LP = game:GetService("Players").LocalPlayer

    local SHOP = { Selling = false, BuyingC4 = false, Refilling = false, ChiefSell = false, ChiefStreak = 0 }

    local function getNet()
        local df = RS:FindFirstChild("Devv") or RS:FindFirstChild("devv")
        if not df then return nil end
        local ok, mod = pcall(require, df)
        if not ok or not mod then return nil end
        local ok2, net = pcall(function() return mod.load("Network") end)
        if not ok2 then return nil end
        return net
    end

    -- 循环出售（0.1 秒一次）
    task.spawn(function()
        local last = 0
        while true do
            task.wait(0.05)
            if SHOP.Selling then
                local now = tick()
                if now - last >= 0.1 then
                    last = now
                    local Net = getNet()
                    if Net then
                        local ok, err = pcall(function()
                            local c = LP.Character
                            local h = c and c:FindFirstChild("HumanoidRootPart")
                            if h and (h.Position - Vector3.new(-2826, 37, 1738)).Magnitude <= 150 then
                                Net.InvokeServer("sellLoot", "Ofy")
                            end
                        end)
                        if not ok then
                            SHOP.Selling = false
                            Library:Notify("出售出错：" .. tostring(err), 8)
                        end
                    end
                end
            end
        end
    end)

    -- 循环买 C4（1 秒一次）
    task.spawn(function()
        local acc = 0
        while true do
            local dt = task.wait(0.05)
            if SHOP.BuyingC4 then
                acc = acc + dt
                if acc >= 1.0 then
                    acc = 0
                    local Net = getNet()
                    if Net then
                        local ok, err = pcall(function()
                            Net.InvokeServer("purchaseAmmo", {
                                itemName       = "C4",
                                itemType       = "Ammo",
                                ammoToBuyIndex = 1,
                                categoryName   = "Explosives",
                                shopName       = "Guns",
                            })
                        end)
                        if not ok then
                            SHOP.BuyingC4 = false
                            Library:Notify("购买出错：" .. tostring(err), 10)
                        end
                    end
                end
            else
                acc = 0
            end
        end
    end)

    -- 循环补弹（0.1 秒一次）
    task.spawn(function()
        local acc = 0
        while true do
            local dt = task.wait(0.05)
            if SHOP.Refilling then
                acc = acc + dt
                if acc >= 0.1 then
                    acc = 0
                    local Net = getNet()
                    if Net then
                        local ok, err = pcall(function()
                            Net.InvokeServer("purchaseAmmo", { refillAll = true })
                        end)
                        if not ok then
                            SHOP.Refilling = false
                            Library:Notify("补弹出错：" .. tostring(err), 10)
                        end
                    end
                end
            else
                acc = 0
            end
        end
    end)

    -- 快速出售 Chief（固定 0.01s，Net 缓存）
    task.spawn(function()
        local Net = nil
        while true do
            if SHOP.ChiefSell then
                Net = Net or getNet()
                if Net then
                    local ok, res = pcall(function()
                        return Net.InvokeServer("sellLoot", "Chief")
                    end)
                    if ok then
                        SHOP.ChiefStreak = 0
                    else
                        SHOP.ChiefStreak = (SHOP.ChiefStreak or 0) + 1
                        if SHOP.ChiefStreak == 1 then Library:Notify("Chief 出售出错：" .. tostring(res), 4) end
                        if SHOP.ChiefStreak >= 8 then
                            SHOP.ChiefSell = false
                            SHOP.ChiefStreak = 0
                            Library:Notify("Chief 出售：连续出错 8 次，已停", 4)
                        end
                        Net = nil
                    end
                    task.wait(0.01)
                else
                    task.wait(0.2)
                end
            else
                task.wait(0.1)
            end
        end
    end)

    local gmGroup = Tabs.gm:AddLeftGroupbox("购买（需在建筑范围内）")

    gmGroup:AddToggle("Shop_SellLoop", {
        Text = "奥菲当铺循环出售",
        Default = false,
        Callback = function(v) SHOP.Selling = v end,
    })

    gmGroup:AddToggle("Shop_C4Loop", {
        Text = "循环购买 C4（250元）",
        Default = false,        
        Callback = function(v) SHOP.BuyingC4 = v end,
    })

    gmGroup:AddToggle("Shop_Refill", {
        Text = "循环补充弹药",
        Default = false,
        Callback = function(v) SHOP.Refilling = v end,
    })

    gmGroup:AddToggle("Shop_ChiefSell", {
        Text = "快速出售 Chief",
        Default = false,
        Callback = function(v) SHOP.ChiefSell = v; SHOP.ChiefStreak = 0 end,
    })
end
-- ==========================================
-- FPS优化 Tab（字符串通知版）
-- ==========================================
do
    local function safeNotify(text, dur)
        pcall(function()
            Library:Notify(tostring(text), dur or 6)
        end)
    end

    local function step(label, fn)
        local ok, err = pcall(fn)
        if not ok then
            local msg = tostring(err)
            if msg == "nil" or msg == "" then
                msg = "错误值为空（被调用对象不存在）"
            end
            error("【" .. label .. "】" .. msg, 0)
        end
    end

    local okAll, errAll = pcall(function()

        step("环境检查", function()
            if not Library then error("Library 不存在", 0) end
            if not Tabs then error("Tabs 不存在，这段放太靠前了", 0) end
            if not Tabs.FPS then error("Tabs.FPS 不存在，检查标签页是否创建", 0) end
        end)

        local Lighting = game:GetService("Lighting")

        local PERF = {
            Particles = false, Shadows = false, Effects = false,
            Materials = false, Water = false,
        }

        local particleRecords, particleSeen = {}, {}
        local effectRecords, effectSeen     = {}, {}
        local materialRecords, materialSeen = {}, {}
        local waterRecord, shadowRecord     = nil, nil

        -- 粒子
        local PARTICLE_CLASS = {
            ParticleEmitter = true, Smoke = true, Fire = true,
            Sparkles = true, Trail = true, Beam = true,
        }

        local function disableOneParticle(obj)
            if particleSeen[obj] then return end
            local okVal, was = pcall(function() return obj.Enabled end)
            if not okVal then return end
            particleSeen[obj] = true
            table.insert(particleRecords, { obj = obj, was = was })
            pcall(function() obj.Enabled = false end)
        end

        local function applyParticles(on)
            PERF.Particles = on
            if on then
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if PARTICLE_CLASS[obj.ClassName] then disableOneParticle(obj) end
                end
                return 0
            else
                local n = 0
                for _, rec in ipairs(particleRecords) do
                    local obj = rec.obj
                    if obj and obj.Parent then
                        pcall(function() obj.Enabled = rec.was end)
                        n = n + 1
                    end
                end
                particleRecords, particleSeen = {}, {}
                return n
            end
        end

        workspace.DescendantAdded:Connect(function(obj)
            if PERF.Particles and PARTICLE_CLASS[obj.ClassName] then
                task.defer(function()
                    if obj and obj.Parent and PERF.Particles then
                        disableOneParticle(obj)
                    end
                end)
            end
        end)

        -- 阴影
        local function applyShadows(on)
            PERF.Shadows = on
            if on then
                if shadowRecord == nil then shadowRecord = Lighting.GlobalShadows end
                Lighting.GlobalShadows = false
            elseif shadowRecord ~= nil then
                Lighting.GlobalShadows = shadowRecord
                shadowRecord = nil
            end
        end

        -- 后处理
        local EFFECT_CLASS = {
            Atmosphere = true, BloomEffect = true, BlurEffect = true,
            DepthOfFieldEffect = true, SunRaysEffect = true,
        }

        local function applyEffects(on)
            PERF.Effects = on
            if on then
                for _, obj in ipairs(Lighting:GetDescendants()) do
                    if EFFECT_CLASS[obj.ClassName] and not effectSeen[obj] then
                        local okVal, was = pcall(function() return obj.Enabled end)
                        if okVal then
                            effectSeen[obj] = true
                            table.insert(effectRecords, { obj = obj, was = was })
                            pcall(function() obj.Enabled = false end)
                        end
                    end
                end
                return 0
            else
                local n = 0
                for _, rec in ipairs(effectRecords) do
                    local obj = rec.obj
                    if obj and obj.Parent then
                        pcall(function() obj.Enabled = rec.was end)
                        n = n + 1
                    end
                end
                effectRecords, effectSeen = {}, {}
                return n
            end
        end

        -- 材质
        local function simplifyOne(part)
            if not part:IsA("BasePart") then return end
            if materialSeen[part] then return end
            local okMat, mat = pcall(function() return part.Material end)
            if not okMat then return end
            materialSeen[part] = true
            table.insert(materialRecords, { obj = part, mat = mat })
            pcall(function() part.Material = Enum.Material.SmoothPlastic end)
        end

        local function applyMaterials(on)
            PERF.Materials = on
            if on then
                for _, obj in ipairs(workspace:GetDescendants()) do simplifyOne(obj) end
                return 0
            else
                local n = 0
                for _, rec in ipairs(materialRecords) do
                    local part = rec.obj
                    if part and part.Parent then
                        pcall(function() part.Material = rec.mat end)
                        n = n + 1
                    end
                end
                materialRecords, materialSeen = {}, {}
                return n
            end
        end

        workspace.DescendantAdded:Connect(function(obj)
            if PERF.Materials then
                task.defer(function()
                    if obj and obj.Parent and PERF.Materials then simplifyOne(obj) end
                end)
            end
        end)

        -- 水面
        local function applyWater(on)
            PERF.Water = on
            local terrain = workspace:FindFirstChildOfClass("Terrain")
            if not terrain then return 0 end

            if on then
                if not waterRecord then
                    waterRecord = {
                        WaveSize     = terrain.WaterWaveSize,
                        WaveSpeed    = terrain.WaterWaveSpeed,
                        Reflectance  = terrain.WaterReflectance,
                        Transparency = terrain.WaterTransparency,
                    }
                end
                pcall(function()
                    terrain.WaterWaveSize     = 0
                    terrain.WaterWaveSpeed    = 0
                    terrain.WaterReflectance  = 0
                    terrain.WaterTransparency = 1
                end)
                return 0
            elseif waterRecord then
                pcall(function()
                    terrain.WaterWaveSize     = waterRecord.WaveSize
                    terrain.WaterWaveSpeed    = waterRecord.WaveSpeed
                    terrain.WaterReflectance  = waterRecord.Reflectance
                    terrain.WaterTransparency = waterRecord.Transparency
                end)
                waterRecord = nil
                return 1
            end
            return 0
        end

        -- 还原
        local function restoreAll()
            local nPart = applyParticles(false)
            local nFx   = applyEffects(false)
            local nMat  = applyMaterials(false)
            local nWtr  = applyWater(false)
            applyShadows(false)

            safeNotify(string.format("还原完成：粒子 %d / 特效 %d / 材质 %d / 水面 %d",
                nPart, nFx, nMat, nWtr), 4)
        end

        -- 界面
        step("创建分组", function()
            fpsLeft  = Tabs.FPS:AddLeftGroupbox("降质项")
            fpsRight = Tabs.FPS:AddRightGroupbox("批量与说明")
        end)

        step("创建开关", function()
            fpsLeft:AddToggle("FPS_Particles", {
                Text = "关闭所有粒子",
                Default = false,
                Tooltip = "烟雾 / 火花 / 拖尾 / 光束",
                Callback = function(v) applyParticles(v) end,
            })

            fpsLeft:AddToggle("FPS_Shadows", {
                Text = "关闭阴影",
                Default = false,
                Callback = function(v) applyShadows(v) end,
            })

            fpsLeft:AddToggle("FPS_Effects", {
                Text = "关闭后处理",
                Default = false,
                Tooltip = "大气 / 泛光 / 景深 / 光晕",
                Callback = function(v) applyEffects(v) end,
            })

            fpsLeft:AddToggle("FPS_Materials", {
                Text = "材质简化",
                Default = false,
                Tooltip = "全部换成平滑塑料",
                Callback = function(v) applyMaterials(v) end,
            })

            fpsLeft:AddToggle("FPS_Water", {
                Text = "水面简化",
                Default = false,
                Tooltip = "关掉水面波浪和反射",
                Callback = function(v) applyWater(v) end,
            })
        end)

        step("创建按钮", function()
            fpsRight:AddButton({
                Text = "一键全开降质",
                Func = function()
                    applyParticles(true)
                    applyShadows(true)
                    applyEffects(true)
                    applyMaterials(true)
                    applyWater(true)
                    safeNotify("已全量降质", 2)
                end,
            })

            fpsRight:AddButton({
                Text = "一键全部还原",
                Func = restoreAll,
            })

            fpsRight:AddButton({
                Text = "功能说明",
                Func = function()
                    safeNotify("关粒子提帧最明显；关阴影白天明显；关后处理去泛光景深；材质简化变平滑塑料；水面简化关波浪反射", 6)
                end,
            })
        end)
    end)

    if not okAll then
        safeNotify("FPS 模块加载失败：" .. tostring(errAll), 12)
    else
        safeNotify("FPS 模块已加载", 3)
    end
end
-- ==================== UI 设置页 ====================
local MenuGroup = Tabs.UI:AddLeftGroupbox("菜单设置")

MenuGroup:AddToggle("KeybindMenuOpen", {
    Default = Library.KeybindFrame.Visible,
    Text = "打开快捷键面板",
    Callback = function(Value) Library.KeybindFrame.Visible = Value end,
})

MenuGroup:AddToggle("ShowCustomCursor", {
    Text = "动定义鼠标光标",
    Default = false,
    Callback = function(Value) Library.ShowCustomCursor = Value end,
})

MenuGroup:AddDropdown("NotificationSide", {
    Values = {"左侧", "右侧"},
    Default = "右侧",
    Text = "通知弹窗位置",
    Callback = function(Value)
        Library:SetNotifySide(Value == "左侧" and "Left" or "Right")
    end,
})

MenuGroup:AddDropdown("DPIDropdown", {
    Values = {"50%", "75%", "100%", "125%", "150%", "175%", "200%"},
    Default = "100%",
    Text = "界面缩放",
    Callback = function(Value)
        Value = Value:gsub("%%", "")
        Library:SetDPIScale(tonumber(Value))
    end,
})

MenuGroup:AddDivider()

MenuGroup:AddLabel("菜单切换快捷键")
    :AddKeyPicker("MenuKeybind", {
        Default = "RightShift",
        NoUI = true,
        Text = "显示/隐藏菜单按键"
    })

MenuGroup:AddButton("卸载脚本", function() Library:Unload() end)

Library.ToggleKeybind = Options.MenuKeybind

-- ==================== 主题 & 存档 ====================
-- ==================== 坦克 ESP + 本地控制 ====================
do
    local TankCfg = { ESP = false, Box = true, Name = true, Dist = true, Health = true, MaxDist = 600, BoxColor = Color3.fromRGB(255,70,70) }
    local TankSt  = { found = false, hp = nil, maxhp = nil, dist = nil }

    local tBox  = Drawing.new("Square"); tBox.Thickness = 1; tBox.Filled = false; tBox.Visible = false
    local tHpBg = Drawing.new("Square"); tHpBg.Filled = true; tHpBg.Color = Color3.new(0,0,0); tHpBg.Visible = false
    local tHp   = Drawing.new("Square"); tHp.Filled = true; tHp.Color = Color3.fromRGB(60,255,90); tHp.Visible = false
    local tName = Drawing.new("Text"); tName.Size = 14; tName.Center = true; tName.Outline = true; tName.Color = Color3.new(1,1,1); tName.Visible = false
    local tHpT  = Drawing.new("Text"); tHpT.Size = 13; tHpT.Center = true; tHpT.Outline = true; tHpT.Color = Color3.new(1,1,1); tHpT.Visible = false
    local tDist = Drawing.new("Text"); tDist.Size = 12; tDist.Center = true; tDist.Outline = true; tDist.Color = Color3.fromRGB(220,220,220); tDist.Visible = false

    local function tankHide()
        tBox.Visible = false; tHpBg.Visible = false; tHp.Visible = false
        tName.Visible = false; tHpT.Visible = false; tDist.Visible = false
    end

    local function tankFind()
        local mobs = workspace:FindFirstChild("Mobs")
        if mobs then
            local t = mobs:FindFirstChild("Tank")
            if t and t:IsA("Model") then return t end
            for _, d in ipairs(mobs:GetDescendants()) do
                if d.Name == "Tank" and d:IsA("Model") then return d end
            end
        end
        local t = workspace:FindFirstChild("Tank", true)
        if t and t:IsA("Model") then return t end
        return nil
    end

    local function tnum(v) return type(v) == "number" and v or nil end

    local function tankHealth(mob)
        if not mob then return nil, nil end
        local hum = mob:FindFirstChildOfClass("Humanoid")
        if hum then return hum.Health, hum.MaxHealth end
        local h, m
        for _, k in ipairs({"Health","health","HP","Hp","hp","CurrentHealth","currentHealth","Vitality"}) do h = h or tnum(mob:GetAttribute(k)) end
        for _, k in ipairs({"MaxHealth","maxHealth","MaxHP","maxHp","maxhp","MaxVitality"}) do m = m or tnum(mob:GetAttribute(k)) end
        if h then return h, m or h end
        local cur, mx
        for _, d in ipairs(mob:GetDescendants()) do
            if d:IsA("ValueBase") and tnum(d.Value) then
                local n = d.Name:lower()
                if n:find("max") and (n:find("hp") or n:find("health")) then mx = mx or d.Value
                elseif (n:find("hp") or n:find("health")) then cur = cur or d.Value end
            end
        end
        if cur then return cur, mx or cur end
        for _, d in ipairs(mob:GetDescendants()) do
            if d:IsA("TextLabel") then
                local a, b = string.match(d.Text, "(%d+%.?%d*)%s*/%s*(%d+%.?%d*)")
                if a and b then return tonumber(a), tonumber(b) end
            end
        end
        return nil, nil
    end

    local function tproj(p)
        local sp = workspace.CurrentCamera:WorldToViewportPoint(p)
        if sp.Z <= 0 then return nil end
        return Vector2.new(sp.X, sp.Y)
    end

    RunService.RenderStepped:Connect(function()
        TankSt.found = false
        if not TankCfg.ESP then tankHide() return end
        local mob = tankFind()
        if not mob then tankHide() return end
        local cam = workspace.CurrentCamera
        local okb, cf, size = pcall(function() local c, s = mob:GetBoundingBox(); return c, s end)
        if not okb or not cf then tankHide() return end
        local dist = (cam.CFrame.Position - cf.Position).Magnitude
        TankSt.found = true; TankSt.dist = dist
        if dist > TankCfg.MaxDist then tankHide() return end
        local hx, hy, hz = size.X/2, size.Y/2, size.Z/2
        local pts = {}
        for _, sx in ipairs({-1,1}) do for _, sy in ipairs({-1,1}) do for _, sz in ipairs({-1,1}) do
            local sp = tproj(cf * Vector3.new(sx*hx, sy*hy, sz*hz))
            if sp then pts[#pts+1] = sp end
        end end end
        if #pts < 4 then tankHide() return end
        local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
        for _, p in ipairs(pts) do
            if p.X < minX then minX = p.X end
            if p.Y < minY then minY = p.Y end
            if p.X > maxX then maxX = p.X end
            if p.Y > maxY then maxY = p.Y end
        end
        local w, hgt = maxX - minX, maxY - minY
        if w < 1 or hgt < 1 then tankHide() return end
        if TankCfg.Box then
            tBox.Color = TankCfg.BoxColor
            tBox.Position = Vector2.new(minX, minY); tBox.Size = Vector2.new(w, hgt); tBox.Visible = true
        else tBox.Visible = false end
        local hp, maxhp = tankHealth(mob); TankSt.hp = hp; TankSt.maxhp = maxhp
        if TankCfg.Health then
            local bx = minX - 7
            if hp and maxhp and maxhp > 0 then
                local ratio = math.clamp(hp / maxhp, 0, 1)
                tHpBg.Position = Vector2.new(bx, minY); tHpBg.Size = Vector2.new(4, hgt); tHpBg.Visible = true
                local fh = math.max(1, hgt * ratio)
                tHp.Position = Vector2.new(bx, minY + (hgt - fh)); tHp.Size = Vector2.new(4, fh); tHp.Visible = true
                tHpT.Text = string.format("%d / %d", math.floor(hp + 0.5), math.floor(maxhp + 0.5))
            else
                tHpBg.Visible = false; tHp.Visible = false; tHpT.Text = "HP ?"
            end
            tHpT.Position = Vector2.new((minX+maxX)/2, minY + hgt + 2); tHpT.Visible = true
        else
            tHpBg.Visible = false; tHp.Visible = false; tHpT.Visible = false
        end
        if TankCfg.Name then
            tName.Text = mob.Name; tName.Position = Vector2.new((minX+maxX)/2, minY - 18); tName.Visible = true
        else tName.Visible = false end
        if TankCfg.Dist then
            tDist.Text = math.floor(dist + 0.5) .. " studs"; tDist.Position = Vector2.new((minX+maxX)/2, minY + hgt + 18); tDist.Visible = true
        else tDist.Visible = false end
    end)

    -- 本地控制
    local ctrl = { Lock = false, Target = nil }
    local function tankPivot(mob)
        if not mob then return nil end
        local okp, p = pcall(function() return mob:GetPivot() end)
        if okp and p then return p end
        local pr = mob.PrimaryPart or mob:FindFirstChildWhichIsA("BasePart")
        return pr and pr.CFrame or nil
    end
    RunService.Heartbeat:Connect(function()
        if not ctrl.Lock or not ctrl.Target then return end
        local mob = tankFind(); if not mob then return end
        pcall(function() mob:PivotTo(ctrl.Target) end)
    end)
    local function tankBoom()
        local cam = workspace.CurrentCamera
        local origin = cam.CFrame.Position
        local dir = cam.CFrame.LookVector
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = { LocalPlayer.Character }
        local res = workspace:Raycast(origin, dir * 500, rp)
        local pos = res and res.Position or (origin + dir * 40)
        local ex = Instance.new("Explosion")
        ex.Position = pos; ex.BlastRadius = 20; ex.BlastPressure = 0; ex.DestroyJointRadiusPercent = 0
        ex.Parent = workspace
    end

    local tEsp = Tabs.tanke:AddLeftGroupbox("坦克 ESP")
    tEsp:AddToggle("TANK_ESP_ON", { Text = "启用坦克 ESP", Default = false, Callback = function(v) TankCfg.ESP = v end })
    tEsp:AddToggle("TANK_BOX_ON", { Text = "方框", Default = true, Callback = function(v) TankCfg.Box = v end })
    tEsp:AddToggle("TANK_NAME_ON", { Text = "名称", Default = true, Callback = function(v) TankCfg.Name = v end })
    tEsp:AddToggle("TANK_DIST_ON", { Text = "距离", Default = true, Callback = function(v) TankCfg.Dist = v end })
    tEsp:AddToggle("TANK_HP_ON", { Text = "血量条", Default = true, Callback = function(v) TankCfg.Health = v end })
    tEsp:AddSlider("TANK_MAXDIST", { Text = "最大绘制距离", Default = 600, Min = 100, Max = 2000, Rounding = 0, Suffix = " studs", Callback = function(v) TankCfg.MaxDist = v end })
    tEsp:AddDropdown("TANK_COLOR", {
        Text = "方框颜色",
        Values = { "红", "绿", "青", "白" },
        Default = "红",
        Multi = false,
        Callback = function(v)
            if v == "红" then TankCfg.BoxColor = Color3.fromRGB(255,70,70)
            elseif v == "绿" then TankCfg.BoxColor = Color3.fromRGB(70,255,90)
            elseif v == "青" then TankCfg.BoxColor = Color3.fromRGB(70,220,255)
            else TankCfg.BoxColor = Color3.fromRGB(255,255,255) end
        end,
    })

    local tCtrl = Tabs.tanke:AddRightGroupbox("坦克本地控制")
    tCtrl:AddToggle("TANK_LOCK_ON", {
        Text = "冻结 / 锁定坦克位置",
        Default = false,
        Callback = function(v)
            ctrl.Lock = v
            if v then
                local m = tankFind(); ctrl.Target = m and tankPivot(m) or nil
                N("坦克", "已锁定坦克 (本地)")
            else
                ctrl.Target = nil; N("坦克", "解除锁定")
            end
        end,
    })
    tCtrl:AddButton({
        Text = "传送到我面前",
        Func = function()
            local mob = tankFind()
            local ch = LocalPlayer.Character
            local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
            if not mob or not hrp then N("坦克", "没找到坦克或角色") return end
            ctrl.Target = hrp.CFrame * CFrame.new(0, 0, -12)
            ctrl.Lock = true
            N("坦克", "已本地移到你面前 (仅你可见)")
        end,
    })
    tCtrl:AddButton({
        Text = "解除锁定",
        Func = function() ctrl.Lock = false; ctrl.Target = nil end,
    })
    tCtrl:AddButton({
        Text = "视线前方引爆 (本地特效)",
        Func = function() tankBoom(); N("坦克", "本地爆炸: 有画面无伤害, 别人看不到") end,
    })
    tCtrl:AddButton({
        Text = "读取坦克状态",
        Func = function()
            local mob = tankFind()
            if not mob then N("坦克", "未找到 Mobs.Tank") return end
            local hp, mhp = tankHealth(mob)
            local p = tankPivot(mob)
            N("坦克", string.format("血量 %s | 坐标 %s",
                hp and string.format("%d/%d", math.floor(hp+0.5), math.floor((mhp or hp)+0.5)) or "?",
                p and string.format("%.0f, %.0f, %.0f", p.X, p.Y, p.Z) or "-"))
        end,
    })
    tCtrl:AddDivider()
    tCtrl:AddLabel("ESP 打开后，方框/名字/血条直接画在屏幕上")
end

-- ==================== 物品 ESP (Local.Gizmos) + 地堡删除 ====================
local okItemESP, errItemESP = pcall(function()
    local cfg = { On = false, MaxDist = 300, From = "底部中间", OnlyPass = false,
                  SnowPile = false, SnowTool = false, Present = false, Coords = false }
    local function anySpecial() return cfg.SnowPile or cfg.SnowTool end
    local function isCharacter(o)
        if not o then return false end
        local okc, plr = pcall(function() return Players:GetPlayerFromCharacter(o) end)
        if okc and plr then return true end
        local p = o
        while p and p ~= workspace do
            if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then return true end
            p = p.Parent
        end
        return false
    end
    local GENERIC_NAMES = { ["worlditem"]=true, ["world item"]=true, ["item"]=true,
        ["lootable"]=true, ["spawn"]=true, ["物品"]=true, ["世界物品"]=true,
        ["可搜刮"]=true, ["可搜"]=true, ["刷新点"]=true,
        ["gizmo"]=true, ["prop"]=true, ["static"]=true, ["dynamic"]=true }
    local function isGenericName(n)
        return GENERIC_NAMES[tostring(n):lower()] == true
    end
    local function isBadName(s)
        if type(s) ~= "string" then return true end
        local t = s:match("^%s*(.-)%s*$")
        if t == "" or isGenericName(t) then return true end
        if t:match("^%d+:$") or t:match("^%d+:%d+") or t:match("^[%d%s%.]+$") then return true end
        if #t > 40 then return true end
        return false
    end
    local items = {}

    local BLOCK_WORDS = {
        "npc", "player", "character", "humanoid", "ped", "citizen", "guard", "cop", "police",
        "enemy", "zombie", "building", "house", "wall", "door", "floor", "roof", "window",
        "fence", "gate", "sign", "lamp", "light", "tree", "rock", "prop", "decor",
        "street", "road", "turret", "vehicle", "car", "truck", "spawner",
    }
    local function blocked(name)
        local s = tostring(name):lower()
        for _, w in ipairs(BLOCK_WORDS) do
            if s:find(w, 1, true) then return true end
        end
        return false
    end

    local CN = {
        ["crate"] = "木箱", ["chest"] = "箱子", ["box"] = "盒子", ["case"] = "箱",
        ["cash"] = "现金", ["safe"] = "保险箱", ["jewel"] = "珠宝", ["weapon"] = "武器",
        ["ammo"] = "弹药", ["medkit"] = "医疗包", ["bag"] = "背包", ["container"] = "容器",
        ["vault"] = "金库", ["key"] = "钥匙", ["keycard"] = "门禁卡", ["code"] = "密码",
        ["shipping"] = "货运", ["package"] = "包裹", ["cargo"] = "货物", ["register"] = "收银机",
        ["worlditem"] = "世界物品", ["lootable"] = "可搜刮", ["spawn"] = "刷新点",
        ["worlditemspawn"] = "物品刷新点", ["worldbag"] = "世界背包", ["maincashpile"] = "主钱堆",
        ["cashpallet"] = "现金托盘", ["gasstationsafe"] = "加油站保险箱", ["atm"] = "ATM机",
        ["militarychest"] = "军用箱", ["pelicancase"] = "鹈鹕箱", ["worldsafe"] = "世界保险箱",
        ["jewelspawn"] = "珠宝柜", ["displaycase"] = "展示柜", ["pc block"] = "PC机箱",
        ["autobreakjewel"] = "自动打玻璃", ["break glass"] = "电锯打玻璃",
        ["large present"] = "大礼物盒", ["medium present"] = "中礼物盒",
        ["small present"] = "小礼物盒", ["present"] = "礼物盒",
    }
    local WORDMAP = {
        { "Assault Rifle", "突击步枪" }, { "Sniper Rifle", "狙击步枪" },
        { "Submachine Gun", "冲锋枪" }, { "Machine Gun", "机枪" },
        { "Rifle", "步枪" }, { "Pistol", "手枪" }, { "Shotgun", "霰弹枪" },
        { "Grenade", "手雷" }, { "Ammo", "弹药" }, { "Armor", "护甲" },
        { "Helmet", "头盔" }, { "Medkit", "医疗包" }, { "Bandage", "绷带" },
        { "Military", "军用" }, { "Chest", "箱子" }, { "Crate", "木箱" },
        { "Case", "箱" }, { "Cash", "现金" }, { "Pile", "堆" }, { "Pallet", "托盘" },
        { "Safe", "保险箱" }, { "Vault", "金库" }, { "Jewel", "珠宝" },
        { "Loot", "搜刮" }, { "Weapon", "武器" }, { "Item", "物品" },
        { "World", "世界" }, { "Bag", "背包" }, { "Backpack", "背包" },
        { "Container", "容器" }, { "Package", "包裹" }, { "Cargo", "货物" },
        { "Shipping", "货运" }, { "Register", "收银机" }, { "Vending", "售货" },
        { "Machine", "机" }, { "Turret", "炮台" }, { "Door", "门" },
        { "Code", "密码" }, { "Key", "钥匙" }, { "Card", "卡" },
        { "Spawn", "刷新点" }, { "Display", "展示" }, { "Station", "站" },
        { "Gas", "加油" }, { "Drink", "饮料" }, { "Food", "食物" },
        { "Main", "主" }, { "Break", "打" }, { "Glass", "玻璃" },
        { "Large Present", "大礼物盒" }, { "Medium Present", "中礼物盒" },
        { "Small Present", "小礼物盒" }, { "Present", "礼物盒" },
    }
    local function translate(name)
        local seg = tostring(name):match("([^%.]+)$") or tostring(name)
        local low = seg:lower()
        if low:find("present", 1, true) then
            if low:find("large", 1, true) then return "大礼物盒"
            elseif low:find("medium", 1, true) then return "中礼物盒"
            elseif low:find("small", 1, true) then return "小礼物盒"
            elseif low:find("pear", 1, true) then return "梨礼物盒"
            else return "礼物盒" end
        end
        if CN[low] then return CN[low] end
        local out = seg
        for _, p in ipairs(WORDMAP) do out = out:gsub(p[1], p[2]) end
        if out:match("[A-Za-z]") then return "物品" end
        return out
    end

    local PALETTE = {
        Color3.fromRGB(255,225,120), Color3.fromRGB(255,120,120), Color3.fromRGB(120,255,150),
        Color3.fromRGB(120,220,255), Color3.fromRGB(230,150,255), Color3.fromRGB(255,180,90),
        Color3.fromRGB(180,255,220), Color3.fromRGB(255,255,255), Color3.fromRGB(255,105,180),
        Color3.fromRGB(150,200,255), Color3.fromRGB(200,255,120), Color3.fromRGB(255,160,220),
    }
    local colorCache = {}
    local function typeColor(name)
        if colorCache[name] then return colorCache[name] end
        local h = 0
        for i = 1, #name do h = (h * 31 + name:byte(i)) % 1000000007 end
        local c = PALETTE[(h % #PALETTE) + 1]
        colorCache[name] = c
        return c
    end

    local function vec3Of(o)
        if o:IsA("BasePart") then return o.Position end
        if o:IsA("Model") then
            local okp, cf = pcall(function() return o:GetPivot() end)
            if okp and cf then return cf.Position end
            local okb, c = pcall(function() return o:GetBoundingBox() end)
            if okb and c then return c.Position end
        end
        if o:IsA("Attachment") then return o.WorldPosition end
        return nil
    end

    local function passFilter(name)
        local n = tostring(name):lower()
        if n == "code" then return true end
        if n:find("code", 1, true)
            and not n:find("barcode", 1, true)
            and not n:find("encode", 1, true)
            and not n:find("decode", 1, true) then
            return true
        end
        return false
    end

    local function codeOf(model)
        local note = model:FindFirstChild("CodeNote")
        if not note then return nil end
        local sg = note:FindFirstChild("SurfaceGui")
        local lbl = sg and sg:FindFirstChild("TextLabel")
        if not lbl or type(lbl.Text) ~= "string" then return nil end
        return lbl.Text:match("CODE:%s*([%w%-_]+)")
    end

    local function scan()
        local lf = workspace:FindFirstChild("Local")
        local f = lf and lf:FindFirstChild("Gizmos")
        local list = {}

        local registry = nil
        pcall(function()
            local CG = require(game:GetService("ReplicatedStorage").Client.Wanted.Modules.ClientGizmos)
            local ok2, a, b = pcall(debug.getupvalue, CG.Get, 1)
            if ok2 then
                if type(b) == "table" then registry = b
                elseif type(a) == "table" then registry = a end
            end
        end)
        local function gizmoName(o)
            local oid = o and o:GetAttribute("objectId")
            local v = oid and registry and registry[oid]
            if type(v) == "table" then
                local p = v.properties
                local nm = (type(p) == "table" and p.toolName) or v.toolName
                if type(nm) == "string" and nm ~= "" and not isBadName(nm) then return nm end
                if type(v.gizmoType) == "string" and v.gizmoType ~= "" and not isGenericName(v.gizmoType) then
                    return v.gizmoType
                end
            end
            return nil
        end

        local presentPos = {}
        local GENERIC = { worlditem = true, ["world item"] = true, item = true, ["物品"] = true, ["世界物品"] = true }
        if cfg.Present then
            local seenPos = {}
            local function addPresentPos(pos, label)
                if not pos then return end
                local key = math.floor(pos.X) .. "," .. math.floor(pos.Y) .. "," .. math.floor(pos.Z)
                if seenPos[key] then return end
                seenPos[key] = true
                presentPos[#presentPos + 1] = pos
                list[#list + 1] = { pos = pos, name = label, code = nil }
            end
            if registry then
                for _, v in pairs(registry) do
                    if type(v) == "table" then
                        local tn = (v.properties and v.properties.toolName) or v.toolName or v.name
                        if type(tn) == "string" and tn:lower():find("present", 1, true) then
                            local m = v.model
                            if m and m.Parent then
                                local mp = vec3Of(m)
                                if mp then addPresentPos(mp, tn) end
                            elseif v.position then
                                addPresentPos(v.position, tn)
                            end
                        end
                    end
                end
            end
            local lt = lf and lf:FindFirstChild("Tools")
            if lt then
                for _, o in ipairs(lt:GetChildren()) do
                    if tostring(o.Name):lower():find("present", 1, true) then
                        local p = vec3Of(o)
                        if p then addPresentPos(p, o.Name) end
                    end
                end
            end
            local props = workspace:FindFirstChild("Props")
            if props then
                for _, o in ipairs(props:GetDescendants()) do
                    if o:IsA("Model") then
                        local obj = tostring(o:GetAttribute("objectName") or "")
                        local pn = tostring(o:GetAttribute("propName") or "")
                        local nm = tostring(o.Name)
                        if obj:lower():find("present", 1, true) or pn:lower():find("present", 1, true) or nm:lower():find("present", 1, true) then
                            local label = obj
                            if label == "" then label = pn end
                            if label == "" then label = nm end
                            local p = vec3Of(o)
                            if p then addPresentPos(p, label) end
                        end
                    end
                end
            end
        end

        local function nearPresent(pos)
            for _, pp in ipairs(presentPos) do
                if (pos - pp).Magnitude < 6 then return true end
            end
            return false
        end

        local special = anySpecial()
        if cfg.On and (not special) then
            if f then
                for _, o in ipairs(f:GetChildren()) do
                    if not blocked(o.Name) and not isCharacter(o) then
                        if (not cfg.OnlyPass) or passFilter(o.Name) then
                            local p = vec3Of(o)
                            if p then
                                local rn = gizmoName(o) or o.Name
                                local generic = GENERIC[tostring(rn):lower()] or GENERIC[tostring(o.Name):lower()]
                                if not (generic and nearPresent(p)) then
                                    list[#list + 1] = { pos = p, name = rn, code = codeOf(o) }
                                end
                            end
                        end
                    end
                end
            end
        elseif special then
            local function add(o, label)
                local p = o and vec3Of(o)
                if p then list[#list + 1] = { pos = p, name = label, code = nil } end
            end
            if cfg.SnowPile then
                local props = workspace:FindFirstChild("Props")
                add(props and props:FindFirstChild("SnowballPile"), "雪球堆")
            end
            if cfg.SnowTool then
                local lt = workspace:FindFirstChild("Local") and workspace.Local:FindFirstChild("Tools")
                add(lt and lt:FindFirstChild("Snowball"), "雪球")
            end
        end
        items = list
    end

    local POOL = 400
    local SG_NAME = "TankeItemESP2"
    local oldGui = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild(SG_NAME)
    if oldGui then oldGui:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = SG_NAME
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local okh, hui = pcall(function() return gethui() end)
    gui.Parent = (okh and hui) or LocalPlayer:WaitForChild("PlayerGui")

    local labels = {}
    for i = 1, POOL do
        local lb = Instance.new("TextLabel")
        lb.BackgroundTransparency = 1
        lb.Size = UDim2.fromOffset(240, 18)
        lb.AnchorPoint = Vector2.new(0.5, 0.5)
        lb.Font = Enum.Font.SourceSansBold
        lb.TextSize = 14
        lb.TextColor3 = Color3.new(1, 1, 1)
        lb.TextStrokeColor3 = Color3.new(0, 0, 0)
        lb.TextStrokeTransparency = 0.3
        lb.TextWrapped = false
        lb.Visible = false
        lb.ZIndex = 2
        lb.Parent = gui
        labels[i] = lb
    end

    -- 方框 / 射线全部用 ScreenGui 画，和文字同一坐标系，避免 Drawing 与 GUI 缩放不一致造成偏框
    local boxes, lines = {}, {}
    for i = 1, POOL do
        local box = Instance.new("Frame")
        box.BackgroundTransparency = 1
        box.BorderSizePixel = 0
        box.Size = UDim2.fromOffset(24, 24)
        box.Visible = false
        box.ZIndex = 1
        box.Parent = gui
        local st = Instance.new("UIStroke")
        st.Thickness = 1
        st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        st.Parent = box
        boxes[i] = { frame = box, stroke = st }
        local ln = Instance.new("Frame")
        ln.AnchorPoint = Vector2.new(0.5, 0.5)
        ln.BorderSizePixel = 0
        ln.BackgroundColor3 = Color3.new(1, 1, 1)
        ln.BackgroundTransparency = 0.5
        ln.Visible = false
        ln.ZIndex = 0
        ln.Parent = gui
        lines[i] = ln
    end

    local function clearAll()
        for i = 1, POOL do
            labels[i].Visible = false
            boxes[i].frame.Visible = false
            lines[i].Visible = false
        end
    end

    local function render()
        if not (cfg.On or anySpecial() or cfg.Present) then clearAll() return end
        local cam = workspace.CurrentCamera
        local camPos = cam.CFrame.Position
        local vp = cam.ViewportSize
        local from
        if cfg.From == "屏幕中间" then
            from = Vector2.new(vp.X/2, vp.Y/2)
        else
            from = Vector2.new(vp.X/2, vp.Y)
        end
        local list = {}
        for _, it in ipairs(items) do
            if (not cfg.OnlyPass) or passFilter(it.name) then
            local okd, dist = pcall(function() return (camPos - it.pos).Magnitude end)
            if okd and dist <= cfg.MaxDist then
                local sp = cam:WorldToViewportPoint(it.pos)
                if sp.Z > 0 then list[#list + 1] = { it = it, dist = dist, sx = sp.X, sy = sp.Y } end
            end
            end
        end
        table.sort(list, function(a, b) return a.dist < b.dist end)
        local cap = math.min(#list, POOL)
        for i = 1, POOL do
            local lb = labels[i]
            if i <= cap then
                local it = list[i].it
                local col = typeColor(it.name)
                local txt = it.code and ("密码:" .. tostring(it.code)) or translate(it.name)
                if lb.Text ~= txt then lb.Text = txt end
                lb.Position = UDim2.fromOffset(list[i].sx, list[i].sy)
                lb.TextColor3 = col
                lb.Visible = true
                local sz = 12
                local b = boxes[i].frame
                b.Position = UDim2.fromOffset(list[i].sx - sz, list[i].sy - sz)
                b.Size = UDim2.fromOffset(sz * 2, sz * 2)
                boxes[i].stroke.Color = col
                b.Visible = true
                local ln = lines[i]
                local dx = list[i].sx - from.X
                local dy = list[i].sy - from.Y
                local len = math.sqrt(dx * dx + dy * dy)
                if len > 2 then
                    ln.Position = UDim2.fromOffset(from.X + dx / 2, from.Y + dy / 2)
                    ln.Size = UDim2.fromOffset(len, 1)
                    ln.Rotation = math.deg(math.atan2(dy, dx))
                    ln.BackgroundColor3 = col
                    ln.Visible = true
                else
                    ln.Visible = false
                end
            else
                lb.Visible = false
                boxes[i].frame.Visible = false
                lines[i].Visible = false
            end
        end
    end

    RunService.RenderStepped:Connect(function() pcall(render) end)
    task.spawn(function()
        while true do
            task.wait(1)
            if cfg.On or anySpecial() or cfg.Present then pcall(scan) end
        end
    end)

    local gItem = Tabs.tanke:AddLeftGroupbox("物品 ESP")
    gItem:AddToggle("ITEM_GZ_ON", { Text = "显示物品", Default = false, Callback = function(v) cfg.On = v; if v then scan() end end })
    gItem:AddToggle("ITEM_GZ_ONLYPASS", { Text = "只绘制密码", Default = false, Callback = function(v) cfg.OnlyPass = v; clearAll(); if cfg.On then scan() end end })
    gItem:AddSlider("ITEM_GZ_RANGE", { Text = "显示距离", Default = 800, Min = 10, Max = 3000, Rounding = 0, Suffix = " studs", Callback = function(v) cfg.MaxDist = v end })
    gItem:AddDropdown("ITEM_GZ_FROM", {
        Text = "射线起点",
        Values = { "底部中间", "屏幕中间" },
        Default = "底部中间",
        Multi = false,
        Callback = function(v) cfg.From = v end,
    })
    gItem:AddToggle("ITEM_GZ_SNOWPILE", { Text = "雪球堆", Default = false, Callback = function(v) cfg.SnowPile = v; clearAll(); if cfg.On or anySpecial() then scan() end end })
    gItem:AddToggle("ITEM_GZ_SNOWTOOL", { Text = "雪球(工具)", Default = false, Callback = function(v) cfg.SnowTool = v; clearAll(); if cfg.On or anySpecial() then scan() end end })
    gItem:AddToggle("ITEM_GZ_PRESENT", { Text = "礼物盒显示", Default = false, Callback = function(v) cfg.Present = v; clearAll(); if cfg.On or anySpecial() or cfg.Present then scan() end end })

    -- ===== 精灵显示（独立分组：固定坐标立序号光柱，只显示 1、2、3… 不显示坐标）=====
    local COORD_POINTS = {
        { -2839.22998046875, 80.29338073730469, 1691.3040771484375 },
        { -2874.843505859375, 39.24869155883789, 1773.825927734375 },
        { 48.189945220947266, 175.02210998535156, 4707.90869140625 },
        { 1081.8984375, 179.39186096191406, -189.59413146972656 },
        { 2010.7265625, 208.7364044189453, -704.9757080078125 },
        { -387.645751953125, 43.358577728271484, -1188.9317626953125 },
        { -477.35626220703125, 244.9517059326172, -1701.2457275390625 },
        { -1513.2076416015625, 54.5959587097168, -4893.9091796875 },
        { -5053.7138671875, 87.88204193115234, -805.4081420898438 },
        { -6380.431640625, 405.19219970703125, -870.9547729492188 },
        { -6692.53857421875, 67.14429473876953, 1403.5074462890625 },
        { -6219.4111328125, 188.89727783203125, 2214.523193359375 },
        { -8007.92626953125, 21.58839225769043, 1233.4779052734375 },
        { -7040.2158203125, 103.94467163085938, 3140.45068359375 },
        { -4551.50439453125, 603.5465087890625, 2274.961181640625 },
        { -2315.288330078125, -655.2308349609375, 8045.67333984375 },
    }
    local coordBeacons = {}
    local function clearCoordBeacons()
        for id, b in pairs(coordBeacons) do
            if b.part then pcall(function() b.part:Destroy() end) end
            coordBeacons[id] = nil
        end
    end
    local function updateCoordBeacons()
        for i, p in ipairs(COORD_POINTS) do
            local pos = Vector3.new(p[1], p[2], p[3])
            local b = coordBeacons[i]
            if not b then
                local part = Instance.new("Part")
                part.Name = "XXOO_CoordBeacon"
                part.Anchored = true
                part.CanCollide = false
                part.CanQuery = false
                part.CanTouch = false
                part.Material = Enum.Material.Neon
                part.Transparency = 0.5
                part.Color = Color3.fromRGB(120, 200, 255)
                part.Size = Vector3.new(2, 100, 2)
                part.Position = pos + Vector3.new(0, 50, 0)
                part.Parent = workspace
                local bg = Instance.new("BillboardGui")
                bg.Name = "XXOO_CoordTag"
                bg.Size = UDim2.fromOffset(120, 60)
                bg.AlwaysOnTop = true
                bg.StudsOffset = Vector3.new(0, 56, 0)
                bg.Adornee = part
                bg.Parent = part
                local lb = Instance.new("TextLabel")
                lb.BackgroundTransparency = 1
                lb.Size = UDim2.fromScale(1, 1)
                lb.Font = Enum.Font.GothamBold
                lb.TextSize = 34
                lb.TextColor3 = Color3.fromRGB(120, 200, 255)
                lb.TextStrokeColor3 = Color3.new(0, 0, 0)
                lb.TextStrokeTransparency = 0.2
                lb.Text = tostring(i)
                lb.Parent = bg
                coordBeacons[i] = { part = part, bg = bg, label = lb }
            end
        end
        for id, b in pairs(coordBeacons) do
            if not COORD_POINTS[id] then pcall(function() b.part:Destroy() end); coordBeacons[id] = nil end
        end
    end
    pcall(function()
        for _, d in ipairs(workspace:GetChildren()) do
            if d.Name == "XXOO_CoordBeacon" then d:Destroy() end
        end
    end)
    task.spawn(function()
        while true do
            task.wait(0.5)
            if cfg.Coords then pcall(updateCoordBeacons)
            elseif next(coordBeacons) then pcall(clearCoordBeacons) end
        end
    end)

    local gElf = Tabs.tanke:AddRightGroupbox("精灵显示")
    gElf:AddToggle("ITEM_GZ_COORD", { Text = "显示精灵", Default = false, Callback = function(v)
        cfg.Coords = v
        if not v then pcall(clearCoordBeacons) else pcall(updateCoordBeacons) end
    end })

    -- ===== 密码门透视 (内透上色无文字 + 中文门名密码文字) =====
    do
        local DCFG = { Color = false, Text = false, Fill = 0.5, MaxDist = 1000, Refresh = 1.5 }
        local ddoors = {}
        local dHighlight = {}

        local DOOR_CN = {
            ["Seed Vault"] = "种子金库", ["Cola Lab"] = "可乐实验室", ["Sector A"] = "A区",
            ["Sector B"] = "B区", ["Sector C"] = "C区", ["Book Lab"] = "图书实验室",
            ["Cake Lab"] = "蛋糕实验室", ["Rose Lab"] = "玫瑰实验室", ["Armory"] = "军械库",
            ["Cryo Archive"] = "冷冻档案库", ["Containment"] = "收容室", ["Reservation"] = "保护区",
            ["Teleport Crystal Lab"] = "传送水晶实验室", ["Disintegrator Lab"] = "分解实验室",
            ["Skywatch"] = "瞭望台", ["Power Lab"] = "电力实验室", ["Generator"] = "发电机房",
            ["Super Virus Lab"] = "超级病毒实验室", ["Virus Lab"] = "病毒实验室",
            ["Still One Lab"] = "静一实验室", ["Faceless Man Lab"] = "无面人实验室",
            ["Faceless Dimension"] = "无面维度", ["Reserve Vault"] = "储备金库",
        }
        local WORD_CN = {
            ["Reservation"] = "保护区", ["Containment"] = "收容室", ["Disintegrator"] = "分解",
            ["Teleport"] = "传送", ["Generator"] = "发电机", ["Faceless"] = "无面",
            ["Archive"] = "档案库", ["Armory"] = "军械库", ["Reserve"] = "储备",
            ["Crystal"] = "水晶", ["Skywatch"] = "瞭望台", ["Security"] = "安保",
            ["Laboratory"] = "实验室", ["Vault"] = "金库", ["Sector"] = "区",
            ["Virus"] = "病毒", ["Super"] = "超级", ["Still"] = "静", ["One"] = "一",
            ["Man"] = "人", ["Lab"] = "实验室", ["Cryo"] = "冷冻", ["Power"] = "电力",
            ["Seed"] = "种子", ["Cola"] = "可乐", ["Book"] = "图书", ["Cake"] = "蛋糕",
            ["Rose"] = "玫瑰", ["Control"] = "控制室", ["Storage"] = "仓库",
            ["Research"] = "研究", ["Weapon"] = "武器", ["Medical"] = "医疗",
            ["Server"] = "服务器", ["Data"] = "数据", ["Reactor"] = "反应堆",
            ["Nuclear"] = "核", ["Chemical"] = "化学", ["Bio"] = "生物", ["Laser"] = "激光",
            ["Robot"] = "机器人", ["Hydro"] = "水力", ["Electric"] = "电力", ["Gas"] = "气体",
            ["Water"] = "水", ["Waste"] = "废料", ["Observation"] = "观察",
            ["Simulation"] = "模拟", ["Dimension"] = "维度", ["Portal"] = "传送门",
            ["Gravity"] = "重力", ["Quantum"] = "量子", ["Cloning"] = "克隆",
            ["Alien"] = "外星", ["Mutation"] = "变异", ["Toxic"] = "毒素",
            ["Acid"] = "酸", ["Tower"] = "塔", ["Gate"] = "大门", ["Door"] = "门",
            ["Room"] = "室", ["Hall"] = "厅", ["Depot"] = "仓库", ["Factory"] = "工厂",
            ["Mystery"] = "神秘", ["Gold"] = "黄金", ["Silver"] = "白银", ["Diamond"] = "钻石",
            ["Emerald"] = "翡翠", ["Ruby"] = "红玉", ["Plasma"] = "等离子", ["Plutonium"] = "钚",
            ["Uranium"] = "铀", ["Antimatter"] = "反物质", ["Dark"] = "黑暗", ["Light"] = "光",
            ["Energy"] = "能量", ["Time"] = "时间", ["Space"] = "太空", ["Machine"] = "机器",
            ["Mind"] = "心灵", ["Dream"] = "梦", ["Star"] = "星", ["Moon"] = "月",
            ["Sun"] = "日", ["Neon"] = "霓虹",
        }
        local WORD_KEYS = {}
        for en in pairs(WORD_CN) do WORD_KEYS[#WORD_KEYS + 1] = en end
        table.sort(WORD_KEYS, function(a, b) return #a > #b end)
        local function cnName(name)
            local s = tostring(name)
            if DOOR_CN[s] then return DOOR_CN[s] end
            local out = s
            for _, en in ipairs(WORD_KEYS) do out = out:gsub(en, WORD_CN[en]) end
            out = out:gsub("%s+", "")
            if out:match("[%a]") then return s end
            return out
        end

        local function parseCodes()
            local out = {}
            local raw = LocalPlayer:GetAttribute("bunkerCodes")
            if typeof(raw) == "string" then
                for part in string.gmatch(raw, "[^,]+") do
                    local name, val = string.match(part, "^%s*(.-)%s*:%s*(.-)%s*$")
                    if name and name ~= "" and val and val ~= "" then out[name] = val end
                end
            end
            local lf = workspace:FindFirstChild("Local")
            local gz = lf and lf:FindFirstChild("Gizmos")
            if gz then
                for _, m in ipairs(gz:GetChildren()) do
                    local note = m:FindFirstChild("CodeNote")
                    local sg = note and note:FindFirstChild("SurfaceGui")
                    local lbl = sg and sg:FindFirstChild("TextLabel")
                    if lbl and type(lbl.Text) == "string" then
                        local name, val = lbl.Text:match("^(.-)%s+CODE:%s*([%w%-_]+)")
                        if name and name ~= "" and out[name] == nil then out[name] = val end
                    end
                end
            end
            return out
        end

        local function scanDoors()
            local found = {}
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("Model") or d:IsA("BasePart") then
                    local name = d:GetAttribute("codeName")
                    if type(name) == "string" then
                        local pos
                        if d:IsA("Model") then
                            local ok2, p = pcall(function() return d:GetPivot().Position end)
                            if ok2 then pos = p end
                        else pos = d.Position end
                        if pos then found[d] = { name = name, pos = pos } end
                    end
                end
            end
            ddoors = found
        end

        local function applyHL(model, color)
            local h = dHighlight[model]
            if h and h.Parent then h.FillColor = color; return end
            if h then h:Destroy() end
            h = Instance.new("Highlight")
            h.Name = "PDoorHL"
            h.Adornee = model
            h.FillColor = color
            h.FillTransparency = DCFG.Fill
            h.OutlineColor = Color3.fromRGB(255, 255, 255)
            h.OutlineTransparency = 0.2
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Parent = model
            dHighlight[model] = h
        end

        local function clearHL()
            for _, h in pairs(dHighlight) do if h then h:Destroy() end end
            dHighlight = {}
        end

        local DPOOL = 80
        local dtexts = {}
        for i = 1, DPOOL do
            local t = Drawing.new("Text")
            t.Size = 14
            t.Center = true
            t.Outline = true
            t.Color = Color3.new(1, 1, 1)
            t.Visible = false
            dtexts[i] = t
        end
        local function hideDText()
            for i = 1, DPOOL do dtexts[i].Visible = false end
        end

        local function renderDoors()
            if not (DCFG.Color or DCFG.Text) then
                if next(dHighlight) then clearHL() end
                hideDText()
                return
            end
            local codes = parseCodes()
            local cam = workspace.CurrentCamera
            if not cam then return end

            if DCFG.Color then
                for model, info in pairs(ddoors) do
                    local code = codes[info.name]
                    applyHL(model, code and Color3.fromRGB(70, 255, 120) or Color3.fromRGB(255, 120, 80))
                end
                for model, h in pairs(dHighlight) do
                    if not ddoors[model] then h:Destroy(); dHighlight[model] = nil end
                end
            else
                if next(dHighlight) then clearHL() end
            end

            if DCFG.Text then
                local camPos = cam.CFrame.Position
                local arr = {}
                for model, info in pairs(ddoors) do
                    local d = (info.pos - camPos).Magnitude
                    if d <= DCFG.MaxDist then
                        local sp = cam:WorldToViewportPoint(info.pos)
                        if sp.Z > 0 then arr[#arr + 1] = { info = info, sx = sp.X, sy = sp.Y, d = d } end
                    end
                end
                table.sort(arr, function(a, b) return a.d < b.d end)
                local cap = math.min(#arr, DPOOL)
                for i = 1, cap do
                    local e = arr[i]
                    local code = codes[e.info.name]
                    local t = dtexts[i]
                    t.Text = code and (cnName(e.info.name) .. "  密码:" .. code) or (cnName(e.info.name) .. "  未获得")
                    t.Color = code and Color3.fromRGB(120, 255, 150) or Color3.fromRGB(210, 210, 220)
                    t.Position = Vector2.new(e.sx, e.sy - 10)
                    t.Visible = true
                end
                for i = cap + 1, DPOOL do dtexts[i].Visible = false end
            else
                hideDText()
            end
        end

        task.spawn(function()
            while true do
                task.wait(DCFG.Refresh)
                if DCFG.Color or DCFG.Text then pcall(scanDoors) end
            end
        end)
        RunService.RenderStepped:Connect(function()
            if DCFG.Color or DCFG.Text or next(dHighlight) then pcall(renderDoors) end
        end)

        gItem:AddToggle("PDOOR_COLOR", { Text = "建筑内透上色(无文字)", Default = false, Callback = function(v)
            DCFG.Color = v
            if v then pcall(scanDoors) else clearHL() end
        end })
        gItem:AddToggle("PDOOR_TEXT", { Text = "门名密码文字", Default = false, Callback = function(v)
            DCFG.Text = v
            if v then pcall(scanDoors) else hideDText() end
        end })
        gItem:AddSlider("PDOOR_FILL", { Text = "上色填充透明", Default = 50, Min = 0, Max = 100, Rounding = 0, Callback = function(v)
            DCFG.Fill = v / 100
            for _, h in pairs(dHighlight) do h.FillTransparency = DCFG.Fill end
        end })
        gItem:AddSlider("PDOOR_RANGE", { Text = "密码门距离", Default = 1000, Min = 50, Max = 2000, Rounding = 0, Suffix = " studs", Callback = function(v) DCFG.MaxDist = v end })
    end
    -- 地堡删除
    local DEL = { "BunkerButtonDoor", "BunkerVaultDoor", "BunkerDoor", "Light", "BunkerKeycardDoor" }
    local function delProps() return workspace:FindFirstChild("Props") end
    local function delOne(name)
        local p = delProps()
        if not p then N("删除", "没有 workspace.Props", 3) return false end
        local obj = p:FindFirstChild(name)
        if not obj then N("删除", "不存在 " .. name, 3) return false end
        obj:Destroy()
        N("删除", "已删除 " .. name, 2)
        return true
    end
    local gDel = Tabs.tanke:AddRightGroupbox("地堡删除")
    for _, name in ipairs(DEL) do
        gDel:AddButton({ Text = "删除 " .. name, Func = function() delOne(name) end })
    end
end)
if not okItemESP then
    pcall(function() N("物品ESP", "加载报错: " .. tostring(errItemESP), 8) end)
end

-- ==================== 强制夜视 (防覆盖) ====================
local okNV, errNV = pcall(function()
    local Lighting = game:GetService("Lighting")
    local NV = { On = false }
    local orig = nil

    local function remember()
        orig = {
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            Brightness = Lighting.Brightness,
            FogEnd = Lighting.FogEnd,
            GlobalShadows = Lighting.GlobalShadows,
        }
    end

    local function restore()
        if not orig then return end
        pcall(function()
            Lighting.Ambient = orig.Ambient
            Lighting.OutdoorAmbient = orig.OutdoorAmbient
            Lighting.Brightness = orig.Brightness
            Lighting.FogEnd = orig.FogEnd
            Lighting.GlobalShadows = orig.GlobalShadows
        end)
        orig = nil
    end

    RunService.RenderStepped:Connect(function()
        if not NV.On then return end
        if not orig then remember() end
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 3
        Lighting.FogEnd = 1000000
        Lighting.GlobalShadows = false
    end)

    local gNV = Tabs.tanke:AddLeftGroupbox("夜视")
    gNV:AddToggle("NV_ON", {
        Text = "强制夜视",
        Default = false,
        Callback = function(v)
            NV.On = v
            if v then
                if not orig then remember() end
                N("夜视", "已开启, 每帧强制覆盖")
            else
                restore()
                N("夜视", "已关闭, 恢复原光照")
            end
        end,
    })
end)
if not okNV then
    pcall(function() N("夜视", "加载报错: " .. tostring(errNV), 8) end)
end

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({"MenuKeybind"})
ThemeManager:SetFolder("WantedHub")
SaveManager:SetFolder("WantedHub/specific-game")
SaveManager:SetSubFolder("specific-place")

SaveManager:BuildConfigSection(Tabs.UI)
ThemeManager:ApplyToTab(Tabs.UI)
SaveManager:LoadAutoloadConfig()

local AFKPlayers = game:GetService("Players")
local AFKVirtualUser = game:GetService("VirtualUser")
local AFKLocalPlayer = AFKPlayers.LocalPlayer

AFKLocalPlayer.Idled:Connect(function()
    
    pcall(function()
        AFKVirtualUser:CaptureController()
        AFKVirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
    print("AFKOK")
end)

print("okAFK")

task.spawn(function()
    local TranslationMap = {
        -- ================= 顶部与全局 =================
        ["Search"] = "搜索",
        ["Search..."] = "搜索...",
        ["Toggle"] = "开关",
        ["Lock"] = "锁定",
        
        -- ================= 配置页 (Configuration) =================
        ["Configuration"] = "配置管理",
        ["Config name"] = "配置名称",
        ["Enter config name..."] = "在此输入配置名称...",
        ["Create config"] = "创建配置",
        ["Config list"] = "配置列表",
        ["Load config"] = "加载配置",
        ["Overwrite config"] = "覆盖配置",
        ["Delete config"] = "删除配置",
        ["Refresh list"] = "刷新列表",
        ["Set as autoload"] = "设为自动加载",
        ["Reset autoload"] = "重置自动加载",
        ["Config JSON"] = "配置 JSON 代码",
        ["Import config"] = "导入配置",
        ["Export current config"] = "导出当前配置",
        
        -- ================= 主题页 (Themes) =================
        ["Themes"] = "主题设置",
        ["Background color"] = "背景颜色",
        ["Main color"] = "主要颜色",
        ["Outline color"] = "轮廓颜色",
        ["Accent color"] = "强调色",
        ["Font color"] = "字体颜色",
        ["Secondary font color"] = "次级字体颜色",
        
        -- 主题操作按钮 & 列表
        ["Theme list"] = "主题列表",
        ["Load theme"] = "加载主题",
        ["Overwrite theme"] = "覆盖主题",
        ["Delete theme"] = "删除主题",
        ["Set as default"] = "设为默认",
        ["Reset default"] = "重置默认",
        ["Import theme"] = "导入主题",
        ["Export current theme"] = "导出当前主题",
        ["Background Image"] = "背景图片",
        ["Theme JSON"] = "主题 JSON",
        ["Custom theme name"] = "自定义主题名称",
        ["Create theme"] = "创建主题",
        ["Custom themes"] = "自定义主题列表",
        
        -- ================= 内置主题预设 =================
        ["Default"] = "默认",
        ["BBot"] = "BBot",
        ["Fatality"] = "Fatality",
        ["Jester"] = "小丑",
        ["Mint"] = "薄荷",
        ["Tokyo Night"] = "东京之夜",
        ["Ubuntu"] = "乌班图",
        ["Quartz"] = "石英",
        ["Nord"] = "北欧",
        ["Dracula"] = "德古拉",
        ["Monokai"] = "莫诺卡",
        ["Gruvbox"] = "格鲁夫",
        ["Solarized"] = "日光",
        ["Catppuccin"] = "卡布奇诺",
        ["One Dark"] = "暗黑一号",
        ["Cyberpunk"] = "赛博朋克",
        ["Oceanic Next"] = "海洋之心",
        ["Material"] = "质感",
        
        -- ================= 字体类型翻译 (Font Face) =================
        ["Font Face"] = "字体类型",
        ["Code"] = "代码",
        ["BuilderSans"] = "建筑无衬线",
        ["Fantasy"] = "幻想",
        ["Gotham"] = "哥谭",
        ["Jura"] = "朱拉",
        ["Roboto"] = "罗博图",
        ["RobotoMono"] = "罗博图等宽",
        ["SourceSans"] = "思源无衬线",
        ["Inter"] = "因特",
        ["Arial"] = "黑体",
        
        -- ================= 其他 =================
        ["None"] = "无",
        ["none"] = "无"
    }

    local function TranslateObj(obj)
        if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then return end
        
        local function apply()
            -- 1. 处理普通文本
            local txt = obj.Text
            if txt and txt ~= "" then
                if TranslationMap[txt] then
                    obj.Text = TranslationMap[txt]
                else
                    -- 正则模糊匹配
                    if txt:find("Current autoload config:") then
                        obj.Text = txt:gsub("Current autoload config:", "当前自动加载配置："):gsub("none", "无")
                    elseif txt:find("Current default theme:") then
                        obj.Text = txt:gsub("Current default theme:", "当前默认主题："):gsub("none", "无")
                    elseif txt:find("Contrast check:") then
                        local newTxt = txt:gsub("Contrast check:", "对比度检查：")
                        newTxt = newTxt:gsub("good", "良好"):gsub("bad", "差"):gsub("excellent", "极佳")
                        obj.Text = newTxt
                    end
                end
            end
            
            if obj:IsA("TextBox") then
                local ph = obj.PlaceholderText
                if ph and ph ~= "" and TranslationMap[ph] then
                    obj.PlaceholderText = TranslationMap[ph]
                end
            end
        end
        
        apply()
        
        -- 监听变化，防止刷新
        obj:GetPropertyChangedSignal("Text"):Connect(apply)
        if obj:IsA("TextBox") then
            obj:GetPropertyChangedSignal("PlaceholderText"):Connect(apply)
        end
    end

    local function HookGui(gui)
        if not gui then return end
        for _, obj in ipairs(gui:GetDescendants()) do
            TranslateObj(obj)
        end
        gui.DescendantAdded:Connect(TranslateObj)
    end

    task.wait(2)
    
    local CoreGui = game:GetService("CoreGui")
    local PlayerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    
    HookGui(CoreGui)
    HookGui(PlayerGui)
    
    local ok, gethui = pcall(function() return gethui() end)
    if ok and gethui then HookGui(gethui()) end
end)

-- ========== 太极魂环（补） ==========

-- ==========================================
-- 太极魂环 (hunhuanTab)
-- ==========================================
do
    local SR_LP = LocalPlayer or (Players and Players.LocalPlayer) or game:GetService("Players").LocalPlayer
    local SR = {
        on = false,
        size = 5,
        taiji = 0.62,
        halo = 0.98,
        inner = 0.80,
        spin = 36,
        invert = false,
    }
    local plate, sGui, sRoot, sLastChar
    local sSpinA, sSpinB = 0, 0

    local function srNew(class, props, parent)
        local o = Instance.new(class)
        if props then
            for k, v in pairs(props) do o[k] = v end
        end
        if parent then o.Parent = parent end
        return o
    end

    local function srFit(frame, s)
        frame.Size = UDim2.fromScale(s, s)
        frame.Position = UDim2.fromScale((1 - s) / 2, (1 - s) / 2)
    end

    local function srCircle(parent, s, cx, cy, color)
        local f = srNew("Frame", {
            Size = UDim2.fromScale(s, s),
            Position = UDim2.fromScale(cx, cy),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
        }, parent)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = f
        return f
    end

    local LIGHT = Color3.fromRGB(245, 245, 250)
    local DARK = Color3.fromRGB(12, 12, 16)

    local function drawTaiji(body, WHITE, BLACK)
        local N = 100
        for j = 0, N - 1 do
            local y = (j + 0.5) / N
            local dy = y - 0.5
            local w2 = 0.25 - dy * dy
            if w2 > 0 then
                local w = math.sqrt(w2)
                local x0, x1 = 0.5 - w + 0.002, 0.5 + w - 0.002
                local s
                if y < 0.5 then
                    local t = 0.0625 - (y - 0.25) ^ 2
                    s = 0.5 + (t > 0 and math.sqrt(t) or 0)
                else
                    local t = 0.0625 - (y - 0.75) ^ 2
                    s = 0.5 - (t > 0 and math.sqrt(t) or 0)
                end
                local edge = math.clamp(s, x0, x1)
                if edge - x0 > 0.004 then
                    srNew("Frame", {
                        Size = UDim2.fromScale(edge - x0, 1 / N),
                        Position = UDim2.fromScale(x0, j / N),
                        BackgroundColor3 = BLACK,
                        BorderSizePixel = 0,
                    }, body)
                end
                if x1 - edge > 0.004 then
                    srNew("Frame", {
                        Size = UDim2.fromScale(x1 - edge, 1 / N),
                        Position = UDim2.fromScale(edge, j / N),
                        BackgroundColor3 = WHITE,
                        BorderSizePixel = 0,
                    }, body)
                end
            end
        end
        -- 鱼眼
        srCircle(body, 0.11, 0.445, 0.195, WHITE)
        srCircle(body, 0.11, 0.445, 0.695, BLACK)
    end

    local function buildGui(part)
        local sg = srNew("SurfaceGui", {
            Face = Enum.NormalId.Top,
            SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
            PixelsPerStud = 110,
            LightInfluence = 0,
        }, part)

        local root = srNew("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, sg)

        local halo = srNew("Frame", {
            Size = UDim2.fromScale(SR.halo, SR.halo),
            Position = UDim2.fromScale((1 - SR.halo) / 2, (1 - SR.halo) / 2),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, root)
        Instance.new("UICorner", halo).CornerRadius = UDim.new(1, 0)
        local hs = srNew("UIStroke", { Thickness = 6, Color = Color3.fromRGB(255, 255, 255), Transparency = 0.15 }, halo)
        srNew("UIGradient", {
            Rotation = 0,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 210, 235)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
            }),
        }, hs)

        local inner = srNew("Frame", {
            Size = UDim2.fromScale(SR.inner, SR.inner),
            Position = UDim2.fromScale((1 - SR.inner) / 2, (1 - SR.inner) / 2),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, root)
        Instance.new("UICorner", inner).CornerRadius = UDim.new(1, 0)
        srNew("UIStroke", { Thickness = 2, Color = Color3.fromRGB(230, 235, 250), Transparency = 0.35 }, inner)

        local dots = {}
        for i = 1, 8 do
            local d = srCircle(root, 0.032, 0.484, 0.484, Color3.fromRGB(255, 255, 255))
            dots[i] = d
        end

        local taiji = srNew("Frame", {
            Size = UDim2.fromScale(SR.taiji, SR.taiji),
            Position = UDim2.fromScale((1 - SR.taiji) / 2, (1 - SR.taiji) / 2),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, root)

        local WHITE, BLACK
        if SR.invert then
            WHITE, BLACK = DARK, LIGHT
        else
            WHITE, BLACK = LIGHT, DARK
        end
        drawTaiji(taiji, WHITE, BLACK)

        local rim = srNew("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, taiji)
        Instance.new("UICorner", rim).CornerRadius = UDim.new(1, 0)
        srNew("UIStroke", { Thickness = 3, Color = Color3.fromRGB(255, 255, 255), Transparency = 0.2 }, rim)

        return { gui = sg, root = root, halo = halo, inner = inner, dots = dots, taiji = taiji }
    end

    local function destroyRing()
        if plate then pcall(function() plate:Destroy() end) end
        plate, sGui, sRoot = nil, nil, nil
    end

    local function buildRing()
        destroyRing()
        local char = SR_LP and SR_LP.Character
        local hrp = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
        if not hrp then return false end

        local r = SR.size
        plate = srNew("Part", {
            Name = "sr_soulring",
            Size = Vector3.new(r * 2, 0.05, r * 2),
            Transparency = 1,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            Massless = true,
            Anchored = true,
            CastShadow = false,
            CFrame = hrp.CFrame * CFrame.new(0, -3, 0),
            Parent = workspace,
        })
        sGui = buildGui(plate)
        sRoot = sGui.root
        return true
    end

    RunService.Heartbeat:Connect(function(dt)
        if not SR.on then
            if plate then destroyRing() end
            return
        end
        local char = SR_LP and SR_LP.Character
        if char ~= sLastChar then
            sLastChar = char
            destroyRing()
        end
        if not plate or not plate.Parent then
            if not buildRing() then
                SR_FAILS = (SR_FAILS or 0) + 1
                if SR_FAILS == 20 then
                    pcall(function()
                        game:GetService("StarterGui"):SetCore("SendNotification", {
                            Title = "魂环",
                            Text = "没有角色，等复活后再开",
                            Duration = 3,
                        })
                    end)
                end
                return
            end
        end
        if not sRoot then return end

        if plate and plate.Size.X ~= SR.size * 2 then
            plate.Size = Vector3.new(SR.size * 2, 0.05, SR.size * 2)
        end

        -- 用 Part 的 CFrame 旋转(最稳), 不依赖 GUI 的 Rotation
        local hrp = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
        if hrp and plate and plate.Parent then
            plate.CFrame = hrp.CFrame * CFrame.new(0, -3, 0) * CFrame.Angles(0, math.rad(sSpinA), 0)
        end
        srFit(sGui.halo, SR.halo)
        srFit(sGui.inner, SR.inner)
        srFit(sGui.taiji, SR.taiji)

        sSpinA = (sSpinA + SR.spin * dt) % 360
        sSpinB = (sSpinB - SR.spin * 1.6 * dt) % 360
        sRoot.Rotation = sSpinA
        sGui.taiji.Rotation = sSpinB
        sGui.inner.Rotation = sSpinA * 1.8

        local t = os.clock()
        for i, d in ipairs(sGui.dots) do
            local a = math.rad(sSpinA * 2 + i * 45)
            d.Position = UDim2.fromScale(0.5 + math.cos(a) * 0.4625 - 0.016, 0.5 + math.sin(a) * 0.4625 - 0.016)
            d.BackgroundTransparency = 0.15 + 0.35 * (0.5 + 0.5 * math.sin(t * 4 + i))
        end
    end)

    local srBox = Tabs.hunhuan:AddLeftGroupbox("魂环")
    srBox:AddToggle("SR_On", {
        Text = "魂环",
        Default = false,
        Tooltip = "脚底太极魂环",
        Callback = function(v)
            SR.on = v
            if not v then destroyRing() end
        end,
    })
    srBox:AddSlider("SR_Size", {
        Text = "整体半径(格)",
        Default = 5,
        Min = 2,
        Max = 16,
        Rounding = 0,
        Callback = function(v) SR.size = v end,
    })
    srBox:AddSlider("SR_Taiji", {
        Text = "太极大小",
        Default = 0.62,
        Min = 0.30,
        Max = 0.95,
        Rounding = 2,
        Callback = function(v) SR.taiji = v end,
    })
    srBox:AddSlider("SR_Halo", {
        Text = "外环大小",
        Default = 0.98,
        Min = 0.60,
        Max = 1.00,
        Rounding = 2,
        Callback = function(v) SR.halo = v end,
    })
    srBox:AddSlider("SR_Inner", {
        Text = "内环大小",
        Default = 0.80,
        Min = 0.30,
        Max = 0.90,
        Rounding = 2,
        Callback = function(v) SR.inner = v end,
    })
    srBox:AddSlider("SR_Spin", {
        Text = "转速(°/s)",
        Default = 36,
        Min = 0,
        Max = 400,
        Rounding = 0,
        Callback = function(v) SR.spin = v end,
    })

    local srLook = Tabs.hunhuan:AddRightGroupbox("外观")
    srLook:AddDropdown("SR_Invert", {
        Text = "配色",
        Values = { "黑在左", "白在左" },
        Default = "黑在左",
        Multi = false,
        Callback = function(v)
            SR.invert = (v == "白在左")
            if SR.on then destroyRing() end
        end,
    })
    srLook:AddButton({
        Text = "关闭魂环",
        Func = function()
            SR.on = false
            destroyRing()
        end,
    })
    srLook:AddLabel("开/关、尺寸、转速都在左边")
end
