--[[
================================================================
  AUREX Hub 99คืน  ·  Night Forest (FireUI Adapter + Toggle Pill)
  Godmode ติดหลังรีเซ็ต · Fly · Noclip · Tree HP · Warps
================================================================
]]

local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer

local function notify(title, text)
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = tostring(title),
			Text = tostring(text),
			Duration = 3,
		})
	end)
end

-- ═══════════════ STATE ═══════════════
local flying = false
local flySpeed = 60
local noclipEnabled = false
local infJumpEnabled = false
local speedEnabled = false
local speedVal = 28
local godEnabled = false
local treeFarm = false
local treeRange = 20
local treeSpeed = 0.3
local killAura = false
local killRange = 150
local killDelay = 0.05
local fogOff = false
local killAuraCount = 0

local char, hrp, humanoid
local vv, gyro
local conns = {}
local function track(c)
	if c then table.insert(conns, c) end
	return c
end

local function bind(c)
	char = c
	if not c then
		hrp, humanoid = nil, nil
		return
	end
	hrp = c:FindFirstChild("HumanoidRootPart") or c:WaitForChild("HumanoidRootPart", 5)
	humanoid = c:FindFirstChildOfClass("Humanoid") or c:WaitForChild("Humanoid", 5)
end
bind(player.Character)

-- ═══════════════ GODMODE (ไม่ถูกรีเซ็ต) ═══════════════
local godLoop
local function stopGod()
	godEnabled = false
	if godLoop then
		godLoop:Disconnect()
		godLoop = nil
	end
end

local function startGod()
	godEnabled = true
	pcall(function()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/livezalaeveryday/99-Night-Forest/refs/heads/main/godmode"))()
	end)
	if godLoop then godLoop:Disconnect() end
	godLoop = RS.Heartbeat:Connect(function()
		if not godEnabled then return end
		if humanoid and humanoid.Parent then
			pcall(function()
				if humanoid.MaxHealth < 1e9 then humanoid.MaxHealth = 1e9 end
				if humanoid.Health < humanoid.MaxHealth then humanoid.Health = humanoid.MaxHealth end
			end)
		end
	end)
	track(godLoop)
	notify("อมตะ", "เปิดแล้ว — ติดหลังรีเซ็ตตัว")
end

local function reapplyGodAfterSpawn()
	if not godEnabled then return end
	task.spawn(function()
		task.wait(0.5)
		pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/livezalaeveryday/99-Night-Forest/refs/heads/main/godmode"))()
		end)
		task.wait(0.2)
		if humanoid then
			pcall(function()
				humanoid.MaxHealth = 1e9
				humanoid.Health = 1e9
			end)
		end
	end)
end

-- ═══════════════ FLY ═══════════════
local function stopFlying()
	flying = false
	if vv then pcall(function() vv:Destroy() end) vv = nil end
	if gyro then pcall(function() gyro:Destroy() end) gyro = nil end
	if humanoid and humanoid.Parent then
		pcall(function() humanoid.PlatformStand = false end)
	end
end

local function startFlying()
	stopFlying()
	if not hrp or not humanoid then bind(player.Character) end
	if not hrp or not humanoid then return end
	flying = true
	vv = Instance.new("BodyVelocity")
	vv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	vv.Velocity = Vector3.zero
	vv.Parent = hrp
	gyro = Instance.new("BodyGyro")
	gyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	gyro.P = 9e4
	gyro.Parent = hrp
	humanoid.PlatformStand = true
end

track(RS.RenderStepped:Connect(function()
	if flying and vv and gyro and hrp and humanoid then
		local cam = Workspace.CurrentCamera
		if not cam then return end
		local forward = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
		if forward.Magnitude > 0 then forward = forward.Unit end
		local right = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
		if right.Magnitude > 0 then right = right.Unit end
		local moveVec = Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then moveVec += forward end
		if UIS:IsKeyDown(Enum.KeyCode.S) then moveVec -= forward end
		if UIS:IsKeyDown(Enum.KeyCode.A) then moveVec -= right end
		if UIS:IsKeyDown(Enum.KeyCode.D) then moveVec += right end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then moveVec += Vector3.new(0, 1, 0) end
		if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then moveVec += Vector3.new(0, -1, 0) end
		vv.Velocity = moveVec.Magnitude > 0 and (moveVec.Unit * flySpeed) or Vector3.zero
		if moveVec.X ~= 0 or moveVec.Z ~= 0 then
			gyro.CFrame = CFrame.new(hrp.Position, hrp.Position + Vector3.new(moveVec.X, 0, moveVec.Z))
		end
	end
end))

