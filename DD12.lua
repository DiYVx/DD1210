if not game:IsLoaded() then game.Loaded:Wait() end
print("DD12: bắt đầu")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local RS = game:GetService("ReplicatedStorage")
local plr = Players.LocalPlayer

-- ===== MENU =====
local parent = gethui and gethui() or game:GetService("CoreGui")
local old = parent:FindFirstChild("MyMenu")
if old then old:Destroy() end -- tránh tạo trùng khi chạy lại

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Parent = "MyMenu", false, parent

local function new(class, props, p)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = p
    return o
end

local function button(text, props, p)
    local b = new("TextButton", {
        Text = text, Size = UDim2.new(1, 0, 0, 35),
        BackgroundColor3 = Color3.fromRGB(50, 50, 50),
        TextColor3 = Color3.new(1, 1, 1), TextSize = 16
    }, p)
    for k, v in pairs(props or {}) do b[k] = v end
    return b
end

local frame = new("Frame", {
    Size = UDim2.fromOffset(220, 115), Position = UDim2.new(0.5, -110, 0.5, -60),
    BackgroundColor3 = Color3.fromRGB(25, 25, 25), Active = true, Draggable = true
}, gui)
new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, frame)
button("BLOX FRUITS", {AutoButtonColor = false}, frame)

local toggleMenu = button("MENU", {Size = UDim2.fromOffset(40, 40), Position = UDim2.fromOffset(10, 100)}, gui)
local UIS = game:GetService("UserInputService")
local drag, start, origin, moved
toggleMenu.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        drag, start, origin, moved = i, i.Position, toggleMenu.Position, false
    end
end)
UIS.InputChanged:Connect(function(i)
    -- cảm ứng: đúng ngón đang giữ; chuột: sự kiện di chuyển riêng
    if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local d = i.Position - start
        if d.Magnitude > 8 then moved = true end
        if moved then
            toggleMenu.Position = origin + UDim2.fromOffset(d.X, d.Y)
        end
    end
end)
UIS.InputEnded:Connect(function(i)
    if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseButton1) then drag = nil end
end)
toggleMenu.Activated:Connect(function()
    if not moved then frame.Visible = not frame.Visible end -- kéo thì không đóng/mở
    moved = false
end)

-- ===== FARM HITBOX =====
local SIZE = Vector3.new(50, 50, 50)
local hitbox, saved = false, {}

local function restore()
    for part, d in pairs(saved) do
        if part.Parent then
            part.Size, part.Transparency, part.CanCollide = d[1], d[2], d[3]
        end
    end
    table.clear(saved)
end

local hb = button("Farm Hitbox: OFF", nil, frame)
hb.Activated:Connect(function()
    hitbox = not hitbox
    hb.Text = "Farm Hitbox: " .. (hitbox and "ON" or "OFF")
    if not hitbox then restore() end
end)

task.spawn(function() -- một vòng lặp duy nhất, bật/tắt nhanh không bị chạy trùng
    while gui.Parent do
        local folder = workspace:FindFirstChild("Enemies")
        if hitbox and folder then
            for _, m in ipairs(folder:GetChildren()) do
                local h, r = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
                if h and r and h.Health > 0 and not saved[r] then
                    saved[r] = {r.Size, r.Transparency, r.CanCollide}
                    r.Size, r.Transparency, r.CanCollide = SIZE, 1, false
                end
            end
        end
        task.wait(1)
    end
    restore()
end)

-- ===== QUEST (Sea 1) =====
local Quests = require(RS:WaitForChild("Quests"))
local status = button("Trạng thái: chờ", {TextSize = 12, TextWrapped = true}, frame)
frame.Size = UDim2.fromOffset(220, 155)

local V = Vector3.new
local GIVERS = { -- vị trí NPC giao quest
    BanditQuest1 = V(1059,16,1550), JungleQuest = V(-1598,37,153),
    BuggyQuest1 = V(-1141,5,3831), DesertQuest = V(894,6,4392),
    SnowQuest = V(1389,88,-1297), MarineQuest2 = V(-5039,29,4324),
    SkyQuest = V(-4839,718,-2619), PrisonerQuest = V(5309,2,475),
    ColosseumQuest = V(-1580,7,-2986), MagmaQuest = V(-5313,12,8515),
    FishmanQuest = V(61123,18,1569), SkyExp1Quest = V(-4722,845,-1954),
    SkyExp2Quest = V(-7906,5635,-1411), FountainQuest = V(5259,39,4050),
}

