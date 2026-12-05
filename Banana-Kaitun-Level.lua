local UI = (function()
--[[
	MISTYC HUB UI  -  biblioteca de interface escrita do zero
	API: CreateMain / CreatePage / CreateSection / CreateToggle / CreateButton /
	     CreateDropdown / CreateLabel / CreateSlider / CreateBox / CreateBind / CreateNoti
]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local Lib = { Options = {}, Version = "1.0", Name = "Mistyc Hub" }

------------------------------------------------------------------ tema
local T = {
	Bg = Color3.fromRGB(12, 10, 21),
	Side = Color3.fromRGB(17, 14, 29),
	Panel = Color3.fromRGB(23, 19, 39),
	Elem = Color3.fromRGB(32, 27, 53),
	Hover = Color3.fromRGB(43, 36, 70),
	Accent = Color3.fromRGB(158, 122, 255),
	Accent2 = Color3.fromRGB(100, 212, 255),
	Text = Color3.fromRGB(238, 235, 250),
	Dim = Color3.fromRGB(152, 146, 180),
	Stroke = Color3.fromRGB(56, 48, 92),
	Off = Color3.fromRGB(58, 52, 86),
}
local FONT, FONT_B = Enum.Font.GothamMedium, Enum.Font.GothamBold

------------------------------------------------------------------ utilitarios
local function New(class, props, kids)
	local o = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else o[k] = v end
	end
	for _, c in ipairs(kids or {}) do c.Parent = o end
	if parent then o.Parent = parent end
	return o
end
local function Corner(o, r) return New("UICorner", { CornerRadius = UDim.new(0, r or 6), Parent = o }) end
local function Stroke(o, c, t)
	return New("UIStroke", { Color = c or T.Stroke, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o })
end
local function Pad(o, l, t, r, b)
	return New("UIPadding", {
		PaddingLeft = UDim.new(0, l or 0), PaddingTop = UDim.new(0, t or l or 0),
		PaddingRight = UDim.new(0, r or l or 0), PaddingBottom = UDim.new(0, b or t or l or 0), Parent = o,
	})
end
local function ListLayout(o, pad)
	return New("UIListLayout", { Padding = UDim.new(0, pad or 0), SortOrder = Enum.SortOrder.LayoutOrder, Parent = o })
end
local function Tween(o, props, t)
	pcall(function() TweenService:Create(o, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad), props):Play() end)
end
local function TextL(props)
	local d = { BackgroundTransparency = 1, Font = FONT, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0 }
	for k, v in pairs(props) do d[k] = v end
	return New("TextLabel", d)
end
local function Btn(props)
	local d = { BackgroundTransparency = 1, Font = FONT, TextSize = 13, TextColor3 = T.Text, AutoButtonColor = false, BorderSizePixel = 0, Text = "" }
	for k, v in pairs(props) do d[k] = v end
	return New("TextButton", d)
end
local function Mount(gui)
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
	local ok = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not ok or not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
end
local function Fire(cb, ...)
	if type(cb) ~= "function" then return end
	local a = table.pack(...)
	task.spawn(function() pcall(cb, table.unpack(a, 1, a.n)) end)
end
-- aceita chamada com ponto (obj.Func(x)) e com dois pontos (obj:Func(x))
local function M(obj, fn)
	return function(first, ...)
		if first == obj then return fn(...) end
		return fn(first, ...)
	end
end
local function SortedKeys(t)
	local k = {}
	for key in pairs(t) do table.insert(k, tostring(key)) end
	table.sort(k, function(a, b) return a:lower() < b:lower() end)
	return k
end
local function IsMap(t)
	for k in pairs(t) do if type(k) ~= "number" then return true end end
	return false
end
local function Dragify(handle, target)
	local dragging, start, origin
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, start, origin = true, i.Position, target.Position
			i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start
			target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
		end
	end)
end

------------------------------------------------------------------ notificacoes
local notiGui, notiHolder
function Lib.CreateNoti(cfg, dur)
	pcall(function()
		if type(cfg) ~= "table" then cfg = { Title = "Mistyc Hub", Desc = tostring(cfg) } end
		if not (notiGui and notiGui.Parent) then
			notiGui = New("ScreenGui", { Name = "MistycHubNoti", ResetOnSpawn = false, DisplayOrder = 1000, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
			Mount(notiGui)
			notiHolder = New("Frame", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), Size = UDim2.fromOffset(270, 0),
				AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = notiGui,
			})
			New("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder, Parent = notiHolder })
		end
		local d = tonumber(dur or cfg.ShowTime or cfg.Duration) or 4
		local card = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Panel, BorderSizePixel = 0, Parent = notiHolder })
		Corner(card, 8); Stroke(card, T.Accent, 1); Pad(card, 10, 8, 10, 12); ListLayout(card, 2)
		TextL({ Size = UDim2.new(1, 0, 0, 16), Text = tostring(cfg.Title or "Mistyc Hub"), Font = FONT_B, TextColor3 = T.Accent, RichText = true, LayoutOrder = 1, Parent = card })
		TextL({
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(cfg.Desc or cfg.Content or ""),
			TextWrapped = true, RichText = true, TextColor3 = T.Text, TextSize = 12, LayoutOrder = 2, Parent = card,
		})
		local bar = New("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = T.Accent2, BorderSizePixel = 0, LayoutOrder = 3, Parent = card })
		Tween(bar, { Size = UDim2.new(0, 0, 0, 2) }, d)
		task.delay(d, function() if card.Parent then card:Destroy() end end)
	end)
end
Lib.CreateNotification = Lib.CreateNoti

------------------------------------------------------------------ toggles salvos
local pendingToggles, restored = {}, false
function Lib.RestoreSavedToggles()
	restored = true
	for _, p in ipairs(pendingToggles) do
		if p.get() and not p.fired() then p.fire() end
	end
	pendingToggles = {}
end