-- ═══════════════ NOCLIP / INFJUMP / SPEED ═══════════════
track(RS.Stepped:Connect(function()
	if noclipEnabled and char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then part.CanCollide = false end
		end
	end
end))

track(UIS.JumpRequest:Connect(function()
	if infJumpEnabled and humanoid then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end))

track(RS.Heartbeat:Connect(function()
	if speedEnabled and humanoid then
		pcall(function() humanoid.WalkSpeed = speedVal end)
	end
end))

-- ═══════════════ WARPS ═══════════════
local Warps = {
	{ Name = "บ้าน / จุดเกิด", CF = CFrame.new(12.079488, 0, 3.2662038, 0, 0, 1, 0, 1, 0, -1, 0, 0) },
	{ Name = "แคมป์ไฟกลาง", CF = CFrame.new(0, 5, 0) },
	{ Name = "ป่าใกล้บ้าน", CF = CFrame.new(40, 5, 40) },
	{ Name = "ที่สูง", CF = CFrame.new(0, 50, 0) },
}

local function warpTo(cf)
	if not hrp then bind(player.Character) end
	if hrp then
		hrp.CFrame = cf
		notify("วาร์ป", "ถึงแล้ว")
	end
end

task.spawn(function()
	task.wait(1)
	local keywords = {
		camp = "แคมป์", fire = "กองไฟ", cabin = "บ้านไม้",
		castle = "ปราสาท", diamond = "เพชร", chest = "หีบ",
		bridge = "สะพาน", lake = "ทะเลสาบ", mountain = "ภูเขา",
	}
	for _, inst in ipairs(Workspace:GetDescendants()) do
		if #Warps > 20 then break end
		if inst:IsA("BasePart") or inst:IsA("Model") then
			local n = string.lower(inst.Name)
			for key, label in pairs(keywords) do
				if n:find(key) then
					local part = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart", true)
					if part then
						table.insert(Warps, {
							Name = label .. " (" .. inst.Name .. ")",
							CF = part.CFrame + Vector3.new(0, 5, 0),
						})
					end
					break
				end
			end
		end
	end
end)

-- ═══════════════ HTTP HELPERS ═══════════════
local function runUrl(url, okMsg)
	local ok, src = pcall(function() return game:HttpGet(url) end)
	if ok and type(src) == "string" then
		local ok2, err = pcall(function() loadstring(src)() end)
		if ok2 then notify("สำเร็จ!", okMsg or "OK") else notify("Error", tostring(err):sub(1, 40)) end
	else
		notify("Error", "โหลดลิงก์ไม่สำเร็จ")
	end
end

-- ═══════════════ TREE FARM ═══════════════
local function getAxe()
	local inv = player:FindFirstChild("Inventory")
	if not inv then return nil end
	for _, n in ipairs({ "Strong Axe", "Good Axe", "Old Axe", "Scythe" }) do
		local w = inv:FindFirstChild(n)
		if w then return w end
	end
	return inv:FindFirstChildOfClass("Tool")
end

local function chopTrees()
	if not treeFarm or not hrp then return end
	local foliage = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Foliage")
	if not foliage then return end
	local axe = getAxe()
	if not axe then return end
	local re = ReplicatedStorage:FindFirstChild("RemoteEvents")
	local evt = re and re:FindFirstChild("ToolDamageObject")
	if not evt then return end
	for _, v in ipairs(foliage:GetChildren()) do
		if not treeFarm then break end
		if (v.Name == "Small Tree" or v.Name == "Big Tree" or v.Name:find("Tree")) and v:FindFirstChild("Trunk") then
			if (hrp.Position - v.Trunk.Position).Magnitude <= treeRange then
				pcall(function()
					evt:InvokeServer(v, axe, "1_7635353185", v.Trunk.CFrame)
				end)
				task.wait(treeSpeed)
			end
		end
	end
