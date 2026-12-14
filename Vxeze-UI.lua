--[[
	Vxeze UI  -  interface library written from scratch for Vxeze Hub.

	Same API the hub already calls (drop-in for VindRewrite):

	Library
	  :CreateWindow({ Title, Subtitle, Size, MinSize, TabWidth, Resizable, Draggable, UseBlur, ToggleKeybind })
	  :SetTheme(name, silent)   :GetThemeNames()   :SetLiquidGlass(bool)   :PreloadIcons({...})
	  :Notify({ Title, Content, SubContent, Duration, Type, Icon })
	  :Confirm({ Title, Text, ConfirmText, CancelText, Window, Callback })
	  :ListConfigs()  :SaveConfig(name)  :LoadConfig(name)  :DeleteConfig(name)
	  .Flags  .Theme  .ThemeName  .ThemeChanged (Connect works with "." and ":")

	Window
	  :AddTab({ Name, Icon })  :AddTabLine()  :SelectTab(n)  :Open()  :Close()  :ToggleVisibility()
	  :AddPanelTab({ Name, Icon, UseElements })  -> { Tab, Open(), Close() }
	  :AddDefaultCreditsPanel({ Title, Credits = { { Name, Text, Image } } })

	Tab     :AddSubTab({ Name, Icon })  -> SubTab (.Button.MouseButton1Click)
	SubTab / panel Tab (same elements)
	  :AddSection(name, icon)  :AddDivider()  :AddToggle  :AddButton  :AddParagraph  :AddTextbox
	  :AddSlider  :AddDropdown  :AddKeybind  :AddConsole  :AddCardGrid

	Elements: toggle:Set(v, silent)  slider:Set(v, silent)  dropdown:Set(v, silent) :SetOptions(list) :Get()
	          paragraph:SetTitle/SetText/Set  textbox:Set  keybind:Set  console:Log/Clear  cardgrid:Refresh

	Icons ("Lucide:name") are loaded from Library.IconSourceUrl, or set your own Library.IconResolver(name).
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local Library = {
	Version = "2.0",
	Flags = {},
	Themes = {},
	ThemeOrder = {},
	ThemeName = "Graphite",
	Theme = {},
	Glass = true,
	IconCache = {},
	IconSourceUrl = "https://raw.githubusercontent.com/Footagesus/Icons/main/Main.lua",
	IconResolver = nil,
	ConfigFolder = "Vxeze Hub/configs",
	_binds = {},
	_renders = {},
	_icons = {},
	_glass = {},
	_soft = {},
	_sheens = {},
	_windows = {},
	AutoScale = true,
	_order = 0,
}

-- ============================== utils ==============================

local function New(class, props, parent)
	local inst = Instance.new(class)
	if props then
		for k, v in pairs(props) do
			inst[k] = v
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function tween(inst, props, duration, style, dir)
	local t = TweenService:Create(
		inst,
		TweenInfo.new(duration or 0.15, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

local function nextOrder()
	Library._order += 1
	return Library._order
end

local function NewSignal()
	local sig = { _h = {} }
	function sig.Connect(a, b)
		local fn = type(a) == "function" and a or b
		local conn = { Connected = true }
		sig._h[conn] = fn
		function conn.Disconnect()
			conn.Connected = false
			sig._h[conn] = nil
		end
		return conn
	end
	function sig.Fire(...)
		local args = table.pack(...)
		for _, fn in pairs(table.clone(sig._h)) do
			task.spawn(fn, table.unpack(args, 1, args.n))
		end
	end
	return sig
end

Library.ThemeChanged = NewSignal()

-- ============================== themes ==============================

local function makeTheme(bg, accent, text, sub)
	local function mix(t)
		return bg:Lerp(text, t)
	end
	return {
		Background = bg,
		Sidebar = mix(0.03),
		Card = mix(0.07),
		CardHover = mix(0.13),
		Field = mix(0.02),
		Stroke = mix(0.2),
		Text = text,
		SubText = sub,
		Accent = accent,
		AccentText = Color3.fromRGB(255, 255, 255),
		Success = Color3.fromRGB(80, 210, 120),
		Warning = Color3.fromRGB(255, 190, 70),
		Danger = Color3.fromRGB(255, 95, 95),
	}
end

do
	local light, lightSub = Color3.fromRGB(238, 238, 244), Color3.fromRGB(148, 148, 162)
	local list = {
		{ "Graphite", makeTheme(Color3.fromRGB(22, 22, 26), Color3.fromRGB(124, 138, 255), light, lightSub) },
		{ "Midnight", makeTheme(Color3.fromRGB(12, 14, 28), Color3.fromRGB(90, 160, 255), light, lightSub) },
		{ "Ocean", makeTheme(Color3.fromRGB(10, 24, 32), Color3.fromRGB(64, 200, 220), light, lightSub) },
		{ "Rose", makeTheme(Color3.fromRGB(28, 16, 22), Color3.fromRGB(255, 110, 150), light, lightSub) },
		{ "Emerald", makeTheme(Color3.fromRGB(12, 24, 20), Color3.fromRGB(70, 210, 140), light, lightSub) },
		{ "Sunset", makeTheme(Color3.fromRGB(30, 18, 14), Color3.fromRGB(255, 150, 70), light, lightSub) },
		{
			"Light",
			makeTheme(
				Color3.fromRGB(244, 244, 248),
				Color3.fromRGB(80, 90, 240),
				Color3.fromRGB(24, 24, 30),
				Color3.fromRGB(110, 110, 125)
			),
		},
	}
	for _, entry in ipairs(list) do
		Library.Themes[entry[1]] = entry[2]
		table.insert(Library.ThemeOrder, entry[1])
	end
end

local function bind(inst, prop, key)
	inst[prop] = Library.Theme[key]
	table.insert(Library._binds, { inst, prop, key })
end

function Library:GetThemeNames()
	return table.clone(self.ThemeOrder)
end

function Library:SetTheme(name, silent)
	local data = self.Themes[name]
	if not data then
		return false
	end
	self.ThemeName = name
	for k in pairs(self.Theme) do
		self.Theme[k] = nil
	end
	for k, v in pairs(data) do
		self.Theme[k] = v
	end
	for i = #self._binds, 1, -1 do
		local b = self._binds[i]
		if b[1].Parent == nil then
			table.remove(self._binds, i)
		else
			pcall(function()
				b[1][b[2]] = self.Theme[b[3]]
			end)
		end
	end
	for _, fn in ipairs(self._renders) do
		pcall(fn)
	end
	if not silent then
		self.ThemeChanged.Fire(self.Theme)
	end
	return true
end

function Library:SetAutoScale(on)
	self.AutoScale = on and true or false
	for _, w in ipairs(self._windows) do
		if w._fitToScreen then
			w._fitToScreen()
		end
	end
end

function Library:SetLiquidGlass(on)
	self.Glass = on and true or false
	for i = #self._sheens, 1, -1 do
		local g = self._sheens[i]
		if g.Parent == nil then
			table.remove(self._sheens, i)
		else
			g.Enabled = self.Glass
		end
	end
	for i = #self._soft, 1, -1 do
		local e = self._soft[i]
		if e[1].Parent == nil then
			table.remove(self._soft, i)
		else
			e[1].BackgroundTransparency = self.Glass and e[2] or e[3]
		end
	end
	for i = #self._glass, 1, -1 do
		local f = self._glass[i]
		if f.Parent == nil then
			table.remove(self._glass, i)
		else
			f.BackgroundTransparency = self.Glass and 0.12 or 0
		end
	end
end

Library:SetTheme("Graphite", true)

-- ============================== basic builders ==============================

local function corner(inst, radius)
	return New("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, inst)
end

local function stroke(inst, key, thickness, transparency)
	local s = New("UIStroke", {
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, inst)
	bind(s, "Color", key or "Stroke")
	return s
end

local function padding(inst, l, r, t, b)
	return New("UIPadding", {
		PaddingLeft = UDim.new(0, l or 0),
		PaddingRight = UDim.new(0, r or l or 0),
		PaddingTop = UDim.new(0, t or 0),
		PaddingBottom = UDim.new(0, b or t or 0),
	}, inst)
end

local function list(inst, gap, dir, hAlign, vAlign)
	return New("UIListLayout", {
		Padding = UDim.new(0, gap or 0),
		FillDirection = dir or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = vAlign or Enum.VerticalAlignment.Top,
	}, inst)
end

-- key = false -> no theme binding (caller colours it)
local function label(parent, content, size, key, font, props)
	local l = New("TextLabel", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = tostring(content or ""),
		TextSize = size or 13,
		Font = font or Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
	})
	if props then
		for k, v in pairs(props) do
			l[k] = v
		end
	end
	l.Parent = parent
	if key == false then
		l.TextColor3 = Library.Theme.Text
	else
		bind(l, "TextColor3", key or "Text")
	end
	return l
end

-- ============================== icons ==============================

local IconModule
local IconLoading = false

local function normalizeIcon(res)
	if res == nil then
		return nil
	end
	if type(res) == "number" then
		return { Image = "rbxassetid://" .. res }
	end
	if type(res) == "string" then
		return { Image = res }
	end
	if type(res) == "table" then
		local image, rect = res.Image or res.image, res
		if not image and res[1] then
			image = res[1]
			rect = type(res[2]) == "table" and res[2] or res
		end
		if type(image) == "number" then
			image = "rbxassetid://" .. image
		end
		if type(image) ~= "string" then
			return nil
		end
		return {
			Image = image,
			Size = rect.ImageRectSize or rect.Size,
			Pos = rect.ImageRectPosition or rect.ImageRectOffset or rect.Position,
		}
	end
	return nil
end

local function lookupIcon(name)
	local cached = Library.IconCache[name]
	if cached ~= nil then
		return cached or nil
	end
	local res
	if Library.IconResolver then
		local ok, r = pcall(Library.IconResolver, name)
		if ok then
			res = r
		end
	elseif IconModule then
		local attempts = {
			function()
				return IconModule.Icon(name)
			end,
			function()
				return IconModule.GetIcon(name)
			end,
			function()
				return IconModule.New(name)
			end,
			function()
				return IconModule(name)
			end,
		}
		for _, attempt in ipairs(attempts) do
			local ok, r = pcall(attempt)
			if ok and r then
				res = r
				break
			end
		end
	else
		return nil
	end
	local norm = normalizeIcon(res)
	Library.IconCache[name] = norm or false
	return norm
end

function Library:_applyIcon(img, name)
	if not name or name == "" then
		return
	end
	local data = lookupIcon(name)
	if data then
		img.Image = data.Image
		if data.Size then
			img.ImageRectSize = data.Size
		end
		if data.Pos then
			img.ImageRectOffset = data.Pos
		end
	end
end

function Library:_refreshIcons()
	for i = #self._icons, 1, -1 do
		local entry = self._icons[i]
		if entry[1].Parent == nil then
			table.remove(self._icons, i)
		elseif entry[1].Image == "" then
			self:_applyIcon(entry[1], entry[2])
		end
	end
end

local function loadIconModule()
	if IconModule ~= nil or IconLoading or Library.IconResolver then
		return
	end
	IconLoading = true
	task.spawn(function()
		pcall(function()
			IconModule = loadstring(game:HttpGet(Library.IconSourceUrl))()
		end)
		if not IconModule then
			IconModule = false
		end
		IconLoading = false
		Library:_refreshIcons()
	end)
end

function Library:PreloadIcons()
	loadIconModule()
end

local function icon(parent, name, size, key, props)
	local img = New("ImageLabel", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(size or 16, size or 16),
		ScaleType = Enum.ScaleType.Fit,
	})
	if props then
		for k, v in pairs(props) do
			img[k] = v
		end
	end
	img.Parent = parent
	local raw = type(name) == "string" and (name:find("^rbxasset") or name:find("^rbxthumb") or name:find("^http"))
	if raw then
		img.Image = name
		img.ImageColor3 = Color3.new(1, 1, 1)
		corner(img, 8)
		return img
	end
	if key == false then
		img.ImageColor3 = Library.Theme.SubText
	else
		bind(img, "ImageColor3", key or "SubText")
	end
	if name then
		local clean = (tostring(name):gsub("^%a+:", ""))
		table.insert(Library._icons, { img, clean })
		if IconModule or Library.IconResolver then
			Library:_applyIcon(img, clean)
		else
			loadIconModule()
		end
	end
	return img
end

-- ============================== elements ==============================

local Container = {}
Container.__index = Container

local function newContainer(content)
	return setmetatable({ Content = content, Elements = {}, Sections = {}, _section = nil }, Container)
end

function Container:_parent()
	return self._section and self._section.Body or self.Content
end

function Container:_add(frame, searchText)
	frame.LayoutOrder = nextOrder()
	local el = { Frame = frame, Text = string.lower(tostring(searchText or "")), Section = self._section }
	table.insert(self.Elements, el)
	if self._section then
		table.insert(self._section.Items, el)
	end
	return el
end

function Container:_filter(query)
	query = string.lower(query or "")
	for _, el in ipairs(self.Elements) do
		el.Frame.Visible = query == "" or string.find(el.Text, query, 1, true) ~= nil
	end
	for _, sec in ipairs(self.Sections) do
		local any = query == ""
		for _, el in ipairs(sec.Items) do
			if el.Frame.Visible then
				any = true
				break
			end
		end
		sec.Root.Visible = any
	end
end

local function cardFrame(parent, minHeight)
	local root = New("Frame", {
		Size = UDim2.new(1, 0, 0, minHeight or 40),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
	}, parent)
	bind(root, "BackgroundColor3", "Card")
	root.BackgroundTransparency = Library.Glass and 0.12 or 0
	table.insert(Library._glass, root)
	corner(root, 8)
	stroke(root, "Stroke", 1, 0.45)
	return root
end

local function textBlock(root, cfg, rightWidth)
	local block = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -((rightWidth or 0) + 8), 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, root)
	list(block, 2)
	local title = label(block, cfg.Text or cfg.Title or "", 13, "Text", Enum.Font.GothamMedium, { LayoutOrder = 1 })
	local descText = cfg.Description or cfg.Desc
	local desc
	if descText and descText ~= "" then
		desc = label(block, descText, 11, "SubText", Enum.Font.Gotham, { LayoutOrder = 2 })
	end
	return title, desc, (cfg.Text or cfg.Title or "") .. " " .. tostring(descText or "")
end

local function overlayButton(root)
	return New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(-12, -12),
		Size = UDim2.new(1, 24, 1, 24),
		ZIndex = 3,
	}, root)
end

local function hover(root, btn)
	btn.MouseEnter:Connect(function()
		tween(root, { BackgroundColor3 = Library.Theme.CardHover }, 0.12)
	end)
	btn.MouseLeave:Connect(function()
		tween(root, { BackgroundColor3 = Library.Theme.Card }, 0.15)
	end)
end

local function fire(cb, ...)
	if cb then
		task.spawn(cb, ...)
	end
end

local function register(cfg, el)
	if cfg.Flag then
		Library.Flags[cfg.Flag] = el
	end
end

function Container:AddSection(name, iconName)
	local root = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(),
	}, self.Content)
	list(root, 6)
	local head = New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 30),
		LayoutOrder = 0,
	}, root)
	icon(head, iconName, 16, "SubText", { Position = UDim2.new(0, 2, 0.5, -8) })
	label(head, name, 13, "Text", Enum.Font.GothamBold, {
		Position = UDim2.new(0, 26, 0, 0),
		Size = UDim2.new(1, -54, 1, 0),
		TextYAlignment = Enum.TextYAlignment.Center,
		AutomaticSize = Enum.AutomaticSize.None,
		TextWrapped = false,
	})
	local chevron = icon(head, "chevron-down", 16, "SubText", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -2, 0.5, 0),
	})
	local line = New("Frame", {
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
	}, head)
	bind(line, "BackgroundColor3", "Stroke")
	line.BackgroundTransparency = 0.5
	local body = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, root)
	list(body, 6)
	local section = { Root = root, Body = body, Items = {}, Name = name, Collapsed = false }
	head.MouseButton1Click:Connect(function()
		section.Collapsed = not section.Collapsed
		body.Visible = not section.Collapsed
		tween(chevron, { Rotation = section.Collapsed and -90 or 0 }, 0.15)
	end)
	self._section = section
	table.insert(self.Sections, section)
	return section
