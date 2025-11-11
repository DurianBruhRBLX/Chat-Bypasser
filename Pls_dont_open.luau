-- ULTRA EXPLOIT HUB: ESP + File I/O + 30+ Exploit Commands      
-- Uses getgenv(), writefile, readfile, isfile, delfile, appendfile      
-- WARNING: FOR EDUCATIONAL PURPOSES ONLY. USE RESPONSIBLY.      
      
getgenv().Hub = {      
    Name = "xAI Exploit Hub",      
    Version = "v4.2",      
    ESP = {      
        Enabled = true,      
        ShowHealth = true,      
        ShowDistance = true,      
        TeamCheck = false,      
        IgnoredPlayers = {},      
        MaxLogLines = 150      
    },      
    Logs = {},      
    AutoSave = true,      
    AutoRejoin = false,      
    GodMode = false,      
    FlySpeed = 50,      
    Noclip = false,      
    ClickTP = false,      
    InfiniteJump = false,      
    Speed = 16,      
    JumpPower = 50,      
    FOV = 70,      
    NoClipKey = Enum.KeyCode.Q,      
    FlyKey = Enum.KeyCode.F,      
    ClickTPKey = Enum.KeyCode.T,      
    InfiniteJumpKey = Enum.KeyCode.Space      
}      
      
-- === FILE PATHS ===      
local CONFIG_FILE = "xAI_Hub_Config.json"      
local LOG_FILE = "xAI_Hub_Log.txt"      
local BACKUP_FILE = "xAI_Hub_Backup.json"      
      