local function pick()
    local lv, best = plr.Data.Level.Value, nil
    for name, pos in pairs(GIVERS) do
        for id, q in pairs(Quests[name] or {}) do
            local mob, count = next(q.Task)
            if count > 1 and q.LevelReq <= lv and (not best or q.LevelReq > best[1]) then
                -- quest này có NPC thứ hai nằm ở Upper Sky
                local at = (name == "SkyExp1Quest" and id == 2) and V(-7859,5545,-381) or pos
                best = {q.LevelReq, mob, name, id, at}
            end
        end
    end
    status.Text = best and ("Lv " .. lv .. " → " .. best[2]) or "Không tìm thấy quest"
    return best
end

local function clean(name) -- bỏ hậu tố "[Lv. X]"
    return (name:gsub("%s*%[.-%]", ""))
end

local function findMob(name, pos)
    local best, dist = nil, math.huge
    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        local h, r = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
        if clean(m.Name) == name and h and r and h.Health > 0 and (r.Position - pos).Magnitude < dist then
            best, dist = r.Position, (r.Position - pos).Magnitude
        end
    end
    if best then return best, true end
    local spawns = workspace._WorldOrigin:FindFirstChild("EnemySpawns")
    for _, s in ipairs(spawns and spawns:GetChildren() or {}) do
        if clean(s.Name) == name then return s.Position, false end
    end
end

-- ===== DI CHUYỂN / CỔNG =====
local ENTRANCES = { -- theo PlaceId của từng Sea
    [2753915549] = {
        Vector3.new(61163.9, 11.7, 1819.8), Vector3.new(3864.7, 6.7, -1926.2),
        Vector3.new(-4607.8, 872.5, -1667.6), Vector3.new(-7894.6, 5547.1, -380.3),
    },
    [4442272183] = {
        Vector3.new(923.2, 127, 32852.8), Vector3.new(-6508.6, 89, -132.8),
    },
}
local lastGate = 0

local function moveTo(root, goal, dt)
    local offset = goal - root.Position
    local gate, best = nil, offset.Magnitude - 2000 -- chỉ dùng cổng nếu rút ngắn >2000
    for _, p in ipairs(ENTRANCES[game.PlaceId] or {}) do
        local d = (goal - p).Magnitude
        if d < best then gate, best = p, d end
    end
    root.AssemblyLinearVelocity = Vector3.zero
    if gate then
        if os.clock() - lastGate > 3 then
            lastGate = os.clock()
            task.spawn(function() RS.Remotes.CommF_:InvokeServer("requestEntrance", gate) end)
        end
        return math.huge
    end
    if offset.Magnitude > 0 then
        root.CFrame += offset.Unit * math.min(offset.Magnitude, 300 * dt)
    end
    return offset.Magnitude
end

-- ===== AUTO FARM =====
local farming, last, lastQuest, current = false, 0, 0, nil

local farm = button("Auto Farm: OFF", nil, frame)
farm.Activated:Connect(function()
    farming = not farming
    farm.Text = "Auto Farm: " .. (farming and "ON" or "OFF")
end)

