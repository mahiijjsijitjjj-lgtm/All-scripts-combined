--[[
	AUREX Hub MM2 · AUREX UI Library (Liquid Silver Glass)
	Auto-Shoot · Head Lock · Fly · Noclip · Warp-Spin · Coins · Box ESP · Alerts · Detection
]]

--═════════════════════════════════════════════════════════════
--  ส่วนที่ 1 : AUREX UI LIBRARY
--═════════════════════════════════════════════════════════════
local AUREX = (function()
	local Players = game:GetService("Players")
	local UIS = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local player = Players.LocalPlayer

	local C = {
		black = Color3.fromHex("#050505"),
		dark = Color3.fromHex("#191919"),
		silverD = Color3.fromHex("#808080"),
		silver = Color3.fromHex("#D8D8D8"),
		white = Color3.fromHex("#FFFFFF"),
	}
	local TI = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local TI_FAST = TweenInfo.new(0.2, Enum.EasingStyle.Quad)

	local function new(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		if parent then o.Parent = parent end
		return o
	end
	local function corner(inst, r) return new("UICorner", {CornerRadius = UDim.new(0, r)}, inst) end
	local function stroke(inst, color, tr, th)
		return new("UIStroke", {
			Color = color, Transparency = tr or 0.7, Thickness = th or 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}, inst)
	end
	local function chrome(inst, rot)
		return new("UIGradient", {
			Rotation = rot or 160,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, C.white), ColorSequenceKeypoint.new(0.3, C.silver),
				ColorSequenceKeypoint.new(0.6, C.silverD), ColorSequenceKeypoint.new(0.82, C.silver),
				ColorSequenceKeypoint.new(1, C.white),
			}),
		}, inst)
	end
	local function glass(inst, rot)
		inst.BackgroundColor3 = C.white
		inst.BackgroundTransparency = 0.12
		new("UIGradient", {
			Rotation = rot or 135,
			Color = ColorSequence.new(Color3.fromHex("#2a2a2a"), C.black),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 0.05)}),
		}, inst)
		stroke(inst, C.silver, 0.72, 1)
	end
	local function shine(parent, r)
		local f = new("Frame", {BackgroundColor3 = C.white, BorderSizePixel = 0, Size = UDim2.fromScale(1, 0.5), ZIndex = 1, Active = false}, parent)
		corner(f, r)
		new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 1)})}, f)
	end
	local function line(parent, pos, size, rot, color)
		return new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = size, Rotation = rot or 0,
			BackgroundColor3 = color, BorderSizePixel = 0
		}, parent)
	end
	local function isPointer(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end

	local ICONS = {}
	function ICONS.home(ic)
		line(ic, UDim2.fromOffset(5.5, 6.5), UDim2.fromOffset(11, 2), -38, C.white)
		line(ic, UDim2.fromOffset(14.5, 6.5), UDim2.fromOffset(11, 2), 38, C.white)
		local body = new("Frame", {Position = UDim2.fromOffset(3, 9), Size = UDim2.fromOffset(14, 10), BackgroundTransparency = 1, ZIndex = 4}, ic)
		stroke(body, C.white, 0, 2)
		new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(4, 6),
			BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 4
		}, body)
	end
	function ICONS.player(ic)
		local head = new("Frame", {Position = UDim2.fromOffset(6, 1), Size = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, ZIndex = 4}, ic)
		corner(head, 4) stroke(head, C.white, 0, 2)
		local body = new("Frame", {Position = UDim2.fromOffset(3, 11), Size = UDim2.fromOffset(14, 8), BackgroundTransparency = 1, ZIndex = 4}, ic)
		corner(body, 5) stroke(body, C.white, 0, 2)
	end
	function ICONS.aim(ic)
		local ring = new("Frame", {Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, ZIndex = 4}, ic)
		corner(ring, 8) stroke(ring, C.white, 0, 2)
		line(ic, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(2, 20), 0, C.white).ZIndex = 4
		line(ic, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(20, 2), 0, C.white).ZIndex = 4
	end
	function ICONS.esp(ic)
		local sq = new("Frame", {Position = UDim2.fromOffset(2, 1), Size = UDim2.fromOffset(16, 14), BackgroundTransparency = 1, ZIndex = 4}, ic)
		corner(sq, 3) stroke(sq, C.white, 0, 2)
		new("Frame", {Position = UDim2.fromOffset(2, 17), Size = UDim2.fromOffset(16, 2), BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 4}, ic)
	end
	function ICONS.perf(ic)
		for i, h in ipairs({6, 11, 17}) do
			new("Frame", {
				Position = UDim2.fromOffset(2 + (i - 1) * 6, 19 - h), Size = UDim2.fromOffset(4, h),
				BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 4
			}, ic)
		end
	end
	function ICONS.settings(ic)
		local ring = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1, ZIndex = 4
		}, ic)
		corner(ring, 7) stroke(ring, C.white, 0, 2)
		local hole = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(5, 5),
			BackgroundColor3 = C.white, ZIndex = 4
		}, ic)
		corner(hole, 3)
		for _, r in ipairs({0, 45, 90, 135}) do
			line(ic, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(20, 2), r, C.white).ZIndex = 3
		end
	end

	local PALETTE = {"#FFFFFF", "#D8D8D8", "#FF3B3B", "#FF9F1C", "#FFE14D", "#4DFF88", "#33D6FF", "#4D7CFF", "#B04DFF", "#FF4DB8"}

	local Lib = {Colors = C}

	function Lib:CreateWindow(cfg)
		cfg = cfg or {}
		local PH, W = cfg.Height or 430, cfg.Width or 660
		local Window = {Tabs = {}, Open = true, NotifyEnabled = true}
		local conns = {}
		local function bind(signal, fn)
			local c = signal:Connect(fn)
			table.insert(conns, c)
			return c
		end

		local pgui = player:WaitForChild("PlayerGui")
		local old = pgui:FindFirstChild(cfg.GuiName or "AUREXHub")
		if old then old:Destroy() end
		local gui = new("ScreenGui", {
			Name = cfg.GuiName or "AUREXHub", ResetOnSpawn = false, IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		}, pgui)
		Window.Gui = gui

		local backdrop = new("Frame", {
			Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.black,
			BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 0, Visible = false
		}, gui)
		new("UIGradient", {
			Rotation = 35, Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, C.black), ColorSequenceKeypoint.new(0.45, C.dark),
				ColorSequenceKeypoint.new(0.75, C.silverD), ColorSequenceKeypoint.new(1, C.black)
			})
		}, backdrop)
		Window.Backdrop = backdrop

		local hub = new("Frame", {
			Name = "Hub", Position = cfg.Position or UDim2.new(0, 90, 0, 40), Size = UDim2.fromOffset(W, 60),
			BackgroundTransparency = 1
		}, gui)

		local bar = new("Frame", {Name = "Bar", Size = UDim2.new(1, 0, 0, 60), ClipsDescendants = true}, hub)
		corner(bar, 22) glass(bar) shine(bar, 22)
		local hasLogo = cfg.Logo ~= nil and cfg.Logo ~= ""
		local title = new("TextLabel", {
			Text = cfg.Name or "AUREX Hub", Font = Enum.Font.GothamMedium, TextSize = 19, TextColor3 = C.white,
			BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(hasLogo and 66 or 24, 0),
			Size = UDim2.new(1, hasLogo and -130 or -90, 1, 0), ZIndex = 3
		}, bar)
		chrome(title, 0)
		local brandLogo
		if hasLogo then
			brandLogo = new("ImageLabel", {
				Name = "BrandLogo", Image = cfg.Logo, BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 11),
				Size = UDim2.fromOffset(38, 38), ScaleType = Enum.ScaleType.Fit, ZIndex = 3
			}, bar)
		end
		local tg = new("TextButton", {
			Name = "Toggle", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -9, 0.5, 0), Size = UDim2.fromOffset(42, 42), BackgroundColor3 = C.white, ZIndex = 4
		}, bar)
		corner(tg, 14) chrome(tg, 160) stroke(tg, C.white, 0.5, 1)
		local ico = new("Frame", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(24, 24), ZIndex = 5
		}, tg)
		local ink = Color3.fromHex("#0a0a0a")
		local function seg(x, y, w, h)
			new("Frame", {
				Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = ink,
				BorderSizePixel = 0, ZIndex = 5
			}, ico)
		end
		seg(3, 3, 8, 2) seg(3, 3, 2, 18) seg(3, 19, 8, 2) seg(7, 7, 4, 2) seg(7, 7, 2, 10) seg(7, 15, 4, 2)
		seg(13, 3, 8, 2) seg(19, 3, 2, 18) seg(13, 19, 8, 2) seg(13, 7, 4, 2) seg(15, 7, 2, 10) seg(13, 15, 4, 2)

		local panel = new("Frame", {
			Name = "Panel", Position = UDim2.fromOffset(0, 74), Size = UDim2.new(1, 0, 0, PH), ClipsDescendants = true
		}, hub)
		corner(panel, 28) glass(panel, 150) shine(panel, 28)
		local side = new("Frame", {Size = UDim2.new(0.38, 0, 1, 0), BackgroundTransparency = 1}, panel)
		new("Frame", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 1, 1, 0),
			BackgroundColor3 = C.silver, BackgroundTransparency = 0.82, BorderSizePixel = 0
		}, side)
		new("UIPadding", {PaddingTop = UDim.new(0, 22), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingBottom = UDim.new(0, 16)}, side)
		new("TextLabel", {
			Text = "MENU", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.silverD, BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 16), ZIndex = 3
		}, side)
		local status = new("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 44),
			BackgroundColor3 = C.black, BackgroundTransparency = 0.4, ZIndex = 3
		}, side)
		corner(status, 16) stroke(status, C.silver, 0.85, 1)
		local dot = new("Frame", {Position = UDim2.new(0, 14, 0.5, -4), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C.white, ZIndex = 4}, status)
		corner(dot, 4)
		new("TextLabel", {
			Text = cfg.Status or "ระบบพร้อมใช้งาน", Font = Enum.Font.Gotham, TextSize = 12.5, TextColor3 = C.silverD,
			BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(32, 0),
			Size = UDim2.new(1, -36, 1, 0), ZIndex = 4
		}, status)
		TweenService:Create(dot, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {BackgroundTransparency = 0.7}):Play()

		Window.Hub, Window.Bar, Window.Panel, Window.Side, Window.StatusChip = hub, bar, panel, side, status

		local current
		local topCount = 0
		function Window:SelectTab(tab)
			current = tab
			for _, t in ipairs(Window.Tabs) do
				local on = (t == tab)
				t.Page.Visible = on
				TweenService:Create(t.Stroke, TI_FAST, {Transparency = on and 0.6 or 1}):Play()
				TweenService:Create(t.Button, TI_FAST, {BackgroundTransparency = on and 0.88 or 1}):Play()
			end
		end

		function Window:CreateTab(name, icon, opts)
			opts = opts or {}
			local Tab = {}
			local pos, anchor
			if opts.Bottom then
				pos, anchor = UDim2.new(0, 0, 1, -50), Vector2.new(0, 1)
			else
				pos, anchor = UDim2.fromOffset(0, 24 + topCount * 48), Vector2.new(0, 0)
				topCount += 1
			end
			local b = new("TextButton", {
				Name = name .. "Tab", Text = "", AutoButtonColor = false, AnchorPoint = anchor, Position = pos,
				Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.white, BackgroundTransparency = 1, ZIndex = 3
			}, side)
			corner(b, 15)
			local st = stroke(b, C.silver, 1, 1)
			local ic = new("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 11), Size = UDim2.fromOffset(20, 20), ZIndex = 4}, b)
			local drawer = type(icon) == "function" and icon or ICONS[icon] or ICONS.home
			drawer(ic)
			new("TextLabel", {
				Text = name, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = C.white, BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -46, 1, 0), ZIndex = 4
			}, b)
			b.MouseEnter:Connect(function() if current ~= Tab then TweenService:Create(b, TI_FAST, {BackgroundTransparency = 0.92}):Play() end end)
			b.MouseLeave:Connect(function() if current ~= Tab then TweenService:Create(b, TI_FAST, {BackgroundTransparency = 1}):Play() end end)

			local pg = new("ScrollingFrame", {
				Name = name, Position = UDim2.fromScale(0.38, 0), Size = UDim2.fromScale(0.62, 1),
				BackgroundTransparency = 1, Visible = false, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.silverD,
				CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y
			}, panel)
			new("UIPadding", {PaddingTop = UDim.new(0, 20), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18), PaddingBottom = UDim.new(0, 20)}, pg)
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, pg)
			local n = 0
			local function ord() n += 1 return n end
			local t = new("TextLabel", {
				Text = name, Font = Enum.Font.GothamMedium, TextSize = 22, TextColor3 = C.white, BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = ord(), ZIndex = 3
			}, pg)
			chrome(t, 0)

			Tab.Page, Tab.Button, Tab.Stroke = pg, b, st
			table.insert(Window.Tabs, Tab)
			b.Activated:Connect(function() Window:SelectTab(Tab) end)
			function Tab:Select() Window:SelectTab(Tab) end

			local function rowFrame(h, bgT)
				local row = new("Frame", {
					Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.white, BackgroundTransparency = bgT or 0.93,
					LayoutOrder = ord(), ZIndex = 3
				}, pg)
				corner(row, 15) stroke(row, C.silver, 0.85, 1)
				return row
			end
			local function rowLabel(row, text)
				return new("TextLabel", {
					Text = text, Font = Enum.Font.Gotham, TextSize = 13.5, TextColor3 = C.silver, BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -80, 1, 0), ZIndex = 4
				}, row)
			end

			function Tab:CreateSection(text)
				return new("TextLabel", {
					Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.silverD, BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 14), LayoutOrder = ord(), ZIndex = 3
				}, pg)
			end
			function Tab:CreateLabel(text, o)
				o = o or {}
				local size = o.Size or 13.5
				local l = new("TextLabel", {
					Text = text, Font = o.Chrome and Enum.Font.GothamMedium or Enum.Font.Gotham, TextSize = size,
					TextColor3 = o.Color or C.silver, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = o.YAlign or Enum.TextYAlignment.Center, TextWrapped = true,
					Size = UDim2.new(1, 0, 0, o.Height or (size + 12)), LayoutOrder = ord(), ZIndex = 3
				}, pg)
				if o.Chrome then chrome(l, 0) end
				return {Instance = l, Set = function(_, v) l.Text = v end}
			end
			function Tab:CreateButton(o)
				local btn = new("TextButton", {
					Text = o.Name or "Button", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromHex("#0a0a0a"),
					AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.white, LayoutOrder = ord(), ZIndex = 3
				}, pg)
				corner(btn, 14) chrome(btn, 165) stroke(btn, C.white, 0.5, 1)
				btn.Activated:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
				return {Instance = btn, SetText = function(_, v) btn.Text = v end}
			end
			function Tab:CreateToggle(o)
				local row = rowFrame(44)
				rowLabel(row, o.Name or "Toggle")
				local track = new("TextButton", {
					Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
					Size = UDim2.fromOffset(46, 26), BackgroundColor3 = C.silverD, ZIndex = 4
				}, row)
				corner(track, 13) stroke(track, C.silver, 0.6, 1)
				local knob = new("Frame", {AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = C.white, ZIndex = 5}, track)
				corner(knob, 10)
				local on = o.Default == true
				local function paint(animate)
					local gp, gc = UDim2.new(0, on and 23 or 3, 0.5, 0), on and C.silver or C.dark
					if animate then
						TweenService:Create(knob, TI_FAST, {Position = gp}):Play()
						TweenService:Create(track, TI_FAST, {BackgroundColor3 = gc}):Play()
					else knob.Position, track.BackgroundColor3 = gp, gc end
				end
				paint(false)
				track.Activated:Connect(function()
					on = not on paint(true)
					if o.Callback then task.spawn(o.Callback, on) end
				end)
				local obj = {}
				function obj:Set(v, silent) on = v and true or false paint(true) if not silent and o.Callback then task.spawn(o.Callback, on) end end
				function obj:Get() return on end
				return obj
			end
			function Tab:CreateSlider(o)
				local min, max, dec = o.Min or 0, o.Max or 100, o.Decimals
				local row = rowFrame(56)
				new("TextLabel", {
					Text = o.Name or "Slider", Font = Enum.Font.Gotham, TextSize = 13.5, TextColor3 = C.silver, BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -90, 0, 16), ZIndex = 4
				}, row)
				local val = new("TextLabel", {
					Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = C.white, BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 8),
					Size = UDim2.fromOffset(70, 16), ZIndex = 4
				}, row)
				local track = new("Frame", {
					Position = UDim2.new(0, 14, 0, 36), Size = UDim2.new(1, -28, 0, 6), BackgroundColor3 = C.black,
					BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 4
				}, row)
				corner(track, 3)
				local fill = new("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 5}, track)
				corner(fill, 3) chrome(fill, 0)
				local knob = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = C.white, ZIndex = 6}, track)
				corner(knob, 8) stroke(knob, C.silverD, 0.3, 1)
				local hit = new("TextButton", {Text = "", BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 26), Size = UDim2.new(1, -28, 0, 26), ZIndex = 7}, row)
				local value = o.Default or min
				local function render(v)
					local a = math.clamp((v - min) / math.max(max - min, 1e-6), 0, 1)
					fill.Size = UDim2.fromScale(a, 1)
					knob.Position = UDim2.fromScale(a, 0.5)
					val.Text = dec and string.format("%." .. dec .. "f", v) or tostring(math.floor(v + 0.5))
				end
				local function setX(x)
					local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
					local v = min + (max - min) * a
					if not dec then v = math.floor(v + 0.5) end
					value = v render(v)
					if o.Callback then o.Callback(v) end
				end
				local drag = false
				hit.InputBegan:Connect(function(i) if isPointer(i) then drag = true setX(i.Position.X) end end)
				bind(UIS.InputChanged, function(i)
					if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then setX(i.Position.X) end
				end)
				bind(UIS.InputEnded, function(i) if isPointer(i) then drag = false end end)
				render(value)
				local obj = {}
				function obj:Set(v) value = math.clamp(v, min, max) render(value) if o.Callback then o.Callback(value) end end
				function obj:Get() return value end
				return obj
			end
			function Tab:CreateDropdown(o)
				local opts2 = o.Options or {}
				local ITEM_H, GAP = 38, 6
				local openH = #opts2 * ITEM_H + math.max(#opts2 - 1, 0) * GAP
				if o.Name then Tab:CreateSection(o.Name) end
				local wrap = new("Frame", {Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, LayoutOrder = ord(), ZIndex = 3}, pg)
				local btn = new("TextButton", {
					Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.black,
					BackgroundTransparency = 0.3, ZIndex = 4
				}, wrap)
				corner(btn, 15)
				local bs = stroke(btn, C.silver, 0.8, 1)
				local txt = new("TextLabel", {
					Text = o.Default or opts2[1] or "", Font = Enum.Font.Gotham, TextSize = 13.5, TextColor3 = C.white,
					BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(14, 0),
					Size = UDim2.new(1, -44, 1, 0), ZIndex = 5
				}, btn)
				local arrow = new("TextLabel", {
					Text = "v", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.silver, BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(16, 16), ZIndex = 5
				}, btn)
				local list = new("Frame", {
					Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
					ClipsDescendants = true, ZIndex = 6
				}, wrap)
				new("UIListLayout", {Padding = UDim.new(0, GAP)}, list)
				local items, isOpen, selected = {}, false, o.Default or opts2[1]
				local function setDD(v)
					isOpen = v
					TweenService:Create(list, TI, {Size = UDim2.new(1, 0, 0, v and openH or 0)}):Play()
					TweenService:Create(wrap, TI, {Size = UDim2.new(1, 0, 0, v and (52 + openH) or 44)}):Play()
					TweenService:Create(arrow, TI_FAST, {Rotation = v and 180 or 0}):Play()
					TweenService:Create(bs, TI_FAST, {Transparency = v and 0.3 or 0.8}):Play()
					for i, it in ipairs(items) do
						it.BackgroundTransparency = 1
						if v then task.delay((i - 1) * 0.05, function()
							if isOpen then TweenService:Create(it, TI, {BackgroundTransparency = 0.88}):Play() end
						end) end
					end
				end
				local function rebuild(newOpts)
					opts2 = newOpts or {}
					openH = #opts2 * ITEM_H + math.max(#opts2 - 1, 0) * GAP
					for _, c in ipairs(list:GetChildren()) do
						if c:IsA("TextButton") then c:Destroy() end
					end
					table.clear(items)
					for i, name2 in ipairs(opts2) do
						local it = new("TextButton", {
							Text = name2, Font = Enum.Font.Gotham, TextSize = 13.5, TextColor3 = C.silver, AutoButtonColor = false,
							TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, ITEM_H), BackgroundColor3 = C.white,
							BackgroundTransparency = 1, LayoutOrder = i, ZIndex = 7
						}, list)
						corner(it, 13) stroke(it, C.silver, 0.82, 1)
						new("UIPadding", {PaddingLeft = UDim.new(0, 14)}, it)
						it.Activated:Connect(function()
							selected = name2 txt.Text = name2 setDD(false)
							if o.Callback then task.spawn(o.Callback, name2) end
						end)
						items[i] = it
					end
					selected = opts2[1] or ""
					txt.Text = selected
					if isOpen then setDD(false) end
				end
				rebuild(opts2)
				btn.Activated:Connect(function() setDD(not isOpen) end)
				local obj = {}
				function obj:Set(v) selected = v txt.Text = v if o.Callback then task.spawn(o.Callback, v) end end
				function obj:Get() return selected end
				function obj:SetValues(v) rebuild(v) end
				return obj
			end

			if not current then Window:SelectTab(Tab) end
			return Tab
		end

		local toastHolder = new("Frame", {
			Name = "Toasts", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 20),
			Size = UDim2.new(0, 280, 1, -40), BackgroundTransparency = 1
		}, gui)
		new("UIListLayout", {Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder}, toastHolder)
		function Window:Notify(o)
			if not Window.NotifyEnabled then return end
			local t = new("CanvasGroup", {Size = UDim2.new(1, 0, 0, 64), GroupTransparency = 1, ZIndex = 20}, toastHolder)
			corner(t, 18) glass(t, 150) shine(t, 18)
			local ttl = new("TextLabel", {
				Text = tostring(o.Title or "AUREX"), Font = Enum.Font.GothamMedium, TextSize = 13.5, TextColor3 = C.white, BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(16, 9), Size = UDim2.new(1, -32, 0, 18), ZIndex = 21
			}, t)
			chrome(ttl, 0)
			new("TextLabel", {
				Text = tostring(o.Content or ""), Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.silver, BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
				Position = UDim2.fromOffset(16, 29), Size = UDim2.new(1, -32, 0, 30), ZIndex = 21
			}, t)
			TweenService:Create(t, TI, {GroupTransparency = 0}):Play()
			task.delay(o.Duration or 3, function()
				if not t.Parent then return end
				local tw = TweenService:Create(t, TI, {GroupTransparency = 1})
				tw:Play()
				tw.Completed:Connect(function() t:Destroy() end)
			end)
		end

		-- ปุ่มลอยเปิด-ปิดแบบลากได้ พร้อมชื่อฮับและสถานะ ON/OFF
		local pillHolder = new("Frame", {
			Name = "FloatingToggleHolder", Position = cfg.PillPosition or UDim2.fromOffset(18, 120),
			Size = UDim2.fromOffset(162, 42), BackgroundTransparency = 1, ZIndex = 30
		}, gui)
		local pill = new("TextButton", {
			Name = "FloatingToggle", Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = C.white, ZIndex = 31
		}, pillHolder)
		corner(pill, 16) glass(pill, 150) shine(pill, 16)
		local pillDot = new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(9, 9),
			BackgroundColor3 = Color3.fromRGB(80, 255, 160), ZIndex = 32
		}, pill)
		corner(pillDot, 5)
		local pillLabel = new("TextLabel", {
			Text = (cfg.Name or "AUREX Hub") .. " · ON", Font = Enum.Font.GothamBold, TextSize = 12.5,
			TextColor3 = C.white, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -36, 1, 0), ZIndex = 32
		}, pill)
		Window.Pill = pillHolder

		local function syncPill()
			pillLabel.Text = (cfg.Name or "AUREX Hub") .. (Window.Open and " · ON" or " · OFF")
			pillDot.BackgroundColor3 = Window.Open and Color3.fromRGB(80, 255, 160) or Color3.fromRGB(255, 95, 110)
		end

		function Window:SetOpen(v)
			Window.Open = v
			hub.Visible = v
			syncPill()
		end
		function Window:Toggle() Window:SetOpen(not Window.Open) end
		function Window:SetBackdrop(v) backdrop.Visible = v end
		function Window:Destroy()
			for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
			gui:Destroy()
		end

		-- ลากได้ทั้งแถบบนและปุ่มลอย
		local dragging, moved, startMouse, startPos, dragTarget, toggleOnRelease
		local function beginDrag(inp, targetFrame, shouldToggle)
			if not isPointer(inp) then return end
			dragging, moved = true, false
			startMouse = Vector2.new(inp.Position.X, inp.Position.Y)
			startPos = targetFrame.Position
			dragTarget = targetFrame
			toggleOnRelease = shouldToggle
		end
		bar.InputBegan:Connect(function(i) beginDrag(i, hub, false) end)
		tg.InputBegan:Connect(function(i) beginDrag(i, hub, true) end)
		pill.InputBegan:Connect(function(i) beginDrag(i, pillHolder, true) end)
		bind(UIS.InputChanged, function(inp)
			if not dragging or not dragTarget then return end
			if inp.UserInputType ~= Enum.UserInputType.MouseMovement and inp.UserInputType ~= Enum.UserInputType.Touch then return end
			local d = Vector2.new(inp.Position.X, inp.Position.Y) - startMouse
			if not moved and d.Magnitude < 5 then return end
			moved = true
			local cam = workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
			dragTarget.Position = UDim2.fromOffset(
				math.clamp(startPos.X.Offset + d.X, 0, math.max(vp.X - 70, 0)),
				math.clamp(startPos.Y.Offset + d.Y, 0, math.max(vp.Y - 40, 0))
			)
		end)
		bind(UIS.InputEnded, function(inp)
			if not dragging or not isPointer(inp) then return end
			dragging = false
			if not moved and toggleOnRelease then Window:Toggle() end
			dragTarget = nil
		end)

		syncPill()
		return Window
	end

	return Lib
