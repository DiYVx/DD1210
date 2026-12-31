if not game:IsLoaded() then game.Loaded:Wait() end
print("DD12: starting")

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
local status = button("Status: idle", {TextSize = 12, TextWrapped = true}, frame)
frame.Size = UDim2.fromOffset(220, 155)

local V = Vector3.new
local SEA1 = { -- vị trí NPC giao quest
    BanditQuest1 = V(1059,16,1550), JungleQuest = V(-1598,37,153),
    BuggyQuest1 = V(-1141,5,3831), DesertQuest = V(894,6,4392),
    SnowQuest = V(1389,88,-1297), MarineQuest2 = V(-5039,29,4324),
    SkyQuest = V(-4839,718,-2619), PrisonerQuest = V(5309,2,475),
    ColosseumQuest = V(-1580,7,-2986), MagmaQuest = V(-5313,12,8515),
    FishmanQuest = V(61123,18,1569), SkyExp1Quest = V(-4722,845,-1954),
    SkyExp2Quest = V(-7906,5635,-1411), FountainQuest = V(5259,39,4050),
}

local SEA2 = {
    Area1Quest = V(-429,72,1836), Area2Quest = V(638,73,918), MarineQuest3 = V(-2441,73,-3218),
    ZombieQuest = V(-5497,48,-795), SnowMountainQuest = V(609,400,-5372),
    IceSideQuest = V(-6061,16,-4905), FireSideQuest = V(-5429,16,-5298),
    ShipQuest1 = V(1040,125,32911), ShipQuest2 = V(971,125,33245),
    FrostQuest = V(5668,28,-6484), ForgottenQuest = V(-3054,236,-10147),
}
local SEA3 = {
    PiratePortQuest = V(-290,44,5580), DragonCrewQuest = V(6737,127,-712), VenomCrewQuest = V(5214,1004,759),
    MarineTreeIsland = V(2180,29,-6737), DeepForestIsland3 = V(-10582,331,-8758),
    DeepForestIsland = V(-13232,333,-7627), DeepForestIsland2 = V(-12680,390,-9902),
    HauntedQuest1 = V(-9480,142,5566), HauntedQuest2 = V(-9516,172,6078),
    NutsIslandQuest = V(-2104,38,-10192), IceCreamIslandQuest = V(-820,66,-10965),
    CakeQuest1 = V(-2022,37,-12031), CakeQuest2 = V(-1928,38,-12840),
    ChocQuest1 = V(232,29,-12198), ChocQuest2 = V(150,30,-12775), CandyQuest1 = V(-1149,14,-14445),
    TikiQuest1 = V(-16548,55,-173), TikiQuest2 = V(-16539,56,1052), TikiQuest3 = V(-16665,106,1580),
}
local PLACES = {[4442272183] = 2, [79091703265657] = 2, [7449423635] = 3, [100117331123089] = 3}
local function island(name)
    local a, b = workspace:FindFirstChild("Map"), RS:FindFirstChild("MapStash")
    return (a and a:FindFirstChild(name)) or (b and b:FindFirstChild(name))
end
local SEA = tonumber(tostring(workspace:GetAttribute("MAP")):match("%d")) or PLACES[game.PlaceId]
    or (island("Dressrosa") and 2) or (island("Turtle") and 3)
if not SEA then -- cấp cao mà không nhận ra Sea
    local lv = game:GetService("Players").LocalPlayer:WaitForChild("Data").Level.Value
    SEA = (lv >= 1500 and 3) or (lv >= 700 and 2) or 1
    warn("DD12: guessed Sea " .. SEA .. " theo level, PlaceId " .. game.PlaceId)
end
local GIVERS = ({SEA1, SEA2, SEA3})[SEA] or SEA1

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
    status.Text = best and ("Lv " .. lv .. " → " .. best[2]) or "No quest found"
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
    [1] = {
        Vector3.new(61163.9, 11.7, 1819.8), Vector3.new(3864.7, 6.7, -1926.2),
        Vector3.new(-4607.8, 872.5, -1667.6), Vector3.new(-7894.6, 5547.1, -380.3),
    },
    [2] = {
        Vector3.new(923.2, 127, 32852.8), Vector3.new(-6508.6, 89, -132.8),
    },
}
local lastGate = 0

local holder, held = nil, 0
game:GetService("RunService").Stepped:Connect(function()
    -- xuyên vật thể trước mỗi bước vật lý, tránh va chạm gây giật
    local char = holder and holder.Parent and holder.Parent.Parent
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
    holder.Parent.AssemblyLinearVelocity = Vector3.zero
end)
local function hold(root) -- chống trọng lực khi đang bay
    held = os.clock()
    if not holder or holder.Parent ~= root then
        if holder then holder:Destroy() end
        holder = Instance.new("BodyVelocity")
        holder.MaxForce, holder.Velocity = Vector3.one * 1e9, Vector3.zero
        holder.Parent = root
    end
end
task.spawn(function() -- ngừng bay thì gỡ ra để đi lại bình thường
    while gui.Parent do
        if holder and os.clock() - held > 1.5 then holder:Destroy() holder = nil end
        task.wait(0.2)
    end
    if holder then holder:Destroy() end
end)

local function moveTo(root, goal, dt)
    local offset = goal - root.Position
    local inShip, toShip = root.Position.Z > 30000, goal.Z > 30000
    if SEA == 2 and inShip ~= toShip then -- qua lại Cursed Ship bằng cửa thuyền ma
        local ghost, ship = Vector3.new(-6508.6, 89, -132.8), Vector3.new(923.2, 127, 32852.8)
        local door, other = ghost, ship
        if inShip then door, other = ship, ghost end
        hold(root)
        if os.clock() - lastGate > 2 then
            lastGate = os.clock()
            task.spawn(function() RS.Remotes.CommF_:InvokeServer("requestEntrance", other) end)
        end
        local aim = door
        if not inShip and Vector3.new(door.X - root.Position.X, 0, door.Z - root.Position.Z).Magnitude > 150 then
            local high = door.Y + 60
            aim = root.Position.Y < high - 10 and Vector3.new(root.Position.X, high, root.Position.Z)
                or Vector3.new(door.X, high, door.Z)
        end
        local gap = aim - root.Position
        if gap.Magnitude > 3 then
            local speed = _G.DD12_SPEED and _G.DD12_SPEED() or 150
            root.CFrame += gap.Unit * math.min(gap.Magnitude, speed * dt)
        end
        return math.huge
    end
    local gate, best = nil, offset.Magnitude - 2000 -- chỉ dùng cổng nếu rút ngắn >2000
    for _, p in ipairs(ENTRANCES[SEA] or {}) do
        local d = (goal - p).Magnitude
        if d < best then gate, best = p, d end
    end
    root.AssemblyLinearVelocity = Vector3.zero
    if gate then
        hold(root) -- chờ qua cổng không bị rơi
        if os.clock() - lastGate > 3 then
            lastGate = os.clock()
            task.spawn(function() RS.Remotes.CommF_:InvokeServer("requestEntrance", gate) end)
        end
        return math.huge
    end
    hold(root)
    local aim = goal
    if not (inShip and toShip) and Vector3.new(offset.X, 0, offset.Z).Magnitude > 150 then -- trong thuyền bay thẳng -- đường xa: bay cao, không cắt qua nước
        local high = math.max(goal.Y, 0) + 50
        if root.Position.Y < high - 10 then
            aim = Vector3.new(root.Position.X, high, root.Position.Z)
        else
            aim = Vector3.new(goal.X, high, goal.Z)
        end
    end
    local step = aim - root.Position
    if step.Magnitude > 0 then
        root.CFrame += step.Unit * math.min(step.Magnitude, (_G.DD12_SPEED and _G.DD12_SPEED() or 150) * math.min(dt, 1 / 30))
    end
    return offset.Magnitude
end

do
    local fly = moveTo
    local CASTLE = Vector3.new(-5097.9, 316.4, -3142.7)
    local GATES = {CASTLE, Vector3.new(-12471.2, 374.9, -7551.7), Vector3.new(5661.5, 1013.1, -335)}
    local locked, try = {}, nil -- locked[cổng] = thời điểm bị từ chối
    _G.DD12_GATE = "checking..."
    local helm -- nil: chưa đọc được kho đồ, vẫn thử cổng
    task.spawn(function()
        if SEA ~= 3 then return end
        local ok, inv = pcall(function() return RS.Remotes.CommF_:InvokeServer("getInventory") end)
        if ok and type(inv) == "table" then
            helm = false
            for _, item in pairs(inv) do
                if type(item) == "table" and tostring(item.Name):find("Valkyrie") then helm = true end
            end
            _G.DD12_GATE = helm and "Valkyrie Helm found, portals unlocked" or "no Valkyrie Helm, flying instead"
        else
            _G.DD12_GATE = "could not read inventory"
        end
    end)
    moveTo = function(root, goal, dt)
        if SEA ~= 3 then return fly(root, goal, dt) end
        local pos = root.Position
        local direct = (goal - pos).Magnitude
        if try then -- đang chờ server trả lời bằng cách xem mình có dịch chuyển không
            hold(root)
            if (pos - try.from).Magnitude > 500 then
                _G.DD12_GATE, try = "unlocked", nil
            elseif os.clock() - try.at > 3 then
                locked[try.key], try = os.clock(), nil
                _G.DD12_GATE = "refused (not unlocked or too far)"
            end
            return math.huge
        end
        for _, p in ipairs(_G.DD12_PORTALS or {}) do -- cổng người dùng đã đi qua
            local a, b = Vector3.new(p.from[1], p.from[2], p.from[3]), Vector3.new(p.to[1], p.to[2], p.to[3])
            if (a - pos).Magnitude + (goal - b).Magnitude < direct - 1000 then
                if fly(root, a, dt) < 4 then
                    root.CFrame += Vector3.new(math.sin(os.clock() * 8) * 3, 0, math.cos(os.clock() * 8) * 3)
                end
                return math.huge
            end
        end
        local gate, best = nil, direct - 2000
        for n, g in ipairs(helm == false and {} or GATES) do
            if (goal - g).Magnitude < best then gate, best = n, (goal - g).Magnitude end
        end
        if not gate then return fly(root, goal, dt) end
        local atCastle = (pos - CASTLE).Magnitude < 200
        local key = gate .. (atCastle and "c" or "r") -- thử từ xa và thử tại Pháo đài là hai lần riêng
        if not locked[key] or os.clock() - locked[key] > 600 then
            try = {key = key, from = pos, at = os.clock()}
            task.spawn(function() RS.Remotes.CommF_:InvokeServer("requestEntrance", GATES[gate]) end)
            return math.huge
        end
        -- bị từ chối từ xa: ghé Pháo đài rồi thử lại, nếu đường đó vẫn ngắn hơn
        local castleLocked = locked[gate .. "c"] and os.clock() - locked[gate .. "c"] <= 600
        if not atCastle and not castleLocked and (CASTLE - pos).Magnitude < direct - 2000 then
            fly(root, CASTLE, dt)
            return math.huge
        end
        return fly(root, goal, dt)
    end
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

do
    local UIS, touches, lastClick = game:GetService("UserInputService"), {}, 0
    UIS.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch then touches[i] = true end
    end)
    UIS.InputEnded:Connect(function(i) touches[i] = nil end)
    _G.DD12_CLICK = function()
        if next(touches) or os.clock() - lastClick < 0.15 or game:GetService("GuiService").MenuIsOpen then return end
        lastClick = os.clock()
        UIS.MouseIconEnabled = false
        local vim = game:GetService("VirtualInputManager")
        local x = workspace.CurrentCamera.ViewportSize.X - 1 -- góc trên phải, ngoài tầm nhìn
        vim:SendMouseButtonEvent(x, 1, 0, true, game, 0)
        task.delay(0.05, function() vim:SendMouseButtonEvent(x, 1, 0, false, game, 0) end)
    end
end

local function sendHit(part, hits)
    local send = getrenv and getrenv()._G.SendHitsToServer
    if send then
        send(part, hits)
    else
        RS.Modules.Net["RE/RegisterHit"]:FireServer(part, hits)
    end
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
                if false and anchor and current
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
            if (farming or _G.DD12_TYR or _G.DD12_MAT or _G.DD12_SPC or _G.DD12_EVT) and hits[1] and char:FindFirstChildOfClass("Tool") then
                local net = RS.Modules.Net
                net["RE/RegisterAttack"]:FireServer(0)
                sendHit(hits[1][2], hits)
            end
        end)
        task.wait(0.1)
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
            if false then -- cộng điểm đã chuyển xuống mục Chỉ số
                remote:InvokeServer("AddPoint", "Melee", pts)
            end
        end)
        task.wait(2)
    end
end)

-- ===== VŨ KHÍ =====
local weapon = "Melee" -- trùng ToolTip của game

local function useWeapon(char, hum, aim)
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool or tool.ToolTip ~= weapon then
        for _, t in ipairs(plr.Backpack:GetChildren()) do
            if t:IsA("Tool") and t.ToolTip == weapon then hum:EquipTool(t) return end
        end
        for _, t in ipairs(plr.Backpack:GetChildren()) do
            if t:IsA("Tool") and (t.ToolTip == "Melee" or t.ToolTip == "Sword") then weapon = t.ToolTip hum:EquipTool(t) break end
        end
        return
    end
    if os.clock() - last < 0.2 then return end
    last = os.clock()

    if weapon == "Gun" then -- quay camera vào quái rồi bắn
        local cam = workspace.CurrentCamera
        cam.CFrame = CFrame.lookAt(cam.CFrame.Position, aim.Position)
        pcall(function() RS.Modules.Net["RE/ShootGunEvent"]:FireServer(aim.Position, {aim}) end)
        tool:Activate()
    elseif weapon == "Blox Fruit" and tool:FindFirstChild("LeftClickRemote") then
        local dir = (aim.Position - char.HumanoidRootPart.Position).Unit
        tool.LeftClickRemote:FireServer(dir, 1)
    else
        tool:Activate()
        _G.DD12_CLICK()
    end
end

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
        for _, n in ipairs({"Fast Attack", "Auto Haki"}) do flags[n] = true end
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
    local mh = target and target.Parent and target.Parent:FindFirstChildOfClass("Humanoid")
    status.Text = current[2] .. ": " .. kills .. "/" .. need .. (mh and (" | HP " .. math.floor(mh.Health)) or "")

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
    local inShip = root.Position.Z > 30000
    local goal = target and (flags["Bring Mob"] and anchor.Position or target.Position) or pos
    if not goal then hold(root) end
    if not goal or moveTo(root, goal + Vector3.new(0, inShip and 12 or 16, 0), dt) > 25 or not target then return end

    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        local r = alive(m)
        if r and clean(m.Name) == current[2] and (r.Position - root.Position).Magnitude < 60 then
            tracked[m] = true
        end
    end

    useWeapon(char, hum, target)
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
            _G.DD12_CLICK()
            local net = RS.Modules.Net
            net["RE/RegisterAttack"]:FireServer(0)
            sendHit(hits[1][2], hits)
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

for i, name in ipairs({"Farm", "Combat", "Stats"}) do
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
        local page = (b.Text:find("Hitbox") or b.Text:find("Attack") or b.Text:find("Haki")) and "Combat"
            or b.Text:find("Stats") and "Stats" or "Farm"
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
            o.Text, o.TextSize, o.Font = "  4MuaAlone | Blox Fruits", 16, Enum.Font.GothamBold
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
    return b
end
toggle("Esp", "Esp Fruit", 1)
toggle("Fruit/Raid", "Tween Fruit", 2)
toggle("Fruit/Raid", "Auto Store", 3)
toggle("Fruit/Raid", "Auto Random Fruit", 4)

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
                local bb = new("BillboardGui", {Size = UDim2.fromOffset(220, 50), AlwaysOnTop = true}, part)
                new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextSize = 19,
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
                if _G.DD12_ROLL then _G.DD12_ROLL(false) end
            end
        end)
        task.wait(2)
    end
end)

-- ===== STOCK =====
local info = new("TextLabel", {
    Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 0,
    BackgroundColor3 = ROW, BorderSizePixel = 0, TextColor3 = Color3.new(1, 1, 1), TextSize = 13,
    Font = Enum.Font.Gotham, TextWrapped = true, Text = "Loading stock...",
    TextXAlignment = Enum.TextXAlignment.Left
}, pages["Fruit/Raid"])
corner(info)