local conn
local function step(dt)
    if not gui.Parent then return conn:Disconnect() end
    local char = plr.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (farming and root and hum and hum.Health > 0) then return end

    if not plr.PlayerGui.Main.Quest.Visible then
        local q = pick()
        if not q then return end
        if moveTo(root, q[5], dt) < 8 and os.clock() - lastQuest > 1 then
            lastQuest, current = os.clock(), q
            RS.Remotes.CommF_:InvokeServer("StartQuest", q[3], q[4])
        end
        return
    end

    current = current or pick()
    if not current then return end
    local pos, alive = findMob(current[2], root.Position)
    if not pos then return end
    if moveTo(root, pos + Vector3.new(0, 20, 0), dt) > 10 or not alive or os.clock() - last < 0.2 then return end
    last = os.clock()

    for _, t in ipairs(plr.Backpack:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == "Melee" then hum:EquipTool(t) break end
    end
    VirtualUser:CaptureController()
    VirtualUser:ClickButton1(Vector2.new())
end

local busy = false
conn = RunService.Heartbeat:Connect(function(dt)
    if busy then return end -- InvokeServer có thể treo
    busy = true
    local ok, err = pcall(step, dt)
    busy = false
    if not ok then status.Text = tostring(err) end
end)

-- ===== BRING / FAST ATTACK / HAKI / STATS =====
local flags = {}
local target, anchor -- quái đang đánh, điểm gom

for _, name in ipairs({"Bring Mob", "Fast Attack", "Auto Haki", "Auto Melee Stats"}) do
    local b = button(name .. ": OFF", nil, frame)
    b.Activated:Connect(function()
        flags[name] = not flags[name]
        b.Text = name .. (flags[name] and ": ON" or ": OFF")
    end)
end

local function alive(m)
    local h, r = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health > 0 then return r end
end

task.spawn(function()
    while gui.Parent do
        pcall(function()
            local char = plr.Character
            local root = char.HumanoidRootPart
            local hits = {}
            for _, m in ipairs(workspace.Enemies:GetChildren()) do
                local r = alive(m)
                if r and farming and flags["Bring Mob"] and anchor and current
                    and clean(m.Name) == current[2] and (r.Position - anchor.Position).Magnitude < 300 then
                    if sethiddenproperty then pcall(sethiddenproperty, plr, "SimulationRadius", math.huge) end
                    r.CFrame, r.CanCollide = anchor, false
                    r.AssemblyLinearVelocity = Vector3.zero
                    m.Humanoid.WalkSpeed = 0
                end
                if r and (r.Position - root.Position).Magnitude < 60 then
                    table.insert(hits, {m, r})
                end
            end
            if flags["Fast Attack"] and farming and hits[1] and char:FindFirstChildOfClass("Tool") then
                local net = RS.Modules.Net
                net["RE/RegisterAttack"]:FireServer(0)
                net["RE/RegisterHit"]:FireServer(hits[1][2], hits)
            end
        end)
        task.wait(0.15)
    end
end)

task.spawn(function()
    while gui.Parent do
        pcall(function()
            local remote = RS.Remotes.CommF_
            if flags["Auto Haki"] and not plr.Character:FindFirstChild("HasBuso") then
                remote:InvokeServer("Buso")
            end
            local pts = plr.Data.Points.Value
            if flags["Auto Melee Stats"] and pts > 0 then
                remote:InvokeServer("AddPoint", "Melee", pts)
            end
        end)
        task.wait(2)
    end
end)

-- ===== AUTO FARM LV =====
local was, kills, need, tracked = false, 0, 0, {}

local scanned, qn, qm = 0, nil, nil
local function progress() -- đọc "(5/7)" đang hiện trên bảng nhiệm vụ
    if os.clock() - scanned < 1 then return qn, qm end
    scanned, qn, qm = os.clock(), nil, nil
    for _, d in ipairs(plr.PlayerGui:GetDescendants()) do
        local n, m
        if d:IsA("TextLabel") then n, m = d.Text:match("%((%d+)%s*/%s*(%d+)%)") end
        if n then
            local o = d
            while o and o ~= plr.PlayerGui do
                if (o:IsA("GuiObject") and not o.Visible) or (o:IsA("ScreenGui") and not o.Enabled) then break end
                o = o.Parent
            end
            if o == plr.PlayerGui then qn, qm = tonumber(n), tonumber(m) break end
        end
    end
    return qn, qm
end

local function reset()
    current, target, anchor, kills = nil, nil, nil, 0
    table.clear(tracked)
end

step = function(dt)
    if not gui.Parent then return conn:Disconnect() end
    if not farming then was, target = false, nil return end

    local char = plr.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (root and hum and hum.Health > 0) then target = nil return end

    if not was then -- vừa bật: bật hết chức năng hỗ trợ
        was, hitbox = true, true
        for _, n in ipairs({"Bring Mob", "Fast Attack", "Auto Haki"}) do flags[n] = true end
        for _, b in ipairs(gui:GetDescendants()) do
            if b:IsA("TextButton") and (flags[b.Text:match("^(.-): ")] or b.Text:find("^Farm Hitbox")) then
                b.Text = b.Text:gsub("OFF$", "ON")
            end
        end
        target, anchor = nil, nil -- giữ nguyên quest và số đã đếm
    end

    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end

    for m in pairs(tracked) do -- đếm quái đã hạ
        local h = m:FindFirstChildOfClass("Humanoid")
        if not h or h.Health <= 0 then tracked[m] = nil kills += 1 end
    end
    if current and kills >= need then reset() end

    local n, m = progress()
    if current and m == need and n > kills then kills = n end

    if not current then
        local q = pick()
        if not q then return end
        local total = select(2, next(Quests[q[3]][q[4]].Task))
        if m == total then -- đã có quest sẵn: farm tiếp, không quay lại nhận
            current, need, kills = q, total, n
        elseif moveTo(root, q[5], dt) < 8 and os.clock() - lastQuest > 1 then
            lastQuest = os.clock()
            if m then RS.Remotes.CommF_:InvokeServer("AbandonQuest") end
            RS.Remotes.CommF_:InvokeServer("StartQuest", q[3], q[4])
            current, need = q, total
        end
        return
    end
    status.Text = current[2] .. ": " .. kills .. "/" .. need

    local h = target and target.Parent and target.Parent:FindFirstChildOfClass("Humanoid")
    if not (h and h.Health > 0) then target = nil end

    local pos, found = findMob(current[2], root.Position)
    if found and not target then
        for _, m in ipairs(workspace.Enemies:GetChildren()) do
            local r = alive(m)
            if r and (r.Position - pos).Magnitude < 1 then target = r end
        end
    end

    if target and (not anchor or (anchor.Position - target.Position).Magnitude > 300) then
        anchor = target.CFrame
    end
    local goal = target and (flags["Bring Mob"] and anchor.Position or target.Position) or pos
    if not goal or moveTo(root, goal + Vector3.new(0, 20, 0), dt) > 10 or not target then return end

    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        local r = alive(m)
        if r and clean(m.Name) == current[2] and (r.Position - root.Position).Magnitude < 60 then
            tracked[m] = true
        end
    end

    local tool = char:FindFirstChildOfClass("Tool")
    if not tool or tool.ToolTip ~= "Melee" then
        for _, t in ipairs(plr.Backpack:GetChildren()) do
            if t:IsA("Tool") and t.ToolTip == "Melee" then hum:EquipTool(t) break end
        end
    elseif os.clock() - last > 0.2 then
        last = os.clock()
        tool:Activate()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new())
    end