end

track(RS.Heartbeat:Connect(function()
	if treeFarm then pcall(chopTrees) end
end))

-- ═══════════════ KILL AURA ═══════════════
local priorityWeapons = {
	"Scythe", "Infernal Sword", "Strong Axe", "Good Axe", "Vampire Scythe",
	"Laser Sword", "Ice Sword", "Poison Spear", "Katana", "Spear", "Trident",
	"Morningstar", "Old Axe", "Cultist King Mace", "Obsidiron Hammer",
}
local function getWeapon()
	local inv = player:FindFirstChild("Inventory")
	if not inv then return nil end
	for _, name in ipairs(priorityWeapons) do
		local w = inv:FindFirstChild(name)
		if w then return w end
	end
	return inv:FindFirstChildOfClass("Tool")
end

local function damageTarget(target, tool)
	if not tool then return end
	local re = ReplicatedStorage:FindFirstChild("RemoteEvents")
	local evt = re and re:FindFirstChild("ToolDamageObject")
	if not evt then return end
	local thrp = target:FindFirstChild("HumanoidRootPart")
	local cf = thrp and thrp.CFrame or CFrame.new()
	killAuraCount += 1
	pcall(function()
		evt:InvokeServer(target, tool, tostring(killAuraCount) .. "_7367831688", cf)
	end)
end

local function killAuraTick()
	if not killAura or not hrp then return end
	local tool = getWeapon()
	if not tool then return end
	local characters = Workspace:FindFirstChild("Characters")
	if not characters then return end
	for _, target in ipairs(characters:GetChildren()) do
		if target ~= char then
			local thrp = target:FindFirstChild("HumanoidRootPart")
			local th = target:FindFirstChildOfClass("Humanoid")
			if thrp and th and th.Health > 0 and (hrp.Position - thrp.Position).Magnitude <= killRange then
				damageTarget(target, tool)
				if killDelay > 0 then task.wait(killDelay) end
			end
		end
	end
end

track(RS.Heartbeat:Connect(function()
	if killAura then pcall(killAuraTick) end
end))

-- ═══════════════ TREE HP BARS ═══════════════
local TreeHPToggle = false
local TreeHPConnections = {}
local TreeHPGuis = {}

local function CreateTreeHPBar(tree)
	if not tree or TreeHPGuis[tree] then return end
	local trunk = tree:FindFirstChild("Trunk")
	if not trunk then return end
	local bill = Instance.new("BillboardGui")
	bill.Name = "TreeHPBar"
	bill.Adornee = trunk
	bill.Size = UDim2.new(3, 0, 0.6, 0)
	bill.StudsOffset = Vector3.new(0, 4, 0)
	bill.AlwaysOnTop = true
	bill.LightInfluence = 0
	bill.Parent = trunk

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 0.3
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.Parent = bill
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
	fill.BorderSizePixel = 0
	fill.Parent = frame
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)

	TreeHPGuis[tree] = { Billboard = bill, Fill = fill }
end

local function UpdateTreeHPBar(tree)
	local guiData = TreeHPGuis[tree]
	if not guiData then return end
	local currentHP = tree:GetAttribute("Health") or 0
	local maxHP = tree:GetAttribute("MaxHealth") or 100
	local percent = math.clamp(currentHP / math.max(maxHP, 1), 0, 1)
	guiData.Fill.Size = UDim2.fromScale(percent, 1)
	if percent > 0.7 then
		guiData.Fill.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
	elseif percent > 0.4 then
		guiData.Fill.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
	elseif percent > 0.2 then
		guiData.Fill.BackgroundColor3 = Color3.fromRGB(255, 165, 0)
	else
		guiData.Fill.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
	end
end