------------------------------------------------------------------ janela principal
function Lib.CreateMain(cfg)
	cfg = cfg or {}
	local mobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local W = math.min(mobile and 500 or 690, vp.X - 20)
	local H = math.min(mobile and 300 or 440, vp.Y - 20)
	local sideW = mobile and 112 or 150
	local columns = (mobile or W < 560) and 1 or 2

	local gui = New("ScreenGui", { Name = "MistycHubUI", ResetOnSpawn = false, DisplayOrder = 100, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	Mount(gui)

	local root = New("Frame", {
		Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(W, H), BackgroundColor3 = T.Bg, BorderSizePixel = 0, Parent = gui,
	})
	Corner(root, 10); Stroke(root, T.Stroke, 1)

	-- barra superior
	local top = New("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = T.Side, BorderSizePixel = 0, Parent = root })
	Corner(top, 10)
	New("Frame", { Position = UDim2.new(0, 0, 1, -10), Size = UDim2.new(1, 0, 0, 10), BackgroundColor3 = T.Side, BorderSizePixel = 0, Parent = top })
	local titleLbl = TextL({
		Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -90, 1, 0), RichText = true, TextSize = 14,
		Text = string.format('<b>%s</b>  <font color="rgb(152,146,180)" size="11">%s</font>', tostring(cfg.Title or "Mistyc Hub"), tostring(cfg.Desc or "")),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = top,
	})
	New("UIGradient", { Color = ColorSequence.new(T.Text, T.Accent2), Parent = titleLbl })
	local line = New("Frame", { Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = top })
	New("UIGradient", { Color = ColorSequence.new(T.Accent, T.Accent2), Parent = line })
	Dragify(top, root)

	local minBtn = Btn({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(28, 24), Text = "–", Font = FONT_B, TextSize = 16, BackgroundTransparency = 0, BackgroundColor3 = T.Elem, Parent = top })
	Corner(minBtn, 6)

	-- botao flutuante (reabrir)
	local floatGui = New("ScreenGui", { Name = "MistycHubToggle", ResetOnSpawn = false, DisplayOrder = 101, IgnoreGuiInset = true })
	Mount(floatGui)
	local fab = Btn({ Position = UDim2.fromOffset(12, 130), Size = UDim2.fromOffset(42, 42), Text = "M", Font = FONT_B, TextSize = 20, BackgroundTransparency = 0, BackgroundColor3 = T.Panel, TextColor3 = T.Accent, Parent = floatGui })
	Corner(fab, 21); Stroke(fab, T.Accent, 1.5)
	Dragify(fab, fab)
	local function setOpen(v) root.Visible = v end
	local fabDownAt
	fab.MouseButton1Down:Connect(function() fabDownAt = fab.Position end)
	fab.MouseButton1Click:Connect(function()
		if fabDownAt and (fab.Position.X.Offset ~= fabDownAt.X.Offset or fab.Position.Y.Offset ~= fabDownAt.Y.Offset) then return end
		setOpen(not root.Visible)
	end)
	minBtn.MouseButton1Click:Connect(function() setOpen(false) end)
	UIS.InputBegan:Connect(function(i, gp)
		if not gp and i.KeyCode == Enum.KeyCode.RightShift then setOpen(not root.Visible) end
	end)

	-- barra lateral
	local side = New("Frame", { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(0, sideW, 1, -40), BackgroundColor3 = T.Side, BorderSizePixel = 0, Parent = root })
	Corner(side, 10)
	New("Frame", { Size = UDim2.new(1, 0, 0, 12), BackgroundColor3 = T.Side, BorderSizePixel = 0, Parent = side })
	New("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 12, 1, 0), BackgroundColor3 = T.Side, BorderSizePixel = 0, Parent = side })
	local search = New("TextBox", {
		Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 26), BackgroundColor3 = T.Elem, BorderSizePixel = 0,
		PlaceholderText = "Search tab...", PlaceholderColor3 = T.Dim, Text = "", TextColor3 = T.Text, Font = FONT, TextSize = 12,
		ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Parent = side,
	})
	Corner(search, 6); Pad(search, 8, 0, 8, 0)
	local tabList = New("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 1, -46), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 2, ScrollBarImageColor3 = T.Accent, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = side,
	})
	ListLayout(tabList, 2); Pad(tabList, 6, 0, 6, 6)

	local content = New("Frame", { Position = UDim2.fromOffset(sideW, 40), Size = UDim2.new(1, -sideW, 1, -40), BackgroundTransparency = 1, Parent = root })

	-- overlay para dropdowns
	local overlay = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 50, Parent = gui })
	local openPopup
	local function closePopup()
		overlay.Visible = false
		if openPopup then openPopup:Destroy(); openPopup = nil end
	end
	overlay.MouseButton1Click:Connect(closePopup)
	root:GetPropertyChangedSignal("Visible"):Connect(function() if not root.Visible then closePopup() end end)

	local Main = { Gui = gui, Root = root, Library = Lib }
	local pages, current = {}, nil

	local function selectPage(p)
		closePopup()
		for _, o in ipairs(pages) do
			o.frame.Visible = (o == p)
			o.btn.BackgroundTransparency = (o == p) and 0 or 1
			o.bar.Visible = (o == p)
			o.btn.TextColor3 = (o == p) and T.Text or T.Dim
		end
		current = p
	end
	search:GetPropertyChangedSignal("Text"):Connect(function()
		local q = search.Text:lower()
		for _, p in ipairs(pages) do p.btn.Visible = (q == "" or p.name:lower():find(q, 1, true) ~= nil) end
	end)

	Main.CreateNoti = M(Main, function(c, d) return Lib.CreateNoti(c, d) end)
	Main.CreateNotification = Main.CreateNoti
	Main.Toggle = M(Main, function(v) if v == nil then v = not root.Visible end setOpen(v) end)

	--------------------------------------------------------------- pagina
	Main.CreatePage = M(Main, function(info)
		info = type(info) == "table" and info or { Page_Name = tostring(info), Page_Title = tostring(info) }
		local name = info.Page_Name or info.Page_Title or "Page"
		local P = { name = name }

		P.btn = Btn({ Size = UDim2.new(1, 0, 0, 30), Text = name, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12, TextColor3 = T.Dim, BackgroundColor3 = T.Elem, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = #pages + 1, Parent = tabList })
		Corner(P.btn, 6); Pad(P.btn, 12, 0, 6, 0)
		P.btn.BackgroundTransparency = 1
		P.bar = New("Frame", { Position = UDim2.fromOffset(-9, 7), Size = UDim2.fromOffset(3, 16), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Visible = false, Parent = P.btn })
		Corner(P.bar, 2)

		P.frame = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = content })
		TextL({ Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -28, 0, 22), Text = tostring(info.Page_Title or name), Font = FONT_B, TextSize = 15, TextColor3 = T.Accent, Parent = P.frame })
		local scroller = New("ScrollingFrame", {
			Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 1, -32), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 3, ScrollBarImageColor3 = T.Accent, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = P.frame,
		})
		local holder = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = scroller })
		Pad(holder, 8, 4, 8, 10)
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = holder })
		local cols, weights = {}, {}
		for i = 1, columns do
			local c = New("Frame", { Size = UDim2.new(1 / columns, -(8 * (columns - 1)) / columns, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i, Parent = holder })
			ListLayout(c, 8)
			cols[i], weights[i] = c, 0
		end

		table.insert(pages, P)
		P.btn.MouseButton1Click:Connect(function() selectPage(P) end)
		if not current then selectPage(P) end

		local Page = {}
		Page.Select = M(Page, function() selectPage(P) end)

		------------------------------------------------------------- secao
		Page.CreateSection = M(Page, function(secName)
			if type(secName) == "table" then secName = secName.Title or secName.Name end
			secName = tostring(secName or "Section")
			local ci = 1
			for i = 2, columns do if weights[i] < weights[ci] then ci = i end end
			weights[ci] = weights[ci] + 2

			local sec = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Panel, BorderSizePixel = 0, Parent = cols[ci] })
			Corner(sec, 8); Stroke(sec, T.Stroke, 1); ListLayout(sec, 0)
			local head = Btn({ Size = UDim2.new(1, 0, 0, 28), Text = "", LayoutOrder = 1, Parent = sec })
			TextL({ Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -30, 1, 0), Text = secName, Font = FONT_B, TextSize = 12, TextColor3 = T.Accent2, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
			local arrow = TextL({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(12, 12), Text = "v", TextSize = 11, TextColor3 = T.Dim, TextXAlignment = Enum.TextXAlignment.Center, Parent = head })
			local body = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Parent = sec })
			Pad(body, 6, 0, 6, 6); ListLayout(body, 4)
			local open = true
			head.MouseButton1Click:Connect(function()
				open = not open
				body.Visible = open
				arrow.Text = open and "v" or ">"
			end)

			local S = {}
			local function row(h)
				weights[ci] = weights[ci] + 1
				local r = New("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = T.Elem, BorderSizePixel = 0, Parent = body })
				Corner(r, 6)
				return r
			end
			local function register(title, kind, extra)
				local o = { type = kind, value = nil, Page_Name = name, Section_Name = secName, Title = title }
				for k, v in pairs(extra or {}) do o[k] = v end
				Lib.Options[title] = o
				return o
			end
			local function hover(r)
				r.MouseEnter:Connect(function() Tween(r, { BackgroundColor3 = T.Hover }, 0.1) end)
				r.MouseLeave:Connect(function() Tween(r, { BackgroundColor3 = T.Elem }, 0.1) end)
			end

			--------------------------------------------------------- label
			S.CreateLabel = M(S, function(c)
				c = type(c) == "table" and c or { Title = tostring(c) }
				local r = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Elem, BorderSizePixel = 0, Parent = body })
				weights[ci] = weights[ci] + 1
				Corner(r, 6); Pad(r, 10, 6, 10, 6)
				local lbl = TextL({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(c.Title or c.Text or ""), TextWrapped = true, RichText = true, TextSize = 12, TextColor3 = T.Text, Parent = r })
				local obj = {}
				obj.SetText = M(obj, function(t) lbl.Text = tostring(t) end)
				obj.GetText = M(obj, function() return lbl end)
				obj.SetTitle = obj.SetText
				obj.Destroy = M(obj, function() r:Destroy() end)
				obj.Instance = r
				register(tostring(c.Title or "Label"), "textlabel", { text = lbl.Text, FunctionCreate = obj })
				return obj
			end)

			--------------------------------------------------------- botao
			S.CreateButton = M(S, function(c, cb)
				c = type(c) == "table" and c or { Title = tostring(c) }
				local hasDesc = c.Desc and c.Desc ~= ""
				local r = row(hasDesc and 40 or 30)
				local b = Btn({ Size = UDim2.fromScale(1, 1), Parent = r })
				TextL({ Position = UDim2.fromOffset(10, hasDesc and 4 or 0), Size = UDim2.new(1, -40, 0, hasDesc and 16 or 30), Text = tostring(c.Title), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
				if hasDesc then TextL({ Position = UDim2.fromOffset(10, 20), Size = UDim2.new(1, -40, 0, 14), Text = c.Desc, TextSize = 11, TextColor3 = T.Dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r }) end
				TextL({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(14, 14), Text = ">", TextColor3 = T.Accent, Font = FONT_B, TextXAlignment = Enum.TextXAlignment.Center, Parent = r })
				hover(r)
				b.MouseButton1Click:Connect(function()
					Tween(r, { BackgroundColor3 = T.Accent }, 0.08)
					task.delay(0.1, function() Tween(r, { BackgroundColor3 = T.Elem }, 0.2) end)
					Fire(cb)
				end)
				local obj = { Instance = r, Fire = function() Fire(cb) end }
				register(tostring(c.Title), "button", { value = tostring(c.Title), FunctionCreate = obj })
				return obj
			end)

			--------------------------------------------------------- toggle
			S.CreateToggle = M(S, function(c, cb)
				c = type(c) == "table" and c or { Title = tostring(c) }
				local hasDesc = c.Desc and c.Desc ~= ""
				local r = row(hasDesc and 40 or 30)
				local state = c.Default == true
				local fired = false
				TextL({ Position = UDim2.fromOffset(10, hasDesc and 4 or 0), Size = UDim2.new(1, -62, 0, hasDesc and 16 or 30), Text = tostring(c.Title), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
				if hasDesc then TextL({ Position = UDim2.fromOffset(10, 20), Size = UDim2.new(1, -62, 0, 14), Text = c.Desc, TextSize = 11, TextColor3 = T.Dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r }) end
				local pill = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(34, 18), BackgroundColor3 = state and T.Accent or T.Off, BorderSizePixel = 0, Parent = r })
				Corner(pill, 9)
				local knob = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = state and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = T.Text, BorderSizePixel = 0, Parent = pill })
				Corner(knob, 7)
				local btn = Btn({ Size = UDim2.fromScale(1, 1), Parent = r })
				hover(r)
				local obj = {}
				local function paint()
					Tween(pill, { BackgroundColor3 = state and T.Accent or T.Off }, 0.12)
					Tween(knob, { Position = state and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) }, 0.12)
					local o = Lib.Options[tostring(c.Title)]
					if o and o.FunctionCreate == obj then o.value = state end
				end
				local function set(v, silent)
					v = v and true or false
					if v == state then return end
					state = v
					paint()
					if not silent then fired = true; Fire(cb, state) end
				end
				obj.SetValue = M(obj, function(v) set(v) end)
				obj.SetStage = obj.SetValue
				obj.Set = obj.SetValue
				obj.GetValue = M(obj, function() return state end)
				obj.Destroy = M(obj, function() r:Destroy() end)
				obj.Instance = r
				btn.MouseButton1Click:Connect(function() fired = true; state = not state; paint(); Fire(cb, state) end)
				register(tostring(c.Title), "toggle", { value = state, FunctionCreate = obj })
				if state then
					if restored then fired = true; Fire(cb, true)
					else table.insert(pendingToggles, { get = function() return state end, fired = function() return fired end, fire = function() fired = true; Fire(cb, true) end }) end
				end
				return obj
			end)

			--------------------------------------------------------- slider (barra reutilizavel)
			local function bar(parent, y, min, max, default, precise, onLive, onCommit)
				min, max = tonumber(min) or 0, tonumber(max) or 100
				local function snap(v)
					v = math.clamp(tonumber(v) or min, min, max)
					if precise then return math.floor(v * 100 + 0.5) / 100 end
					return math.floor(v + 0.5)
				end
				local value = snap(default or min)
				local track = New("Frame", { Position = UDim2.new(0, 10, 0, y), Size = UDim2.new(1, -20, 0, 6), BackgroundColor3 = T.Off, BorderSizePixel = 0, Parent = parent })
				Corner(track, 3)
				local fill = New("Frame", { Size = UDim2.fromScale((value - min) / math.max(max - min, 1e-9), 1), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = track })
				Corner(fill, 3)
				local knob = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = T.Text, BorderSizePixel = 0, Parent = fill })
				Corner(knob, 6)
				local hit = Btn({ Position = UDim2.new(0, 0, 0, -8), Size = UDim2.new(1, 0, 1, 16), Parent = track })
				local api = {}
				function api.set(v, silent)
					value = snap(v)
					fill.Size = UDim2.fromScale((value - min) / math.max(max - min, 1e-9), 1)
					if not silent and onLive then onLive(value) end
				end
				function api.get() return value end
				local dragging = false
				local function update(x)
					local a = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
					api.set(min + math.clamp(a, 0, 1) * (max - min))
				end
				hit.InputBegan:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
						dragging = true
						scroller.ScrollingEnabled = false
						update(i.Position.X)
						i.Changed:Connect(function()
							if i.UserInputState == Enum.UserInputState.End and dragging then
								dragging = false
								scroller.ScrollingEnabled = true
								if onCommit then onCommit(value) end
							end
						end)
					end
				end)
				UIS.InputChanged:Connect(function(i)
					if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then update(i.Position.X) end
				end)
				return api
			end

			S.CreateSlider = M(S, function(c, cb)
				c = type(c) == "table" and c or { Title = tostring(c) }
				local r = row(46)
				TextL({ Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -80, 0, 18), Text = tostring(c.Title), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
				local box = New("TextBox", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 5), Size = UDim2.fromOffset(52, 18), BackgroundColor3 = T.Bg, BorderSizePixel = 0, Text = "", TextColor3 = T.Accent2, Font = FONT, TextSize = 12, ClearTextOnFocus = false, Parent = r })
				Corner(box, 4)
				local api
				api = bar(r, 32, c.Min, c.Max, c.Default, c.Precise, function(v) box.Text = tostring(v) end, function(v) Fire(cb, v) end)
				box.Text = tostring(api.get())
				box.FocusLost:Connect(function()
					local n = tonumber(box.Text)
					if n then api.set(n); box.Text = tostring(api.get()); Fire(cb, api.get()) else box.Text = tostring(api.get()) end
				end)
				local obj = {}
				obj.SetValue = M(obj, function(v) api.set(v, true); box.Text = tostring(api.get()); Fire(cb, api.get()) end)
				obj.GetValue = M(obj, function() return api.get() end)
				obj.Instance = r
				register(tostring(c.Title), "slider", { min = c.Min, max = c.Max, step = c.Precise and 0.01 or 1, value = api.get(), FunctionCreate = obj })
				return obj
			end)

			--------------------------------------------------------- caixa de texto
			S.CreateBox = M(S, function(c, cb)
				c = type(c) == "table" and c or { Title = tostring(c) }
				local r = row(30)
				TextL({ Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.5, -14, 1, 0), Text = tostring(c.Title), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
				local tb = New("TextBox", {
					AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0.5, -4, 0, 22), BackgroundColor3 = T.Bg, BorderSizePixel = 0,
					Text = c.Default ~= nil and tostring(c.Default) or "", PlaceholderText = tostring(c.Placeholder or ""), PlaceholderColor3 = T.Dim, TextColor3 = T.Text,
					Font = FONT, TextSize = 12, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r,
				})
				Corner(tb, 5); Pad(tb, 6, 0, 6, 0)
				if c.Number then
					tb:GetPropertyChangedSignal("Text"):Connect(function()
						local f = tb.Text:gsub("[^%d%.%-]", "")
						if f ~= tb.Text then tb.Text = f end
					end)
				end
				tb.FocusLost:Connect(function() Fire(cb, tb.Text) end)
				local obj = {}
				obj.SetValue = M(obj, function(v) tb.Text = tostring(v) end)
				obj.GetValue = M(obj, function() return tb.Text end)
				obj.Instance = r
				register(tostring(c.Title), "box", { value = tb.Text, FunctionCreate = obj })
				return obj
			end)

			--------------------------------------------------------- atalho de teclado
			S.CreateBind = M(S, function(c, cb)
				c = type(c) == "table" and c or { Title = tostring(c) }
				local r = row(30)
				local key = c.Key or Enum.KeyCode.RightControl
				local listening = false
				TextL({ Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -90, 1, 0), Text = tostring(c.Title), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
				local kb = Btn({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(74, 22), BackgroundTransparency = 0, BackgroundColor3 = T.Bg, Text = key.Name, TextColor3 = T.Accent2, TextSize = 12, Parent = r })
				Corner(kb, 5)
				kb.MouseButton1Click:Connect(function() listening = true; kb.Text = "..." end)
				UIS.InputBegan:Connect(function(i, gp)
					if listening then
						if i.UserInputType == Enum.UserInputType.Keyboard then
							if i.KeyCode ~= Enum.KeyCode.Escape then key = i.KeyCode end
							kb.Text = key.Name
							listening = false
						end
					elseif not gp and i.KeyCode == key then
						Fire(cb, key)
					end
				end)
				local obj = { Instance = r }
				register(tostring(c.Title), "bind", { value = key.Name, FunctionCreate = obj })
				return obj
			end)

			--------------------------------------------------------- dropdown
			S.CreateDropdown = M(S, function(c, cb)
				c = type(c) == "table" and c or { Title = tostring(c) }
				local list = c.List or {}
				local kind = (c.Slider and "slider") or (c.Priority and "priority") or (c.Selected == true and "multi") or "single"
				local items, sel, order, value = {}, {}, {}, nil
				local sliderItems = {}

				if kind == "slider" then
					items = SortedKeys(list)
					for k, v in pairs(list) do sliderItems[tostring(k)] = v end
				elseif kind == "multi" then
					if IsMap(list) then
						items = SortedKeys(list)
						for k, v in pairs(list) do sel[tostring(k)] = (v == true) end
					else
						for _, v in ipairs(list) do table.insert(items, tostring(v)); sel[tostring(v)] = false end
					end
					if type(c.Default) == "table" then
						if IsMap(c.Default) then
							for k, v in pairs(c.Default) do if sel[tostring(k)] ~= nil then sel[tostring(k)] = (v == true) end end
						else
							for _, v in ipairs(c.Default) do if sel[tostring(v)] ~= nil then sel[tostring(v)] = true end end
						end
					end
				else
					if IsMap(list) then items = SortedKeys(list) else for _, v in ipairs(list) do table.insert(items, tostring(v)) end end
					if kind == "priority" then
						local have = {}
						for _, v in ipairs(items) do have[v] = true end
						if type(c.Default) == "table" then
							for _, v in ipairs(c.Default) do if have[tostring(v)] then table.insert(order, tostring(v)) end end
						end
					elseif c.Default ~= nil then
						value = tostring(c.Default)
					end
				end

				local r = row(30)
				TextL({ Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.5, -10, 1, 0), Text = tostring(c.Title), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
				local shown = TextL({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -26, 0, 0), Size = UDim2.new(0.5, -30, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = T.Accent2, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Text = "", Parent = r })
				TextL({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(12, 12), Text = "v", TextSize = 11, TextColor3 = T.Dim, TextXAlignment = Enum.TextXAlignment.Center, Parent = r })
				local btn = Btn({ Size = UDim2.fromScale(1, 1), Parent = r })
				hover(r)

				local obj = {}
				local function selectedNames()
					local t = {}
					for _, n in ipairs(items) do if sel[n] then table.insert(t, n) end end
					return t
				end
				local function refreshText()
					local txt
					if kind == "single" then txt = value or "None"
					elseif kind == "multi" then
						local s = selectedNames()
						txt = (#s == 0 and "None") or (#s <= 2 and table.concat(s, ", ")) or (#s .. " selected")
					elseif kind == "priority" then txt = (#order == 0 and "None") or (#order .. " picked")
					else txt = "Edit" end
					shown.Text = txt
					local o = Lib.Options[tostring(c.Title)]
					if o and o.FunctionCreate == obj then
						if kind == "single" then o.value = value elseif kind == "multi" then o.value = table.clone(sel) elseif kind == "priority" then o.value = table.clone(order) end
					end
				end

				local function popup()
					closePopup()
					local rowPos, rowSize = r.AbsolutePosition, r.AbsoluteSize
					local hasSearch = c.Search ~= false and kind ~= "slider" and #items > 6
					local itemH = (kind == "slider") and 44 or 26
					local listH = math.min(#items * (itemH + 2) + 6, 190)
					local totalH = listH + (hasSearch and 32 or 0)
					local screenH = gui.AbsoluteSize.Y
					local y = rowPos.Y + rowSize.Y + 4
					if y + totalH > screenH - 6 then y = math.max(6, rowPos.Y - totalH - 4) end
					local pop = New("Frame", { Position = UDim2.fromOffset(rowPos.X, y), Size = UDim2.fromOffset(math.max(rowSize.X, 190), totalH), BackgroundColor3 = T.Panel, BorderSizePixel = 0, ZIndex = 51, Parent = overlay })
					Corner(pop, 8); Stroke(pop, T.Accent, 1)
					openPopup = pop
					overlay.Visible = true
					local sb
					if hasSearch then
						sb = New("TextBox", { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 22), BackgroundColor3 = T.Elem, BorderSizePixel = 0, PlaceholderText = "Search...", PlaceholderColor3 = T.Dim, Text = "", TextColor3 = T.Text, Font = FONT, TextSize = 12, ClearTextOnFocus = false, ZIndex = 52, Parent = pop })
						Corner(sb, 5); Pad(sb, 6, 0, 6, 0)
					end
					local sc = New("ScrollingFrame", { Position = UDim2.fromOffset(0, hasSearch and 32 or 0), Size = UDim2.new(1, 0, 1, hasSearch and -32 or 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.Accent, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ZIndex = 52, Parent = pop })
					ListLayout(sc, 2); Pad(sc, 6, 3, 6, 3)
					local rows = {}
					for idx, n in ipairs(items) do
						local ib = Btn({ Size = UDim2.new(1, 0, 0, itemH), BackgroundTransparency = 0, BackgroundColor3 = T.Elem, ZIndex = 53, LayoutOrder = idx, Parent = sc })
						Corner(ib, 5)
						rows[n] = ib
						if kind == "slider" then
							local it = sliderItems[n]
							local tl = TextL({ Position = UDim2.fromOffset(8, 3), Size = UDim2.new(1, -60, 0, 16), Text = tostring(it.Title or n), TextSize = 12, ZIndex = 54, Parent = ib })
							local vl = TextL({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 3), Size = UDim2.fromOffset(46, 16), Text = tostring(it.Default or it.Min or 0), TextSize = 12, TextColor3 = T.Accent2, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 54, Parent = ib })
							local api = bar(ib, 30, it.Min, it.Max, it.Default, it.Precise, function(v) vl.Text = tostring(v) end, function(v)
								it.Default = v
								Fire(cb, n, it)
							end)
							for _, d in ipairs(ib:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 54 end end
							ib.AutoButtonColor = false
						else
							local mark = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = T.Off, BorderSizePixel = 0, ZIndex = 54, Parent = ib })
							Corner(mark, 4)
							local numLbl = TextL({ Size = UDim2.fromScale(1, 1), Text = "", TextSize = 10, Font = FONT_B, TextColor3 = T.Bg, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 55, Parent = mark })
							TextL({ Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -36, 1, 0), Text = n, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 54, Parent = ib })
							local function paintItem()
								local on
								if kind == "multi" then on = sel[n]
								elseif kind == "priority" then
									on = false
									for oi, v in ipairs(order) do if v == n then on = true; numLbl.Text = tostring(oi) end end
									if not on then numLbl.Text = "" end
								else on = (value == n) end
								mark.BackgroundColor3 = on and T.Accent or T.Off
							end
							paintItem()
							ib.MouseButton1Click:Connect(function()
								if kind == "multi" then
									sel[n] = not sel[n]
									paintItem(); refreshText()
									Fire(cb, n, sel[n])
								elseif kind == "priority" then
									local found
									for oi, v in ipairs(order) do if v == n then found = oi end end
									if found then table.remove(order, found) else table.insert(order, n) end
									for _, o2 in ipairs(items) do
										local rb = rows[o2]
										if rb then
											local mk = rb:FindFirstChildOfClass("Frame")
											local on2, num = false, ""
											for oi, v in ipairs(order) do if v == o2 then on2 = true; num = tostring(oi) end end
											if mk then
												mk.BackgroundColor3 = on2 and T.Accent or T.Off
												local lb = mk:FindFirstChildOfClass("TextLabel")
												if lb then lb.Text = num end
											end
										end
									end
									refreshText()
									Fire(cb, table.clone(order))
								else
									value = n
									refreshText()
									Fire(cb, n)
									closePopup()
								end
							end)
						end
					end
					if sb then
						sb:GetPropertyChangedSignal("Text"):Connect(function()
							local q = sb.Text:lower()
							for n, rb in pairs(rows) do rb.Visible = (q == "" or n:lower():find(q, 1, true) ~= nil) end
						end)
					end
				end
				btn.MouseButton1Click:Connect(popup)

				obj.SetValue = M(obj, function(v)
					if kind == "single" then
						value = v ~= nil and tostring(v) or nil
						refreshText(); Fire(cb, value)
					elseif kind == "multi" and type(v) == "table" then
						for _, n in ipairs(items) do
							local nv
							if IsMap(v) then nv = (v[n] == true) else nv = table.find(v, n) ~= nil end
							if sel[n] ~= nv then sel[n] = nv; Fire(cb, n, nv) end
						end
						refreshText()
					elseif kind == "priority" and type(v) == "table" then
						order = {}
						for _, n in ipairs(v) do table.insert(order, tostring(n)) end
						refreshText(); Fire(cb, table.clone(order))
					end
				end)
				obj.SetSubValue = M(obj, function(key, v)
					local it = sliderItems[tostring(key)]
					if it then it.Default = tonumber(v) or it.Default; Fire(cb, tostring(key), it) end
				end)
				obj.GetValue = M(obj, function() if kind == "single" then return value elseif kind == "multi" then return table.clone(sel) else return table.clone(order) end end)
				obj.SetList = M(obj, function(newList)
					items = {}
					if IsMap(newList) then items = SortedKeys(newList) else for _, v in ipairs(newList) do table.insert(items, tostring(v)) end end
					if kind == "multi" then
						local ns = {}
						for _, n in ipairs(items) do ns[n] = sel[n] or false end
						sel = ns
					end
					refreshText()
				end)
				obj.Refresh = obj.SetList
				obj.Instance = r
				local regType = (kind == "slider" and "slider_dropdown") or (kind == "priority" and "priority_dropdown") or (kind == "multi" and "multi_toggle") or "dropdown"
				register(tostring(c.Title), regType, { list = (kind == "slider") and list or items, sliders = list, FunctionCreate = obj })
				refreshText()
				return obj
			end)

			return S
		end)
		return Page
	end)

	return Main