end

function Container:AddDivider()
	self._section = nil
	local f = New("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 1),
		LayoutOrder = nextOrder(),
	}, self.Content)
	bind(f, "BackgroundColor3", "Stroke")
	f.BackgroundTransparency = 0.5
	return f
end

function Container:AddToggle(cfg)
	local root = cardFrame(self:_parent(), 40)
	padding(root, 12, 12, 12, 12)
	local title, desc, search = textBlock(root, cfg, 46)
	local el = self:_add(root, search)
	el.Type = "Toggle"
	el.Value = cfg.Default and true or false
	el.Callback = cfg.Callback

	local btn = overlayButton(root)
	hover(root, btn)
	local track = New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		BorderSizePixel = 0,
	}, root)
	corner(track, 11)
	local knob = New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
	}, track)
	corner(knob, 8)

	local function render(instant)
		local on = el.Value
		local color = on and Library.Theme.Accent or Library.Theme.Stroke
		local pos = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		if instant then
			track.BackgroundColor3 = color
			knob.Position = pos
		else
			tween(track, { BackgroundColor3 = color }, 0.15)
			tween(knob, { Position = pos }, 0.15)
		end
	end
	table.insert(Library._renders, function()
		render(true)
	end)
	render(true)

	function el:Set(value, silent)
		self.Value = value and true or false
		render(false)
		if not silent then
			fire(self.Callback, self.Value)
		end
	end
	btn.MouseButton1Click:Connect(function()
		el:Set(not el.Value)
	end)
	register(cfg, el)
	return el