local function EnableTreeHP()
	if TreeHPToggle then return end
	TreeHPToggle = true
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and obj:FindFirstChild("Trunk")
			and (obj:FindFirstChild("TreeClass") or obj.Name:find("Tree") or obj.Name == "Small Tree" or obj.Name == "Big Tree") then
			CreateTreeHPBar(obj)
		end
	end
	TreeHPConnections.Added = Workspace.DescendantAdded:Connect(function(obj)
		if not TreeHPToggle then return end
		task.wait(0.2)
		if obj:IsA("Model") and obj:FindFirstChild("Trunk")
			and (obj:FindFirstChild("TreeClass") or obj.Name:find("Tree")) then
			CreateTreeHPBar(obj)
		end
	end)
	TreeHPConnections.Update = RS.Heartbeat:Connect(function()
		if not TreeHPToggle then return end
		for tree, _ in pairs(TreeHPGuis) do
			if tree and tree.Parent and tree:FindFirstChild("Trunk") then
				UpdateTreeHPBar(tree)
			else
				if TreeHPGuis[tree] then
					pcall(function() TreeHPGuis[tree].Billboard:Destroy() end)
					TreeHPGuis[tree] = nil
				end
			end
		end
	end)
	notify("ต้นไม้", "เปิดหลอด HP แล้ว")
end

local function DisableTreeHP()
	if not TreeHPToggle then return end
	TreeHPToggle = false
	for _, data in pairs(TreeHPGuis) do
		if data.Billboard then pcall(function() data.Billboard:Destroy() end) end
	end
	TreeHPGuis = {}
	for _, conn in pairs(TreeHPConnections) do
		if conn then conn:Disconnect() end
	end
	TreeHPConnections = {}
	notify("ต้นไม้", "ปิดหลอด HP")
end

-- ═══════════════ RESPAWN ═══════════════
track(player.CharacterAdded:Connect(function(c)
	task.wait(0.3)
	bind(c)
	stopFlying()
	noclipEnabled = false
	reapplyGodAfterSpawn()
end))

-- ═══════════════ FOG ═══════════════
local function disableFog()
	fogOff = true
	Lighting.FogEnd = 100000
	Lighting.FogStart = 0
	for _, v in ipairs(Lighting:GetDescendants()) do
		if v:IsA("Atmosphere") then v:Destroy() end
	end
	track(Lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
		if fogOff then Lighting.FogEnd = 100000 end
	end))
	track(Lighting.DescendantAdded:Connect(function(v)
		if fogOff and v:IsA("Atmosphere") then v:Destroy() end
	end))
	notify("หมอก", "ปิดถาวรแล้ว")
end

-- ════════════════════════════════════════════════
-- FIREUI LIBRARY WRAPPER + ปุ่มเปิด-ปิดทรงแคปซูลลากได้
-- ════════════════════════════════════════════════
local FireUI = (getgenv and getgenv().FireUI) or rawget(_G, "FireUI")