end)()

--═════════════════════════════════════════════════════════════
--  ส่วนที่ 2 : AUREX Hub MM2 (บน AUREX UI Library)
--═════════════════════════════════════════════════════════════
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local Window = AUREX:CreateWindow({
	Name = "AUREX Hub MM2",
	Logo = "rbxassetid://73694037535675",
	Status = "MM2 Ready",
})

local function notify(title, text, dur)
	Window:Notify({Title = tostring(title), Content = tostring(text), Duration = dur or 3})
end

-- State
local MAX_RANGE = 120
local FIRE_COOLDOWN = 0.25
local Smoothness = 0.25
local FLY_SPEED = 60

local autoShootEnabled = false
local headLockEnabled = false
local flyEnabled = false
local noclipEnabled = false
local coinFarm = false
local alertsEnabled = true
local detectKnifeEnabled = true
local detectGunEnabled = true
local detectShowName = true
local detectShowDist = true
local lastShotTime = 0
local selectedPlayerName = nil
local spinning = false

local char, humanoid, root
local bodyVelocity, bodyGyro, flyConnection

local function bindChar(c)
	char = c
	humanoid = c and c:FindFirstChildOfClass("Humanoid")
	root = c and c:FindFirstChild("HumanoidRootPart")
end
bindChar(player.Character)