local shops = {
    {title = "NORMAL STOCK", mirage = false, period = 4 * 3600},
    {title = "ADVANCED STOCK", mirage = true, period = 2 * 3600},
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
            table.insert(lines, ("%s - resets in %02d:%02d:%02d"):format(shop.title, left // 3600, left % 3600 // 60, left % 60))
            for _, v in ipairs(shop.list or {}) do
                if v.OnSale then
                    local price = tostring(v.Price):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "") -- 1900000 -> 1.900.000
                    table.insert(lines, ("- %s: %s Beli"):format((v.Name:match("^(.-)%-") or v.Name), price))
                end
            end
            if not shop.list then table.insert(lines, "  could not get data") end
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
print("DD12: loaded")

-- ===== CHỌN VŨ KHÍ (đầu tab Farm) =====
pages.Farm:FindFirstChildOfClass("UIListLayout").SortOrder = Enum.SortOrder.LayoutOrder
local function item(text, order)
    local b = button(text, {LayoutOrder = order, BackgroundColor3 = ROW, BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium, TextSize = 13}, pages.Farm)
    corner(b)
    return b
end

local head, choices = item("Weapon: Melee ▼", -10), {}
head.Activated:Connect(function()
    for _, c in ipairs(choices) do c.Visible = not c.Visible end
end)

for i, v in ipairs({{"Melee", "Melee"}, {"Sword", "Sword"}, {"Fruit", "Blox Fruit"}, {"Gun", "Gun"}}) do
    local c = item("   " .. v[1], -10 + i)
    c.Visible = false
    table.insert(choices, c)
    c.Activated:Connect(function()
        weapon = v[2]
        head.Text = "Weapon: " .. v[1] .. " ▼"
        for _, o in ipairs(choices) do o.Visible = false end
    end)
end

-- ===== VẬT PHẨM =====
frame.Size = UDim2.fromOffset(420, 300)
pages["Item"] = new("ScrollingFrame", {
    Position = UDim2.fromOffset(115, 45), Size = UDim2.new(1, -123, 1, -52), Visible = false,
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()
}, frame)
new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, pages["Item"])
local itemTab = button("Item", {Size = UDim2.fromOffset(100, 35), Position = UDim2.fromOffset(8, 245),
    BackgroundColor3 = ROW, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 13}, frame)
corner(itemTab)
itemTab.Activated:Connect(function() show("Item") end)

local note = new("TextLabel", {Size = UDim2.new(1, -8, 0, 45), LayoutOrder = 0, BackgroundColor3 = ROW,
    TextColor3 = Color3.new(1, 1, 1), TextSize = 12, TextWrapped = true, Text = "Status: idle"}, pages["Item"])
local saberBtn = toggle("Item", "Auto Saber V1", 1)
toggle("Item", "Auto Black Leg", 2)
toggle("Item", "Auto Electro", 3)
toggle("Item", "Auto Water Kung Fu", 4)

local function stopSaber(msg)
    opt["Auto Saber V1"] = false
    saberBtn.Text, saberBtn.BackgroundColor3 = "Auto Saber V1: OFF", ROW
    note.Text = msg
end

local function quest(...) return RS.Remotes.CommF_:InvokeServer("ProQuestProgress", ...) end
local function has(name) return plr.Character:FindFirstChild(name) or plr.Backpack:FindFirstChild(name) end
local function equip(name)
    local t = plr.Backpack:FindFirstChild(name)
    if t then plr.Character.Humanoid:EquipTool(t) end
end

local acted = 0
local function ready() -- giãn cách các lần gọi remote
    if os.clock() - acted < 1 then return false end
    acted = os.clock()
    return true
end

local locked = {}
local function fight(name, root, hum, dt)
    local keep = locked[name]
    local list = workspace.Enemies:GetChildren()
    if keep and keep.Parent == workspace.Enemies and alive(keep) then table.insert(list, 1, keep) end
    for _, m in ipairs(list) do
        local r = alive(m)
        if r and clean(m.Name) == name then
            locked[name] = m
            if moveTo(root, r.Position + Vector3.new(0, 16, 0), dt) < 14 then
                useWeapon(plr.Character, hum, r)
                if plr.Character:FindFirstChildOfClass("Tool") then
                    RS.Modules.Net["RE/RegisterAttack"]:FireServer(0)
                    sendHit(r, {{m, r}})
                end
            end
            return true
        end
    end
    return false
end

local arrived
local function saber(root, hum, dt)
    if plr.Data.Level.Value < 200 then return stopSaber("Level 200 required") end
    if has("Saber") then return stopSaber("You already have Saber") end
    local map = workspace:FindFirstChild("Map")
    local function find(path)
        local o = map
        for name in path:gmatch("[^.]+") do o = o and o:FindFirstChild(name) end
        return o
    end
    if not (find("Jungle.Final.Part") and find("Jungle.QuestPlates.Door")) then
        note.Text = "Flying to Jungle to load map"
        moveTo(root, Vector3.new(-1598, 37, 153), dt)
        return
    end
    local jungle, desert = map.Jungle, map:FindFirstChild("Desert")
    if jungle.Final.Part.Transparency == 0 and jungle.QuestPlates.Door.Transparency ~= 0
        and not find("Desert.Burn.Part") then
        note.Text = "Flying to Desert to load map"
        moveTo(root, Vector3.new(894, 30, 4392), dt)
        return
    end

    if jungle.Final.Part.Transparency ~= 0 then -- cửa boss đã mở
        if fight("Saber Expert", root, hum, dt) then arrived = nil return end
        note.Text = "Going to boss room"
        if moveTo(root, Vector3.new(-1458, 30, -50), dt) < 10 then
            arrived = arrived or os.clock()
            if os.clock() - arrived > 5 then arrived = nil stopSaber("Saber boss not spawned") end
        end
    elseif jungle.QuestPlates.Door.Transparency == 0 then
        for i = 1, 5 do
            local plate = jungle.QuestPlates["Plate" .. i].Button
            if plate:FindFirstChild("TouchInterest") then
                note.Text = "Pressing plate " .. i
                moveTo(root, plate.Position, dt)
                return
            end
        end
    elseif desert.Burn.Part.Transparency == 0 then
        if has("Torch") then
            note.Text = "Burning the desert door"
            equip("Torch")
            moveTo(root, Vector3.new(1114.6, 5, 4350), dt)
        else
            note.Text = "Getting torch"
            moveTo(root, Vector3.new(-1610, 11.5, 164), dt)
        end
    elseif ready() and quest("SickMan") ~= 0 then
        acted = os.clock() - 1
        if not has("Cup") then
            note.Text = "Getting cup"
            moveTo(root, desert.Cup.Position, dt)
        elseif plr.Backpack:FindFirstChild("Cup") then
            equip("Cup")
        elseif plr.Character.Cup.Handle:FindFirstChild("TouchInterest") then
            note.Text = "Filling water at Snow Island"
            if moveTo(root, Vector3.new(1397, 37, -1321), dt) < 5 then quest("FillCup", plr.Character.Cup) end
        else
            note.Text = "Giving water to the sick man"
            if moveTo(root, Vector3.new(1457, 88, -1390), dt) < 8 then quest("SickMan") end
        end
    else
        local rich = quest("RichSon")
        if rich == 0 then
            note.Text = "Fighting Mob Leader"
            if not fight("Mob Leader", root, hum, dt) then moveTo(root, Vector3.new(-2848, 30, 5342), dt) end
        elseif rich == 1 then
            if not has("Relic") then quest("RichSon") end
            equip("Relic")
            note.Text = "Placing the relic in Jungle"
            if moveTo(root, Vector3.new(-1405, 30, 4), dt) < 5 then quest("PlaceRelic") end
        else
            note.Text = "Talking to the sick man's son"
            if moveTo(root, Vector3.new(-910, 14, 4078), dt) < 8 then quest("RichSon") end
        end
    end
end

local cloud, scanned = nil, 0
local function findCloud() -- tên vật thể chưa xác minh
    if cloud and cloud.Parent then return cloud end
    if os.clock() - scanned < 2 then return end
    scanned, cloud = os.clock(), nil
    for _, o in ipairs(workspace:GetDescendants()) do
        local n = o.Name:lower()
        if o:IsA("BasePart") and n:find("cloud") and (n:find("storm") or n:find("lightning")) then
            cloud = o
            return o
        end
    end
end

local prevStep = step
step = function(dt)
    local char = plr.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if root and hum and hum.Health > 0 then
        local target
        if opt["Auto Electro"] and not has("Electro") and not has("Electric") and not has("Lightning Bolt") then
            target = findCloud()
        end
        if opt["Auto Saber V1"] or target then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
            if opt["Auto Saber V1"] then
                local ok, err = pcall(saber, root, hum, dt)
                if not ok then note.Text = "Saber error: " .. tostring(err) end
                return
            end
            note.Text = "Breaking storm cloud"
            if moveTo(root, target.Position, dt) < 15 then useWeapon(char, hum, target) end
            return
        end
    end
    prevStep(dt)
end

local styles = { -- toggle, remote, giá, tên tool
    {"Auto Black Leg", "BuyBlackLeg", 150000, {"Black Leg", "Dark Step"}},
    {"Auto Electro", "BuyElectro", 500000, {"Electro", "Electric"}},
    {"Auto Water Kung Fu", "BuyFishmanKarate", 750000, {"Fishman Karate", "Water Kung Fu"}},
}
task.spawn(function()
    while gui.Parent do
        local ok, err = pcall(function()
            for _, v in ipairs(styles) do
                if opt[v[1]] then
                    local name, beli = v[1]:sub(6), plr.Data.Beli.Value
                    if has(v[4][1]) or has(v[4][2]) then
                        note.Text = name .. ": already owned"
                    elseif beli < v[3] then
                        note.Text = name .. ": missing " .. (v[3] - beli) .. " Beli"
                    else
                        RS.Remotes.CommF_:InvokeServer(v[2])
                        task.wait(1)
                        note.Text = name .. ((has(v[4][1]) or has(v[4][2])) and ": bought" or ": not bought (quest needed first)")
                    end
                    task.wait(2)
                end
            end
        end)
        if not ok then note.Text = tostring(err) end
        task.wait(1)
    end
end)

-- ===== BẢN 2 =====
do
local UIS, TS, Run = game:GetService("UserInputService"), game:GetService("TweenService"), game:GetService("RunService")
local BLACK, WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
local PINK, PURPLE = Color3.fromRGB(255, 190, 215), Color3.fromRGB(205, 180, 255)
local SPEED = 150
_G.DD12_SPEED = function() return SPEED end

local function asset(file) -- ảnh của bạn đặt trong Delta/Workspace
    if writefile and isfile and not isfile(file) then
        local ok, data = pcall(game.HttpGet, game, "https://raw.githubusercontent.com/DiYVx/DD1210/main/dd12_icon.png")
        if ok and not data:find("^404") then writefile(file, data) end
    end
    if getcustomasset and isfile and isfile(file) then return getcustomasset(file) end
end

local function page(name)
    if pages[name] then return pages[name] end
    local p = new("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
        ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, frame)
    new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, p)
    pages[name] = p
    return p
end
local function add(name, text, order, fn)
    local b = button(text, {LayoutOrder = order or 0}, page(name))
    corner(b)
    if fn then b.Activated:Connect(function() fn(b) end) end
    return b
end
local function label(name, order, h)
    local l = new("TextLabel", {Size = UDim2.new(1, -8, 0, h or 40), LayoutOrder = order, TextWrapped = true,
        BackgroundColor3 = WHITE, Text = "...", RichText = true}, page(name))
    corner(l)
    return l
end
local function slider(name, title, min, max, order, set)
    local b = add(name, title .. ": " .. min, order)
    local fill = new("Frame", {Size = UDim2.new(0, 0, 0, 5), Position = UDim2.new(0, 0, 1, -5),
        BackgroundColor3 = Color3.fromRGB(255, 80, 150), BorderSizePixel = 0}, b)
    local knob = new("Frame", {Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 1, -3), BackgroundColor3 = Color3.fromRGB(200, 40, 110), ZIndex = 3}, b)
    corner(knob, 8)
    _G.DD12_SLIDERS = _G.DD12_SLIDERS or {}
    _G.DD12_VALUES = _G.DD12_VALUES or {}
    local function apply(v)
        v = math.clamp(v, min, max)
        local a = (v - min) / (max - min)
        fill.Size, b.Text = UDim2.new(a, 0, 0, 5), title .. ": " .. v
        knob.Position = UDim2.new(a, 0, 1, -3)
        _G.DD12_VALUES[title] = v
        set(v)
    end
    _G.DD12_SLIDERS[title] = apply
    local drag
    local function move(x)
        local a = math.clamp((x - b.AbsolutePosition.X) / b.AbsoluteSize.X, 0, 1)
        local v = math.floor(min + (max - min) * a + 0.5)
        fill.Size, b.Text = UDim2.new(a, 0, 0, 5), title .. ": " .. v
        knob.Position = UDim2.new(a, 0, 1, -3)
        _G.DD12_VALUES[title] = v
        set(v)
    end
    b.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = i move(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseMovement) then move(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if i == drag or i.UserInputType == Enum.UserInputType.MouseButton1 then drag = nil end
    end)
end

_G.DD12_SLIDER = slider

-- xoá nút cũ không dùng nữa
for _, o in ipairs(gui:GetDescendants()) do
    if o:IsA("TextButton") and (o.Text:find("^Farm Hitbox") or o.Text:find("^Auto Black Leg")
        or o.Text:find("^Auto Electro") or o.Text:find("^Auto Water")) then o:Destroy() end
end

-- ===== HITBOX luôn bật khi có chức năng đánh =====
SIZE = Vector3.new(75, 75, 75)
local bossOn, bossQuest = false, false
Run.Stepped:Connect(function()
    if not gui.Parent then return end
    hitbox = farming or bossOn or autoAtk or flags["Fast Attack"] or _G.DD12_TYR or _G.DD12_MAT or _G.DD12_SPC or _G.DD12_EVT or _G.DD12_MST or false
    if not hitbox then if next(saved) then restore() end return end
    for r in pairs(saved) do -- game bật lại va chạm nên phải tắt mỗi khung hình
        local h = r.Parent and r.Parent:FindFirstChildOfClass("Humanoid")
        if h and h.Health <= 0 then
            r.Size = saved[r][1]
            saved[r] = nil
        elseif r.Parent then
            r.CanCollide, r.Massless, r.Transparency = false, true, 1
            r.AssemblyLinearVelocity = Vector3.zero
        end
    end
end)

-- ===== CHỈ SỐ =====
local amount, statOn = 1, {}
slider("Stats", "Points per second", 1, 99, -1, function(v) amount = v end)
for _, o in ipairs(page("Stats"):GetChildren()) do
    if o:IsA("TextButton") and o.Text:find("^Auto Melee") then o:Destroy() end
end
local statBtns = {}
for i, s in ipairs({{"Melee", "Melee"}, {"Defense", "Defense"}, {"Sword", "Sword"}, {"Gun", "Gun"}, {"Fruit", "Demon Fruit"}}) do
    statBtns[s[2]] = {s[1], add("Stats", "Auto " .. s[1] .. ": OFF", i, function()
        local turnOn = not statOn[s[2]]
        for key, v in pairs(statBtns) do
            statOn[key] = turnOn and key == s[2]
            v[2].Text = "Auto " .. v[1] .. (statOn[key] and ": ON" or ": OFF")
            v[2].BackgroundColor3 = statOn[key] and RED or ROW
        end
    end)}
end
task.spawn(function()
    while gui.Parent do
        pcall(function()
            for stat, on in pairs(statOn) do
                local n = math.min(amount, plr.Data.Points.Value)
                if on and n > 0 then RS.Remotes.CommF_:InvokeServer("AddPoint", stat, n) end
            end
        end)
        task.wait(1)
    end
end)

-- ===== MUA MELEE / RANDOM: nhấn 1 lần =====
for i, v in ipairs({{"Black Leg", "BuyBlackLeg"}, {"Electric", "BuyElectro"}, {"Water Kung Fu", "BuyFishmanKarate"}}) do
    add("Item", "Buy " .. v[1], 1 + i, function() RS.Remotes.CommF_:InvokeServer(v[2]) end)
end
local function fruitCount()
    local n = 0
    for _, box in ipairs({plr.Backpack, plr.Character}) do
        for _, t in ipairs(box:GetChildren()) do
            if t:IsA("Tool") and t.Name:find("Fruit") then n += 1 end
        end
    end
    return n
end

local function roll() -- trả về: thành công, phản hồi của server
    local remote, before, replies = RS.Remotes.CommF_, fruitCount(), {}
    for _, args in ipairs({{"Cousin", "Buy"}, {"Cousin", "DLCBoxData"}, {"Cousin", "Buy"}}) do
        local ok, res = pcall(remote.InvokeServer, remote, table.unpack(args))
        table.insert(replies, args[2] .. "=" .. tostring(res))
        task.wait(1)
        if fruitCount() > before then return true, "got a fruit" end
    end
    return false, table.concat(replies, ", ")
end

local gacha -- NPC cần bay tới khi quay từ xa bị từ chối
_G.DD12_ROLL = function(goNpc)
    local ok, msg = roll()
    print("DD12 gacha: " .. msg)
    if not ok and goNpc then
        for _, box in ipairs({workspace:FindFirstChild("NPCs"), RS:FindFirstChild("NPCs")}) do
            for _, m in ipairs(box:GetChildren()) do
                if m.Name:find("Gacha") then gacha = m:GetPivot().Position end
            end
        end
    end
    return ok, msg
end

add("Fruit/Raid", "Randomly Once", 5, function(b)
    b.Text = "Rolling..."
    local ok, msg = _G.DD12_ROLL(true)
    b.Text = ok and "Got a fruit" or (gacha and "Flying to Gacha NPC" or "Roll failed (check F9)")
    task.wait(4)
    b.Text = "Randomly Once"
end)

local rollNext = step
step = function(dt)
    local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if gacha and root then
        if moveTo(root, gacha, dt) < 8 then gacha = nil end
        return
    end
    rollNext(dt)
end