end

function Container:AddButton(cfg)
	local root = cardFrame(self:_parent(), 40)
	padding(root, 12, 12, 12, 12)
	local title, desc, search = textBlock(root, cfg, 24)
	local el = self:_add(root, search)
	el.Type = "Button"
	local btn = overlayButton(root)
	hover(root, btn)
	local press = New("UIScale", { Scale = 1 }, root)
	btn.MouseButton1Down:Connect(function()
		tween(press, { Scale = 0.97 }, 0.08)
	end)
	for _, ev in ipairs({ btn.MouseButton1Up, btn.MouseLeave }) do
		ev:Connect(function()
			tween(press, { Scale = 1 }, 0.14, Enum.EasingStyle.Back)
		end)
	end
	icon(root, cfg.Icon or "chevron-right", 16, "SubText", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
	})
	btn.MouseButton1Click:Connect(function()
		tween(root, { BackgroundColor3 = Library.Theme.Accent }, 0.08)
		task.delay(0.12, function()
			tween(root, { BackgroundColor3 = Library.Theme.CardHover }, 0.2)
		end)
		fire(cfg.Callback)
	end)
	function el:SetText(t)
		title.Text = tostring(t)
	end
	return el
end

function Container:AddParagraph(cfg)
	local root = cardFrame(self:_parent(), 40)
	padding(root, 12, 12, 10, 10)
	local img = cfg.Image or cfg.Icon
	local left = 0
	if img then
		left = 46
		icon(root, img, 34, "Text", { Size = UDim2.fromOffset(34, 34) })
	end
	local block = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(left, 0),
		Size = UDim2.new(1, -left, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, root)
	list(block, 2)
	local title = label(block, cfg.Title or "", 13, "Text", Enum.Font.GothamBold, { LayoutOrder = 1 })
	local body = label(block, cfg.Text or "", 12, "SubText", Enum.Font.Gotham, { LayoutOrder = 2 })
	body.Visible = body.Text ~= ""
	local el = self:_add(root, tostring(cfg.Title or "") .. " " .. tostring(cfg.Text or ""))
	el.Type = "Paragraph"
	function el:SetTitle(t)
		title.Text = tostring(t)
	end
	function el:SetText(t)
		body.Text = tostring(t)
		body.Visible = body.Text ~= ""
	end
	function el:Set(t)
		self:SetText(t)
	end
	return el
end

local function fieldBox(parent, props)
	local box = New("TextBox", {
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		TextSize = 12,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	for k, v in pairs(props) do
		box[k] = v
	end
	box.Parent = parent
	bind(box, "BackgroundColor3", "Field")
	bind(box, "TextColor3", "Text")
	bind(box, "PlaceholderColor3", "SubText")
	corner(box, 6)
	stroke(box, "Stroke", 1, 0.3)
	padding(box, 8, 8, 0, 0)
	return box
end

function Container:AddTextbox(cfg)
	local root = cardFrame(self:_parent(), 40)
	padding(root, 12, 12, 8, 8)
	local title, desc, search = textBlock(root, cfg, 150)
	local el = self:_add(root, search)
	el.Type = "Textbox"
	el.Callback = cfg.Callback
	local box = fieldBox(root, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(142, 26),
		Text = tostring(cfg.Default or ""),
		PlaceholderText = cfg.Placeholder or "",
	})
	el.Value = box.Text
	if cfg.Numeric then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local cleaned = (box.Text:gsub("[^%d%.%-]", ""))
			if cleaned ~= box.Text then
				box.Text = cleaned
			end
		end)
	end
	box.FocusLost:Connect(function()
		el.Value = box.Text
		fire(el.Callback, box.Text)
	end)
	function el:Set(value, silent)
		box.Text = tostring(value or "")
		self.Value = box.Text
		if not silent then
			fire(self.Callback, self.Value)
		end
	end
	register(cfg, el)
	return el
end

function Container:AddKeybind(cfg)
	local root = cardFrame(self:_parent(), 40)
	padding(root, 12, 12, 8, 8)
	local title, desc, search = textBlock(root, cfg, 100)
	local el = self:_add(root, search)
	el.Type = "Keybind"
	el.Value = cfg.Default
	el.Callback = cfg.Callback
	local btn = New("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(92, 26),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
	}, root)
	bind(btn, "BackgroundColor3", "Field")
	corner(btn, 6)
	stroke(btn, "Stroke", 1, 0.3)
	local lbl = label(btn, "", 12, "Text", Enum.Font.GothamMedium, {
		Size = UDim2.fromScale(1, 1),
		AutomaticSize = Enum.AutomaticSize.None,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = false,
	})
	local listening = false
	local function show()
		lbl.Text = listening and "..." or (el.Value and el.Value.Name or "None")
	end
	show()
	btn.MouseButton1Click:Connect(function()
		listening = true
		show()
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				if input.KeyCode ~= Enum.KeyCode.Escape then
					el.Value = input.KeyCode
					fire(el.Callback, input.KeyCode, "set")
				end
				show()
			end
		elseif el.Value and not processed and input.KeyCode == el.Value then
			fire(el.Callback, el.Value, "press")
		end
	end)
	function el:Set(key, silent)
		if type(key) == "string" then
			key = Enum.KeyCode[key]
		end
		self.Value = key
		show()
		if not silent then
			fire(self.Callback, key, "set")
		end
	end
	register(cfg, el)
	return el
end