-- Role helpers
local function hasToolMatching(plr, keywords)
	if not plr then return false end
	local function scan(container)
		if not container then return false end
		for _, item in ipairs(container:GetChildren()) do
			if item:IsA("Tool") then
				local n = string.lower(item.Name)
				for _, kw in ipairs(keywords) do
					if string.find(n, kw, 1, true) then return true end
				end
			end
		end
		return false
	end
	return scan(plr.Character) or scan(plr:FindFirstChildOfClass("Backpack"))
end

local function hasKnife(plr) return hasToolMatching(plr, {"knife", "blade", "dagger"}) end
local function hasGun(plr) return hasToolMatching(plr, {"gun", "revolver", "pistol", "sheriff"}) end

local function getMurderer()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and hasKnife(plr) then return plr end
	end
	return nil
end

local function getSheriff()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and hasGun(plr) then return plr end
	end
	return nil
end

local function findArmedThreat()
	local myRoot = root or (player.Character and player.Character:FindFirstChild("HumanoidRootPart"))
	if not myRoot then return nil end
	local closestRoot, closestDist = nil, MAX_RANGE
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and hasKnife(plr) then
			local c = plr.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			local r = c and (c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart"))
			if hum and hum.Health > 0 and r then
				local d = (r.Position - myRoot.Position).Magnitude
				if d < closestDist then closestDist, closestRoot = d, r end
			end
		end
	end
	return closestRoot
end

local function tryShootAt(targetPart)
	local now = os.clock()
	if now - lastShotTime < FIRE_COOLDOWN then return end
	local c = player.Character
	local tool = c and c:FindFirstChildOfClass("Tool")
	if not tool then return end
	local origin = camera.CFrame.Position
	local dir = targetPart.Position - origin
	if dir.Magnitude < 0.1 then return end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {c}
	local result = Workspace:Raycast(origin, dir.Unit * MAX_RANGE, params)
	if result and result.Instance and result.Instance:IsDescendantOf(targetPart.Parent) then
		lastShotTime = now
		camera.CFrame = CFrame.lookAt(origin, targetPart.Position)
		pcall(function() tool:Activate() end)
	end
end

-- Fly
local function stopFly()
	flyEnabled = false
	if flyConnection then flyConnection:Disconnect() flyConnection = nil end
	if bodyVelocity then pcall(function() bodyVelocity:Destroy() end) bodyVelocity = nil end
	if bodyGyro then pcall(function() bodyGyro:Destroy() end) bodyGyro = nil end
	if humanoid and humanoid.Parent then pcall(function() humanoid.PlatformStand = false end) end
end

local function startFly(charArg)
	stopFly()
	local c = charArg or player.Character
	if not c then return end
	humanoid = c:FindFirstChildOfClass("Humanoid") or c:WaitForChild("Humanoid", 3)
	root = c:FindFirstChild("HumanoidRootPart") or c:WaitForChild("HumanoidRootPart", 3)
	char = c
	if not (humanoid and root) then return end

	flyEnabled = true
	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.Parent = root

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bodyGyro.P, bodyGyro.D = 10000, 500
	bodyGyro.Parent = root

	humanoid.PlatformStand = true
	flyConnection = RunService.RenderStepped:Connect(function()
		if not flyEnabled or spinning then return end
		if not root or not root.Parent or not humanoid or humanoid.Health <= 0 then stopFly() return end
		camera = Workspace.CurrentCamera
		local move = humanoid.MoveDirection
		local camCF = camera.CFrame
		if move.Magnitude < 0.1 then
			bodyVelocity.Velocity = Vector3.zero
		else
			local lm = camCF:VectorToObjectSpace(move)
			local dir = (camCF.RightVector * lm.X) + (camCF.LookVector * -lm.Z)
			bodyVelocity.Velocity = dir.Magnitude > 0 and dir.Unit * FLY_SPEED or Vector3.zero
		end
		bodyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + camCF.LookVector)
	end)