end

return Lib

end)()

-- ============================================================================
-- MYSTIC CORE v1 - Blox Fruits (escrito do zero)
-- Auto Farm Level (Sea 1/2/3) | Sea Events | Ferramentas de captura de dados
-- Sem key, sem limite de funcoes.
-- ============================================================================
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local VIM = game:GetService("VirtualInputManager")
local lp = Players.LocalPlayer

if getgenv().MysticCoreLoaded then
	pcall(function()
		UI.CreateNoti({ Title = "Mystic Core", Desc = "Ja esta carregado. Reexecute depois de rejoin." })
	end)
	return
end
getgenv().MysticCoreLoaded = true

-- ----------------------------------------------------------------- configuracao salva
local FOLDER = "Mystic Core"
local FILE = FOLDER .. "/" .. lp.Name .. ".json"
local Settings = {
	AutoFarmLevel = false,
	Weapon = "Melee",
	BringMobs = true,
	FastAttack = true,
	TweenSpeed = 230,
	FarmHeight = 18,
	AutoSea = false,
	SeaHeight = 30,
	SeaSkills = false,
	SeaMobNames = "Terrorshark,Piranha,Shark",
	AntiAFK = true,
}
pcall(function()
	if not isfolder(FOLDER) then
		makefolder(FOLDER)
	end
	if isfile(FILE) then
		local data = HttpService:JSONDecode(readfile(FILE))
		for k, v in pairs(data) do
			Settings[k] = v
		end
	end
end)
local saveQueued = false
local function Save()
	if saveQueued then
		return
	end
	saveQueued = true
	task.delay(0.5, function()
		saveQueued = false
		pcall(function()
			writefile(FILE, HttpService:JSONEncode(Settings))
		end)
	end)