function Container:AddSlider(cfg)
	local min, max = tonumber(cfg.Min) or 0, tonumber(cfg.Max) or 100
	if max <= min then
		max = min + 1
	end
	local inc = tonumber(cfg.Increment) or 1
	if inc <= 0 then
		inc = 1
	end
	local decimals = inc >= 1 and 0 or math.clamp(math.ceil(-math.log10(inc) - 1e-9), 0, 4)
	local function snap(v)
		v = math.clamp(v, min, max)
		v = min + math.floor((v - min) / inc + 0.5) * inc
		v = math.clamp(v, min, max)
		return tonumber(string.format("%." .. decimals .. "f", v))
	end

	local root = cardFrame(self:_parent(), 40)
	padding(root, 12, 12, 10, 12)
	list(root, 8)
	local head = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, root)
	local title, desc, search = textBlock(head, cfg, 70)
	local el = self:_add(root, search)
	el.Type = "Slider"
	el.Callback = cfg.Callback
	el.Value = snap(tonumber(cfg.Default) or min)
	local box = fieldBox(head, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(62, 22),
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local hit = New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18),
		LayoutOrder = 2,
	}, root)
	local track = New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 6),
		BorderSizePixel = 0,
	}, hit)
	bind(track, "BackgroundColor3", "Stroke")
	corner(track, 3)
	local fill = New("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, track)
	bind(fill, "BackgroundColor3", "Accent")
	corner(fill, 3)
	local knob = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.new(0, 0, 0.5, 0),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
	}, track)
	corner(knob, 7)

	local function render()
		local ratio = (el.Value - min) / (max - min)
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		knob.Position = UDim2.new(ratio, 0, 0.5, 0)
		box.Text = string.format("%." .. decimals .. "f", el.Value)
	end
	render()

	local function apply(v)
		v = snap(v)
		if v ~= el.Value then
			el.Value = v
			render()
			fire(el.Callback, v)
		end
	end
	function el:Set(v, silent)
		self.Value = snap(tonumber(v) or self.Value)
		render()
		if not silent then
			fire(self.Callback, self.Value)
		end
	end

	local dragging = false
	local function fromInput(input)
		local ratio = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		apply(min + ratio * (max - min))
	end
	local function scrolling(on)
		pcall(function()
			self.Content.ScrollingEnabled = on
		end)
	end
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			scrolling(false)
			fromInput(input)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if
			dragging
			and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
		then
			fromInput(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if
			dragging
			and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
		then
			dragging = false
			scrolling(true)
		end
	end)
	box.FocusLost:Connect(function()
		local n = tonumber(box.Text)
		if n then
			el:Set(n)
		else
			render()
		end
	end)
	register(cfg, el)
	return el
end

function Container:AddDropdown(cfg)
	local multi = cfg.MultiSelect == true or cfg.Multi == true
	local options = {}
	for _, v in ipairs(cfg.Options or cfg.Values or {}) do
		table.insert(options, tostring(v))
	end
	local selected = {}
	local el = { Type = "Dropdown", Callback = cfg.Callback }

	local root = cardFrame(self:_parent(), 40)
	padding(root, 12, 12, 10, 10)
	list(root, 8)
	local head = New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, root)
	local title, desc, search = textBlock(head, cfg, 160)
	local frameEl = self:_add(root, search)
	el.Frame = frameEl.Frame
	hover(root, head)
	local valueLbl = label(head, "", 12, "SubText", Enum.Font.Gotham, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -22, 0.5, 0),
		Size = UDim2.fromOffset(130, 18),
		AutomaticSize = Enum.AutomaticSize.None,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local chevron = icon(head, "chevron-down", 16, "SubText", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
	})
	local panel = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
		LayoutOrder = 2,
	}, root)
	list(panel, 6)
	local searchable = cfg.Searchable == true
	local query = ""
	local searchBox
	if searchable then
		searchBox = fieldBox(panel, {
			Size = UDim2.new(1, 0, 0, 26),
			Text = "",
			PlaceholderText = "Search...",
			LayoutOrder = 1,
		})
	end
	local scroll = New("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 28),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		LayoutOrder = 2,
	}, panel)
	bind(scroll, "ScrollBarImageColor3", "Stroke")
	list(scroll, 2)

	local function selectedList()
		local out = {}
		for _, o in ipairs(options) do
			if selected[o] then
				table.insert(out, o)
			end
		end
		return out
	end
	local function display()
		if multi then
			local names = selectedList()
			valueLbl.Text = #names == 0 and "None" or (#names <= 2 and table.concat(names, ", ") or (#names .. " selected"))
		else
			valueLbl.Text = el.Value ~= nil and tostring(el.Value) or "None"
		end
	end
	local function isSelected(name)
		if multi then
			return selected[name] == true
		end
		return el.Value == name
	end
	local rebuild
	local function choose(name)
		if multi then
			selected[name] = (not selected[name]) or nil
			el.Value = table.clone(selected)
			display()
			rebuild()
			fire(el.Callback, table.clone(selected))
		else
			el.Value = name
			display()
			rebuild()
			panel.Visible = false
			tween(chevron, { Rotation = 0 }, 0.15)
			fire(el.Callback, name)
		end
	end
	function rebuild()
		for _, c in ipairs(scroll:GetChildren()) do
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
		local count = 0
		for _, name in ipairs(options) do
			if query == "" or string.find(string.lower(name), query, 1, true) then
				count += 1
				local item = New("TextButton", {
					Text = "",
					AutoButtonColor = false,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 26),
					LayoutOrder = count,
				}, scroll)
				item.BackgroundColor3 = isSelected(name) and Library.Theme.CardHover or Library.Theme.Field
				corner(item, 6)
				label(item, name, 12, isSelected(name) and "Accent" or "Text", Enum.Font.GothamMedium, {
					Position = UDim2.fromOffset(10, 0),
					Size = UDim2.new(1, -34, 1, 0),
					AutomaticSize = Enum.AutomaticSize.None,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextWrapped = false,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				if isSelected(name) then
					icon(item, "check", 14, "Accent", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -8, 0.5, 0),
					})
				end
				item.MouseButton1Click:Connect(function()
					choose(name)
				end)
			end
		end
		scroll.Size = UDim2.new(1, 0, 0, math.clamp(count * 28, 28, 168))
	end

	if multi then
		if type(cfg.Default) == "table" then
			for k, v in pairs(cfg.Default) do
				if v == true then
					selected[tostring(k)] = true
				elseif type(v) == "string" then
					selected[v] = true
				end
			end
		end
		el.Value = table.clone(selected)
	else
		el.Value = cfg.Default ~= nil and tostring(cfg.Default) or nil
	end
	display()
	rebuild()

	head.MouseButton1Click:Connect(function()
		panel.Visible = not panel.Visible
		tween(chevron, { Rotation = panel.Visible and 180 or 0 }, 0.15)
		if panel.Visible then
			rebuild()
		end
	end)
	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			query = string.lower(searchBox.Text)
			rebuild()
		end)
	end

	function el:Set(value, silent)
		if multi then
			selected = {}
			if type(value) == "table" then
				for k, v in pairs(value) do
					if v == true then
						selected[tostring(k)] = true
					elseif type(v) == "string" then
						selected[v] = true
					end
				end
			end
			self.Value = table.clone(selected)
		else
			self.Value = value ~= nil and tostring(value) or nil
		end
		display()
		rebuild()
		if not silent then
			fire(self.Callback, multi and table.clone(selected) or self.Value)
		end
	end
	function el:SetOptions(newList)
		options = {}
		for _, v in ipairs(newList or {}) do
			table.insert(options, tostring(v))
		end
		display()
		rebuild()
	end
	function el:Get()
		if multi then
			return selectedList()
		end
		return self.Value
	end
	register(cfg, el)
	return el
end

function Container:AddConsole(cfg)
	cfg = cfg or {}
	local topOffset = cfg.Title and 24 or 0
	local root = New("Frame", {
		Size = UDim2.new(1, 0, 0, (cfg.Height or 160) + topOffset),
		BorderSizePixel = 0,
	}, self:_parent())
	bind(root, "BackgroundColor3", "Field")
	corner(root, 8)
	stroke(root, "Stroke", 1, 0.4)
	if cfg.Title then
		label(root, cfg.Title, 12, "SubText", Enum.Font.GothamBold, {
			Position = UDim2.fromOffset(10, 6),
			Size = UDim2.new(1, -20, 0, 14),
			AutomaticSize = Enum.AutomaticSize.None,
			TextWrapped = false,
		})
	end
	local scroll = New("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, topOffset),
		Size = UDim2.new(1, 0, 1, -topOffset),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
	}, root)
	bind(scroll, "ScrollBarImageColor3", "Stroke")
	padding(scroll, 8, 8, 4, 6)
	list(scroll, 2)
	local el = self:_add(root, cfg.Title or "console")
	el.Type = "Console"
	local lines, count, max = {}, 0, cfg.MaxLogs or 200
	function el:Log(msg)
		count += 1
		local l = label(scroll, os.date("[%H:%M:%S] ") .. tostring(msg), 11, "SubText", Enum.Font.Code, { LayoutOrder = count })
		table.insert(lines, l)
		if #lines > max then
			table.remove(lines, 1):Destroy()
		end
		task.defer(function()
			scroll.CanvasPosition = Vector2.new(0, scroll.AbsoluteCanvasSize.Y)
		end)
	end
	function el:Clear()
		for _, l in ipairs(lines) do
			l:Destroy()
		end
		table.clear(lines)
	end
	return el