end

-- Warp Spin
local FLING_CONFIG = {
	SpinDuration = 0.45, AngularSpeed = 420, LaunchSpeed = 360,
	UpwardBoost = 140, ReturnDelay = 0.14, OrbitRadius = 0.35, RestoreVelocity = true,
}
local activeSpinToken = 0

local function getPlayerList()
	local names = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then table.insert(names, plr.Name) end
	end
	table.sort(names)
	return names
end

local function clearSpinForces(rootPart)
	for _, name in ipairs({"AurexSpinBV", "AurexAttachPos", "AurexLaunchVel"}) do
		local obj = rootPart:FindFirstChild(name)
		if obj then obj:Destroy() end
	end
end

local function flingOutTarget(targetPlayer)
	if not targetPlayer or targetPlayer == player then return end
	activeSpinToken += 1
	local token = activeSpinToken
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
	local targetRoot = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not (myChar and myRoot and myHum and targetRoot) then notify("Fling", "ไม่พร้อม") return end

	local savedCFrame, savedSit = myRoot.CFrame, myHum.Sit
	myHum.Sit = false
	local savedCanCollide = {}
	for _, part in ipairs(myChar:GetDescendants()) do
		if part:IsA("BasePart") then savedCanCollide[part] = part.CanCollide part.CanCollide = false end
	end

	clearSpinForces(myRoot)
	spinning = true
	notify("Fling", "ดีด " .. targetPlayer.Name)

	local attachPos = Instance.new("BodyPosition")
	attachPos.Name = "AurexAttachPos"
	attachPos.MaxForce = Vector3.new(1e8, 1e8, 1e8)
	attachPos.P, attachPos.D = 2e5, 5e2
	attachPos.Position = targetRoot.Position
	attachPos.Parent = myRoot

	local spinBV = Instance.new("BodyAngularVelocity")
	spinBV.Name = "AurexSpinBV"
	spinBV.MaxTorque = Vector3.new(1e10, 1e10, 1e10)
	spinBV.AngularVelocity = Vector3.new(0, FLING_CONFIG.AngularSpeed, 0)
	spinBV.Parent = myRoot

	local angle, elapsed, lastOutDir = 0, 0, Vector3.new(1, 0, 0)
	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		if token ~= activeSpinToken then conn:Disconnect() return end
		local tRoot = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
		local mRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not (tRoot and mRoot) then conn:Disconnect() return end
		elapsed += dt
		angle += FLING_CONFIG.AngularSpeed * dt
		local radial = Vector3.new(math.cos(angle), 0, math.sin(angle))
		lastOutDir = radial
		attachPos.Position = tRoot.Position + radial * FLING_CONFIG.OrbitRadius
		mRoot.AssemblyAngularVelocity = Vector3.new(0, FLING_CONFIG.AngularSpeed, 0)
		mRoot.AssemblyLinearVelocity = tRoot.AssemblyLinearVelocity + radial * 120
		if elapsed >= FLING_CONFIG.SpinDuration then conn:Disconnect() end
	end)

	task.wait(FLING_CONFIG.SpinDuration)
	if conn then conn:Disconnect() end
	if token ~= activeSpinToken then return end
	if attachPos.Parent then attachPos:Destroy() end

	local launchDir = (lastOutDir * FLING_CONFIG.LaunchSpeed) + Vector3.new(0, FLING_CONFIG.UpwardBoost, 0)
	local launchVel = Instance.new("BodyVelocity")
	launchVel.Name = "AurexLaunchVel"
	launchVel.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	launchVel.Velocity = launchDir
	launchVel.Parent = myRoot
	myRoot.AssemblyLinearVelocity = launchDir

	task.wait(FLING_CONFIG.ReturnDelay)
	if token ~= activeSpinToken then return end
	clearSpinForces(myRoot)
	if FLING_CONFIG.RestoreVelocity then
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
	end
	myRoot.CFrame = savedCFrame
	myHum.Sit = savedSit
	for part, wasColliding in pairs(savedCanCollide) do
		if part.Parent then part.CanCollide = wasColliding end
	end
	spinning = false
	notify("Fling", "กลับจุดเดิมแล้ว")