end

-- ===== AUTO ATTACK (khi không farm) =====
local autoAtk = false
local atk = button("Auto Attack: OFF", nil, frame)
atk.Activated:Connect(function()
    autoAtk = not autoAtk
    atk.Text = "Auto Attack: " .. (autoAtk and "ON" or "OFF")
    if autoAtk and not hitbox then
        hitbox = true
        for _, b in ipairs(gui:GetDescendants()) do
            if b:IsA("TextButton") and b.Text:find("^Farm Hitbox") then b.Text = "Farm Hitbox: ON" end
        end
    end
end)

task.spawn(function()
    while gui.Parent do
        pcall(function()
            if not autoAtk or farming then return end
            local char = plr.Character
            local tool = char:FindFirstChildOfClass("Tool")
            if not tool or (tool.ToolTip ~= "Melee" and tool.ToolTip ~= "Sword") then return end
            local hits = {}
            for _, m in ipairs(workspace.Enemies:GetChildren()) do
                local r = alive(m)
                if r and (r.Position - char.HumanoidRootPart.Position).Magnitude < 60 then
                    table.insert(hits, {m, r})
                end
            end
            if not hits[1] then return end
            tool:Activate()
            local net = RS.Modules.Net
            net["RE/RegisterAttack"]:FireServer(0)
            net["RE/RegisterHit"]:FireServer(hits[1][2], hits)
        end)
        task.wait(0.15)
    end
end)

-- ===== GIAO DIỆN DD12 =====
local BG, ROW = Color3.fromRGB(18, 18, 20), Color3.fromRGB(32, 32, 36)
local RED, GRAY = Color3.fromRGB(230, 45, 55), Color3.fromRGB(80, 80, 85)
local function corner(o, r) new("UICorner", {CornerRadius = UDim.new(0, r or 6)}, o) end

local list = {}
for _, c in ipairs(frame:GetChildren()) do
    if c:IsA("TextButton") then table.insert(list, c) end
end
frame:FindFirstChildOfClass("UIListLayout"):Destroy()
frame.Size, frame.Position = UDim2.fromOffset(420, 260), UDim2.new(0.5, -210, 0.5, -130)
frame.BackgroundColor3 = BG
corner(frame, 10)
new("UIStroke", {Color = RED, Thickness = 1.5}, frame)

local pages = {}
local function show(name)
    for n, p in pairs(pages) do p.Visible = n == name end
end