end

function Container:AddCardGrid(cfg)
	local sorts = cfg.Sorts or {}
	local sortIdx, query, shown, token = 1, "", cfg.PageSize or 24, 0
	local cardHeight = cfg.CardHeight or 80
	local root = New("Frame", {
		Size = UDim2.new(1, 0, 0, (cfg.Height or 300) + 42),
		BorderSizePixel = 0,
	}, self:_parent())
	bind(root, "BackgroundColor3", "Field")
	corner(root, 8)
	stroke(root, "Stroke", 1, 0.45)
	local bar = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 0, 26),
	}, root)
	local sortWidth = #sorts > 0 and 112 or 0
	local box = fieldBox(bar, {
		Size = UDim2.new(1, -(sortWidth > 0 and sortWidth + 6 or 0), 1, 0),
		Text = "",
		PlaceholderText = cfg.SearchPlaceholder or "Search...",
	})
	local sortBtn
	if #sorts > 0 then
		sortBtn = New("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0, sortWidth, 1, 0),
			Text = sorts[1],
			TextSize = 11,
			Font = Enum.Font.GothamMedium,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, bar)
		bind(sortBtn, "BackgroundColor3", "Field")
		bind(sortBtn, "TextColor3", "Text")
		corner(sortBtn, 6)
		stroke(sortBtn, "Stroke", 1, 0.3)
	end
	local scroll = New("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 1, -42),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
	}, root)
	bind(scroll, "ScrollBarImageColor3", "Stroke")
	padding(scroll, 8, 8, 0, 8)
	list(scroll, 6)
	local status = label(scroll, "Loading...", 12, "SubText", Enum.Font.Gotham, { LayoutOrder = 0 })
	local el = self:_add(root, cfg.Title or "cards")
	el.Type = "CardGrid"

	local function clear()
		for _, c in ipairs(scroll:GetChildren()) do
			if c:IsA("Frame") or c:IsA("TextButton") then
				c:Destroy()
			end
		end
	end
	local function makeCard(item, order)
		local c = New("TextButton", {
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, cardHeight),
			LayoutOrder = order,
		}, scroll)
		bind(c, "BackgroundColor3", "Card")
		corner(c, 8)
		stroke(c, "Stroke", 1, 0.4)
		hover(c, c)
		icon(c, item.Icon or "server", 20, "Accent", { Position = UDim2.fromOffset(12, 12) })
		local block = New("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(42, 10),
			Size = UDim2.new(1, -86, 1, -20),
		}, c)
		list(block, 2)
		label(block, item.Title or "", 13, "Text", Enum.Font.GothamBold, { LayoutOrder = 1, TextWrapped = false })
		if item.Description then
			label(block, item.Description, 11, "SubText", Enum.Font.Gotham, { LayoutOrder = 2, TextWrapped = false })
		end
		if item.Byline then
			label(block, item.Byline, 10, "SubText", Enum.Font.Gotham, { LayoutOrder = 3, TextWrapped = false })
		end
		icon(c, item.ActionIcon or "chevron-right", 18, "Accent", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
		})
		c.MouseButton1Click:Connect(function()
			fire(item.Callback)
		end)
	end
	local function refresh()
		token += 1
		local mine = token
		status.Text = "Loading..."
		status.Visible = true
		task.spawn(function()
			local ok, items = pcall(cfg.Fetch, { Query = query, Sort = sorts[sortIdx], Page = 1 })
			if mine ~= token then
				return
			end
			clear()
			if not ok or type(items) ~= "table" or #items == 0 then
				status.Text = cfg.EmptyText or "Nothing found."
				status.Visible = true
				return
			end
			status.Visible = false
			for i, item in ipairs(items) do
				if i > shown then
					break
				end
				makeCard(item, i)
			end
			if #items > shown then
				local more = New("TextButton", {
					Text = "Show more",
					TextSize = 12,
					Font = Enum.Font.GothamMedium,
					AutoButtonColor = false,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 30),
					LayoutOrder = shown + 1,
				}, scroll)
				bind(more, "BackgroundColor3", "CardHover")
				bind(more, "TextColor3", "Text")
				corner(more, 8)
				more.MouseButton1Click:Connect(function()
					shown += cfg.PageSize or 24
					refresh()
				end)
			end
		end)
	end
	local debounce = 0
	box:GetPropertyChangedSignal("Text"):Connect(function()
		debounce += 1
		local mine = debounce
		task.delay(0.35, function()
			if mine == debounce and query ~= box.Text then
				query = box.Text
				shown = cfg.PageSize or 24
				refresh()
			end
		end)
	end)
	if sortBtn then
		sortBtn.MouseButton1Click:Connect(function()
			sortIdx = sortIdx % #sorts + 1
			sortBtn.Text = sorts[sortIdx]
			refresh()
		end)
	end
	el.Refresh = refresh
	refresh()
	return el
end

-- ============================== window ==============================

local Window = {}
Window.__index = Window

local TabClass = {}
TabClass.__index = TabClass

local function protectedGui(name, order)
	local gui = New("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = order or 50,
		IgnoreGuiInset = true,
	})
	local ok = pcall(function()
		gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	end)
	if not ok or not gui.Parent then
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
	return gui
end