end

-- Coins
local function collectCoins()
	if not root then return end
	for _, inst in ipairs(Workspace:GetDescendants()) do
		if not coinFarm then break end
		local n = string.lower(inst.Name)
		if inst:IsA("BasePart") and (n:find("coin") or n:find("candy")) then
			pcall(function()
				if firetouchinterest then
					firetouchinterest(root, inst, 0)
					firetouchinterest(root, inst, 1)
				end
			end)
		end
	end
end

-- Drawing Box ESP
local EspConfig = {
	Enabled = false,
	ShowNames = true,
	ShowDistance = true,
	MaxDistance = 1500,
	Colors = {
		Gun = Color3.fromRGB(0, 170, 255),
		Knife = Color3.fromRGB(255, 50, 50),
		Normal = Color3.fromRGB(40, 235, 110),
	}
}
local Drawings = {}
local function removeESP(plr)
	local entry = Drawings[plr]
	if entry then
		pcall(function() entry.Box:Remove() end)
		pcall(function() entry.Label:Remove() end)
		Drawings[plr] = nil
	end
end
local function addESP(plr)
	if plr == player or not Drawing then return end
	if Drawings[plr] then return end
	local box = Drawing.new("Quad")
	box.Visible, box.Thickness, box.Filled, box.Transparency = false, 1.8, false, 1
	local label = Drawing.new("Text")
	label.Visible, label.Center, label.Outline, label.Size = false, true, true, 14
	Drawings[plr] = {Box = box, Label = label}