end
local function Set(key, value)
	Settings[key] = value
	Save()
end

-- ----------------------------------------------------------------- utilidades
local function notify(msg)
	pcall(function()
		UI.CreateNoti({ Title = "Mystic Core", Desc = tostring(msg) }, 4)
	end)
end
local function getHRP()
	local c = lp.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
	local c = lp.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function isAlive()
	local h = getHum()
	return h and h.Health > 0 and getHRP() ~= nil
end
local function rootOf(m)
	return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
end
local function mobAlive(m)
	if not m or not m.Parent then
		return false
	end
	local h = m:FindFirstChildOfClass("Humanoid")
	if h then
		return h.Health > 0 and rootOf(m) ~= nil
	end
	return rootOf(m) ~= nil
end
local function copy(text)
	pcall(function()
		setclipboard(text)
	end)
	print(text)
end

local Remotes = RS:WaitForChild("Remotes")
local CommF = Remotes:WaitForChild("CommF_")

-- raio de simulacao: necessario para trazer mobs
pcall(function()
	sethiddenproperty(lp, "SimulationRadius", 1e9)
	sethiddenproperty(lp, "MaxSimulationRadius", 1e9)
end)

-- anti AFK
lp.Idled:Connect(function()
	if Settings.AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

-- noclip enquanto o farm esta ativo
local State = { noclip = false, status = "parado", weapon = "-" }
RunService.Stepped:Connect(function()
	if State.noclip then
		local c = lp.Character
		if c then
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") then
					p.CanCollide = false
				end
			end
		end
	end
end)

-- ----------------------------------------------------------------- movimento
local function tweenTo(cf, abort)
	local hrp = getHRP()
	if not hrp then
		return false
	end
	local speed = math.clamp(tonumber(Settings.TweenSpeed) or 230, 1, 500)
	local dist = (hrp.Position - cf.Position).Magnitude
	if dist < 8 then
		hrp.CFrame = cf
		return true
	end
	local tw = TweenService:Create(hrp, TweenInfo.new(dist / speed, Enum.EasingStyle.Linear), { CFrame = cf })
	local done = false
	local conn = tw.Completed:Connect(function()
		done = true
	end)
	tw:Play()
	while not done do
		if (abort and abort()) or not isAlive() then
			tw:Cancel()
			conn:Disconnect()
			return false
		end
		task.wait()
	end
	conn:Disconnect()
	return true
end

-- ----------------------------------------------------------------- armas e ataque
local Net, RegisterAttack, RegisterHit
pcall(function()
	Net = require(RS.Modules.Net)
	RegisterAttack = RS.Modules.Net:WaitForChild("RE/RegisterAttack")
	RegisterHit = Net:RemoteEvent("RegisterHit", true)
end)

-- tipo da ferramenta: usa ToolTip e, se vier vazio, reconhece pelo nome
local MELEE_NAMES = {
	["Combat"] = true, ["Black Leg"] = true, ["Electro"] = true, ["Fishman Karate"] = true, ["Dragon Claw"] = true,
	["Superhuman"] = true, ["Death Step"] = true, ["Sharkman Karate"] = true, ["Electric Claw"] = true,
	["Dragon Talon"] = true, ["Godhuman"] = true, ["Sanguine Art"] = true,
}
local function toolKind(t)
	local tip = t.ToolTip
	if tip and tip ~= "" then
		return tip
	end
	if MELEE_NAMES[t.Name] then
		return "Melee"
	end
	local ok, fruit = pcall(function()
		return lp.Data.DevilFruit.Value
	end)
	if ok and fruit ~= "" and t.Name == fruit then
		return "Blox Fruit"
	end
	return nil
end
local function allTools()
	local list = {}
	for _, c in ipairs(lp.Backpack:GetChildren()) do
		if c:IsA("Tool") then
			table.insert(list, c)
		end
	end
	if lp.Character then
		for _, c in ipairs(lp.Character:GetChildren()) do
			if c:IsA("Tool") then
				table.insert(list, c)
			end
		end
	end
	return list
end
local function ensureWeapon()
	local hum, ch = getHum(), lp.Character
	if not hum or not ch then
		return nil
	end
	local equipped = ch:FindFirstChildOfClass("Tool")
	if equipped and toolKind(equipped) == Settings.Weapon then
		State.weapon = equipped.Name
		return equipped
	end
	local want
	for _, t in ipairs(allTools()) do
		if toolKind(t) == Settings.Weapon then
			want = t
			break
		end
	end
	if not want then
		-- tipo escolhido nao encontrado: usa a primeira ferramenta para o farm nao ficar parado
		want = equipped or allTools()[1]
		State.weapon = want and (want.Name .. " (tipo " .. tostring(Settings.Weapon) .. " nao encontrado)") or "nenhuma"
	else
		State.weapon = want.Name
	end
	if want and want.Parent ~= ch then
		pcall(function()
			hum:EquipTool(want)
		end)
		if want.Parent ~= ch then
			pcall(function()
				want.Parent = ch
			end)
		end
	end
	return want
end

-- partes do corpo aceitas como alvo do golpe
local HIT_PARTS = { "RightLowerArm", "RightUpperArm", "LeftLowerArm", "LeftUpperArm", "RightHand", "LeftHand", "HumanoidRootPart" }
local function hitPartOf(m)
	for _, n in ipairs(HIT_PARTS) do
		local p = m:FindFirstChild(n)
		if p and p:IsA("BasePart") then
			return p
		end
	end
	return rootOf(m)
end

local lastAttack = 0
local lastActivate = 0
local function clickScreen()
	pcall(function()
		local cam = workspace.CurrentCamera
		VirtualUser:CaptureController()
		VirtualUser:Button1Down(Vector2.new(1280, 672), cam and cam.CFrame or CFrame.new())
		VirtualUser:Button1Up(Vector2.new(1280, 672), cam and cam.CFrame or CFrame.new())
	end)
end
local function attack(mobs)
	local hrp = getHRP()
	if not hrp then
		return
	end
	local tool = ensureWeapon()
	local now = os.clock()
	-- ataque rapido por remotes (limite de ~25 por segundo para nao pesar a rede)
	if Settings.FastAttack and RegisterAttack and RegisterHit and now - lastAttack >= 0.04 then
		local hits = {}
		for _, m in ipairs(mobs) do
			local part = hitPartOf(m)
			if part and (part.Position - hrp.Position).Magnitude <= 70 then
				table.insert(hits, { m, part })
			end
		end
		if #hits > 0 then
			lastAttack = now
			pcall(function()
				RegisterAttack:FireServer(0)
				local first = table.remove(hits, 1)
				RegisterHit:FireServer(first[2], hits)
			end)
		end
	end
	-- reserva: clique normal (tool:Activate + clique virtual na tela)
	if tool and now - lastActivate >= 0.12 then
		lastActivate = now
		pcall(function()
			tool:Activate()
		end)
		clickScreen()
	end
end

local function pressKey(key)
	pcall(function()
		VIM:SendKeyEvent(true, key, false, game)
		task.wait(0.05)
		VIM:SendKeyEvent(false, key, false, game)
	end)
end

-- ----------------------------------------------------------------- missoes (lidas do proprio jogo)
local Quests = {}
local function buildQuests()
	Quests = {}
	local okQ, Q = pcall(function()
		return require(RS:WaitForChild("Quests", 10))
	end)
	if not okQ or type(Q) ~= "table" then
		return
	end
	-- spawns de mobs da ilha atual: "Nome [Lv. 123]" -> posicoes
	local byMob = {}
	pcall(function()
		for _, s in ipairs(workspace._WorldOrigin.EnemySpawns:GetChildren()) do
			local nm, lv = s.Name:match("^(.-) %[Lv%. (%d+)%]")
			if nm and not s.Name:find("%[Boss%]") then
				local p = s:IsA("BasePart") and s or s.PrimaryPart or s:FindFirstChildWhichIsA("BasePart", true)
				if p then
					local e = byMob[nm]
					if not e then
						e = { lv = tonumber(lv), pos = {} }
						byMob[nm] = e
					end
					table.insert(e.pos, p.Position)
				end
			end
		end
	end)
	for qname, levels in pairs(Q) do
		if type(levels) == "table" then
			for idx, q in pairs(levels) do
				if type(q) == "table" and type(q.Task) == "table" and type(q.LevelReq) == "number" then
					local mob, n
					for k, v in pairs(q.Task) do
						mob, n = k, v
					end
					if mob and type(n) == "number" and n >= 5 and n <= 20 and byMob[mob] then
						table.insert(Quests, {
							name = qname,
							idx = idx,
							req = q.LevelReq,
							mob = mob,
							mobLv = byMob[mob].lv,
							spawns = byMob[mob].pos,
						})
					end
				end
			end
		end
	end
	local marines = lp.Team and lp.Team.Name == "Marines"
	table.sort(Quests, function(a, b)
		if a.req ~= b.req then
			return a.req < b.req
		end
		if a.mobLv ~= b.mobLv then
			return a.mobLv < b.mobLv
		end
		local am, bm = a.name:find("^Marine") ~= nil, b.name:find("^Marine") ~= nil
		if am ~= bm then
			return (am == marines) == false
		end
		return a.name < b.name
	end)
end

local function levelNow()
	local ok, v = pcall(function()
		return lp.Data.Level.Value
	end)
	return ok and v or 1
end
local function pickQuest()
	local lvl = levelNow()
	local best
	for _, q in ipairs(Quests) do
		if q.req <= lvl then
			best = q
		end
	end
	return best or Quests[1]
end

-- posicao dos NPCs de missao conhecidos. Os demais sao procurados em tempo real.
local QUEST_NPC = {
	AmazonQuest = Vector3.new(5832.8, 51.7, -1101.5),
	AmazonQuest2 = Vector3.new(5448.9, 601.5, 751.1),
	Area1Quest = Vector3.new(-429.5, 71.8, 1836.2),
	Area2Quest = Vector3.new(638.4, 71.8, 918.3),
	BanditQuest1 = Vector3.new(1059.4, 15.4, 1550.4),
	BuggyQuest1 = Vector3.new(-1141.1, 4.1, 3831.5),
	CakeQuest1 = Vector3.new(-2020.6, 37.8, -12027.8),
	CakeQuest2 = Vector3.new(-1928.3, 37.7, -12840.6),
	ColosseumQuest = Vector3.new(-1576.1, 7.4, -2983.3),
	DeepForestIsland = Vector3.new(-13234.0, 331.5, -7625.4),
	DeepForestIsland2 = Vector3.new(-12680.4, 390.0, -9902.0),
	DeepForestIsland3 = Vector3.new(-10581.7, 330.9, -8761.2),
	DesertQuest = Vector3.new(894.5, 5.1, 4392.4),
	FireSideQuest = Vector3.new(-5428.0, 15.1, -5299.4),
	FishmanQuest = Vector3.new(61122.6, 18.5, 1568.2),
	ForgottenQuest = Vector3.new(-3054.4, 235.5, -10142.8),
	FountainQuest = Vector3.new(5259.8, 37.4, 4050.0),
	FrostQuest = Vector3.new(5667.7, 26.8, -6486.1),
	HauntedQuest1 = Vector3.new(-9480.8, 142.1, 5566.1),
	HauntedQuest2 = Vector3.new(-9517.0, 178.0, 6078.5),
	IceCreamIslandQuest = Vector3.new(-820.4, 65.8, -10965.6),
	IceSideQuest = Vector3.new(-6064.1, 15.2, -4903.0),
	JungleQuest = Vector3.new(-1598.1, 35.6, 153.4),
	MagmaQuest = Vector3.new(-5316.6, 12.2, 8517.3),
	MarineQuest2 = Vector3.new(-5039.6, 27.4, 4324.7),
	MarineQuest3 = Vector3.new(-2440.8, 71.7, -3216.1),
	MarineTreeIsland = Vector3.new(2180.5, 27.8, -6741.5),
	NutsIslandQuest = Vector3.new(-2104.2, 38.1, -10194.4),
	PiratePortQuest = Vector3.new(-290.1, 42.9, 5581.6),
	ShipQuest1 = Vector3.new(1037.8, 125.1, 32911.6),
	ShipQuest2 = Vector3.new(968.8, 125.1, 33244.1),
	SkyExp1Quest = Vector3.new(-4721.7, 845.3, -1954.2),
	SkyExp2Quest = Vector3.new(-7906.8, 5634.7, -1412.0),
	SkyQuest = Vector3.new(-4839.5, 716.4, -2619.4),
	SnowMountainQuest = Vector3.new(609.9, 400.1, -5372.3),
	SnowQuest = Vector3.new(1389.7, 86.7, -1298.9),
	ZombieQuest = Vector3.new(-5497.1, 47.6, -795.2),
}
local function questGui()
	local ok, f = pcall(function()
		return lp.PlayerGui.Main.Quest
	end)
	return ok and f or nil
end
local function questActive(q)
	local g = questGui()
	if not g or not g.Visible then
		return false
	end
	local ok, title = pcall(function()
		return g.Container.QuestTitle.Title.Text
	end)
	if ok and type(title) == "string" and title ~= "" then
		return title:find(q.mob, 1, true) ~= nil
	end
	return true
end
local function nearestSpawn(q)
	local hrp = getHRP()
	local best, bd = q.spawns[1], math.huge
	for _, p in ipairs(q.spawns) do
		local d = hrp and (p - hrp.Position).Magnitude or 0
		if d < bd then
			best, bd = p, d
		end
	end
	return best
end
local function findQuestNpcNear(pos)
	local best, bd = nil, 2500
	pcall(function()
		for _, n in ipairs(workspace.NPCs:GetChildren()) do
			if n.Name:find("Quest") then
				local r = rootOf(n)
				if r then
					local d = (r.Position - pos).Magnitude
					if d < bd then
						best, bd = r.Position, d
					end
				end
			end
		end
	end)
	return best
end

-- ----------------------------------------------------------------- farm de nivel
local function farmAbort()
	return not Settings.AutoFarmLevel
end
local cachedQuest, lastPick = nil, 0
local function aliveMobs(name, center, radius)
	local list = {}
	for _, m in ipairs(workspace.Enemies:GetChildren()) do
		if m.Name == name and mobAlive(m) then
			local r = rootOf(m)
			if not center or (r.Position - center).Magnitude <= radius then
				table.insert(list, m)
			end
		end
	end
	return list
end

local function acceptQuest(q)
	State.status = "aceitando missao: " .. q.name
	-- 1) tenta aceitar de onde esta (funciona se o servidor nao checar distancia)
	pcall(function()
		CommF:InvokeServer("StartQuest", q.name, q.idx)
	end)
	task.wait(0.5)
	if questActive(q) then
		return true
	end
	-- 2) vai ate o NPC e aceita
	local npc = QUEST_NPC[q.name]
	if not npc then
		local sp = nearestSpawn(q)
		tweenTo(CFrame.new(sp + Vector3.new(0, 25, 0)), farmAbort)
		task.wait(1.5)
		npc = findQuestNpcNear(sp)
	end
	if npc and Settings.AutoFarmLevel then
		tweenTo(CFrame.new(npc + Vector3.new(0, 3, 0)), farmAbort)
		task.wait(0.4)
		pcall(function()
			CommF:InvokeServer("StartQuest", q.name, q.idx)
		end)
		task.wait(0.6)
	end
	return questActive(q)