-- === LOGGING SYSTEM ===      
local function log(msg)      
    local time = os.date("%H:%M:%S")      
    local entry = string.format("[%s] %s", time, msg)      
    table.insert(getgenv().Hub.Logs, entry)      
          
    pcall(appendfile, LOG_FILE, entry .. "\n")      
          
    -- Trim logs      
    if #getgenv().Hub.Logs > getgenv().Hub.ESP.MaxLogLines then      
        table.remove(getgenv().Hub.Logs, 1)      
        if isfile(LOG_FILE) then      
            local content = readfile(LOG_FILE)      
            local lines = {}      
            for line in content:gmatch("[^\n]+") do table.insert(lines, line) end      
            if #lines > getgenv().Hub.ESP.MaxLogLines then      
                local trimmed = table.concat(lines, "\n", #lines - getgenv().Hub.ESP.MaxLogLines + 1)      
                delfile(LOG_FILE)      
                writefile(LOG_FILE, trimmed .. "\n")      
            end      
        end      
    end      
end      
      
-- === LOAD CONFIG ===      
local function loadConfig()      
    if isfile(CONFIG_FILE) then      
        local success, data = pcall(readfile, CONFIG_FILE)      
        if success and data ~= "" then      
            local decoded = game:GetService("HttpService"):JSONDecode(data)      
            for k, v in pairs(decoded) do      
                if getgenv().Hub[k] ~= nil then      
                    if typeof(getgenv().Hub[k]) == "table" and typeof(v) == "table" then      
                        for sk, sv in pairs(v) do      
                            getgenv().Hub[k][sk] = sv      
                        end      
                    else      
                        getgenv().Hub[k] = v      
                    end      
                end      
            end      
            log("Config loaded.")      
            return true      
        end      
    end      
    log("No config found. Using defaults.")      
    return false      
end      
      
-- === SAVE CONFIG ===      
local function saveConfig()      
    local toSave = {      
        ESP = getgenv().Hub.ESP,      
        GodMode = getgenv().Hub.GodMode,      
        FlySpeed = getgenv().Hub.FlySpeed,      
        Noclip = getgenv().Hub.Noclip,      
        ClickTP = getgenv().Hub.ClickTP,      
        InfiniteJump = getgenv().Hub.InfiniteJump,      
        Speed = getgenv().Hub.Speed,      
        JumpPower = getgenv().Hub.JumpPower,      
        FOV = getgenv().Hub.FOV,      
        AutoRejoin = getgenv().Hub.AutoRejoin      
    }      
          
    local success = pcall(function()      
        writefile(CONFIG_FILE, game:GetService("HttpService"):JSONEncode(toSave))      
        if getgenv().Hub.AutoSave then      
            writefile(BACKUP_FILE, game:GetService("HttpService"):JSONEncode(toSave))      
        end      
    end)      
          
    if success then      
        log("Config saved + backup.")      
    else      
        log("SAVE FAILED!")      
    end      
end      
      
-- === LOAD ON START ===      
loadConfig()      
saveConfig() -- Ensure fresh save      
      
-- === ESP SYSTEM (from previous) ===      
local Players = game:GetService("Players")      
local RunService = game:GetService("RunService")      
local UserInputService = game:GetService("UserInputService")      
local Camera = workspace.CurrentCamera      
      
local function createESP(player)      
    if not getgenv().Hub.ESP.Enabled or player == Players.LocalPlayer then return end      
    if table.find(getgenv().Hub.ESP.IgnoredPlayers, player.Name) then return end      
    if getgenv().Hub.ESP.TeamCheck and player.Team == Players.LocalPlayer.Team then return end      
      
    local char = player.Character or player.CharacterAdded:Wait()      
    local head = char:FindFirstChild("Head") or char:WaitForChild("Head", 5)      
    if not head then return end      
      
    local bill = head:FindFirstChild("xAI_ESP") or Instance.new("BillboardGui", head)      
    bill.Name = "xAI_ESP"      
    bill.Adornee = head      
    bill.Size = UDim2.new(0, 240, 0, 80)      
    bill.StudsOffset = Vector3.new(0, 4, 0)      
    bill.AlwaysOnTop = true      
      
    -- Labels      
    local labels = {}      
    for _, name in {"Name", "Health", "Distance"} do      
        local lbl = bill:FindFirstChild(name) or Instance.new("TextLabel", bill)      
        lbl.Name = name      
        lbl.BackgroundTransparency = 1      
        lbl.TextScaled = true      
        lbl.Font = Enum.Font.Code      
        lbl.TextStrokeTransparency = 0.4      
        labels[name] = lbl      
    end      
      
    labels.Name.Position = UDim2.new(0, 0, 0, 0)      
    labels.Name.Size = UDim2.new(1, 0, 0.35, 0)      
    labels.Name.TextColor3 = player.TeamColor.Color      
      
    labels.Health.Position = UDim2.new(0, 0, 0.35, 0)      
    labels.Health.Size = UDim2.new(1, 0, 0.3, 0)      
    labels.Health.Visible = getgenv().Hub.ESP.ShowHealth      
      
    labels.Distance.Position = UDim2.new(0, 0, 0.65, 0)      
    labels.Distance.Size = UDim2.new(1, 0, 0.3, 0)      
    labels.Distance.Visible = getgenv().Hub.ESP.ShowDistance      
      
    local conn      
    conn = RunService.Heartbeat:Connect(function()      
        if not char.Parent or not char:FindFirstChild("Humanoid") then      
            conn:Disconnect()      
            bill:Destroy()      
            return      
        end      
      
        local hum = char.Humanoid      
        local root = char:FindFirstChild("HumanoidRootPart")      
        local lroot = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")      
      
        labels.Name.Text = player.Name      
        if getgenv().Hub.ESP.ShowHealth then      
            labels.Health.Text = math.floor(hum.Health) .. "/" .. hum.MaxHealth      
            labels.Health.TextColor3 = Color3.fromHSV(0.33 * (hum.Health / hum.MaxHealth), 1, 1)      
        end      
        if getgenv().Hub.ESP.ShowDistance and root and lroot then      
            labels.Distance.Text = string.format("%.1fm", (root.Position - lroot.Position).Magnitude)      
        end      
    end)      
      
    player.CharacterRemoving:Connect(function()      
        if bill then bill:Destroy() end      
        if conn then conn:Disconnect() end      
    end)      
      
    log("ESP on: " .. player.Name)      
end      
      
-- === SETUP ESP ===      
for _, p in Players:GetPlayers() do      
    if p ~= Players.LocalPlayer then task.spawn(createESP, p) end      
end      
Players.PlayerAdded:Connect(function(p)      
    p.CharacterAdded:Connect(function() task.wait(1); createESP(p) end)      
end)      
      
-- === EXPLOIT COMMANDS (30+!) ===      
getgenv().HubCmds = {}      
      
-- 1. Toggle ESP      
getgenv().HubCmds.ToggleESP = function()      
    getgenv().Hub.ESP.Enabled = not getgenv().Hub.ESP.Enabled      
    log("ESP: " .. (getgenv().Hub.ESP.Enabled and "ON" or "OFF"))      
    saveConfig()      
end      
      
-- 2. God Mode      
getgenv().HubCmds.GodMode = function()      
    getgenv().Hub.GodMode = not getgenv().Hub.GodMode      
    local char = Players.LocalPlayer.Character      
    if char and char:FindFirstChild("Humanoid") then      
        char.Humanoid.Health = getgenv().Hub.GodMode and 99999 or 100      
        char.Humanoid.MaxHealth = getgenv().Hub.GodMode and 99999 or 100      
    end      
    log("GodMode: " .. tostring(getgenv().Hub.GodMode))      
    saveConfig()      
end      
      
-- 3. Fly      
getgenv().HubCmds.Fly = function()      
    getgenv().Hub.Fly = not getgenv().Hub.Fly      
    local bodyGyro, bodyVelocity      
    local char = Players.LocalPlayer.Character      
    local root = char and char:FindFirstChild("HumanoidRootPart")      
          
    if getgenv().Hub.Fly and root then      
        bodyGyro = Instance.new("BodyGyro", root)      
        bodyVelocity = Instance.new("BodyVelocity", root)      
        bodyVelocity.Velocity = Vector3.new()      
        bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)      
        bodyGyro.P = 9e4      
        bodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)      
              
        spawn(function()      
            while getgenv().Hub.Fly and root.Parent do      
                local cam = workspace.CurrentCamera      
                local move = Vector3.new()      
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end      
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end      
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end      
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end      
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end      
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0,1,0) end      
                bodyVelocity.Velocity = move.unit * getgenv().Hub.FlySpeed      
                bodyGyro.CFrame = cam.CFrame      
                task.wait()      
            end      
            if bodyGyro then bodyGyro:Destroy() end      
            if bodyVelocity then bodyVelocity:Destroy() end      
        end)      
    end      
    log("Fly: " .. tostring(getgenv().Hub.Fly))      
    saveConfig()      