end
for _, p in ipairs(Players:GetPlayers()) do addESP(p) end
Players.PlayerAdded:Connect(addESP)
Players.PlayerRemoving:Connect(removeESP)

-- Tabs
local CombatTab = Window:CreateTab("Combat", "aim")
local MoveTab = Window:CreateTab("Move", "player")
local EspTab = Window:CreateTab("ESP", "esp")
local PlayerTab = Window:CreateTab("Players", "home")
local FarmTab = Window:CreateTab("Farm", "perf")
local SetTab = Window:CreateTab("ตั้งค่า", "settings", {Bottom = true})

-- Combat
CombatTab:CreateSection("AUTO SHOOT")
CombatTab:CreateToggle({Name = "Auto Shoot (คนถือมีด)", Callback = function(v) autoShootEnabled = v notify("Auto Shoot", v and "ON" or "OFF") end})
CombatTab:CreateSlider({Name = "ระยะยิง", Min = 20, Max = 250, Default = MAX_RANGE, Callback = function(v) MAX_RANGE = v end})
CombatTab:CreateSlider({Name = "คูลดาวน์ (ms)", Min = 50, Max = 1000, Default = 250, Callback = function(v) FIRE_COOLDOWN = v / 1000 end})

CombatTab:CreateSection("HEAD LOCK")
CombatTab:CreateToggle({Name = "Head Lock Murderer", Callback = function(v) headLockEnabled = v notify("Head Lock", v and "ON" or "OFF") end})
CombatTab:CreateSlider({Name = "ความนุ่มนวล x0.01", Min = 5, Max = 50, Default = 25, Callback = function(v) Smoothness = v / 100 end})
CombatTab:CreateButton({Name = "ตรวจ Murderer", Callback = function()
	local m = getMurderer()
	notify("Murderer", m and m.Name or "ไม่พบ")
end})