-- ===== BOSS =====
local bosses, pickIdx = {}, 1
for name, pos in pairs(GIVERS) do
    for id, q in pairs(Quests[name] or {}) do
        local mob, count = next(q.Task)
        if count == 1 then table.insert(bosses, {mob = mob, quest = name, id = id, pos = pos, lv = q.LevelReq}) end
    end
end
table.sort(bosses, function(a, b) return a.lv < b.lv end)

local function bossModel()
    local b = bosses[pickIdx]
    if not b then return end
    for _, box in ipairs({workspace.Enemies, RS}) do
        for _, m in ipairs(box:GetChildren()) do
            if clean(m.Name) == b.mob then
                local r = alive(m)
                if r then return r end
            end
        end
    end
end

local info = label("Boss", 0, 45)
local function chooser()
    return bosses[pickIdx] and ("Choose boss: " .. bosses[pickIdx].mob .. " ▶") or "No boss in this Sea"
end
do
    local rows = {}
    local head = add("Boss", "Choose Boss ▼", 1, function()
        for _, r in ipairs(rows) do r.Visible = not r.Visible end
    end)
    for i, b in ipairs(bosses) do
        rows[i] = add("Boss", "   " .. b.mob .. " (Lv " .. b.lv .. ")", 1 + i, function()
            pickIdx, head.Text = i, b.mob .. " ▼"
            for _, r in ipairs(rows) do r.Visible = false end
        end)
        rows[i].Visible = false
    end
end
add("Boss", "Auto Quest Boss: OFF", 60, function(b)
    bossQuest = not bossQuest
    b.Text = "Auto Quest Boss: " .. (bossQuest and "ON" or "OFF")
end)
add("Boss", "Auto Farm Boss: OFF", 61, function(b)
    bossOn = not bossOn
    b.Text = "Auto Farm Boss: " .. (bossOn and "ON" or "OFF")
    if not bossOn then farming = false end
end)

local farmNext, asked = step, 0
step = function(dt)
    local char = plr.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if bossOn and root and hum and hum.Health > 0 then
        local r, b = bossModel(), bosses[pickIdx]
        if r then
            farming = false
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
            local _, m = progress()
            if bossQuest and m ~= 1 and plr.Data.Level.Value >= b.lv then
                if moveTo(root, b.pos, dt) < 8 and os.clock() - asked > 2 then
                    asked = os.clock()
                    if m then RS.Remotes.CommF_:InvokeServer("AbandonQuest") end
                    RS.Remotes.CommF_:InvokeServer("StartQuest", b.quest, b.id)
                    reset()
                end
            elseif not fight(b.mob, root, hum, dt) then
                moveTo(root, r.Position + Vector3.new(0, 20, 0), dt) -- boss ở xa chưa tải
            end
            return
        end
        farming = true -- boss chết: farm quái theo level
    end
    farmNext(dt)
end

-- ===== SERVER =====
local srv, joined = label("Server", 0, 190), os.clock()
local function fmt(t) return ("%02d:%02d:%02d"):format(t // 3600, t % 3600 // 60, t % 60) end
local function holder(item)
    for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
        local bag = p:FindFirstChild("Backpack")
        if (bag and bag:FindFirstChild(item)) or (p.Character and p.Character:FindFirstChild(item)) then return p.Name end
    end
    return "no one seen holding it"
end

task.spawn(function()
    while gui.Parent do
        pcall(function()
            local age = math.floor(workspace.DistributedGameTime)
            local function nextIn(period) return fmt(period - age % period) end
            srv.Text = table.concat({
                "Server uptime: " .. fmt(age),
                "Script running for: " .. fmt(math.floor(os.clock() - joined)),
                "Darkbeard key: " .. holder("Fist of Darkness"),
                "God's Chalice: " .. holder("God's Chalice"),
                "Fruit Spawn (estimate): " .. nextIn(3600),
                "Factory Raid, Sea 2 (estimate): " .. nextIn(5400),
                "Pirate Raid, Sea 3 (estimate): " .. nextIn(4500),
            }, "\n")
            local b = bosses[pickIdx]
            if b then
                local up = bossModel() ~= nil
                info.Text = ('<font color="%s">●</font> %s (Lv %d): %s'):format(
                    up and "#00a040" or "#e00000", b.mob, b.lv, up and "alive" or "dead / not spawned")
            end
        end)
        task.wait(1)
    end
end)

-- ===== SETTING =====
slider("Setting", "Speed Tween", 150, 350, 1, function(v) SPEED = v end)
local water = false
add("Setting", "Walk On Water: OFF", 2, function(b)
    water = not water
    b.Text = "Walk On Water: " .. (water and "ON" or "OFF")
end)

-- tấm sàn vô hình đi theo nhân vật trên mặt nước
local floor = Instance.new("Part")
floor.Name, floor.Size, floor.Anchored, floor.Transparency = "DD12_Floor", Vector3.new(30, 1, 30), true, 1
task.spawn(function()
    while gui.Parent do
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local plane = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("WaterBase-Plane")
        local top = plane and plane.Position.Y + 56 or -2 -- mặt nước ước tính
        if water and root and root.Position.Y > top then -- ở dưới mặt nước thì không chặn
            floor.CFrame = CFrame.new(root.Position.X, top - 0.5, root.Position.Z)
            floor.Parent = workspace
        else
            floor.Parent = nil
        end
        Run.Heartbeat:Wait()
    end
    floor:Destroy()
end)

-- ===== GIAO DIỆN MỚI =====
frame.Size, frame.Position = UDim2.fromOffset(520, 340), UDim2.new(0.5, 0, 0.5, 0)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
local scale = new("UIScale", {}, frame)
scale.Scale = math.min(1, (gui.AbsoluteSize.Y - 20) / 340) -- vừa màn hình điện thoại
ROW, RED = WHITE, Color3.fromRGB(255, 130, 180)
frame.BackgroundColor3 = Color3.fromRGB(255, 225, 236)
local bg = asset("dd12_bg.png")
if bg then
    corner(new("ImageLabel", {Image = bg, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Crop, ZIndex = 0}, frame), 10)
end

local side = new("ScrollingFrame", {Position = UDim2.fromOffset(8, 45), Size = UDim2.new(0, 108, 1, -52),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, frame)
new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, side)
for _, o in ipairs(frame:GetChildren()) do
    if o:IsA("TextButton") and o.Size.X.Offset == 100 then o:Destroy() end
end

local function paint(o)
    o.TextColor3, o.TextSize = BLACK, 15
    o.BackgroundColor3, o.BackgroundTransparency = WHITE, 0.3
    new("UIGradient", {Color = ColorSequence.new(PINK, PURPLE)}, o) -- nửa hồng, nửa tím
end

local tabs = {}
for i, name in ipairs({"Server", "Farm", "Boss", "Combat", "Stats", "Esp", "Fruit/Raid", "Item", "Setting"}) do
    page(name)
    local t = button(name, {Size = UDim2.new(1, 0, 0, 34), LayoutOrder = i}, side)
    corner(t)
    tabs[name] = t
end
for _, p in pairs(pages) do
    p.Position, p.Size = UDim2.fromOffset(124, 45), UDim2.new(1, -132, 1, -52)
    for _, o in ipairs(p:GetChildren()) do
        if o:IsA("GuiButton") or o:IsA("TextLabel") then paint(o) end
    end
end
for name, t in pairs(tabs) do
    paint(t)
    t.Activated:Connect(function()
        show(name)
        for _, o in pairs(tabs) do -- mục đang chọn tối lại
            o.UIGradient.Color = o == t and ColorSequence.new(Color3.fromRGB(110, 90, 130)) or ColorSequence.new(PINK, PURPLE)
        end
    end)
end
show("Farm")
tabs.Farm.UIGradient.Color = ColorSequence.new(Color3.fromRGB(110, 90, 130))

local icon = asset("dd12_icon.png")
if icon then
    toggleMenu.Text = ""
    corner(new("ImageLabel", {Image = icon, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, toggleMenu), 20)
end

-- ===== HIỆU ỨNG KHỞI ĐỘNG (dùng ảnh của bạn) =====
task.spawn(function()
    frame.Visible = false
    local cover = new("Frame", {Size = UDim2.new(1, 0, 1, 100), Position = UDim2.fromOffset(0, -60),
        BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 50}, gui)
    local function text(str, y, size, color)
        return new("TextLabel", {Text = str, Font = Enum.Font.GothamBlack, TextSize = size, TextColor3 = color,
            BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, y),
            Size = UDim2.fromOffset(400, size + 8), ZIndex = 52}, cover)
    end
    text("4MuaAlone", -40, 44, Color3.fromRGB(255, 130, 180))
    text("By DD1210", 2, 18, Color3.new(1, 1, 1))
    local loading = text("Loading Script...", 40, 14, Color3.new(1, 1, 1))
    local bar = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 64),
        Size = UDim2.fromOffset(260, 10), BackgroundColor3 = Color3.fromRGB(50, 50, 55), ZIndex = 52}, cover)
    local fill = new("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(255, 130, 180), ZIndex = 53}, bar)
    corner(bar, 5) corner(fill, 5)

    -- ảnh Hello Kitty của bạn, nhấp nhô quanh chữ
    local pics = {}
    for i, pos in ipairs({{0.18, 0.25}, {0.82, 0.25}, {0.18, 0.75}, {0.82, 0.75}}) do
        local image = asset("dd12_goc" .. i .. ".png")
        if image then
            pics[i] = {new("ImageLabel", {Image = image, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(80, 80), ZIndex = 51}, cover), pos}
        end
    end

    TS:Create(fill, TweenInfo.new(3.5, Enum.EasingStyle.Linear), {Size = UDim2.fromScale(1, 1)}):Play()
    local t0 = os.clock()
    while os.clock() - t0 < 3.6 do
        local t = os.clock() - t0
        for n, p in pairs(pics) do
            p[1].Position = UDim2.new(p[2][1], 0, p[2][2], math.sin(t * 4 + n) * 10)
        end
        loading.Text = ("Loading Script... %d%%"):format(math.min(100, math.floor(t / 3.5 * 100)))
        Run.RenderStepped:Wait()
    end
    loading.Text = "Loading Script... 100%"
    task.wait(0.3)
    local pos, size = frame.AbsolutePosition, frame.AbsoluteSize
    local full = gui.AbsoluteSize
    local flaps = {}
    for _, c in ipairs({{0, 0}, {1, 0}, {0, 1}, {1, 1}}) do
        local flap = new("Frame", {BackgroundColor3 = Color3.fromRGB(255, 150, 190), BorderSizePixel = 0, ZIndex = 60,
            AnchorPoint = Vector2.new(c[1], c[2]), Position = UDim2.fromScale(c[1], c[2]),
            Size = UDim2.fromOffset(full.X / 2, full.Y / 2)}, gui)
        table.insert(flaps, flap)
        TS:Create(flap, TweenInfo.new(0.7, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
            Position = UDim2.fromOffset(pos.X + c[1] * size.X, pos.Y + c[2] * size.Y),
            Size = UDim2.fromOffset(size.X / 2, size.Y / 2)}):Play()
    end
    cover:Destroy()
    task.wait(0.75)
    frame.Visible = true
    for _, flap in ipairs(flaps) do
        TS:Create(flap, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
    end
    task.wait(0.35)
    for _, flap in ipairs(flaps) do flap:Destroy() end
end)
end

-- ===== THU NHỎ MỤC, ICON LỚN, DÒNG TRẠNG THÁI =====
do
    frame.Size = UDim2.fromOffset(450, 290)
    for _, o in ipairs(frame:GetDescendants()) do
        if o:IsA("TextButton") or o:IsA("TextLabel") then
            o.TextSize = 12
            if o:IsA("TextButton") and o.Size.Y.Offset > 27 then
                o.Size = UDim2.new(o.Size.X.Scale, o.Size.X.Offset, 0, 27)
            end
        end
    end
    toggleMenu.Size = UDim2.fromOffset(64, 64)
    for _, c in ipairs(toggleMenu:GetDescendants()) do
        if c:IsA("UICorner") then c.CornerRadius = UDim.new(0.5, 0) end
    end

    -- hiện trạng thái farm/boss trên màn hình để thấy lỗi
    local bar = new("TextLabel", {Size = UDim2.new(0.5, 0, 0, 30), Position = UDim2.new(0.25, 0, 0, 0),
        BackgroundTransparency = 0.4, BackgroundColor3 = Color3.new(0, 0, 0), TextColor3 = Color3.new(1, 1, 1),
        TextSize = 12, TextWrapped = true, Visible = false}, gui)
    task.spawn(function()
        while gui.Parent do
            local on = farming or _G.DD12_MAT or _G.DD12_SPC or _G.DD12_EVT or _G.DD12_MST
            for _, o in ipairs(frame:GetDescendants()) do
                if o:IsA("TextButton") and o.Text == "Auto Farm Boss: ON" then on = true end
            end
            bar.Visible = on
            local char = game:GetService("Players").LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local p0, t0 = root and root.Position, os.clock()
            task.wait(0.5)
            -- tốc độ đo thật so với mức đã đặt
            local real = (p0 and root.Parent) and (root.Position - p0).Magnitude / (os.clock() - t0) or 0
            local set = _G.DD12_SPEED and _G.DD12_SPEED() or 150
            bar.Text = ("Sea %d | %s | speed %d/%d"):format(SEA, status.Text, real, set)
        end
    end)
end

-- ===== GIAO DIỆN GỌN =====
do
    local ACCENT, ROWC = Color3.fromRGB(236, 98, 150), Color3.new(1, 1, 1)
    local INK = Color3.fromRGB(45, 30, 45)
    frame.BackgroundColor3 = Color3.fromRGB(255, 236, 243)
    for _, o in ipairs(frame:GetDescendants()) do
        if o:IsA("UIGradient") then o.Enabled = false
        elseif o:IsA("UIStroke") then o.Color = ACCENT
        elseif o:IsA("TextButton") or o:IsA("TextLabel") then
            o.Font, o.TextSize, o.TextColor3 = Enum.Font.GothamMedium, 12, INK
            o.BackgroundTransparency = 0.1
            if o.Text:find("4MuaAlone") then
                o.BackgroundColor3, o.TextColor3, o.TextSize = ACCENT, ROWC, 14
            elseif o.BackgroundColor3 ~= RED then
                o.BackgroundColor3 = ROWC
            end
            if o:IsA("TextLabel") then
                o.TextXAlignment = Enum.TextXAlignment.Left
                new("UIPadding", {PaddingLeft = UDim.new(0, 8)}, o)
            end
        end
    end

    local tabs = {}
    for _, o in ipairs(frame:GetDescendants()) do
        if o:IsA("TextButton") and pages[o.Text] then table.insert(tabs, o) end
    end
    local function mark(sel)
        for _, t in ipairs(tabs) do
            t.BackgroundColor3 = t == sel and ACCENT or ROWC
            t.TextColor3 = t == sel and ROWC or INK
        end
    end
    for _, t in ipairs(tabs) do
        t.Activated:Connect(function() mark(t) end)
        if t.Text == "Farm" then mark(t) show("Farm") end
    end
end

-- "Points per second" đứng đầu, Auto Melee thứ hai
pages["Stats"]:FindFirstChildOfClass("UIListLayout").SortOrder = Enum.SortOrder.LayoutOrder
for _, o in ipairs(pages["Stats"]:GetChildren()) do
    if o:IsA("TextButton") and o.Text:find("^Auto Melee") then o.LayoutOrder = 0 end
end

-- ===== KÉO MENU BẰNG THANH TÊN =====
do
    local input = game:GetService("UserInputService")
    frame.Draggable = false -- chỉ kéo bằng thanh tên, tránh kéo nhầm khi chỉnh thanh trượt
    for _, bar in ipairs(frame:GetChildren()) do
        if bar:IsA("TextButton") and bar.Text:find("4MuaAlone") then
            local drag, start, origin
            bar.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                    drag, start, origin = i, i.Position, frame.Position
                end
            end)
            input.InputChanged:Connect(function(i)
                if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseMovement) then
                    local d = i.Position - start
                    frame.Position = origin + UDim2.fromOffset(d.X, d.Y)
                end
            end)
            input.InputEnded:Connect(function(i)
                if i == drag or i.UserInputType == Enum.UserInputType.MouseButton1 then drag = nil end
            end)
        end
    end
end