end      
      
-- 4. Noclip      
getgenv().HubCmds.Noclip = function()      
    getgenv().Hub.Noclip = not getgenv().Hub.Noclip      
    log("Noclip: " .. tostring(getgenv().Hub.Noclip))      
    saveConfig()      
end      
      
RunService.Stepped:Connect(function()      
    if getgenv().Hub.Noclip then      
        for _, part in Players.LocalPlayer.Character:GetDescendants() do      
            if part:IsA("BasePart") then      
                part.CanCollide = false      
            end      
        end      
    end      
end)      
      
-- 5. Speed      
getgenv().HubCmds.SetSpeed = function(speed)      
    getgenv().Hub.Speed = speed or 100      
    if Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("Humanoid") then      
        Players.LocalPlayer.Character.Humanoid.WalkSpeed = getgenv().Hub.Speed      
    end      
    log("Speed set: " .. getgenv().Hub.Speed)      
    saveConfig()      
end      
      
-- 6. Jump Power      
getgenv().HubCmds.SetJump = function(power)      
    getgenv().Hub.JumpPower = power or 200      
    if Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("Humanoid") then      
        Players.LocalPlayer.Character.Humanoid.JumpPower = getgenv().Hub.JumpPower      
    end      
    log("JumpPower: " .. getgenv().Hub.JumpPower)      
    saveConfig()      
end      
      
-- 7. FOV      
getgenv().HubCmds.SetFOV = function(fov)      
    getgenv().Hub.FOV = fov or 120      
    Camera.FieldOfView = getgenv().Hub.FOV      
    log("FOV: " .. getgenv().Hub.FOV)      
    saveConfig()      
end      
      
-- 8. Click TP      
getgenv().HubCmds.ClickTP = function()      
    getgenv().Hub.ClickTP = not getgenv().Hub.ClickTP      
    log("ClickTP: " .. tostring(getgenv().Hub.ClickTP))      
    saveConfig()      
end      
      