-- Move
MoveTab:CreateSection("บิน / นอคลิป")
MoveTab:CreateToggle({Name = "บิน (Fly)", Callback = function(v)
	if v then startFly(player.Character) notify("บิน", "ON") else stopFly() notify("บิน", "OFF") end
end})
MoveTab:CreateSlider({Name = "ความเร็วบิน", Min = 20, Max = 200, Default = FLY_SPEED, Callback = function(v) FLY_SPEED = v end})
MoveTab:CreateToggle({Name = "บินทะลุกำแพง (Noclip)", Callback = function(v) noclipEnabled = v notify("Noclip", v and "ON" or "OFF") end})

-- ESP + Detection Readout
EspTab:CreateSection("BOX ESP")
EspTab:CreateToggle({Name = "เปิด Box ESP", Callback = function(v) EspConfig.Enabled = v end})
EspTab:CreateToggle({Name = "แสดงชื่อ + Role", Default = true, Callback = function(v) EspConfig.ShowNames = v end})
EspTab:CreateToggle({Name = "แสดงระยะทาง", Default = true, Callback = function(v) EspConfig.ShowDistance = v end})

EspTab:CreateSection("WEAPON DETECTION")
EspTab:CreateToggle({Name = "ตรวจจับมีด (Knife)", Default = true, Callback = function(v) detectKnifeEnabled = v end})
EspTab:CreateToggle({Name = "ตรวจจับปืน (Gun)", Default = true, Callback = function(v) detectGunEnabled = v end})
EspTab:CreateToggle({Name = "แสดงชื่อในรายการ", Default = true, Callback = function(v) detectShowName = v end})
EspTab:CreateToggle({Name = "แสดงระยะในรายการ", Default = true, Callback = function(v) detectShowDist = v end})
local detectLabel = EspTab:CreateLabel("DETECTED : 0\nกำลังสแกน...", {Size = 12, Height = 96, YAlign = Enum.TextYAlignment.Top})