local function createTogglePill(titleText, onToggle, initialOpen)
	local function getGuiParent()
		local ok, h = pcall(function() return gethui and gethui() end)
		if ok and h then return h end
		local cg = game:GetService("CoreGui")
		if pcall(function() local t = Instance.new("ScreenGui"); t.Parent = cg; t:Destroy() end) then return cg end
		return player:WaitForChild("PlayerGui")
	end

	local parent = getGuiParent()
	local old = parent:FindFirstChild("AUREX99_TogglePill")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "AUREX99_TogglePill"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = parent

	local pill = Instance.new("TextButton")
	pill.Name = "PillToggle"
	pill.Size = UDim2.fromOffset(186, 44)
	pill.Position = UDim2.fromOffset(20, 120)
	pill.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
	pill.Text = ""
	pill.AutoButtonColor = false
	pill.Parent = gui
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(216, 216, 216)
	stroke.Thickness = 1.2
	stroke.Transparency = 0.35
	stroke.Parent = pill

	local grad = Instance.new("UIGradient")
	grad.Rotation = 155
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 45, 52)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(18, 18, 22)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 60, 70)),
	})
	grad.Parent = pill

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(10, 10)
	dot.Position = UDim2.new(0, 14, 0.5, -5)
	dot.BackgroundColor3 = initialOpen and Color3.fromRGB(110, 255, 165) or Color3.fromRGB(150, 150, 160)
	dot.BorderSizePixel = 0
	dot.Parent = pill
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(30, 0)
	label.Size = UDim2.new(1, -84, 1, 0)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = Color3.fromRGB(245, 245, 250)
	label.Text = titleText
	label.Parent = pill

	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromOffset(44, 24)
	badge.AnchorPoint = Vector2.new(1, 0.5)
	badge.Position = UDim2.new(1, -10, 0.5, 0)
	badge.BackgroundColor3 = initialOpen and Color3.fromRGB(216, 216, 216) or Color3.fromRGB(42, 42, 48)
	badge.BorderSizePixel = 0
	badge.Parent = pill
	Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)

	local badgeText = Instance.new("TextLabel")
	badgeText.Size = UDim2.fromScale(1, 1)
	badgeText.BackgroundTransparency = 1
	badgeText.Font = Enum.Font.GothamBold
	badgeText.TextSize = 11
	badgeText.Text = initialOpen and "ON" or "OFF"
	badgeText.TextColor3 = initialOpen and Color3.fromRGB(12, 12, 14) or Color3.fromRGB(185, 185, 195)
	badgeText.Parent = badge

	local isOpen = initialOpen
	local function setVisual(state)
		isOpen = state
		badgeText.Text = state and "ON" or "OFF"
		TweenService:Create(dot, TweenInfo.new(0.2), {
			BackgroundColor3 = state and Color3.fromRGB(110, 255, 165) or Color3.fromRGB(150, 150, 160),
		}):Play()
		TweenService:Create(badge, TweenInfo.new(0.2), {
			BackgroundColor3 = state and Color3.fromRGB(216, 216, 216) or Color3.fromRGB(42, 42, 48),
		}):Play()
		badgeText.TextColor3 = state and Color3.fromRGB(12, 12, 14) or Color3.fromRGB(185, 185, 195)
	end

	-- ลากได้โดยไม่ตีกับการคลิกเปิด/ปิด
	local dragging, moved, startInput, startPos = false, false, nil, nil
	pill.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging, moved = true, false
			startInput = inp.Position
			startPos = pill.Position
		end
	end)
	track(UIS.InputChanged:Connect(function(inp)
		if not dragging then return end
		if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
			local delta = inp.Position - startInput
			if not moved and delta.Magnitude < 5 then return end
			moved = true
			local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			pill.Position = UDim2.fromOffset(
				math.clamp(startPos.X.Offset + delta.X, 0, math.max(vp.X - pill.AbsoluteSize.X, 0)),
				math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(vp.Y - pill.AbsoluteSize.Y, 0))
			)
		end
	end))
	track(UIS.InputEnded:Connect(function(inp)
		if not dragging then return end
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			if not moved then
				setVisual(not isOpen)
				if onToggle then onToggle(isOpen) end
			end
		end
	end))

	return {
		Gui = gui,
		SetState = setVisual,
		GetState = function() return isOpen end,
	}
end