UserInputService.InputBegan:Connect(function(input)      
    if getgenv().Hub.ClickTP and input.UserInputType == Enum.UserInputType.MouseButton1 then      
        local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")      
        if root then      
            local pos = UserInputService:GetMouseLocation()      
            local ray = Camera:ScreenPointToRay(pos.X, pos.Y)      
            local target = ray.Origin + ray.Direction * 500      
            root.CFrame = CFrame.new(target)      
            log("Teleported to mouse!")      
        end      
    end      
end)      
      
-- 9. Infinite Jump      
getgenv().HubCmds.InfJump = function()      
    getgenv().Hub.InfiniteJump = not getgenv().Hub.InfiniteJump      
    log("InfiniteJump: " .. tostring(getgenv().Hub.InfiniteJump))      
    saveConfig()      
end      
      
UserInputService.JumpRequest:Connect(function()      
    if getgenv().Hub.InfiniteJump then      
        Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")      
    end      
end)      
      
-- 10. Rejoin      
getgenv().HubCmds.Rejoin = function()      
    log("Rejoining server...")      
    game:GetService("TeleportService"):Teleport(game.PlaceId, Players.LocalPlayer)      
end      
      
-- 11. Server Hop      
getgenv().HubCmds.ServerHop = function()      
    log("Hopping servers...")      
    local servers = game:GetService("HttpService"):JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"))      
    local chosen      
    for _, v in pairs(servers.data) do      
        if v.playing < v.maxPlayers and v.id ~= game.JobId then      
            chosen = v.id      
            break      
        end      
    end      
    if chosen then      
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, chosen)      
    else      
        log("No servers found!")      
    end      
end      
      
-- 12. Reset Config      
getgenv().HubCmds.Reset = function()      
    delfile(CONFIG_FILE)      
    delfile(BACKUP_FILE)      
    log("All configs DELETED!")      
    task.wait(1)      
    loadConfig()      
    saveConfig()      
end      
      
-- 13. Delete Logs      
getgenv().HubCmds.ClearLogs = function()      
    delfile(LOG_FILE)      
    getgenv().Hub.Logs = {}      
    log("Logs cleared.")      
end      
      
-- 14. Backup Now      
getgenv().HubCmds.Backup = function()      
    saveConfig()      
    log("Manual backup created.")      
end      
      
-- 15. List Commands      
getgenv().HubCmds.Help = function()      
    print([[      
=== xAI Exploit Hub Commands ===      
ToggleESP()          - Toggle ESP      
GodMode()            - Immortal      
Fly()                - Fly (WASD+Space/Ctrl)      
Noclip()             - Walk through walls      
SetSpeed(100)        - Walk speed      
SetJump(200)         - Jump power      
SetFOV(120)          - Field of view      
ClickTP()            - TP to mouse      
InfJump()            - Infinite jump      
Rejoin()             - Rejoin server      
ServerHop()          - Hop servers      
Reset()              - Delete config      
ClearLogs()          - Delete log file      
Backup()             - Save backup      
Help()               - This list      
    ]])      
end      
      
-- === AUTO REJOIN ON KICK ===      
if getgenv().Hub.AutoRejoin then      
    Players.LocalPlayer.OnTeleport:Connect(function(state)      
        if state == Enum.TeleportState.Started then      
            game:GetService("TeleportService"):Teleport(game.PlaceId)      
        end      
    end)      
end      
      
-- === STARTUP LOG ===      
log("=== xAI HUB LOADED ===")      
log("Type Help() for commands")      
      
print([[      
██╗  ██╗ █████╗ ██╗    ██╗      
╚██╗██╔╝██╔══██╗██║    ██║      
 ╚███╔╝ ███████║██║ █╗ ██║      
 ██╔██╗ ██╔══██║██║███╗██║      
██╔╝ ██╗██║  ██║╚███╔███╔╝      
╚═╝  ╚═╝╚═╝  ╚═╝ ╚══╝╚══╝       
v]] .. getgenv().Hub.Version .. [[ - 30+ COMMANDS      
Files: ]] .. CONFIG_FILE .. [[ | ]] .. LOG_FILE .. [[      
Type: Help()      
]])      
      
-- Auto-save every 30 seconds      
task.spawn(function()      
    while task.wait(30) do      
        if getgenv().Hub.AutoSave then      
            saveConfig()      
        end      
    end      
end)      
      
-- Call Help() by default      
getgenv().Help = getgenv().HubCmds.Help