-- Players
PlayerTab:CreateSection("วาร์ป + หมุน")
local playerNames = getPlayerList()
if #playerNames == 0 then playerNames = {"(ไม่มีผู้เล่นอื่น)"} end
selectedPlayerName = playerNames[1]
local playerDrop = PlayerTab:CreateDropdown({Name = "เลือกผู้เล่น", Options = playerNames, Default = selectedPlayerName, Callback = function(v)
	selectedPlayerName = tostring(v)
end})
PlayerTab:CreateButton({Name = "รีเฟรชรายชื่อผู้เล่น", Callback = function()
	local names = getPlayerList()
	if #names == 0 then names = {"(ไม่มีผู้เล่นอื่น)"} end
	playerDrop:SetValues(names)
	selectedPlayerName = names[1]
	notify("Players", "พบ " .. (#names == 1 and names[1] == "(ไม่มีผู้เล่นอื่น)" and 0 or #names) .. " คน")
end})
PlayerTab:CreateButton({Name = "ดีดออกแมพ แล้วกลับจุดเดิม", Callback = function()
	local target = Players:FindFirstChild(selectedPlayerName or "")
	if not target then notify("Fling", "ไม่พบผู้เล่น") return end
	flingOutTarget(target)
end})

-- Farm
FarmTab:CreateSection("เหรียญ")
FarmTab:CreateToggle({Name = "Auto เก็บเหรียญ", Callback = function(v) coinFarm = v notify("Coins", v and "ON" or "OFF") end})
FarmTab:CreateButton({Name = "เก็บเหรียญรอบนี้ทันที", Callback = function() collectCoins() notify("Coins", "เก็บรอบเดียว") end})

-- Settings
SetTab:CreateToggle({Name = "แจ้งเตือนฆ่า / ยิง / ระยะใกล้", Default = true, Callback = function(v) alertsEnabled = v end})
SetTab:CreateToggle({Name = "พื้นหลังเต็มจอ", Callback = function(v) Window:SetBackdrop(v) end})
SetTab:CreateToggle({Name = "การแจ้งเตือนระบบ", Default = true, Callback = function(v) Window.NotifyEnabled = v end})

-- Loops
RunService.Stepped:Connect(function()
	if noclipEnabled and char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then part.CanCollide = false end
		end
	end
end)

RunService.RenderStepped:Connect(function()
	camera = Workspace.CurrentCamera
	if autoShootEnabled then
		local threat = findArmedThreat()
		if threat then tryShootAt(threat) end
	end
	if headLockEnabled then
		local m = getMurderer()
		local head = m and m.Character and m.Character:FindFirstChild("Head")
		if head then
			camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, head.Position), Smoothness)
		end
	end

	-- Drawing ESP
	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	for plr, entry in pairs(Drawings) do
		if not EspConfig.Enabled then
			entry.Box.Visible, entry.Label.Visible = false, false
		else
			local c = plr.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			local r = c and c:FindFirstChild("HumanoidRootPart")
			if c and hum and hum.Health > 0 and r then
				local dist = myRoot and (r.Position - myRoot.Position).Magnitude or 0
				if dist <= EspConfig.MaxDistance then
					local size = Vector3.new(4, 5.5, 2) * 0.5
					local corners = {
						Vector3.new(-size.X, size.Y, -size.Z), Vector3.new(size.X, size.Y, -size.Z),
						Vector3.new(size.X, -size.Y, -size.Z), Vector3.new(-size.X, -size.Y, -size.Z),
						Vector3.new(-size.X, size.Y, size.Z), Vector3.new(size.X, size.Y, size.Z),
						Vector3.new(size.X, -size.Y, size.Z), Vector3.new(-size.X, -size.Y, size.Z),
					}
					local minX, minY, maxX, maxY, onAny = math.huge, math.huge, -math.huge, -math.huge, false
					for _, off in ipairs(corners) do
						local sp, onScr = camera:WorldToViewportPoint((r.CFrame * CFrame.new(off)).Position)
						if sp.Z > 0 then
							if onScr then onAny = true end
							minX, minY = math.min(minX, sp.X), math.min(minY, sp.Y)
							maxX, maxY = math.max(maxX, sp.X), math.max(maxY, sp.Y)
						end
					end
					if onAny then
						local role, col = "Innocent", EspConfig.Colors.Normal
						if hasKnife(plr) then role, col = "Murderer", EspConfig.Colors.Knife
						elseif hasGun(plr) then role, col = "Sheriff", EspConfig.Colors.Gun end
						entry.Box.PointA = Vector2.new(minX, minY)
						entry.Box.PointB = Vector2.new(maxX, minY)
						entry.Box.PointC = Vector2.new(maxX, maxY)
						entry.Box.PointD = Vector2.new(minX, maxY)
						entry.Box.Color, entry.Box.Visible = col, true
						local parts = {}
						if EspConfig.ShowNames then table.insert(parts, string.format("%s [%s]", plr.DisplayName, role)) end
						if EspConfig.ShowDistance then table.insert(parts, string.format("%dm", math.floor(dist))) end
						entry.Label.Text = table.concat(parts, " | ")
						entry.Label.Position = Vector2.new((minX + maxX) * 0.5, minY - 18)
						entry.Label.Color, entry.Label.Visible = col, #parts > 0
					else
						entry.Box.Visible, entry.Label.Visible = false, false
					end
				else
					entry.Box.Visible, entry.Label.Visible = false, false
				end
			else
				entry.Box.Visible, entry.Label.Visible = false, false
			end
		end
	end
end)

-- Detection & Alerts Loops
task.spawn(function()
	local lastHp = {}
	local mAlert, sAlert = 0, 0
	while Window.Gui.Parent do
		task.wait(0.35)
		local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local out, count = {}, 0

		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local isKnife, isGun = hasKnife(p), hasGun(p)
				local c = p.Character
				local hum = c and c:FindFirstChildOfClass("Humanoid")
				local r = c and c:FindFirstChild("HumanoidRootPart")
				if hum then
					local hp = hum.Health
					if lastHp[p] ~= nil and lastHp[p] > 0 and hp <= 0 and alertsEnabled then
						local m, s = getMurderer(), getSheriff()
						if s and s ~= p then
							notify("เป้าถูกยิง", string.format("%s ถูกยิงโดย %s", p.Name, s.Name))
						else
							notify("ผู้เล่นถูกฆ่า", string.format("%s ถูกฆ่าโดย %s", p.Name, m and m.Name or "ไม่ทราบชื่อ"))
						end
					end
					lastHp[p] = hp
				end
				if (isKnife and detectKnifeEnabled) or (isGun and detectGunEnabled) then
					count += 1
					local dist = (r and myRoot) and math.floor((r.Position - myRoot.Position).Magnitude) or 0
					local tag = isKnife and "KNIFE" or "GUN"
					local lineTxt = (detectShowName and p.Name or "Player") .. " | " .. tag .. (detectShowDist and (" | " .. dist .. "m") or "")
					table.insert(out, lineTxt)
				end
			end
		end
		detectLabel:Set("DETECTED : " .. count .. "\n" .. (#out > 0 and table.concat(out, "\n") or "No weapon detected"))

		if alertsEnabled and myRoot then
			local m = getMurderer()
			local mRoot = m and m.Character and m.Character:FindFirstChild("HumanoidRootPart")
			if mRoot then
				local d = math.floor((myRoot.Position - mRoot.Position).Magnitude)
				if d <= 25 and os.clock() - mAlert > 4 then
					mAlert = os.clock()
					notify("คำเตือน", string.format("ฆาตกรอยู่ใกล้ตัวคุณ! ระยะ %d เมตร", d))
				end
			end
			local s = getSheriff()
			local sRoot = s and s.Character and s.Character:FindFirstChild("HumanoidRootPart")
			if sRoot then
				local d = math.floor((myRoot.Position - sRoot.Position).Magnitude)
				if d <= 25 and os.clock() - sAlert > 4 then
					sAlert = os.clock()
					notify("นายอำเภอ", string.format("นายอำเภออยู่ใกล้ตัวคุณ! ระยะ %d เมตร", d))
				end
			end
		end
	end
end)

task.spawn(function()
	while Window.Gui.Parent do
		task.wait(0.35)
		if coinFarm then pcall(collectCoins) end
	end
end)

player.CharacterAdded:Connect(function(c)
	task.wait(0.3)
	bindChar(c)
	if flyEnabled then task.wait(0.15) startFly(c) end
end)

Window.Gui.Destroying:Connect(function()
	stopFly()
	for plr in pairs(Drawings) do removeESP(plr) end
end)

notify("AUREX Hub MM2", "โหลดบน AUREX UI Library สำเร็จ")