end

local function farmStep()
	if not isAlive() then
		State.status = "morto, aguardando respawn"
		task.wait(1)
		return
	end
	if #Quests == 0 then
		buildQuests()
		if #Quests == 0 then
			State.status = "nao consegui ler as missoes"
			task.wait(2)
			return
		end
	end
	if not cachedQuest or os.clock() - lastPick > 3 then
		local picked = pickQuest()
		if cachedQuest and picked and picked ~= cachedQuest then
			pcall(function()
				CommF:InvokeServer("AbandonQuest")
			end)
		end
		cachedQuest, lastPick = picked, os.clock()
	end
	local q = cachedQuest
	if not q then
		return
	end
	State.noclip = true
	ensureWeapon()
	if not questActive(q) then
		if not acceptQuest(q) then
			task.wait(1)
			return
		end
	end
	local mobs = aliveMobs(q.mob)
	if #mobs == 0 then
		State.status = "indo para a area de " .. q.mob
		local sp = nearestSpawn(q)
		tweenTo(CFrame.new(sp + Vector3.new(0, Settings.FarmHeight, 0)), farmAbort)
		task.wait(0.3)
		return
	end
	local hrp = getHRP()
	local target, td = mobs[1], math.huge
	for _, m in ipairs(mobs) do
		local d = (rootOf(m).Position - hrp.Position).Magnitude
		if d < td then
			target, td = m, d
		end
	end
	State.status = ("farmando %s (Lv %d)"):format(q.mob, levelNow())
	local tr = rootOf(target)
	local hover = CFrame.new(tr.Position + Vector3.new(0, Settings.FarmHeight, 0))
	if td > 120 then
		tweenTo(hover, farmAbort)
		return
	end
	-- fica em cima do mob, traz os outros e ataca
	hrp.CFrame = CFrame.lookAt(hover.Position, tr.Position)
	hrp.AssemblyLinearVelocity = Vector3.zero
	local group = aliveMobs(q.mob, tr.Position, 300)
	if Settings.BringMobs then
		for _, m in ipairs(group) do
			local r = rootOf(m)
			if r and m ~= target then
				r.CFrame = tr.CFrame
				r.CanCollide = false
			end
		end
	end
	attack(group)