function Library:CreateWindow(cfg)
	cfg = cfg or {}
	local self = setmetatable({ _tabs = {}, IsOpen = true, Library = Library }, Window)
	local tabW = cfg.TabWidth or 150
	local minSize = cfg.MinSize or Vector2.new(480, 360)
	self.Gui = protectedGui("VxezeHubUI", 50)
	self.TabWidth = tabW

	local main = New("CanvasGroup", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = cfg.Size or UDim2.fromOffset(640, 470),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, self.Gui)
	bind(main, "BackgroundColor3", "Background")
	main.BackgroundTransparency = Library.Glass and 0.06 or 0
	table.insert(Library._glass, main)
	corner(main, 12)
	stroke(main, "Stroke", 1, 0.2)
	local scale = New("UIScale", { Scale = 1 }, main)
	self.Main = main

	-- glass sheen (soft light from the top)
	local sheen = New("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.14) }),
		Enabled = Library.Glass,
	}, main)
	table.insert(Library._sheens, sheen)
	table.insert(Library._windows, self)

	-- auto fit: the window shrinks to the screen and never leaves it
	self._fit, self._pop, self._maximized = 1, 1, false
	local baseSize = cfg.Size or UDim2.fromOffset(640, 470)
	function self:_applyScale()
		scale.Scale = (self._maximized and 1 or self._fit) * self._pop
	end
	function self:_clamp(animated)
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local vp, size, pos = camera.ViewportSize, main.AbsoluteSize, main.AbsolutePosition
		local dx = math.clamp(pos.X, 6, math.max(6, vp.X - size.X - 6)) - pos.X
		local dy = math.clamp(pos.Y, 6, math.max(6, vp.Y - size.Y - 6)) - pos.Y
		if math.abs(dx) > 0.5 or math.abs(dy) > 0.5 then
			local goal = UDim2.new(main.Position.X.Scale, main.Position.X.Offset + dx, main.Position.Y.Scale, main.Position.Y.Offset + dy)
			if animated then
				tween(main, { Position = goal }, 0.2)
			else
				main.Position = goal
			end
		end
	end
	local function fitToScreen()
		local camera = workspace.CurrentCamera
		if not camera or not Library.AutoScale then
			self._fit = 1
		else
			local vp = camera.ViewportSize
			local w, h = math.max(baseSize.X.Offset, 1), math.max(baseSize.Y.Offset, 1)
			self._fit = math.clamp(math.min((vp.X - 24) / w, (vp.Y - 24) / h), 0.45, 1)
		end
		self:_applyScale()
		task.defer(function()
			if main.Parent then
				self:_clamp(true)
			end
		end)
	end
	self._fitToScreen = fitToScreen
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitToScreen)
	end
	fitToScreen()

	-- top bar
	local top = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48), Active = true }, main)
	label(top, cfg.Title or "Window", 14, "Text", Enum.Font.GothamBold, {
		Position = UDim2.fromOffset(18, 8),
		Size = UDim2.new(1, -220, 0, 18),
		AutomaticSize = Enum.AutomaticSize.None,
		TextWrapped = false,
	})
	local dot = New("Frame", {
		Position = UDim2.fromOffset(19, 30),
		Size = UDim2.fromOffset(5, 5),
		BorderSizePixel = 0,
	}, top)
	bind(dot, "BackgroundColor3", "Accent")
	corner(dot, 3)
	label(top, cfg.Subtitle or "", 11, "SubText", Enum.Font.Gotham, {
		Position = UDim2.fromOffset(30, 24),
		Size = UDim2.new(1, -240, 0, 16),
		AutomaticSize = Enum.AutomaticSize.None,
		TextWrapped = false,
		TextYAlignment = Enum.TextYAlignment.Center,
	})
	local topLine = New("Frame", { BorderSizePixel = 0, Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 0, 1) }, main)
	bind(topLine, "BackgroundColor3", "Stroke")
	topLine.BackgroundTransparency = 0.5

	local function barButton(iconName, index)
		local b = New("TextButton", {
			Text = "",
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -(14 + index * 32), 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BorderSizePixel = 0,
		}, top)
		bind(b, "BackgroundColor3", "Card")
		corner(b, 8)
		stroke(b, "Stroke", 1, 0.4)
		icon(b, iconName, 14, "SubText", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		hover(b, b)
		return b
	end
	local closeBtn, maxBtn, minBtn, searchBtn = barButton("x", 0), barButton("maximize", 1), barButton("minus", 2), barButton("search", 3)

	local searchBox = fieldBox(top, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(14 + 4 * 32), 0.5, 0),
		Size = UDim2.fromOffset(150, 26),
		Text = "",
		PlaceholderText = "Search...",
		Visible = false,
	})

	-- body
	local body = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 49),
		Size = UDim2.new(1, 0, 1, -49),
		ClipsDescendants = true,
	}, main)
	self.Body = body
	local sidebar = New("Frame", { BorderSizePixel = 0, Size = UDim2.new(0, tabW, 1, 0) }, body)
	bind(sidebar, "BackgroundColor3", "Sidebar")
	sidebar.BackgroundTransparency = Library.Glass and 0.45 or 0.1
	table.insert(Library._soft, { sidebar, 0.45, 0.1 })
	local tabList = New("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, -50),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
	}, sidebar)
	padding(tabList, 10, 10, 10, 6)
	list(tabList, 4)
	self.TabList = tabList
	local sideLine = New("Frame", { BorderSizePixel = 0, Position = UDim2.new(0, tabW, 0, 0), Size = UDim2.new(0, 1, 1, 0) }, body)
	bind(sideLine, "BackgroundColor3", "Stroke")
	sideLine.BackgroundTransparency = 0.5
	local content = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, tabW + 1, 0, 0),
		Size = UDim2.new(1, -(tabW + 1), 1, 0),
		ClipsDescendants = true,
	}, body)
	self.Content = content
	self.Sidebar = sidebar

	-- search
	searchBtn.MouseButton1Click:Connect(function()
		searchBox.Visible = not searchBox.Visible
		if searchBox.Visible then
			searchBox:CaptureFocus()
		else
			searchBox.Text = ""
		end
	end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self.Query = searchBox.Text
		if self.CurrentSub then
			self.CurrentSub:_filter(self.Query)
		end
	end)

	-- close / minimize / maximize
	closeBtn.MouseButton1Click:Connect(function()
		self:Close()
	end)
	local collapsed, maximized, prevSize, prevPos = false, false, nil, nil
	minBtn.MouseButton1Click:Connect(function()
		collapsed = not collapsed
		body.Visible = not collapsed
		if collapsed then
			prevSize = main.Size
			tween(main, { Size = UDim2.new(main.Size.X.Scale, main.Size.X.Offset, 0, 48) }, 0.18)
		else
			tween(main, { Size = prevSize or cfg.Size or UDim2.fromOffset(640, 470) }, 0.18)
		end
	end)
	maxBtn.MouseButton1Click:Connect(function()
		if collapsed then
			return
		end
		maximized = not maximized
		self._maximized = maximized
		self:_applyScale()
		if not maximized then
			task.delay(0.2, fitToScreen)
		end
		if maximized then
			prevSize, prevPos = main.Size, main.Position
			tween(main, { Size = UDim2.new(1, -24, 1, -24), Position = UDim2.fromScale(0.5, 0.5) }, 0.18)
		else
			tween(main, { Size = prevSize, Position = prevPos }, 0.18)
		end
	end)

	-- drag
	if cfg.Draggable ~= false then
		local dragging, dragStart, startPos = false, nil, nil
		top.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging, dragStart, startPos = true, input.Position, main.Position
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if
				dragging
				and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
			then
				local d = input.Position - dragStart
				main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if dragging then
					dragging = false
					self:_clamp(true)
				end
			end
		end)
	end

	-- resize
	if cfg.Resizable then
		local grip = New("TextButton", {
			Text = "",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(1, 1),
			Size = UDim2.fromOffset(20, 20),
			ZIndex = 20,
		}, main)
		icon(grip, "grip", 12, "SubText", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4) })
		local resizing, startMouse, startSize = false, nil, nil
		grip.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				resizing, startMouse, startSize = true, input.Position, main.AbsoluteSize
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if
				resizing
				and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
			then
				local d = input.Position - startMouse
				main.Size = UDim2.fromOffset(math.max(minSize.X, startSize.X + d.X), math.max(minSize.Y, startSize.Y + d.Y))
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				resizing = false
			end
		end)
	end

	-- blur
	local blur
	if cfg.UseBlur then
		blur = New("BlurEffect", { Name = "VxezeBlur", Size = 0 }, Lighting)
	end
	function self:_blur(on)
		if blur then
			tween(blur, { Size = on and 12 or 0 }, 0.2)
		end
	end
	self._scale = scale
	self:_blur(true)
	return self
end

local function popTo(window, from, to, duration, style, done)
	local value = Instance.new("NumberValue")
	value.Value = from
	value.Changed:Connect(function(v)
		window._pop = v
		window:_applyScale()
	end)
	local t = tween(value, { Value = to }, duration, style or Enum.EasingStyle.Quad)
	t.Completed:Connect(function()
		value:Destroy()
		if done then
			done()
		end
	end)
end

function Window:Open()
	self._token = (self._token or 0) + 1
	self.Main.Visible = true
	self.IsOpen = true
	self.Main.GroupTransparency = 1
	tween(self.Main, { GroupTransparency = 0 }, 0.22)
	popTo(self, 0.92, 1, 0.28, Enum.EasingStyle.Back)
	self:_blur(true)
end

function Window:Close()
	self._token = (self._token or 0) + 1
	local mine = self._token
	self.IsOpen = false
	tween(self.Main, { GroupTransparency = 1 }, 0.16)
	popTo(self, 1, 0.94, 0.16, Enum.EasingStyle.Quad, function()
		if self._token == mine then
			self.Main.Visible = false
			self._pop = 1
			self:_applyScale()
		end
	end)
	self:_blur(false)
end

function Window:ToggleVisibility()
	if self.IsOpen then
		self:Close()
	else
		self:Open()
	end
end