-- ===== FARM NGUYÊN LIỆU =====
do
    local plr = game:GetService("Players").LocalPlayer
    local ACCENT, INK, WHITE = Color3.fromRGB(236, 98, 150), Color3.fromRGB(45, 30, 45), Color3.new(1, 1, 1)
    local MATS = { -- {tên, {[sea] = quái rơi}}
        {"Angel Wings", {[1] = {"Royal Squad", "Royal Soldier"}}},
        {"Leather", {[1] = {"Brute", "Pirate"}, [2] = {"Marine Captain"}, [3] = {"Pirate Millionaire"}}},
        {"Scrap Metal", {[1] = {"Brute", "Pirate"}, [2] = {"Mercenary"}, [3] = {"Pirate Millionaire"}}},
        {"Magma Ore", {[1] = {"Military Soldier", "Military Spy"}, [2] = {"Magma Ninja", "Lava Pirate"}}},
        {"Fish Tail", {[1] = {"Fishman Warrior", "Fishman Commando"}, [3] = {"Fishman Raider", "Fishman Captain"}}},
        {"Radioactive Material", {[2] = {"Factory Staff"}}},
        {"Mystic Droplet", {[2] = {"Sea Soldier", "Water Fighter"}}},
        {"Ectoplasm", {[2] = {"Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer"}}},
        {"Vampire Fang", {[2] = {"Vampire"}}},
        {"Dragon Scale", {[3] = {"Dragon Crew Warrior", "Dragon Crew Archer"}}},
        {"Mini Tusk", {[3] = {"Mythological Pirate"}}},
        {"Gunpowder", {[3] = {"Pistol Billionaire"}}},
        {"Conjured Cocoa", {[3] = {"Cocoa Warrior", "Chocolate Bar Battler"}}},
        {"Demonic Wisp", {[3] = {"Demonic Soul"}}},
        {"Bones", {[3] = {"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy"}}},
    }

    local page = new("ScrollingFrame", {Position = UDim2.fromOffset(124, 45), Size = UDim2.new(1, -132, 1, -52),
        BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ScrollBarThickness = 3,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, frame)
    new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    pages["Material"] = page
    local function item(text, order, parent)
        local b = button(text, {Size = UDim2.new(1, -8, 0, 27), LayoutOrder = order, BackgroundColor3 = WHITE,
            TextColor3 = INK, TextSize = 12, Font = Enum.Font.GothamMedium}, parent or page)
        corner(b)
        return b
    end

    local chosen, on = nil, false
    local head = item("Choose Material ▼", 1)
    local toggleBtn = item("Auto Farm Material: OFF", 2)
    local rows = {}
    head.Activated:Connect(function()
        for _, r in ipairs(rows) do r.Visible = not r.Visible end
    end)
    for i, m in ipairs(MATS) do
        local seas = {}
        for n = 1, 3 do if m[2][n] then table.insert(seas, n) end end
        local r = item("   " .. m[1] .. "  (Sea " .. table.concat(seas, ", ") .. ")", 2 + i)
        r.Visible = false
        rows[i] = r
        r.Activated:Connect(function()
            chosen = m
            head.Text = "Material: " .. m[1] .. " ▼"
            for _, o in ipairs(rows) do o.Visible = false end
        end)
    end
    -- nút bật nằm ngay dưới dòng chọn, danh sách mở ra bên dưới
    local function setOn(v)
        on, _G.DD12_MAT = v, v
        toggleBtn.Text = "Auto Farm Material: " .. (v and "ON" or "OFF")
        toggleBtn.BackgroundColor3 = v and ACCENT or WHITE
    end
    toggleBtn.Activated:Connect(function()
        if on then return setOn(false) end
        if not (chosen and chosen[2][SEA]) then
            head.Text = chosen and (chosen[1] .. " is not in Sea " .. SEA) or "Choose a material ▼"
            return
        end
        setOn(true)
    end)

    local function goTo(mob, root) -- quái chưa hiện: tìm bãi spawn hoặc NPC quest của nó
        local pos = findMob(mob, root.Position)
        if pos then return pos end
        for name, giver in pairs(GIVERS) do
            for _, q in pairs(Quests[name] or {}) do
                if q.Task[mob] then return giver end
            end
        end
    end

    local matNext, idx, waited = step, 1, 0
    step = function(dt)
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (on and chosen and chosen[2][SEA] and root and hum and hum.Health > 0) then return matNext(dt) end
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
        local mobs = chosen[2][SEA]
        status.Text = chosen[1] .. " → " .. mobs[(idx - 1) % #mobs + 1]
        for _, mob in ipairs(mobs) do
            if fight(mob, root, hum, dt) then waited = 0 return end
        end
        local pos = goTo(mobs[(idx - 1) % #mobs + 1], root)
        if not pos or moveTo(root, pos + Vector3.new(0, 15, 0), dt) < 10 then
            waited += dt
            if waited > 3 then idx, waited = idx + 1, 0 end -- chờ 3s rồi sang bãi khác
        end
    end

    -- thêm tab vào thanh bên
    local side
    for _, o in ipairs(frame:GetDescendants()) do
        if o:IsA("TextButton") and o.Text == "Farm" then side = o.Parent end
    end
    local tab = item("Material", 2, side) -- ngay sau tab Farm
    tab.Size = UDim2.new(1, 0, 0, 27)
    for _, t in ipairs(side:GetChildren()) do
        if t:IsA("TextButton") then
            t.Activated:Connect(function()
                if t == tab then show("Material") end
                for _, o in ipairs(side:GetChildren()) do
                    if o:IsA("TextButton") then
                        o.BackgroundColor3 = o == t and ACCENT or WHITE
                        o.TextColor3 = o == t and WHITE or INK
                    end
                end
            end)
        end
    end
end

-- ===== BỎ CÔNG TẮC, CÁC NÚT ĐỒNG KIỂU =====
do
    local ACCENT, INK, WHITE = Color3.fromRGB(236, 98, 150), Color3.fromRGB(45, 30, 45), Color3.new(1, 1, 1)
    for _, o in ipairs(frame:GetDescendants()) do
        if o:IsA("TextButton") and o.Text:match(": O[NF]F?$") then
            for _, c in ipairs(o:GetChildren()) do
                if c:IsA("Frame") or c:IsA("UIPadding") then c:Destroy() end
            end
            o.TextXAlignment = Enum.TextXAlignment.Center
            local function sync()
                local on = o.Text:sub(-2) == "ON"
                o.BackgroundColor3, o.TextColor3 = on and ACCENT or WHITE, on and WHITE or INK
            end
            o:GetPropertyChangedSignal("Text"):Connect(sync)
            sync()
        end
    end
end

-- ===== BOSS ĐẶC BIỆT (Sea 3) =====
do
    local plr = game:GetService("Players").LocalPlayer
    local ACCENT, INK, WHITE = Color3.fromRGB(236, 98, 150), Color3.fromRGB(45, 30, 45), Color3.new(1, 1, 1)
    local V = Vector3.new
    local LIST = {
        {name = "Cake Prince", boss = "Cake Prince", home = V(-2022, 60, -12300), quests = {"CakeQuest1", "CakeQuest2"},
            mobs = {"Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker"}},
        {name = "Bone", home = V(-9500, 180, 5800), quests = {"HauntedQuest1", "HauntedQuest2"},
            mobs = {"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy"}},
    }

    local page = new("ScrollingFrame", {Position = UDim2.fromOffset(124, 45), Size = UDim2.new(1, -132, 1, -52),
        BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ScrollBarThickness = 3,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, frame)
    new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    pages["Special Boss"] = page
    local function item(text, order, parent)
        local b = button(text, {Size = UDim2.new(1, -8, 0, 27), LayoutOrder = order, BackgroundColor3 = WHITE,
            TextColor3 = INK, TextSize = 12, Font = Enum.Font.GothamMedium}, parent or page)
        corner(b)
        return b
    end

    local chosen, accept, on = nil, false, false
    local head = item("Auto choose Farm ▼", 1)
    local rows = {}
    head.Activated:Connect(function()
        for _, r in ipairs(rows) do r.Visible = not r.Visible end
    end)
    for i, e in ipairs(LIST) do
        local r = item("   " .. e.name, 1 + i)
        r.Visible, rows[i] = false, r
        r.Activated:Connect(function()
            chosen, head.Text = e, e.name .. " ▼"
            for _, o in ipairs(rows) do o.Visible = false end
        end)
    end
    local function toggle(name, order, fn)
        local b = item(name .. ": OFF", order)
        local v = false
        local function set(x)
            v = x
            b.Text = name .. (v and ": ON" or ": OFF")
            b.BackgroundColor3, b.TextColor3 = v and ACCENT or WHITE, v and WHITE or INK
            fn(v)
        end
        b.Activated:Connect(function() set(not v) end)
        return set
    end
    local setFarm
    setFarm = toggle("Auto Farm", 10, function(v)
        on, _G.DD12_SPC = v, v
        if v and (SEA ~= 3 or not chosen) then
            head.Text = SEA ~= 3 and "Sea 3 only" or "Choose a farm first ▼"
            setFarm(false)
        end
    end)
    toggle("Accept Quest", 11, function(v) accept = v end)

    local function bestQuest()
        local lv, best = plr.Data.Level.Value, nil
        for _, name in ipairs(chosen.quests) do
            for id, q in pairs(Quests[name] or {}) do
                local _, count = next(q.Task)
                if count > 1 and q.LevelReq <= lv and (not best or q.LevelReq > best.lv) then
                    best = {name = name, id = id, lv = q.LevelReq, total = count}
                end
            end
        end
        return best
    end

    local function vase(root) -- tên bình chưa xác minh
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("BasePart") and o.Transparency < 1 and (o.Position - root.Position).Magnitude < 800 then
                local n = o.Name:lower()
                if n:find("vase") or n:find("jar") then return o end
            end
        end
    end

    local casting, scanned, pot = false, 0, nil
    local function skills(hum) -- tung Z, X, C của từng vũ khí
        casting = true
        task.spawn(function()
            local vim = game:GetService("VirtualInputManager")
            for _, t in ipairs(plr.Backpack:GetChildren()) do
                if not on then break end
                if t:IsA("Tool") then
                    hum:EquipTool(t)
                    for _, k in ipairs({"Z", "X", "C"}) do
                        vim:SendKeyEvent(true, Enum.KeyCode[k], false, game)
                        task.wait(0.2)
                        vim:SendKeyEvent(false, Enum.KeyCode[k], false, game)
                        task.wait(0.8)
                    end
                end
            end
            casting = false
        end)
    end

    local asked, idx, waited = 0, 1, 0
    local spcNext = step
    step = function(dt)
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (on and chosen and SEA == 3 and root and hum and hum.Health > 0) then return spcNext(dt) end
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
        status.Text = chosen.name

        -- 1. boss đã xuất hiện
        if chosen.boss then
            if fight(chosen.boss, root, hum, dt) then return end
            local m = RS:FindFirstChild(chosen.boss)
            if m and m:FindFirstChild("HumanoidRootPart") then
                status.Text = "Going to fight " .. chosen.boss
                if chosen.name == "Cake Prince" and (m.HumanoidRootPart.Position - root.Position).Magnitude > 1500 then
                    moveTo(root, V(-2151, 150, -12404), dt) -- cổng gương
                else
                    moveTo(root, m.HumanoidRootPart.Position + V(0, 20, 0), dt)
                end
                return
            end
        end
        -- 2. phá bình gọi Tyrant
        if chosen.name == "Tyrant Of Skies" then
            if os.clock() - scanned > 3 then scanned, pot = os.clock(), vase(root) end
            if pot and pot.Parent and pot.Transparency < 1 then
                status.Text = "Breaking vases"
                if moveTo(root, pot.Position + V(0, 6, 0), dt) < 10 and not casting then skills(hum) end
                return
            end
        end
        -- Bone: dọn hết từng bãi, không ưu tiên quái nhiệm vụ
        if chosen.name == "Bone" then
            local group = chosen.mobs[(idx - 1) % #chosen.mobs + 1]
            status.Text = "Bone: " .. group
            if fight(group, root, hum, dt) then waited = 0 return end
            if accept then -- chỉ đi nhận nhiệm vụ khi bãi hiện tại đã hết quái
                local q = bestQuest()
                local _, total = progress()
                if q and total ~= q.total then
                    if moveTo(root, GIVERS[q.name], dt) < 8 and os.clock() - asked > 2 then
                        asked = os.clock()
                        if total then RS.Remotes.CommF_:InvokeServer("AbandonQuest") end
                        RS.Remotes.CommF_:InvokeServer("StartQuest", q.name, q.id)
                    end
                    return
                end
            end
            local spot = findMob(group, root.Position) or chosen.home
            if moveTo(root, spot + V(0, 15, 0), dt) < 10 then
                waited += dt
                if waited > 2 then idx, waited = idx + 1, 0 end -- bãi trống thì sang bãi kế
            end
            return
        end
        -- 3. nhiệm vụ
        if accept then
            local q = bestQuest()
            local n, total = progress()
            if q and total ~= q.total then
                status.Text = "Getting quest"
                if moveTo(root, GIVERS[q.name], dt) < 8 and os.clock() - asked > 2 then
                    asked = os.clock()
                    if total then RS.Remotes.CommF_:InvokeServer("AbandonQuest") end
                    RS.Remotes.CommF_:InvokeServer("StartQuest", q.name, q.id)
                end
                return
            end
            local task1 = q and Quests[q.name][q.id].Task
            if task1 and fight((next(task1)), root, hum, dt) then return end
        end
        -- 4. farm quái trên đảo
        for _, mob in ipairs(chosen.mobs) do
            if fight(mob, root, hum, dt) then waited = 0 return end
        end
        local pos = findMob(chosen.mobs[(idx - 1) % #chosen.mobs + 1], root.Position) or chosen.home
        if moveTo(root, pos + V(0, 15, 0), dt) < 10 then
            waited += dt
            if waited > 3 then idx, waited = idx + 1, 0 end
        end
    end

    -- thanh bên: Special Boss nằm giữa Farm và Boss
    local side
    for _, o in ipairs(frame:GetDescendants()) do
        if o:IsA("TextButton") and o.Text == "Farm" then side = o.Parent end
    end
    local tab = item("Special Boss", 0, side)
    tab.Size = UDim2.new(1, 0, 0, 27)
    local order = {Server = 1, Farm = 2, ["Special Boss"] = 3, Boss = 4, Material = 5}
    local after = {["Combat"] = 6, ["Stats"] = 7, Esp = 8, ["Fruit/Raid"] = 9, Item = 10, Setting = 11}
    for _, t in ipairs(side:GetChildren()) do
        if t:IsA("TextButton") then
            t.LayoutOrder = order[t.Text] or after[t.Text] or 12
            t.Activated:Connect(function()
                if t == tab then show("Special Boss") end
                for _, o in ipairs(side:GetChildren()) do
                    if o:IsA("TextButton") then
                        o.BackgroundColor3 = o == t and ACCENT or WHITE
                        o.TextColor3 = o == t and WHITE or INK
                    end
                end
            end)
        end
    end
end

do
    local origin = workspace:FindFirstChild("_WorldOrigin")
    if origin then
        origin.ChildAdded:Connect(function(o)
            if gui.Parent and (farming or _G.DD12_MAT or _G.DD12_SPC) and (o:IsA("BasePart") or o:IsA("Model")) then
                task.defer(o.Destroy, o)
            end
        end)
    end
end

-- ===== SẮP XẾP LẠI MENU =====
do
    local ACCENT, INK, WHITE = Color3.fromRGB(236, 98, 150), Color3.fromRGB(45, 30, 45), Color3.new(1, 1, 1)
    local farm = pages.Farm
    for _, p in pairs(pages) do
        local l = p:FindFirstChildOfClass("UIListLayout")
        if l then l.SortOrder = Enum.SortOrder.LayoutOrder end
    end
    local function gap(p, order, title)
        local t = new("TextLabel", {Size = UDim2.new(1, -8, 0, title and 24 or 8), LayoutOrder = order,
            BackgroundTransparency = 1, Text = title or "", TextColor3 = ACCENT, TextSize = 13,
            Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left}, p)
        return t
    end
    for _, o in ipairs(farm:GetChildren()) do
        if o:IsA("GuiObject") and o.LayoutOrder >= 0 then o.LayoutOrder = 20 end
    end
    gap(farm, -100, "Farm Lv")
    for _, o in ipairs(farm:GetChildren()) do
        if o:IsA("TextButton") and o.LayoutOrder < 0 then o.LayoutOrder -= 20 end
    end
    local function move(name, base)
        for _, o in ipairs(pages[name]:GetChildren()) do
            if o:IsA("GuiObject") then o.LayoutOrder += base o.Parent = farm end
        end
    end
    gap(farm, 90)
    gap(farm, 91, "Farm Boss")
    move("Boss", 100)
    gap(farm, 190)
    gap(farm, 191, "Farm Boss Special")
    move("Special Boss", 200)

    -- khoảng trống giữa các nhóm khác
    for _, o in ipairs(pages["Fruit/Raid"]:GetChildren()) do
        if o:IsA("TextButton") and o.Text:find("^Tween Fruit") then gap(pages["Fruit/Raid"], o.LayoutOrder - 1) end
    end
    for _, o in ipairs(pages.Setting:GetChildren()) do
        if o:IsA("TextButton") and o.Text:find("^Walk") then gap(pages.Setting, o.LayoutOrder - 1) end
    end

    -- khung chọn đậm hơn
    for _, o in ipairs(frame:GetDescendants()) do
        if o:IsA("TextButton") and o.Text:find("▼") then
            o.BackgroundColor3, o.BackgroundTransparency = Color3.fromRGB(245, 170, 200), 0
            o.Font = Enum.Font.GothamBold
        end
    end

    -- tên và biểu tượng tab
    local names = {Server = "🖥️ Server", Farm = "⚔️ Farm", Material = "🧱 Material", ["Combat"] = "🥊 Combat",
        ["Stats"] = "📊 Stats", Esp = "👁️ Esp", Item = "🛒 Shop", ["Fruit/Raid"] = "🍎 Fruit/Raid", Setting = "⚙️ Setting"}
    local order = {Server = 1, Farm = 2, Material = 3, ["Combat"] = 4, ["Stats"] = 5, Esp = 6, Item = 7,
        ["Fruit/Raid"] = 8, Setting = 9}
    local side
    for _, o in ipairs(frame:GetDescendants()) do
        if o:IsA("TextButton") and o.Text == "Farm" then side = o.Parent end
    end
    for _, t in ipairs(side:GetChildren()) do
        if t:IsA("TextButton") then
            if t.Text == "Boss" or t.Text == "Special Boss" then
                t:Destroy()
            elseif names[t.Text] then
                t.LayoutOrder, t.Text = order[t.Text], names[t.Text]
                t.TextXAlignment = Enum.TextXAlignment.Left
                new("UIPadding", {PaddingLeft = UDim.new(0, 6)}, t)
            end
        end
    end
end

-- ===== SỰ KIỆN, UP RACE, ESP BỔ SUNG =====
do
local plr = game:GetService("Players").LocalPlayer
local CS, VIM = game:GetService("CollectionService"), game:GetService("VirtualInputManager")
local V = Vector3.new
local ACCENT, INK, WHITE = Color3.fromRGB(236, 98, 150), Color3.fromRGB(45, 30, 45), Color3.new(1, 1, 1)
local function call(...) return RS.Remotes.CommF_:InvokeServer(...) end

local function label(p, order, text, h)
    local l = new("TextLabel", {Size = UDim2.new(1, -8, 0, h or 24), LayoutOrder = order, Text = text,
        BackgroundColor3 = WHITE, TextColor3 = INK, TextSize = 12, Font = Enum.Font.GothamMedium, TextWrapped = true}, p)
    corner(l)
    return l
end
local function sw(page, name, order)
    local b = toggle(page, name, order)
    b.Size, b.TextSize, b.TextColor3 = UDim2.new(1, -8, 0, 27), 12, INK
    b.Activated:Connect(function() b.TextColor3 = opt[name] and WHITE or INK end)
    return b
end

-- thanh bên
local side
for _, o in ipairs(frame:GetDescendants()) do
    if o:IsA("TextButton") and o.Text == "⚔️ Farm" then side = o.Parent end
end
local page = new("ScrollingFrame", {Position = UDim2.fromOffset(124, 45), Size = UDim2.new(1, -132, 1, -52),
    BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ScrollBarThickness = 3,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, frame)
new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, page)
pages["Up Race"] = page
local tab = button("🧬 Up Race", {Size = UDim2.new(1, 0, 0, 27), LayoutOrder = 4, BackgroundColor3 = WHITE,
    TextColor3 = INK, TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left}, side)
corner(tab)
for _, t in ipairs(side:GetChildren()) do
    if t:IsA("TextButton") then
        t.Activated:Connect(function()
            if t == tab then show("Up Race") end
            for _, o in ipairs(side:GetChildren()) do
                if o:IsA("TextButton") then
                    o.BackgroundColor3 = o == t and ACCENT or WHITE
                    o.TextColor3 = o == t and WHITE or INK
                end
            end
        end)
    end
end

local raceInfo = label(page, 1, "Race: ...", 40)
sw("Up Race", "Auto Up Race V2/V3", 2)
sw("Up Race", "Auto Turn V3", 3)
sw("Up Race", "Auto Turn V4", 4)

label(pages.Farm, 290, "Events", 22)
sw("Farm", "Pirate Raid", 291)
sw("Farm", "Factory Raid", 292)
local summon = label(pages.Farm, 205, "Summon progress: Sea 3 only", 40)

sw("Esp", "Esp Berries", 20)
sw("Esp", "Esp Chest", 21)
sw("Esp", "Esp Sea Event & Island", 22)

-- ===== PIRATE / FACTORY: chỉ chạy khi sự kiện đang diễn ra =====
local CASTLE = V(-5539, 314, -2972)
local function raider()
    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        local r = alive(m)
        if r and (r.Position - CASTLE).Magnitude < 1200 then return m, r end
    end
end
local function core()
    for _, box in ipairs({workspace.Enemies, RS}) do
        local m = box:FindFirstChild("Core")
        local r = m and alive(m)
        if r then return m, r end
    end
end

-- ===== UP RACE =====
local raceMsg, v2, v3, asked = "", nil, nil, 0
local function has(name) return plr.Backpack:FindFirstChild(name) or plr.Character:FindFirstChild(name) end
local function nearestChest(pos)
    local best, dist = nil, math.huge
    for _, c in ipairs(CS:GetTagged("_ChestTagged")) do
        if not c:GetAttribute("IsDisabled") then
            local p = c:GetPivot().Position
            if (p - pos).Magnitude < dist then best, dist = p, (p - pos).Magnitude end
        end
    end
    return best
end

task.spawn(function() -- hỏi server trạng thái nhiệm vụ
    while gui.Parent do
        pcall(function()
            if opt["Auto Up Race V2/V3"] and SEA == 2 then
                v2 = call("Alchemist", "1")
                if v2 == 0 then call("Alchemist", "2")
                elseif v2 == 2 then call("Alchemist", "3")
                elseif v2 == -2 then
                    v3 = call("Wenlocktoad", "1")
                    if v3 == 0 then call("Wenlocktoad", "2")
                    elseif v3 == 2 then call("Wenlocktoad", "3") end
                end
            end
        end)
        task.wait(3)
    end
end)

local function upRace(root, hum, dt)
    if SEA ~= 2 then raceMsg = "Go to Sea 2" return false end
    if v2 == 1 then
        for i = 1, 2 do
            local fl = workspace:FindFirstChild("Flower" .. i)
            if not has("Flower " .. i) and fl and fl.Transparency < 1 then
                raceMsg = "Getting flower " .. i .. " (flower 1 only at night, 2 by day)"
                moveTo(root, fl.Position, dt)
                return true
            end
        end
        if not has("Flower 3") then
            raceMsg = "Farming Swan Pirate for flower 3"
            if not fight("Swan Pirate", root, hum, dt) then moveTo(root, V(980, 120, 1270), dt) end
            return true
        end
        raceMsg = "Waiting for flower 1/2 to spawn"
    elseif v3 == 1 then
        local race = plr.Data.Race.Value
        if race == "Mink" then
            local p = nearestChest(root.Position)
            raceMsg = "V3 Mink: collecting chests"
            if p then moveTo(root, p, dt) return true end
        elseif race == "Human" then
            raceMsg = "V3 Human: fighting Diamond, Jeremy, Fajita"
            for _, b in ipairs({"Diamond", "Jeremy", "Fajita"}) do
                if fight(b, root, hum, dt) then return true end
                local m = RS:FindFirstChild(b)
                if m and m:FindFirstChild("HumanoidRootPart") then
                    moveTo(root, m.HumanoidRootPart.Position + V(0, 20, 0), dt)
                    return true
                end
            end
            raceMsg = "V3 Human: waiting for bosses"
        else
            raceMsg = "V3 " .. race .. ": do this quest manually"
        end
    end
    return false
end

local evNext = step
step = function(dt)
    local char = plr.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    _G.DD12_EVT = false
    if root and hum and hum.Health > 0 then
        local m, r
        if opt["Factory Raid"] and SEA == 2 then m, r = core() end
        if not r and opt["Pirate Raid"] and SEA == 3 then m, r = raider() end
        local busy = r or opt["Auto Up Race V2/V3"]
        if busy then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
        if r then
            _G.DD12_EVT, status.Text = true, "Event: " .. m.Name
            if moveTo(root, r.Position + V(0, m.Name == "Core" and 4 or 16, 0), dt) < 14 then
                useWeapon(char, hum, r)
                if char:FindFirstChildOfClass("Tool") then
                    RS.Modules.Net["RE/RegisterAttack"]:FireServer(0)
                    sendHit(r, {{m, r}})
                end
            end
            return
        end
        if opt["Auto Up Race V2/V3"] then
            _G.DD12_EVT = true
            if upRace(root, hum, dt) then status.Text = raceMsg return end
        end
    end
    evNext(dt)
end

task.spawn(function()
    while gui.Parent do
        pcall(function()
            local done = v2 == -2 and (v3 == -2 and "V3 done" or "V2 done") or raceMsg
            raceInfo.Text = "Race: " .. plr.Data.Race.Value .. "  " .. done
            local char = plr.Character
            if opt["Auto Turn V3"] then RS.Remotes.CommE:FireServer("ActivateAbility") end
            local energy, on = char:FindFirstChild("RaceEnergy"), char:FindFirstChild("RaceTransformed")
            if opt["Auto Turn V4"] and energy and energy.Value >= 1 and not (on and on.Value) then
                VIM:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
                VIM:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
            end
        end)
        task.wait(2)
    end
end)

-- tiến độ triệu hồi
task.spawn(function()
    while gui.Parent do
        if SEA == 3 and frame.Visible then
            pcall(function()
                local cake = tostring(call("CakePrinceSpawner"))
                local left = cake:match("%d+")
                local map = workspace.Map:FindFirstChild("TikiOutpost")
                local eyes = 0
                for i = 1, 4 do
                    local e = map and map:FindFirstChild("Eye" .. i, true)
                    if e and e.Transparency < 1 then eyes += 1 end
                end
                summon.Text = "Cake Prince: " .. (left and (left .. " mobs left") or "ready / spawned")
            end)
        end
        task.wait(5)
    end
end)

-- ===== ESP BỔ SUNG =====
local marks = {}
local function collect()
    local found = {}
    local function put(o, text, color)
        local part = o:IsA("BasePart") and o or o:FindFirstChild("HumanoidRootPart") or o:FindFirstChildWhichIsA("BasePart", true)
        if part then found[part] = {text, color} end
    end
    if opt["Esp Berries"] then
        for _, bush in ipairs(CS:GetTagged("BerryBush")) do
            for _, berry in pairs(bush:GetAttributes()) do
                put(bush.Parent, tostring(berry), Color3.fromRGB(190, 110, 255))
            end
        end
    end
    if opt["Esp Chest"] then
        for _, c in ipairs(CS:GetTagged("_ChestTagged")) do
            if not c:GetAttribute("IsDisabled") then put(c, "Chest", Color3.fromRGB(255, 210, 0)) end
        end
    end
    if opt["Esp Sea Event & Island"] then
        local blue = Color3.fromRGB(0, 200, 255)
        local beasts = workspace:FindFirstChild("SeaBeasts")
        for _, m in ipairs(beasts and beasts:GetChildren() or {}) do put(m, "Sea Beast", blue) end
        for _, m in ipairs(workspace.Enemies:GetChildren()) do
            local n = m.Name
            if n:find("Shark") or n:find("Piranha") or n:find("Fish Crew") or n:find("Ghost") or n:find("Leviathan") then
                put(m, clean(n), blue)
            end
        end
        local spots = workspace._WorldOrigin:FindFirstChild("Locations")
        for _, o in ipairs(spots and spots:GetChildren() or {}) do
            local n = o.Name
            if n:find("Mirage") or n:find("Kitsune") or n:find("Prehistoric") or n:find("Frozen Dimension") or n:find("Leviathan") then
                put(o, n, Color3.fromRGB(80, 255, 120))
            end
        end
    end
    return found
end

task.spawn(function()
    while gui.Parent do
        pcall(function()
            local found = collect()
            for part, m in pairs(marks) do
                if not found[part] or not m.Parent then m:Destroy() marks[part] = nil end
            end
            local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            for part, info in pairs(found) do
                if not marks[part] then
                    marks[part] = new("BillboardGui", {Size = UDim2.fromOffset(180, 40), AlwaysOnTop = true}, part)
                    new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextSize = 15,
                        TextColor3 = info[2], TextStrokeTransparency = 0, Font = Enum.Font.GothamBold}, marks[part])
                end
                local d = root and math.floor((part.Position - root.Position).Magnitude * 0.28) or 0
                marks[part].TextLabel.Text = info[1] .. "\n" .. d .. " m"
            end
        end)
        task.wait(1)
    end
    for _, m in pairs(marks) do m:Destroy() end
end)
end

-- ===== FARM MASTERY + AUTO SKILL =====
do
    local plr = game:GetService("Players").LocalPlayer
    local VIM = game:GetService("VirtualInputManager")
    local ACCENT, INK, WHITE = Color3.fromRGB(236, 98, 150), Color3.fromRGB(45, 30, 45), Color3.new(1, 1, 1)
    local HEAD = Color3.fromRGB(245, 170, 200)
    local farm = pages.Farm

    local function item(text, order, color)
        local b = button(text, {Size = UDim2.new(1, -8, 0, 27), LayoutOrder = order, BackgroundColor3 = color or WHITE,
            TextColor3 = INK, TextSize = 12, Font = Enum.Font.GothamMedium}, farm)
        corner(b)
        return b
    end
    local function paint(b, on)
        b.BackgroundColor3, b.TextColor3 = on and ACCENT or WHITE, on and WHITE or INK
    end

    local kind, m1, keys = "Blox Fruit", false, {}
    local head = item("Farm Mastery: Fruit ▼", 32, HEAD)
    local rows = {}
    head.Activated:Connect(function()
        for _, r in ipairs(rows) do r.Visible = not r.Visible end
    end)
    for i, v in ipairs({{"Fruit", "Blox Fruit"}, {"Gun", "Gun"}}) do
        local r = item("   " .. v[1], 32 + i)
        r.Visible, rows[i] = false, r
        r.Activated:Connect(function()
            kind, head.Text = v[2], "Farm Mastery: " .. v[1] .. " ▼"
            for _, o in ipairs(rows) do o.Visible = false end
        end)
    end
    local m1Btn = item("Auto M1: OFF", 36)
    m1Btn.Activated:Connect(function()
        m1 = not m1
        _G.DD12_MST = m1
        m1Btn.Text = "Auto M1: " .. (m1 and "ON" or "OFF")
        paint(m1Btn, m1)
    end)

    local skillHead = item("Auto Skill ▼", 37, HEAD)
    local skillRows = {}
    skillHead.Activated:Connect(function()
        for _, r in ipairs(skillRows) do r.Visible = not r.Visible end
    end)
    for i, k in ipairs({"Z", "X", "C", "V", "F"}) do
        local r = item("   Skill " .. k .. ": OFF", 37 + i)
        r.Visible, skillRows[i] = false, r
        r.Activated:Connect(function() -- chọn được nhiều chiêu
            keys[k] = not keys[k]
            r.Text = "   Skill " .. k .. (keys[k] and ": ON" or ": OFF")
            paint(r, keys[k])
        end)
    end

    local function nearest(pos)
        local best, model, dist = nil, nil, _G.DD12_MLIST and 6000 or 3000
        for _, m in ipairs(workspace.Enemies:GetChildren()) do
            local r = alive(m)
            local want = _G.DD12_MLIST
            if r and (not want or table.find(want.mobs, clean(m.Name))) and (r.Position - pos).Magnitude < dist then
                best, model, dist = r, m, (r.Position - pos).Magnitude
            end
        end
        return best, model
    end

    local hitAt, skillAt, skillIdx = 0, 0, 0
    local mstNext = step
    step = function(dt)
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (m1 and root and hum and hum.Health > 0) then _G.DD12_AIM = nil return mstNext(dt) end
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
        local r, model = nearest(root.Position)
        if not r then
            hold(root)
            _G.DD12_AIM = nil
            status.Text = "Mastery: no enemy nearby"
            if _G.DD12_MLIST and SEA == 3 then moveTo(root, _G.DD12_MLIST.home, dt) end
            return
        end
        status.Text = "Mastery " .. kind .. " → " .. clean(model.Name)
        local high = _G.DD12_MH or 9
        if moveTo(root, r.Position + Vector3.new(0, high, 0), dt) > high + 6 then return end
        root.CFrame = CFrame.lookAt(root.Position, r.Position) -- quay người vào quái để đòn M1 chém trúng
        _G.DD12_AIM = r.Position

        local tool = char:FindFirstChildOfClass("Tool")
        if not tool or tool.ToolTip ~= kind then
            for _, t in ipairs(plr.Backpack:GetChildren()) do
                if t:IsA("Tool") and t.ToolTip == kind then hum:EquipTool(t) return end
            end
            status.Text = "Mastery: no " .. kind .. " in backpack"
            return
        end
        local cam = workspace.CurrentCamera

        if os.clock() - hitAt > 0.4 then -- chậm hơn để không bấm vào lúc đang hồi đòn
            hitAt = os.clock()
            local net = RS.Modules.Net
            if kind == "Gun" then
                pcall(function() net["RE/ShootGunEvent"]:FireServer(r.Position, {r}) end)
            else
                -- vùng đánh M1: gửi hit lên mọi quái trong 60 studs
                local hits = {}
                for _, m in ipairs(workspace.Enemies:GetChildren()) do
                    local p = alive(m)
                    if p and (p.Position - root.Position).Magnitude < 60 then
                        table.insert(hits, {m, m:FindFirstChild("Head") or p})
                    end
                end
                local click = tool:FindFirstChild("LeftClickRemote")
                if click then click:FireServer((r.Position - root.Position).Unit, 1) end
                net["RE/RegisterAttack"]:FireServer(0.1)
                if hits[1] then sendHit(hits[1][2], hits) end
            end
            tool:Activate()
            -- bấm giữ rồi nhả như người chơi, ở mép trên để không lộ con trỏ
            if not game:GetService("GuiService").MenuIsOpen then
                local x = cam.ViewportSize.X / 2
                local VU = game:GetService("VirtualUser")
                -- gõ một phím không gán chức năng: game nhận đầu vào như khi tung skill, rồi mới nhận cú bấm M1
                VIM:SendKeyEvent(true, Enum.KeyCode.F15, false, game)
                VIM:SendKeyEvent(false, Enum.KeyCode.F15, false, game)
                VU:CaptureController()
                VU:Button1Down(Vector2.new(x, 1), cam.CFrame)
                task.delay(0.1, function()
                    VU:Button1Up(Vector2.new(x, 1), cam.CFrame)
                end)
            end
        end

        local hp = model:FindFirstChildOfClass("Humanoid")
        status.Text = ("Mastery → %s | HP %d | %s"):format(clean(model.Name), hp and hp.Health or 0,
            tool:FindFirstChild("LeftClickRemote") and "remote M1" or "tap M1")

        if os.clock() - skillAt > 0.8 then
            local list = {}
            for _, k in ipairs({"Z", "X", "C", "V", "F"}) do
                if keys[k] then table.insert(list, k) end
            end
            if #list > 0 then
                skillAt, skillIdx = os.clock(), skillIdx % #list + 1
                local code = Enum.KeyCode[list[skillIdx]]
                VIM:SendKeyEvent(true, code, false, game)
                task.delay(0.15, function() VIM:SendKeyEvent(false, code, false, game) end)
            end
        end
    end
end

-- ===== SỬA LỖI CHỮ KHÔNG HIỆN: vẽ lại khi mở trang =====
do
    local ACCENT, INK, WHITE = Color3.fromRGB(236, 98, 150), Color3.fromRGB(45, 30, 45), Color3.new(1, 1, 1)
    local function redraw(p)
        for _, o in ipairs(p:GetChildren()) do
            if o:IsA("TextButton") or o:IsA("TextLabel") then
                local text = o.Text
                o.Text = ""
                o.Text = text
                o.TextTransparency, o.ZIndex = 0, 2
                if text:match(": ON$") then
                    o.BackgroundColor3, o.TextColor3 = ACCENT, WHITE
                elseif not text:find("▼") and o.BackgroundTransparency < 1 then
                    o.BackgroundColor3, o.TextColor3 = WHITE, INK
                else
                    o.TextColor3 = o.BackgroundTransparency < 1 and INK or ACCENT
                end
            end
        end
    end
    for _, p in pairs(pages) do
        p:GetPropertyChangedSignal("Visible"):Connect(function()
            if p.Visible then task.defer(redraw, p) end
        end)
        redraw(p)
    end
end

-- ===== TYRANT OF SKIES + BRING MOB CHUNG =====
do
    local plr = game:GetService("Players").LocalPlayer
    local Http, VIM = game:GetService("HttpService"), game:GetService("VirtualInputManager")
    local V = Vector3.new
    local farm = pages.Farm
    local function item(text, order, h)
        local b = button(text, {Size = UDim2.new(1, -8, 0, h or 27), LayoutOrder = order, TextSize = 12, TextWrapped = true,
            Font = Enum.Font.GothamMedium, TextColor3 = Color3.fromRGB(45, 30, 45), BackgroundColor3 = Color3.new(1, 1, 1)}, farm)
        corner(b)
        return b
    end
    new("TextLabel", {Size = UDim2.new(1, -8, 0, 24), LayoutOrder = 250, BackgroundTransparency = 1, Text = "Tyrant Of Skies",
        TextSize = 13, Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(236, 98, 150)}, farm)
    local info = item("Summon status: Sea 3 only", 251, 36)

    local on = {}
    local function toggle(name, order)
        local b = item("Tyrant " .. name .. ": OFF", order)
        b.Activated:Connect(function()
            on[name] = not on[name]
            b.Text = "Tyrant " .. name .. (on[name] and ": ON" or ": OFF")
            _G.DD12_TYR = SEA == 3 and (on["Auto Farm"] or on["Auto Break Bottle"]) or false
        end)
    end
    toggle("Auto Farm", 252)
    toggle("Accept Quest", 253)
    toggle("Auto Break Bottle", 254)

    -- vị trí bình do người chơi đánh dấu (lưu lại cho lần sau)
    local FILE, spots = "dd12_bottles.json", {}
    if isfile and readfile and isfile(FILE) then
        pcall(function() spots = Http:JSONDecode(readfile(FILE)) end)
    end
    local add = item("Add Bottle Spot (" .. #spots .. ")", 255)
    local clear = item("Clear Bottle Spots", 256)
    local function save()
        add.Text = "Add Bottle Spot (" .. #spots .. ")"
        if writefile then pcall(writefile, FILE, Http:JSONEncode(spots)) end
    end
    add.Activated:Connect(function()
        local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local p = root.Position
            table.insert(spots, {p.X, p.Y, p.Z})
            save()
        end
    end)
    clear.Activated:Connect(function() table.clear(spots) save() end)

    local BOSS, HOME = "Tyrant of the Skies", V(-16548, 80, 500)
    local MOBS = {"Serpent Hunter", "Skull Slayer", "Isle Champion", "Sun-kissed Warrior", "Island Boy", "Isle Outlaw"}
    local function eyes()
        local map = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("TikiOutpost")
        if not map then return end
        local n = 0
        for i = 1, 4 do
            local e = map:FindFirstChild("Eye" .. i, true)
            if e and e.Transparency < 1 then n += 1 end
        end
        return n
    end
    local function bossModel()
        for _, box in ipairs({workspace.Enemies, RS}) do
            local m = box:FindFirstChild(BOSS) or box:FindFirstChild(BOSS .. " [Lv. 2575] [Boss]")
            if m and alive(m) then return m end
        end
    end
    task.spawn(function()
        while gui.Parent do
            if SEA == 3 then
                pcall(function()
                    local n = eyes()
                    info.Text = bossModel() and "Boss spawned!" or (not n and "Go near Tiki to check the eyes")
                        or (n >= 4 and "Ready: 4/4 eyes lit, break the bottles" or ("Not ready: " .. n .. "/4 eyes lit"))
                end)
            end
            task.wait(2)
        end
    end)

    local spot, casting, asked = 1, false, 0
    local function cast(hum) -- tung Z, X, C bằng mọi vũ khí vào bình
        casting = true
        task.spawn(function()
            for _, t in ipairs(plr.Backpack:GetChildren()) do
                if not on["Auto Break Bottle"] or bossModel() then break end
                if t:IsA("Tool") then
                    hum:EquipTool(t)
                    for _, k in ipairs({"Z", "X", "C"}) do
                        VIM:SendKeyEvent(true, Enum.KeyCode[k], false, game)
                        task.wait(0.2)
                        VIM:SendKeyEvent(false, Enum.KeyCode[k], false, game)
                        task.wait(0.7)
                    end
                end
            end
            spot += 1
            casting = false
            _G.DD12_AIM = nil
        end)
    end

    local tyrNext = step
    step = function(dt)
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not ((on["Auto Farm"] or on["Auto Break Bottle"]) and SEA == 3 and root and hum and hum.Health > 0) then
            return tyrNext(dt)
        end
        -- 1. có boss thì đánh boss
        local boss = bossModel()
        if boss then
            status.Text = "Fighting Tyrant"
            if not fight(clean(boss.Name), root, hum, dt) then
                moveTo(root, boss.HumanoidRootPart.Position + V(0, 20, 0), dt)
            end
            return
        end
        -- 2. đủ mắt thì phá bình
        if on["Auto Break Bottle"] and (eyes() or 0) >= 4 then
            local p = spots[(spot - 1) % math.max(#spots, 1) + 1]
            if not p then status.Text = "Stand at each bottle and tap Add Bottle Spot" hold(root) return end
            local goal = V(p[1], p[2], p[3])
            status.Text = "Breaking bottle " .. ((spot - 1) % #spots + 1) .. "/" .. #spots
            if moveTo(root, goal + V(0, 6, 0), dt) < 8 then
                root.CFrame = CFrame.lookAt(root.Position, goal)
                _G.DD12_AIM = goal
                if not casting then cast(hum) end
            end
            return
        end
        -- 3. farm quái
        if not on["Auto Farm"] then return tyrNext(dt) end
        status.Text = "Tyrant: farming mobs (" .. (eyes() or "?") .. "/4 eyes)"
        if on["Accept Quest"] then
            local lv, best = plr.Data.Level.Value, nil
            for _, name in ipairs({"TikiQuest1", "TikiQuest2", "TikiQuest3"}) do
                for id, q in pairs(Quests[name] or {}) do
                    local mob, count = next(q.Task)
                    if count > 1 and q.LevelReq <= lv and (not best or q.LevelReq > best.lv) then
                        best = {name = name, id = id, lv = q.LevelReq, total = count, mob = mob}
                    end
                end
            end
            if best then
                local _, total = progress()
                if total ~= best.total then
                    if moveTo(root, GIVERS[best.name], dt) < 8 and os.clock() - asked > 2 then
                        asked = os.clock()
                        if total then RS.Remotes.CommF_:InvokeServer("AbandonQuest") end
                        RS.Remotes.CommF_:InvokeServer("StartQuest", best.name, best.id)
                    end
                    return
                end
                if fight(best.mob, root, hum, dt) then return end
            end
        end
        for _, mob in ipairs(MOBS) do
            if fight(mob, root, hum, dt) then return end
        end
        moveTo(root, findMob(MOBS[1], root.Position) or HOME, dt)
    end

    -- Gom quái: chuyển sang tab Combat, chạy với mọi kiểu farm
    for _, o in ipairs(gui:GetDescendants()) do
        if o:IsA("TextButton") and o.Text:find("^Bring Mob") then
            o.Parent, o.LayoutOrder, o.Size = pages.Combat, 10, UDim2.new(1, -8, 0, 27)
        end
    end
    local anchor, kind
    game:GetService("RunService").Heartbeat:Connect(function()
        if not gui.Parent then return end
        local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        local active = farming or _G.DD12_MAT or _G.DD12_SPC or _G.DD12_TYR or _G.DD12_MST or _G.DD12_EVT
        if not (flags["Bring Mob"] and active and root) then anchor = nil return end
        local folder = workspace.Enemies:GetChildren()
        if not anchor then -- neo vào con đang ở ngay dưới chân
            local best = 45
            for _, m in ipairs(folder) do
                local r = alive(m)
                local d = r and Vector3.new(r.Position.X - root.Position.X, 0, r.Position.Z - root.Position.Z).Magnitude
                if d and d < best then anchor, kind, best = r.CFrame, clean(m.Name), d end
            end
            if not anchor then return end
        end
        local left = false
        for _, m in ipairs(folder) do
            local r = alive(m)
            -- kéo con không thuộc quyền máy mình sẽ tạo "bóng" không đánh được
            if r and clean(m.Name) == kind and (r.Position - anchor.Position).Magnitude < 150
                and isnetworkowner and isnetworkowner(r) then
                left = true
                r.CFrame, r.CanCollide = anchor, false
                r.AssemblyLinearVelocity = Vector3.zero
                m.Humanoid.WalkSpeed = 0
            end
        end
        if sethiddenproperty then pcall(sethiddenproperty, plr, "SimulationRadius", math.huge) end
        if not left or (root.Position - anchor.Position).Magnitude > 80 then anchor = nil end
    end)
end

-- ===== TELEPORT ISLAND =====
do
    local plr = game:GetService("Players").LocalPlayer
    local V = Vector3.new
    local page = new("ScrollingFrame", {Position = UDim2.fromOffset(124, 45), Size = UDim2.new(1, -132, 1, -52),
        BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ScrollBarThickness = 3,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, frame)
    new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    pages["Teleport"] = page
    local function item(text, order, parent)
        local b = button(text, {Size = UDim2.new(1, -8, 0, 27), LayoutOrder = order, TextSize = 12,
            Font = Enum.Font.GothamMedium, TextColor3 = Color3.fromRGB(45, 30, 45), BackgroundColor3 = Color3.new(1, 1, 1)}, parent or page)
        corner(b)
        return b
    end

    -- đảo đọc từ dữ liệu game của Sea hiện tại
    local islands, seen = {}, {}
    local origin = workspace:WaitForChild("_WorldOrigin", 5)
    local places = origin and origin:WaitForChild("Locations", 5)
    for _, o in ipairs(places and places:GetChildren() or {}) do
        local junk = o.Name:find("%x%x%x%x%x%x%x%x%-%x%x%x%x%-") -- mã ngẫu nhiên
            or o.Name:match("^Island %d+$") or o.Name:find("^Trial of")
        if o:IsA("BasePart") and o.Name ~= "Sea" and not junk and not seen[o.Name] then
            seen[o.Name] = true
            table.insert(islands, {name = o.Name, pos = o.Position})
        end
    end
    table.sort(islands, function(a, b) return a.name < b.name end)

    local chosen, on, rows = nil, false, {}
    local head = item("Teleport Island (Sea " .. SEA .. ") ▼", 1)
    head.Activated:Connect(function()
        for _, r in ipairs(rows) do r.Visible = not r.Visible end
    end)
    local go = item("Teleport To Island: OFF", 2)
    go.Visible = false
    local function setOn(v)
        on = v
        go.Text = "Teleport To Island: " .. (v and "ON" or "OFF")
    end
    go.Activated:Connect(function() setOn(not on) end)
    for i, isl in ipairs(islands) do
        local r = item("   " .. isl.name, 2 + i)
        r.Visible, rows[i] = false, r
        r.Activated:Connect(function()
            chosen, head.Text, go.Visible = isl, isl.name .. " ▼", true
            setOn(false)
            for _, o in ipairs(rows) do o.Visible = false end
        end)
    end

    local function landing(isl) -- điểm hồi sinh gần giữa đảo nhất
        local best, dist = isl.pos + V(0, 40, 0), 1200
        local spawns = origin and origin:FindFirstChild("PlayerSpawns")
        for _, o in ipairs(spawns and spawns:GetDescendants() or {}) do
            if o:IsA("BasePart") and (o.Position - isl.pos).Magnitude < dist then
                best, dist = o.Position + V(0, 8, 0), (o.Position - isl.pos).Magnitude
            end
        end
        return best
    end

    -- cổng Sea 3: Pháo đài biển, Dinh thự, Đảo Hydra (phụ nữ)
    local GATES = SEA == 3 and {V(-5097.9, 316.4, -3142.7), V(-12471.2, 374.9, -7551.7), V(5661.5, 1013.1, -335)} or {}
    local locked, try = {}, nil

    local Http = game:GetService("HttpService")
    local FILE, portals, learning, last, lastChar = "dd12_portals.json", {}, false, nil, nil
    if isfile and readfile and isfile(FILE) then
        pcall(function() portals = Http:JSONDecode(readfile(FILE)) end)
    end
    _G.DD12_PORTALS = portals
    local gateInfo = item("Castle portals: not checked yet", 180)
    task.spawn(function()
        while gui.Parent do
            gateInfo.Text = "Castle portals: " .. (_G.DD12_GATE or "not checked yet")
            task.wait(1)
        end
    end)
    local learn = item("Learn Portals: OFF (" .. #portals .. " saved)", 200)
    learn.Activated:Connect(function()
        learning, last = not learning, nil
        learn.Text = "Learn Portals: " .. (learning and "ON" or "OFF") .. " (" .. #portals .. " saved)"
    end)
    game:GetService("RunService").Heartbeat:Connect(function()
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (gui.Parent and learning and root and not on) then last = nil return end
        local now = root.Position
        if last and char == lastChar and (now - last).Magnitude > 1500 then -- vừa đi qua cổng
            table.insert(portals, {from = {last.X, last.Y, last.Z}, to = {now.X, now.Y, now.Z}})
            if writefile then pcall(writefile, FILE, Http:JSONEncode(portals)) end
            learn.Text = "Learn Portals: ON (" .. #portals .. " saved)"
        end
        last, lastChar = now, char
    end)

    local function portalFor(pos, goal) -- cổng đã học giúp đường ngắn hơn
        local best, len = nil, (goal - pos).Magnitude - 1000
        for _, p in ipairs(portals) do
            local a, b = V(p.from[1], p.from[2], p.from[3]), V(p.to[1], p.to[2], p.to[3])
            local d = (a - pos).Magnitude + (goal - b).Magnitude
            if d < len then best, len = a, d end
        end
        return best
    end

    for i, v in ipairs({{"Sea 1", "TravelMain"}, {"Sea 2", "TravelDressrosa"}, {"Sea 3", "TravelZou"}}) do
        local b = item("Teleport " .. v[1], i - 10)
        b.Activated:Connect(function()
            RS.Remotes.CommF_:InvokeServer(v[2])
        end)
    end

    local tpNext = step
    step = function(dt)
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (on and chosen and root) then return tpNext(dt) end
        local goal = landing(chosen)
        status.Text = "Teleport: " .. chosen.name
        if moveTo(root, goal, dt) < 8 then setOn(false) end
    end

    local side
    for _, o in ipairs(frame:GetDescendants()) do
        if o:IsA("TextButton") and o.Text == "⚔️ Farm" then side = o.Parent end
    end
    local tab = item("🗺️ Teleport", 6, side)
    tab.Size, tab.TextXAlignment = UDim2.new(1, 0, 0, 27), Enum.TextXAlignment.Left
    tab.Activated:Connect(function() show("Teleport") end)
end

-- ===== SEA EVENT =====
do
    local plr = game:GetService("Players").LocalPlayer
    local VIM = game:GetService("VirtualInputManager")
    local V = Vector3.new
    local page = new("ScrollingFrame", {Position = UDim2.fromOffset(124, 45), Size = UDim2.new(1, -132, 1, -52),
        BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ScrollBarThickness = 3,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, frame)
    new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    pages["Sea Event"] = page
    local function item(text, order, parent)
        local b = button(text, {Size = UDim2.new(1, -8, 0, 27), LayoutOrder = order, TextSize = 12,
            Font = Enum.Font.GothamMedium, TextColor3 = Color3.fromRGB(45, 30, 45), BackgroundColor3 = Color3.new(1, 1, 1)}, parent or page)
        corner(b)
        return b
    end
    local function dropdown(title, order, list, pick)
        local head, rows = item(title .. " ▼", order), {}
        head.Activated:Connect(function()
            for _, r in ipairs(rows) do r.Visible = not r.Visible end
        end)
        for i, v in ipairs(list) do
            local r = item("   " .. v[1], order + i)
            r.Visible, rows[i] = false, r
            r.Activated:Connect(function()
                head.Text = v[1] .. " ▼"
                for _, o in ipairs(rows) do o.Visible = false end
                pick(v[2])
            end)
        end
    end
    local function toggle(name, order, fn)
        local b, on = item(name .. ": OFF", order), false
        b.Activated:Connect(function()
            on = not on
            b.Text = name .. (on and ": ON" or ": OFF")
            fn(on)
        end)
    end

    local boatName, autoBoat, area, sail, hunting = nil, false, nil, false, {}
    local boats = {}
    for _, v in ipairs({{"Dinghy", "Dinghy"}, {"Pirate Sloop", "PirateSloop"}, {"Pirate Brigade", "PirateBrigade"},
        {"Pirate Grand Brigade", "PirateGrandBrigade"}, {"Marine Sloop", "MarineSloop"}, {"Marine Brigade", "MarineBrigade"},
        {"Marine Grand Brigade", "MarineGrandBrigade"}, {"Guardian", "Guardian"}, {"Lantern", "Lantern"},
        {"Sentinel", "Sentinel"}, {"Sleigh", "Sleigh"}, {"Beast Hunter", "Beast Hunter"}, {"Swan Ship (gamepass)", "Swan"},
        {"Speedboat (gamepass)", "PirateSpeedboat"}}) do table.insert(boats, v) end
    dropdown("Choose Your Boat", 10, boats, function(v) boatName = v end)
    toggle("Auto Buy Boat", 40, function(v) autoBoat = v end)
    dropdown("Choose Sea Area", 50, {{"Sea Level 1", 1}, {"Sea Level 2", 2}, {"Sea Level 3", 3}, {"Sea Level 4", 4},
        {"Sea Level 5", 5}, {"Sea Level 6", 6}, {"Infinite", 7}}, function(v) area = v end)
    toggle("Go To Sea Area", 60, function(v) sail = v end)

    local heads = {}
    local ehead = item("Choose Sea Event ▼", 70)
    ehead.Activated:Connect(function()
        for _, r in ipairs(heads) do r.Visible = not r.Visible end
    end)
    for i, name in ipairs({"Sea Beast", "Shark", "Terrorshark", "Piranha", "Fish Crew Member", "Ghost Ship", "Pirate Ship"}) do
        local r = item("   " .. name .. ": OFF", 70 + i) -- chọn được nhiều loại
        r.Visible, heads[i] = false, r
        r.Activated:Connect(function()
            hunting[name] = not hunting[name]
            r.Text = "   " .. name .. (hunting[name] and ": ON" or ": OFF")
        end)
    end
    local note = item("Sea Event: Sea 3 only", 90)

    local function kind(m)
        local n = clean(m.Name)
        if n == "Shark" or n == "Terrorshark" or n == "Piranha" or n == "Fish Crew Member" then return n end
        if n:find("Ghost") or n:find("FishBoat") then return "Ghost Ship" end
        if n:find("Brigade") then return "Pirate Ship" end
    end
    local function alivePart(m)
        local h, v = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("Health")
        local hp = h and h.Health or (v and v:IsA("ValueBase") and v.Value) or 0
        if hp > 0 then
            return m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart", true)
        end
    end
    local function findEvent(pos)
        local beasts = workspace:FindFirstChild("SeaBeasts")
        if hunting["Sea Beast"] then
            for _, m in ipairs(beasts and beasts:GetChildren() or {}) do
                local p = alivePart(m)
                if p and (p.Position - pos).Magnitude < 3000 then return m, p, "Sea Beast" end
            end
        end
        for _, m in ipairs(workspace.Enemies:GetChildren()) do
            local k = kind(m)
            local p = k and hunting[k] and alivePart(m)
            if p and (p.Position - pos).Magnitude < 3000 then return m, p, k end
        end
    end

    -- game hàn nhân vật vào ghế bằng Weld riêng, nên SeatPart trống
    local function seatOf(hum)
        if not hum then return end
        if hum.SeatPart then return hum.SeatPart end
        local me = hum.Parent:FindFirstChild("HumanoidRootPart")
        local boats = workspace:FindFirstChild("Boats")
        if me and boats and (hum.Sit or hum:GetState() == Enum.HumanoidStateType.Seated) then
            for _, b in ipairs(boats:GetChildren()) do -- đang ngồi sát ghế nào thì là ghế đó
                for _, d in ipairs(b:GetDescendants()) do
                    if d:IsA("VehicleSeat") and (d.Position - me.Position).Magnitude < 10 then return d end
                end
            end
        end
        local root = hum.Parent:FindFirstChild("HumanoidRootPart")
        for _, j in ipairs(root and root:GetJoints() or {}) do
            local other = j:IsA("JointInstance") and (j.Part0 == root and j.Part1 or j.Part0)
            if other and other:IsA("VehicleSeat") then return other end
        end
    end

    local function myBoat()
        local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
        local folder = workspace:FindFirstChild("Boats")
        local sp = seatOf(hum)
        if folder and sp and sp:IsDescendantOf(folder) then -- đang ngồi sẵn: dùng luôn ghế đó
            local b = sp
            while b.Parent ~= folder do b = b.Parent end
            return b, sp
        end
        for _, b in ipairs(folder and folder:GetChildren() or {}) do
            local o = b:FindFirstChild("Owner")
            local v = o and tostring(o.Value) or tostring(b:GetAttribute("Owner"))
            if v == plr.Name then
                local seat = b:FindFirstChildWhichIsA("VehicleSeat", true) or b:FindFirstChild("VehicleSeat", true)
                return b, seat
            end
        end
    end

    local held, lastDrive, sitAt = {}, 0, 0
    local function press(key, down)
        if (held[key] or false) ~= down then
            held[key] = down
            VIM:SendKeyEvent(down, Enum.KeyCode[key], false, game)
        end
    end
    -- giả lập cần gạt: ghi hướng vào bộ điều khiển của Roblox và ghế lái
    local controls, drive = nil, nil -- drive = {ga, lái} hoặc nil
    pcall(function() controls = require(plr.PlayerScripts:WaitForChild("PlayerModule", 5)):GetControls() end)
    local function apply(x, z)
        local c = controls and controls.activeController
        if c then c.moveVector = V(x, 0, z) end
    end
    local function release()
        press("W", false) press("A", false) press("D", false)
        if drive then drive = nil apply(0, 0) end
    end
    local Run = game:GetService("RunService")
    Run:BindToRenderStep("DD12_Boat", Enum.RenderPriority.Input.Value - 1, function()
        if drive then apply(drive[2], -drive[1]) end
    end)
    Run.Stepped:Connect(function()
        local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
        local seat = drive and seatOf(hum)
        if seat and seat:IsA("VehicleSeat") then
            seat.ThrottleFloat, seat.SteerFloat = drive[1], drive[2]
        end
    end)
    local DEALER = V(-16927, 12, 434)
    local tried, angle, skillAt, skill = 0, 0, 0, 0
    local seaNext = step
    step = function(dt)
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local anyHunt = false
        for _, v in pairs(hunting) do anyHunt = anyHunt or v end
        if not ((autoBoat or sail) and SEA == 3 and root and hum and hum.Health > 0) then return seaNext(dt) end

        -- 1. có sự kiện đã chọn: rời thuyền, bay đến đánh
        if anyHunt then
            local m, p, k = findEvent(root.Position)
            if m then
                hum.Sit = false
                status.Text, note.Text = "Fighting " .. k, "Fighting " .. k
                local goal = V(p.Position.X, math.max(p.Position.Y, 0) + 35, p.Position.Z)
                if moveTo(root, goal, dt) < 20 then
                    _G.DD12_AIM = p.Position
                    root.CFrame = CFrame.lookAt(root.Position, p.Position)
                    useWeapon(char, hum, p) -- vũ khí chọn ở tab Farm
                    if m:FindFirstChildOfClass("Humanoid") then
                        RS.Modules.Net["RE/RegisterAttack"]:FireServer(0)
                        sendHit(p, {{m, p}})
                    end
                    if os.clock() - skillAt > 0.8 then
                        skillAt, skill = os.clock(), skill % 3 + 1
                        local code = Enum.KeyCode[({"Z", "X", "C"})[skill]]
                        VIM:SendKeyEvent(true, code, false, game)
                        task.delay(0.15, function() VIM:SendKeyEvent(false, code, false, game) end)
                    end
                end
                return
            end
            _G.DD12_AIM = nil
        end

        -- 2. chưa có thuyền của mình: đến người bán mua
        local boat, seat = myBoat()
        if not boat then
            if not autoBoat then note.Text = "No boat of yours, enable Auto Buy Boat" return seaNext(dt) end
            if not boatName then note.Text = "Choose a boat first" return seaNext(dt) end
            note.Text = "Going to the boat dealer at Tiki"
            if moveTo(root, DEALER, dt) < 10 and os.clock() - tried > 5 then
                tried = os.clock()
                local res = RS.Remotes.CommF_:InvokeServer("BuyBoat", boatName) -- thuyền không sở hữu sẽ bị từ chối
                task.wait(2)
                if not myBoat() then
                    note.Text = "Cannot buy " .. boatName .. " (" .. tostring(res) .. ")"
                    autoBoat = false
                end
            end
            return
        end
        if not seat then -- thuyền ở xa chưa tải hết: bay lại gần
            note.Text = "Flying to your boat"
            moveTo(root, boat:GetPivot().Position + V(0, 10, 0), dt)
            return
        end

        -- 3. lên ghế lái
        if seatOf(hum) ~= seat then
            release()
            note.Text = ("v40 Boarding | sit=%s | %d studs from seat"):format(tostring(hum.Sit), (seat.Position - root.Position).Magnitude)
            if not hum.Sit and moveTo(root, seat.Position + V(0, 4, 0), dt) < 8 and os.clock() - sitAt > 1 then
                sitAt = os.clock()
                if holder then holder:Destroy() holder = nil end
                root.CFrame = seat.CFrame * CFrame.new(0, 1.5, 0)
                if firetouchinterest then -- chạm ghế để game tự cho ngồi
                    firetouchinterest(root, seat, 0)
                    firetouchinterest(root, seat, 1)
                end
                seat:Sit(hum)
            end
            return
        end
        if holder then holder:Destroy() holder = nil end

        -- 4. lái: giữ phím W/A/D, không dịch chuyển thuyền nên không bị hất ra
        local level = math.min(area or 1, 6)
        local centre = V(-21000 - (level - 1) * 4500, seat.Position.Y, 400) -- toạ độ vùng biển ước tính
        local goal = centre
        if Vector3.new(seat.Position.X - centre.X, 0, seat.Position.Z - centre.Z).Magnitude < 900 then
            angle += dt * 0.1
            goal = centre + V(math.cos(angle) * 700, 0, math.sin(angle) * 700)
        end
        local d = V(goal.X - seat.Position.X, 0, goal.Z - seat.Position.Z).Unit
        local look = V(seat.CFrame.LookVector.X, 0, seat.CFrame.LookVector.Z).Unit

        -- né đá: dò phía trước, bị chắn thì bẻ sang bên trống
        local params = RaycastParams.new()
        params.FilterType, params.IgnoreWater = Enum.RaycastFilterType.Exclude, true
        params.FilterDescendantsInstances = {boat, char}
        params.RespectCanCollide = true
        local function blocked(turn)
            local dir = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(look)
            return workspace:Raycast(seat.Position + V(0, 2, 0), dir * 160, params) ~= nil
        end
        local steer = look:Cross(d).Y -- dương: đích ở bên trái
        if look:Dot(d) < 0 and math.abs(steer) < 0.15 then steer = 1 end
        if blocked(0) then steer = blocked(35) and -1 or 1 end
        press("W", true)
        press("A", steer > 0.15)
        press("D", steer < -0.15)
        drive = {1, steer > 0.15 and -1 or (steer < -0.15 and 1 or 0)} -- -1 là trái, 1 là phải
        lastDrive = os.clock()
        note.Text = ("v40 %s - sailing, speed %d"):format(area == 7 and "Infinite (sea 6)" or "Sea level " .. level,
            seat.AssemblyLinearVelocity.Magnitude)
    end

    task.spawn(function() -- tắt chức năng hoặc đi đánh thì nhả phím
        while gui.Parent do
            if os.clock() - lastDrive > 0.3 then release() end
            task.wait(0.2)
        end
        release()
    end)

    local side
    for _, o in ipairs(frame:GetDescendants()) do
        if o:IsA("TextButton") and o.Text == "⚔️ Farm" then side = o.Parent end
    end
    local tab = item("⛵ Sea Event", 3, side)
    tab.Size, tab.TextXAlignment = UDim2.new(1, 0, 0, 27), Enum.TextXAlignment.Left
    tab.Activated:Connect(function() show("Sea Event") end)
end

-- ===== MASTERY TARGET, ESP PLAYER, NHẶT ĐỒ, ẨN THÔNG BÁO =====
do
    local Players = game:GetService("Players")
    local plr, CS = Players.LocalPlayer, game:GetService("CollectionService")
    local V = Vector3.new

    -- aim ngầm: chỉ tác động khi đang farm mastery / đánh sự kiện biển
    if hookmetamethod and checkcaller then
        local mouse = plr:GetMouse()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", function(obj, key)
            local aim = _G.DD12_AIM
            if aim and obj == mouse and not checkcaller() then
                if key == "Hit" then return CFrame.new(aim) end
            end
            return oldIndex(obj, key)
        end)
        local oldCall
        oldCall = hookmetamethod(game, "__namecall", function(obj, ...)
            local aim = _G.DD12_AIM
            if aim and not checkcaller() and typeof(obj) == "Instance" then
                local method = getnamecallmethod()
                if method == "ScreenPointToRay" or method == "ViewportPointToRay" then
                    local from = workspace.CurrentCamera.CFrame.Position
                    return Ray.new(from, (aim - from).Unit)
                end
                local char = plr.Character
                if (method == "FireServer" or method == "InvokeServer") and char
                    and (obj:IsDescendantOf(char) or obj.Name:find("ShootGun")) then
                    local args = table.pack(...)
                    for n = 1, args.n do
                        local v = args[n]
                        if typeof(v) == "Vector3" then
                            -- vectơ ngắn là hướng, dài là vị trí
                            local root = char:FindFirstChild("HumanoidRootPart")
                            args[n] = v.Magnitude <= 1.5 and root and (aim - root.Position).Unit or aim
                        elseif typeof(v) == "CFrame" then
                            args[n] = CFrame.new(aim)
                        end
                    end
                    setnamecallmethod(method)
                    return oldCall(obj, table.unpack(args, 1, args.n))
                end
                setnamecallmethod(method)
            end
            return oldCall(obj, ...)
        end)
    else
        warn("DD12: executor không hỗ trợ hookmetamethod, không aim được")
    end

    local function item(page, text, order)
        local b = button(text, {Size = UDim2.new(1, -8, 0, 27), LayoutOrder = order, TextSize = 12,
            Font = Enum.Font.GothamMedium, TextColor3 = Color3.fromRGB(45, 30, 45), BackgroundColor3 = Color3.new(1, 1, 1)}, pages[page])
        corner(b)
        return b
    end

    local TARGETS = {
        {name = "Nearest"},
        {name = "Bone", home = V(-9500, 180, 5800), mobs = {"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy"}},
        {name = "Cake Prince", home = V(-2022, 60, -12300), mobs = {"Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker"}},
    }
    local head, rows = item("Farm", "Mastery Target: Nearest ▼", 34), {}
    head.Activated:Connect(function()
        for _, r in ipairs(rows) do r.Visible = not r.Visible end
    end)
    for i, t in ipairs(TARGETS) do
        local r = item("Farm", "   " .. t.name, 34)
        r.Visible, rows[i] = false, r
        r.Activated:Connect(function()
            _G.DD12_MLIST = t.mobs and t or nil
            head.Text = "Mastery Target: " .. t.name .. " ▼"
            for _, o in ipairs(rows) do o.Visible = false end
        end)
    end
    local heights, idx = {9, 12, 16, 20, 6}, 1
    local hb = item("Farm", "Mastery Height: 9 (tap to change)", 35)
    hb.Activated:Connect(function()
        idx = idx % #heights + 1
        _G.DD12_MH = heights[idx]
        hb.Text = "Mastery Height: " .. heights[idx] .. " (tap to change)"
    end)

    local on = {}
    local function sw(page, name, order) -- nút có công tắc
        local b = item(page, name .. ": OFF", order)
        local track = new("Frame", {Size = UDim2.fromOffset(34, 16), Position = UDim2.new(1, -42, 0.5, -8),
            BackgroundColor3 = Color3.fromRGB(90, 90, 95), ZIndex = 3}, b)
        local knob = new("Frame", {Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(2, 2),
            BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 4}, track)
        corner(track, 8) corner(knob, 6)
        b:GetPropertyChangedSignal("Text"):Connect(function()
            local v = b.Text:sub(-4) == ": ON"
            track.BackgroundColor3 = v and Color3.fromRGB(60, 190, 90) or Color3.fromRGB(90, 90, 95)
            knob.Position = UDim2.fromOffset(v and 20 or 2, 2)
        end)
        b.Activated:Connect(function()
            on[name] = not on[name]
            b.Text = name .. (on[name] and ": ON" or ": OFF")
        end)
    end
    sw("Esp", "Esp Player", 23)
    sw("Setting", "Tween Chest", 10)
    sw("Setting", "Tween Berries", 11)
    sw("Setting", "Remove Notify", 12)

    -- ESP người chơi
    local marks = {}
    task.spawn(function()
        while gui.Parent do
            pcall(function()
                local me = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                for _, p in ipairs(Players:GetPlayers()) do
                    local char = p ~= plr and p.Character
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    local m = marks[p]
                    if on["Esp Player"] and root and hum and me then
                        if not m or m.Parent ~= root then
                            if m then m:Destroy() end
                            m = new("BillboardGui", {Size = UDim2.fromOffset(200, 40), AlwaysOnTop = true,
                                StudsOffset = V(0, 3, 0)}, root)
                            new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextSize = 13,
                                TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0, Font = Enum.Font.GothamBold}, m)
                            marks[p] = m
                        end
                        local data = p:FindFirstChild("Data")
                        local lv = data and data:FindFirstChild("Level") and data.Level.Value or "?"
                        m.TextLabel.Text = ("%s | Lv %s\nHP %d%% | %d m"):format(p.Name, tostring(lv),
                            math.floor(hum.Health / math.max(hum.MaxHealth, 1) * 100),
                            math.floor((root.Position - me.Position).Magnitude * 0.28))
                    elseif m then
                        m:Destroy()
                        marks[p] = nil
                    end
                end
                for p, m in pairs(marks) do
                    if not p.Parent then m:Destroy() marks[p] = nil end
                end
            end)
            task.wait(0.5)
        end
        for _, m in pairs(marks) do m:Destroy() end
    end)

    -- nhặt rương / quả mọng
    local skip = {} -- đã ghé thì bỏ qua 60 giây
    local function nearest(tag, pos, valid)
        local best, part, dist = nil, nil, math.huge
        for _, o in ipairs(CS:GetTagged(tag)) do
            if valid(o) and (not skip[o] or os.clock() - skip[o] > 60) then
                local model = tag == "BerryBush" and o.Parent or o
                local p = model:GetPivot().Position
                if (p - pos).Magnitude < dist then best, part, dist = p, o, (p - pos).Magnitude end
            end
        end
        return best, part
    end

    local arrived
    local lootNext = step
    step = function(dt)
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root and (on["Tween Chest"] or on["Tween Berries"]) then
            local goal, obj, berry
            if on["Tween Berries"] then
                goal, obj = nearest("BerryBush", root.Position, function(o) return next(o:GetAttributes()) ~= nil end)
                berry = goal ~= nil
            end
            if not goal and on["Tween Chest"] then
                goal, obj = nearest("_ChestTagged", root.Position, function(o) return not o:GetAttribute("IsDisabled") end)
            end
            if goal then
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
                status.Text = berry and "Collecting berries" or "Collecting chest"
                if moveTo(root, goal, dt) < 6 then
                    arrived = arrived or os.clock()
                    if berry and fireproximityprompt then
                        for _, d in ipairs(obj.Parent:GetDescendants()) do
                            if d:IsA("ProximityPrompt") then fireproximityprompt(d) end
                        end
                    end
                    if os.clock() - arrived > 2 then skip[obj], arrived = os.clock(), nil end
                else
                    arrived = nil
                end
                return
            end
        end
        lootNext(dt)
    end

    -- ẩn mọi thông báo thường, chỉ giữ sự kiện và boss
    local KEEP = {"raid", "factory", "castle", "pirate", "spawn", "appear", "cake prince", "tyrant", "beard", "rip_indra",
        "nhà máy", "hải tặc", "xuất hiện", "tấn công", "pháo đài", "râu", "hoàng tử bánh", "full moon", "trăng"}
    local NOISE = {"exp", "kinh nghi", "earned", "đã nhận", "nhận được", "beli"}
    local hidden = {}
    local function has(t, list)
        for _, w in ipairs(list) do
            if t:find(w, 1, true) then return true end
        end
    end
    local function check(label, inNotify)
        if not label:IsA("TextLabel") then return end
        local t = label.Text:gsub("<[^>]->", ""):lower() -- bỏ thẻ RichText
        if t == "" or has(t, KEEP) then return end
        if inNotify or has(t, NOISE) and (t:find("%d") ~= nil) then
            hidden[label] = hidden[label] or {label.Visible, label.TextTransparency, label.TextStrokeTransparency}
            label.Visible, label.TextTransparency, label.TextStrokeTransparency = false, 1, 1
        end
    end
    local function sweep(all)
        for _, g in ipairs(plr.PlayerGui:GetChildren()) do
            local notify = g.Name:lower():find("notif") ~= nil
            if notify or all then
                for _, d in ipairs(g:GetDescendants()) do
                    check(d, notify or (d.Parent and d.Parent.Name:lower():find("notif") ~= nil))
                end
            end
        end
    end
    local tick0 = 0
    game:GetService("RunService").RenderStepped:Connect(function()
        if not gui.Parent then return end
        if on["Remove Notify"] then
            local all = os.clock() - tick0 > 0.5
            if all then tick0 = os.clock() end
            sweep(all)
        elseif next(hidden) then -- tắt thì trả lại như cũ
            for label, v in pairs(hidden) do
                label.Visible, label.TextTransparency, label.TextStrokeTransparency = v[1], v[2], v[3]
            end
            table.clear(hidden)
        end
    end)
end

-- ===== COLOR UI + STYLE UI =====
do
    local TS, Lighting = game:GetService("TweenService"), game:GetService("Lighting")
    local plr = game:GetService("Players").LocalPlayer
    local white, rgb = Color3.new(1, 1, 1), Color3.fromRGB
    local THEMES = {
        White = {bg = rgb(255, 236, 243), row = white, text = rgb(45, 30, 45), accent = rgb(236, 98, 150)},
        Black = {bg = rgb(16, 16, 18), row = rgb(40, 40, 46), text = white, accent = rgb(236, 98, 150), label = white},
        ["Green Lemon"] = {bg = rgb(150, 205, 70), row = white, text = rgb(35, 60, 15), accent = rgb(80, 140, 25)},
        ["Light Pink"] = {bg = rgb(255, 214, 228), row = rgb(255, 242, 247), text = rgb(110, 40, 70), accent = rgb(245, 140, 180)},
        Pineapple = {bg = rgb(255, 212, 60), row = rgb(255, 248, 210), text = rgb(90, 65, 0), accent = rgb(205, 130, 0)},
    }
    local GLASS = {bg = rgb(190, 192, 198), row = white, text = rgb(20, 20, 25), accent = rgb(0, 122, 255), label = rgb(20, 20, 25)}
    local theme, glass, pending, sel, side = THEMES.White, false, false, nil, nil
    local orig = {}

    local function item(text, order)
        local b = button(text, {Size = UDim2.new(1, -8, 0, 27), LayoutOrder = order, TextSize = 12,
            Font = Enum.Font.GothamMedium}, pages.Setting)
        corner(b)
        return b
    end

    -- Speed / Jump / Fog
    local speed, jump, noFog = nil, nil, false
    local hum0 = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
    local baseSpeed = math.floor(hum0 and hum0.WalkSpeed or 16)
    local baseJump = math.floor(hum0 and hum0.JumpPower or 50)
    _G.DD12_SLIDER("Setting", "Speed Change", math.min(baseSpeed, 5000), 5000, 20, function(v) speed = v end)
    _G.DD12_SLIDER("Setting", "Jump Change", math.min(baseJump, 200), 200, 21, function(v) jump = v end)
    for _, o in ipairs(pages.Setting:GetChildren()) do
        if o:IsA("TextButton") and (o.Text:find("^Speed Change") or o.Text:find("^Jump Change")) then
            o.Size, o.TextSize, o.Font = UDim2.new(1, -8, 0, 27), 12, Enum.Font.GothamMedium
            corner(o)
        end
    end
    local fog = item("Remove Fog: OFF", 22)
    fog.Activated:Connect(function()
        noFog = not noFog
        fog.Text = "Remove Fog: " .. (noFog and "ON" or "OFF")
    end)
    game:GetService("RunService").Heartbeat:Connect(function()
        if not gui.Parent then return end
        local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            if speed and speed > baseSpeed then hum.WalkSpeed = speed end
            if jump and jump > baseJump then hum.UseJumpPower, hum.JumpPower = true, jump end
        end
        if noFog then
            Lighting.FogEnd = 1e9
            for _, o in ipairs(Lighting:GetDescendants()) do
                if o:IsA("Atmosphere") then o.Density = 0 end
            end
        end
    end)

    local function paint(o)
        local t = glass and GLASS or theme
        if o:IsA("UIStroke") then
            o.Color = glass and white or t.accent
        elseif o:IsA("TextButton") or o:IsA("TextLabel") then
            local text = o.Text
            local active = o == sel or text:match(": ON$") ~= nil
            local title = text:find("4MuaAlone") ~= nil
            if orig[o] == nil then orig[o] = o.BackgroundTransparency end
            if orig[o] >= 1 then -- chữ tiêu đề nhóm
                o.TextColor3 = t.label or t.accent
                return
            end
            o.BackgroundTransparency = glass and ((active or title) and 0.2 or 0.45) or orig[o]
            o.BackgroundColor3 = (title or active) and t.accent or t.row
            o.TextColor3 = (title or active) and white or t.text
            o.TextStrokeTransparency = 1
        end
    end
    local function applyAll()
        frame.BackgroundColor3 = (glass and GLASS or theme).bg
        frame.BackgroundTransparency = glass and 0.45 or 0
        for _, o in ipairs(frame:GetDescendants()) do paint(o) end
    end

    local colorHead, colors = item("Color UI: White ▼", 40), {}
    colorHead.Activated:Connect(function()
        for _, r in ipairs(colors) do r.Visible = not r.Visible end
    end)
    for i, name in ipairs({"White", "Black", "Green Lemon", "Light Pink", "Pineapple"}) do
        local r = item("   " .. name, 40 + i)
        r.Visible, colors[i] = false, r
        r.Activated:Connect(function()
            theme, colorHead.Text = THEMES[name], "Color UI: " .. name .. " ▼"
            for _, o in ipairs(colors) do o.Visible = false end
            applyAll() -- khi đang Liquid Glass thì màu chỉ có tác dụng lúc về Default
        end)
    end

    local styleHead, styles = item("Style UI: Default ▼", 30), {}
    styleHead.Activated:Connect(function()
        for _, r in ipairs(styles) do r.Visible = not r.Visible end
    end)
    for i, name in ipairs({"Default", "Liquid Glass Style"}) do
        local r = item("   " .. name, 30 + i)
        r.Visible, styles[i] = false, r
        r.Activated:Connect(function()
            pending, styleHead.Text = i == 2, "Style UI: " .. name .. " ▼"
            for _, o in ipairs(styles) do o.Visible = false end
        end)
    end

    local shine -- vệt sáng trên mặt kính
    local function setStyle()
        glass = pending
        if shine then shine:Destroy() shine = nil end
        applyAll()
    end
    _G.DD12_APPLY = setStyle
    local press = item("Press To Change", 33)
    press.Activated:Connect(setStyle)

    for _, o in ipairs(frame:GetDescendants()) do
        if o:IsA("TextButton") and o.Text == "⚔️ Farm" then side, sel = o.Parent, o end
    end
    for _, t in ipairs(side:GetChildren()) do
        if t:IsA("TextButton") then
            t.Activated:Connect(function() sel = t applyAll() end)
        end
    end

    local function watch(o)
        if o:IsA("TextButton") or o:IsA("TextLabel") then
            for _, prop in ipairs({"BackgroundColor3", "TextColor3", "Text"}) do
                o:GetPropertyChangedSignal(prop):Connect(function() paint(o) end)
            end
        end
    end
    for _, o in ipairs(frame:GetDescendants()) do watch(o) end

    -- Liquid Glass: khung chọn rơi xuống từng dòng
    for _, p in pairs(pages) do
        for _, o in ipairs(p:GetChildren()) do
            if o:IsA("TextButton") and o.Text:match("^   ") then
                o:GetPropertyChangedSignal("Visible"):Connect(function()
                    if glass and o.Visible then
                        o.ClipsDescendants, o.Size = true, UDim2.new(1, -8, 0, 0)
                        TS:Create(o, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Size = UDim2.new(1, -8, 0, 27)}):Play()
                    end
                end)
            end
        end
    end
    for _, o in ipairs(frame:GetChildren()) do
        if o:IsA("ImageLabel") and o.Size == UDim2.fromScale(1, 1) then o:Destroy() end -- ảnh nền
    end
    applyAll()
end

-- ===== SAVE SETTING =====
do
    local Http = game:GetService("HttpService")
    local FILE = "dd12_settings.json"
    local ACCENT, INK, WHITE = Color3.fromRGB(236, 98, 150), Color3.fromRGB(45, 30, 45), Color3.new(1, 1, 1)
    local toggles, rows, picks = {}, {}, {}

    for name, p in pairs(pages) do
        local heads = {}
        for _, o in ipairs(p:GetChildren()) do
            if o:IsA("TextButton") and o.Text:find("▼") then table.insert(heads, o) end
        end
        for _, o in ipairs(p:GetChildren()) do
            if o:IsA("TextButton") then
                local base = o.Text:match("^(.-): O[NF]F?$")
                if base then
                    toggles[name .. "|" .. base .. "|" .. o.LayoutOrder] = o
                elseif o.Text:match("^   ") then -- dòng trong khung chọn
                    local head -- khung gần nhất phía trên
                    for _, h in ipairs(heads) do
                        if h.LayoutOrder <= o.LayoutOrder and (not head or h.LayoutOrder > head.LayoutOrder) then head = h end
                    end
                    local group = name .. "|" .. (head and head.LayoutOrder or 0)
                    local key = group .. "|" .. o.Text
                    rows[key] = o
                    o.Activated:Connect(function() picks[group] = key end)
                end
            end
        end
    end

    local function press(b) -- bấm nút bằng code
        if getconnections then
            for _, c in ipairs(getconnections(b.Activated)) do c:Fire() end
        elseif firesignal then
            firesignal(b.Activated)
        end
    end

    local save = button("Save Setting", {Size = UDim2.new(1, -8, 0, 27), LayoutOrder = 50, BackgroundColor3 = WHITE,
        TextColor3 = INK, TextSize = 12, Font = Enum.Font.GothamMedium}, pages.Setting)
    corner(save)
    save.Activated:Connect(function()
        local data = {on = {}, picks = picks, sliders = _G.DD12_VALUES or {}}
        for key, b in pairs(toggles) do
            if b.Text:sub(-4) == ": ON" then table.insert(data.on, key) end
        end
        local ok = writefile and pcall(writefile, FILE, Http:JSONEncode(data))
        save.Text = ok and "Saved" or "Cannot save"
        task.wait(2)
        save.Text = "Save Setting"
    end)

    task.spawn(function() -- tự nạp sau hiệu ứng mở script
        if not (isfile and readfile and isfile(FILE)) then return end
        task.wait(6)
        local ok, data = pcall(function() return Http:JSONDecode(readfile(FILE)) end)
        if not ok or not gui.Parent then return end
        for title, v in pairs(data.sliders or {}) do
            if _G.DD12_SLIDERS and _G.DD12_SLIDERS[title] then _G.DD12_SLIDERS[title](v) end
        end
        for group, key in pairs(data.picks or {}) do
            if rows[key] then picks[group] = key press(rows[key]) end
        end
        task.wait(0.5)
        if _G.DD12_APPLY then _G.DD12_APPLY() end
        for _, key in ipairs(data.on or {}) do
            local b = toggles[key]
            if b and b.Text:sub(-5) == ": OFF" then
                press(b)
                task.wait(0.2)
            end
        end
    end)
end

-- ===== ẨN CON TRỎ KHI ĐANG FARM =====
do
    local UIS, hid = game:GetService("UserInputService"), false
    game:GetService("RunService").RenderStepped:Connect(function()
        if not gui.Parent then return end
        local active = farming or _G.DD12_MAT or _G.DD12_SPC or _G.DD12_TYR or _G.DD12_MST or _G.DD12_EVT
        if active then
            UIS.MouseIconEnabled, hid = false, true
        elseif hid then
            UIS.MouseIconEnabled, hid = true, false
        end
    end)
end