local function buildFireUIWindow()
	local windowVisible = true
	local setWindowVisible

	-- หากมี FireUI Library อยู่ใน environment ให้เรียกใช้งานก่อน
	if FireUI and type(FireUI.CreateWindow) == "function" then
		local ok, win = pcall(function()
			return FireUI:CreateWindow({
				Title = "AUREX Hub 99คืน",
				Subtitle = "Night Forest",
				Theme = "SilverGlass",
			})
		end)
		if ok and win then
			local function addSection(tab, title)
				if tab.Section then return tab:Section({ Title = title }) end
				if tab.CreateSection then return tab:CreateSection(title) end
				return tab
			end
			local function addToggle(sec, title, cb)
				if sec.Toggle then return sec:Toggle({ Title = title, Default = false, Callback = cb }) end
				if sec.CreateToggle then return sec:CreateToggle({ Name = title, Default = false, Callback = cb }) end
			end
			local function addSlider(sec, title, minV, maxV, def, cb)
				if sec.Slider then return sec:Slider({ Title = title, Min = minV, Max = maxV, Default = def, Callback = cb }) end
				if sec.CreateSlider then return sec:CreateSlider({ Name = title, Min = minV, Max = maxV, Default = def, Callback = cb }) end
			end
			local function addButton(sec, title, cb)
				if sec.Button then return sec:Button({ Title = title, Callback = cb }) end
				if sec.CreateButton then return sec:CreateButton({ Name = title, Callback = cb }) end
			end

			local Main = win.Tab and win:Tab({ Title = "Main" }) or win:CreateTab("Main", "home")
			local Move = win.Tab and win:Tab({ Title = "Move" }) or win:CreateTab("Move", "player")
			local Farm = win.Tab and win:Tab({ Title = "Farm" }) or win:CreateTab("Farm", "esp")
			local Warp = win.Tab and win:Tab({ Title = "Warp" }) or win:CreateTab("Warp", "aim")
			local Combat = win.Tab and win:Tab({ Title = "Combat" }) or win:CreateTab("Combat", "perf")

			local s1 = addSection(Main, "Survival")
			addToggle(s1, "อมตะ (ติดหลังรีเซ็ต)", function(v) if v then startGod() else stopGod(); notify("อมตะ", "ปิด") end end)
			addButton(s1, "เติมไฟ", function() runUrl("https://raw.githubusercontent.com/livezalaeveryday/99-Night-Forest/refs/heads/main/getfire", "เติมไฟเรียบร้อย") end)
			addButton(s1, "เติมอาหาร", function() runUrl("https://raw.githubusercontent.com/livezalaeveryday/99-Night-Forest/refs/heads/main/food", "เติมอาหารเรียบร้อย") end)
			addButton(s1, "เติมยา", function() runUrl("https://raw.githubusercontent.com/livezalaeveryday/99-Night-Forest/refs/heads/main/getbandage", "เติมยา") end)
			addButton(s1, "เติมเครื่องบด", function() runUrl("https://raw.githubusercontent.com/livezalaeveryday/99-Night-Forest/refs/heads/main/getiron", "เครื่องบด") end)
			addButton(s1, "ปิดหมอกถาวร", disableFog)

			local s2 = addSection(Move, "Movement")
			addToggle(s2, "บิน (WASD Space/Shift)", function(v) if v then startFlying() else stopFlying() end end)
			addSlider(s2, "ความเร็วบิน", 20, 200, 60, function(v) flySpeed = v end)
			addToggle(s2, "Speed", function(v) speedEnabled = v end)
			addSlider(s2, "WalkSpeed", 16, 120, 28, function(v) speedVal = v end)
			addToggle(s2, "Noclip", function(v) noclipEnabled = v end)
			addToggle(s2, "Infinite Jump", function(v) infJumpEnabled = v end)

			local s3 = addSection(Farm, "ตัดไม้")
			addToggle(s3, "ออโต้ตีต้นไม้", function(v) treeFarm = v end)
			addSlider(s3, "ระยะ (studs)", 5, 60, 20, function(v) treeRange = v end)
			addSlider(s3, "หน่วง x0.1s", 1, 20, 3, function(v) treeSpeed = v / 10 end)
			addToggle(s3, "หลอด HP ต้นไม้", function(v) if v then EnableTreeHP() else DisableTreeHP() end end)

			local s4 = addSection(Warp, "วาร์ป")
			addButton(s4, "หนีกลับบ้าน", function() warpTo(Warps[1].CF) end)
			task.delay(1.5, function()
				for i, w in ipairs(Warps) do
					if i > 1 then
						pcall(function() addButton(s4, w.Name, function() warpTo(w.CF) end) end)
					end
				end
			end)

			local s5 = addSection(Combat, "Kill Aura")
			addToggle(s5, "Kill Aura", function(v) killAura = v end)
			addSlider(s5, "ระยะ", 10, 300, 150, function(v) killRange = v end)
			addSlider(s5, "ดีเลย์ ms", 0, 50, 5, function(v) killDelay = v / 100 end)

			setWindowVisible = function(v)
				windowVisible = v
				if win.SetOpen then pcall(function() win:SetOpen(v) end) end
				if win.Toggle then pcall(function() if win.Open ~= v then win:Toggle() end end) end
			end
		end
	end

	-- Fallback FireUI Window สไตล์ Liquid Silver Glass (ใช้งานได้ทันทีแม้ไม่มี FireUI ภายนอก)
	if not setWindowVisible then
		local function getParent()
			local ok, h = pcall(function() return gethui and gethui() end)
			if ok and h then return h end
			local cg = game:GetService("CoreGui")
			if pcall(function() local t = Instance.new("ScreenGui"); t.Parent = cg; t:Destroy() end) then return cg end
			return player:WaitForChild("PlayerGui")
		end
		local parent = getParent()
		local old = parent:FindFirstChild("AUREX99_FireUI")
		if old then old:Destroy() end

		local gui = Instance.new("ScreenGui")
		gui.Name = "AUREX99_FireUI"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.Parent = parent

		local root = Instance.new("Frame")
		root.Size = UDim2.fromOffset(640, 410)
		root.Position = UDim2.new(0.5, -320, 0.5, -205)
		root.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
		root.BorderSizePixel = 0
		root.ClipsDescendants = true
		root.Parent = gui
		Instance.new("UICorner", root).CornerRadius = UDim.new(0, 22)

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(216, 216, 216)
		stroke.Thickness = 1.2
		stroke.Transparency = 0.55
		stroke.Parent = root

		local header = Instance.new("Frame")
		header.Size = UDim2.new(1, 0, 0, 50)
		header.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
		header.BorderSizePixel = 0
		header.Parent = root

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -120, 1, 0)
		title.Position = UDim2.fromOffset(18, 0)
		title.BackgroundTransparency = 1
		title.Text = "AUREX Hub 99คืน  ·  FireUI"
		title.TextColor3 = Color3.fromRGB(255, 255, 255)
		title.Font = Enum.Font.GothamBold
		title.TextSize = 15
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Parent = header

		local tabBar = Instance.new("Frame")
		tabBar.Size = UDim2.fromOffset(130, 344)
		tabBar.Position = UDim2.fromOffset(12, 58)
		tabBar.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
		tabBar.BorderSizePixel = 0
		tabBar.Parent = root
		Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 14)
		local tabLayout = Instance.new("UIListLayout", tabBar)
		tabLayout.Padding = UDim.new(0, 6)
		local tabPad = Instance.new("UIPadding", tabBar)
		tabPad.PaddingTop = UDim.new(0, 8); tabPad.PaddingLeft = UDim.new(0, 8); tabPad.PaddingRight = UDim.new(0, 8)

		local content = Instance.new("Frame")
		content.Size = UDim2.new(1, -162, 1, -70)
		content.Position = UDim2.fromOffset(152, 58)
		content.BackgroundTransparency = 1
		content.Parent = root

		local pages, buttons = {}, {}
		local function makePage(name)
			local sc = Instance.new("ScrollingFrame")
			sc.Size = UDim2.fromScale(1, 1)
			sc.BackgroundTransparency = 1
			sc.BorderSizePixel = 0
			sc.ScrollBarThickness = 3
			sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
			sc.CanvasSize = UDim2.new()
			sc.Visible = false
			sc.Parent = content
			local lay = Instance.new("UIListLayout", sc)
			lay.Padding = UDim.new(0, 8)
			pages[name] = sc

			local tb = Instance.new("TextButton")
			tb.Size = UDim2.new(1, 0, 0, 34)
			tb.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
			tb.Text = name
			tb.TextColor3 = Color3.fromRGB(220, 220, 230)
			tb.Font = Enum.Font.GothamBold
			tb.TextSize = 12
			tb.Parent = tabBar
			Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 10)
			buttons[name] = tb

			tb.MouseButton1Click:Connect(function()
				for k, p in pairs(pages) do p.Visible = (k == name) end
				for k, b in pairs(buttons) do
					b.BackgroundColor3 = (k == name) and Color3.fromRGB(216, 216, 216) or Color3.fromRGB(36, 36, 44)
					b.TextColor3 = (k == name) and Color3.fromRGB(12, 12, 15) or Color3.fromRGB(220, 220, 230)
				end
			end)
			return sc
		end

		local function addBtn(p, name, cb)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, 0, 0, 36)
			b.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
			b.Text = name
			b.TextColor3 = Color3.fromRGB(255, 255, 255)
			b.Font = Enum.Font.GothamBold
			b.TextSize = 12.5
			b.Parent = p
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
			b.MouseButton1Click:Connect(cb)
		end

		local function addTog(p, name, cb)
			local on = false
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, 0, 0, 36)
			b.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
			b.Text = name .. " : OFF"
			b.TextColor3 = Color3.fromRGB(215, 215, 225)
			b.Font = Enum.Font.GothamMedium
			b.TextSize = 12.5
			b.Parent = p
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
			b.MouseButton1Click:Connect(function()
				on = not on
				b.Text = name .. (on and " : ON" or " : OFF")
				b.BackgroundColor3 = on and Color3.fromRGB(216, 216, 216) or Color3.fromRGB(28, 28, 35)
				b.TextColor3 = on and Color3.fromRGB(12, 12, 15) or Color3.fromRGB(215, 215, 225)
				cb(on)
			end)
		end

		local pMain = makePage("Main")
		local pMove = makePage("Move")
		local pFarm = makePage("Farm")
		local pWarp = makePage("Warp")
		local pCombat = makePage("Combat")
		pages["Main"].Visible = true
		buttons["Main"].BackgroundColor3 = Color3.fromRGB(216, 216, 216)
		buttons["Main"].TextColor3 = Color3.fromRGB(12, 12, 15)

		addTog(pMain, "อมตะ (ติดหลังรีเซ็ต)", function(v) if v then startGod() else stopGod() end end)
		addBtn(pMain, "เติมไฟ", function() runUrl("https://raw.githubusercontent.com/livezalaeveryday/99-Night-Forest/refs/heads/main/getfire", "เติมไฟเรียบร้อย") end)
		addBtn(pMain, "เติมอาหาร", function() runUrl("https://raw.githubusercontent.com/livezalaeveryday/99-Night-Forest/refs/heads/main/food", "เติมอาหารเรียบร้อย") end)
		addBtn(pMain, "เติมยา", function() runUrl("https://raw.githubusercontent.com/livezalaeveryday/99-Night-Forest/refs/heads/main/getbandage", "เติมยา") end)
		addBtn(pMain, "เติมเครื่องบด", function() runUrl("https://raw.githubusercontent.com/livezalaeveryday/99-Night-Forest/refs/heads/main/getiron", "เครื่องบด") end)
		addBtn(pMain, "ปิดหมอกถาวร", disableFog)

		addTog(pMove, "บิน (WASD Space/Shift)", function(v) if v then startFlying() else stopFlying() end end)
		addTog(pMove, "Speed (28)", function(v) speedEnabled = v end)
		addTog(pMove, "Noclip", function(v) noclipEnabled = v end)
		addTog(pMove, "Infinite Jump", function(v) infJumpEnabled = v end)

		addTog(pFarm, "ออโต้ตีต้นไม้", function(v) treeFarm = v end)
		addTog(pFarm, "หลอด HP ต้นไม้", function(v) if v then EnableTreeHP() else DisableTreeHP() end end)

		addBtn(pWarp, "หนีกลับบ้าน", function() warpTo(Warps[1].CF) end)
		task.delay(1.5, function()
			for i, w in ipairs(Warps) do
				if i > 1 then addBtn(pWarp, w.Name, function() warpTo(w.CF) end) end
			end
		end)

		addTog(pCombat, "Kill Aura", function(v) killAura = v end)

		-- ลากหน้าต่างที่แถบด้านบน
		local dragging, dragStart, startPos = false, nil, nil
		header.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging, dragStart, startPos = true, inp.Position, root.Position
			end
		end)
		track(UIS.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local d = inp.Position - dragStart
				root.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
			end
		end))
		track(UIS.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end))

		setWindowVisible = function(v)
			windowVisible = v
			root.Visible = v
		end
	end

	local pill = createTogglePill("AUREX Hub 99คืน", function(state)
		setWindowVisible(state)
	end, windowVisible)

	track(UIS.InputBegan:Connect(function(inp, gp)
		if gp then return end
		if inp.KeyCode == Enum.KeyCode.RightShift then
			local nextState = not pill.GetState()
			pill.SetState(nextState)
			setWindowVisible(nextState)
		end
	end))
end

buildFireUIWindow()
notify("AUREX Hub 99คืน", "พร้อมใช้งาน (FireUI + ปุ่มเปิดปิดลากได้)")