for i, name in ipairs({"Farm", "Chiến đấu", "Chỉ số"}) do
    pages[name] = new("ScrollingFrame", {
        Position = UDim2.fromOffset(115, 45), Size = UDim2.new(1, -123, 1, -52),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()
    }, frame)
    new("UIListLayout", {Padding = UDim.new(0, 5)}, pages[name])
    button(name, {Size = UDim2.fromOffset(100, 35), Position = UDim2.fromOffset(8, 5 + i * 40)}, frame)
        .Activated:Connect(function() show(name) end)
end

for _, b in ipairs(list) do
    if b.Text == "BLOX FRUITS" then
        b.Size = UDim2.new(1, 0, 0, 38)
        b.Text = "DD12"
    else
        local page = (b.Text:find("Hitbox") or b.Text:find("Attack") or b.Text:find("Haki")) and "Chiến đấu"
            or b.Text:find("Stats") and "Chỉ số" or "Farm"
        b.Parent = pages[page]
    end
end
show("Farm")

for _, o in ipairs(frame:GetDescendants()) do
    if o:IsA("TextButton") then
        o.BackgroundColor3, o.BorderSizePixel = ROW, 0
        o.Font, o.TextSize = Enum.Font.GothamMedium, 13
        corner(o)
        if o.Text == "DD12" then
            o.Text, o.TextSize, o.Font = "  DD12 | Blox Fruits", 16, Enum.Font.GothamBold
            o.BackgroundColor3, o.TextColor3 = BG, RED
            o.TextXAlignment = Enum.TextXAlignment.Left
        elseif o.Text:match(": O[NF]F?$") then
            o.TextXAlignment = Enum.TextXAlignment.Left
            new("UIPadding", {PaddingLeft = UDim.new(0, 10)}, o)
            local track = new("Frame", {Size = UDim2.fromOffset(36, 18), Position = UDim2.new(1, -46, 0.5, -9)}, o)
            local knob = new("Frame", {Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1)}, track)
            corner(track, 9)
            corner(knob, 7)
            local function sync()
                local on = o.Text:sub(-2) == "ON"
                track.BackgroundColor3 = on and RED or GRAY
                knob.Position = UDim2.fromOffset(on and 20 or 2, 2)
            end
            o:GetPropertyChangedSignal("Text"):Connect(sync)
            sync()
        end
    end
end

toggleMenu.Text, toggleMenu.TextSize, toggleMenu.Font = "D", 24, Enum.Font.GothamBold
toggleMenu.BackgroundColor3 = RED
corner(toggleMenu, 20)

-- ===== ESP / FRUIT =====
for i, name in ipairs({"Esp", "Fruit/Raid"}) do
    pages[name] = new("ScrollingFrame", {
        Position = UDim2.fromOffset(115, 45), Size = UDim2.new(1, -123, 1, -52), Visible = false,
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()
    }, frame)
    new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, pages[name])
    local tab = button(name, {Size = UDim2.fromOffset(100, 35), Position = UDim2.fromOffset(8, 125 + i * 40),
        BackgroundColor3 = ROW, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 13}, frame)
    corner(tab)
    tab.Activated:Connect(function() show(name) end)
end

local opt = {}
local function toggle(page, name, order)
    local b = button(name .. ": OFF", {BackgroundColor3 = ROW, BorderSizePixel = 0, LayoutOrder = order,
        Font = Enum.Font.GothamMedium, TextSize = 13}, pages[page])
    corner(b)
    b.Activated:Connect(function()
        opt[name] = not opt[name]
        b.Text = name .. (opt[name] and ": ON" or ": OFF")
        b.BackgroundColor3 = opt[name] and RED or ROW
    end)
end
toggle("Esp", "Esp Fruit", 1)
toggle("Fruit/Raid", "Tween Fruit", 2)
toggle("Fruit/Raid", "Auto Store", 3)
toggle("Fruit/Raid", "Auto Random Fruit", 4)
toggle("Fruit/Raid", "Xem tất cả giá", 5)

local function fruits() -- trái nằm ngoài map
    local found = {}
    for _, o in ipairs(workspace:GetChildren()) do
        if (o:IsA("Tool") or o:IsA("Model")) and o.Name:find("Fruit") then
            local part = o:FindFirstChild("Handle")
            if part then found[part] = o.Name end
        end
    end
    return found
end