end

task.spawn(function()
	while true do
		if Settings.AutoFarmLevel then
			local ok, err = pcall(farmStep)
			if not ok then
				warn("[Mystic Core] farm:", err)
				task.wait(1)
			end
		else
			if not Settings.AutoSea then
				State.noclip = false
				State.status = "parado"
			end
			task.wait(0.3)
		end
		task.wait()
	end
end)

-- ----------------------------------------------------------------- sea events (generico)
local function seaTargets()
	local list = {}
	local folder = workspace:FindFirstChild("SeaBeasts")
	if folder then
		for _, m in ipairs(folder:GetChildren()) do
			if mobAlive(m) then
				table.insert(list, m)
			end
		end
	end
	local names = {}
	for n in tostring(Settings.SeaMobNames or ""):gmatch("[^,]+") do
		names[n:match("^%s*(.-)%s*$")] = true
	end
	for _, m in ipairs(workspace.Enemies:GetChildren()) do
		if names[m.Name] and mobAlive(m) then
			table.insert(list, m)
		end
	end
	return list
end
local function seaAbort()
	return not Settings.AutoSea
end
task.spawn(function()
	while true do
		if Settings.AutoSea and not Settings.AutoFarmLevel and isAlive() then
			pcall(function()
				local targets = seaTargets()
				if #targets == 0 then
					State.status = "sea events: nenhum alvo"
					return
				end
				State.noclip = true
				local hrp = getHRP()
				local target, td = targets[1], math.huge
				for _, m in ipairs(targets) do
					local d = (rootOf(m).Position - hrp.Position).Magnitude
					if d < td then
						target, td = m, d
					end
				end
				State.status = "sea events: " .. target.Name
				local tr = rootOf(target)
				local hover = CFrame.new(tr.Position + Vector3.new(0, Settings.SeaHeight, 0))
				if td > 150 then
					tweenTo(hover, seaAbort)
					return
				end
				hrp.CFrame = CFrame.lookAt(hover.Position, tr.Position)
				hrp.AssemblyLinearVelocity = Vector3.zero
				attack(targets)
				if Settings.SeaSkills then
					for _, k in ipairs({ Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V }) do
						pressKey(k)
					end
				end
			end)
		end
		task.wait(0.05)
	end
end)