function Window:AddTabLine()
	local f = New("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1), LayoutOrder = nextOrder() }, self.TabList)
	bind(f, "BackgroundColor3", "Stroke")
	f.BackgroundTransparency = 0.5
end

function Window:AddTab(cfg)
	local window = self
	local tab = setmetatable({ Window = self, Name = cfg.Name, SubTabs = {}, Selected = false }, TabClass)

	local btn = New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 36),
		LayoutOrder = nextOrder(),
	}, self.TabList)
	corner(btn, 8)
	local btnStroke = New("UIStroke", { Thickness = 1, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
	local indicator = New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(3, 0),
		BorderSizePixel = 0,
	}, btn)
	bind(indicator, "BackgroundColor3", "Accent")
	corner(indicator, 2)
	local ic = icon(btn, cfg.Icon, 18, false, { Position = UDim2.fromOffset(10, 9) })
	local lbl = label(btn, cfg.Name, 13, false, Enum.Font.GothamMedium, {
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(1, -44, 1, 0),
		AutomaticSize = Enum.AutomaticSize.None,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	function tab:_visual()
		local sel = self.Selected
		local t = Library.Theme
		tween(btn, { BackgroundColor3 = t.Card, BackgroundTransparency = sel and 0 or 1 }, 0.15)
		btnStroke.Color = t.Stroke
		tween(btnStroke, { Transparency = sel and 0.2 or 1 }, 0.15)
		tween(indicator, { Size = UDim2.fromOffset(3, sel and 18 or 0) }, 0.2, Enum.EasingStyle.Back)
		lbl.TextColor3 = sel and t.Text or t.SubText
		ic.ImageColor3 = sel and t.Accent or t.SubText
	end
	btn.BackgroundTransparency = 1
	table.insert(Library._renders, function()
		tab:_visual()
	end)
	tab:_visual()

	local page = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, self.Content)
	local bar = New("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 44),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 0,
		Visible = false,
	}, page)
	padding(bar, 10, 10, 8, 4)
	list(bar, 6, Enum.FillDirection.Horizontal)
	local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, page)
	tab.Button, tab.Page, tab.Bar, tab.Holder = btn, page, bar, holder

	btn.MouseButton1Click:Connect(function()
		window:_selectTab(tab)
	end)
	table.insert(self._tabs, tab)
	return tab
end

function Window:_selectTab(tab)
	for _, t in ipairs(self._tabs) do
		t.Selected = t == tab
		t.Page.Visible = t == tab
		t:_visual()
	end
	self.CurrentTab = tab
	local sub = tab.Active or tab.SubTabs[1]
	if sub then
		sub:_select(true)
	end
end

function Window:SelectTab(n)
	local tab = self._tabs[n]
	if tab then
		self:_selectTab(tab)
	end
end

function TabClass:_layout()
	local multi = #self.SubTabs > 1
	self.Bar.Visible = multi
	self.Holder.Position = UDim2.fromOffset(0, multi and 44 or 0)
	self.Holder.Size = UDim2.new(1, 0, 1, multi and -44 or 0)
end

function TabClass:AddSubTab(cfg)
	local tab = self
	local scroll = New("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		Visible = false,
	}, self.Holder)
	bind(scroll, "ScrollBarImageColor3", "Stroke")
	padding(scroll, 12, 12, 10, 14)
	list(scroll, 8)
	local sub = newContainer(scroll)
	sub.Name, sub.Tab, sub.Page = cfg.Name, self, scroll

	local btn = New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = nextOrder(),
	}, self.Bar)
	corner(btn, 8)
	local btnStroke = New("UIStroke", { Thickness = 1, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
	padding(btn, 12, 12, 0, 0)
	list(btn, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	local ic = icon(btn, cfg.Icon, 14, false, { LayoutOrder = 1 })
	local lbl = label(btn, cfg.Name, 12, false, Enum.Font.GothamMedium, {
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		TextWrapped = false,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
	})
	sub.Selected = false
	function sub:_visual()
		local t = Library.Theme
		btn.BackgroundColor3 = t.Card
		btn.BackgroundTransparency = self.Selected and 0 or 1
		btnStroke.Color = t.Stroke
		btnStroke.Transparency = self.Selected and 0.2 or 1
		lbl.TextColor3 = self.Selected and t.Text or t.SubText
		ic.ImageColor3 = self.Selected and t.Accent or t.SubText
	end
	table.insert(Library._renders, function()
		sub:_visual()
	end)
	sub:_visual()

	-- the hub connects to Button.MouseButton1Click to build the page lazily
	sub.Button = { MouseButton1Click = NewSignal(), Instance = btn }
	function sub:_select(fireSignal)
		for _, s in ipairs(tab.SubTabs) do
			s.Selected = s == self
			s.Page.Visible = s == self
			s:_visual()
		end
		tab.Active = self
		tab.Window.CurrentSub = self
		self.Page.Position = UDim2.fromOffset(0, 14)
		tween(self.Page, { Position = UDim2.fromOffset(0, 0) }, 0.22, Enum.EasingStyle.Quad)
		self:_filter(tab.Window.Query or "")
		if fireSignal then
			self.Button.MouseButton1Click.Fire()
		end
	end
	btn.MouseButton1Click:Connect(function()
		sub:_select(true)
	end)

	table.insert(self.SubTabs, sub)
	self:_layout()
	return sub
end

function Window:AddPanelTab(cfg)
	local overlay = New("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 10,
		Active = true,
	}, self.Body)
	bind(overlay, "BackgroundColor3", "Background")
	local head = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44), ZIndex = 10 }, overlay)
	icon(head, cfg.Icon, 18, "Accent", { Position = UDim2.fromOffset(16, 13), ZIndex = 10 })
	label(head, cfg.Name or "Panel", 14, "Text", Enum.Font.GothamBold, {
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -90, 1, 0),
		AutomaticSize = Enum.AutomaticSize.None,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = false,
		ZIndex = 10,
	})
	local close = New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(26, 26),
		BorderSizePixel = 0,
		ZIndex = 11,
	}, head)
	bind(close, "BackgroundColor3", "Card")
	corner(close, 8)
	icon(close, "x", 14, "SubText", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 12 })
	local scroll = New("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 1, -44),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ZIndex = 10,
	}, overlay)
	bind(scroll, "ScrollBarImageColor3", "Stroke")
	padding(scroll, 14, 14, 6, 14)
	list(scroll, 8)
	local panel = { Tab = newContainer(scroll), Name = cfg.Name }
	panel.Open = function()
		overlay.Visible = true
	end
	panel.Close = function()
		overlay.Visible = false
	end
	close.MouseButton1Click:Connect(panel.Close)
	return panel
end