local marks = {}
task.spawn(function()
    while gui.Parent do
        local found = opt["Esp Fruit"] and fruits() or {}
        for part, m in pairs(marks) do
            if not found[part] then m:Destroy() marks[part] = nil end
        end
        local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        for part, name in pairs(found) do
            if not marks[part] then
                local bb = new("BillboardGui", {Size = UDim2.fromOffset(160, 36), AlwaysOnTop = true}, part)
                new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextSize = 14,
                    TextColor3 = RED, TextStrokeTransparency = 0, Font = Enum.Font.GothamBold}, bb)
                marks[part] = bb
            end
            local dist = root and math.floor((part.Position - root.Position).Magnitude * 0.28) or 0 -- stud -> mét
            marks[part].TextLabel.Text = name .. "\n" .. dist .. " m"
        end
        task.wait(0.5)
    end
    for _, m in pairs(marks) do m:Destroy() end
end)

local farmStep = step
step = function(dt)
    local char = plr.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if opt["Tween Fruit"] and root then
        local best, dist = nil, math.huge
        for part in pairs(fruits()) do
            local d = (part.Position - root.Position).Magnitude
            if d < dist then best, dist = part, d end
        end
        if best then -- ưu tiên nhặt trái hơn farm
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
            if moveTo(root, best.Position, dt) < 5 and firetouchinterest then
                firetouchinterest(root, best, 0)
                firetouchinterest(root, best, 1)
            end
            return
        end
    end
    farmStep(dt)
end

task.spawn(function()
    local nextRoll = 0
    while gui.Parent do
        pcall(function()
            local remote = RS.Remotes.CommF_
            if opt["Auto Store"] then
                for _, box in ipairs({plr.Backpack, plr.Character}) do
                    for _, t in ipairs(box:GetChildren()) do
                        if t:IsA("Tool") and t.Name:find("Fruit") then
                            remote:InvokeServer("StoreFruit", t:GetAttribute("OriginalName"), t)
                        end
                    end
                end
            end
            if opt["Auto Random Fruit"] and os.clock() > nextRoll then
                nextRoll = os.clock() + 60 -- server tự chặn khi còn hồi chiêu
                remote:InvokeServer("Cousin", "Buy")
            end
        end)
        task.wait(2)
    end
end)

-- ===== STOCK =====
local info = new("TextLabel", {
    Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 0,
    BackgroundColor3 = ROW, BorderSizePixel = 0, TextColor3 = Color3.new(1, 1, 1), TextSize = 13,
    Font = Enum.Font.Gotham, TextWrapped = true, Text = "Đang tải stock...",
    TextXAlignment = Enum.TextXAlignment.Left
}, pages["Fruit/Raid"])
corner(info)

local shops = {
    {title = "FRUIT DEALER", mirage = false, period = 4 * 3600},
    {title = "MIRAGE STOCK", mirage = true, period = 2 * 3600},
}

task.spawn(function()
    while gui.Parent do
        local lines = {}
        for _, shop in ipairs(shops) do
            local slot = math.floor(os.time() / shop.period) -- đổi stock theo mốc UTC
            if shop.slot ~= slot or not shop.list then
                local ok, list = pcall(function() return RS.Remotes.CommF_:InvokeServer("GetFruits", shop.mirage) end)
                if ok and type(list) == "table" then shop.list, shop.slot = list, slot end
            end
            local left = shop.period - os.time() % shop.period
            table.insert(lines, ("%s - đổi sau %02d:%02d:%02d"):format(shop.title, left // 3600, left % 3600 // 60, left % 60))
            for _, v in ipairs(shop.list or {}) do
                if v.OnSale or opt["Xem tất cả giá"] then
                    table.insert(lines, ("  %s %s: %s Beli"):format(v.OnSale and "[BÁN]" or "-", v.Name, tostring(v.Price)))
                end
            end
            if not shop.list then table.insert(lines, "  không lấy được dữ liệu") end
        end
        info.Text = table.concat(lines, "\n")
        task.wait(1)
    end
end)

-- ===== XOÁ HIỆU ỨNG QUÁI CHẾT =====
task.spawn(function()
    for _, name in ipairs({"Death", "Respawn"}) do
        local ok, err = pcall(function()
            local effect = require(RS.Effect.Container[name])
            hookfunction(effect, function() end) -- hàm vẽ hiệu ứng thành rỗng
        end)
        if not ok then warn("DD12 " .. name .. ": " .. tostring(err)) end
    end
end)
print("DD12: chạy xong")