-- ----------------------------------------------------------------- ferramentas de captura de dados
local function ser(v, depth)
	depth = depth or 0
	local t = typeof(v)
	if t == "table" then
		if depth >= 3 then
			return "{...}"
		end
		local parts = {}
		for k, x in pairs(v) do
			table.insert(parts, tostring(k) .. "=" .. ser(x, depth + 1))
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	elseif t == "Instance" then
		local r = (v:IsA("BasePart") and v) or (v:IsA("Model") and rootOf(v))
		return v:GetFullName() .. (r and (" @" .. tostring(r.Position)) or "")
	end
	return tostring(v)
end
local function dumpFolder(name, out)
	local f = workspace:FindFirstChild(name)
	if not f then
		table.insert(out, name .. ": (nao existe)")
		return
	end
	table.insert(out, ("%s: %d filhos"):format(name, #f:GetChildren()))
	for _, c in ipairs(f:GetChildren()) do
		local r = (c:IsA("BasePart") and c) or (c:IsA("Model") and rootOf(c))
		local attrs = {}
		for k, v in pairs(c:GetAttributes()) do
			table.insert(attrs, k .. "=" .. tostring(v))
		end
		table.insert(out, ("  %s (%s) %s | attrs: %s | filhos: %d"):format(
			c.Name, c.ClassName, r and tostring(r.Position) or "?", table.concat(attrs, ","), #c:GetChildren()
		))
	end
end

-- ----------------------------------------------------------------- interface
local Main = UI.CreateMain({ Title = "Mystic Core", Desc = "Blox Fruits" })

local pFarm = Main.CreatePage({ Page_Name = "Farm", Page_Title = "Auto Farm" })
local sLevel = pFarm.CreateSection("Auto Farm Level")
local statusLabel = sLevel.CreateLabel({ Title = "Status: parado" })
sLevel.CreateToggle({ Title = "Auto Farm Level", Default = Settings.AutoFarmLevel }, function(v)
	Set("AutoFarmLevel", v)
	if not v then
		State.noclip = false
	end
end)
sLevel.CreateDropdown({ Title = "Weapon", List = { "Melee", "Sword", "Blox Fruit", "Gun" }, Search = false, Default = Settings.Weapon }, function(v)
	Set("Weapon", v)
end)
sLevel.CreateToggle({ Title = "Bring Mobs", Default = Settings.BringMobs }, function(v)
	Set("BringMobs", v)
end)
sLevel.CreateToggle({ Title = "Fast Attack", Default = Settings.FastAttack }, function(v)
	Set("FastAttack", v)
end)
local sCfg = pFarm.CreateSection("Settings")
sCfg.CreateSlider({ Title = "Tween Speed", Min = 50, Max = 230, Default = Settings.TweenSpeed, Precise = false }, function(v)
	Set("TweenSpeed", v)
end)
sCfg.CreateSlider({ Title = "Farm Height", Min = 5, Max = 40, Default = Settings.FarmHeight, Precise = false }, function(v)
	Set("FarmHeight", v)
end)

local pSea = Main.CreatePage({ Page_Name = "Sea Events", Page_Title = "Sea Events" })
local sSea = pSea.CreateSection("Sea Event Hunter")
sSea.CreateToggle({ Title = "Auto Sea Events", Default = Settings.AutoSea }, function(v)
	Set("AutoSea", v)
	if not v then
		State.noclip = false
	end
end)
sSea.CreateToggle({ Title = "Auto Skills (Z X C V)", Default = Settings.SeaSkills }, function(v)
	Set("SeaSkills", v)
end)
sSea.CreateSlider({ Title = "Sea Height", Min = 10, Max = 80, Default = Settings.SeaHeight, Precise = false }, function(v)
	Set("SeaHeight", v)
end)
sSea.CreateBox({ Title = "Extra mob names", Default = Settings.SeaMobNames, Placeholder = "Terrorshark,Piranha" }, function(v)
	Set("SeaMobNames", v)
end)

local pMisc = Main.CreatePage({ Page_Name = "Misc", Page_Title = "Misc" })
local sMisc = pMisc.CreateSection("Utilities")
sMisc.CreateToggle({ Title = "Anti AFK", Default = Settings.AntiAFK }, function(v)
	Set("AntiAFK", v)
end)

local pDebug = Main.CreatePage({ Page_Name = "Debug", Page_Title = "Data Capture" })
local sDbg = pDebug.CreateSection("Copiar dados (cole no chat)")
sDbg.CreateButton({ Title = "Copy Sea Events Info", Desc = "Use durante um evento" }, function()
	local out = { "PlaceId " .. game.PlaceId }
	dumpFolder("SeaBeasts", out)
	dumpFolder("SeaEvents", out)
	dumpFolder("Boats", out)
	copy(table.concat(out, "\n"))
	notify("Copiado: Sea Events Info")
end)
sDbg.CreateButton({ Title = "Copy Nearest Enemy Parts", Desc = "Fique perto de um mob" }, function()
	local hrp = getHRP()
	local best, bd = nil, math.huge
	for _, m in ipairs(workspace.Enemies:GetChildren()) do
		local r = rootOf(m)
		if r and hrp then
			local d = (r.Position - hrp.Position).Magnitude
			if d < bd then
				best, bd = m, d
			end
		end
	end
	if not best then
		notify("Nenhum mob carregado perto")
		return
	end
	local out = { "ENEMY " .. best.Name .. " dist=" .. math.floor(bd) }
	for _, c in ipairs(best:GetChildren()) do
		table.insert(out, "  " .. c.ClassName .. " " .. c.Name)
	end
	copy(table.concat(out, "\n"))
	notify("Copiado: partes do mob")
end)
sDbg.CreateButton({ Title = "Copy GetBestQuestNPC", Desc = "Descobre o NPC de missao ideal" }, function()
	local ok, res = pcall(function()
		return Remotes.GetBestQuestNPC:InvokeServer()
	end)
	copy("GetBestQuestNPC ok=" .. tostring(ok) .. " -> " .. ser(res))
	notify("Copiado: GetBestQuestNPC")
end)
sDbg.CreateButton({ Title = "Copy Tools Info", Desc = "Mostra suas armas e o tipo" }, function()
	local out = { "WeaponSelecionada=" .. tostring(Settings.Weapon) .. " | equipada=" .. tostring(State.weapon) }
	for _, t in ipairs(allTools()) do
		table.insert(out, ("TOOL %s | ToolTip=%s | kind=%s | parent=%s"):format(
			t.Name, tostring(t.ToolTip), tostring(toolKind(t)), t.Parent and t.Parent.Name or "?"
		))
	end
	copy(table.concat(out, "\n"))
	notify("Copiado: Tools Info")
end)
sDbg.CreateButton({ Title = "Copy Quest GUI", Desc = "Com uma missao ativa" }, function()
	local g = questGui()
	local out = { "QuestGui visible=" .. tostring(g and g.Visible) }
	if g then
		for _, d in ipairs(g:GetDescendants()) do
			if d:IsA("TextLabel") and d.Text ~= "" then
				table.insert(out, d.Name .. " = " .. d.Text)
			end
		end
	end
	copy(table.concat(out, "\n"))
	notify("Copiado: Quest GUI")
end)

-- atualiza o texto de status
task.spawn(function()
	while true do
		pcall(function()
			statusLabel.SetText("Status: " .. State.status .. " | arma: " .. tostring(State.weapon))
		end)
		task.wait(0.5)
	end
end)

task.spawn(buildQuests)
UI.RestoreSavedToggles()
notify("Mystic Core carregado")