function Window:AddDefaultCreditsPanel(cfg)
	cfg = cfg or {}
	local panel = self:AddPanelTab({ Name = cfg.Title or "Credits", Icon = "heart" })
	panel.Tab:AddSection(cfg.Title or "Credits", "heart")
	for _, c in ipairs(cfg.Credits or {}) do
		panel.Tab:AddParagraph({ Title = c.Name, Text = c.Text, Image = c.Image })
	end
	local btn = New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -10),
		Size = UDim2.fromOffset(34, 34),
		BorderSizePixel = 0,
	}, self.Sidebar)
	bind(btn, "BackgroundColor3", "Card")
	corner(btn, 8)
	stroke(btn, "Stroke", 1, 0.4)
	icon(btn, "heart", 16, "Accent", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	hover(btn, btn)
	btn.MouseButton1Click:Connect(panel.Open)
	return panel
end

-- ============================== notifications / confirm ==============================

local NotifyColors = {
	info = Color3.fromRGB(90, 160, 255),
	success = Color3.fromRGB(80, 210, 120),
	warning = Color3.fromRGB(255, 190, 70),
	error = Color3.fromRGB(255, 90, 90),
	start = Color3.fromRGB(80, 210, 120),
	stop = Color3.fromRGB(255, 120, 120),
	found = Color3.fromRGB(180, 130, 255),
	reward = Color3.fromRGB(255, 215, 90),
	travel = Color3.fromRGB(90, 200, 230),
}
local NotifyIcons = {
	info = "info",
	success = "circle-check",
	warning = "clock",
	error = "circle-x",
	start = "play",
	stop = "square",
	found = "search",
	reward = "gift",
	travel = "map-pin",
}
local NotifyHolder

local function notifyHolder()
	if NotifyHolder and NotifyHolder.Parent then
		return NotifyHolder
	end
	local gui = protectedGui("VxezeHubNotify", 999)
	local camera = workspace.CurrentCamera
	local function holderWidth()
		local vp = camera and camera.ViewportSize.X or 800
		return math.clamp(vp - 32, 220, 320)
	end
	NotifyHolder = New("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(holderWidth(), 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, gui)
	list(NotifyHolder, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if NotifyHolder and NotifyHolder.Parent then
				NotifyHolder.Size = UDim2.fromOffset(holderWidth(), 0)
			end
		end)
	end
	return NotifyHolder
end

function Library:Notify(cfg)
	cfg = cfg or {}
	local kind = NotifyColors[cfg.Type] and cfg.Type or "info"
	local color = NotifyColors[kind]
	local duration = tonumber(cfg.Duration) or 4
	local slot = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(),
	}, notifyHolder())

	-- the toast is a CanvasGroup so the whole card fades together
	local toast = New("CanvasGroup", {
		Position = UDim2.fromOffset(46, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		GroupTransparency = 1,
	}, slot)
	bind(toast, "BackgroundColor3", "Card")
	toast.BackgroundTransparency = Library.Glass and 0.08 or 0
	table.insert(Library._glass, toast)
	corner(toast, 12)
	stroke(toast, "Stroke", 1, 0.25)

	-- icon in a tinted rounded square (like the reference)
	local iconBox = New("Frame", {
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
	}, toast)
	corner(iconBox, 9)
	local iconStroke = New("UIStroke", { Color = color, Thickness = 1, Transparency = 0.55 }, iconBox)
	local toastIcon = icon(iconBox, cfg.Icon or NotifyIcons[kind], 18, false, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
	})
	toastIcon.ImageColor3 = color

	local block = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(58, 0),
		Size = UDim2.new(1, -92, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, toast)
	padding(block, 0, 0, 12, 16)
	list(block, 2)
	label(block, cfg.Title or "", 13, "Text", Enum.Font.GothamBold, { LayoutOrder = 1 })
	local contentText = cfg.Content or cfg.Text or cfg.Description
	if contentText and contentText ~= "" then
		label(block, contentText, 12, "SubText", Enum.Font.Gotham, { LayoutOrder = 2 })
	end
	if cfg.SubContent and cfg.SubContent ~= "" then
		label(block, cfg.SubContent, 11, "SubText", Enum.Font.Gotham, { LayoutOrder = 3 })
	end

	local closeBtn = New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 8),
		Size = UDim2.fromOffset(22, 22),
		ZIndex = 5,
	}, toast)
	icon(closeBtn, "x", 14, "SubText", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 5 })

	local progress = New("Frame", {
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 2),
		ZIndex = 4,
	}, toast)

	local closed = false
	local function dismiss()
		if closed or not slot.Parent then
			return
		end
		closed = true
		tween(toast, { GroupTransparency = 1, Position = UDim2.fromOffset(46, 0) }, 0.2)
		task.wait(0.2)
		if slot.Parent then
			-- collapse the gap smoothly so the other toasts slide into place
			slot.AutomaticSize = Enum.AutomaticSize.None
			slot.Size = UDim2.new(1, 0, 0, toast.AbsoluteSize.Y)
			tween(slot, { Size = UDim2.new(1, 0, 0, 0) }, 0.18)
			task.wait(0.2)
			slot:Destroy()
		end
	end
	closeBtn.MouseButton1Click:Connect(function()
		task.spawn(dismiss)
	end)

	tween(toast, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, 0.28, Enum.EasingStyle.Back)
	task.defer(function()
		if progress.Parent then
			tween(progress, { Size = UDim2.new(0, 0, 0, 2) }, duration, Enum.EasingStyle.Linear)
		end
	end)
	task.delay(duration, dismiss)
end

function Library:Confirm(cfg)
	cfg = cfg or {}
	local parent = cfg.Window and cfg.Window.Main
	if not parent then
		parent = protectedGui("VxezeHubConfirm", 998)
	end
	local overlay = New("Frame", {
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 100,
		Active = true,
	}, parent)
	overlay.BackgroundTransparency = 1
	tween(overlay, { BackgroundTransparency = 0.45 }, 0.18)
	local dialog = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(290, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ZIndex = 101,
	}, overlay)
	bind(dialog, "BackgroundColor3", "Card")
	local dialogScale = New("UIScale", { Scale = 0.9 }, dialog)
	tween(dialogScale, { Scale = 1 }, 0.22, Enum.EasingStyle.Back)
	corner(dialog, 12)
	stroke(dialog, "Stroke", 1, 0.2)
	padding(dialog, 16, 16, 16, 16)
	list(dialog, 10)
	label(dialog, cfg.Title or "Confirm", 14, "Text", Enum.Font.GothamBold, { LayoutOrder = 1, ZIndex = 101 })
	label(dialog, cfg.Text or "", 12, "SubText", Enum.Font.Gotham, { LayoutOrder = 2, ZIndex = 101 })
	local row = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 3, ZIndex = 101 }, dialog)
	local function finish(result)
		overlay:Destroy()
		fire(cfg.Callback, result)
	end
	local function button(text, side, accent)
		local b = New("TextButton", {
			Text = text,
			TextSize = 12,
			Font = Enum.Font.GothamBold,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(side, 0),
			Position = UDim2.fromScale(side, 0),
			Size = UDim2.new(0.5, -4, 1, 0),
			ZIndex = 102,
		}, row)
		bind(b, "BackgroundColor3", accent and "Accent" or "CardHover")
		bind(b, "TextColor3", accent and "AccentText" or "Text")
		corner(b, 8)
		return b
	end
	button(cfg.CancelText or "Cancel", 0, false).MouseButton1Click:Connect(function()
		finish(false)
	end)
	button(cfg.ConfirmText or "Confirm", 1, true).MouseButton1Click:Connect(function()
		finish(true)
	end)
end

-- ============================== configs ==============================

local function ser(v)
	if typeof(v) == "EnumItem" then
		return { __enum = tostring(v) }
	end
	if type(v) == "table" then
		local t = {}
		for k, x in pairs(v) do
			t[tostring(k)] = ser(x)
		end
		return t
	end
	return v
end

local function deser(v)
	if type(v) == "table" then
		if v.__enum then
			local ok, item = pcall(function()
				local parts = string.split(v.__enum, ".")
				return Enum[parts[2]][parts[3]]
			end)
			return ok and item or nil
		end
		local t = {}
		for k, x in pairs(v) do
			t[k] = deser(x)
		end
		return t
	end
	return v
end

local function configPath(name)
	return Library.ConfigFolder .. "/" .. (tostring(name):gsub("[^%w%-_ ]", "")) .. ".json"
end

local function ensureFolder()
	if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
		return
	end
	local root = string.match(Library.ConfigFolder, "^[^/]+")
	if not isfolder(root) then
		makefolder(root)
	end
	if not isfolder(Library.ConfigFolder) then
		makefolder(Library.ConfigFolder)
	end
end

function Library:ListConfigs()
	local out = {}
	if type(listfiles) == "function" and type(isfolder) == "function" and isfolder(self.ConfigFolder) then
		for _, path in ipairs(listfiles(self.ConfigFolder)) do
			local name = string.match(path, "([^/\\]+)%.json$")
			if name then
				table.insert(out, name)
			end
		end
	end
	table.sort(out)
	return out
end

function Library:SaveConfig(name)
	if type(writefile) ~= "function" then
		return false, "writefile is not available"
	end
	local data = {}
	for flag, el in pairs(self.Flags) do
		if el.Value ~= nil then
			data[flag] = ser(el.Value)
		end
	end
	local ok, err = pcall(function()
		ensureFolder()
		writefile(configPath(name), HttpService:JSONEncode(data))
	end)
	return ok, err
end

function Library:LoadConfig(name)
	if type(readfile) ~= "function" or type(isfile) ~= "function" then
		return false, "readfile is not available"
	end
	local path = configPath(name)
	if not isfile(path) then
		return false, "config not found"
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(path))
	end)
	if not ok or type(data) ~= "table" then
		return false, "invalid config file"
	end
	for flag, value in pairs(data) do
		local el = self.Flags[flag]
		if el and el.Set then
			pcall(function()
				el:Set(deser(value))
			end)
		end
	end
	return true
end

function Library:DeleteConfig(name)
	if type(delfile) == "function" and type(isfile) == "function" and isfile(configPath(name)) then
		pcall(delfile, configPath(name))
		return true
	end
	return false
end

return Library
