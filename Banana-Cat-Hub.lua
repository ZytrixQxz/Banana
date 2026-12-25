-- ===== Banana Key System (the key is never shown on screen) =====
-- The server checks the key. The script only sends the SHA-256 hash of "UserId:key".
do
	-- Bot URL. The key is checked on the server.
	local BANANA_KEY_API = "https://banana-keys.v9967109.workers.dev"
	local Players = game:GetService("Players")
	local TweenService = game:GetService("TweenService")
	if not game:IsLoaded() then game.Loaded:Wait() end
	local lp = Players.LocalPlayer
	while not lp do task.wait() lp = Players.LocalPlayer end
	-- Old loadstring (no key): kick before loading anything
	local givenKey = getgenv and getgenv().Key
	if type(givenKey) ~= "string" or not string.match(givenKey, "%S") then
		local DISCORD = "https://discord.gg/Hun9FvQsAj"
		if setclipboard then pcall(setclipboard, DISCORD) end
		lp:Kick("\nThis is the old loadstring without a Key.\nJoin our Discord to get your Key and the new script:\n" .. DISCORD)
		return
	end
local function SHA256(msg)
	local band, bxor, bnot, rrot, rsh = bit32.band, bit32.bxor, bit32.bnot, bit32.rrotate, bit32.rshift
	local K = {
		0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
		0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
		0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
		0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2,
	}
	local H = {0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19}
	local len = #msg
	msg = msg .. "\128" .. string.rep("\0", (55 - len) % 64)
	msg = msg .. string.char(0, 0, 0, 0, band(rsh(len * 8, 24), 255), band(rsh(len * 8, 16), 255), band(rsh(len * 8, 8), 255), band(len * 8, 255))
	for chunk = 1, #msg, 64 do
		local w = {}
		for i = 0, 15 do
			local a, b, c, d = string.byte(msg, chunk + i * 4, chunk + i * 4 + 3)
			w[i] = a * 16777216 + b * 65536 + c * 256 + d
		end
		for i = 16, 63 do
			local s0 = bxor(rrot(w[i-15], 7), rrot(w[i-15], 18), rsh(w[i-15], 3))
			local s1 = bxor(rrot(w[i-2], 17), rrot(w[i-2], 19), rsh(w[i-2], 10))
			w[i] = (w[i-16] + s0 + w[i-7] + s1) % 4294967296
		end
		local a, b, c, d, e, f, g, h = H[1], H[2], H[3], H[4], H[5], H[6], H[7], H[8]
		for i = 0, 63 do
			local S1 = bxor(rrot(e, 6), rrot(e, 11), rrot(e, 25))
			local ch = bxor(band(e, f), band(bnot(e), g))
			local t1 = (h + S1 + ch + K[i + 1] + w[i]) % 4294967296
			local S0 = bxor(rrot(a, 2), rrot(a, 13), rrot(a, 22))
			local maj = bxor(band(a, b), band(a, c), band(b, c))
			local t2 = (S0 + maj) % 4294967296
			h, g, f, e, d, c, b, a = g, f, e, (d + t1) % 4294967296, c, b, a, (t1 + t2) % 4294967296
		end
		H[1], H[2], H[3], H[4] = (H[1] + a) % 4294967296, (H[2] + b) % 4294967296, (H[3] + c) % 4294967296, (H[4] + d) % 4294967296
		H[5], H[6], H[7], H[8] = (H[5] + e) % 4294967296, (H[6] + f) % 4294967296, (H[7] + g) % 4294967296, (H[8] + h) % 4294967296
	end
	local out = {}
	for i = 1, 8 do out[i] = string.format("%08x", H[i]) end
	return table.concat(out)
end

	local function keyHash(uid, key) return SHA256(tostring(uid) .. ":" .. key) end
	local function remoteOk(h)
		local okR, res = pcall(function()
			return game:HttpGet(BANANA_KEY_API .. "/check?uid=" .. tostring(lp.UserId) .. "&h=" .. h)
		end)
		return okR and type(res) == "string" and string.sub(res, 1, 2) == "OK"
	end
	-- Saved hash (not the key): only valid on the same account (checked by UserId)
	local savedHash
	pcall(function() if readfile and isfile and isfile("BananaCatHubKey.txt") then savedHash = string.gsub(readfile("BananaCatHubKey.txt"), "%s", "") end end)
	-- Key passed by loadstring: getgenv().Key = "BANANA-XXXXX-XXXXX-XXXXX-XXXXX" (skips the key screen)
	local preKey = getgenv and getgenv().Key
	local preOk = false
	if type(preKey) == "string" and preKey ~= "" then
		local entered = string.gsub(preKey, "%s", "")
		local h = keyHash(lp.UserId, entered)
		if remoteOk(h) then
			preOk = true
			pcall(function() if writefile then writefile("BananaCatHubKey.txt", h) end end)
		else
			lp:Kick("Banana Cat Hub: invalid key. A key only works on the Roblox account it was created for.")
			while true do task.wait(1) end
		end
	elseif savedHash and savedHash ~= "" and remoteOk(savedHash) then
		preOk = true
	end
	local function showKeyUI()
	local AMBER, GRAY = Color3.fromRGB(246, 180, 80), Color3.fromRGB(130, 135, 150)
	local gui = Instance.new("ScreenGui")
	gui.Name = "BananaKeyUI" gui.ResetOnSpawn = false gui.IgnoreGuiInset = true gui.DisplayOrder = 2147483647
	if not pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end) or not gui.Parent then gui.Parent = lp:WaitForChild("PlayerGui") end
	local function new(c, p, parent) local o = Instance.new(c) for k, v in pairs(p) do o[k] = v end o.Parent = parent return o end
	local shade = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 1, BorderSizePixel = 0 }, gui)
	local card = new("CanvasGroup", { AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0.5,0.5), Size = UDim2.new(0,520,0,290), BackgroundColor3 = Color3.fromRGB(5,6,10), BorderSizePixel = 0, GroupTransparency = 1 }, shade)
	new("UICorner", { CornerRadius = UDim.new(0,28) }, card)
	local stroke = new("UIStroke", { Color = Color3.new(1,1,1), Thickness = 2 }, card)
	local grad = new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(248,170,60)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(40,34,24)), ColorSequenceKeypoint.new(1, Color3.fromRGB(248,170,60)) }) }, stroke)
	local scale = new("UIScale", { Scale = 0.85 }, card)
	local function lbl(t, pos, size, ts, col, bold) return new("TextLabel", { Text = t, Position = pos, Size = size, BackgroundTransparency = 1, Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium, TextSize = ts, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Left }, card) end
	lbl("Banana Cat Hub", UDim2.new(0,32,0,26), UDim2.new(0,400,0,32), 24, Color3.new(1,1,1), true)
	lbl("KEY SYSTEM", UDim2.new(0,33,0,60), UDim2.new(0,300,0,20), 13, GRAY)
	local status = lbl("Enter the key you received:", UDim2.new(0,32,0,104), UDim2.new(0,450,0,20), 14, GRAY)
	local input = new("TextBox", { Text = "", PlaceholderText = "Paste your key here", Position = UDim2.new(0,32,0,136), Size = UDim2.new(0,456,0,48), BackgroundColor3 = Color3.fromRGB(18,19,26), BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = Color3.new(1,1,1), PlaceholderColor3 = GRAY, ClearTextOnFocus = false }, card)
	new("UICorner", { CornerRadius = UDim.new(0,12) }, input)
	local verifyBtn = new("TextButton", { Text = "Verify Key", Position = UDim2.new(0,32,0,208), Size = UDim2.new(0,456,0,50), BackgroundColor3 = Color3.fromRGB(240,135,55), BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.new(1,1,1), AutoButtonColor = false }, card)
	new("UICorner", { CornerRadius = UDim.new(0,14) }, verifyBtn)
	-- entrance animation + rotating border
	TweenService:Create(shade, TweenInfo.new(0.4), { BackgroundTransparency = 0.45 }):Play()
	TweenService:Create(card, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { GroupTransparency = 0 }):Play()
	TweenService:Create(scale, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.spawn(function() while gui.Parent do grad.Rotation = (grad.Rotation + 1.6) % 360 task.wait(0.03) end end)
	local done = false
	local function finish()
		status.Text = "Key verified! Loading..."
		status.TextColor3 = Color3.fromRGB(120,230,160)
		task.wait(0.6)
		TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), { GroupTransparency = 1 }):Play()
		TweenService:Create(scale, TweenInfo.new(0.35), { Scale = 0.85 }):Play()
		TweenService:Create(shade, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
		task.wait(0.4)
		gui:Destroy()
		done = true
	end
	verifyBtn.MouseButton1Click:Connect(function()
		local entered = string.gsub(input.Text, "%s", "")
		input.Text = ""
		local h = entered ~= "" and keyHash(lp.UserId, entered)
		if h and remoteOk(h) then
			pcall(function() if writefile then writefile("BananaCatHubKey.txt", h) end end)
			finish()
		else
			lp:Kick("Banana Cat Hub: invalid key. A key only works on the Roblox account it was created for.")
		end
	end)
	if savedHash and savedHash ~= "" and remoteOk(savedHash) then
		input.PlaceholderText = "Saved key found"
		status.Text = "Saved key found!"
		task.spawn(finish)
	elseif savedHash and savedHash ~= "" then
		pcall(function() if delfile then delfile("BananaCatHubKey.txt") end end)
	end
	while not done do task.wait(0.1) end
	end
	if not preOk then showKeyUI() end
end

-- ===== Banana Cat Hub interface =====
-- ===== Banana Verifying: game check screen (runs BEFORE the Banana Loading UI Progress) =====
-- It does not check any key/ID: it only verifies the game parameters (Blox Fruits place, character, player data,
-- remotes, world and interface). If something is wrong it shows the error and stops the hub.
do
	local Players = game:GetService("Players")
	local TweenService = game:GetService("TweenService")
	if not game:IsLoaded() then game.Loaded:Wait() end
	local lp = Players.LocalPlayer
	while not lp do task.wait() lp = Players.LocalPlayer end

	local AMBER, RED, GREEN = Color3.fromRGB(246, 180, 80), Color3.fromRGB(240, 128, 120), Color3.fromRGB(120, 230, 160)
	local GRAY = Color3.fromRGB(130, 135, 150)

	local gui = Instance.new("ScreenGui")
	gui.Name = "BananaGameCheckUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 2147483647
	local okParent = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not okParent or not gui.Parent then gui.Parent = lp:WaitForChild("PlayerGui") end

	local function new(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end
	local function round(o, r) return new("UICorner", { CornerRadius = r }, o) end
	local function label(props, parent)
		props.BackgroundTransparency = 1
		props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
		return new("TextLabel", props, parent)
	end

	local shade = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0 }, gui)
	local card = new("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 640, 0, 400),
		BackgroundColor3 = Color3.fromRGB(5, 6, 10), BorderSizePixel = 0,
	}, shade)
	round(card, UDim.new(0, 36))
	local cardStroke = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }, card)
	local strokeGrad = new("UIGradient", { Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(248, 170, 60)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(40, 34, 24)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(248, 170, 60)),
	}) }, cardStroke)
	local scale = new("UIScale", {}, card)
	pcall(function()
		local vp = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.clamp(math.min(vp.X / 700, vp.Y / 440), 0.55, 1.1)
	end)

	-- header: icon, title, subtitle, status badge
	local icon = new("Frame", { Position = UDim2.new(0, 24, 0, 22), Size = UDim2.new(0, 56, 0, 56), BackgroundColor3 = Color3.fromRGB(240, 135, 55), BorderSizePixel = 0 }, card)
	round(icon, UDim.new(0, 15))
	new("UIGradient", { Rotation = 45, Color = ColorSequence.new(Color3.fromRGB(248, 170, 60), Color3.fromRGB(236, 112, 52)) }, icon)
	label({ Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, TextSize = 28, TextColor3 = Color3.new(1, 1, 1), Text = "C", TextXAlignment = Enum.TextXAlignment.Center }, icon)
	local titleLbl = label({ Position = UDim2.new(0, 96, 0, 22), Size = UDim2.new(0, 400, 0, 30), Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = Color3.new(1, 1, 1), Text = "Choi Hub" }, card)
	label({ Position = UDim2.new(0, 97, 0, 54), Size = UDim2.new(0, 300, 0, 20), Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = GRAY, Text = "GAME CHECK v5" }, card)
	local badge = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 26), Size = UDim2.new(0, 128, 0, 38), BackgroundColor3 = Color3.fromRGB(33, 28, 14), BorderSizePixel = 0 }, card)
	round(badge, UDim.new(1, 0))
	local badgeStroke = new("UIStroke", { Color = Color3.fromRGB(110, 86, 36), Thickness = 1.5 }, badge)
	local badgeText = label({ Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = AMBER, Text = "LOADING", TextXAlignment = Enum.TextXAlignment.Center }, badge)
	new("Frame", { Position = UDim2.new(0, 24, 0, 92), Size = UDim2.new(1, -48, 0, 1), BackgroundColor3 = Color3.fromRGB(34, 36, 44), BorderSizePixel = 0 }, card)

	-- status line + percent + gradient bar
	local statusLbl = label({ Position = UDim2.new(0, 24, 0, 106), Size = UDim2.new(1, -120, 0, 28), Font = Enum.Font.GothamMedium, TextSize = 19, TextColor3 = AMBER, Text = "Starting game check..." }, card)
	local pctLbl = label({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 106), Size = UDim2.new(0, 80, 0, 28), Font = Enum.Font.GothamBold, TextSize = 17, TextColor3 = AMBER, Text = "0%", TextXAlignment = Enum.TextXAlignment.Right }, card)
	local track = new("Frame", { Position = UDim2.new(0, 24, 0, 146), Size = UDim2.new(1, -48, 0, 9), BackgroundColor3 = Color3.fromRGB(28, 29, 36), BorderSizePixel = 0 }, card)
	round(track, UDim.new(1, 0))
	local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, track)
	round(fill, UDim.new(1, 0))
	new("UIGradient", { Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(240, 120, 50)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(246, 180, 80)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(160, 112, 88)),
	}) }, fill)

	-- live activity box
	local box = new("Frame", { Position = UDim2.new(0, 24, 0, 174), Size = UDim2.new(1, -48, 0, 172), BackgroundColor3 = Color3.fromRGB(6, 7, 12), BorderSizePixel = 0, ClipsDescendants = true }, card)
	round(box, UDim.new(0, 18))
	new("UIStroke", { Color = Color3.fromRGB(30, 32, 40), Thickness = 1.5 }, box)
	label({ Position = UDim2.new(0, 18, 0, 12), Size = UDim2.new(0, 200, 0, 18), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = GRAY, Text = "LIVE ACTIVITY" }, box)
	local list = new("Frame", { Position = UDim2.new(0, 18, 0, 36), Size = UDim2.new(1, -36, 1, -46), BackgroundTransparency = 1 }, box)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 6) }, list)

	-- footer
	local footDot = new("Frame", { Position = UDim2.new(0, 26, 0, 364), Size = UDim2.new(0, 12, 0, 12), BackgroundColor3 = AMBER, BorderSizePixel = 0 }, card)
	round(footDot, UDim.new(1, 0))
	local footLbl = label({ Position = UDim2.new(0, 48, 0, 358), Size = UDim2.new(1, -72, 0, 24), Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = GRAY, Text = "Starting game check" }, card)

	-- ===== visual polish: entrada suave, borda girando, brilho no icone, pulso no ponto e brilho na barra =====
	do
		local baseScale = scale.Scale
		scale.Scale = baseScale * 0.92
		card.GroupTransparency = 1
		pcall(function()
			local ti = TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			TweenService:Create(scale, ti, { Scale = baseScale }):Play()
			TweenService:Create(card, TweenInfo.new(0.4), { GroupTransparency = 0 }):Play()
		end)
		local iconGlow = new("UIStroke", { Color = Color3.fromRGB(248, 170, 60), Thickness = 3, Transparency = 0.5 }, icon)
		fill.ClipsDescendants = true
		local shine = new("Frame", { Size = UDim2.new(0.3, 0, 1, 0), Position = UDim2.new(-0.3, 0, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, fill)
		new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 1) }) }, shine)
		task.spawn(function()
			while gui.Parent do
				strokeGrad.Rotation = (strokeGrad.Rotation + 1.6) % 360
				task.wait(0.03)
			end
		end)
		task.spawn(function()
			local ti = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			while gui.Parent do
				pcall(function()
					TweenService:Create(iconGlow, ti, { Transparency = 0.05 }):Play()
					TweenService:Create(footDot, ti, { Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, 24, 0, 362) }):Play()
				end)
				task.wait(0.8)
				pcall(function()
					TweenService:Create(iconGlow, ti, { Transparency = 0.7 }):Play()
					TweenService:Create(footDot, ti, { Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(0, 27, 0, 365) }):Play()
				end)
				task.wait(0.8)
			end
		end)
		task.spawn(function()
			while gui.Parent do
				shine.Position = UDim2.new(-0.3, 0, 0, 0)
				pcall(function() TweenService:Create(shine, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(1, 0, 0, 0) }):Play() end)
				task.wait(1.5)
			end
		end)
	end

	-- ===== EXTRA: particulas, glow, orbita no icone, scanner, contador suave, titulo brilhando, efeito de sucesso =====
	local targetPct, shownPct = 0, 0
	local gcSuccess, gcFail = function() end, function() end
	do
		local rng = Random.new()
		local GREEN2 = Color3.fromRGB(90, 235, 150)
		-- fundo escuro com gradiente
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.5, 0.55), NumberSequenceKeypoint.new(1, 0.2) }) }, shade)
		-- glow em volta do card (camadas suaves)
		local glowHolder = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 640, 0, 400), BackgroundTransparency = 1, ZIndex = 0 }, shade)
		local glowScale = new("UIScale", {}, glowHolder)
		local glows = {}
		for i = 1, 4 do
			local g = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, i * 22, 1, i * 22), BackgroundColor3 = Color3.fromRGB(248, 160, 60), BackgroundTransparency = 0.5 + i * 0.1, BorderSizePixel = 0, ZIndex = 0 }, glowHolder)
			round(g, UDim.new(0, 36 + i * 11))
			glows[i] = g
		end
		-- particulas subindo
		local function spawnParticle(initial)
			local sz = rng:NextInteger(2, 6)
			local pt = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, sz, 0, sz), BackgroundColor3 = Color3.fromRGB(rng:NextInteger(235, 255), rng:NextInteger(150, 200), rng:NextInteger(50, 100)), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 0 }, shade)
			round(pt, UDim.new(1, 0))
			local x = rng:NextNumber()
			local y0 = initial and rng:NextNumber() or 1.05
			pt.Position = UDim2.fromScale(x, y0)
			local dur = rng:NextNumber(5, 11)
			pcall(function()
				TweenService:Create(pt, TweenInfo.new(dur * 0.25), { BackgroundTransparency = rng:NextNumber(0.15, 0.55) }):Play()
				TweenService:Create(pt, TweenInfo.new(dur, Enum.EasingStyle.Linear), { Position = UDim2.fromScale(x + rng:NextNumber(-0.08, 0.08), -0.05) }):Play()
				task.delay(dur * 0.75, function() pcall(function() TweenService:Create(pt, TweenInfo.new(dur * 0.25), { BackgroundTransparency = 1 }):Play() end) end)
			end)
			task.delay(dur + 0.2, function() pt:Destroy() end)
		end
		for _ = 1, 26 do spawnParticle(true) end
		task.spawn(function()
			while gui.Parent do
				spawnParticle(false)
				task.wait(0.22)
			end
		end)
		-- orbita girando em volta do icone
		local orbit = new("Frame", { Position = UDim2.new(0, 14, 0, 12), Size = UDim2.new(0, 76, 0, 76), BackgroundTransparency = 1 }, card)
		round(orbit, UDim.new(1, 0))
		local orbitStroke = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2.5 }, orbit)
		local orbitGrad = new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 200, 100), Color3.fromRGB(240, 120, 50)), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0.2), NumberSequenceKeypoint.new(0.55, 1), NumberSequenceKeypoint.new(1, 1) }) }, orbitStroke)
		-- scanner na caixa de atividade
		local scan = new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 0, 0), BackgroundColor3 = Color3.fromRGB(248, 170, 60), BorderSizePixel = 0, ZIndex = 5 }, box)
		new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.25), NumberSequenceKeypoint.new(1, 1) }) }, scan)
		task.spawn(function()
			while gui.Parent do
				scan.Position = UDim2.new(0, 0, 0, 0)
				pcall(function() TweenService:Create(scan, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Position = UDim2.new(0, 0, 1, -2) }):Play() end)
				task.wait(1.8)
				pcall(function() TweenService:Create(scan, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Position = UDim2.new(0, 0, 0, 0) }):Play() end)
				task.wait(1.8)
			end
		end)
		-- titulo com brilho passando
		local tg = new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 190, 90)), ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)) }) }, titleLbl)
		-- loop principal: gira orbita, sincroniza glow, contador suave, titulo
		task.spawn(function()
			local t = 0
			while gui.Parent do
				local dt = task.wait(0.03)
				t += dt
				orbitGrad.Rotation = (orbitGrad.Rotation + 7) % 360
				glowScale.Scale = scale.Scale
				for i, g in ipairs(glows) do
					g.BackgroundTransparency = 0.55 + i * 0.1 + math.sin(t * 2 + i) * 0.04
				end
				tg.Offset = Vector2.new(math.sin(t * 1.3) * 0.8, 0)
				shownPct = shownPct + (targetPct - shownPct) * 0.18
				if math.abs(targetPct - shownPct) < 0.4 then shownPct = targetPct end
				pctLbl.Text = math.floor(shownPct + 0.5) .. "%"
			end
		end)
		-- efeito de sucesso: tudo vira verde + explosao de particulas
		local function recolor(c1, c2)
			strokeGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(0.5, c2), ColorSequenceKeypoint.new(1, c1) })
			orbitGrad.Color = ColorSequence.new(c1, c1)
			for _, g in ipairs(glows) do g.BackgroundColor3 = c1 end
			scan.BackgroundColor3 = c1
		end
		gcSuccess = function()
			recolor(GREEN2, Color3.fromRGB(20, 50, 34))
			pcall(function() TweenService:Create(icon, TweenInfo.new(0.4), { BackgroundColor3 = Color3.fromRGB(40, 200, 120) }):Play() end)
			for _ = 1, 36 do
				local sz = rng:NextInteger(3, 7)
				local pt = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, sz, 0, sz), BackgroundColor3 = GREEN2, BorderSizePixel = 0, ZIndex = 6 }, shade)
				round(pt, UDim.new(1, 0))
				local ang, dist = rng:NextNumber(0, math.pi * 2), rng:NextNumber(120, 380)
				pcall(function()
					TweenService:Create(pt, TweenInfo.new(rng:NextNumber(0.7, 1.4), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, math.cos(ang) * dist, 0.5, math.sin(ang) * dist), BackgroundTransparency = 1 }):Play()
				end)
				task.delay(1.6, function() pt:Destroy() end)
			end
		end
		gcFail = function() recolor(RED, Color3.fromRGB(60, 20, 20)) end
	end

	local rows, order = {}, 0
	local function log(text, color)
		order += 1
		local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = order }, list)
		local dot = new("Frame", { Position = UDim2.new(0, 0, 0.5, -5), Size = UDim2.new(0, 10, 0, 10), BackgroundColor3 = color, BorderSizePixel = 0 }, row)
		round(dot, UDim.new(1, 0))
		label({ Position = UDim2.new(0, 22, 0, 0), Size = UDim2.new(1, -22, 1, 0), Font = Enum.Font.Code, TextSize = 14, TextColor3 = color, Text = text }, row)
		rows[#rows + 1] = row
		while #rows > 5 do table.remove(rows, 1):Destroy() end
	end
	local function setPct(v)
		targetPct = v
		pcall(function() TweenService:Create(fill, TweenInfo.new(0.25), { Size = UDim2.new(v / 100, 0, 1, 0) }):Play() end)
	end
	local function setState(color, status, badgeLabel, foot)
		statusLbl.Text, statusLbl.TextColor3, pctLbl.TextColor3 = status, color, color
		badgeText.Text, badgeText.TextColor3, badgeStroke.Color = badgeLabel, color, color
		footDot.BackgroundColor3, footLbl.Text = color, foot
	end

	-- game parameters (no key / ID / whitelist check)
	local PLACES = {
		[2753915549] = "Sea 1", [85211729168715] = "Sea 1",
		[4442272183] = "Sea 2", [79091703265657] = "Sea 2",
		[7449423635] = "Sea 3", [100117331123089] = "Sea 3",
	}
	local function waitFor(fn, timeout)
		local t0 = os.clock()
		repeat
			local ok, r = pcall(fn)
			if ok and r then return r end
			task.wait(0.2)
		until os.clock() - t0 >= timeout
		return nil
	end
	local checks = {
		{ "Scanning executor", function()
			if type(getgenv) == "function" and type(loadstring) == "function" then return true, "Executor ready" end
			return false, "Executor not supported (getgenv / loadstring missing)"
		end },
		{ "Detecting Blox Fruits", function()
			local sea = PLACES[game.PlaceId]
			if sea then return true, "Blox Fruits detected (" .. sea .. ")" end
			return false, "Unsupported game. Choi Hub only works in Blox Fruits."
		end },
		{ "Loading character", function()
			local ok = waitFor(function() return lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") end, 30)
			if ok then return true, "Character ready" end
			return false, "Character not found"
		end },
		{ "Reading player data", function()
			local lvl = waitFor(function() return lp:FindFirstChild("Data") and lp.Data:FindFirstChild("Level") end, 30)
			if lvl then return true, "Player data loaded (Level " .. tostring(lvl.Value) .. ")" end
			return false, "Player data not found"
		end },
		{ "Connecting to remotes", function()
			local ok = waitFor(function()
				local r = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
				return r and r:FindFirstChild("CommF_")
			end, 20)
			if ok then return true, "Remotes connected" end
			return false, "Game remotes not found"
		end },
		{ "Scanning world", function()
			local ok = waitFor(function() return workspace:FindFirstChild("_WorldOrigin") and workspace:FindFirstChild("Map") end, 20)
			if ok then return true, "World ready" end
			return false, "World not loaded"
		end },
		{ "Preparing interface", function()
			local ok = waitFor(function() return lp:FindFirstChild("PlayerGui") and lp.PlayerGui:FindFirstChild("Main") end, 30)
			if ok then return true, "Interface ready" end
			return false, "Game interface not found"
		end },
	}

	log("Game check v5 starting...", AMBER)
	setPct(10)
	task.wait(0.6)
	local failed
	for i, c in ipairs(checks) do
		setState(AMBER, c[1] .. "...", "LOADING", c[1])
		local ok, msg = c[2]()
		if not ok then failed = msg break end
		log(msg, AMBER)
		setPct(10 + math.floor(90 * i / #checks))
		task.wait(0.55)
	end

	if failed then
		log(failed, RED)
		setState(RED, failed, "FAILED", "Game check failed")
		gcFail()
		task.wait(5)
		pcall(function() gui:Destroy() end)
		warn("[Choi Hub] " .. failed)
		return -- stops the hub (the game does not match)
	end

	setPct(100)
	setState(AMBER, "All set. Starting Choi Hub...", "READY", "Everything is ready")
	log("Starting Choi Hub Loading...", AMBER)
	task.wait(2.3)
	pcall(function()
		TweenService:Create(card, TweenInfo.new(0.35), { GroupTransparency = 1 }):Play()
		TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = scale.Scale * 1.12 }):Play()
		TweenService:Create(shade, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
	end)
	task.wait(0.4)
	pcall(function() gui:Destroy() end)
end

getgenv().LoadScript = true
local t = game.Players.LocalPlayer
getgenv().getupvalue = debug.getupvalue
getgenv().getupvalues = debug.getupvalues
wOrigin = game.workspace._WorldOrigin
CommF = game.ReplicatedStorage.Remotes.CommF_
vu = game:GetService("VirtualUser")
game:GetService("Players").LocalPlayer.Idled:connect(function()
	vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
	wait(1)
	vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end)

-- ===== Banana Loading UI Progress (loading bar) =====
do
	local Players = game:GetService("Players")
	local TweenService = game:GetService("TweenService")
	pcall(function() if getgenv().BananaLoader and getgenv().BananaLoader.Destroy then getgenv().BananaLoader.Destroy() end end)
	local gui = Instance.new("ScreenGui")
	gui.Name = "BananaLoadingUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 2147483647
	local okParent = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not okParent or not gui.Parent then
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	local box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(0.5, 0)
	box.Position = UDim2.new(0.5, 0, 0, 22)
	box.Size = UDim2.new(0, 440, 0, 78)
	box.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	box.BackgroundTransparency = 0.05
	box.BorderSizePixel = 0
	box.Parent = gui
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 26)
	local scale = Instance.new("UIScale", box)
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam and cam.ViewportSize.X < 900 then scale.Scale = 0.8 end
	end)
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.new(0, 28, 0, 12)
	title.Size = UDim2.new(1, -150, 0, 28)
	title.Font = Enum.Font.GothamMedium
	title.TextSize = 18
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Text = "Banana Loading UI Progress"
	title.Parent = box
	local pct = Instance.new("TextLabel")
	pct.BackgroundTransparency = 1
	pct.AnchorPoint = Vector2.new(1, 0)
	pct.Position = UDim2.new(1, -28, 0, 12)
	pct.Size = UDim2.new(0, 110, 0, 28)
	pct.Font = Enum.Font.GothamMedium
	pct.TextSize = 18
	pct.TextXAlignment = Enum.TextXAlignment.Right
	pct.TextColor3 = Color3.fromRGB(190, 190, 190)
	pct.Text = "0%"
	pct.Parent = box
	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 28, 0, 50)
	track.Size = UDim2.new(1, -56, 0, 8)
	track.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
	track.BorderSizePixel = 0
	track.Parent = box
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	fill.BorderSizePixel = 0
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local L = { value = 0, done = false, steps = 0, expected = 27, lastChange = os.clock(), hidden = {}, conns = {} }
	getgenv().BananaLoader = L

	function L.Set(v)
		if L.done then return end
		v = math.clamp(math.floor(v), 0, 99)
		if v <= L.value then return end
		L.value = v
		L.lastChange = os.clock()
		pcall(function()
			pct.Text = v .. "%"
			TweenService:Create(fill, TweenInfo.new(0.25), { Size = UDim2.new(v / 100, 0, 1, 0) }):Play()
		end)
	end
	function L.Step()
		L.steps += 1
		L.Set(10 + 85 * math.min(L.steps / L.expected, 1))
	end
	-- hide the ScreenGuis created by the library while it loads
	function L.HideGuis(list)
		for _, g in ipairs(list) do
			if g and g.Parent and g ~= gui and g:IsA("ScreenGui") then
				L.hidden[g] = g.Enabled
				pcall(function() g.Enabled = false end)
			end
		end
	end
	function L.Destroy()
		L.done = true
		for _, c in ipairs(L.conns or {}) do pcall(function() c:Disconnect() end) end
		L.conns = {}
		pcall(function() gui:Destroy() end)
		for g, was in pairs(L.hidden) do pcall(function() if g.Parent then g.Enabled = was end end) end
		L.hidden = {}
	end
	function L.Done()
		if L.done then return end
		L.done = true
		L.value = 100
		pcall(function()
			pct.Text = "100%"
			TweenService:Create(fill, TweenInfo.new(0.3), { Size = UDim2.new(1, 0, 1, 0) }):Play()
		end)
		task.delay(0.45, function()
			-- full bar: shows "Ready" and only then releases the script interface
			pcall(function()
				pct.Text = "Ready"
				pct.TextColor3 = Color3.fromRGB(120, 255, 140)
			end)
			task.wait(0.5)
			for _, c in ipairs(L.conns or {}) do pcall(function() c:Disconnect() end) end
			L.conns = {}
			for g, was in pairs(L.hidden) do pcall(function() if g.Parent then g.Enabled = was end end) end
			L.hidden = {}
			pcall(function()
				TweenService:Create(box, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
				for _, o in ipairs(box:GetDescendants()) do
					if o:IsA("TextLabel") then TweenService:Create(o, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
					elseif o:IsA("Frame") then TweenService:Create(o, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play() end
				end
			end)
			task.wait(0.4)
			pcall(function() gui:Destroy() end)
			L.closed = true
		end)
	end
	-- safety lock: only releases the UI if loading stays stuck for too long (2 min)
	task.spawn(function()
		while not L.done do
			task.wait(1)
			if os.clock() - L.lastChange > 120 then L.Done() end
		end
	end)
	L.Set(3)
end
-- The loading screen runs on its own first (7s, up to 100%); only then does the Banana interface load
do
	local L = getgenv().BananaLoader
	if L then
		local steps = 40
		for i = 1, steps do
			task.wait(7 / steps)
			L.Set(3 + 96 * i / steps)
		end
		L.Done()
		local t0 = os.clock()
		repeat task.wait(0.1) until L.closed or os.clock() - t0 > 6
		getgenv().BananaLoader = nil
	end
end
__bcBefore = {}
pcall(function()
	for _, root in ipairs({ (gethui and gethui()) or game:GetService("CoreGui"), game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") }) do
		for _, c in ipairs(root:GetChildren()) do __bcBefore[c] = true end
	end
end)
local A =
	loadstring(game:HttpGet("https://raw.githubusercontent.com/obiiyeuem/vthangsitink/refs/heads/main/zzzz.lua"))()
-- ===== Notifications: EVERYTHING is shown as the Hub's own native notification ("Banana Cat Hub : ...") =====
-- Notifications that used another title (Secret Quest, Hidden Event, Auto Trade Bone, Kitsune, strings sent to
-- Main.CreateNoti, the game's red top messages...) are converted: same title, same style, the old title goes
-- at the start of the text. The same message is not repeated within 8 seconds.
-- The library's automatic toggle toasts ("u haved ...") stay hidden; put  getgenv().BananaShowAllNoti = true
-- before executing the script to see them too.
-- The Hub's own notification: the game's native message "Banana Cat Hub : <text>" (red text, same one used by Hop Server)
local __nativeNoti
function BananaNativeNoti(text)
	text = tostring(text):gsub("<[^>]+>", "")
	local ok = pcall(function()
		__nativeNoti = __nativeNoti or require(game:GetService("ReplicatedStorage"):WaitForChild("Notification", 5))
		__nativeNoti.new("<Color=Red>Banana Cat Hub : " .. text .. "<Color=/>"):Display()
	end)
	return ok
end
-- [FIX] wrapper removido: A.CreateNoti volta a usar as notificações originais do Hub (biblioteca)
-- Helper for messages that used the game's own red notification: now shown as the Hub's notification
function BananaHubNoti(text, dur)
	text = tostring(text):gsub("<[^>]+>", ""):gsub("^%s*Banana Cat Hub%s*:%s*", "")
	pcall(function() A.CreateNoti({ Title = "Banana Cat Hub", Desc = text, ShowTime = dur or 4 }) end)
end
-- Original Banana behavior: notification while the hub loads (shown when the script is executed)
pcall(function()
	A.CreateNoti({ Title = "Banana Cat Hub", Desc = "Loading... the menu will appear when ready.", ShowTime = 6 })
end)
Main = A.CreateMain({ Title = "Banana Cat Hub", Desc = "- V1 Blox Fruit" })
-- Main.CreateNoti (strings or tables with another title) is also converted to the Hub's notification
pcall(function()
	if type(Main.CreateNoti) == "function" and not Main.__BananaNotiWrapped then
		Main.__BananaNotiWrapped = true
		Main.CreateNoti = function(cfg, dur) return A.CreateNoti(cfg, dur) end
	end
end)
pcall(function()
	local L = getgenv().BananaLoader
	L.Set(10)
	local fresh = {}
	for _, root in ipairs({ (gethui and gethui()) or game:GetService("CoreGui"), game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") }) do
		for _, c in ipairs(root:GetChildren()) do
			if not __bcBefore[c] and c:IsA("ScreenGui") and c.Name ~= "BananaLoadingUI" then table.insert(fresh, c) end
		end
	end
	L.HideGuis(fresh)
	for _, root in ipairs({ (gethui and gethui()) or game:GetService("CoreGui"), game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") }) do
		table.insert(L.conns, root.ChildAdded:Connect(function(c)
			if L.done then return end
			if c:IsA("ScreenGui") and c.Name ~= "BananaLoadingUI" and not __bcBefore[c] then
				L.HideGuis({ c })
			end
		end))
	end
	local origCreatePage = Main.CreatePage
	Main.CreatePage = function(...)
		local page = origCreatePage(...)
		pcall(L.Step)
		return page
	end
end)

getgenv().__BananaLib = A


local __BM = Main
;(function()
do -- [PC] Universal Compatibility Layer (Xeno, Solara, Celery, Zorara & mọi client PC)
	local env = (type(getgenv) == "function" and getgenv()) or _G
	if env.__SusMenuLoaded == true and env.__SusLoadedJob == game.JobId and game.JobId ~= "" then
		local existingUi = nil
		pcall(function()
			local root = (type(env.__SusGetGuiParent) == "function" and env.__SusGetGuiParent()) or nil
			existingUi = (root and root:FindFirstChild("redz Library V5")) or getgenv().__RedzScreenGui
		end)
		if existingUi and existingUi.Parent then
			if type(env.__SusWakeHeartbeat) == "function" then
				pcall(env.__SusWakeHeartbeat)
			end
			warn("[SusHub] Menu dang mo roi.")
			return
		end
	end
	env.__SusLoadedJob = game.JobId
	env.__SusMenuLoaded = false
	if type(getgenv) ~= "function" then getgenv = function() return env end end
	local okFenv, curFenv = pcall(function() return getfenv and getfenv() end)
	local function fill(name, fn)
		if env[name] == nil and (not okFenv or type(curFenv) ~= "table" or curFenv[name] == nil) then
			env[name] = fn
		end
		if _G[name] == nil then
			_G[name] = env[name]
		end
	end
	local function nop() end
	fill("newcclosure", function(f) return f end)
	fill("setreadonly", nop)
	fill("isreadonly", function() return false end)
	fill("hookfunction", function(_, fn) return fn end)
	fill("getgc", function() return {} end)
	fill("getnilinstances", function() return {} end)
	fill("islclosure", function(f) return type(f) == "function" end)
	fill("iscclosure", function() return false end)
	fill("checkcaller", function() return true end)
	fill("getconnections", function() return {} end)
	fill("firesignal", function(sig, ...)
		if sig and type(getconnections) == "function" then
			for _, c in ipairs(getconnections(sig)) do
				local fn = c.Function or c.Func
				if type(fn) == "function" then pcall(fn, ...)
				elseif type(c.Fire) == "function" then pcall(c.Fire, c, ...) end
			end
		end
	end)
	fill("sethiddenproperty", nop)
	fill("setsimulationradius", nop)
	fill("isnetworkowner", function(part)
		return typeof(part) == "Instance" and part:IsA("BasePart") and part.ReceiveAge == 0
	end)
	fill("firetouchinterest", function(partA, partB, state)
		if state == 0 and typeof(partA) == "Instance" and typeof(partB) == "Instance" then
			pcall(function()
				local oldCF = partB.CFrame
				partB.CFrame = partA.CFrame
				task.defer(function()
					if partB and partB.Parent then partB.CFrame = oldCF end
				end)
			end)
		end
	end)
	fill("fireclickdetector", function(cd)
		if typeof(cd) == "Instance" then
			pcall(function() cd.MaxActivationDistance = math.huge end)
		end
	end)
	fill("fireproximityprompt", function(pp)
		if typeof(pp) == "Instance" and pp:IsA("ProximityPrompt") then
			pcall(function()
				pp:InputHoldBegin()
				task.wait(pp.HoldDuration or 0)
				pp:InputHoldEnd()
			end)
		end
	end)
	fill("getupvalues", (debug and debug.getupvalues) or function() return {} end)
	fill("setclipboard", toclipboard or set_clipboard or nop)
	fill("isfile", function() return false end)
	fill("isfolder", function() return false end)
	fill("makefolder", nop)
	fill("writefile", nop)
	fill("delfile", nop)
	fill("readfile", function() return "" end)

	-- Safe GUI Parent (gethui -> CoreGui ScreenGui probe -> PlayerGui)
	local cachedGuiParent = nil
	local function GetSafeGuiParent()
		if cachedGuiParent and cachedGuiParent.Parent then
			return cachedGuiParent
		end
		if type(gethui) == "function" then
			local ok, ui = pcall(gethui)
			if ok and typeof(ui) == "Instance" then
				cachedGuiParent = ui
				return ui
			end
		end
		local okCore, cg = pcall(function() return game:GetService("CoreGui") end)
		if okCore and typeof(cg) == "Instance" then
			local okProbe, okUse = pcall(function()
				local sg = Instance.new("ScreenGui")
				sg.Name = "__sus_gui_probe"
				sg.Parent = cg
				sg:Destroy()
				return true
			end)
			if okProbe and okUse then
				cachedGuiParent = cg
				return cg
			end
		end
		local plrs = game:GetService("Players")
		local lp = plrs.LocalPlayer
		if not lp then
			plrs:GetPropertyChangedSignal("LocalPlayer"):Wait()
			lp = plrs.LocalPlayer
		end
		cachedGuiParent = lp:WaitForChild("PlayerGui")
		return cachedGuiParent
	end
	env.__SusGetGuiParent = GetSafeGuiParent

	-- Safe require: tự nâng identity khi cần & không bao giờ crash toàn script
	local function SafeRequire(mod, fallback)
		if typeof(mod) ~= "Instance" or not mod:IsA("ModuleScript") then
			return fallback
		end
		local ok, res = pcall(require, mod)
		if ok and res ~= nil then
			return res
		end
		if type(setthreadidentity) == "function" and type(getthreadidentity) == "function" then
			local oldId = getthreadidentity()
			pcall(setthreadidentity, 2)
			local ok2, res2 = pcall(require, mod)
			pcall(setthreadidentity, oldId)
			if ok2 and res2 ~= nil then
				return res2
			end
		end
		return fallback
	end
	env.__SusSafeRequire = SafeRequire

	-- Safe HttpGet: tương thích cả PC lẫn Android (Delta, Arceus X, Codex, Fluxus, Hydrogen, Krnl...)
	local function isValidLuaBody(body)
		if type(body) ~= "string" or #body < 100 then
			return false
		end
		local trimmed = body:gsub("^\239\187\191", ""):match("^%s*(.-)%s*$") or ""
		if trimmed == "" or trimmed:sub(1, 1) == "<" then
			return false
		end
		return true
	end

	local function pickHttpReqFrom(tbl)
		if type(tbl) ~= "table" then return nil end
		local fn = (type(tbl.syn) == "table" and tbl.syn.request)
			or tbl.request
			or tbl.http_request
			or (type(tbl.http) == "table" and tbl.http.request)
			or (type(tbl.fluxus) == "table" and tbl.fluxus.request)
			or (type(tbl.delta) == "table" and tbl.delta.request)
			or (type(tbl.arceus) == "table" and tbl.arceus.request)
			or (type(tbl.codex) == "table" and tbl.codex.request)
			or (type(tbl.appleware) == "table" and tbl.appleware.request)
			or (type(tbl.hydrogen) == "table" and tbl.hydrogen.request)
			or tbl.krnl_request
			or tbl.requests
			or tbl.ExploitReq
		return type(fn) == "function" and fn or nil
	end

	local function resolveHttpRequest()
		local direct = (syn and syn.request) or request or http_request
			or (http and http.request) or (fluxus and fluxus.request)
			or (delta and delta.request) or (arceus and arceus.request)
			or (codex and codex.request) or (appleware and appleware.request)
			or (hydrogen and hydrogen.request) or krnl_request or requests
		if type(direct) == "function" then return direct end
		local renv = (type(getrenv) == "function" and getrenv()) or nil
		return pickHttpReqFrom(env) or pickHttpReqFrom(_G) or pickHttpReqFrom(shared) or pickHttpReqFrom(renv)
	end

	local function SafeHttpGet(url, diagOut)
		local lastDiag = "no response"

		-- 1. Thử các biến thể game:HttpGet / HttpGetAsync trên PC & Mobile
		for _, getter in ipairs({
			function() return game:HttpGet(url) end,
			function() return game:HttpGet(url, true) end,
			function() return game:HttpGetAsync(url) end,
		}) do
			local ok, body = pcall(getter)
			if ok and isValidLuaBody(body) then
				return body
			elseif ok and type(body) == "string" and #body > 0 then
				lastDiag = "HttpGet invalid (" .. tostring(#body) .. "B)"
			end
		end

		-- 2. Thử request() của executor (Android OkHttp / PC WinInet)
		local reqFn = resolveHttpRequest()
		if type(reqFn) == "function" then
			local attempts = {
				{ Url = url, Method = "GET" },
				{
					Url = url,
					Method = "GET",
					Headers = {
						["User-Agent"] = "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36",
						["Accept"] = "text/plain,*/*",
					},
				},
			}
			for _, reqOpts in ipairs(attempts) do
				local okReq, res = pcall(reqFn, reqOpts)
				if okReq and type(res) == "table" then
					local rawCode = tonumber(res.StatusCode or res.statusCode or res.Status)
					local resBody = res.Body or res.body
					local codeOk = (rawCode == nil or rawCode == 0 or (rawCode >= 200 and rawCode < 300))
					if codeOk and isValidLuaBody(resBody) then
						return resBody
					elseif type(resBody) == "string" then
						lastDiag = "HTTP " .. tostring(rawCode) .. " (" .. tostring(#resBody) .. "B)"
					else
						lastDiag = "HTTP " .. tostring(rawCode) .. " (nil body)"
					end
				elseif not okReq then
					lastDiag = "req err: " .. tostring(res):sub(1, 48)
				end
			end
		else
			lastDiag = "no request fn"
		end

		if type(diagOut) == "table" then
			diagOut.reason = lastDiag
		end
		return nil
	end
	env.__SusHttpGet = SafeHttpGet

	-- [LAGFIX] cache BasePart để không GetDescendants mỗi frame
	local cache = setmetatable({}, { __mode = "k" })
	SusParts = function(model)
		local c = cache[model]
		if not c or os.clock() - c.t > 1 then
			local list = {}
			for _, p in ipairs(model:GetDescendants()) do
				if p:IsA("BasePart") then list[#list + 1] = p end
			end
			c = { t = os.clock(), list = list }
			cache[model] = c
		end
		return c.list
	end
end

local GetSafeGuiParent = getgenv().__SusGetGuiParent
local SafeRequire = getgenv().__SusSafeRequire
local SafeHttpGet = getgenv().__SusHttpGet
local _SkiMergeNativeDebug = debug
print("[Sus DEBUG] Script bat dau chay (PC Universal Mode)...")

-- [ANIMATION 1] Chặn tải script (~5.5s): Vòng tròn mở rộng -> Nứt vỡ kính lan từ chính giữa ra toàn vòng tròn -> Vỡ tung -> Hiện Script
do
	local LOGO_IMAGE = (type(getgenv().SusIntroLogo) == "string" and getgenv().SusIntroLogo ~= "" and getgenv().SusIntroLogo)
		or "rbxassetid://92560098917679" -- Thay rbxassetid của bạn tại đây

	getgenv().__SusIntroDone = false
	local introGui = nil
	local introStart = os.clock()
	local TOTAL_LOAD_TIME = 5.5

	local okIntro, errIntro = pcall(function()
		local TweenService = game:GetService("TweenService")
		local RunService = game:GetService("RunService")
		local Players = game:GetService("Players")
		local lp = Players.LocalPlayer
		local waitLp = os.clock()
		while not lp and (os.clock() - waitLp) < 10 do
			task.wait(0.05)
			lp = Players.LocalPlayer
		end
		if not lp then return end

		local guiParent = (type(GetSafeGuiParent) == "function" and GetSafeGuiParent())
			or (type(gethui) == "function" and gethui())
			or lp:WaitForChild("PlayerGui")

		local old = guiParent:FindFirstChild("SusCircleIntroGui")
		if old then old:Destroy() end

		introGui = Instance.new("ScreenGui")
		introGui.Name = "SusCircleIntroGui"
		introGui.ResetOnSpawn = false
		introGui.IgnoreGuiInset = true
		introGui.DisplayOrder = 99999
		introGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		introGui.Parent = guiParent

		local CIRCLE_SIZE = 186
		local HALF = CIRCLE_SIZE * 0.5
		local MAX_R = HALF - 2

		-- Khung tâm giữa màn hình
		local stage = Instance.new("Frame")
		stage.AnchorPoint = Vector2.new(0.5, 0.5)
		stage.Position = UDim2.fromScale(0.5, 0.5)
		stage.Size = UDim2.fromOffset(420, 420)
		stage.BackgroundTransparency = 1
		stage.Parent = introGui

		-- Vòng hào quang mảnh phía sau
		local aura = Instance.new("Frame")
		aura.AnchorPoint = Vector2.new(0.5, 0.5)
		aura.Position = UDim2.fromScale(0.5, 0.5)
		aura.Size = UDim2.fromOffset(24, 24)
		aura.BackgroundTransparency = 1
		aura.ZIndex = 1
		aura.Parent = stage

		local auraCorner = Instance.new("UICorner")
		auraCorner.CornerRadius = UDim.new(1, 0)
		auraCorner.Parent = aura

		local auraStroke = Instance.new("UIStroke")
		auraStroke.Color = Color3.fromRGB(220, 238, 255)
		auraStroke.Thickness = 2
		auraStroke.Transparency = 0.35
		auraStroke.Parent = aura

		-- Vòng tròn chính chứa logo
		local circle = Instance.new("Frame")
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.Position = UDim2.fromScale(0.5, 0.5)
		circle.Size = UDim2.fromOffset(22, 22)
		circle.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
		circle.ClipsDescendants = true
		circle.ZIndex = 2
		circle.Parent = stage

		local circleCorner = Instance.new("UICorner")
		circleCorner.CornerRadius = UDim.new(1, 0)
		circleCorner.Parent = circle

		local circleStroke = Instance.new("UIStroke")
		circleStroke.Color = Color3.fromRGB(255, 165, 60)
		circleStroke.Thickness = 2.5
		circleStroke.Parent = circle

		local img = Instance.new("ImageLabel")
		img.Size = UDim2.fromScale(1, 1)
		img.BackgroundTransparency = 1
		img.Image = LOGO_IMAGE
		img.ScaleType = Enum.ScaleType.Crop
		img.ZIndex = 3
		img.Parent = circle

		local imgCorner = Instance.new("UICorner")
		imgCorner.CornerRadius = UDim.new(1, 0)
		imgCorner.Parent = img

		-- Lớp kính mờ nhẹ trên mặt logo để vết nứt hiện sắc nét hơn
		local glassGloss = Instance.new("Frame")
		glassGloss.Size = UDim2.fromScale(1, 1)
		glassGloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		glassGloss.BackgroundTransparency = 0.88
		glassGloss.BorderSizePixel = 0
		glassGloss.ZIndex = 5
		glassGloss.Parent = circle

		local glossCorner = Instance.new("UICorner")
		glossCorner.CornerRadius = UDim.new(1, 0)
		glossCorner.Parent = glassGloss

		local glossGrad = Instance.new("UIGradient")
		glossGrad.Rotation = 135
		glossGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.42, 0.92),
			NumberSequenceKeypoint.new(1, 1),
		})
		glossGrad.Parent = glassGloss

		-- Lớp chứa các vết nứt kính (cố định kích thước đúng bằng vòng tròn khi đã nở hết)
		local crackLayer = Instance.new("Frame")
		crackLayer.AnchorPoint = Vector2.new(0.5, 0.5)
		crackLayer.Position = UDim2.fromScale(0.5, 0.5)
		crackLayer.Size = UDim2.fromOffset(CIRCLE_SIZE, CIRCLE_SIZE)
		crackLayer.BackgroundTransparency = 1
		crackLayer.ZIndex = 12
		crackLayer.Parent = circle

		-- Lớp chớp trắng khi vỡ tung
		local flash = Instance.new("Frame")
		flash.Size = UDim2.fromScale(1, 1)
		flash.BackgroundColor3 = Color3.fromRGB(245, 252, 255)
		flash.BackgroundTransparency = 1
		flash.BorderSizePixel = 0
		flash.ZIndex = 20
		flash.Parent = circle

		local flashCorner = Instance.new("UICorner")
		flashCorner.CornerRadius = UDim.new(1, 0)
		flashCorner.Parent = flash

		-- Hàm vẽ 1 đoạn vết nứt kính mảnh, sắc nét (lõi rãnh tối + viền phản quang trắng 1px),
		-- mọc chính xác từ điểm (x1, y1) đến (x2, y2) không bị lệch tâm xoay
		local allSpecLines = {}
		local allDarkLines = {}

		local function spawnCrackSegment(x1, y1, x2, y2, thickness, dur, darkAlpha, specAlpha)
			local dx = x2 - x1
			local dy = y2 - y1
			local dist = math.sqrt(dx * dx + dy * dy)
			if dist < 1.5 then return end

			local angle = math.deg(math.atan2(dy, dx))
			local mx = (x1 + x2) * 0.5
			local my = (y1 + y2) * 0.5

			local box = Instance.new("Frame")
			box.AnchorPoint = Vector2.new(0.5, 0.5)
			box.Position = UDim2.fromOffset(mx, my)
			box.Size = UDim2.fromOffset(dist + 0.8, thickness + 3)
			box.Rotation = angle
			box.BackgroundTransparency = 1
			box.BorderSizePixel = 0
			box.ZIndex = 13
			box.Parent = crackLayer

			-- Rãnh nứt tối cắt sâu vào bề mặt
			local darkLine = Instance.new("Frame")
			darkLine.AnchorPoint = Vector2.new(0, 0.5)
			darkLine.Position = UDim2.new(0, 0, 0.5, 0)
			darkLine.Size = UDim2.new(0, 0, 0, thickness)
			darkLine.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
			darkLine.BackgroundTransparency = darkAlpha or 0.14
			darkLine.BorderSizePixel = 0
			darkLine.ZIndex = 13
			darkLine.Parent = box

			-- Viền ánh sáng phản chiếu sắc cạnh của mặt kính nứt (mảnh 1px)
			local specLine = Instance.new("Frame")
			specLine.AnchorPoint = Vector2.new(0, 0.5)
			specLine.Position = UDim2.new(0, 0, 0.5, -1)
			specLine.Size = UDim2.new(0, 0, 0, 1)
			specLine.BackgroundColor3 = Color3.fromRGB(240, 248, 255)
			specLine.BackgroundTransparency = specAlpha or 0.25
			specLine.BorderSizePixel = 0
			specLine.ZIndex = 14
			specLine.Parent = box

			local sg = Instance.new("UIGradient")
			sg.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.05),
				NumberSequenceKeypoint.new(0.7, 0.2),
				NumberSequenceKeypoint.new(1, 0.55),
			})
			sg.Parent = specLine

			table.insert(allDarkLines, darkLine)
			table.insert(allSpecLines, specLine)

			local twInfo = TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			TweenService:Create(darkLine, twInfo, { Size = UDim2.new(1, 0, 0, thickness) }):Play()
			TweenService:Create(specLine, twInfo, { Size = UDim2.new(1, 0, 0, 1) }):Play()
		end

		local function clampPointToCircle(x, y)
			local dx = x - HALF
			local dy = y - HALF
			local r = math.sqrt(dx * dx + dy * dy)
			if r > MAX_R and r > 0 then
				local k = MAX_R / r
				return HALF + dx * k, HALF + dy * k
			end
			return x, y
		end

		local function joltCircle(power, duration)
			local t0 = os.clock()
			while (os.clock() - t0) < duration do
				circle.Position = UDim2.new(0.5, math.random(-power, power), 0.5, math.random(-power, power))
				task.wait(0.025)
			end
			circle.Position = UDim2.fromScale(0.5, 0.5)
		end

		
		TweenService:Create(
			circle,
			TweenInfo.new(1.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Size = UDim2.fromOffset(CIRCLE_SIZE, CIRCLE_SIZE) }
		):Play()
		TweenService:Create(
			aura,
			TweenInfo.new(1.50, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = UDim2.fromOffset(CIRCLE_SIZE + 54, CIRCLE_SIZE + 54) }
		):Play()
		TweenService:Create(auraStroke, TweenInfo.new(1.50, Enum.EasingStyle.Linear), { Transparency = 0.78 }):Play()

		task.wait(1.55)

		-- Nhịp nén nhẹ trước khi tâm bắt đầu nứt (1.55s -> 1.80s)
		TweenService:Create(
			circle,
			TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
			{ Size = UDim2.fromOffset(CIRCLE_SIZE - 8, CIRCLE_SIZE - 8) }
		):Play()
		task.wait(0.14)
		TweenService:Create(
			circle,
			TweenInfo.new(0.11, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Size = UDim2.fromOffset(CIRCLE_SIZE, CIRCLE_SIZE) }
		):Play()
		task.wait(0.11)

	
		local RAYS = 9
		local STEP_RADII = { 17, 35, 55, 76, 94 }
		local rayPoints = {}
		local baseAngles = {}

		for i = 1, RAYS do
			local baseAng = (360 / RAYS) * (i - 1) + math.random(-11, 11)
			baseAngles[i] = baseAng
			local pts = { { x = HALF, y = HALF, ang = baseAng } }
			local curAng = baseAng
			for s = 1, #STEP_RADII do
				curAng = curAng + math.random(-19, 19)
				local rad = math.rad(curAng)
				local prev = pts[s]
				local segLen = STEP_RADII[s] - (s == 1 and 0 or STEP_RADII[s - 1]) + math.random(-3, 4)
				local nx, ny = clampPointToCircle(prev.x + math.cos(rad) * segLen, prev.y + math.sin(rad) * segLen)
				pts[s + 1] = { x = nx, y = ny, ang = curAng }
			end
			rayPoints[i] = pts
		end

		-- Điểm va đập chính giữa (tạo cảm giác vết nứt phát sinh đúng từ tâm)
		local impactDot = Instance.new("Frame")
		impactDot.AnchorPoint = Vector2.new(0.5, 0.5)
		impactDot.Position = UDim2.fromOffset(HALF, HALF)
		impactDot.Size = UDim2.fromOffset(5, 5)
		impactDot.BackgroundColor3 = Color3.fromRGB(245, 252, 255)
		impactDot.BorderSizePixel = 0
		impactDot.ZIndex = 16
		impactDot.Parent = crackLayer
		local idCorner = Instance.new("UICorner")
		idCorner.CornerRadius = UDim.new(1, 0)
		idCorner.Parent = impactDot
		local idStroke = Instance.new("UIStroke")
		idStroke.Color = Color3.fromRGB(10, 12, 18)
		idStroke.Thickness = 1.5
		idStroke.Parent = impactDot

		local impactRing = Instance.new("Frame")
		impactRing.AnchorPoint = Vector2.new(0.5, 0.5)
		impactRing.Position = UDim2.fromOffset(HALF, HALF)
		impactRing.Size = UDim2.fromOffset(6, 6)
		impactRing.BackgroundTransparency = 1
		impactRing.ZIndex = 15
		impactRing.Parent = crackLayer
		local irCorner = Instance.new("UICorner")
		irCorner.CornerRadius = UDim.new(1, 0)
		irCorner.Parent = impactRing
		local irStroke = Instance.new("UIStroke")
		irStroke.Color = Color3.fromRGB(245, 250, 255)
		irStroke.Thickness = 1.5
		irStroke.Transparency = 0.1
		irStroke.Parent = impactRing
		TweenService:Create(impactRing, TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(48, 48) }):Play()
		TweenService:Create(irStroke, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()

		-- Đợt 1 (1.80s -> 2.40s): Vết nứt bắt đầu nứt mạnh từ tâm ra vòng trong (chặng 1)
		for i = 1, RAYS do
			local p0, p1 = rayPoints[i][1], rayPoints[i][2]
			spawnCrackSegment(p0.x, p0.y, p1.x, p1.y, 2, 0.18, 0.08, 0.18)
		end
		joltCircle(2, 0.18)
		task.wait(0.24)

		-- Nối vòng mạng nhện nhỏ ngay quanh tâm
		for i = 1, RAYS do
			if i % 2 == 1 or math.random() < 0.65 then
				local nxt = (i % RAYS) + 1
				local a, b = rayPoints[i][2], rayPoints[nxt][2]
				spawnCrackSegment(a.x, a.y, b.x, b.y, 1, 0.16, 0.24, 0.42)
			end
		end
		task.wait(0.18)

		-- Đợt 2 (2.40s -> 3.15s): Vết nứt lan tiếp ra giữa vòng tròn (chặng 2 & 3) + nhánh phụ
		for i = 1, RAYS do
			local p1, p2 = rayPoints[i][2], rayPoints[i][3]
			spawnCrackSegment(p1.x, p1.y, p2.x, p2.y, 1.5, 0.22, 0.10, 0.22)
		end
		joltCircle(2, 0.14)
		task.wait(0.16)

		-- Mạng nhện tầng 2 (gấp khúc nhẹ ở giữa cho tự nhiên)
		for i = 1, RAYS do
			local nxt = (i % RAYS) + 1
			local a, b = rayPoints[i][3], rayPoints[nxt][3]
			local midX = (a.x + b.x) * 0.5 + math.random(-4, 4)
			local midY = (a.y + b.y) * 0.5 + math.random(-4, 4)
			spawnCrackSegment(a.x, a.y, midX, midY, 1, 0.18, 0.22, 0.40)
			spawnCrackSegment(midX, midY, b.x, b.y, 1, 0.18, 0.22, 0.40)
		end
		task.wait(0.15)

		for i = 1, RAYS do
			local p2, p3 = rayPoints[i][3], rayPoints[i][4]
			spawnCrackSegment(p2.x, p2.y, p3.x, p3.y, 1.4, 0.22, 0.12, 0.24)
			-- Rẽ nhánh phụ gấp khúc 2 đoạn
			if i % 2 == 0 or i == 1 or i == 5 then
				local bAng = p2.ang + (i % 2 == 0 and math.random(26, 44) or -math.random(26, 44))
				local r1 = math.rad(bAng)
				local bx1, by1 = clampPointToCircle(p2.x + math.cos(r1) * 20, p2.y + math.sin(r1) * 20)
				spawnCrackSegment(p2.x, p2.y, bx1, by1, 1, 0.20, 0.20, 0.36)

				local r2 = math.rad(bAng + math.random(-22, 22))
				local bx2, by2 = clampPointToCircle(bx1 + math.cos(r2) * 24, by1 + math.sin(r2) * 24)
				task.delay(0.12, function()
					if crackLayer and crackLayer.Parent then
						spawnCrackSegment(bx1, by1, bx2, by2, 1, 0.22, 0.25, 0.44)
					end
				end)
			end
		end
		joltCircle(3, 0.16)
		task.wait(0.18)

		-- Đợt 3 (3.15s -> 4.15s): Vết nứt lan kín ra sát mép ngoài toàn bộ vòng tròn (chặng 4 & 5)
		for i = 1, RAYS do
			local p3, p4 = rayPoints[i][4], rayPoints[i][5]
			spawnCrackSegment(p3.x, p3.y, p4.x, p4.y, 1.2, 0.24, 0.14, 0.26)
		end
		task.wait(0.20)

		-- Mạng nhện tầng 3 phủ rộng khắp vòng tròn
		for i = 1, RAYS do
			local nxt = (i % RAYS) + 1
			local a, b = rayPoints[i][4], rayPoints[nxt][4]
			local midX = (a.x + b.x) * 0.5 + math.random(-5, 5)
			local midY = (a.y + b.y) * 0.5 + math.random(-5, 5)
			spawnCrackSegment(a.x, a.y, midX, midY, 1, 0.20, 0.20, 0.36)
			spawnCrackSegment(midX, midY, b.x, b.y, 1, 0.20, 0.20, 0.36)
		end
		joltCircle(3, 0.16)
		task.wait(0.16)

		for i = 1, RAYS do
			local p4, p5 = rayPoints[i][5], rayPoints[i][6]
			spawnCrackSegment(p4.x, p4.y, p5.x, p5.y, 1, 0.22, 0.14, 0.28)
			-- Vết nứt dăm sát viền ngoài
			local twigAng = p4.ang + (i % 2 == 1 and math.random(28, 50) or -math.random(28, 50))
			local tr = math.rad(twigAng)
			local tx, ty = clampPointToCircle(p4.x + math.cos(tr) * 22, p4.y + math.sin(tr) * 22)
			spawnCrackSegment(p4.x, p4.y, tx, ty, 1, 0.22, 0.24, 0.42)
		end
		task.wait(0.20)

		-- Nối vòng nứt ngoài cùng sát viền
		for i = 1, RAYS do
			if i % 3 ~= 0 then
				local nxt = (i % RAYS) + 1
				local a, b = rayPoints[i][5], rayPoints[nxt][5]
				spawnCrackSegment(a.x, a.y, b.x, b.y, 1, 0.18, 0.24, 0.40)
			end
		end

		-- Đợt 4 (4.15s -> 4.65s): Toàn bộ mạng vết nứt lóe sáng trắng từ bên trong + rung mạnh trước khi nổ vỡ
		for _, spec in ipairs(allSpecLines) do
			if spec and spec.Parent then
				TweenService:Create(spec, TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					BackgroundTransparency = 0,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				}):Play()
			end
		end
		TweenService:Create(flash, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 0.28 }):Play()
		TweenService:Create(circleStroke, TweenInfo.new(0.45), { Color = Color3.fromRGB(255, 255, 255), Thickness = 3.5 }):Play()

		local peakStart = os.clock()
		local peakDur = math.max(0.35, 4.65 - (os.clock() - introStart))
		while (os.clock() - peakStart) < peakDur do
			local frac = math.clamp((os.clock() - peakStart) / peakDur, 0, 1)
			local amp = 2 + math.floor(frac * 6)
			circle.Position = UDim2.new(0.5, math.random(-amp, amp), 0.5, math.random(-amp, amp))
			task.wait(0.02)
		end

		
		circle.Visible = false

		-- Hai vòng sóng xung kích vỡ kính lan nhanh
		aura.Size = UDim2.fromOffset(CIRCLE_SIZE, CIRCLE_SIZE)
		auraStroke.Color = Color3.fromRGB(255, 250, 240)
		auraStroke.Thickness = 4
		auraStroke.Transparency = 0.05
		TweenService:Create(
			aura,
			TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = UDim2.fromOffset(390, 390) }
		):Play()
		TweenService:Create(auraStroke, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()

		local ring2 = Instance.new("Frame")
		ring2.AnchorPoint = Vector2.new(0.5, 0.5)
		ring2.Position = UDim2.fromScale(0.5, 0.5)
		ring2.Size = UDim2.fromOffset(CIRCLE_SIZE * 0.5, CIRCLE_SIZE * 0.5)
		ring2.BackgroundTransparency = 1
		ring2.ZIndex = 14
		ring2.Parent = stage
		local r2c = Instance.new("UICorner")
		r2c.CornerRadius = UDim.new(1, 0)
		r2c.Parent = ring2
		local r2s = Instance.new("UIStroke")
		r2s.Color = Color3.fromRGB(255, 175, 70)
		r2s.Thickness = 2
		r2s.Transparency = 0.15
		r2s.Parent = ring2
		TweenService:Create(ring2, TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(310, 310) }):Play()
		TweenService:Create(r2s, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()

		-- Tạo 24 mảnh vỡ logo + 14 mảnh kính vụn bay theo vật lý (tốc độ hướng tâm + xoay + trọng lực nhẹ)
		local shards = {}
		local ringConfigs = {
			{ count = 6,  rMin = 10, rMax = 26, wMin = 18, wMax = 28, hMin = 14, hMax = 24, spdMin = 130, spdMax = 195 },
			{ count = 8,  rMin = 30, rMax = 54, wMin = 22, wMax = 34, hMin = 16, hMax = 26, spdMin = 185, spdMax = 265 },
			{ count = 10, rMin = 58, rMax = 80, wMin = 18, wMax = 30, hMin = 12, hMax = 22, spdMin = 230, spdMax = 330 },
		}

		for _, cfg in ipairs(ringConfigs) do
			for i = 1, cfg.count do
				local deg = (360 / cfg.count) * (i - 1) + math.random(-14, 14)
				local rad = math.rad(deg)
				local r0 = math.random(cfg.rMin, cfg.rMax)
				local sx = math.cos(rad) * r0
				local sy = math.sin(rad) * r0
				local sw = math.random(cfg.wMin, cfg.wMax)
				local sh = math.random(cfg.hMin, cfg.hMax)
				local spd = math.random(cfg.spdMin, cfg.spdMax)

				local piece = Instance.new("ImageLabel")
				piece.AnchorPoint = Vector2.new(0.5, 0.5)
				piece.Position = UDim2.new(0.5, sx, 0.5, sy)
				piece.Size = UDim2.fromOffset(sw, sh)
				piece.Rotation = math.random(-18, 18)
				piece.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
				piece.BackgroundTransparency = 0.15
				piece.Image = LOGO_IMAGE
				piece.ScaleType = Enum.ScaleType.Crop
				local shade = math.random(215, 255)
				piece.ImageColor3 = Color3.fromRGB(shade, shade, shade)
				piece.BorderSizePixel = 0
				piece.ZIndex = 16
				piece.Parent = stage

				local pCorner = Instance.new("UICorner")
				pCorner.CornerRadius = UDim.new(0, math.random(1, 3))
				pCorner.Parent = piece

				local pStroke = Instance.new("UIStroke")
				pStroke.Color = Color3.fromRGB(235, 245, 255)
				pStroke.Thickness = 1
				pStroke.Transparency = 0.2
				pStroke.Parent = piece

				table.insert(shards, {
					obj = piece,
					stroke = pStroke,
					isImg = true,
					x = sx,
					y = sy,
					vx = math.cos(rad) * spd,
					vy = math.sin(rad) * spd - math.random(10, 40),
					rot = piece.Rotation,
					vrot = (math.random(0, 1) == 0 and -1 or 1) * math.random(140, 340),
					w = sw,
					h = sh,
				})
			end
		end

		-- Thêm 14 mảnh kính trong nhỏ lấp lánh văng nhanh
		for i = 1, 14 do
			local rad = math.rad((360 / 14) * (i - 1) + math.random(-15, 15))
			local r0 = math.random(8, 75)
			local sx = math.cos(rad) * r0
			local sy = math.sin(rad) * r0
			local sw = math.random(6, 14)
			local sh = math.random(3, 8)
			local spd = math.random(250, 390)

			local glassBit = Instance.new("Frame")
			glassBit.AnchorPoint = Vector2.new(0.5, 0.5)
			glassBit.Position = UDim2.new(0.5, sx, 0.5, sy)
			glassBit.Size = UDim2.fromOffset(sw, sh)
			glassBit.Rotation = math.random(0, 360)
			glassBit.BackgroundColor3 = Color3.fromRGB(235, 248, 255)
			glassBit.BackgroundTransparency = 0.15
			glassBit.BorderSizePixel = 0
			glassBit.ZIndex = 17
			glassBit.Parent = stage

			local gbStroke = Instance.new("UIStroke")
			gbStroke.Color = Color3.fromRGB(255, 255, 255)
			gbStroke.Thickness = 1
			gbStroke.Transparency = 0.1
			gbStroke.Parent = glassBit

			table.insert(shards, {
				obj = glassBit,
				stroke = gbStroke,
				isImg = false,
				x = sx,
				y = sy,
				vx = math.cos(rad) * spd,
				vy = math.sin(rad) * spd - math.random(20, 60),
				rot = glassBit.Rotation,
				vrot = (math.random(0, 1) == 0 and -1 or 1) * math.random(240, 520),
				w = sw,
				h = sh,
			})
		end

		-- Mô phỏng mảnh vỡ bay tung & mờ dần cho đến đúng mốc 5.5s
		local explodeStart = os.clock()
		local explodeDur = math.max(0.65, TOTAL_LOAD_TIME - (explodeStart - introStart))
		local lastStep = explodeStart
		while true do
			local dt = RunService.RenderStepped:Wait()
			local now = os.clock()
			local stepDt = math.min(dt > 0 and dt or (now - lastStep), 0.05)
			lastStep = now
			local p = math.clamp((now - explodeStart) / explodeDur, 0, 1)
			local fade = math.clamp((p - 0.25) / 0.75, 0, 1)
			local fadeEase = fade * fade
			local drag = 1 - (1.8 * stepDt)
			local scaleMult = 1 - 0.55 * fadeEase

			for _, sh in ipairs(shards) do
				sh.vx = sh.vx * drag
				sh.vy = sh.vy * drag + 260 * stepDt
				sh.x = sh.x + sh.vx * stepDt
				sh.y = sh.y + sh.vy * stepDt
				sh.rot = sh.rot + sh.vrot * stepDt

				sh.obj.Position = UDim2.new(0.5, sh.x, 0.5, sh.y)
				sh.obj.Rotation = sh.rot
				sh.obj.Size = UDim2.fromOffset(math.max(2, sh.w * scaleMult), math.max(2, sh.h * scaleMult))
				if sh.isImg then
					sh.obj.ImageTransparency = fadeEase
					sh.obj.BackgroundTransparency = 0.15 + 0.85 * fadeEase
				else
					sh.obj.BackgroundTransparency = 0.15 + 0.85 * fadeEase
				end
				sh.stroke.Transparency = 0.2 + 0.8 * fadeEase
			end

			if p >= 1 then
				break
			end
		end
	end)

	-- Bảo đảm tổng thời lượng chặn tải script đủ 5.5 giây
	local remaining = TOTAL_LOAD_TIME - (os.clock() - introStart)
	if remaining > 0.01 then
		task.wait(remaining)
	end

	getgenv().__SusIntroDone = true
	if not okIntro then
		warn("[Sus Intro]", errIntro)
	end
	if introGui and introGui.Parent then
		pcall(function() introGui:Destroy() end)
	end
end
local function SusNotify(title, desc, showTime, icon)
	task.spawn(function()
		pcall(function()
			local GuiRoot = GetSafeGuiParent()
			local TweenService = game:GetService("TweenService")

			local notiGui = GuiRoot:FindFirstChild("Sus Notifier")
			local holder = notiGui and notiGui:FindFirstChild("Holder")

			if not notiGui or not holder then
				if notiGui then notiGui:Destroy() end
				notiGui = Instance.new("ScreenGui")
				notiGui.Name = "Sus Notifier"
				notiGui.ResetOnSpawn = false
				notiGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
				notiGui.Parent = GuiRoot

				holder = Instance.new("Frame")
				holder.Name = "Holder"
				holder.AnchorPoint = Vector2.new(1, 0)
				holder.Position = UDim2.new(1, -12, 0, 70)
				holder.Size = UDim2.fromOffset(280, 0)
				holder.AutomaticSize = Enum.AutomaticSize.Y
				holder.BackgroundTransparency = 1
				holder.Parent = notiGui

				local listLayout = Instance.new("UIListLayout")
				listLayout.SortOrder = Enum.SortOrder.LayoutOrder
				listLayout.Padding = UDim.new(0, 6)
				listLayout.Parent = holder
			end

			local frames = {}
			for _, child in ipairs(holder:GetChildren()) do
				if child:IsA("Frame") then
					frames[#frames + 1] = child
				end
			end
			while #frames >= 6 do
				local oldest = table.remove(frames, 1)
				if oldest then oldest:Destroy() end
			end

			local duration = tonumber(showTime) or 5

			-- Chuẩn hóa rbxassetid (nhập mỗi số ID hoặc đầy đủ "rbxassetid://..." đều chạy)
			local iconId = tostring(icon or "")
			if iconId:match("^%d+$") then
				iconId = "rbxassetid://" .. iconId
			end
			local hasIcon = iconId ~= "" and iconId ~= "rbxassetid://"

			local toast = Instance.new("Frame")
			toast.Name = "Toast"
			toast.Size = UDim2.new(1, 0, 0, 0)
			toast.AutomaticSize = Enum.AutomaticSize.Y
			toast.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
			toast.BorderSizePixel = 0
			toast.BackgroundTransparency = 0.05

			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.fromRGB(120, 100, 220)
			stroke.Thickness = 1.5
			stroke.Transparency = 0.25
			stroke.Parent = toast

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 8)
			corner.Parent = toast

			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 8)
			pad.PaddingBottom = UDim.new(0, 8)
			pad.PaddingLeft = UDim.new(0, 10)
			pad.PaddingRight = UDim.new(0, 10)
			pad.Parent = toast

			-- Icon bên trái (nếu có)
			if hasIcon then
				local iconImg = Instance.new("ImageLabel")
				iconImg.Name = "Icon"
				iconImg.Size = UDim2.fromOffset(36, 36)
				iconImg.AnchorPoint = Vector2.new(0, 0.5)
				iconImg.Position = UDim2.new(0, 0, 0.5, 0)
				iconImg.BackgroundTransparency = 1
				iconImg.Image = iconId
				iconImg.ScaleType = Enum.ScaleType.Fit
				iconImg.Parent = toast

				local iconCorner = Instance.new("UICorner")
				iconCorner.CornerRadius = UDim.new(0, 6)
				iconCorner.Parent = iconImg
			end

			-- Khung chứa chữ (dịch sang phải 44px khi có icon)
			local textBox = Instance.new("Frame")
			textBox.Name = "Content"
			textBox.BackgroundTransparency = 1
			textBox.Position = hasIcon and UDim2.fromOffset(44, 0) or UDim2.fromOffset(0, 0)
			textBox.Size = hasIcon and UDim2.new(1, -44, 0, 0) or UDim2.new(1, 0, 0, 0)
			textBox.AutomaticSize = Enum.AutomaticSize.Y
			textBox.Parent = toast

			if hasIcon then
				local minSize = Instance.new("UISizeConstraint")
				minSize.MinSize = Vector2.new(0, 36)
				minSize.Parent = textBox
			end

			local layout = Instance.new("UIListLayout")
			layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.VerticalAlignment = Enum.VerticalAlignment.Center
			layout.Padding = UDim.new(0, 2)
			layout.Parent = textBox

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Name = "Title"
			titleLbl.Size = UDim2.new(1, 0, 0, 0)
			titleLbl.AutomaticSize = Enum.AutomaticSize.Y
			titleLbl.BackgroundTransparency = 1
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 13
			titleLbl.TextColor3 = Color3.fromRGB(230, 230, 235)
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.TextWrapped = true
			titleLbl.Text = tostring(title or "Banana Cat Hub")
			titleLbl.LayoutOrder = 1
			titleLbl.Parent = textBox

			local descText = tostring(desc or "")
			if descText ~= "" then
				local descLbl = Instance.new("TextLabel")
				descLbl.Name = "Desc"
				descLbl.Size = UDim2.new(1, 0, 0, 0)
				descLbl.AutomaticSize = Enum.AutomaticSize.Y
				descLbl.BackgroundTransparency = 1
				descLbl.Font = Enum.Font.Gotham
				descLbl.TextSize = 12
				descLbl.TextColor3 = Color3.fromRGB(160, 160, 170)
				descLbl.TextXAlignment = Enum.TextXAlignment.Left
				descLbl.TextWrapped = true
				descLbl.Text = descText
				descLbl.LayoutOrder = 2
				descLbl.Parent = textBox
			end

			local scale = Instance.new("UIScale")
			scale.Scale = 0.6
			scale.Parent = toast
			toast.Parent = holder

			TweenService:Create(
				scale,
				TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Scale = 1 }
			):Play()

			task.delay(math.max(duration, 1), function()
				if not toast or not toast.Parent then return end
				local out = TweenService:Create(
					scale,
					TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ Scale = 0.01 }
				)
				out.Completed:Connect(function()
					if toast then toast:Destroy() end
				end)
				out:Play()
			end)
		end)
	end)
end





World1 = game.PlaceId == 2753915549 or game.PlaceId == 85211729168715
World2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
World3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089
Sea = World1 or World2 or World3


do
	local _loadDeadline = os.clock() + 12
	while not game:IsLoaded() and os.clock() < _loadDeadline do
		task.wait(0.2)
	end

	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local LocalPlayer = Players.LocalPlayer
	while not LocalPlayer do
		task.wait(0.1)
		LocalPlayer = Players.LocalPlayer
	end

	local function hasTeam()
		local team = LocalPlayer.Team
		return team ~= nil and (team.Name == "Pirates" or team.Name == "Marines")
	end

	if not hasTeam() then
		task.spawn(function()
			local started = os.clock()
			repeat
				pcall(function()
					local remotes = ReplicatedStorage:FindFirstChild("Remotes")
					local commF = remotes and remotes:FindFirstChild("CommF_")
					if commF then
						commF:InvokeServer("SetTeam", "Pirates")
					end
				end)
				task.wait(1)
			until hasTeam() or (os.clock() - started) > 30
		end)
	end

	-- Chờ tối đa 4s nếu nhân vật chưa spawn, tuyệt đối không treo vô hạn ở màn hình chọn Team
	local charWait = os.clock() + 4
	while not LocalPlayer.Character and os.clock() < charWait do
		task.wait(0.15)
	end
end

do
  ply = game.Players
  plr = ply.LocalPlayer
  local _initChar = plr.Character
  Root = _initChar and (_initChar:FindFirstChild("HumanoidRootPart") or _initChar:WaitForChild("HumanoidRootPart", 3)) or nil
  plr.CharacterAdded:Connect(function(newChar)
    local hrp = newChar:WaitForChild("HumanoidRootPart", 10)
    if hrp then
      Root = hrp
    end
  end)
  replicated = game:GetService("ReplicatedStorage")
  local _initData = plr:FindFirstChild("Data") or plr:WaitForChild("Data", 3)
  local _initLv = _initData and (_initData:FindFirstChild("Level") or _initData:WaitForChild("Level", 2))
  Lv = (_initLv and _initLv.Value) or 1
  TeleportService = game:GetService("TeleportService")
  TW = game:GetService("TweenService")
  Lighting = game:GetService("Lighting")
  Enemies = workspace:FindFirstChild("Enemies") or workspace:WaitForChild("Enemies", 3)
  vim1 = game:GetService("VirtualInputManager")
  vim2 = game:GetService("VirtualUser")
  TeamSelf = plr.Team
  RunSer = game:GetService("RunService")
  Stats = game:GetService("Stats")
  local _initEnergy = _initChar and _initChar:FindFirstChild("Energy")
  Energy = (_initEnergy and _initEnergy.Value) or 100
  BringConnections = {}
  BossList = {}
  MaterialList = {}
  NPCList = {}
  shouldTween = false
  SoulGuitar = false
  KenTest = true
  debug = _SkiMergeNativeDebug
  Brazier1 = false
  Brazier2 = false
  Brazier3 = false
  Sec = 0.1
  ClickState = 0
  Num_self = 25
end
QUEST_ACCEPT_GRACE = 1.5
alreadyTeleported = false
teleporting = false
farmRunning = false
lastQuestAccept = 0
print("[Sus DEBUG] Cho game load...")
do
	-- Hỗ trợ cả PC ("Main") lẫn Mobile / giao diện mới ("Main (minimal)") và không bị treo khi frame "Loading" đã đóng
	local _waitStart = os.clock()
	repeat
		local pg = plr and plr:FindFirstChild("PlayerGui")
		local mainGui = pg and (pg:FindFirstChild("Main") or pg:FindFirstChild("Main (minimal)"))
		if game:IsLoaded() and (mainGui ~= nil or (os.clock() - _waitStart) >= 5) then
			break
		end
		task.wait(0.2)
	until false
end
print("[Sus DEBUG] Game loaded xong")
World1 = game.PlaceId == 2753915549 or game.PlaceId == 85211729168715
World2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
World3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089
Sea = World1 or World2 or World3
Marines = function() replicated.Remotes.CommF_:InvokeServer("SetTeam","Marines") end
Pirates = function() replicated.Remotes.CommF_:InvokeServer("SetTeam","Pirates") end


local WORLD_TRAVEL_REMOTE = {
    [1] = "TravelMain",
    [2] = "TravelDressrosa",
    [3] = "TravelZou",
}

function TravelToWorld(worldNum)
    local remoteName = WORLD_TRAVEL_REMOTE[worldNum]
    if not remoteName then return false end
    local ok = pcall(function()
        replicated.Remotes.CommF_:InvokeServer(remoteName)
    end)
    return ok
end

if World1 then BossList = {"The Gorilla King","Bobby","The Saw","Yeti","Mob Leader","Vice Admiral","Saber Expert","Warden","Chief Warden","Swan","Magma Admiral","Fishman Lord","Wysper","Thunder God","Cyborg","Ice Admiral","Greybeard"}
elseif World2 then BossList = {"Diamond","Jeremy","Orbitus","Don Swan","Smoke Admiral","Awakened Ice Admiral","Tide Keeper","Darkbeard","Cursed Captain","Order"}
elseif World3 then BossList = {"Stone","Hydra Leader","Kilo Admiral","Captain Elephant","Beautiful Pirate","Cake Queen","Dough King","Longma","Soul Reaper","Tyrant of the Skies"}
end
if World1 then MaterialList = {"Leather + Scrap Metal", "Angel Wings", "Magma Ore", "Fish Tail"}
elseif World2 then MaterialList = {"Leather + Scrap Metal", "Radioactive Material", "Ectoplasm", "Mystic Droplet", "Magma Ore", "Vampire Fang"}
elseif World3 then MaterialList = {"Scrap Metal", "Demonic Wisp", "Conjured Cocoa", "Dragon Scale", "Gunpowder", "Fish Tail", "Mini Tusk"}
end
do
    local _mods = replicated:WaitForChild("Modules", 15) or replicated:FindFirstChild("Modules")
    local _net = _mods and (_mods:WaitForChild("Net", 15) or _mods:FindFirstChild("Net"))
    Remotes = {
        RFSubmarineWorkerSpeak = _net and _net:FindFirstChild("RF/SubmarineWorkerSpeak") or nil,
        RFJobsRemoteFunction = _net and _net:FindFirstChild("RF/JobsRemoteFunction") or nil,
        RFCraft = _net and (_net:FindFirstChild("RF/Craft") or _net:WaitForChild("RF/Craft", 5)) or nil
    }
end
DungeonTables = {"Flame","Ice","Quake","Light","Dark","String","Rumble","Magma","Human: Buddha","Sand","Bird: Phoenix","Dough"}
RenMon = {"Snow Lurker","Arctic Warrior","Hidden Key","Awakened Ice Admiral"}
CursedTables = {["Mob"] = "Mythological Pirate",["Mob2"] = "Cursed Skeleton","Hell's Messenger",["Mob3"] = "Cursed Skeleton","Heaven's Guardian"}
Past = {"Part","SpawnLocation","Terrain","WedgePart","MeshPart"}
BartMon = {"Swan Pirate","Jeremy"}
CitizenTable = {"Forest Pirate","Captain Elephant"}
Human_v3_Mob = {"Fajita","Jeremy","Diamond"}
AllBoats = {"Beast Hunter","Lantern","Guardian","Grand Brigade","Dinghy","Sloop","The Sentinel"}
mastery1 = {"Cookie Crafter"}
mastery2 = {"Reborn Skeleton"}
PosMsList = {["Pirate Millionaire"] = CFrame.new(-712.8272705078125, 98.5770492553711, 5711.9541015625),["Pistol Billionaire"] = CFrame.new(-723.4331665039062, 147.42906188964844, 5931.9931640625),["Dragon Crew Warrior"] = CFrame.new(7021.50439453125, 55.76270294189453, -730.1290893554688),["Dragon Crew Archer"] = CFrame.new(6625, 378, 244),["Female Islander"] = CFrame.new(4692.7939453125, 797.9766845703125, 858.8480224609375),["Venomous Assailant"] = CFrame.new(4902, 670, 39), ["Marine Commodore"] = CFrame.new(2401, 123, -7589),["Marine Rear Admiral"] = CFrame.new(3588, 229, -7085),["Fishman Raider"] = CFrame.new(-10941, 332, -8760),["Fishman Captain"] = CFrame.new(-11035, 332, -9087),["Forest Pirate"] = CFrame.new(-13446, 413, -7760),["Mythological Pirate"] = CFrame.new(-13510, 584, -6987),["Jungle Pirate"] = CFrame.new(-11778, 426, -10592),["Musketeer Pirate"] = CFrame.new(-13282, 496, -9565),["Reborn Skeleton"] = CFrame.new(-8764, 142, 5963),["Living Zombie"] = CFrame.new(-10227, 421, 6161),["Demonic Soul"] = CFrame.new(-9579, 6, 6194),["Posessed Mummy"] = CFrame.new(-9579, 6, 6194),["Peanut Scout"] = CFrame.new(-1993, 187, -10103),["Peanut President"] = CFrame.new(-2215, 159, -10474),["Ice Cream Chef"] = CFrame.new(-877, 118, -11032),["Ice Cream Commander"] = CFrame.new(-877, 118, -11032),["Cookie Crafter"] = CFrame.new(-2021, 38, -12028),["Cake Guard"] = CFrame.new(-2024, 38, -12026),["Baking Staff"] = CFrame.new(-1932, 38, -12848),["Head Baker"] = CFrame.new(-1932, 38, -12848),["Cocoa Warrior"] = CFrame.new(95, 73, -12309),["Chocolate Bar Battler"] = CFrame.new(647, 42, -12401),["Sweet Thief"] = CFrame.new(116, 36, -12478),["Candy Rebel"] = CFrame.new(47, 61, -12889),["Ghost"] = CFrame.new(5251, 5, 1111)}
EquipWeapon = function(text)
  if not text then return end
  if plr.Backpack:FindFirstChild(text) then
	plr.Character.Humanoid:EquipTool(plr.Backpack:FindFirstChild(text))
  end
end
weaponSc = function(weapon)
  for __in, v in pairs(plr.Backpack:GetChildren()) do
    if v:IsA("Tool") then
      if v.ToolTip == weapon then EquipWeapon(v.Name) end
    end
  end
end
pcall(function()
  local GM = SafeRequire(game:GetService("ReplicatedStorage"):WaitForChild("GuideModule", 5), nil)
  if type(GM) == "table" and type(GM.ChangeDisplayedNPC) == "function" then
    GM.ChangeDisplayedNPC = function() end
  end
end)
-- hookfunction(error, function()end)  -- tắt để debug
-- hookfunction(warn, function()end)   -- tắt để debug
HasQuest = function()
    local trackedFrame = game.Players.LocalPlayer.PlayerGui:FindFirstChild("TrackedQuestFrame")
    local frame = trackedFrame and trackedFrame:FindFirstChild("Frame")
    local header = frame and frame:FindFirstChild("header")
    local abandonBtn = header and header:FindFirstChild("abandonQuestButton")
    return abandonBtn and abandonBtn.Visible == true or false
end
-- Helper kiểm tra GUI hiển thị thật sự (tất cả cấp cha đều Visible / ScreenGui Enabled)
local function _FL_GuiTrulyVisible(obj)
    if not obj then return false end
    local pg = game.Players.LocalPlayer and game.Players.LocalPlayer:FindFirstChild("PlayerGui")
    local cur = obj
    while cur and cur ~= pg do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        if cur:IsA("LayerCollector") and not cur.Enabled then return false end
        cur = cur.Parent
    end
    return pg ~= nil and cur == pg
end

-- [2] GetQuestTitle (file gốc 513-518) — kiểm tra cả TrackedQuestFrame lẫn Main.Quest khi đang hiển thị thật
GetQuestTitle = function()
    local lp = game.Players.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    if not pg then return "" end

    local trackedFrame = pg:FindFirstChild("TrackedQuestFrame")
    local frame = trackedFrame and trackedFrame:FindFirstChild("Frame")
    if frame and _FL_GuiTrulyVisible(frame) then
        local parts = {}
        local titleLabel = frame:FindFirstChild("questTitle")
        if titleLabel and titleLabel:IsA("TextLabel") and _FL_GuiTrulyVisible(titleLabel) and titleLabel.Text ~= "" then
            table.insert(parts, titleLabel.Text)
        end
        for _, d in ipairs(frame:GetDescendants()) do
            if d:IsA("TextLabel") and d ~= titleLabel and _FL_GuiTrulyVisible(d) and d.Text ~= "" then
                table.insert(parts, d.Text)
            end
        end
        if #parts > 0 then
            return table.concat(parts, " | ")
        end
    end

    for _, mainName in ipairs({"Main", "Main (minimal)"}) do
        local main = pg:FindFirstChild(mainName)
        local q = main and main:FindFirstChild("Quest")
        if q and _FL_GuiTrulyVisible(q) then
            local c = q:FindFirstChild("Container")
            local qt = c and c:FindFirstChild("QuestTitle")
            local tl = qt and qt:FindFirstChild("Title")
            if tl and tl.Text ~= "" then
                return tl.Text
            end
        end
    end
    return ""
end
Rock = workspace:FindFirstChild("Rocks")
if Rock then Rock:Destroy()end
gay = (function()
  local lightingLayers = nil
  local lighting = game:GetService("Lighting")
  lightingLayers = lighting:FindFirstChild("LightingLayers")

  if lightingLayers then
    local darkFog = lightingLayers:FindFirstChild("DarkFog")
    if darkFog then darkFog:Destroy() end
  end
end)()       -- ← thêm dòng này
-- deg
Attack = {}
Attack.__index = Attack
Attack.Alive = function(model)
    if not model or not model.Parent then return end
    local Humanoid = model:FindFirstChild("Humanoid")
    return Humanoid and Humanoid.Health > 0
end
Attack.Pos = function(model, dist) return (Root.Position - model.Position).Magnitude <= dist end
Attack.Dist = function(model,dist) return (Root.Position - model:FindFirstChild("HumanoidRootPart").Position).Magnitude <= dist end
Attack.DistH = function(model,dist) return (Root.Position - model:FindFirstChild("HumanoidRootPart").Position).Magnitude > dist end




local function _Attack_Common(model, success)
    local imported = getgenv().SusImported
    if imported then return imported.Kill(model, success) end
end

Attack.Kill     = function(model, Succes) _Attack_Common(model, Succes) end
Attack.Kill2    = function(model, Succes) _Attack_Common(model, Succes) end
Attack.dungeon  = function(model, Succes) _Attack_Common(model, Succes) end
Attack.Sword    = function(model, Succes)
    _Attack_Common(model, Succes)
    weaponSc("Sword")
end

-- Mastery finishers removed.
-- KillSea giữ logic bay lên trời (không gom đất liền)
Attack.KillSea = function(model,Succes)
  if model and model.Parent and Succes then
    if not model:GetAttribute("Locked") then model:SetAttribute("Locked",model.HumanoidRootPart.CFrame) end
    PosMon = model:GetAttribute("Locked").Position
    EquipWeapon(_G.SelectWeapon)
    local Equipped = game.Players.LocalPlayer.Character:FindFirstChildOfClass("Tool")
    if not Equipped then return end
    local ToolTip = Equipped.ToolTip
    if ToolTip == "Blox Fruit" then
        _tp(model.HumanoidRootPart.CFrame * CFrame.new(0,10,0) * CFrame.Angles(0,math.rad(90),0))
    else
        notween(model.HumanoidRootPart.CFrame * CFrame.new(0,50,8)) wait(.85)
        notween(model.HumanoidRootPart.CFrame * CFrame.new(0,400,0)) wait(1)
    end
  end
end

statsSetings = function(Num, value)
  if Num == "Melee" then
    if plr.Data.Points.Value ~= 0 then replicated.Remotes.CommF_:InvokeServer("AddPoint","Melee",value) end
  elseif Num == "Defense" then
    if plr.Data.Points.Value ~= 0 then replicated.Remotes.CommF_:InvokeServer("AddPoint","Defense",value) end
  elseif Num == "Sword" then
    if plr.Data.Points.Value ~= 0 then replicated.Remotes.CommF_:InvokeServer("AddPoint","Sword",value) end
  elseif Num == "Gun" then
    if plr.Data.Points.Value ~= 0 then replicated.Remotes.CommF_:InvokeServer("AddPoint","Gun",value) end
  elseif Num == "Devil" then
    if plr.Data.Points.Value ~= 0 then replicated.Remotes.CommF_:InvokeServer("AddPoint","Demon Fruit",value) end
  end
end

Settings = Settings or {}
Settings["Bring Mob"] = Settings["Bring Mob"] ~= false
Settings["Bring Mob Count"] = Settings["Bring Mob Count"] or 2

Useskills = function(weapon, skill)
  if weapon == "Melee" then
    weaponSc("Melee")
    if skill == "Z" then
      vim1:SendKeyEvent(true, "Z", false, game);
      vim1:SendKeyEvent(false, "Z", false, game);
    elseif skill == "X" then
      vim1:SendKeyEvent(true, "X", false, game);
      vim1:SendKeyEvent(false, "X", false, game);
    elseif skill == "C" then
      vim1:SendKeyEvent(true, "C", false, game);
      vim1:SendKeyEvent(false, "C", false, game);
    end
  elseif weapon == "Sword" then
    weaponSc("Sword")
    if skill == "Z" then
      vim1:SendKeyEvent(true, "Z", false, game);
      vim1:SendKeyEvent(false, "Z", false, game);
    elseif skill == "X" then
      vim1:SendKeyEvent(true, "X", false, game);
      vim1:SendKeyEvent(false, "X", false, game);
    end
  elseif weapon == "Blox Fruit" then
    weaponSc("Blox Fruit")
    if skill == "Z" then
      vim1:SendKeyEvent(true, "Z", false, game);
      vim1:SendKeyEvent(false, "Z", false, game);
    elseif skill == "X" then
      vim1:SendKeyEvent(true, "X", false, game);
      vim1:SendKeyEvent(false, "X", false, game);
    elseif skill == "C" then
      vim1:SendKeyEvent(true, "C", false, game);
      vim1:SendKeyEvent(false, "C", false, game);        
    elseif skill == "V" then
      vim1:SendKeyEvent(true, "V", false, game);
      vim1:SendKeyEvent(false, "V", false, game);
    end
  elseif weapon == "Gun" then
    weaponSc("Gun")
    if skill == "Z" then
      vim1:SendKeyEvent(true, "Z", false, game);
      vim1:SendKeyEvent(false, "Z", false, game);
    elseif skill == "X" then
      vim1:SendKeyEvent(true, "X", false, game);
      vim1:SendKeyEvent(false, "X", false, game);
    end
  end
  if weapon == "nil" and skill == "Y" then
    vim1:SendKeyEvent(true, "Y", false, game);
    vim1:SendKeyEvent(false, "Y", false, game);
  end
end
getgenv().AimSkill = false
getgenv().AimRadius = 2500
getgenv().AimPos = nil
getgenv().AimTarget = nil 
-- Biến này sẽ chứa Player được chọn từ Dropdown
getgenv().SelectedPlayer = nil 

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local RunService = game:GetService("RunService")

-- Hàm lấy vị trí mục tiêu
local function GetTarget()
    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return nil end

    -- ƯU TIÊN 1: Nếu có mục tiêu được chọn từ Dropdown
    if getgenv().SelectedPlayer then
        local p = getgenv().SelectedPlayer
        if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") then
            if p.Character.Humanoid.Health > 0 then
                return p.Character.HumanoidRootPart
            end
        end
    end

    -- ƯU TIÊN 2: Nếu không chọn ai hoặc người đó chết/thoát, tự động quét người gần nhất (Optional)
    -- Nếu bạn CHỈ muốn bắn người chọn trong Dropdown, hãy xóa phần code dưới này
    local closestPart = nil
    local shortestDistance = getgenv().AimRadius

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer 
           and player.Character 
           and player.Character:FindFirstChild("HumanoidRootPart") 
           and player.Character:FindFirstChild("Humanoid") 
           and player.Character.Humanoid.Health > 0 
           and player.Team ~= LocalPlayer.Team then
            
            local targetRoot = player.Character.HumanoidRootPart
            local distance = (myChar.HumanoidRootPart.Position - targetRoot.Position).Magnitude

            if distance < shortestDistance then
                closestPart = targetRoot
                shortestDistance = distance
            end
        end
    end
    return closestPart
end

-- [LAGFIX #6] AimSkill: throttle 0.05s thay vì mỗi Heartbeat
local _aimLast = 0
RunService.Heartbeat:Connect(function()
    if getgenv().AimSkill then
        local _aimNow = tick()
        if _aimNow - _aimLast < 0.05 then return end
        _aimLast = _aimNow
        local targetPart = GetTarget()
        if targetPart then
            getgenv().AimTarget = targetPart
            getgenv().AimPos = targetPart.Position 
        else
            getgenv().AimTarget = nil
            getgenv().AimPos = nil
        end
    end
end)

-- [Giữ nguyên phần Metatable Hook bên dưới của bạn]
if getrawmetatable then pcall(function()
local MT = getrawmetatable(game)
local OldNameCall = MT.__namecall
local OldIndex = MT.__index
setreadonly(MT, false)

MT.__index = newcclosure(function(self, key)
    if getgenv().AimSkill and getgenv().AimPos and getgenv().AimTarget then
        if self == Mouse then
            if key == "Hit" or key == "hit" then
                return CFrame.new(getgenv().AimPos)
            elseif key == "Target" or key == "target" then
                return getgenv().AimTarget
            end
        end
    end
    return OldIndex(self, key)
end)

MT.__namecall = newcclosure(function(self, ...)
    local Method = getnamecallmethod()
    local Args = {...}
    if getgenv().AimSkill and getgenv().AimPos then
        if Method == "FireServer" or Method == "InvokeServer" then
            for i, v in pairs(Args) do
                if typeof(v) == "Vector3" then
                    Args[i] = getgenv().AimPos
                elseif typeof(v) == "CFrame" then
                    Args[i] = CFrame.new(getgenv().AimPos)
                end
            end
            return OldNameCall(self, unpack(Args))
        end
    end
    return OldNameCall(self, ...)
end)
setreadonly(MT, true)
end) end
GetConnectionEnemies = function(a)
  for i,v in pairs(replicated:GetChildren()) do
    if v:IsA("Model") and  ((typeof(a) == "table" and table.find(a, v.Name)) or v.Name == a) and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
      return v
    end
  end
  for i,v in next,game.Workspace.Enemies:GetChildren() do
    if v:IsA("Model") and ((typeof(a) == "table" and table.find(a, v.Name)) or v.Name == a)  and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
      return v
    end
  end
end
LowCpu = function()
  local decalsyeeted = true
  local g = game
  local w = g.Workspace
  local l = g.Lighting
  local t = w.Terrain
  t.WaterWaveSize = 0
  t.WaterWaveSpeed = 0
  t.WaterReflectance = 0
  t.WaterTransparency = 0
  l.GlobalShadows = false
  l.FogEnd = 9e9
  l.Brightness = 0
  settings().Rendering.QualityLevel = "Level01"
  for i, v in pairs(g:GetDescendants()) do
    if v:IsA("Part") or v:IsA("Union") or v:IsA("CornerWedgePart") or v:IsA("TrussPart") then
      v.Material = "Plastic"
      v.Reflectance = 0
    elseif v:IsA("Decal") or v:IsA("Texture") and decalsyeeted then
      v.Transparency = 1
    elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
      v.Lifetime = NumberRange.new(0)
    elseif v:IsA("Explosion") then
      v.BlastPressure = 1
      v.BlastRadius = 1
    elseif v:IsA("Fire") or v:IsA("SpotLight") or v:IsA("Smoke") or v:IsA("Sparkles") then
      v.Enabled = false
    elseif v:IsA("MeshPart") then
      v.Material = "Plastic"
      v.Reflectance = 0
      v.TextureID = 10385902758728957
    end
  end
  for i, e in pairs(l:GetChildren()) do
    if e:IsA("BlurEffect") or e:IsA("SunRaysEffect") or e:IsA("ColorCorrectionEffect") or e:IsA("BloomEffect") or e:IsA("DepthOfFieldEffect") then
      e.Enabled = false
    end
  end
end
CheckF = function()
  if GetBP("Dragon-Dragon") or GetBP("Gas-Gas") or GetBP("Yeti-Yeti") or GetBP("Kitsune-Kitsune") or GetBP("T-Rex-T-Rex") then return true end
end
CheckBoat = function()
  for i, v in pairs(workspace.Boats:GetChildren()) do
    if tostring(v.Owner.Value) == tostring(plr.Name) then
      return v    
end;
  end;
  return false
end;
CheckEnemiesBoat = function()
  for _,v in pairs(workspace.Enemies:GetChildren()) do
    if (v.Name == "FishBoat") and v:FindFirstChild("Health").Value > 0 then
      return true    
end;
  end;
  return false
end;
CheckPirateGrandBrigade = function()
  for _,v in pairs(workspace.Enemies:GetChildren()) do
    if (v.Name == "PirateGrandBrigade" or v.Name == "PirateBrigade") and v:FindFirstChild("Health").Value > 0 then
      return true
    end
  end
  return false
end
CheckShark = function()
  for _,v in pairs(workspace.Enemies:GetChildren()) do
    if v.Name == "Shark" and Attack.Alive(v) then
      return true    
end;
  end;
  return false
end;
CheckTerrorShark = function()
  for _,v in pairs(workspace.Enemies:GetChildren()) do
    if v.Name == "Terrorshark" and Attack.Alive(v) then
      return true    
end;
  end;
  return false
end;
CheckPiranha = function()
  for _,v in pairs(workspace.Enemies:GetChildren()) do
    if v.Name == "Piranha" and Attack.Alive(v) then
      return true    
end;
  end;
  return false
end;
CheckFishCrew = function()
  for _,v in pairs(workspace.Enemies:GetChildren()) do
    if (v.Name == "Fish Crew Member" or v.Name == "Haunted Crew Member") and Attack.Alive(v) then
      return true    
end;
  end;
  return false
end;
CheckHauntedCrew = function()
  for _,v in pairs(workspace.Enemies:GetChildren()) do
    if (v.Name == "Haunted Crew Member") and Attack.Alive(v) then
      return true    
end;
  end;
  return false
end;
CheckSeaBeast = function()
  if workspace.SeaBeasts:FindFirstChild("SeaBeast1") then
    return true  
end;
  return false
end;
CheckLeviathan = function()
  if workspace.SeaBeasts:FindFirstChild("Leviathan") then
    return true  
end;
  return false
end;
UpdStFruit = function()
  for z,x in next, plr.Backpack:GetChildren() do
  StoreFruit = x:FindFirstChild("EatRemote", true)
    if StoreFruit then
      replicated.Remotes.CommF_:InvokeServer("StoreFruit",StoreFruit.Parent:GetAttribute("OriginalName"),
      plr.Backpack:FindFirstChild(x.Name))
    end
  end
end
collectFruits = function(Succes)
  if Succes then
    local Character = plr.Character
    for _,v1 in pairs(workspace:GetChildren()) do
    if string.find(v1.Name, "Fruit") then v1.Handle.CFrame = Character.HumanoidRootPart.CFrame end
    end
  end
end
Getmoon = function()
  if World1 then
    return Lighting.FantasySky.MoonTextureId
  elseif World2 then
    return Lighting.FantasySky.MoonTextureId
  elseif World3 then
    return Lighting.Sky.MoonTextureId
  end
end
DropFruits = function()
  for _,v3 in next, plr.Backpack:GetChildren() do
    if string.find(v3.Name, "Fruit") then
      EquipWeapon(v3.Name) wait(.1)
      if plr.PlayerGui.Main.Dialogue.Visible == true then plr.PlayerGui.Main.Dialogue.Visible = false end EquipWeapon(v3.Name) plr.Character:FindFirstChild(v3.Name).EatRemote:InvokeServer("Drop")
    end
  end
  for a,b2 in pairs(plr.Character:GetChildren()) do
    if string.find(b2.Name, "Fruit") then EquipWeapon(b2.Name) wait(.1)
    if plr.PlayerGui.Main.Dialogue.Visible == true then plr.PlayerGui.Main.Dialogue.Visible = false end EquipWeapon(b2.Name) plr.Character:FindFirstChild(b2.Name).EatRemote:InvokeServer("Drop")
    end
  end
end
GetBP = function(v)
  return plr.Backpack:FindFirstChild(v) or plr.Character:FindFirstChild(v)
end
local _invCache, _invCacheAt = nil, 0
local function GetCachedInventory()
  if not _invCache or (os.clock() - _invCacheAt) >= 3 then
    local ok, data = pcall(function() return replicated.Remotes.CommF_:InvokeServer("getInventory") end)
    if ok and type(data) == "table" then
      _invCache = data
      _invCacheAt = os.clock()
    end
  end
  return _invCache or {}
end
GetIn = function(Name)
  if (plr.Character and plr.Character:FindFirstChild(Name)) or (plr.Backpack and plr.Backpack:FindFirstChild(Name)) then
    return true
  end
  for _, v1 in pairs(GetCachedInventory()) do
    if type(v1) == "table" and v1.Name == Name then
      return true
    end
  end
  return false
end
GetM = function(Name)
  for _, tab in pairs(GetCachedInventory()) do
    if type(tab) == "table" and tab.Type == "Material" and tab.Name == Name then
      return tab.Count
    end
  end
  return 0
end
GetWP = function(nametool)
  if (plr.Character and plr.Character:FindFirstChild(nametool)) or (plr.Backpack and plr.Backpack:FindFirstChild(nametool)) then
    return true
  end
  for _, v4 in pairs(GetCachedInventory()) do
    if type(v4) == "table" and v4.Type == "Sword" and v4.Name == nametool then
      return true
    end
  end
  return false
end
getInfinity_Ability = function(Method, Var)
  if not Root then return end
  if Method == "Soru" and Var then
    for _,gc in next, getgc() do
      if plr.Character.Soru then
        if ((typeof(gc) == "function") and (getfenv(gc).script == plr.Character.Soru)) then
          for _, v in next, getupvalues(gc) do
            if (typeof(v) == "table") then
              repeat wait(Sec) v.LastUse = 0 until not Var or (plr.Character.Humanoid.Health <= 0)
            end
          end
        end
      end
    end    
  elseif Method == "Energy" and Var then
    plr.Character.Energy.Changed:connect(function()
      if Var then plr.Character.Energy.Value = Energy end 
    end)
  elseif Method == "Observation" and Var then
    local VisionRadius = plr.VisionRadius
    VisionRadius.Value = math.huge
  end
end
Hop = function()
  pcall(function()
    for count = math.random(1, math.random(40, 75)), 100 do
      local remote = replicated.__ServerBrowser:InvokeServer(count)
	  for _, v in next, remote do
	  if tonumber(v['Count']) < 12 then TeleportService:TeleportToPlaceInstance(game.PlaceId, _) end
	  end    
    end
  end)
end
block = Instance.new("Part", workspace)
block.Size = Vector3.new(1, 1, 1)
block.Name = "Rip_Indra"
block.Anchored = true
block.CanCollide = false
block.CanTouch = false
block.Transparency = 1
blockfind = workspace:FindFirstChild(block.Name)
if blockfind and blockfind ~= block then blockfind:Destroy() end



-- TWEEN TELEPORT SYSTEM (đã lược bỏ toàn bộ bypass/portal/request)
-- Chỉ giữ lại cơ chế tween di chuyển mượt

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local Realm = SafeRequire(game:GetService("ReplicatedStorage"):FindFirstChild("Util") and game.ReplicatedStorage.Util:FindFirstChild("Realm"), { safeGetCurrentSeaAsync = function() return "" end })

local plr = Players.LocalPlayer
local sea = string.upper(Realm.safeGetCurrentSeaAsync() or "")

local currentTween, lastTweenTarget
local tweenActive = false
local lastTPTime = tick()
local recentlySpawn = 0

local sea1 = game.PlaceId == 2753915549 or game.PlaceId == 85211729168715
local sea2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
local sea3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089

local LPH_JIT_MAX = LPH_JIT_MAX or function(f) return f end

local CommF_ = function(...)
    return RS.Remotes.CommF_:InvokeServer(...)
end

-- CHUYỂN ĐỔI VECTOR3/CFRAME
local function Convert_To_CFrame(v)
    local t = typeof(v)
    return t == "Vector3" and CFrame.new(v) or t == "CFrame" and v
end

-- XÓA TWEEN HIỆN TẠI
local function clearTween()
    if currentTween then
        currentTween:Cancel()
        currentTween = nil
    end
    tweenActive = false
    lastTweenTarget = nil
end

function StopTween()
    clearTween()
end

-- TÍNH KHOẢNG CÁCH
local function getdis(a, b)
    local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return 9e9 end
    b = b or hrp.Position
    return (Vector3.new(a.X, b.Y, a.Z) - b).Magnitude
end

local function Distance(a, b, noHeight)
    local va = Vector3.new(a.X, noHeight and 0 or a.Y, a.Z)
    if not b then
        repeat
            task.wait(.5)
            local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            if r then b = r.Position end
        until b
    end
    local vb = Vector3.new(b.X, noHeight and 0 or b.Y, b.Z)
    return (va - vb).Magnitude
end

-- KIỂM TRA TRẠNG THÁI PLAYER
local function Is_player_ready()
    local c = plr.Character
    return c and c:FindFirstChild("Humanoid") and c:FindFirstChild("HumanoidRootPart") and c.Humanoid.Health > 0
end

local function Is_raiding()
    return plr.PlayerGui.Main.TopHUDList.RaidTimer.Visible
end

local function Check_raid_chip()
    local function has(c)
        for _, v in ipairs(c:GetChildren()) do
            if v:IsA("Tool") and v.Name:lower():find("microchip") then return true end
        end
    end
    return has(plr.Backpack) or has(plr.Character)
end

local function Check_fruit_inventory()
    local function has(c)
        for _, v in ipairs(c:GetChildren()) do
            if v:IsA("Tool") and v.Name:lower():find("fruit") then return true end
        end
    end
    return has(plr.Backpack) or has(plr.Character)
end

local function Check_Inventory(...)
    local toolsToCheck = { ... }
    for _, n in pairs(toolsToCheck) do
        if plr.Backpack:FindFirstChild(n) or plr.Character:FindFirstChild(n) then return true end
    end
end

-- Farm Level noclip: enforce before physics, not only on the toggle's rising edge.
-- Cache body/accessory parts; do not rescan the entire character every frame.
local LevelClipCharacter
local LevelClipParts = {}
local LevelClipConnections = {}
local LevelClipApplied = false
local function RestoreLevelClip()
    for part, original in pairs(LevelClipParts) do
        if part.Parent then part.CanCollide = original end
    end
    LevelClipApplied = false
end
local function TrackLevelClipCharacter(character)
    if LevelClipCharacter == character then return end
    for _, connection in ipairs(LevelClipConnections) do connection:Disconnect() end
    LevelClipConnections = {}
    if LevelClipApplied then RestoreLevelClip() end
    LevelClipParts = {}
    LevelClipCharacter = character
    if not character then return end
    local function add(part)
        if part:IsA("BasePart") and LevelClipParts[part] == nil then
            LevelClipParts[part] = part.CanCollide
            if _G.Level then part.CanCollide = false; LevelClipApplied = true end
        end
    end
    for _, part in ipairs(character:GetDescendants()) do add(part) end
    table.insert(LevelClipConnections, character.DescendantAdded:Connect(add))
    table.insert(LevelClipConnections, character.DescendantRemoving:Connect(function(part)
        local original = LevelClipParts[part]
        if original ~= nil then
            if LevelClipApplied then part.CanCollide = original end
            LevelClipParts[part] = nil
        end
    end))
end
TrackLevelClipCharacter(plr.Character)
plr.CharacterAdded:Connect(TrackLevelClipCharacter)
game:GetService("RunService").Stepped:Connect(function()
    TrackLevelClipCharacter(plr.Character)
    if not LevelClipCharacter then return end
    if _G.Level then
        LevelClipApplied = true
        for part in pairs(LevelClipParts) do
            if part.Parent and part.CanCollide then part.CanCollide = false end
        end
    elseif LevelClipApplied and not shouldTween and not tweenActive then
        -- Do not restore collisions while another host auto still owns movement.
        RestoreLevelClip()
    end
end)

-- NOCLIP
local function noclip(char, state)
    if not char then return end
    -- Near-target / timeout cleanup must not re-enable collision during Level farm.
    if state and _G.Level and char == plr.Character then state = false end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = state end
    end
end

-- RESET KHI RESPAWN
plr.CharacterAdded:Connect(function()
    clearTween()
    task.wait(.5)
end)

-- HÀM TWEEN TELEPORT CHÍNH
local function old_tp(...)
    local target = Convert_To_CFrame(...)
    local options = select(2, ...)
    local meleeSafe = type(options) == "table" and options.BuyMeleeSafe == true
    if not target or not Is_player_ready() then return end

    local char = plr.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then return end

    local now = tick()
    local pos = target.Position
    local dist = (pos - root.Position).Magnitude
    lastTPTime = now

    -- Nếu khoảng cách xa, tự động respawn tại spawn gần đích hơn
    if not meleeSafe and dist >= 1500 and now - recentlySpawn > 15 and not Is_raiding() and not Check_raid_chip() and not Check_fruit_inventory() and not Check_Inventory(
        "God's Chalice", "Red Key", "Fruit", "Apple", "Banana", "Pineapple", "Flower 1", "Flower 2", "Flower 3", "Fist of Darkness", "Sweet Chalice"
    ) then
        local worigin = workspace:FindFirstChild("_WorldOrigin") or workspace:FindFirstChild("WorldOrigin")
        local spawns = worigin and worigin:FindFirstChild("PlayerSpawns") and worigin.PlayerSpawns:FindFirstChild(plr.Team.Name)
        if spawns then
            local bestSpawn, bestDist
            for _, v in ipairs(spawns:GetChildren()) do
                local d = (pos - v:GetPivot().Position).Magnitude
                if not bestDist or d < bestDist then bestSpawn, bestDist = v, d end
            end
            if bestSpawn and bestDist < 2500 and bestDist < dist - 1250 then
                local data = plr:FindFirstChild("Data")
                local lso = plr:FindFirstChild("LastSpawnPoint") or (data and data:FindFirstChild("LastSpawnPoint"))
                if lso then
                    clearTween()
                    task.spawn(function()
                        for _ = 1, 5 do
                            pcall(CommF_, "SetLastSpawnPoint", bestSpawn.Name)
                            if lso.Value == bestSpawn.Name then
                                for i = 1, 5 do
                                    local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
                                    if h then
                                        h.Health = -999
                                        h:TakeDamage(999999)
                                        h:ChangeState(Enum.HumanoidStateType.Dead)
                                    end
                                    task.wait()
                                end
                                recentlySpawn = tick()
                                break
                            end
                            task.wait(.2)
                        end
                    end)
                    if lso.Value == bestSpawn.Name then return end
                end
            end
        end
    end

    -- Nếu đang tween đến cùng mục tiêu thì bỏ qua
    if tweenActive and lastTweenTarget and (pos - lastTweenTarget.Position).Magnitude < 3 then
        if not meleeSafe and not _G.Level then return end
        -- Level / Buy Melee must retry a finished tween after a server correction.
        if currentTween and currentTween.PlaybackState == Enum.PlaybackState.Playing then return end
    end

    clearTween()

    -- Nếu đã ở gần đích
    if meleeSafe then
        -- Buy Melee: keep the exact NPC-relative offset, never snap/respawn.
        if dist < 1 then return end
    elseif dist < 15 then
        root.CFrame = target + Vector3.new(0, 3, 0)
        return
    end

    -- Bắt đầu tween
    local SPEED = 195
    tweenActive = true
    lastTweenTarget = target
    noclip(char, false)
    local dist2 = (root.Position - target.Position).Magnitude
    local t = dist2 / SPEED
    currentTween = TweenService:Create(
        root,
        TweenInfo.new(t, Enum.EasingStyle.Linear),
        { CFrame = target }
    )
    currentTween:Play()

    -- Monitor: nếu quá 2 giây không cập nhật hoặc chết thì dừng tween
    local env = getgenv()
    if not env.TweenMonitor then
        env.TweenMonitor = true
        task.spawn(function()
            while env.TweenMonitor do
                if tick() - lastTPTime > 2 or not plr.Character or not hum or hum.Health <= 0 then
                    clearTween()
                    if plr.Character then noclip(plr.Character, true) end
                    env.TweenMonitor = false
                    break
                end
                task.wait(.3)
            end
        end)
    end
end

-- HÀM TELEPORT CHÍNH (đã lược bỏ portal/request bypass)
function _tp(pos, ...)
    local target = typeof(pos) == "CFrame" and pos or CFrame.new(pos)
    local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local dist = (target.Position - root.Position).Magnitude

    -- Buy Melee opts into smooth 3D travel, including the final 100 studs.
    local options = select(1, ...)
    if type(options) == "table" and options.BuyMeleeSafe == true then
        return old_tp(target, options)
    end

    -- Nếu gần thì đặt thẳng, không cần tween
    if dist < 100 then
        clearTween()
        noclip(plr.Character, true)
        root.CFrame = target + Vector3.new(0, 3, 0)
        return
    end

    -- Luôn dùng tween, không dùng portal/request bypass
    return old_tp(target, ...)
end




-- Old FastAttack workers replaced by imported ClickM1/AttackFunction.
-- [LAGFIX #3] Noclip: tăng interval 0.05→0.15s, chỉ set CanCollide khi trạng thái thay đổi
local _noclipWasActive = false
task.spawn(function()
  while task.wait(0.15) do
    pcall(function()
      local char = plr.Character
      if not char then return end
      local hrp = char:FindFirstChild("HumanoidRootPart")
      if not hrp then return end
      local imported = getgenv().SusImported
      if imported and imported.SecretQuestPhysicsPaused and imported.SecretQuestPhysicsPaused() then
        shouldTween = false
        local clip = hrp:FindFirstChild("BodyClip")
        if clip then clip:Destroy() end
        _noclipWasActive = false
        return
      end
      local hum = char:FindFirstChildOfClass("Humanoid")
      if hum and (hum.Sit or hum.SeatPart ~= nil) then
        local bc = hrp:FindFirstChild("BodyClip")
        if bc then bc:Destroy() end
        return
      end
      if _G.SailBoat_Hydra or _G.WardenBoss or _G.AutoFactory or _G.HighestMirage or _G.HCM or _G.PGB or _G.Leviathan1 or _G.UPGDrago or _G.Complete_Trials or _G.TpDrago_Prehis or _G.BuyDrago or _G.AutoFireFlowers or _G.DT_Uzoth or _G.AutoBerry or _G.Prehis_Find or _G.Prehis_Skills or _G.Prehis_DB or _G.Prehis_DE or _G.FarmBlazeEM or _G.Dojoo or _G.CollectPresent or _G.AutoLawKak or _G.TpLab or _G.AutoPhoenixF or _G.AutoFarmChest or _G.AutoHytHallow or _G.LongsWord or _G.BlackSpikey or _G.AutoHolyTorch or _G.TrainDrago  or _G.AutoSaber or _G.CitizenQuest or _G.AutoEctoplasm or _G.KeysRen or _G.Auto_Rainbow_Haki or _G.obsFarm or _G.AutoBigmom or _G.Doughv2 or _G.AuraBoss or _G.Raiding or _G.Auto_Cavender or _G.TpPly or _G.Bartilo_Quest or _G.Level or _G.Dungeonh or _G.FarmEliteHunt or _G.AutoZou or _G.AutoFarm_Bone or getgenv().AutoMaterial or _G.CraftVM or _G.FrozenTP or _G.TPDoor or _G.AcientOne or _G.AutoFarmNear or _G.AutoRaidCastle or _G.DarkBladev3 or _G.AutoFarmRaid or _G.Auto_Cake_Prince or _G.Addealer or _G.TPNpc or _G.TwinHook or _G.FindMirage or _G.FarmChestM or _G.Shark or _G.TerrorShark or _G.Piranha or _G.MobCrew or _G.SeaBeast1 or _G.FishBoat or _G.AutoPole or _G.AutoPoleV2 or _G.Auto_SuperHuman or _G.AutoDeathStep or _G.Auto_SharkMan_Karate or _G.Auto_Electric_Claw or _G.AutoDragonTalon or _G.Auto_Def_DarkCoat or _G.Auto_God_Human or _G.Auto_Tushita or _G.AutoMatSoul or _G.AutoKenVTWO or _G.AutoSerpentBow or _G.AutoFMon or _G.Auto_Soul_Guitar or _G.TPGEAR or _G.AutoSaw or _G.AutoTridentW2 or _G.Auto_StartRaid or _G.AutoEvoRace or _G.AutoGetQuestBounty or _G.MarinesCoat or _G.TravelDres or _G.Defeating or _G.DummyMan or _G.Auto_Yama or _G.Auto_SwanGG or _G.SwanCoat or _G.AutoEcBoss or _G.Auto_Mink or _G.Auto_Human or _G.Auto_Skypiea or _G.Auto_Fish or _G.CDK_TS or _G.CDK_YM or _G.CDK or _G.AutoFarmGodChalice or _G.AutoFistDarkness or _G.AutoMiror or _G.Teleport or _G.AutoKilo or _G.AutoGetUsoap or _G.Praying or _G.TryLucky or _G.AutoColShad or _G.AutoUnHaki or _G.Auto_DonAcces or _G.AutoRipIngay or _G.AutoRip_indra or _G.DragoV3 or _G.DragoV1 or _G.SailBoats or NextIs or _G.FarmGodChalice or _G.IceBossRen or senth or senth2 or _G.Lvthan or _G.beasthunter or _G.DangerLV or _G.Relic123 or _G.tweenKitsune or _G.Collect_Ember or _G.AutofindKitIs or _G.snaguine or _G.TwFruits or _G.tweenKitShrine or _G.Tp_LgS or _G.Tp_MasterA or _G.tweenShrine or getgenv().AutoFarmBoss or getgenv().AutoFarmAllBoss or _G.AutoFishSlap or getgenv().FarmTyrant or getgenv().FarmPhaBinh or getgenv().UpgradeRaceV2 or _G.AutoSpawnCP or _G.AutoBerryH or _G.AutoChestBP or _G.FarmEliteHop or _G.AutoHop_Dough or _G.AutoDoughKing or _G.AutoChipFruit or _G.AutoChipBeli or _G.StartEvent or _G.AutoTrickOrTreat or _G.FarmUnboundWerewolf or (getgenv().SusImported and getgenv().SusImported.ToggleNoclip()) then
        shouldTween = true
        if not hrp:FindFirstChild("BodyClip") then
          local Noclip = Instance.new("BodyVelocity")
          Noclip.Name = "BodyClip"
          Noclip.Parent = hrp
          Noclip.MaxForce = Vector3.new(100000,100000,100000)
          Noclip.Velocity = Vector3.new(0,0,0)
        end
        if not char:FindFirstChild("highlight") then
          local Test = Instance.new("Highlight")
          Test.Name = "highlight"
          Test.Enabled = true
          Test.FillColor = Color3.fromRGB(0,0,0)
Test.OutlineColor = Color3.fromRGB(0,0,0)
          Test.FillTransparency = 0.5
          Test.OutlineTransparency = 0.2
          Test.Parent = char
        end
        -- Chỉ scan GetDescendants khi vừa bật (state change), không set lại mỗi tick
        if not _noclipWasActive then
          for _, no in pairs(char:GetDescendants()) do
            if no:IsA("BasePart") then no.CanCollide = false end
          end
          _noclipWasActive = true
        end
      else
        shouldTween = false
        if _noclipWasActive then
          local bc = hrp:FindFirstChild("BodyClip")
          if bc then bc:Destroy() end
          local hl = char:FindFirstChild("highlight")
          if hl then hl:Destroy() end
          _noclipWasActive = false
        end
      end
    end)
  end
end)
QuestB=function()if World1 then if _G.FindBoss=="The Gorilla King"then bMon="The Gorilla King"Qname="JungleQuest"Qdata=3;PosQBoss=CFrame.new(-1601.6553955078,36.85213470459,153.38809204102)PosB=CFrame.new(-1088.75977,8.13463783,-488.559906,-0.707134247,0,0.707079291,0,1,0,-0.707079291,0,-0.707134247)elseif _G.FindBoss=="Bobby"then bMon="Bobby"Qname="BuggyQuest1"Qdata=3;PosQBoss=CFrame.new(-1140.1761474609,4.752049446106,3827.4057617188)PosB=CFrame.new(-1087.3760986328,46.949409484863,4040.1462402344)elseif _G.FindBoss=="The Saw"then bMon="The Saw"PosB=CFrame.new(-784.89715576172,72.427383422852,1603.5822753906)elseif _G.FindBoss=="Yeti"then bMon="Yeti"Qname="SnowQuest"Qdata=3;PosQBoss=CFrame.new(1386.8073730469,87.272789001465,-1298.3576660156)PosB=CFrame.new(1218.7956542969,138.01184082031,-1488.0262451172)elseif _G.FindBoss=="Mob Leader"then bMon="Mob Leader"PosB=CFrame.new(-2844.7307128906,7.4180502891541,5356.6723632813)elseif _G.FindBoss=="Vice Admiral"then bMon="Vice Admiral"Qname="MarineQuest2"Qdata=2;PosQBoss=CFrame.new(-5036.2465820313,28.677835464478,4324.56640625)PosB=CFrame.new(-5006.5454101563,88.032081604004,4353.162109375)elseif _G.FindBoss=="Saber Expert"then bMon="Saber Expert"PosB=CFrame.new(-1458.89502,29.8870335,-50.633564)elseif _G.FindBoss=="Warden"then bMon="Warden"Qname="ImpelQuest"Qdata=1;PosB=CFrame.new(5278.04932,2.15167475,944.101929,0.220546961,-4.49946401e-06,0.975376427,-1.95412576e-05,1,9.03162072e-06,-0.975376427,-2.10519756e-05,0.220546961)PosQBoss=CFrame.new(5191.86133,2.84020686,686.438721,-0.731384635,0,0.681965172,0,1,0,-0.681965172,0,-0.731384635)elseif _G.FindBoss=="Chief Warden"then bMon="Chief Warden"Qname="ImpelQuest"Qdata=2;PosB=CFrame.new(5206.92578,0.997753382,814.976746,0.342041343,-0.00062915677,0.939684749,0.00191645394,0.999998152,-2.80422337e-05,-0.939682961,0.00181045406,0.342041939)PosQBoss=CFrame.new(5191.86133,2.84020686,686.438721,-0.731384635,0,0.681965172,0,1,0,-0.681965172,0,-0.731384635)elseif _G.FindBoss=="Swan"then bMon="Swan"Qname="ImpelQuest"Qdata=3;PosB=CFrame.new(5325.09619,7.03906584,719.570679,-0.309060812,0,0.951042235,0,1,0,-0.951042235,0,-0.309060812)PosQBoss=CFrame.new(5191.86133,2.84020686,686.438721,-0.731384635,0,0.681965172,0,1,0,-0.681965172,0,-0.731384635)elseif _G.FindBoss=="Magma Admiral"then bMon="Magma Admiral"Qname="MagmaQuest"Qdata=3;PosQBoss=CFrame.new(-5314.6220703125,12.262420654297,8517.279296875)PosB=CFrame.new(-5765.8969726563,82.92064666748,8718.3046875)elseif _G.FindBoss=="Fishman Lord"then bMon="Fishman Lord"Qname="FishmanQuest"Qdata=3;PosQBoss=CFrame.new(61122.65234375,18.497442245483,1569.3997802734)PosB=CFrame.new(61260.15234375,30.950881958008,1193.4329833984)elseif _G.FindBoss=="Wysper"then bMon="Wysper"Qname="SkyExp1Quest"Qdata=3;PosQBoss=CFrame.new(-7861.947265625,5545.517578125,-379.85974121094)PosB=CFrame.new(-7866.1333007813,5576.4311523438,-546.74816894531)elseif _G.FindBoss=="Thunder God"then bMon="Thunder God"Qname="SkyExp2Quest"Qdata=3;PosQBoss=CFrame.new(-7903.3828125,5635.9897460938,-1410.923828125)PosB=CFrame.new(-7994.984375,5761.025390625,-2088.6479492188)elseif _G.FindBoss=="Cyborg"then bMon="Cyborg"Qname="FountainQuest"Qdata=3;PosQBoss=CFrame.new(5258.2788085938,38.526931762695,4050.044921875)PosB=CFrame.new(6094.0249023438,73.770050048828,3825.7348632813)elseif _G.FindBoss=="Ice Admiral"then bMon="Ice Admiral"Qdata=nil;PosQBoss=CFrame.new(1266.08948,26.1757946,-1399.57678,-0.573599219,0,-0.81913656,0,1,0,0.81913656,0,-0.573599219)PosB=CFrame.new(1266.08948,26.1757946,-1399.57678,-0.573599219,0,-0.81913656,0,1,0,0.81913656,0,-0.573599219)elseif _G.FindBoss=="Greybeard"then bMon="Greybeard"Qdata=nil;PosQBoss=CFrame.new(-5081.3452148438,85.221641540527,4257.3588867188)PosB=CFrame.new(-5081.3452148438,85.221641540527,4257.3588867188)end end;if World2 then if _G.FindBoss=="Diamond"then bMon="Diamond"Qname="Area1Quest"Qdata=3;PosQBoss=CFrame.new(-427.5666809082,73.313781738281,1835.4208984375)PosB=CFrame.new(-1576.7166748047,198.59265136719,13.724286079407)elseif _G.FindBoss=="Jeremy"then bMon="Jeremy"Qname="Area2Quest"Qdata=3;PosQBoss=CFrame.new(636.79943847656,73.413787841797,918.00415039063)PosB=CFrame.new(2006.9261474609,448.95666503906,853.98284912109)elseif _G.FindBoss=="Fajita"then bMon="Fajita"Qname="MarineQuest3"Qdata=3;PosQBoss=CFrame.new(-2441.986328125,73.359344482422,-3217.5324707031)PosB=CFrame.new(-2172.7399902344,103.32216644287,-4015.025390625)elseif _G.FindBoss=="Don Swan"then bMon="Don Swan"PosB=CFrame.new(2286.2004394531,15.177839279175,863.8388671875)elseif _G.FindBoss=="Smoke Admiral"then bMon="Smoke Admiral"Qname="IceSideQuest"Qdata=3;PosQBoss=CFrame.new(-5429.0473632813,15.977565765381,-5297.9614257813)PosB=CFrame.new(-5275.1987304688,20.757257461548,-5260.6669921875)elseif _G.FindBoss=="Awakened Ice Admiral"then bMon="Awakened Ice Admiral"Qname="FrostQuest"Qdata=3;PosQBoss=CFrame.new(5668.9780273438,28.519989013672,-6483.3520507813)PosB=CFrame.new(6403.5439453125,340.29766845703,-6894.5595703125)elseif _G.FindBoss=="Tide Keeper"then bMon="Tide Keeper"Qname="ForgottenQuest"Qdata=3;PosQBoss=CFrame.new(-3053.9814453125,237.18954467773,-10145.0390625)PosB=CFrame.new(-3795.6423339844,105.88877105713,-11421.307617188)elseif _G.FindBoss=="Darkbeard"then bMon="Darkbeard"Qdata=nil;PosQBoss=CFrame.new(3677.08203125,62.751937866211,-3144.8332519531)PosB=CFrame.new(3677.08203125,62.751937866211,-3144.8332519531)elseif _G.FindBoss=="Cursed Captaim"then bMon="Cursed Captain"Qdata=nil;PosQBoss=CFrame.new(916.928589,181.092773,33422)PosB=CFrame.new(916.928589,181.092773,33422)elseif _G.FindBoss=="Order"then bMon="Order"Qdata=nil;PosQBoss=CFrame.new(-6217.2021484375,28.047645568848,-5053.1357421875)PosB=CFrame.new(-6217.2021484375,28.047645568848,-5053.1357421875)end end;if World3 then if _G.FindBoss=="Stone"then bMon="Stone"Qname="PiratePortQuest"Qdata=3;PosQBoss=CFrame.new(-289.76705932617,43.819011688232,5579.9384765625)PosB=CFrame.new(-1027.6512451172,92.404174804688,6578.8530273438)elseif _G.FindBoss=="Hydra Leader"then bMon="Hydra Leader"Qname="AmazonQuest2"Qdata=3;PosQBoss=CFrame.new(5821.89794921875,1019.0950927734375,-73.71923065185547)PosB=CFrame.new(5821.89794921875,1019.0950927734375,-73.71923065185547)elseif _G.FindBoss=="Kilo Admiral"then bMon="Kilo Admiral"Qname="MarineTreeIsland"Qdata=3;PosQBoss=CFrame.new(2179.3010253906,28.731239318848,-6739.9741210938)PosB=CFrame.new(2764.2233886719,432.46154785156,-7144.4580078125)elseif _G.FindBoss=="Captain Elephant"then bMon="Captain Elephant"Qname="DeepForestIsland"Qdata=3;PosQBoss=CFrame.new(-13232.682617188,332.40396118164,-7626.01171875)PosB=CFrame.new(-13376.7578125,433.28689575195,-8071.392578125)elseif _G.FindBoss=="Beautiful Pirate"then bMon="Beautiful Pirate"Qname="DeepForestIsland2"Qdata=3;PosQBoss=CFrame.new(-12682.096679688,390.88653564453,-9902.1240234375)PosB=CFrame.new(5283.609375,22.56223487854,-110.78285217285)elseif _G.FindBoss=="Cake Queen"then bMon="Cake Queen"Qname="IceCreamIslandQuest"Qdata=3;PosQBoss=CFrame.new(-819.376709,64.9259796,-10967.2832,-0.766061664,0,0.642767608,0,1,0,-0.642767608,0,-0.766061664)PosB=CFrame.new(-678.648804,381.353943,-11114.2012,-0.908641815,0.00149294338,0.41757378,0.00837114919,0.999857843,0.0146408929,-0.417492568,0.0167988986,-0.90852499)elseif _G.FindBoss=="Longma"then bMon="Longma"Qdata=nil;PosQBoss=CFrame.new(-10238.875976563,389.7912902832,-9549.7939453125)PosB=CFrame.new(-10238.875976563,389.7912902832,-9549.7939453125)elseif _G.FindBoss=="Soul Reaper"then bMon="Soul Reaper"Qdata=nil;PosQBoss=CFrame.new(-9524.7890625,315.80429077148,6655.7192382813)PosB=CFrame.new(-9524.7890625,315.80429077148,6655.7192382813)end end end
QuestBeta = function()
  local Neta = QuestB()
  return {
    [0] = _G.FindBoss,
    [1] = bMon,
    [2] = Qdata,
    [3] = Qname,
    [4] = PosB
    }  
end
function QuestNeta()
    QuestCheck()
    return {
        [1] = Mon,
        [2] = Qdata,
        [3] = Qname,
        [4] = PosM,
        [5] = Mon,
        [6] = PosQ,
    }
end

function HasActiveQuest()
    local lp = plr or game.Players.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    if not pg then return false end

    local tqf = pg:FindFirstChild("TrackedQuestFrame")
    local frame = tqf and tqf:FindFirstChild("Frame")
    if frame then
        local header = frame:FindFirstChild("header")
        local btn = header and header:FindFirstChild("abandonQuestButton")
        if btn and btn.Visible == true then return true end
        if _FL_GuiTrulyVisible(frame) then
            local titleLabel = frame:FindFirstChild("questTitle")
            if titleLabel and titleLabel:IsA("TextLabel") and titleLabel.Text ~= "" then
                return true
            end
        end
    end

    for _, mainName in ipairs({"Main", "Main (minimal)"}) do
        local main = pg:FindFirstChild(mainName)
        local q = main and main:FindFirstChild("Quest")
        if q and _FL_GuiTrulyVisible(q) then
            return true
        end
    end
    return false
end

function IsInSubmergedIsland()
    local lp = plr or game.Players.LocalPlayer
    local char = lp and lp.Character
    if not char then return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local islandXZ = Vector3.new(10800, 0, 9750)
    local playerXZ = Vector3.new(hrp.Position.X, 0, hrp.Position.Z)
    return hrp.Position.Y < -500 and (playerXZ - islandXZ).Magnitude < 3200
end

local FIRST_SEA_IDS  = { [2753915549]=true, [85211729168715]=true }
local SECOND_SEA_IDS = { [4442272183]=true, [79091703265657]=true }
local THIRD_SEA_IDS  = { [7449423635]=true, [100117331123089]=true }
function IsInThirdSea()
    return THIRD_SEA_IDS[game.PlaceId] == true or World3 == true
end

local function _FL_ResolveSea()
    local pid = game.PlaceId
    if FIRST_SEA_IDS[pid] then World1, World2, World3 = true, false, false; return 1 end
    if SECOND_SEA_IDS[pid] then World1, World2, World3 = false, true, false; return 2 end
    if THIRD_SEA_IDS[pid] then World1, World2, World3 = false, false, true; return 3 end
    if World1 then return 1 end
    if World2 then return 2 end
    if World3 then return 3 end
    local map = workspace:FindFirstChild("Map")
    if map then
        if map:FindFirstChild("Turtle") or map:FindFirstChild("TikiOutpost") or map:FindFirstChild("PortTown") then
            World1, World2, World3 = false, false, true; return 3
        elseif map:FindFirstChild("Dressrosa") or map:FindFirstChild("GreenZone") or map:FindFirstChild("ZombieIsland") then
            World1, World2, World3 = false, true, false; return 2
        end
    end
    World1 = true
    return 1
end

local _FL_LastEntranceAt = 0
local function _FL_TryEntrance(targetPos, portalVec, minDist)
    if not _G.Level then return end
    if os.clock() - _FL_LastEntranceAt < 2 then return end
    local lp = game.Players.LocalPlayer
    local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if hrp and (targetPos - hrp.Position).Magnitude > (minDist or 3000) then
        _FL_LastEntranceAt = os.clock()
        pcall(function()
            game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("requestEntrance", portalVec)
        end)
    end
end

-- Tìm vị trí NPC nhận quest thực tế gần bãi quái nhất (tránh bay nhầm lên đảo trời Y=5468 ở Lv 450)
local function _FL_ResolveLowerSkyQuestPos(qname, refPos, fallbackCF, maxY)
    local bestPos, bestDist = nil, math.huge
    local function consider(pos)
        if typeof(pos) == "CFrame" then pos = pos.Position end
        if typeof(pos) ~= "Vector3" then return end
        if maxY and pos.Y > maxY then return end
        local d = (pos - refPos).Magnitude
        if d < bestDist then
            bestDist = d
            bestPos = pos
        end
    end
    pcall(function()
        local gm = Z
        if (not gm or not gm.Data) and replicated then
            local mod = replicated:FindFirstChild("GuideModule")
            if mod and mod:IsA("ModuleScript") then
                gm = SafeRequire(mod, nil)
                if gm then Z = gm end
            end
        end
        local npcList = gm and gm.Data and gm.Data.NPCList
        if type(npcList) == "table" then
            for _, info in pairs(npcList) do
                if type(info) == "table" and info.Position then
                    if info.InternalQuestName == qname or info.NPCName == "Mole" then
                        consider(info.Position)
                    end
                end
            end
        end
    end)
    pcall(function()
        for _, folder in ipairs({ workspace:FindFirstChild("NPCs"), replicated and replicated:FindFirstChild("NPCs") }) do
            if folder then
                for _, npc in ipairs(folder:GetChildren()) do
                    if npc.Name == "Mole" or string.find(npc.Name, "Mole", 1, true) then
                        local hrp = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
                        if hrp then consider(hrp.Position) end
                    end
                end
            end
        end
    end)
    if bestPos then
        return CFrame.new(bestPos)
    end
    return fallbackCF
end
QuestCheck=function()
local lp = game.Players.LocalPlayer
local a = lp.Data.Level.Value
local seaNum = _FL_ResolveSea()
if seaNum == 1 then
			if a == 1 or a <= 9 then
				local teamName = tostring((lp.Team and lp.Team.Name) or TeamSelf or "Pirates")
				if teamName == "Marines" then
					Mon = "Trainee"
					Qname = "MarineQuest"
					Qdata = 1;
					NameMon = "Trainee"
					PosM = CFrame.new(-2709.67944, 24.5206585, 2104.24585, -0.744724929, -3.97967455e-08, -0.667371571, 4.32403588e-08, 1, -1.07884304e-07, 0.667371571, -1.09201515e-07, -0.744724929)
					PosQ = CFrame.new(-2709.67944, 24.5206585, 2104.24585, -0.744724929, -3.97967455e-08, -0.667371571, 4.32403588e-08, 1, -1.07884304e-07, 0.667371571, -1.09201515e-07, -0.744724929)
				else
					Mon = "Bandit"
					Qdata = 1;
					Qname = "BanditQuest1"
					NameMon = "Bandit"
					PosM = CFrame.new(1157.77869, 14.5176411, 1620.64441, -0.172469392, 1.1490804e-07, -0.985014856, -1.47148542e-08, 1, 1.1923261e-07, 0.985014856, 3.50583278e-08, -0.172469392)
					PosQ = CFrame.new(1051.8252, 14.6867418, 1557.70325, 0.870871961, 0.0243380871, -0.490907103, -0.000133603127, 0.9987849, 0.0492805541, 0.491510004, -0.0428514667, 0.869817078)
				end
			elseif a == 10 or a <= 14 then
				Mon = "Monkey"
				Qdata = 1;
				Qname = "JungleQuest"
				NameMon = "Monkey"
				PosQ = CFrame.new(-1679.78174, 49.4808693, 175.646805, -0.498070687, -0.0326710865, 0.86652106, -0.00357633457, 0.999358952, 0.0356239192, -0.867129385, 0.0146442614, -0.49786821)
				PosM = CFrame.new(-1679.78174, 49.4808693, 175.646805, -0.498070687, -0.0326710865, 0.86652106, -0.00357633457, 0.999358952, 0.0356239192, -0.867129385, 0.0146442614, -0.49786821)
			elseif a == 15 or a <= 29 then
				Mon = "Gorilla"
				Qdata = 2;
				Qname = "JungleQuest"
				NameMon = "Gorilla"
				PosQ = CFrame.new(-1679.78174, 49.4808693, 175.646805, -0.498070687, -0.0326710865, 0.86652106, -0.00357633457, 0.999358952, 0.0356239192, -0.867129385, 0.0146442614, -0.49786821)
				PosM = CFrame.new(-1280.68481, 31.6819477, -602.39209, -0.00150219188, -1.03062066e-08, -0.999998868, 7.84024863e-08, 1, -1.04239941e-08, 0.999998868, -7.84180614e-08, -0.00150219188)
			elseif a == 30 or a <= 39 then
				Mon = "Pirate"
				Qdata = 1;
				Qname = "BuggyQuest1"
				NameMon = "Pirate"
				PosQ = CFrame.new(-1151.61084, 16.7550564, 3863.14917, 0.987510443, -0.0295431595, -0.154759005, 0.0279002674, 0.999529004, -0.012777633, 0.155063599, 0.00830022525, 0.98786962)
				PosM = CFrame.new(-1220.39404, 17.297245, 3948.26733, 0.876044929, -6.28769072e-08, 0.482229441, 2.79531047e-08, 1, 7.96067638e-08, -0.482229441, -5.62592959e-08, 0.876044929)
			elseif a == 40 or a <= 59 then
				Mon = "Brute"
				Qdata = 2;
				Qname = "BuggyQuest1"
				NameMon = "Brute"
				PosQ = CFrame.new(-1151.61084, 16.7550564, 3863.14917, 0.987510443, -0.0295431595, -0.154759005, 0.0279002674, 0.999529004, -0.012777633, 0.155063599, 0.00830022525, 0.98786962)
				PosM = CFrame.new(-1228.25769, 34.0241013, 4339.63672, -0.429252714, -3.94927611e-08, 0.903184414, -7.50955831e-09, 1, 4.01570972e-08, -0.903184414, 1.04550262e-08, -0.429252714)
			elseif a == 60 or a <= 74 then
				Mon = "Desert Bandit"
				Qdata = 1;
				Qname = "DesertQuest"
				NameMon = "Desert Bandit"
				PosQ = CFrame.new(931.4198, 5.47978973, 4198.14062, -0.540923417, 0.0271689408, 0.840632975, -0.0492616296, 0.996738851, -0.0639126971, -0.839627981, -0.075982824, -0.537821054)
				PosM = CFrame.new(930.466492, 5.89968395, 4529.46484, 0.967431426, 2.3401082e-08, -0.253133297, -2.80805175e-08, 1, -1.48731587e-08, 0.253133297, 2.14968754e-08, 0.967431426)
			elseif a == 75 or a <= 89 then
				Mon = "Desert Officer"
				Qdata = 2;
				Qname = "DesertQuest"
				NameMon = "Desert Officer"
				PosQ = CFrame.new(931.4198, 5.47978973, 4198.14062, -0.540923417, 0.0271689408, 0.840632975, -0.0492616296, 0.996738851, -0.0639126971, -0.839627981, -0.075982824, -0.537821054)
				PosM = CFrame.new(1557.60254, 13.7294559, 4165.59424, 0.557273567, 1.04121902e-08, -0.830328941, -5.64714213e-08, 1, -2.53608423e-08, 0.830328941, 6.10227815e-08, 0.557273567)
			elseif a == 90 or a <= 99 then
				Mon = "Snow Bandit"
				Qdata = 1;
				Qname = "SnowQuest"
				NameMon = "Snow Bandit"
				PosQ = CFrame.new(1400.52905, 77.5146561, -1311.29553, 0.211963758, -0.0481912754, 0.976088643, -0.00336738746, 0.998741448, 0.0500409342, -0.977271795, -0.0138937356, 0.211534709)
				PosM = CFrame.new(1400.52905, 77.5146561, -1311.29553, 0.211963758, -0.0481912754, 0.976088643, -0.00336738746, 0.998741448, 0.0500409342, -0.977271795, -0.0138937356, 0.211534709)
			elseif a == 100 or a <= 119 then
				Mon = "Snowman"
				Qdata = 2;
				Qname = "SnowQuest"
				NameMon = "Snowman"
				PosQ = CFrame.new(1400.52905, 77.5146561, -1311.29553, 0.211963758, -0.0481912754, 0.976088643, -0.00336738746, 0.998741448, 0.0500409342, -0.977271795, -0.0138937356, 0.211534709)
				PosM = CFrame.new(1181.62842, 98.9034576, -1620.84888, 0.134611115, 1.40214356e-08, -0.99089849, -1.44740586e-09, 1, 1.39535974e-08, 0.99089849, -4.44076997e-10, 0.134611115)
			elseif a == 120 or a <= 149 then
				Mon = "Chief Petty Officer"
				Qdata = 1;
				Qname = "MarineQuest2"
				NameMon = "Chief Petty Officer"
				PosQ = CFrame.new(-4699.39258, 5.53108311, 4227.76709, 0.919525325, -0.00509880763, -0.392997622, 0.0676698014, 0.98703742, 0.145525992, 0.387161344, -0.160408899, 0.907950938)
				PosM = CFrame.new(-4952.57178, 140.878525, 4355.00195, -0.931918979, 5.45586509e-08, -0.362666517, 4.54655193e-08, 1, 3.36079253e-08, 0.362666517, 1.48310404e-08, -0.931918979)
			elseif a == 150 or a <= 174 then
				Mon = "Sky Bandit"
				Qdata = 1;
				Qname = "SkyQuest"
				NameMon = "Sky Bandit"
				PosQ = CFrame.new(-4750.21582, 966.840149, -748.229492, -0.481602907, -0.0412849262, 0.875416815, -0.0027771208, 0.99895668, 0.0455833003, -0.87638545, 0.0195219405, -0.481215179)
				PosM = CFrame.new(-5115.73389, 279.390106, -1014.263, -0.222313568, -5.28447188e-08, -0.974975228, 4.83246438e-08, 1, -6.5220064e-08, 0.974975228, -6.16146352e-08, -0.222313568)
			elseif a == 175 or a <= 189 then
				Mon = "Dark Master"
				Qdata = 2;
				Qname = "SkyQuest"
				NameMon = "Dark Master"
				PosQ = CFrame.new(-4750.21582, 966.840149, -748.229492, -0.481602907, -0.0412849262, 0.875416815, -0.0027771208, 0.99895668, 0.0455833003, -0.87638545, 0.0195219405, -0.481215179)
				PosM = CFrame.new(-5323.11475, 501.507477, -331.493958, -0.218146637, 2.33452155e-08, 0.975916028, 7.82790295e-08, 1, -6.42361409e-09, -0.975916028, 7.49924709e-08, -0.218146637)
			elseif a == 190 or a <= 209 then
				Mon = "Prisoner"
				Qdata = 1;
				Qname = "PrisonerQuest"
				NameMon = "Prisoner"
				PosQ = CFrame.new(5208.30225, 18.9950352, 736.584045, -0.0162830632, -0.0512613133, 0.998552561, -0.0033080671, 0.998682261, 0.0512140319, -0.999862015, -0.00246934802, -0.0164311808)
				PosM = CFrame.new(5288.78027, 10.3155127, 430.165924, 0.991920948, -2.82445338e-08, -0.126857385, 1.98069294e-08, 1, -6.77739393e-08, 0.126857385, 6.47137313e-08, 0.991920948)
			elseif a == 210 or a <= 249 then
				Mon = "Dangerous Prisoner"
				Qdata = 2;
				Qname = "PrisonerQuest"
				NameMon = "Dangerous Prisoner"
				PosQ = CFrame.new(5208.30225, 18.9950352, 736.584045, -0.0162830632, -0.0512613133, 0.998552561, -0.0033080671, 0.998682261, 0.0512140319, -0.999862015, -0.00246934802, -0.0164311808)
				PosM = CFrame.new(5328.83105, 19.8666954, 736.649719, 0.910127699, -8.56515783e-08, 0.41432783, 5.28412585e-08, 1, 9.06511275e-08, -0.41432783, -6.06105033e-08, 0.910127699)
			elseif a == 250 or a <= 274 then
				Mon = "Toga Warrior"
				Qdata = 1;
				Qname = "ColosseumQuest"
				NameMon = "Toga Warrior"
				PosQ = CFrame.new(-1342.2384, 11.9448805, -2928.53052, -0.944959879, 0.0232413579, -0.326360285, 0.00329286233, 0.998098969, 0.0615440719, 0.327170223, 0.0570820235, -0.943239987)
				PosM = CFrame.new(-1741.68127, 12.2112865, -2704.28711, -0.244377747, -3.91044921e-08, 0.96968013, 1.17174759e-08, 1, 4.32802345e-08, -0.96968013, 2.19389289e-08, -0.244377747)
			elseif a == 275 or a <= 299 then
				Mon = "Gladiator"
				Qdata = 2;
				Qname = "ColosseumQuest"
				NameMon = "Gladiator"
				PosQ = CFrame.new(-1342.2384, 11.9448805, -2928.53052, -0.944959879, 0.0232413579, -0.326360285, 0.00329286233, 0.998098969, 0.0615440719, 0.327170223, 0.0570820235, -0.943239987)
				PosM = CFrame.new(-1162.27783, 12.211298, -3228.27295, -0.901457787, 5.51332091e-10, -0.43286702, 4.68913042e-09, 1, -8.491571e-09, 0.43286702, -9.68456337e-09, -0.901457787)
			elseif a == 300 or a <= 324 then
				Boubty = false;
				Mon = "Military Soldier"
				Qdata = 1;
				Qname = "MagmaQuest"
				NameMon = "Military Soldier"
				PosQ = CFrame.new(-5308.90234, 17.8089485, 8482.7041, -0.260514617, -0.0485330895, 0.964249313, -0.00340255909, 0.998775661, 0.0493516065, -0.965463936, 0.00957587548, -0.260360777)
				PosM = CFrame.new(-5308.90234, 17.8089485, 8482.7041, -0.260514617, -0.0485330895, 0.964249313, -0.00340255909, 0.998775661, 0.0493516065, -0.965463936, 0.00957587548, -0.260360777)
			elseif a == 325 or a <= 374 then
				Mon = "Military Spy"
				Qdata = 2;
				Qname = "MagmaQuest"
				NameMon = "Military Spy"
				PosQ = CFrame.new(-5308.90234, 17.8089485, 8482.7041, -0.260514617, -0.0485330895, 0.964249313, -0.00340255909, 0.998775661, 0.0493516065, -0.965463936, 0.00957587548, -0.260360777)
				PosM = CFrame.new(-5795.58057, 81.6954956, 8937.45605, -0.778680444, 1.53122266e-13, -0.627420723, -5.41564677e-13, 1, 9.16176423e-13, 0.627420723, 1.05319757e-12, -0.778680444)
			elseif a == 375 or a <= 399 then
				Mon = "Fishman Warrior"
				Qdata = 1;
				Qname = "FishmanQuest"
				NameMon = "Fishman Warrior"
				PosQ = CFrame.new(61406.1836, 25.5901718, 1626.74915, 0.990746319, -0.0120518627, 0.135190457, 0.00357486843, 0.998021424, 0.0627724528, -0.135679543, -0.0617082827, 0.988829136)
				PosM = CFrame.new(60848.4297, 24.9317493, 1415.245, 0.0792136118, -2.27377335e-08, 0.996857643, -4.69215315e-08, 1, 2.65379487e-08, -0.996857643, -4.88762559e-08, 0.0792136118)
				_FL_TryEntrance(PosQ.Position, Vector3.new(61163.8515625, 11.6796875, 1819.7841796875), 10000)
			elseif a == 400 or a <= 449 then
				Mon = "Fishman Commando"
				Qdata = 2;
				Qname = "FishmanQuest"
				NameMon = "Fishman Commando"
				PosQ = CFrame.new(61406.1836, 25.5901718, 1626.74915, 0.990746319, -0.0120518627, 0.135190457, 0.00357486843, 0.998021424, 0.0627724528, -0.135679543, -0.0617082827, 0.988829136)
				PosM = CFrame.new(61932.0039, 24.9336338, 1324.00281, 0.631670654, -8.30571611e-10, -0.775236845, -2.74444623e-09, 1, -3.30757977e-09, 0.775236845, 4.21689705e-09, 0.631670654)
				_FL_TryEntrance(PosQ.Position, Vector3.new(61163.8515625, 11.6796875, 1819.7841796875), 10000)
			elseif a == 450 or a <= 474 then
				Mon = "God's Guard"
				Qdata = 1;
				Qname = "SkyExp1Quest"
				NameMon = "God's Guard"
				PosM = CFrame.new(-4208.44629, 1173.97961, -371.588837, 0.296755821, -7.70406814e-08, -0.954953372, 1.13402557e-07, 1, -4.54344793e-08, 0.954953372, -9.4811206e-08, 0.296755821)
				PosQ = _FL_ResolveLowerSkyQuestPos("SkyExp1Quest", PosM.Position, CFrame.new(-4721.88867, 843.874695, -1949.96643), 3000)
				_FL_TryEntrance(PosQ.Position, Vector3.new(-4607.82275, 872.54248, -1667.55688), 3000)
			elseif a == 475 or a <= 524 then
				Mon = "Shanda"
				Qdata = 2;
				Qname = "SkyExp1Quest"
				NameMon = "Shanda"
				PosQ = CFrame.new(-5949.08545, 5468.70752, 2086.51929, -0.429724097, -0.030545542, 0.902443707, -0.00419802172, 0.99948442, 0.0318311378, -0.902950764, 0.00989013817, -0.429630786)
				PosM = CFrame.new(-5942.69971, 5469.15625, 1854.82166, 0.976581216, -1.97229078e-08, 0.215149075, 6.57225829e-09, 1, 6.18388114e-08, -0.215149075, -5.89766103e-08, 0.976581216)
				_FL_TryEntrance(PosQ.Position, Vector3.new(-7894.6176757813, 5547.1416015625, -380.29119873047), 3000)
			elseif a == 525 or a <= 549 then
				Mon = "Royal Squad"
				Qdata = 1;
				Qname = "SkyExp2Quest"
				NameMon = "Royal Squad"
				PosQ = CFrame.new(-7033.08301, 5591.33691, 1353.17407, 0.941253603, 0.0300678425, -0.33635956, -0.0499716736, 0.997464359, -0.0506731719, 0.333983034, 0.0645047724, 0.940369308)
				PosM = CFrame.new(-6809.15527, 5647.33936, 1291.46277, -0.930276334, -2.53484682e-08, 0.366859525, -7.36718864e-09, 1, 5.0414247e-08, -0.366859525, 4.4196458e-08, -0.930276334)
				_FL_TryEntrance(PosQ.Position, Vector3.new(-7894.6176757813, 5547.1416015625, -380.29119873047), 3000)
			elseif a == 550 or a <= 624 then
				Mon = "Royal Soldier"
				Qdata = 2;
				Qname = "SkyExp2Quest"
				NameMon = "Royal Soldier"
				PosQ = CFrame.new(-7033.08301, 5591.33691, 1353.17407, 0.941253603, 0.0300678425, -0.33635956, -0.0499716736, 0.997464359, -0.0506731719, 0.333983034, 0.0645047724, 0.940369308)
				PosM = CFrame.new(-7060.44141, 5540.58447, 947.282227, 0.206036747, -8.09665934e-09, 0.978544235, -2.00066541e-08, 1, 1.24866766e-08, -0.978544235, -2.21501093e-08, 0.206036747)
				_FL_TryEntrance(PosQ.Position, Vector3.new(-7894.6176757813, 5547.1416015625, -380.29119873047), 3000)
			elseif a == 625 or a <= 649 then
				Mon = "Galley Pirate"
				Qdata = 1;
				Qname = "FountainQuest"
				NameMon = "Galley Pirate"
				PosQ = CFrame.new(5263.60889, 75.7011566, 4087.7063, 0.552536666, -0.151449874, 0.819613397, 0.0694192052, 0.988298357, 0.135821372, -0.830592692, -0.0181493927, 0.556584597)
				PosM = CFrame.new(5566.8584, 71.134346, 3993.3147, 0.183139592, 2.08783728e-08, 0.983086944, -5.04137221e-09, 1, -2.02984065e-08, -0.983086944, -1.23866539e-09, 0.183139592)
			elseif a >= 650 then
				Mon = "Galley Captain"
				Qdata = 2;
				Qname = "FountainQuest"
				NameMon = "Galley Captain"
				PosQ = CFrame.new(5263.60889, 75.7011566, 4087.7063, 0.552536666, -0.151449874, 0.819613397, 0.0694192052, 0.988298357, 0.135821372, -0.830592692, -0.0181493927, 0.556584597)
				PosM = CFrame.new(5659.74951, 71.1340561, 4833.10791, 0.662367344, -1.07982423e-07, -0.749179244, 6.31097734e-08, 1, -8.83374298e-08, 0.749179244, 1.12312959e-08, 0.662367344)
			end
		elseif seaNum == 2 then
			if a == 700 or a <= 724 then
				Mon = "Raider"
				Qdata = 1;
				Qname = "Area1Quest"
				NameMon = "Raider"
				PosQ = CFrame.new(-429.543518, 71.7699966, 1836.18188, -0.22495985, 0, -0.974368095, 0, 1, 0, 0.974368095, 0, -0.22495985)
				PosM = CFrame.new(-728.3267211914062, 52.779319763183594, 2345.7705078125)
			elseif a == 725 or a <= 774 then
				Mon = "Mercenary"
				Qdata = 2;
				Qname = "Area1Quest"
				NameMon = "Mercenary"
				PosQ = CFrame.new(-429.543518, 71.7699966, 1836.18188, -0.22495985, 0, -0.974368095, 0, 1, 0, 0.974368095, 0, -0.22495985)
				PosM = CFrame.new(-1004.3244018554688, 80.15886688232422, 1424.619384765625)
			elseif a == 775 or a <= 799 then
				Mon = "Swan Pirate"
				Qdata = 1;
				Qname = "Area2Quest"
				NameMon = "Swan Pirate"
				PosQ = CFrame.new(638.43811, 71.769989, 918.282898, 0.139203906, 0, 0.99026376, 0, 1, 0, -0.99026376, 0, 0.139203906)
				PosM = CFrame.new(1068.664306640625, 137.61428833007812, 1322.1060791015625)
			elseif a == 800 or a <= 874 then
				Mon = "Factory Staff"
				Qname = "Area2Quest"
				Qdata = 2;
				NameMon = "Factory Staff"
				PosQ = CFrame.new(632.698608, 73.1055908, 918.666321, -0.0319722369, 8.96074881e-10, -0.999488771, 1.36326533e-10, 1, 8.92172336e-10, 0.999488771, -1.07732087e-10, -0.0319722369)
				PosM = CFrame.new(73.07867431640625, 81.86344146728516, -27.470672607421875)
			elseif a == 875 or a <= 899 then
				Mon = "Marine Lieutenant"
				Qdata = 1;
				Qname = "MarineQuest3"
				NameMon = "Marine Lieutenant"
				PosQ = CFrame.new(-2440.79639, 71.7140732, -3216.06812, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268)
				PosM = CFrame.new(-2821.372314453125, 75.89727783203125, -3070.089111328125)
			elseif a == 900 or a <= 949 then
				Mon = "Marine Captain"
				Qdata = 2;
				Qname = "MarineQuest3"
				NameMon = "Marine Captain"
				PosQ = CFrame.new(-2440.79639, 71.7140732, -3216.06812, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268)
				PosM = CFrame.new(-1861.2310791015625, 80.17658233642578, -3254.697509765625)
			elseif a == 950 or a <= 974 then
				Mon = "Zombie"
				Qdata = 1;
				Qname = "ZombieQuest"
				NameMon = "Zombie"
				PosQ = CFrame.new(-5497.06152, 47.5923004, -795.237061, -0.29242146, 0, -0.95628953, 0, 1, 0, 0.95628953, 0, -0.29242146)
				PosM = CFrame.new(-5657.77685546875, 78.96973419189453, -928.68701171875)
			elseif a == 975 or a <= 999 then
				Mon = "Vampire"
				Qdata = 2;
				Qname = "ZombieQuest"
				NameMon = "Vampire"
				PosQ = CFrame.new(-5497.06152, 47.5923004, -795.237061, -0.29242146, 0, -0.95628953, 0, 1, 0, 0.95628953, 0, -0.29242146)
				PosM = CFrame.new(-6037.66796875, 32.18463897705078, -1340.6597900390625)
			elseif a == 1000 or a <= 1049 then
				Mon = "Snow Trooper"
				Qdata = 1;
				Qname = "SnowMountainQuest"
				NameMon = "Snow Trooper"
				PosQ = CFrame.new(609.858826, 400.119904, -5372.25928, -0.374604106, 0, 0.92718488, 0, 1, 0, -0.92718488, 0, -0.374604106)
				PosM = CFrame.new(549.1473388671875, 427.3870544433594, -5563.69873046875)
			elseif a == 1050 or a <= 1099 then
				Mon = "Winter Warrior"
				Qdata = 2;
				Qname = "SnowMountainQuest"
				NameMon = "Winter Warrior"
				PosQ = CFrame.new(609.858826, 400.119904, -5372.25928, -0.374604106, 0, 0.92718488, 0, 1, 0, -0.92718488, 0, -0.374604106)
				PosM = CFrame.new(1142.7451171875, 475.6398010253906, -5199.41650390625)
			elseif a == 1100 or a <= 1124 then
				Mon = "Lab Subordinate"
				Qdata = 1;
				Qname = "IceSideQuest"
				NameMon = "Lab Subordinate"
				PosQ = CFrame.new(-6231.35107, 81.8408813, -4851.28467, -0.122482866, -0.0635598302, -0.990433335, -0.0498294495, 0.997082472, -0.0578243136, 0.991218925, 0.0422702543, -0.125292674)
				PosM = CFrame.new(-5740.75732, 81.6692505, -4559.07031, -0.0175019503, 0, 0.999846935, 0, 1, 0, -0.999846935, 0, -0.0175019503)
			elseif a == 1125 or a <= 1174 then
				Mon = "Horned Warrior"
				Qdata = 2;
				Qname = "IceSideQuest"
				NameMon = "Horned Warrior"
				PosQ = CFrame.new(-6231.35107, 81.8408813, -4851.28467, -0.122482866, -0.0635598302, -0.990433335, -0.0498294495, 0.997082472, -0.0578243136, 0.991218925, 0.0422702543, -0.125292674)
				PosM = CFrame.new(-6386.88281, 30.7530518, -6010.58447, -0.157230496, 0, -0.987561941, 0, 1, 0, 0.987561941, 0, -0.157230496)
			elseif a == 1175 or a <= 1199 then
				Mon = "Magma Ninja"
				Qdata = 1;
				Qname = "FireSideQuest"
				NameMon = "Magma Ninja"
				PosQ = CFrame.new(-5403.39697, 29.2007866, -5371.72559, 0.461517274, -0.0349898972, 0.886440992, -0.00442307768, 0.999118686, 0.0417403765, -0.887120366, -0.0231846906, 0.460955828)
				PosM = CFrame.new(-5831.62646, 29.5153198, -5468.49951, -0.994518042, 0, 0.104565002, 0, 1, 0, -0.104565002, 0, -0.994518042)
			elseif a == 1200 or a <= 1249 then
				Mon = "Lava Pirate"
				Qdata = 2;
				Qname = "FireSideQuest"
				NameMon = "Lava Pirate"
				PosQ = CFrame.new(-5403.39697, 29.2007866, -5371.72559, 0.461517274, -0.0349898972, 0.886440992, -0.00442307768, 0.999118686, 0.0417403765, -0.887120366, -0.0231846906, 0.460955828)
				PosM = CFrame.new(-5140.35254, 28.515564, -4892.47461, 0.669109941, 0, 0.743163466, 0, 1, 0, -0.743163466, 0, 0.669109941)
			elseif a == 1250 or a <= 1274 then
				Mon = "Ship Deckhand"
				Qdata = 1;
				Qname = "ShipQuest1"
				NameMon = "Ship Deckhand"
				PosQ = CFrame.new(1037.80127, 125.092171, 32911.6016)
				PosM = CFrame.new(1212.0111083984375, 150.79205322265625, 33059.24609375)
				_FL_TryEntrance(PosQ.Position, Vector3.new(923.21252441406, 126.9760055542, 32852.83203125), 2500)
			elseif a == 1275 or a <= 1299 then
				Mon = "Ship Engineer"
				Qdata = 2;
				Qname = "ShipQuest1"
				NameMon = "Ship Engineer"
				PosQ = CFrame.new(1037.80127, 125.092171, 32911.6016)
				PosM = CFrame.new(919.4786376953125, 43.54401397705078, 32779.96875)
				_FL_TryEntrance(PosQ.Position, Vector3.new(923.21252441406, 126.9760055542, 32852.83203125), 2500)
			elseif a == 1300 or a <= 1324 then
				Mon = "Ship Steward"
				Qdata = 1;
				Qname = "ShipQuest2"
				NameMon = "Ship Steward"
				PosQ = CFrame.new(968.80957, 125.092171, 33244.125)
				PosM = CFrame.new(919.4385375976562, 129.55599975585938, 33436.03515625)
				_FL_TryEntrance(PosQ.Position, Vector3.new(923.21252441406, 126.9760055542, 32852.83203125), 2500)
			elseif a == 1325 or a <= 1349 then
				Mon = "Ship Officer"
				Qdata = 2;
				Qname = "ShipQuest2"
				NameMon = "Ship Officer"
				PosQ = CFrame.new(968.80957, 125.092171, 33244.125)
				PosM = CFrame.new(1036.0179443359375, 181.4390411376953, 33315.7265625)
				_FL_TryEntrance(PosQ.Position, Vector3.new(923.21252441406, 126.9760055542, 32852.83203125), 2500)
			elseif a == 1350 or a <= 1374 then
				Mon = "Arctic Warrior"
				Qdata = 1;
				Qname = "FrostQuest"
				NameMon = "Arctic Warrior"
				PosQ = CFrame.new(5667.6582, 26.7997818, -6486.08984, -0.933587909, 0, -0.358349502, 0, 1, 0, 0.358349502, 0, -0.933587909)
				PosM = CFrame.new(5966.24609375, 62.97002029418945, -6179.3828125)
			elseif a == 1375 or a <= 1424 then
				Mon = "Snow Lurker"
				Qdata = 2;
				Qname = "FrostQuest"
				NameMon = "Snow Lurker"
				PosQ = CFrame.new(5667.6582, 26.7997818, -6486.08984, -0.933587909, 0, -0.358349502, 0, 1, 0, 0.358349502, 0, -0.933587909)
				PosM = CFrame.new(5407.07373046875, 69.19437408447266, -6880.88037109375)
			elseif a == 1425 or a <= 1449 then
				Mon = "Sea Soldier"
				Qdata = 1;
				Qname = "ForgottenQuest"
				NameMon = "Sea Soldier"
				PosQ = CFrame.new(-3054.44458, 235.544281, -10142.8193, 0.990270376, -0, -0.13915664, 0, 1, -0, 0.13915664, 0, 0.990270376)
				PosM = CFrame.new(-3028.2236328125, 64.67451477050781, -9775.4267578125)
			elseif a >= 1450 then
				Mon = "Water Fighter"
				Qdata = 2;
				Qname = "ForgottenQuest"
				NameMon = "Water Fighter"
				PosQ = CFrame.new(-3054, 240, -10146)
				PosM = CFrame.new(-3291, 252, -10501)
			end
		elseif seaNum == 3 then
			if a <= 1524 then
				Mon = "Pirate Millionaire"
				Qdata = 1;
				Qname = "PiratePortQuest"
				NameMon = "Pirate Millionaire"
				PosQ = CFrame.new(-450.086029, 108.637024, 5950.70752, 0.892645478, 0.0184001364, -0.450383812, -0.00434371643, 0.999471188, 0.0322236419, 0.450738549, -0.0268079564, 0.892253399)
				PosM = CFrame.new(-131.175934, 50.9264908, 5763.71436, 0.258864343, 0, 0.965913713, 0, 1, 0, -0.965913713, 0, 0.258864343) -- Vị trí spawn Pirate Millionaire
			elseif a >= 1525 and a <= 1574 then
				Mon = "Pistol Billionaire"
				Qdata = 2;
				Qname = "PiratePortQuest"
				NameMon = "Pistol Billionaire"
				PosQ = CFrame.new(-450.086029, 108.637024, 5950.70752, 0.892645478, 0.0184001364, -0.450383812, -0.00434371643, 0.999471188, 0.0322236419, 0.450738549, -0.0268079564, 0.892253399)
				PosM = CFrame.new(-638.581543, 50.9266357, 5627.74951, 0.258864343, 0, 0.965913713, 0, 1, 0, -0.965913713, 0, 0.258864343) -- Vị trí spawn Pistol Billionaire
			elseif a >= 1575 and a <= 1599 then
				Mon = "Dragon Crew Warrior"
				Qdata = 1;
				Qname = "DragonCrewQuest"
				NameMon = "Dragon Crew Warrior"
				PosQ = CFrame.new(6738.96142578125, 127.81645965576172, -713.511474609375)
				PosM = CFrame.new(6920.71435546875, 56.15597152709961, -942.5044555664062)
			elseif a >= 1600 and a <= 1624 then
				Mon = "Dragon Crew Archer"
				Qname = "DragonCrewQuest"
				Qdata = 2;
				NameMon = "Dragon Crew Archer"
				PosQ = CFrame.new(6738.96142578125, 127.81645965576172, -713.511474609375)
				PosM = CFrame.new(6817.91259765625, 484.804443359375, 513.4141235351562) -- Vị trí spawn Dragon Crew Archer
			elseif a >= 1625 and a <= 1649 then
				Mon = "Hydra Enforcer"
				Qname = "VenomCrewQuest"
				Qdata = 1;
				NameMon = "Hydra Enforcer"
				PosQ = CFrame.new(5213.8740234375, 1004.5042724609375, 758.6944580078125)
				PosM = CFrame.new(4584.69287109375, 1002.6435546875, 705.7958984375) -- Vị trí spawn Hydra Enforcer
			elseif a >= 1650 and a <= 1699 then
				Mon = "Venomous Assailant"
				Qname = "VenomCrewQuest"
				Qdata = 2;
				NameMon = "Venomous Assailant"
				PosQ = CFrame.new(5213.8740234375, 1004.5042724609375, 758.6944580078125)
				PosM = CFrame.new(4638.78564453125, 1078.94091796875, 881.8002319335938) -- Vị trí spawn Venomous Assailant
			elseif a >= 1700 and a <= 1724 then
				Mon = "Marine Commodore"
				Qdata = 1;
				Qname = "MarineTreeIsland"
				NameMon = "Marine Commodore"
				PosQ = CFrame.new(2180.54126, 27.8156815, -6741.5498, -0.965929747, 0, 0.258804798, 0, 1, 0, -0.258804798, 0, -0.965929747)
				PosM = CFrame.new(2286.0078125, 73.13391876220703, -7159.80908203125)
			elseif a >= 1725 and a <= 1774 then
				Mon = "Marine Rear Admiral"
				NameMon = "Marine Rear Admiral"
				Qname = "MarineTreeIsland"
				Qdata = 2;
				PosQ = CFrame.new(2179.98828125, 28.731239318848, -6740.0551757813)
				PosM = CFrame.new(3656.773681640625, 160.52406311035156, -7001.5986328125)
			elseif a >= 1775 and a <= 1799 then
				Mon = "Fishman Raider"
				Qdata = 1;
				Qname = "DeepForestIsland3"
				NameMon = "Fishman Raider"
				PosQ = CFrame.new(-10581.6563, 330.872955, -8761.18652, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213)
				PosM = CFrame.new(-10407.5263671875, 331.76263427734375, -8368.5166015625)
			elseif a >= 1800 and a <= 1824 then
				Mon = "Fishman Captain"
				Qdata = 2;
				Qname = "DeepForestIsland3"
				NameMon = "Fishman Captain"
				PosQ = CFrame.new(-10581.6563, 330.872955, -8761.18652, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213)
				PosM = CFrame.new(-10994.701171875, 352.38140869140625, -9002.1103515625)
			elseif a >= 1825 and a <= 1849 then
				Mon = "Forest Pirate"
				Qdata = 1;
				Qname = "DeepForestIsland"
				NameMon = "Forest Pirate"
				PosQ = CFrame.new(-13234.04, 331.488495, -7625.40137, 0.707134247, -0, -0.707079291, 0, 1, -0, 0.707079291, 0, 0.707134247)
				PosM = CFrame.new(-13274.478515625, 332.3781433105469, -7769.58056640625)
			elseif a >= 1850 and a <= 1899 then
				Mon = "Mythological Pirate"
				Qdata = 2;
				Qname = "DeepForestIsland"
				NameMon = "Mythological Pirate"
				PosQ = CFrame.new(-13234.04, 331.488495, -7625.40137, 0.707134247, -0, -0.707079291, 0, 1, -0, 0.707079291, 0, 0.707134247)
				PosM = CFrame.new(-13680.607421875, 501.08154296875, -6991.189453125)
			elseif a >= 1900 and a <= 1924 then
				Mon = "Jungle Pirate"
				Qdata = 1;
				Qname = "DeepForestIsland2"
				NameMon = "Jungle Pirate"
				PosQ = CFrame.new(-12680.3818, 389.971039, -9902.01953, -0.0871315002, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, -0.0871315002)
				PosM = CFrame.new(-12256.16015625, 331.73828125, -10485.8369140625)
			elseif a >= 1925 and a <= 1974 then
				Mon = "Musketeer Pirate"
				Qdata = 2;
				Qname = "DeepForestIsland2"
				NameMon = "Musketeer Pirate"
				PosQ = CFrame.new(-12680.3818, 389.971039, -9902.01953, -0.0871315002, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, -0.0871315002)
				PosM = CFrame.new(-13457.904296875, 391.545654296875, -9859.177734375)
			elseif a >= 1975 and a <= 1999 then
				Mon = "Reborn Skeleton"
				Qdata = 1;
				Qname = "HauntedQuest1"
				NameMon = "Reborn Skeleton"
				PosQ = CFrame.new(-9479.2168, 141.215088, 5566.09277, 0, 0, 1, 0, 1, -0, -1, 0, 0)
				PosM = CFrame.new(-8763.7236328125, 165.72299194335938, 6159.86181640625)
			elseif a >= 2000 and a <= 2024 then
				Mon = "Living Zombie"
				Qdata = 2;
				Qname = "HauntedQuest1"
				NameMon = "Living Zombie"
				PosQ = CFrame.new(-9479.2168, 141.215088, 5566.09277, 0, 0, 1, 0, 1, -0, -1, 0, 0)
				PosM = CFrame.new(-10144.1318359375, 138.62667846679688, 5838.0888671875)
			elseif a >= 2025 and a <= 2049 then
				Mon = "Demonic Soul"
				Qdata = 1;
				Qname = "HauntedQuest2"
				NameMon = "Demonic Soul"
				PosQ = CFrame.new(-9516.99316, 172.017181, 6078.46533, 0, 0, -1, 0, 1, 0, 1, 0, 0)
				PosM = CFrame.new(-9505.8720703125, 172.10482788085938, 6158.9931640625)
			elseif a >= 2050 and a <= 2074 then
				Mon = "Posessed Mummy"
				Qdata = 2;
				Qname = "HauntedQuest2"
				NameMon = "Posessed Mummy"
				PosQ = CFrame.new(-9516.99316, 172.017181, 6078.46533, 0, 0, -1, 0, 1, 0, 1, 0, 0)
				PosM = CFrame.new(-9582.0224609375, 6.251527309417725, 6205.478515625)
			elseif a >= 2075 and a <= 2099 then
				Mon = "Peanut Scout"
				Qdata = 1;
				Qname = "NutsIslandQuest"
				NameMon = "Peanut Scout"
				PosQ = CFrame.new(-2104.3908691406, 38.104167938232, -10194.21875, 0, 0, -1, 0, 1, 0, 1, 0, 0)
				PosM = CFrame.new(-2143.241943359375, 47.72198486328125, -10029.9951171875)
			elseif a >= 2100 and a <= 2124 then
				Mon = "Peanut President"
				Qdata = 2;
				Qname = "NutsIslandQuest"
				NameMon = "Peanut President"
				PosQ = CFrame.new(-2104.3908691406, 38.104167938232, -10194.21875, 0, 0, -1, 0, 1, 0, 1, 0, 0)
				PosM = CFrame.new(-1859.35400390625, 38.10316848754883, -10422.4296875)
			elseif a >= 2125 and a <= 2149 then
				Mon = "Ice Cream Chef"
				Qdata = 1;
				Qname = "IceCreamIslandQuest"
				NameMon = "Ice Cream Chef"
				PosQ = CFrame.new(-820.64825439453, 65.819526672363, -10965.795898438, 0, 0, -1, 0, 1, 0, 1, 0, 0)
				PosM = CFrame.new(-872.24658203125, 65.81957244873047, -10919.95703125)
			elseif a >= 2150 and a <= 2199 then
				Mon = "Ice Cream Commander"
				Qdata = 2;
				Qname = "IceCreamIslandQuest"
				NameMon = "Ice Cream Commander"
				PosQ = CFrame.new(-820.64825439453, 65.819526672363, -10965.795898438, 0, 0, -1, 0, 1, 0, 1, 0, 0)
				PosM = CFrame.new(-558.06103515625, 112.04895782470703, -11290.7744140625)
			elseif a >= 2200 and a <= 2224 then
				Mon = "Cookie Crafter"
				Qdata = 1;
				Qname = "CakeQuest1"
				NameMon = "Cookie Crafter"
				PosQ = CFrame.new(-2021.32007, 37.7982254, -12028.7295, 0.957576931, -8.80302053e-08, 0.288177818, 6.9301187e-08, 1, 7.51931211e-08, -0.288177818, -5.2032135e-08, 0.957576931)
				PosM = CFrame.new(-2374.13671875, 37.79826354980469, -12125.30859375)
			elseif a >= 2225 and a <= 2249 then
				Mon = "Cake Guard"
				Qdata = 2;
				Qname = "CakeQuest1"
				NameMon = "Cake Guard"
				PosQ = CFrame.new(-2021.32007, 37.7982254, -12028.7295, 0.957576931, -8.80302053e-08, 0.288177818, 6.9301187e-08, 1, 7.51931211e-08, -0.288177818, -5.2032135e-08, 0.957576931)
				PosM = CFrame.new(-1598.3070068359375, 43.773197174072266, -12244.5810546875)
			elseif a >= 2250 and a <= 2274 then
				Mon = "Baking Staff"
				Qdata = 1;
				Qname = "CakeQuest2"
				NameMon = "Baking Staff"
				PosQ = CFrame.new(-1927.91602, 37.7981339, -12842.5391, -0.96804446, 4.22142143e-08, 0.250778586, 4.74911062e-08, 1, 1.49904711e-08, -0.250778586, 2.64211941e-08, -0.96804446)
				PosM = CFrame.new(-1887.8099365234375, 77.6185073852539, -12998.3505859375)
			elseif a >= 2275 and a <= 2299 then
				Mon = "Head Baker"
				Qdata = 2;
				Qname = "CakeQuest2"
				NameMon = "Head Baker"
				PosQ = CFrame.new(-1927.91602, 37.7981339, -12842.5391, -0.96804446, 4.22142143e-08, 0.250778586, 4.74911062e-08, 1, 1.49904711e-08, -0.250778586, 2.64211941e-08, -0.96804446)
				PosM = CFrame.new(-2216.188232421875, 82.884521484375, -12869.2939453125)
			elseif a >= 2300 and a <= 2324 then
				Mon = "Cocoa Warrior"
				Qdata = 1;
				Qname = "ChocQuest1"
				NameMon = "Cocoa Warrior"
				PosQ = CFrame.new(233.22836303710938, 29.876001358032227, -12201.2333984375)
				PosM = CFrame.new(-21.55328369140625, 80.57499694824219, -12352.3876953125)
			elseif a >= 2325 and a <= 2349 then
				Mon = "Chocolate Bar Battler"
				Qdata = 2;
				Qname = "ChocQuest1"
				NameMon = "Chocolate Bar Battler"
				PosQ = CFrame.new(233.22836303710938, 29.876001358032227, -12201.2333984375)
				PosM = CFrame.new(582.590576171875, 77.18809509277344, -12463.162109375)
			elseif a >= 2350 and a <= 2374 then
				Mon = "Sweet Thief"
				Qdata = 1;
				Qname = "ChocQuest2"
				NameMon = "Sweet Thief"
				PosQ = CFrame.new(150.5066375732422, 30.693693161010742, -12774.5029296875)
				PosM = CFrame.new(165.1884765625, 76.05885314941406, -12600.8369140625)
			elseif a >= 2375 and a <= 2399 then
				Mon = "Candy Rebel"
				Qdata = 2;
				Qname = "ChocQuest2"
				NameMon = "Candy Rebel"
				PosQ = CFrame.new(150.5066375732422, 30.693693161010742, -12774.5029296875)
				PosM = CFrame.new(134.86563110351562, 77.2476806640625, -12876.5478515625)
			elseif a >= 2400 and a <= 2449 then
				Mon = "Candy Pirate"
				Qdata = 1;
				Qname = "CandyQuest1"
				NameMon = "Candy Pirate"
				PosQ = CFrame.new(-1150.0400390625, 20.378934860229492, -14446.3349609375)
				PosM = CFrame.new(-1310.5003662109375, 26.016523361206055, -14562.404296875)
			elseif a >= 2450 and a <= 2474 then
				Mon = "Isle Outlaw"
				Qdata = 1;
				Qname = "TikiQuest1"
				NameMon = "Isle Outlaw"
				PosQ = CFrame.new(-16547.748046875, 61.13533401489258, -173.41360473632812)
				PosM = CFrame.new(-16442.814453125, 116.13899993896484, -264.4637756347656)
			elseif a >= 2475 and a <= 2499 then
				Mon = "Island Boy"
				Qdata = 2;
				Qname = "TikiQuest1"
				NameMon = "Island Boy"
				PosQ = CFrame.new(-16547.748046875, 61.13533401489258, -173.41360473632812)
				PosM = CFrame.new(-16901.26171875, 84.06756591796875, -192.88906860351562)
			elseif a >= 2500 and a <= 2524 then
				Mon = "Sun-kissed Warrior"
				Qdata = 1;
				Qname = "TikiQuest2"
				NameMon = "Sun-kissed Warrior"
				PosQ = CFrame.new(-16538, 55, 1049)
				PosM = CFrame.new(-16347, 64, 984)
			elseif a >= 2525 and a <= 2550 then
				Mon = "Isle Champion"
				Qdata = 2;
				Qname = "TikiQuest2"
				NameMon = "Isle Champion"
				PosQ = CFrame.new(-16539.078125, 55.68632888793945, 1051.5738525390625)
				PosM = CFrame.new(-16641.6796875, 235.7825469970703, 1031.282958984375) -- Tiki Outpost
	-- TIKI OUTPOST
			elseif a >= 2551 and a <= 2574 then
				Mon = "Serpent Hunter"
				Qdata = 1;
				Qname = "TikiQuest3";
				NameMon = "Serpent Hunter"
				PosQ = CFrame.new(-16665.1914, 104.596405, 1579.69434, 0.951068401, -0, -0.308980465, 0, 1, -0, 0.308980465, 0, 0.951068401)
				PosM = CFrame.new(-16521.0625, 106.09285, 1488.78467, 0.469467044, 0, 0.882950008, 0, 1, 0, -0.882950008, 0, 0.469467044)
			elseif a >= 2575 and a <= 2599 then -- CHỈ TỚI 2599, để 2600 chuyển qua Submarine
				Mon = "Skull Slayer"
				Qdata = 2;
				Qname = "TikiQuest3";
				NameMon = "Skull Slayer"
				PosQ = CFrame.new(-16665.1914, 104.596405, 1579.69434, 0.951068401, -0, -0.308980465, 0, 1, -0, 0.308980465, 0, 0.951068401)
				PosM = CFrame.new(-16887.7305, 113.074638, 1629.97778, -0.559032857, 1.2313353e-08, -0.829145491, 1.05618814e-09, 1, 1.41385428e-08, 0.829145491, 7.02817626e-09, -0.559032857)

	-- SUBMARINE AREA (đúng mốc 2600 / 2625 / 2650 / 2675)
			elseif a >= 2600 and a <= 2624 then
				Mon = "Reef Bandits"
				Qdata = 1;
				Qname = "SubmergedQuest1";
				NameMon = "Reef Bandits"
				PosQ = CFrame.new(10882.264, -2086.322, 10034.226) -- NPC Submerged
				PosM = CFrame.new(10736.6191, -2087.8439, 9338.4882)
			elseif a >= 2625 and a <= 2649 then
				Mon = "Coral Pirates"
				Qdata = 2;
				Qname = "SubmergedQuest1";
				NameMon = "Coral Pirates"
				PosQ = CFrame.new(10882.264, -2086.322, 10034.226)
				PosM = CFrame.new(10965.1025, -2158.8842, 9177.2597)
			elseif a >= 2650 and a <= 2674 then
				Mon = "Sea Chanters"
				Qdata = 1;
				Qname = "SubmergedQuest2";
				NameMon = "Sea Chanters"
				PosQ = CFrame.new(10882.264, -2086.322, 10034.226)
				PosM = CFrame.new(10621.0342, -2087.8440, 10102.0332)
			elseif a >= 2675 and a <= 2699 then
				Mon = "Ocean Prophets"
				Qdata = 2;
				Qname = "SubmergedQuest2";
				NameMon = "Ocean Prophets"
				PosQ = CFrame.new(10882.264, -2086.322, 10034.226)
				PosM = CFrame.new(11056.1445, -2001.6717, 10117.4493)
			elseif a >= 2700 and a <= 2724 then
				Mon = "High Disciple"
				Qdata = 1;
				Qname = "SubmergedQuest3";
				NameMon = "High Disciple"
				PosQ = CFrame.new(9640.08789, -1992.44507, 9613.65234, -0.957327187, 4.11991223e-08, 0.289006323, 1.5775445e-08, 1, -9.02985846e-08, -0.289006323, -8.18860855e-08, -0.957327187)
				PosM = CFrame.new(9750.41602, -1966.93884, 9753.36035, -0.749824047, 5.57797613e-08, -0.661637306, 2.03500754e-08, 1, 6.1243199e-08, 0.661637306, 3.24572511e-08, -0.749824047)
			elseif a >= 2725 then
				Mon = "Grand Devotee"
				Qdata = 2;
				Qname = "SubmergedQuest3";
				NameMon = "Grand Devotee"
				PosQ = CFrame.new(9640.08789, -1992.44507, 9613.65234, -0.957327187, 4.11991223e-08, 0.289006323, 1.5775445e-08, 1, -9.02985846e-08, -0.289006323, -8.18860855e-08, -0.957327187)
				PosM = CFrame.new(9611.70508, -1993.47119, 9882.68848, -0.591375351, 4.14332426e-08, -0.806396425, 4.73774868e-08, 1, 1.66361875e-08, 0.806396425, -2.83668058e-08, -0.591375351)
			end
		end
	end
MaterialMon=function()local a=game.Players.LocalPlayer;local b=a.Character and a.Character:FindFirstChild("HumanoidRootPart")if not b then return end;shouldRequestEntrance=function(c,d)local e=(b.Position-c).Magnitude;if e>=d then replicated.Remotes.CommF_:InvokeServer("requestEntrance",c)end end;if World1 then if SelectMaterial=="Angel Wings"then MMon={"Shanda","Royal Squad","Royal Soldier","Wysper","Thunder God"}MPos=CFrame.new(-4698,845,-1912)SP="Default"local c=Vector3.new(-4607.82275,872.54248,-1667.55688)shouldRequestEntrance(c,10000)elseif SelectMaterial=="Leather + Scrap Metal"then MMon={"Brute","Pirate"}MPos=CFrame.new(-1145,15,4350)SP="Default"elseif SelectMaterial=="Magma Ore"then MMon={"Military Soldier","Military Spy","Magma Admiral"}MPos=CFrame.new(-5815,84,8820)SP="Default"elseif SelectMaterial=="Fish Tail"then MMon={"Fishman Warrior","Fishman Commando","Fishman Lord"}MPos=CFrame.new(61123,19,1569)SP="Default"local c=Vector3.new(61163.8515625,5.342342376708984,1819.7841796875)shouldRequestEntrance(c,17000)end elseif World2 then if SelectMaterial=="Leather + Scrap Metal"then MMon={"Marine Captain"}MPos=CFrame.new(-2010.5059814453125,73.00115966796875,-3326.620849609375)SP="Default"elseif SelectMaterial=="Magma Ore"then MMon={"Magma Ninja","Lava Pirate"}MPos=CFrame.new(-5428,78,-5959)SP="Default"elseif SelectMaterial=="Ectoplasm"then MMon={"Ship Deckhand","Ship Engineer","Ship Steward","Ship Officer"}MPos=CFrame.new(911.35827636719,125.95812988281,33159.5390625)SP="Default"local c=Vector3.new(61163.8515625,5.342342376708984,1819.7841796875)shouldRequestEntrance(c,18000)elseif SelectMaterial=="Mystic Droplet"then MMon={"Water Fighter"}MPos=CFrame.new(-3385,239,-10542)SP="Default"elseif SelectMaterial=="Radioactive Material"then MMon={"Factory Staff"}MPos=CFrame.new(295,73,-56)SP="Default"elseif SelectMaterial=="Vampire Fang"then MMon={"Vampire"}MPos=CFrame.new(-6033,7,-1317)SP="Default"end elseif World3 then if SelectMaterial=="Scrap Metal"then MMon={"Jungle Pirate","Forest Pirate"}MPos=CFrame.new(-11975.78515625,331.7734069824219,-10620.0302734375)SP="Default"elseif SelectMaterial=="Fish Tail"then MMon={"Fishman Raider","Fishman Captain"}MPos=CFrame.new(-10993,332,-8940)SP="Default"elseif SelectMaterial=="Conjured Cocoa"then MMon={"Chocolate Bar Battler","Cocoa Warrior"}MPos=CFrame.new(620.6344604492188,78.93644714355469,-12581.369140625)SP="Default"elseif SelectMaterial=="Dragon Scale"then MMon={"Dragon Crew Archer","Dragon Crew Warrior"}MPos=CFrame.new(6594,383,139)SP="Default"elseif SelectMaterial=="Gunpowder"then MMon={"Pistol Billionaire"}MPos=CFrame.new(-84.8556900024414, 85.62061309814453, 6132.0087890625)SP="Default"elseif SelectMaterial=="Mini Tusk"then MMon={"Mythological Pirate"}MPos=CFrame.new(-13545,470,-6917)SP="Default"elseif SelectMaterial=="Demonic Wisp"then MMon={"Demonic Soul"}MPos=CFrame.new(-9495.6806640625,453.58624267578125,5977.3486328125)SP="Default"end end end
QuestNeta = function()
  local Neta = QuestCheck()
  return {
    [1] = Mon,
    [2] = Qdata,
    [3] = Qname,
    [4] = PosM,
    [5] = NameMon,
    [6] = PosQ
  }
end


local UI_RAW_URL = ""
-- ===== Interface Banana Cat Hub (incluída no arquivo) =====
-- interface: the tab code talks to the Banana interface
do
	local lib = { Flags = {} }
	local function run(cb, ...)
		if not cb then return end
		local args = table.pack(...)
		task.spawn(function()
			local ok, err = pcall(cb, table.unpack(args, 1, args.n))
			if not ok then warn("[UI] " .. tostring(err)) end
		end)
	end
	local function label(c) return tostring(c.Name or c.Title or "-") end
	local function makeTab(title)
		local page = __BM.CreatePage({ Page_Name = title, Page_Title = title })
		local T, section = {}, nil
		local function sec()
			section = section or page.CreateSection("Main")
			return section
		end
		function T:AddSection(n)
			if type(n) == "table" then n = n[1] or n.Name or n.Title end
			section = page.CreateSection(tostring(n or ""))
		end
		function T:AddButton(c)
			local ui = sec().CreateButton({ Title = label(c) }, function() run(c.Callback) end)
			return { Set = function(_, x, d) pcall(function() ui.SetTitle(tostring(d or x)) end) end }
		end
		function T:AddToggle(c)
			local ui = sec().CreateToggle({ Title = label(c), Desc = c.Desc or c.Description, Default = c.Default == true }, function(v)
				if c.Flag then lib.Flags[c.Flag] = v end
				run(c.Callback, v)
			end)
			return { Set = function(_, v) pcall(function() ui.SetStage(v == true) end) end }
		end
		function T:AddSlider(c)
			local ui = sec().CreateSlider({ Title = label(c), Min = c.Min, Max = c.Max, Default = tonumber(c.Default) or c.Min, Precise = true }, function(v)
				if c.Flag then lib.Flags[c.Flag] = v end
				run(c.Callback, v)
			end)
			return { Set = function(_, v) pcall(function() ui.SetValue(v) end) end }
		end
		function T:AddDropdown(c)
			local multi, h, ui = c.MultiSelect == true, {}, nil
			local options = c.Options or {}
			local map = type(c.Default) == "table" and c.Default or {}
			local function list()
				if not multi then return options end
				local out = {}
				for _, n in ipairs(options) do out[n] = map[n] and true or false end
				return out
			end
			ui = sec().CreateDropdown({ Title = label(c), List = list(), Search = true, Selected = multi, Default = not multi and c.Default or nil }, function(x, y)
				local v = x
				if multi then
					map[x] = y or nil
					v = map
				end
				if c.Flag then lib.Flags[c.Flag] = v end
				run(c.Callback, v)
			end)
			function h:Activate(name)
				if not table.find(options, name) then return false end
				pcall(function() if multi then ui.SetValue(name, not map[name]) else ui.SetValue(name) end end)
				return true
			end
			function h:Set(v)
				if type(v) ~= "table" then h:Activate(v) return end
				options = v
				table.clear(map)
				pcall(function() ui.GetNewList(list()) end)
			end
			return h
		end
		function T:AddTextBox(c)
			local def = tostring(c.Default or "")
			local ui = sec().CreateBox({ Title = label(c), Placeholder = c.PlaceholderText or "", Number = false, Default = def ~= "" and def or nil }, function(v) run(c.Callback, v) end)
			return { Set = function(_, v) pcall(function() ui.SetValue(tostring(v)) end) end }
		end
		function T:AddParagraph(c)
			local title = label(c)
			local body = tostring(c.Content or c.Text or c.Desc or "")
			local function text() return body == "" and title or (title .. " : " .. body) end
			local ui = sec().CreateLabel({ Title = text() })
			local function paint() pcall(function() ui.SetText(text()) end) end
			return {
				SetTitle = function(_, v) title = tostring(v) paint() end,
				SetDesc = function(_, v) body = tostring(v) paint() end,
				Set = function(_, x, y)
					if y ~= nil then title, body = tostring(x), tostring(y) else body = tostring(x) end
					paint()
				end,
			}
		end
		function T:AddDiscordInvite() end
		return T
	end
	function lib:MakeWindow()
		local W = {}
		function W:MakeTab(t) return makeTab(t.Title or t.Name or "Tab") end
		function W:AddMinimizeButton() end
		return W
	end
	redzlib = lib
end

Window = redzlib:MakeWindow({
  Title = "Banana Cat Hub",
  SubTitle = "Blox Fruits",
  SaveFolder = "DleteV5.lua"
})
getgenv().__SusMenuLoaded = true

pcall(function()
    MinimizeButton = Window:AddMinimizeButton({
        Button = { 
            Image = "rbxassetid://", 
            BackgroundTransparency = 0,
            Size = UDim2.new(0, 28, 0, 28),
            BackgroundColor3 = Color3.fromRGB(30, 30, 30),
            BorderMode = Enum.BorderMode.Inset,
            BorderSizePixel = 1,
            BorderColor3 = Color3.fromRGB(255, 140, 0)
        },
        Corner = { 
            CornerRadius = UDim.new(1, 0) 
        },
    })
end)
print("[Sus DEBUG] Window created OK")
Tabs = {
    Info = Window:MakeTab({ Title = "Status & Server", Icon = "home" }),
    Main = Window:MakeTab({ Title = "Tab General", Icon = "axe" }),
    Settings = Window:MakeTab({ Title = "Tab Settings", Icon = "rbxassetid://7734053495" }),
    Fish = Window:MakeTab({ Title = "Tab Fishing", Icon = "rbxassetid://127664059821666" }),
    Quests = Window:MakeTab({ Title = "Tab Stack Farm", Icon = "rbxassetid://13075622619" }),
    Hop = Window:MakeTab({ Title = "Tab Hop", Icon = "rbxassetid://7734053495" }),
    SeaEvent = Window:MakeTab({ Title = "Tab Sea Event", Icon = "rbxassetid://10709783577" }),
    Mirage = Window:MakeTab({ Title = "Tab Mirage", Icon = "mountain" }),
    Race = Window:MakeTab({ Title = "Tab Upgrade Race", Icon = "rbxassetid://11162889532" }),
    Drago = Window:MakeTab({ Title = "Tab Dragon Dojo", Icon = "flame" }),
    Prehistoric = Window:MakeTab({ Title = "Tab Volcano", Icon = "tent" }),
    Raids = Window:MakeTab({ Title = "Tab Fruits And Raid", Icon = "apple" }),
    PlayerPVP = Window:MakeTab({ Title = "Tab PvP", Icon = "crosshair" }),
    Travel = Window:MakeTab({ Title = "Tab Teleport", Icon = "rbxassetid://11155986081" }),
    Shop = Window:MakeTab({ Title = "Tab Shop", Icon = "shop" }),
    Misc = Window:MakeTab({ Title = "Tab Misc", Icon = "rbxassetid://6031280882" }),
    Christmas = Window:MakeTab({ Title = "Tab Christmas", Icon = "gift" })
}

print("[Sus DEBUG] Tabs created OK")

-- ===== Christmas: Gift Hunt (adaptado do farm de abóboras) =====
do
	local ok0, err0 = pcall(function()
	local RunService = game:GetService("RunService")
	local VIM = game:GetService("VirtualInputManager")
	local RS = game:GetService("ReplicatedStorage")
	local me = game:GetService("Players").LocalPlayer
	local tab = Tabs.Christmas
	local st = { on = false, noclip = nil, skip = {}, folderName = "", killMobs = true, click = true, extra = 0, scanAt = 0, cache = {} }

	local notify = function(m) pcall(function() SusNotify("Banana Cat Hub", m, 4) end) end

	tab:AddSection("Gift Hunt")
	tab:AddParagraph({ Title = "Auto Collect Gifts", Content = "Flies to the nearest gift, hits it until it breaks, kills any creature that spawns from it, then goes to the next one." })

	local patterns = { "gift", "present", "xmas", "christmas", "santa" }
	local function matches(name)
		name = string.lower(name)
		for _, p in ipairs(patterns) do if string.find(name, p, 1, true) then return true end end
		return false
	end
	local function partOf(o)
		if not o then return nil end
		if o:IsA("BasePart") then return o end
		if o:IsA("Model") and o.PrimaryPart then return o.PrimaryPart end
		return o:FindFirstChild("HumanoidRootPart", true) or o:FindFirstChildWhichIsA("BasePart", true)
	end
	local function insideCharacterOrEnemy(o)
		local e = workspace:FindFirstChild("Enemies")
		if e and o:IsDescendantOf(e) then return true end
		for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
			if p.Character and o:IsDescendantOf(p.Character) then return true end
		end
		return false
	end

	-- lista os presentes: pasta digitada > pasta com nome parecido > qualquer objeto "gift/present"
	local function targets()
		if tick() - st.scanAt < 1.5 then return st.cache end
		st.scanAt = tick()
		local out = {}
		local custom = st.folderName ~= "" and workspace:FindFirstChild(st.folderName, true)
		if custom then
			for _, o in ipairs(custom:GetChildren()) do out[#out + 1] = o end
		else
			local folders = {}
			for _, o in ipairs(workspace:GetChildren()) do
				if (o:IsA("Folder") or o:IsA("Model")) and matches(o.Name) and #o:GetChildren() > 0 then
					folders[#folders + 1] = o
				end
			end
			if #folders > 0 then
				for _, f in ipairs(folders) do
					for _, o in ipairs(f:GetChildren()) do out[#out + 1] = o end
				end
			else
				for _, o in ipairs(workspace:GetDescendants()) do
					if (o:IsA("Model") or o:IsA("BasePart")) and matches(o.Name) and not insideCharacterOrEnemy(o)
						and not (o.Parent and o.Parent:IsA("Model") and matches(o.Parent.Name)) then
						out[#out + 1] = o
					end
				end
			end
		end
		st.cache = out
		return out
	end

	local deadKeys = { "Collected", "Taken", "Dead", "Defeated", "Killed", "Destroyed", "Broken", "Claimed", "Completed", "Opened" }
	local function health(o)
		local h = o:FindFirstChildWhichIsA("Humanoid", true)
		if h then return h.Health end
		for _, k in ipairs({ "Health", "HP", "Hp", "CurrentHealth" }) do
			local a = o:GetAttribute(k)
			if type(a) == "number" then return a end
			local v = o:FindFirstChild(k, true)
			if v and v:IsA("ValueBase") and tonumber(v.Value) then return tonumber(v.Value) end
		end
	end
	local function visible(o)
		if o:IsA("BasePart") and o.Transparency < 0.95 then return true end
		for _, d in ipairs(o:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency < 0.95 then return true end
		end
		return false
	end
	local function dead(o)
		if not o or not o.Parent or not o:IsDescendantOf(workspace) then return true end
		local p = partOf(o)
		if p and not p:IsDescendantOf(workspace) then return true end
		for _, inst in ipairs({ o, p }) do
			for _, k in ipairs(deadKeys) do if inst:GetAttribute(k) then return true end end
		end
		local hp = health(o)
		return hp ~= nil and hp <= 0
	end

	local function equip()
		local ch = me.Character
		if not ch or ch:FindFirstChildOfClass("Tool") then return end
		pcall(EquipWeapon, _G.SelectWeapon)
		if ch:FindFirstChildOfClass("Tool") then return end
		local hum = ch:FindFirstChildOfClass("Humanoid")
		for _, t in ipairs(me.Backpack:GetChildren()) do
			if t:IsA("Tool") and (t.ToolTip == "Melee" or t.ToolTip == "Sword") and hum then
				pcall(function() hum:EquipTool(t) end) break
			end
		end
	end
	local function hit(o, part)
		local net = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Net")
		local ra = net and net:FindFirstChild("RE/RegisterAttack")
		local rh = net and net:FindFirstChild("RE/RegisterHit")
		if ra and rh then
			pcall(function() ra:FireServer(0) end)
			pcall(function() rh:FireServer(part, { { o, part } }) end)
			pcall(function() rh:FireServer(part) end)
		end
		if st.click then
			pcall(function() local t = me.Character:FindFirstChildOfClass("Tool") if t then t:Activate() end end)
			pcall(function() VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0) VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0) end)
		end
	end

	local function movers(ch)
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then return end
		local bc = hrp:FindFirstChild("BodyClip") if bc then bc:Destroy() end
		if not hrp:FindFirstChild("FarmBodyVelocity") then
			local v = Instance.new("BodyVelocity") v.Name = "FarmBodyVelocity"
			v.MaxForce = Vector3.new(math.huge, math.huge, math.huge) v.Velocity = Vector3.zero v.Parent = hrp
		end
		hum.PlatformStand = true
	end
	local function clearMovers()
		local ch = me.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if hrp then for _, n in ipairs({ "FarmBodyVelocity", "FarmBodyGyro" }) do local m = hrp:FindFirstChild(n) if m then m:Destroy() end end end
		if hum then hum.PlatformStand = false end
	end

	-- bate no alvo (presente ou criatura) até morrer; true = morreu
	local function fight(o, maxTime, stand)
		local started, lastHp, hpSince, lastHit = tick(), nil, tick(), 0
		local side
		while st.on and tick() - started < maxTime do
			if dead(o) then return true end
			local ch = me.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local part = partOf(o)
			if not hrp or not part then return false end
			if not side then
				local d = Vector3.new(hrp.Position.X - part.Position.X, 0, hrp.Position.Z - part.Position.Z)
				side = d.Magnitude > 0.1 and d.Unit or Vector3.new(0, 0, 1)
			end
			local pos = part.Position + side * stand + Vector3.new(0, stand > 3 and 4 or 0, 0)
			local goal = CFrame.lookAt(pos, Vector3.new(part.Position.X, pos.Y, part.Position.Z))
			if (hrp.Position - part.Position).Magnitude > 12 then
				movers(ch)
				local speed = math.max(tonumber(getgenv().TweenSpeedFar) or 270, 80)
				local dt = math.min(RunService.Heartbeat:Wait(), 0.1)
				local delta = pos - hrp.Position
				hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * dt))
				hrp.AssemblyLinearVelocity = Vector3.zero
			else
				clearMovers()
				hrp.CFrame = goal
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
			if tick() - lastHit >= 0.12 then
				lastHit = tick() equip() hit(o, part)
			end
			local hp = health(o)
			if hp then
				if hp ~= lastHp then lastHp, hpSince = hp, tick()
				elseif tick() - hpSince > 8 then return false end
			end
			task.wait()
		end
		return false
	end

	local function enemySet()
		local s, e = {}, workspace:FindFirstChild("Enemies")
		if e then for _, m in ipairs(e:GetChildren()) do s[m] = true end end
		return s
	end
	-- criaturas novas perto do ponto onde o presente estava
	local function newMobs(before, origin, radius)
		local out, e = {}, workspace:FindFirstChild("Enemies")
		if not e then return out end
		for _, m in ipairs(e:GetChildren()) do
			local r = m:FindFirstChild("HumanoidRootPart")
			local h = m:FindFirstChildOfClass("Humanoid")
			if not before[m] and r and h and h.Health > 0 and (r.Position - origin).Magnitude <= radius then out[#out + 1] = m end
		end
		return out
	end

	local function nearest(hrp)
		local best, bd = nil, math.huge
		for _, o in ipairs(targets()) do
			if not st.skip[o] and not dead(o) then
				local p = partOf(o)
				if p then
					local d = (p.Position - hrp.Position).Magnitude
					if d < bd then best, bd = o, d end
				end
			end
		end
		return best
	end

	local function start()
		if st.on then return end
		st.on = true
		notify("Auto Collect Gifts ON")
		st.noclip = RunService.Stepped:Connect(function()
			local ch = me.Character
			if ch then for _, p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
		end)
		task.spawn(function()
			while st.on do
				pcall(function()
					local ch = me.Character
					local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
					local hum = ch and ch:FindFirstChildOfClass("Humanoid")
					if not hrp or not hum or hum.Health <= 0 then return end
					local o = nearest(hrp)
					if not o then
						clearMovers()
						if next(st.skip) then st.skip = {} end
						return
					end
					local part = partOf(o)
					local origin = part and part.Position or hrp.Position
					local before = enemySet()
					_G.HalloweenFarm = true -- libera o ataque rápido do hub
					local res = fight(o, 40, 1)
					st.skip[o] = true
					if st.killMobs then
						local t0 = tick()
						local mobs = {}
						while st.on and tick() - t0 < 1.5 and #mobs == 0 do
							task.wait(0.15)
							mobs = newMobs(before, origin, 90)
						end
						for _, m in ipairs(mobs) do
							if not st.on then break end
							fight(m, 30, 8)
						end
					end
					_G.HalloweenFarm = nil
					clearMovers()
					if res and st.extra > 0 then
						local t0 = tick()
						while st.on and tick() - t0 < st.extra do task.wait(0.1) end
					end
				end)
				task.wait()
			end
		end)
	end
	local function stop()
		st.on = false
		_G.HalloweenFarm = nil
		if st.noclip then st.noclip:Disconnect() st.noclip = nil end
		pcall(clearMovers)
	end

	tab:AddToggle({ Name = "Auto Collect Gifts", Default = false, Callback = function(v) if v then start() else stop() end end })
	tab:AddToggle({ Name = "Kill Creatures From Gifts", Default = true, Callback = function(v) st.killMobs = v end })
	tab:AddToggle({ Name = "Auto Click", Default = true, Callback = function(v) st.click = v end })
	tab:AddSlider({ Name = "Extra Wait Between Gifts (s)", Min = 0, Max = 5, Default = 0, Callback = function(v) st.extra = tonumber(v) or 0 end })
	tab:AddTextBox({ Name = "Gift Folder Name (optional)", PlaceholderText = "empty = auto detect", Callback = function(v)
		st.folderName = tostring(v or "") st.scanAt = 0
		notify(st.folderName == "" and "Gift folder: auto detect" or ("Gift folder: " .. st.folderName))
	end })
	tab:AddButton({ Name = "Scan Gifts (print to console F9)", Callback = function()
		st.scanAt = 0
		local list = targets()
		print("[Gift Scan] " .. #list .. " object(s) found")
		for i, o in ipairs(list) do
			if i > 40 then print("...") break end
			print(" -", o:GetFullName(), o.ClassName)
		end
		notify("Found " .. #list .. " gift object(s). Check the console (F9).")
	end })
	end)
	if not ok0 then warn("[Christmas] " .. tostring(err0)) end
end



local SusImportedEnv, RunInImportedEnv
do
    local okFenv, nativeEnv = pcall(function() return getfenv and getfenv() end)
    nativeEnv = (okFenv and type(nativeEnv) == "table") and nativeEnv or _G
    local nativeGlobal = getgenv()

    local sharedKeys = {
        Settings = Settings,
        HostWindow = Window,
        HostTabs = Tabs,
        HostGlobal = _G,
        _tp = _tp,
        StopTween = StopTween,
        debug = _SkiMergeNativeDebug,
        SafeRequire = SafeRequire,
        SafeHttpGet = SafeHttpGet,
        GetSafeGuiParent = GetSafeGuiParent,
        UI_RAW_URL = UI_RAW_URL,
    }
    for k, v in pairs(sharedKeys) do
        nativeGlobal[k] = v
        if _G[k] == nil then _G[k] = v end
    end

    local envBacking = {
        Settings = Settings, HostWindow = Window, HostTabs = Tabs, HostGlobal = _G,
        _tp = _tp, StopTween = StopTween, debug = _SkiMergeNativeDebug,
        _G = setmetatable({}, {__index = _G, __newindex = _G}),
        game = game, workspace = workspace, Workspace = workspace,
        pairs = pairs, ipairs = ipairs, next = next, pcall = pcall, xpcall = xpcall,
        type = type, typeof = typeof, tostring = tostring, tonumber = tonumber,
        select = select, unpack = unpack, rawget = rawget, rawset = rawset,
        setmetatable = setmetatable, getmetatable = getmetatable,
        error = error, warn = warn, print = print, assert = assert,
        math = math, string = string, table = table, bit32 = bit32, os = os,
        task = task, coroutine = coroutine, tick = tick, time = time, wait = task.wait, spawn = spawn,
        CFrame = CFrame, Vector3 = Vector3, Vector2 = Vector2, UDim = UDim, UDim2 = UDim2,
        Color3 = Color3, BrickColor = BrickColor, Instance = Instance, Enum = Enum,
        TweenInfo = TweenInfo, NumberRange = NumberRange, Rect = Rect, RaycastParams = RaycastParams,
        SafeRequire = SafeRequire, SafeHttpGet = SafeHttpGet, GetSafeGuiParent = GetSafeGuiParent,
        loadstring = loadstring, require = require,
    }
    SusImportedEnv = setmetatable(envBacking, {
        __index = function(_, key)
            local value = nativeEnv[key]
            if value ~= nil then return value end
            value = nativeGlobal[key]
            if value ~= nil then return value end
            return _G[key]
        end,
        __newindex = function(tbl, key, value)
            rawset(tbl, key, value)
            if key ~= "_G" and key ~= "getgenv" and key ~= "Settings" then
                nativeGlobal[key] = value
                _G[key] = value
            end
        end,
    })
    SusImportedEnv.getgenv = function() return SusImportedEnv end
    nativeGlobal.SusImportedEnv = SusImportedEnv

    function RunInImportedEnv(moduleName, code)
        task.wait()
        local chunk, compileError = loadstring(code, "@" .. tostring(moduleName))
        if not chunk then
            warn("[Sus Module Compile Error - " .. tostring(moduleName) .. "] " .. tostring(compileError))
            return nil
        end
        if type(setfenv) == "function" then
            pcall(setfenv, chunk, SusImportedEnv)
        end
        local ok, result = pcall(chunk)
        if not ok then
            warn("[Sus Module Runtime Error - " .. tostring(moduleName) .. "]:", result)
            return nil
        end
        return result
    end
end

RunInImportedEnv("CORE_00_SHARED", [====[
-- [CORE 0.1] Settings, UI Adapter, Combat, FastHit, NightBringMob

pcall(function()
    if type(readfile) == "function" then
        local saved = game:GetService("HttpService"):JSONDecode(readfile("Sus_Merged/" .. game.Players.LocalPlayer.UserId .. ".json"))
        if type(saved) == "table" then
            for key, value in pairs(saved) do Settings[key] = value end
        end
    end
end)
-- Removed mastery modes: discard stale values loaded from previous merged configs.
for _, key in ipairs({
    "Farm Mastery", "Auto Farm Mastery 600 Melees", "Auto Farm Mastery 600 Sword In Inventory",
    "Select Method Farm Mastery", "Health %", "Start Farm"
}) do Settings[key] = nil end

Settings["Bring Mob"] = Settings["Bring Mob"] ~= false
Settings["Bring Mob Count"] = Settings["Bring Mob Count"] or 2
if Settings["Attack No Animation "] == nil then Settings["Attack No Animation "] = true end
Settings["Select Weapon"] = Settings["Select Weapon"] or "Melee"
Settings["Blox Fruit Sniper Shop"] = Settings["Blox Fruit Sniper Shop"] or {}
Settings["Select Sea Events"] = Settings["Select Sea Events"] or {}
Settings["Select Weapons Use Skill"] = Settings["Select Weapons Use Skill"] or {}
DaBringMob = false
holdskill = 0.5
IYMouse = game.Players.LocalPlayer:GetMouse()
Workspace = workspace

function SaveSettings(key, subkey, value)
    if value ~= nil then
        Settings[key] = type(Settings[key]) == "table" and Settings[key] or {}
        Settings[key][subkey] = value
    elseif key ~= nil then
        Settings[key] = subkey
    end
    if key == "Select Weapon" then HostGlobal.ChooseWP = Settings["Select Weapon"] end
    -- Update memory first: persistence is optional on executors without filesystem APIs.
    local ok, err = pcall(function()
        if type(writefile) ~= "function" or type(makefolder) ~= "function" then return end
        local folder = "Sus_Merged"
        if not isfolder(folder) then makefolder(folder) end
        writefile(folder .. "/" .. game.Players.LocalPlayer.UserId .. ".json",
            game:GetService("HttpService"):JSONEncode(Settings))
    end)
    if not ok then warn("[Sus Merge] Save settings:", err) end
end


-- Dependencies shared by Race V4, Draco and the retained Sus farm callers.
Settings["Select Method Farm"] = Settings["Select Method Farm"] or "Level Farm"
Settings["Select Weapons Fix Lava"] = Settings["Select Weapons Fix Lava"] or {}
Settings["Select Weapon Kill Golem"] = Settings["Select Weapon Kill Golem"] or "Melee"
Settings["Select Method Kill Golem"] = Settings["Select Method Kill Golem"] or "Click M1"

function GetTempleOfTime()
    local temple = workspace.Map:FindFirstChild("Temple of Time")
    if temple and not temple:GetAttribute("ClientBorrowed") then return temple end
end
function HasImportedQuest()
    local player = game.Players.LocalPlayer
    local frame = player.PlayerGui:FindFirstChild("TrackedQuestFrame")
    local inner = frame and frame:FindFirstChild("Frame")
    local header = inner and inner:FindFirstChild("header")
    local abandon = header and header:FindFirstChild("abandonQuestButton")
    if abandon and abandon.Visible then return true end
    local main = player.PlayerGui:FindFirstChild("Main")
    local quest = main and main:FindFirstChild("Quest")
    return quest ~= nil and quest.Visible == true
end
function ImportedNearLocation(name, radius)
    local locations = workspace:FindFirstChild("_WorldOrigin")
    locations = locations and locations:FindFirstChild("Locations")
    local location = locations and locations:FindFirstChild(name)
    local char = game.Players.LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    return location ~= nil and root ~= nil and (location.Position - root.Position).Magnitude <= radius
end
function ImportedAttackBlocked()
    return getgenv().ObservationDodgeActive == true or getgenv().ReceivingCDKDamage == true
end
function PrepareMultiSelectList(b, t, A)
	local a = {}
	for s in pairs(b) do
		local b = t and t[s]
		if b == nil then
			a[s] = A and true or false
		else
			a[s] = b
		end
	end
	return a
end

function EnsureAllTrueDefaults(b, t)
	if type(Settings[b]) ~= "table" then
		Settings[b] = {}
	end
	local A = false
	for a, a in ipairs(t) do
		if Settings[b][a] == nil then
			Settings[b][a] = true
			A = true
		end
	end
	if A then
		for t, A in pairs(Settings[b]) do
			SaveSettings(b, t, A)
		end
	end
end

local b = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main (minimal)")
	or (game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main"))

getgenv().ExploitReq = (syn and syn.request) or request or http_request or (http and http.request) or requests

getgenv().CheckPlaceId = game.PlaceId == 100117331123089 and 100117331123089 or 7449423635

getgenv().CheckPlaceId2 = game.PlaceId == 4442272183 and 4442272183 or 79091703265657

getgenv().CheckPlaceId3 = game.PlaceId == 2753915549 and 2753915549 or 85211729168715

t = game.Players.LocalPlayer

getgenv().getupvalue = debug.getupvalue

getgenv().getupvalues = debug.getupvalues

wOrigin = game.workspace._WorldOrigin

CommF = game.ReplicatedStorage.Remotes.CommF_

vu = game:GetService("VirtualUser")

A = (function()
	--[[
		Adapter: API UI cu -> redzlib (cung thu vien voi Sus_v4)
		Thay the loadstring UI library cu trong 3nn_main_fixed
	]]
	local CoreGui = GetSafeGuiParent()
	local function findRedzGui()
		return getgenv().__RedzScreenGui
			or (redzlib and redzlib.ScreenGui)
			or CoreGui:FindFirstChild("redz Library V5")
	end
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")

	local Options = {}
	local Window
	local NotiGui, NotiHolder

	local api = { Options = Options }

	local PageIcons = {
		["Shop"] = "shoppingcart",
		["Status And Server"] = "server",
		["LocalPlayer"] = "user",
		["Setting Farm"] = "settings",
		["Hold and Select Skill"] = "swords",
		["Farming"] = "axe",
		["Stack Farming"] = "boxes",
		["Farming Other"] = "shovel",
		["Fruit and Raid, Dungeon"] = "apple",
		["Sea Event"] = "waves",
		["Upgrade Race"] = "medal",
		["Get and Upgrade Items"] = "package",
		["Volcano Event"] = "flame",
		["ESP"] = "eye",
		["PVP"] = "crosshair",
		["Setting"] = "cog",
	}

	-- List co the la mang {..} hoac map {ten=true/false} (PrepareMultiSelectList)
	local function normalizeList(list)
		if type(list) ~= "table" then
			return {}
		end
		if list[1] ~= nil then
			local arr = {}
			for _, v in ipairs(list) do
				arr[#arr + 1] = v
			end
			return arr
		end
		local arr = {}
		for k in pairs(list) do
			arr[#arr + 1] = k
		end
		table.sort(arr)
		return arr
	end

	local function ensureNotiGui()
		if NotiGui and NotiGui.Parent then
			return
		end
		NotiGui = Instance.new("ScreenGui")
		NotiGui.Name = "Sus Notifier"
		NotiGui.ResetOnSpawn = false
		NotiGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		NotiGui.Parent = CoreGui
		NotiHolder = Instance.new("Frame")
		NotiHolder.Name = "Holder"
		NotiHolder.AnchorPoint = Vector2.new(1, 0)
		NotiHolder.Position = UDim2.new(1, -12, 0, 70)
		NotiHolder.Size = UDim2.fromOffset(280, 0)
		NotiHolder.AutomaticSize = Enum.AutomaticSize.Y
		NotiHolder.BackgroundTransparency = 1
		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, 6)
		layout.Parent = NotiHolder
		NotiHolder.Parent = NotiGui
	end

	function api.CreateNoti(config)
		config = config or {}
		ensureNotiGui()
		-- gioi han so toast cung luc
		local frames = {}
		for _, child in ipairs(NotiHolder:GetChildren()) do
			if child:IsA("Frame") then
				frames[#frames + 1] = child
			end
		end
		while #frames >= 6 do
			local oldest = table.remove(frames, 1)
			if oldest then
				oldest:Destroy()
			end
		end
		local showTime = tonumber(config.ShowTime) or 5
		local toast = Instance.new("Frame")
		toast.Name = "Toast"
		toast.Size = UDim2.new(1, 0, 0, 0)
		toast.AutomaticSize = Enum.AutomaticSize.Y
		toast.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
		toast.BorderSizePixel = 0
		toast.BackgroundTransparency = 0.05
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(120, 100, 220)
		stroke.Thickness = 1.5
		stroke.Transparency = 0.25
		stroke.Parent = toast
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = toast
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 8)
		pad.PaddingBottom = UDim.new(0, 8)
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = toast
		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, 2)
		layout.Parent = toast
		local titleLbl = Instance.new("TextLabel")
		titleLbl.Name = "Title"
		titleLbl.Size = UDim2.new(1, 0, 0, 0)
		titleLbl.AutomaticSize = Enum.AutomaticSize.Y
		titleLbl.BackgroundTransparency = 1
		titleLbl.Font = Enum.Font.GothamBold
		titleLbl.TextSize = 13
		titleLbl.TextColor3 = Color3.fromRGB(230, 230, 235)
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextWrapped = true
		titleLbl.Text = tostring(config.Title or "Banana Cat Hub")
		titleLbl.LayoutOrder = 1
		titleLbl.Parent = toast
		local descText = tostring(config.Desc or "")
		if descText ~= "" then
			local descLbl = Instance.new("TextLabel")
			descLbl.Name = "Desc"
			descLbl.Size = UDim2.new(1, 0, 0, 0)
			descLbl.AutomaticSize = Enum.AutomaticSize.Y
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.Gotham
			descLbl.TextSize = 12
			descLbl.TextColor3 = Color3.fromRGB(160, 160, 170)
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextWrapped = true
			descLbl.Text = descText
			descLbl.LayoutOrder = 2
			descLbl.Parent = toast
		end
		local scale = Instance.new("UIScale")
		scale.Parent = toast
		scale.Scale = 0.6
		toast.Parent = NotiHolder
		TweenService:Create(
			scale,
			TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 1 }
		):Play()
		task.delay(math.max(showTime, 1), function()
			if not toast or not toast.Parent then
				return
			end
			local out = TweenService:Create(
				scale,
				TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Scale = 0.01 }
			)
			out.Completed:Connect(function()
				if toast then
					toast:Destroy()
				end
			end)
			out:Play()
		end)
	end

	function api.ToggleVisibility(visible)
		pcall(function()
			local gui = findRedzGui()
			if not gui then
				return
			end
			if visible == nil then
				gui.Enabled = not gui.Enabled
			else
				gui.Enabled = visible and true or false
			end
		end)
	end

	local MainCache
	function api.CreateMain(config)
		if MainCache then
			return MainCache
		end
		config = config or {}
		Window = HostWindow

		local Main = {}

		function Main.CreatePage(pageConfig)
			pageConfig = pageConfig or {}
			local pageName = pageConfig.Page_Name or pageConfig.Page_Title or "Page"
			local tabMap = {
                ["Fruit and Raid, Dungeon"] = HostTabs.Raids,
                ["Sea Event"] = HostTabs.SeaEvent,
                ["PVP"] = HostTabs.PlayerPVP,
                ["Hold and Select Skill"] = HostTabs.Settings,
                ["Get and Upgrade Items"] = HostTabs.Quests,
                ["Farming"] = HostTabs.Main,
                ["Farming Other"] = HostTabs.Drago,
                ["Fishing Imported"] = HostTabs.Fish,
                ["Observation Imported"] = HostTabs.Quests,
                ["Secret Quest Imported"] = HostTabs.Quests,
                ["Upgrade Race"] = HostTabs.Race,
                ["Volcano Event"] = HostTabs.Prehistoric,
                ["Setting Farm"] = HostTabs.Settings,
                ["LocalPlayer"] = HostTabs.Settings,
            }
            local tab = assert(tabMap[pageName], "Unmapped imported page: " .. pageName)
			local Page = {}

			function Page.CreateSection(sectionName)
                local tab = (pageName == "Upgrade Race" and sectionName == "Race Draco") and HostTabs.Drago
                    or tab
				if type(sectionName) == "table" then
					sectionName = sectionName[1] or sectionName.Name or sectionName.Title or "Section"
				end
				sectionName = tostring(sectionName or "Section")
				tab:AddSection(sectionName)
				local Section = {}

				function Section.CreateButton(cfg, cb)
					cfg = cfg or {}
					local title = cfg.Title or cfg.Name or "Button"
					Options[title] = {
						type = "button",
						value = title,
						Page_Name = pageName,
						Section_Name = sectionName,
					}
					tab:AddButton({
						Name = title,
						Desc = cfg.Desc or "",
						Callback = function()
							if cb then
								cb()
							end
						end,
					})
				end

				function Section.CreateToggle(cfg, cb)
					cfg = cfg or {}
					local title = cfg.Title or cfg.Name or "Toggle"
					local default = cfg.Default
					if default == nil then
						default = false
					end
					local entry = {
						type = "toggle",
						value = default,
						Page_Name = pageName,
						Section_Name = sectionName,
					}
					Options[title] = entry
					local handle = {}
					local applying = false
                    local emitted = nil
					local function onRz(v)
						if v == nil then
							v = false
						end
						entry.value = v
						if applying then
							return
						end
						if cb and emitted ~= v then
                            emitted = v
                            cb(v)
                        end
					end
					local rz = tab:AddToggle({
						Name = title,
						Desc = cfg.Desc or "",
						Default = default,
						Callback = onRz,
					})
					-- SetStage/SetValue: dot hay colon cung dung duoc, cb chay dung 1 lan
					local function setValue(a, b)
						local v = b
						if a ~= handle then
							v = a
						end
						if v == nil then
							v = false
						end
						applying = true
						pcall(function()
							rz:Set(v)
						end)
						applying = false
						entry.value = v
						if cb and emitted ~= v then
                            emitted = v
                            cb(v)
                        end
					end
					handle.SetStage = setValue
					handle.SetValue = setValue
					entry.FunctionCreate = handle
					return handle
				end

				function Section.CreateDropdown(cfg, cb)
					cfg = cfg or {}
					local title = cfg.Title or cfg.Name or "Dropdown"
					local multi = cfg.Selected == true
					local listArr = normalizeList(cfg.List)
					local default = cfg.Default
					local entry = {
						type = multi and "priority_dropdown" or "dropdown",
						list = listArr,
						value = multi and (type(default) == "table" and default or {}) or default,
						Page_Name = pageName,
						Section_Name = sectionName,
					}
					Options[title] = entry
					local handle = {}
					local applying = false
					local rz, dropFrame
					local function onRz(v)
						entry.value = v
						if applying then
							return
						end
						if cb then
							cb(v)
						end
					end
					-- giu ref cua NoClickFrame (child cua folder "Dropdown") de Select bang UI
					local holder = findRedzGui()
					holder = holder and holder:FindFirstChild("Dropdown")
					local before = {}
					if holder then
						for _, c in ipairs(holder:GetChildren()) do
							before[c] = true
						end
					end
					rz = tab:AddDropdown({
						Name = title,
						Desc = cfg.Desc or "",
						Options = listArr,
						Default = default,
						MultiSelect = multi,
						Callback = onRz,
					})
					if holder then
						for _, c in ipairs(holder:GetChildren()) do
							if not before[c] then
								dropFrame = c
							end
						end
					end
					local function findOptionButton(name)
						if not dropFrame then
							return nil
						end
						local scroll = dropFrame:FindFirstChildWhichIsA("ScrollingFrame", true)
						if not scroll then
							return nil
						end
						for _, b in ipairs(scroll:GetChildren()) do
							if b.Name == "Option" then
								local tl = b:FindFirstChildWhichIsA("TextLabel")
								if tl and tl.Text == name then
									return b
								end
							end
						end
						return nil
					end
				local function activate(name)
					do return rz:Activate(name) end
					local btn = findOptionButton(name)
					if not btn then
						return false
					end
					-- NoClickFrame mac dinh an -> hien thi tam thoi truoc khi Activate
					local wasVisible = false
					if dropFrame then
						wasVisible = dropFrame.Visible
						if not wasVisible then
							pcall(function()
								dropFrame.Visible = true
							end)
						end
					end
					pcall(function()
						btn:Activate()
					end)
					if dropFrame and not wasVisible then
						pcall(function()
							dropFrame.Visible = false
						end)
					end
					return true
				end
					-- SetValue: dot/colon; multi nhan map {ten=bool}
					local function setValue(a, b)
						local v = b
						if a ~= handle then
							v = a
						end
						if multi then
							if type(v) ~= "table" then
								return
							end
							applying = true
							local current = type(entry.value) == "table" and entry.value or {}
							for _, n in ipairs(listArr) do
								local want = false
								if v[n] then
									want = true
								end
								local have = false
								if current[n] then
									have = true
								end
								if want ~= have then
									activate(n)
								end
							end
							applying = false
							entry.value = current
							if cb then
								cb(current)
							end
						else
							v = tostring(v)
							applying = true
							local found = activate(v)
							applying = false
							if not found then
								entry.value = v
							end
							if cb then
								cb(entry.value)
							end
						end
					end
					-- GetNewList: thay list, giu ton trong neu con ton tai
					local function getNewList(a, b)
						local list = b
						if a ~= handle then
							list = a
						end
						list = normalizeList(list)
						local prevSingle = nil
						local prevMulti = nil
						if multi then
							prevMulti = {}
							local cur = type(entry.value) == "table" and entry.value or {}
							for k, val in pairs(cur) do
								if val then
									prevMulti[k] = true
								end
							end
						else
							prevSingle = entry.value
						end
						applying = true
						pcall(function()
							rz:Set(list)
						end)
						entry.list = list
						if multi then
							for _, n in ipairs(list) do
								if prevMulti[n] then
									activate(n)
								end
							end
						else
							if prevSingle ~= nil then
								activate(tostring(prevSingle))
							end
						end
						applying = false
						if cb then
							cb(entry.value)
						end
					end
					handle.SetValue = setValue
					handle.GetNewList = getNewList
					entry.FunctionCreate = handle
					return handle
				end

				function Section.CreateLabel(cfg)
					cfg = cfg or {}
					local title = cfg.Title or cfg.Name or ""
					local entry = {
						type = "textlabel",
						text = title,
						Page_Name = pageName,
						Section_Name = sectionName,
					}
					Options[title] = entry
					local handle = {}
					local currentText = title
					local para = tab:AddParagraph({
						Title = title,
						Text = "",
					})
					-- SetText: dot/colon; GetText: BuildSchema doc
					handle.SetText = function(a, b)
						local s = b
						if a ~= handle then
							s = a
						end
						if s == nil then
							s = ""
						else
							s = tostring(s)
						end
						currentText = s
						entry.text = s
						pcall(function()
							para:SetTitle(s)
						end)
					end
					handle.GetText = function()
						return currentText
					end
					entry.FunctionCreate = handle
					return handle
				end

				function Section.CreateBox(cfg, cb)
					cfg = cfg or {}
					local title = cfg.Title or cfg.Name or "Box"
					local default = cfg.Default
					local entry = {
						type = "box",
						value = default or "",
						Page_Name = pageName,
						Section_Name = sectionName,
					}
					Options[title] = entry
					local handle = {}
					local numberMode = cfg.Number and true or false
					local function emit(text)
						local out = text
						if numberMode then
							local n = tonumber(text)
							if n ~= nil then
								out = n
							end
						end
						entry.value = out
						if cb then
							cb(out)
						end
						return out
					end
					-- tim TextBox moi duoc tao de SetValue cap nhat UI
					local before = {}
					local gui = findRedzGui()
					if gui then
						for _, d in ipairs(gui:GetDescendants()) do
							if d:IsA("TextBox") then
								before[d] = true
							end
						end
					end
					tab:AddTextBox({
						Name = title,
						Desc = cfg.Desc or "",
						Default = default,
						PlaceholderText = cfg.Placeholder or "Input",
						Callback = function(text)
							emit(text)
						end,
					})
					local inst
					if gui then
						for _, d in ipairs(gui:GetDescendants()) do
							if d:IsA("TextBox") and not before[d] then
								inst = d
							end
						end
					end
					-- redzlib khong dung Default cua TextBox -> tu hien thi len UI
					if inst and default ~= nil then
						local dt = tostring(default)
						if dt:gsub(" ", ""):len() > 0 then
							pcall(function()
								inst.Text = dt
							end)
						end
					end
					local function setValue(a, b)
						local v = b
						if a ~= handle then
							v = a
						end
						v = tostring(v or "")
						emit(v)
						if inst then
							pcall(function()
								inst.Text = v
							end)
						end
					end
					handle.SetValue = setValue
					entry.FunctionCreate = handle
					return handle
				end

				function Section.CreateSlider(cfg, cb)
					cfg = cfg or {}
					local title = cfg.Title or cfg.Name or "Slider"
					local minV = tonumber(cfg.Min) or 0
					local maxV = tonumber(cfg.Max) or 100
					local defV = tonumber(cfg.Default)
					if defV == nil then
						defV = minV
					end
					-- Precise = true -> buoc 0.1 (so le), nguoc lai buoc nguyen
					local increase = 1
					if cfg.Precise then
						increase = 0.1
					end
					local entry = {
						type = "slider",
						min = minV,
						max = maxV,
						step = increase,
						value = defV,
						Page_Name = pageName,
						Section_Name = sectionName,
					}
					Options[title] = entry
					local handle = {}
					local applying = false
					local function onRz(v)
						v = tonumber(v)
						if v == nil then
							return
						end
						entry.value = v
						if applying then
							return
						end
						if cb then
							cb(v)
						end
					end
					local rz = tab:AddSlider({
						Name = title,
						Desc = cfg.Desc or "",
						Min = minV,
						Max = maxV,
						Increase = increase,
						Default = defV,
						Callback = onRz,
					})
					local function setValue(a, b)
						local v = b
						if a ~= handle then
							v = a
						end
						v = tonumber(v)
						if v == nil then
							return
						end
						applying = true
						pcall(function()
							rz:Set(v)
						end)
						applying = false
						entry.value = v
						if cb then
							cb(v)
						end
					end
					handle.SetValue = setValue
					entry.FunctionCreate = handle
					return handle
				end

				function Section.CreateBind(cfg, cb)
					cfg = cfg or {}
					local title = cfg.Title or cfg.Name or "Bind"
					local key = cfg.Key or Enum.KeyCode.LeftControl
					local rebinding = false
					local btn
					btn = tab:AddButton({
						Name = title,
						Desc = "Key: " .. tostring(key.Name),
						Callback = function()
							rebinding = true
							pcall(function()
								btn:Set(title, "Nhan phim moi ...")
							end)
						end,
					})
					UserInputService.InputBegan:Connect(function(input, gameProcessed)
						if rebinding then
							if input.UserInputType == Enum.UserInputType.Keyboard then
								key = input.KeyCode
								rebinding = false
								pcall(function()
									btn:Set(title, "Key: " .. key.Name)
								end)
							end
							return
						end
						if input.KeyCode == key and not gameProcessed then
							if cb then
								cb()
							end
						end
					end)
				end

				return Section
			end

			return Page
		end

		MainCache = Main
		return Main
	end

	return api
end)()

Main = A.CreateMain({ Title = "Banana Cat Hub", Desc = "Blox Fruits" })

getgenv().tablefruitausea3 = {}

whitelistedfruit = {}

TableDevilFruit = {}

local okFruits, fruitsList = pcall(function()
	return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetFruits", false)
end)

if okFruits and type(fruitsList) == "table" then
	for _, g in next, fruitsList do
		if type(g) == "table" and tonumber(g.Price) and g.Price >= 1000000 then
			table.insert(whitelistedfruit, string.split(g.Name, "-")[1] .. " Fruit")
			getgenv().tablefruitausea3[g.Name] = g.Price
		end
		if type(g) == "table" and g.Name then
			TableDevilFruit[g.Name] = false
		end
	end
end

getgenv().tablefruitausea3["Dragon (East)-Dragon (East)"] = 15000000

getgenv().tablefruitausea3["Dragon (West)-Dragon (West)"] = 15000000

NameWorldMaterials = {
	Ectoplasm = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
	["Magma Ore"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
	Leather = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Scrap Metal"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Angel Wings"] = { [getgenv().CheckPlaceId3] = "TravelMain" },
	["Fish Tail"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Radioactive Material"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
	["Vampire Fang"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
	["Mystic Droplet"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
	["Mini Tusk"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	Gunpowder = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Demonic Wisp"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Dragon Scale"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Conjured Cocoa"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	Bones = { [getgenv().CheckPlaceId] = "TravelZou" },
}

NameMaterials = {
	Ectoplasm = { "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer", "Cursed Captain" },
	["Magma Ore"] = { "Lava Pirate", "Magma Ninja" },
	Leather = { "Jungle Pirate", "Musketeer Pirate" },
	["Scrap Metal"] = { "Jungle Pirate" },
	["Angel Wings"] = { "God's Guard", "Shanda", "Royal Squad", "Royal Soldier" },
	["Fish Tail"] = { "Fishman Raider", "Fishman Captain" },
	["Radioactive Material"] = { "Factory Staff" },
	["Vampire Fang"] = { "Vampire" },
	["Mystic Droplet"] = { "Sea Soldier", "Water Fighter" },
	["Mini Tusk"] = { "Mythological Pirate" },
	Gunpowder = { "Pistol Billionaire" },
	["Demonic Wisp"] = { "Demonic Soul" },
	["Dragon Scale"] = { "Dragon Crew Archer", "Dragon Crew Warrior" },
	["Conjured Cocoa"] = { "Cocoa Warrior", "Chocolate Bar Battler" },
	Bones = { "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Posessed Mummy" },
}

local g = {}

NPCManager = SafeRequire(game:GetService("ReplicatedStorage"):FindFirstChild("NPCManager"), { getNPCsByName = function() return {} end })

function DetectNpc(f)
	local K = t.Character and (t.Character:FindFirstChild("HumanoidRootPart"))
	if not K then
		return
	end
	local R, m, E, l = next, { workspace.NPCs, game:GetService("ReplicatedStorage").NPCs }, 1 / 0
	for Q, Q in R, m, nil do
		local R, m, S = next, Q:GetChildren()
		for Q, L in R, m, S do
			if
				L:GetAttribute("NPCLoaded")
				and (L:GetAttribute("NPCReady"))
				and L.Name == f
				and (L:FindFirstChild("HumanoidRootPart"))
			then
				Q = (K.Position - L.HumanoidRootPart.Position).Magnitude
				if Q < E then
					E, l = Q, L
				end
			end
		end
	end
	if not l then
		-- [FIX DRAGON] Fallback an toan: truoc day goi thang
		-- NPCManager.getNPCsByName(f)[1]._modelState._instance -> neu [1] = nil
		-- (NPC chua co trong manager) la loi ngay -> pcall nuot loi -> toTarget
		-- khong duoc goi -> TweenMonitor huy tween -> nhan vat bi giat/rroi.
		local ok, res = pcall(function()
			local o = NPCManager.getNPCsByName(f)[1]
			return o and o._modelState and (o._modelState._instance)
		end)
		if ok then
			return res
		end
		return nil
	end
	return l, E
end

getgenv().DragonHunterFromManager = function()
	local ok, res = pcall(function()
		local o = NPCManager.getNPCsByName("Dragon Hunter")[1]
		return o and o._modelState and (o._modelState._instance)
	end)
	if ok then
		return res
	end
	return nil
end

local function f() return nil end -- encoded block removed

local G, K = {}, {}

function CheckJobIdServer()
	local R, m, E, l = {}, next, (function() local ok, cache = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile("Sus_Merged/Jobid.json")) end); return ok and type(cache) == "table" and cache or {} end)()
	for Q, S in m, E, l do
		table.insert(R, Q)
	end
	return R
end

function HopServer(R)
	local function m()
		for E = 1, 100, 1 do
			for l, Q in pairs((game:GetService("ReplicatedStorage").__ServerBrowser:InvokeServer(E))) do
				if l ~= game.JobId and not table.find(CheckJobIdServer(), l) then
					game:GetService("ReplicatedStorage").__ServerBrowser:InvokeServer("teleport", l)
					pcall(function() if not isfolder("Sus_Merged") then makefolder("Sus_Merged") end; writefile("Sus_Merged/Jobid.json", game:GetService("HttpService"):JSONEncode(K)) end)
					if type(getgenv().limit_type) == "function" then getgenv().limit_type("clearAll") end
				end
			end
		end
	end
	local K = R or (Settings["Time Hop Server"] or 5)
	require(game:GetService("ReplicatedStorage").Notification)
		.new("<Color=Red>Banana Cat Hub : Wait " .. K .. "s [Hop Server]<Color=/>")
		:Display()
	while (SwordTaskWait or task.wait)(K) do
		require(game:GetService("ReplicatedStorage").Notification)
			.new("<Color=Red>Banana Cat Hub : Hop Server<Color=/>")
			:Display()
		m()
	end
end

function HopLessAll()
	pcall(function() if not isfolder("Sus_Merged") then makefolder("Sus_Merged") end end)
	require(game:GetService("ReplicatedStorage").Notification)
		.new("<Color=Red>Banana Cat Hub : Hop Server<Color=/>")
		:Display()
	local K, R, m, E = game.PlaceId, {}, "", os.date("!*t").hour
	if
		not pcall(function()
			R = game:GetService("HttpService"):JSONDecode(readfile("Sus_Merged/NotSameServers.json"))
		end)
	then
		table.insert(R, E)
		writefile("Sus_Merged/NotSameServers.json", game:GetService("HttpService"):JSONEncode(R))
	end
	function HopServerLess()
		local l, Q =
			(function() if m == "" then return (game.HttpService:JSONDecode(
					game:HttpGet("https://games.roblox.com/v1/games/" .. K .. "/servers/Public?sortOrder=Asc&limit=100")
				)) else return (game.HttpService:JSONDecode(
					game:HttpGet(
						"https://games.roblox.com/v1/games/"
							.. K
							.. "/servers/Public?sortOrder=Asc&limit=100&cursor="
							.. m
					)
				)) end end)(),
			""
		local K = l.nextPageCursor and l.nextPageCursor ~= "null" and l.nextPageCursor ~= nil
		if K then
			m = l.nextPageCursor
		end
		K = 0
		for m, S in pairs(l.data) do
			m = true
			Q = tostring(S.id)
			if tonumber(S.maxPlayers) > tonumber(S.playing) and tonumber(S.playing) <= 3 then
				for l, l in pairs(R) do
					if K ~= 0 then
						m = (function() if Q == tostring(l) then return false else return m end end)()
					elseif tonumber(E) ~= tonumber(l) then
						pcall(function()
							delfile("Sus_Merged/NotSameServers.json")
							R = {}
							table.insert(R, E)
						end)
					end
					K = K + (1)
				end
				if m == true then
					table.insert(R, Q)
					wait()
					pcall(function()
						writefile("Sus_Merged/NotSameServers.json", game:GetService("HttpService"):JSONEncode(R))
						wait()
						game:GetService("ReplicatedStorage").__ServerBrowser:InvokeServer("teleport", Q)
						if type(getgenv().limit_type) == "function" then getgenv().limit_type("clearAll") end
					end)
					wait(4)
				end
			end
		end
	end
	while wait() do
		HopServerLess()
	end
end

function MoonTextureId()
	if game.PlaceId == getgenv().CheckPlaceId3 then
		return game:GetService("Lighting").Sky.MoonTextureId
	elseif game.PlaceId == getgenv().CheckPlaceId2 then
		return game:GetService("Lighting").FantasySky.MoonTextureId
	elseif game.PlaceId == getgenv().CheckPlaceId then
		return game:GetService("Lighting").Sky.MoonTextureId
	end
end

function CheckMoon()
	local K, R, m, E =
		"http://www.roblox.com/asset/?id=9709149431",
		"http://www.roblox.com/asset/?id=9709149052",
		MoonTextureId(),
		"Bad Moon"
	return (function() if m == K or m == R then return (function() if m == K then return "Full Moon" else return (function() if m == R then return "Next Night" else return E end end)() end end)() else return E end end)()
end

function CheckAcientOneDracoStatus()
	if not game.Players.LocalPlayer.Character:FindFirstChild("RaceTransformed") then
		if game.PlaceId == getgenv().CheckPlaceId then
			local K = game.workspace.HydraIslandClient.RemoteFunction:InvokeServer("Interacted")
			if K == 1 or K == 2 or K == 3 or K == 4 then
				return "Ready For Trial"
			end
		end
		return "You have yet to achieve greatness"
	end
	local K, R, m = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("UpgradeRace", "Check", 2)
	if K == 1 then
		return "Required Train More"
	elseif K == 2 or K == 4 or K == 7 then
		return "Can Buy Gear With " .. m .. " Fragments"
	elseif K == 3 then
		return "Required Train More"
	elseif K == 5 then
		return "You Are Done Your Race."
	elseif K == 6 then
		return "Upgrades completed: " .. R - 2 .. "/3, Need Trains More"
	end
	if K ~= 8 then
		if K == 0 then
			return "Ready For Trial"
		else
			return "You have yet to achieve greatness"
		end
	end
	return "Remaining " .. 10 - R .. " training sessions."
end

do
	local function K()
		if not game.Players.LocalPlayer.Character:FindFirstChild("RaceTransformed") then
			return "You have yet to achieve greatness"
		end
		local R, m, E = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("UpgradeRace", "Check")
		if R == 1 then
			return "Required Train More"
		elseif R == 2 or R == 4 or R == 7 then
			return "Can Buy Gear With " .. E .. " Fragments"
		elseif R == 3 then
			return "Required Train More"
		elseif R == 5 then
			return "You Are Done Your Race."
		elseif R == 6 then
			return "Upgrades completed: " .. m - 2 .. "/3, Need Trains More"
		end
		if R ~= 8 then
			if R == 0 then
				return "Ready For Trial"
			else
				return "You have yet to achieve greatness"
			end
		end
		return "Remaining " .. 10 - m .. " training sessions."
	end
	local R
	local m = 0
	function CheckAcientOneStatus()
		if R and tick() - m < 1 then
			return R
		end
		R = K()
		m = tick()
		return R
	end
	function ResetRaceStatus()
		R = nil
	end
end

function CheckGoTrain()
	local K = CheckAcientOneStatus()
	if
		string.find(K, "Upgrades completed")
		or K == "Required Train More"
		or (string.find(K, "training sessions."))
		or (string.find(K, "Can Buy Gear"))
	then
		return true
	end
end

function CheckClockTime()
	local K = game.Lighting.ClockTime
	return (function() if K >= 18 or K < 5 then return "Night" else return "Day" end end)()
end

function StatusCheckLeviathan()
	if game.PlaceId == getgenv().CheckPlaceId then
		if
			game:GetService("ReplicatedStorage")
				:WaitForChild("Remotes")
				:WaitForChild("CommF_")
				:InvokeServer("InfoLeviathan", "1") ~= -1
		then
			if
				game:GetService("ReplicatedStorage")
					:WaitForChild("Remotes")
					:WaitForChild("CommF_")
					:InvokeServer("InfoLeviathan", "1") == 5
			then
				return "You can find leviathan now"
			else
				return "Buy Find leviathan"
			end
		else
			return "I DONT KNOW"
		end
	end
	return "..."
end

function IsMobAlive(K)
	if
		K
		and K.Parent
		and (K:FindFirstChild("HumanoidRootPart"))
		and (K:FindFirstChildWhichIsA("Humanoid"))
		and K.Humanoid.Health > 0
	then
		return true
	end
end

local K = { "Deandre", "Urban", "Diablo" }

function DetectEliteHunter()
	local R, m, E = next, game:GetService("ReplicatedStorage"):GetChildren()
	for l, l in R, m, E do
		if l:IsA("Model") and (table.find(K, l.Name)) and (IsMobAlive(l)) then
			return l
		end
	end
	E, m, R = next, game:GetService("Workspace").Enemies:GetChildren()
	for l, l in E, m, R do
		if l:IsA("Model") and (table.find(K, l.Name)) and (IsMobAlive(l)) then
			return l
		end
	end
end

local R, m = {}, {}

for E, E in pairs(game:GetService("Workspace").NPCs:GetChildren()) do
	if not string.find(E.Name, "Boat") and not string.find(E.Name, "Set Home") then
		table.insert(R, E.Name)
		table.insert(m, E)
	end
end

for E, E in pairs(game:GetService("ReplicatedStorage").NPCs:GetChildren()) do
	if not string.find(E.Name, "Boat") and not string.find(E.Name, "Set Home") then
		table.insert(R, E.Name)
		table.insert(m, E)
	end
end

function ToggleNoclip()
    if type(SecretQuestPhysicsPaused) == "function" and SecretQuestPhysicsPaused() then return false end
	if
		Settings["Auto Present Event"]
		or Settings["Auto Celestial Soldier"]
		or Settings["Auto Rip Commander"]
		or Settings["Auto Event Halloween"]
		or Settings["Auto Attack Dungeon"]
		or Settings["Auto Fishing"]
        or Settings["Auto Secret Quest"]
		or Settings["Teleport To Fruit"]
		or Settings["Auto Factory"]
		or Settings["Auto Pirate Raid"]
		or Settings["Auto Elite Hunter"]
		or Settings["Auto Touch Pad Haki"]
		or Settings["Auto Summon Rip Indra"]
		or Settings["Attack Rip Indra"]
		or Settings["Attack Soul Reaper"]
		or Settings["Attack Dough King"]
		or Settings["Attack Darkbeard"]
		or Settings["Auto Raid"]
		or Settings["Auto Sea Event"]
		or Settings["Auto Shipwright"]
		or Settings["Teleport Acient Clock"]
		or Settings["Auto Upgrade Race V2-V3"]
		or Settings["Auto Trial"]
		or Settings["Auto Get Ghoul"]
		or Settings["Auto Get Cyborg"]
		or Settings["Auto Pull Lever"]
		or g["Teleport Mirage"]
		or g["Teleport To Island"]
		or g["Teleport To Npc"]
		or g["Teleport Prehistoric Island"]
		or g["Sanguine Art"]
		or g["God Human"]
		or g["Dragon Talon"]
		or g["Electric Claw"]
		or g["Sharkman Karate"]
		or g["Death Step"]
		or g.SuperHuman
		or g.DragonClaw
		or g.Electro
		or g["Fishman Karate"]
		or g["Black Leg"]
		or Settings["Teleport To Kitsune Island"]
		or Settings["Auto Spawn Kitsune Island"]
		or Settings["Auto Collect Soul Ember"]
		or Settings["Auto Summon Soul Ember"]
		or Settings["Auto Attack Leviathan"]
		or Settings["Auto Soul Guitar"]
		or Settings["Auto CDK"]
		or Settings["Auto Tushita"]
		or Settings["Auto Yama"]
		or Settings["Auto Upgrade Sword Inventory"]
		or Settings["Teleport Player"]
		or Settings["Auto Chest"]
		or Settings["Farm Observation"]
		or Settings["Auto Upgrade Gun Inventory"]
		or Settings["Kill Boss"]
		or Settings["Kill Mob"]
		or Settings["Auto UP Observation V2"]
		or Settings["Auto New World"]
		or Settings["Auto Third World"]
		or Settings["Tween Safe if have Items"]
		or Settings["Teleport Frozen Dimension"]
		or Settings["Auto Yoru Mini"]
		or Settings["Auto Quest Dojo Trainer"]
		or Settings["Auto Quest Dragon Hunter"]
		or Settings["Auto Crafting Volcanic Magnet"]
		or Settings["Auto Find Prehistoric Island"]
		or Settings["Auto Find Mirage"]
		or Settings["Auto Event Prehistoric Island"]
		or Settings["Auto Collect Bone"]
		or Settings["Auto Collect Berry"]
		or Settings["Auto Upgrade Race V2-V3 Draco"]
		or Settings["Auto Trial Draco"]
		or Settings["Auto Get Rainbow Haki"]
		or Settings["Follow Player Select"]
		or Settings["Auto Tween To Prehistoric Island"]
		or Settings["Auto Kill Golem"]
		or Settings["Auto Fix Volcano"]
		or Settings["Multi Find Leviathan"]
		or Settings["Fully Event Prehistoric Island"]
		or Settings["Auto Multi Raid"]
		or Settings["Auto Fire Shoot Heart Leviathan"]
		or Settings["Auto Buy Chip and Attack Law"]
		or Settings["Fully Trial Draco"]
		or Settings["Auto Finish Train Quest"]
		or Settings["Auto Destroy IDK"]
		or Settings["Auto Finish Train Draco Quest"]
		or Settings["Auto TTK"]
		or Settings["Auto Attack All Mob and Boss"]
		or Settings["Auto Collect Egg"]
		or Settings["Collect Chest When Server Spawn God's Chalice or Fist of Darkness"]
	then
		return true
	end
end

local l = game:GetService("TweenService")

getgenv().TweenManager = {
	currentTween = nil,
	currentPart = nil,
	currentGoal = nil,
	TweenRunning = false,
	CancelTweenOnly = function()
		local Q, S = TweenManager.currentTween, getgenv().Tween
		if Q then
			pcall(function()
				Q:Cancel()
				Q:Destroy()
			end)
		end
		if S and S ~= Q then
			pcall(function()
				S:Cancel()
				S:Destroy()
			end)
		end
		TweenManager.currentTween = nil
		TweenManager.currentPart = nil
		TweenManager.currentGoal = nil
		TweenManager.TweenRunning = false
		getgenv().Tween = nil
	end,
	PlayTween = function(Q, S, L, d)
		if not Q or not S or not L or not L.CFrame then
			return
		end
		local I = (d or {}).TargetEpsilon or 12
		if
			TweenManager.currentTween
			and TweenManager.currentPart == Q
			and TweenManager.currentGoal
			and I >= (TweenManager.currentGoal.Position - L.CFrame.Position).Magnitude
		then
			return TweenManager.currentTween
		end
		TweenManager.CancelTweenOnly()
		local d = l:Create(Q, S, L)
		TweenManager.currentTween = d
		TweenManager.currentPart = Q
		TweenManager.currentGoal = L.CFrame
		TweenManager.TweenRunning = true
		getgenv().Tween = d
		d.Completed:Connect(function()
			if TweenManager.currentTween == d then
				TweenManager.currentTween = nil
				TweenManager.currentPart = nil
				TweenManager.currentGoal = nil
				TweenManager.TweenRunning = false
				getgenv().Tween = nil
				pcall(function()
					d:Destroy()
				end)
			end
		end)
		d:Play()
		return d
	end,
	CancelCurrent = function()
		local l = t.Character
		local Q = l and (l:FindFirstChild("HumanoidRootPart"))
		if TweenManager.currentTween or getgenv().Tween or Q and (Q:FindFirstChild("FloatForce")) then
			TweenManager.CancelTweenOnly()
			pcall(function()
				if not l then
					return
				end
				for S, S in ipairs(l:GetDescendants()) do
					if S:IsA("BasePart") then
						S.CanCollide = true
					end
				end
				local S = l:FindFirstChildOfClass("Humanoid")
				if S then
					S.PlatformStand = false
				end
				if Q and (Q:FindFirstChild("FloatForce")) then
					Q.FloatForce:Destroy()
				end
			end)
		end
	end,
}

TweenManager = getgenv().TweenManager

S, L, d = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("VirtualInputManager")

x, k, P, e, Y =
	game:GetService("RunService"), { LastTP = 0, LastCF = nil, ActiveConnection = nil, LastCall = 0 }, 18, 120, 40

function toTarget(P, e)
	if typeof(P) == "Vector3" then
		P = CFrame.new(P)
	end
	if typeof(P) ~= "CFrame" then
		return
	end
	return _tp(P)
end

function equiptool(g)
	if g and (t:FindFirstChild("Backpack")) and (t.Backpack:FindFirstChild(g)) and not t.Character.Humanoid.Sit then
		t.Character.Humanoid:EquipTool(t.Backpack:FindFirstChild(g))
	end
end

function NameWeapon(g, G)
	local function m(E)
		local l, Q, d = next, E:GetChildren()
		for E, E in l, Q, d do
			if E:IsA("Tool") and E.ToolTip == g then
				return G and E or E.Name
			end
		end
	end
	return m(t.Backpack) or (m(t.Character))
end

local _rsMods = game:GetService("ReplicatedStorage"):WaitForChild("Modules", 10)
local _rsNet = _rsMods and _rsMods:WaitForChild("Net", 10)
local g, G, m, E =
	SafeRequire(game:GetService("ReplicatedStorage"):FindFirstChild("Mouse"), { Hit = CFrame.new(), Target = nil }),
	SafeRequire(_rsMods and _rsMods:FindFirstChild("CombatUtil"), {
		GetRigOfHitPart = function(_, p) return p and p.Parent end,
		IsVulnerable = function() return true end,
		GetMovesetAnimCache = function() return nil end,
		CanAttack = function() return false end,
		IsGunReloading = function() return false end,
		GetTargetPosition = function(_, _, pos) return pos end,
	}),
	SafeRequire(_rsNet, {
		RemoteEvent = function(_, n)
			return _rsNet and _rsNet:FindFirstChild("RE/" .. tostring(n))
		end,
	}),
	_rsNet and _rsNet:WaitForChild("RE/RegisterAttack", 10)

local l = m:RemoteEvent("RegisterHit", true)

local function m(Q, d, I)
	local _ = {}
	for o, o in pairs(Q:GetChildren()) do
		if o:IsA("BasePart") and (o.Position - d).Magnitude <= I then
			table.insert(_, o)
		end
	end
	return _
end

local function Q(d)
	local I = {}
	for _, _ in pairs(game:GetService("Workspace"):WaitForChild("Enemies"):GetChildren()) do
		table.insert(I, _)
	end
	if d then
		for d, d in pairs(game:GetService("Workspace"):WaitForChild("Characters"):GetChildren()) do
			table.insert(I, d)
		end
	end
	return I
end

getgenv().getBladeHits = function(d, I, _, o)
	local V = {}
	for N, y in pairs(Q(o)) do
		if y:IsDescendantOf(Workspace) and y ~= d and (y:FindFirstChild("HumanoidRootPart")) then
			local Q, d = y.HumanoidRootPart, S:GetPlayerFromCharacter(y) and _ / 1.5 or _
			N = { Q.Position }
			if Q.Size.Y > 5 then
				table.insert(N, (Q.CFrame * CFrame.new(0, -Q.Size.Y * 1.5 + 3, 0)).Position)
				table.insert(N, Q.Position + Vector3.new(0, Q.Size.Y * 0.5, 0))
			end
			local radius = d + math.max(Q.Size.X, Q.Size.Y, Q.Size.Z) / 2
			for _, _ in pairs(N) do
				if (_ - I[1].Position).Magnitude < 10 + radius then
					for _, _ in pairs(m(y, I[1].Position, radius)) do
						table.insert(V, _)
					end
					break
				end
			end
		end
	end
	return V
end

local m = {
	RightUpperArm = true,
	RightLowerArm = true,
	RightHand = true,
	RightUpperLeg = true,
	RightLowerLeg = true,
	RightFoot = true,
	LeftUpperArm = true,
	LeftLowerArm = true,
	LeftHand = true,
	LeftUpperLeg = true,
	LeftLowerLeg = true,
	LeftFoot = true,
	UpperTorso = true,
	LowerTorso = true,
	Torso = true,
	Head = true,
}

function AttackAOE(Q, d)
	local I, _, fallback, o, V, N = {}, {}, {}, getgenv().getBladeHits, t.Character, { t.Character.HumanoidRootPart }
	local function isValidTarget(rig)
		local summoner, mySummoner = rig:FindFirstChild("Summoner"), t.Character:FindFirstChild("Summoner")
		return rig ~= t.Character
			and (not mySummoner or rig ~= mySummoner.Value.Character)
			and (
				not S:GetPlayerFromCharacter(t.Character)
				or not summoner
				or summoner.Value ~= S:GetPlayerFromCharacter(t.Character)
			)
	end
	for y, P in o(V, N, Q or 80, d) do
		y = G:GetRigOfHitPart(P)
		if y and not _[y] and (G:IsVulnerable(y)) and isValidTarget(y) then
			if m[P.Name] then
				table.insert(I, { y, P })
				_[y] = true
			elseif not fallback[y] then
				fallback[y] = y:FindFirstChild("Head") or y:FindFirstChild("HumanoidRootPart") or P
			end
		end
	end
	-- [FIX TERRORSHARK] Fallback cho quai bien/rig khong dung ten part R15 chuan
	for rig, part in pairs(fallback) do
		if not _[rig] and part then
			table.insert(I, { rig, part })
			_[rig] = true
		end
	end
	return #I > 0 and I or nil
end

v_u_27 = 0

v_u_28 = false

v_u_33 = false

v_u_31 = nil

v_u_32 = 0

v_u_21 = 0

v_u_16 = 1

CameraShakerMain = SafeRequire(game:GetService("ReplicatedStorage"):FindFirstChild("Util") and game.ReplicatedStorage.Util:FindFirstChild("CameraShaker") and game.ReplicatedStorage.Util.CameraShaker:FindFirstChild("Main"), {})

CameraShaker = SafeRequire(game:GetService("ReplicatedStorage"):FindFirstChild("Util") and game.ReplicatedStorage.Util:FindFirstChild("CameraShaker"), {})

function attackMelee(m)
	local Q = game.Players.LocalPlayer.Character:FindFirstChildOfClass("Tool")
	if not Q then
		return
	end
	local d = AttackAOE(m, false)
	if not d then
		return
	end
	m = game.Players.LocalPlayer.Character.Humanoid
	local I = m and m.RootPart
	I = I and I.Parent
	local _ = G:GetMovesetAnimCache(m)
	if _ then
		m = G:GetWeaponName(Q)
		local Q = G:GetWeaponData(m)
		local o, V = Q.WeaponType, Q.Moveset
		if G:CanAttack(I, o) then
			v_u_33 = true
			v_u_32 = 5
			v_u_21 = os.clock()
			v_u_27 = v_u_27 + (1)
			if v_u_27 > #V.Basic then
				v_u_27 = 1
			end
			Q = _[G:GetPureWeaponName(m) .. "-basic" .. v_u_27]
			E:FireServer(Q.Length / (Q:GetAttribute("SpeedMult") or 1))
			l:FireServer(table.remove(d, 1)[2], d)
			Q:Play(0.100000001, 1, 1 * (Q:GetAttribute("SpeedMult") or 1))
			v_u_28 = true
			task.delay(Q.Length / (Q:GetAttribute("SpeedMult") or 1) * v_u_16, function()
				v_u_28 = false
			end)
			v_u_31 = Q
			table.clear(d)
		end
	end
end

local NetMod = game:GetService("ReplicatedStorage").Modules.Net

BananaFastHit = {}

BananaFastHit.Rate = 0.036

local BananaValidatorRemote, BananaValidatorId

do
	local folders = {
		game:GetService("ReplicatedStorage"):FindFirstChild("Util"),
		game:GetService("ReplicatedStorage"):FindFirstChild("Common"),
		game:GetService("ReplicatedStorage"):FindFirstChild("Remotes"),
		game:GetService("ReplicatedStorage"):FindFirstChild("Assets"),
		game:GetService("ReplicatedStorage"):FindFirstChild("FX"),
	}
	local function scanContainer(v)
		if not v then
			return
		end
		for _, x in next, v:GetChildren() do
			if x:IsA("RemoteEvent") and x:GetAttribute("Id") then
				BananaValidatorRemote = x
				BananaValidatorId = x:GetAttribute("Id")
			end
		end
		v.ChildAdded:Connect(function(x)
			if x:IsA("RemoteEvent") and x:GetAttribute("Id") then
				BananaValidatorRemote = x
				BananaValidatorId = x:GetAttribute("Id")
			end
		end)
	end
	for _, v in next, folders do
		pcall(scanContainer, v)
	end
end

function BananaFastHit:GetMob(c, f)
	local p, t2 = c:GetPivot().Position, {}
	for _, mo in next, f:GetChildren() do
		local h = mo:FindFirstChild("Humanoid")
		local r = mo:FindFirstChild("HumanoidRootPart")
		if h and r and h.Health > 0 and (r.Position - p).Magnitude <= 60 then
			t2[#t2 + 1] = mo
		end
	end
	return t2
end

function BananaFastHit:Collect(c)
	local t3, a, b = {}, self:GetMob(c, workspace.Enemies), self:GetMob(c, workspace.Characters)
	for i = 1, #a do
		t3[#t3 + 1] = a[i]
	end
	for i = 1, #b do
		t3[#t3 + 1] = b[i]
	end
	return t3
end

function BananaFastHit:Fast()
	local c = t.Character
	if not c then
		return
	end
	local tool = c:FindFirstChildOfClass("Tool")
	if not tool then
		return
	end
	local list = self:Collect(c)
	if #list < 1 then
		return
	end
	local parts = {}
	for i = 1, #list do
		local h = list[i]:FindFirstChild("Head") or list[i].PrimaryPart
		if h then
			parts[#parts + 1] = { list[i], h }
		end
	end
	if #parts < 1 then
		return
	end
	E:FireServer(BananaFastHit.Rate)
	l:FireServer(parts[1][2], parts, {})
	BananaFastHit.SendValidator(parts)
end

local _cachedValidatorSeed, _cachedSeedAt = 0, 0
function BananaFastHit.SendValidator(gather)
	if not BananaValidatorRemote or not gather or #gather < 1 then
		return
	end
	local model = gather[1][1]
	local head = (model and (model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart))
		or gather[1][2]
	if not head then
		return
	end
	if os.clock() - _cachedSeedAt >= 2 then
		_cachedSeedAt = os.clock()
		local ok, seed = pcall(function()
			return NetMod.seed:InvokeServer()
		end)
		if ok and type(seed) == "number" then
			_cachedValidatorSeed = seed
		end
	end
	local n = math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1
	pcall(function()
		BananaValidatorRemote:FireServer(
			("RE/RegisterHit"):gsub(".", function(s)
				return string.char(bit32.bxor(s:byte(), n))
			end),
			bit32.bxor(BananaValidatorId + 909090, _cachedValidatorSeed * 2),
			head,
			gather
		)
	end)
end

AttackFunction = function(G)
	if t.Character.Stun.Value ~= 0 then
		return
	end
	if not Settings["Attack No Animation "] then
		attackMelee(G)
	else
		local m = AttackAOE(G, false)
		if not m then
			return
		end
		local allTargets = table.clone(m)
		E:FireServer(0)
		l:FireServer(table.remove(m, 1)[2], m, {})
		-- [FIX ATTACK] gui allTargets de ca khi solo 1 con (vd Terrorshark) van gui Validator
		BananaFastHit.SendValidator(allTargets)
		table.clear(m)
	end
end

getgenv().AttackFunctionnhungSuperTrial = function()
	if t.Character.Stun.Value ~= 0 then
		return
	end
	local G = AttackAOE(80, true)
	if not G then
		return
	end
	E:FireServer(0)
	l:FireServer(table.remove(G, 1)[2], G)
	table.clear(G)
end

getgenv().AttackFunctionnhungSuper = getgenv().AttackFunctionnhungSuperTrial

do
	local _bloxMouse = SafeRequire(game:GetService("ReplicatedStorage"):FindFirstChild("Mouse"), g)
	G = _bloxMouse
	SusImportedEnv.G = _bloxMouse
	getgenv().G = _bloxMouse
end

v_u_50 = nil

v_u_51 = 1

v_u_52 = time

v_u_53 = v_u_52()

local function m(E, l, Q)
	local d = t.Character
	local I = d and (d.PrimaryPart or (d:FindFirstChild("HumanoidRootPart")))
	if not I or not E then
		return false
	end
	local _ = Q and E.Position or E.PrimaryPart and E.PrimaryPart.Position
	if not _ then
		return false
	end
	local o, V, N =
		(_ - I.Position).Unit, ((g.Hit.Position - I.Position) * Vector3.new(1, 0, 1)).Unit, NameWeapon("Blox Fruit")
	I = N and (d:FindFirstChild(N))
	if not I then
		return false
	end
	d, E, Q = I:FindFirstChild("LeftClickRemote"), I:FindFirstChild("RemoteFunction"), I:FindFirstChild("RemoteEvent")
	if not d and E then
		if Q then
			Q:FireServer(_)
		end
		E:InvokeServer("TAP")
		return true
	end
	if d and N == "Mammoth-Mammoth" then
		d:FireServer(_)
		return true
	end
	if d then
		v_u_51 = v_u_51 + (1)
		if v_u_51 > 5 then
			v_u_51 = 1
		end
		d:FireServer(o, v_u_51)
		if l then
			d:FireServer(V, v_u_51)
		end
		return true
	end
	return false
end

getgenv().UseFruitM1 = function(g, E)
	return m(g, E, false)
end

getgenv().UseFruitM1Boat = function(g, E)
	return m(g, E, true)
end

getgenv().PathClickM1 = {}

local function g(m)
	m.ChildAdded:Connect(function(m)
		if m:IsA("Tool") then
			task.wait(0.5)
			local E = m:FindFirstChild("RemoteFunction")
			if E then
				getgenv().PathClickM1[m.Name] = E
			end
		end
	end)
end

if t.Character then
	g(t.Character)
end

t.CharacterAdded:Connect(g)

local function m(E, maxDist)
	return t.Character
		and (t.Character:FindFirstChild("HumanoidRootPart"))
		and E
		and (E:FindFirstChild("HumanoidRootPart"))
		and E.Humanoid.Health > 0
		and (t.Character.HumanoidRootPart.Position - E.HumanoidRootPart.Position).Magnitude < (maxDist or 70)
end

getgenv().ClickM1 = function(E, l)
	if ImportedAttackBlocked(E) then return end
	if not m(E, l and 95 or 70) then
		return
	end
	if Settings["Select Weapon"] == "Blox Fruit" then
		if getgenv().UseFruitM1(E) then
			return
		end
	end
	AttackFunction(l and 85 or 30)
end

getgenv().ClickM1Dungeon = function(E, l)
	if not m(E) then
		return
	end
	if Settings["Select Weapon Dungeon"] == "Blox Fruit" then
		if getgenv().UseFruitM1(E) then
			return
		end
	end
	AttackFunction(l and 80 or 30)
end

getgenv().ClickM1Volcano = function(E, l)
	if not m(E) then
		return
	end
	if Settings["Select Weapon Kill Golem"] and Settings["Select Weapon Kill Golem"] == "Blox Fruit" then
		if getgenv().UseFruitM1(E) then
			return
		end
	end
	AttackFunction(l and 80 or 30)
end

local m = L:WaitForChild("Modules")

getgenv().SpamGunDragonStorm = function(E)
	local cu = SafeRequire(m:FindFirstChild("CombatUtil"), nil)
	local cc = SafeRequire(L:FindFirstChild("Controllers") and L.Controllers:FindFirstChild("CombatController"), nil)
	local Q = t.Character
	local d = Q and (Q:FindFirstChild("Dragonstorm"))
	if not d or not cu or (cu:IsGunReloading(d)) then
		return
	end
	if not cc or type(debug.getupvalue) ~= "function" or type(debug.setupvalue) ~= "function" then
		return
	end
	local l = debug.getupvalue(cc.Attack, 9)
	if type(l) ~= "function" then
		return
	end
	local I, _, o, V, N, y, P =
		debug.getupvalue(l, 15),
		debug.getupvalue(l, 13),
		debug.getupvalue(l, 16),
		debug.getupvalue(l, 17),
		debug.getupvalue(l, 14),
		debug.getupvalue(l, 12),
		debug.getupvalue(l, 18)
	if type(I) ~= "number" or type(_) ~= "number" or type(o) ~= "number" or type(V) ~= "number" or type(N) ~= "number" or type(y) ~= "number" or type(P) ~= "number" then
		return
	end
	Q = y * _
	d = ((N * _ + y * I) % o * o + Q) % V
	N = math.floor(d / o)
	y = d - N * o
	P = P + (1)
	debug.setupvalue(l, 15, I)
	debug.setupvalue(l, 13, _)
	debug.setupvalue(l, 16, o)
	debug.setupvalue(l, 17, V)
	debug.setupvalue(l, 14, N)
	debug.setupvalue(l, 12, y)
	debug.setupvalue(l, 18, P)
	L.Remotes.Validator2:FireServer(math.floor(d / V * 16777215), P)
	m.Net:FindFirstChild("RE/ShootGunEvent"):FireServer(E.Position, { E })
end

function ShootM1(E)
	spawn(function()
		local cu = SafeRequire(game:GetService("ReplicatedStorage").Modules:FindFirstChild("CombatUtil"), nil)
		local gunName = NameWeapon("Gun")
		local gunTool = gunName and t.Character and t.Character:FindFirstChild(gunName)
		if not cu or not gunTool then return end
		if not cu:IsGunReloading(gunTool) then
			if gunName ~= "Skull Guitar" then
				local cc = SafeRequire(game:GetService("ReplicatedStorage").Controllers:FindFirstChild("CombatController"), nil)
				if not cc or type(debug.getupvalue) ~= "function" or type(debug.setupvalue) ~= "function" then
					return
				end
				local l = debug.getupvalue(cc.Attack, 9)
				if type(l) ~= "function" then return end
				local Q, d, I, _, o, V, N =
					debug.getupvalue(l, 15),
					debug.getupvalue(l, 13),
					debug.getupvalue(l, 16),
					debug.getupvalue(l, 17),
					debug.getupvalue(l, 14),
					debug.getupvalue(l, 12),
					debug.getupvalue(l, 18)
				if type(Q) ~= "number" or type(d) ~= "number" or type(I) ~= "number" or type(_) ~= "number" or type(o) ~= "number" or type(V) ~= "number" or type(N) ~= "number" then
					return
				end
				local y = V * d
				local P = ((o * d + V * Q) % I * I + y) % _
				o = math.floor(P / I)
				V = P - o * I
				N = N + (1)
				debug.setupvalue(l, 15, Q)
				debug.setupvalue(l, 13, d)
				debug.setupvalue(l, 16, I)
				debug.setupvalue(l, 17, _)
				debug.setupvalue(l, 14, o)
				debug.setupvalue(l, 12, V)
				debug.setupvalue(l, 18, N)
				game.ReplicatedStorage.Remotes.Validator2:FireServer(math.floor(P / _ * 16777215), N)
				if gunName == "Cannon" then
					game:GetService("ReplicatedStorage").Modules.Net
						:FindFirstChild("RE/ShootGunEvent")
						:FireServer(unpack({ [1] = E }))
				else
					local args = { [1] = E.HumanoidRootPart.Position, [2] = { [1] = E.HumanoidRootPart } }
					game:GetService("ReplicatedStorage").Modules.Net
						:FindFirstChild("RE/ShootGunEvent")
						:FireServer(unpack(args))
				end
				task.wait(gunTool.Cooldown.Value)
			else
				local l = { [1] = "TAP", [2] = E.HumanoidRootPart.Position }
				gunTool.RemoteEvent:FireServer(unpack(l))
				task.wait(gunTool.Cooldown.Value)
			end
		end
	end)
end

getgenv().SpamGunSkullGuitar = function(E)
	local l, Q = require(m.CombatUtil), t.Character
	local m = Q and (Q:FindFirstChild("Skull Guitar"))
	if not m or (l:IsGunReloading(m)) then
		return
	end
	m.RemoteEvent:FireServer("TAP", E.Position)
end

local function m(E, l)
	local Q, d, I, _, o, V, N =
		require(game:GetService("ReplicatedStorage").Modules.CombatUtil),
		getgenv().getBladeHits,
		E.Character,
		{ E.Character.HumanoidRootPart },
		1 / 0
	for y, P in d(I, _, l, true) do
		y = Q:GetRigOfHitPart(P)
		if y and (Q:IsVulnerable(y)) then
			local l = (E.Character.HumanoidRootPart.Position - P.Position).Magnitude
			if l < o then
				o, V, N = l, y, P
			end
		end
	end
	if V and N then
		return { V, N }
	end
	return nil
end

function DetectItemPlr(E)
	-- [FIX RAID] Chong loi khi nhan vat chet/dang hoi sinh (t.Character == nil).
	local c = t.Character
	if c and c:FindFirstChild(E) then
		return true
	end
	local bp = t:FindFirstChild("Backpack")
	if bp and bp:FindFirstChild(E) then
		return true
	end
	return false
end

function sizepart(E)
	AttackingMob = E
	if not E or not E.Parent or not E:FindFirstChild("HumanoidRootPart") then
		return
	end
	if t:DistanceFromCharacter(E.HumanoidRootPart.Position) <= 50 then
		local l, Q, d = next, E:GetDescendants()
		for E, E in l, Q, d do
			if (E:IsA("Part") or (E:IsA("MeshPart"))) and E.CanCollide then
				E.CanCollide = false
			end
		end
	end
end

-- (BringMobRaid state moved to TAB 12: Fruits And Raid)

function DeleteIgnoredMob()
	for Q, Q in pairs(game:GetService("Workspace").Enemies:GetChildren()) do
		if Q:IsA("Model") and (Q:FindFirstChild("Ignored")) then
			Q.Ignored:Destroy()
		end
	end
end

function DetectMob(Q)
	-- [FIX FARM 2] doi chieu ten mob mem de: dung khop chinh xac -> duyet tiep
	-- ngoai (prefix) -> khop thuoc tinh DisplayName (game moi co the doi format
	-- ten mob "Mob [Lv. X]" thanh "Mob" + attribute). Truoc day chi so sanh
	-- bang == nen sai mot ky tu la khong tim thay mob -> dung yen khong danh.
	local function mobMatch(o)
		if typeof(Q) == "table" then
			return table.find(Q, o.Name) ~= nil
		end
		if typeof(Q) ~= "string" or Q == "" then
			return o.Name == Q
		end
		if o.Name == Q then
			return true
		end
		if o.Name:sub(1, #Q) == Q then
			return true
		end
		local dn = o.GetAttribute and o:GetAttribute("DisplayName")
		if typeof(dn) == "string" and (dn == Q or dn:sub(1, #Q) == Q) then
			return true
		end
		return false
	end
	local d, I = 1 / 0
	for _, o in pairs(game.Workspace.Enemies:GetChildren()) do
		if mobMatch(o) and (IsMobAlive(o)) then
			_ = (
				o.HumanoidRootPart.Position - game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position
			).magnitude
			if _ < d then
				d, I = _, o
			end
		end
	end
	return I
end

function CheckNameBoss(Q)
	local d, I, _ = next, game.ReplicatedStorage:GetChildren()
	for o, o in d, I, _ do
		if (typeof(Q) == "table" and (table.find(Q, o.Name)) or o.Name == Q) and (IsMobAlive(o)) then
			return o
		end
	end
	d, _, I = next, game.Workspace.Enemies:GetChildren()
	for o, o in d, _, I do
		if (typeof(Q) == "table" and (table.find(Q, o.Name)) or o.Name == Q) and (IsMobAlive(o)) then
			return o
		end
	end
end

getgenv().TableMobSpawn = {}

spawn(function()
	for Q, Q in pairs(game:GetService("Workspace")._WorldOrigin.EnemySpawns:GetChildren()) do
		if
			(function() if Q:GetAttribute("DisplayName") and (string.find(Q:GetAttribute("DisplayName"), "Lv.")) then return (Q:GetAttribute("DisplayName"):gsub(" %pLv. %d+%p", "")) else return nil end end)()
		then
			table.insert(TableMobSpawn, Q)
		end
	end
end)

function getcenter(Q)
	if string.find(Q, "Lv.") then
		name1 = Q:gsub(" %pLv. %d+%p", "")
	end
	local d
	local I = 0
	for _, o in pairs(TableMobSpawn) do
		_ = (function() if string.find(o.Name, "Lv.") then return (o.Name:gsub(" %pLv. %d+%p", "")) else return nil end end)()
		if o:IsA("Part") and (_ and _ == Q or Q == o.Name or name1 and o.Name == name1) then
			if d == nil then
				d, I = o.Position, I + 1
			else
				d, I = d + o.Position, I + 1
			end
		end
	end
	if not d or I == 0 then return nil end
	d = d / I
	return CFrame.new(d)
end

function DetectPartMobBring(Q, d, I, _)
	local o, V = {}, (function() if string.find(Q, "Lv.") then return (Q:gsub(" %pLv. %d+%p", "")) else return nil end end)()
	for N, y in pairs(TableMobSpawn) do
		N = (function() if string.find(y.Name, "Lv.") then return (y.Name:gsub(" %pLv. %d+%p", "")) else return nil end end)()
		if y:IsA("Part") and (N and N == Q or Q == y.Name or V and y.Name == V) then
			table.insert(o, y)
		end
	end
	if I then
		Q, V = 1 / 0
		for I, N in next, o, nil do
			I = (d.HumanoidRootPart.Position - N.Position).Magnitude
			if Q > I then
				Q, V = I, N
			end
		end
		return V
	else
		local Q = {}
		for d, d in next, o, nil do
			if (_.Position - d.Position).Magnitude <= 200 then
				table.insert(Q, d)
			end
		end
		if #Q < #o then
			return true
		end
	end
end


do
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local LocalPlayer = Players.LocalPlayer
	local Enemies = workspace:WaitForChild("Enemies")

	-- 1. CẤU HÌNH (Tự chạy theo Settings["Bring Mob"] & Settings["Bring Mob Count"])
	local Config = {
		Enabled = true,
		Radius = 300,       -- Bán kính gom quái (studs)
		Count = 8,          -- Số quái gom tối đa (tự đồng bộ từ Settings["Bring Mob Count"])
		AnyMob = false,     -- false = chỉ gom đúng tên quái đang đánh
		SimRadius = 5000,   -- SimulationRadius để chiếm quyền mạng
		IdleRelease = 0.6,  -- Tự thả quái nếu quá 0.6s không còn gọi BringMob()
		SkipPlayers = true, -- Tắt (false) nếu không muốn dừng gom khi có người đứng gần
	}

	-- 2. HÀM HỖ TRỢ CHUNG
	local function isMobAlive(model)
		if typeof(model) ~= "Instance" or not model.Parent then
			return false
		end
		local hum = model:FindFirstChildOfClass("Humanoid")
		local root = model:FindFirstChild("HumanoidRootPart")
		local alive = hum ~= nil
			and root ~= nil
			and hum.Health > 0
			and hum:GetState() ~= Enum.HumanoidStateType.Dead
		return alive, hum, root
	end

	local function getMyRoot()
		local char = LocalPlayer.Character
		return char and char:FindFirstChild("HumanoidRootPart")
	end

	-- 3. LÕI GOM QUÁI (Tích hợp sẵn Skip Players)
	local Core = {
		Mobs = {},
		Held = setmetatable({}, { __mode = "k" }),
		Ghosts = setmetatable({}, { __mode = "k" }),
		Bosses = setmetatable({}, { __mode = "k" }),
		Chased = setmetatable({}, { __mode = "k" }),

		ScannedAt = 0,
		CollectAt = 0,
		RadiusAt = 0,

		Center = nil,
		Focus = nil,
		ActiveAnchor = nil,
		ActiveMobName = nil,
		LastCallAt = 0,
	}

	-- 4. CHỐNG KS / ANTI-STEAL (Tự chạy khi Bring Mob bật)
	local AntiSteal = {
		Hover = {},
		Flagged = {},
		Last = setmetatable({}, { __mode = "k" }),
		CheckedAt = 0,
		Escape = nil,
	}

	function Core.Owns(part)
		if type(isnetworkowner) == "function" then
			local ok, owned = pcall(isnetworkowner, part)
			if ok then
				return owned == true
			end
		end
		return part.ReceiveAge == 0
	end

	function Core.SetSimRadius(radius)
		if type(sethiddenproperty) == "function" then
			pcall(sethiddenproperty, LocalPlayer, "MaxSimulationRadius", radius)
			pcall(sethiddenproperty, LocalPlayer, "SimulationRadius", radius)
		end
		if type(setsimulationradius) == "function" then
			pcall(setsimulationradius, radius, radius)
		end
	end

	-- Skip Players: kiểm tra người chơi khác đứng gần điểm gom (< 60 studs)
	function Core.IsPlayerNear(pos)
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer then
				local char = player.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if hrp and (hrp.Position - pos).Magnitude < 60 then
					return true
				end
			end
		end
		return false
	end

	function Core.Eligible(mob, targetName, anchorCF)
		local alive, hum, root = isMobAlive(mob)
		if not alive then
			return false
		end
		if (Core.Ghosts[mob] or 0) > os.clock() then
			return false
		end
		if mob.Name ~= targetName and not Config.AnyMob then
			return false
		end

		local isBoss = Core.Bosses[mob]
		if isBoss == nil then
			isBoss = hum.DisplayName:find("Boss") ~= nil
			Core.Bosses[mob] = isBoss
		end
		if isBoss then
			return false
		end

		return (root.Position - anchorCF.Position).Magnitude <= Config.Radius
	end

	function Core.Scan(anchorCF, targetName)
		Core.ScannedAt = os.clock()

		if os.clock() - Core.RadiusAt > 1 then
			Core.RadiusAt = os.clock()
			Core.SetSimRadius(Config.SimRadius)
		end

		-- Tự bỏ qua gom nếu có người chơi đứng gần (trừ khi AntiSteal đang dời bãi qua Core.Center)
		if Config.SkipPlayers and not Core.Center and Core.IsPlayerNear(anchorCF.Position) then
			for _, entry in pairs(Core.Held) do
				if entry.Humanoid and entry.Humanoid.Parent then
					entry.Humanoid.WalkSpeed = entry.Speed
				end
			end
			table.clear(Core.Held)
			table.clear(Core.Mobs)
			return
		end

		local myRoot = getMyRoot()
		local refPos = myRoot and myRoot.Position or anchorCF.Position
		local keep, inList = {}, {}

		-- 1) Giữ lại quái đang giữ có quyền mạng (không bị thay ra mỗi lần scan)
		for _, mob in ipairs(Core.Mobs) do
			if #keep >= Config.Count then
				break
			end
			local entry = Core.Held[mob]
			if entry and entry.Owned and Core.Eligible(mob, targetName, anchorCF) then
				table.insert(keep, mob)
				inList[mob] = true
			end
		end

		-- 2) Lấp chỗ trống: ưu tiên quái đã có quyền mạng, rồi gần mình nhất
		if #keep < Config.Count then
			local candidates, score = {}, {}
			for _, mob in ipairs(Enemies:GetChildren()) do
				if not inList[mob] and Core.Eligible(mob, targetName, anchorCF) then
					local root = mob.HumanoidRootPart
					local d = (root.Position - refPos).Magnitude
					if not Core.Owns(root) then
						d += 10000
					end
					score[mob] = d
					table.insert(candidates, mob)
				end
			end
			table.sort(candidates, function(a, b)
				return score[a] < score[b]
			end)
			for _, mob in ipairs(candidates) do
				if #keep >= Config.Count then
					break
				end
				table.insert(keep, mob)
				inList[mob] = true
			end
		end

		-- 3) Thả quái bị loại khỏi danh sách
		for mob, entry in pairs(Core.Held) do
			if not inList[mob] then
				if entry.Humanoid and entry.Humanoid.Parent then
					entry.Humanoid.WalkSpeed = entry.Speed
				end
				Core.Held[mob] = nil
			end
		end

		Core.Mobs = keep
	end

	function Core.Hold(mob, targetCF)
		local entry = Core.Held[mob]
		if not entry then
			local hum = mob:FindFirstChildOfClass("Humanoid")
			local root = mob:FindFirstChild("HumanoidRootPart")
			if not hum or not root then
				return
			end
			entry = {
				Humanoid = hum,
				Root = root,
				Speed = hum.WalkSpeed,
				ChangedAt = os.clock(),
				NoCollideAt = 0,
				Owned = false,
				Lost = 0,
				LostAt = 0,
				Frozen = false,
			}
			Core.Held[mob] = entry
		end

		local hum, root = entry.Humanoid, entry.Root
		if hum.Health <= 0 or not root.Parent then
			Core.Held[mob] = nil
			return
		end

		local now = os.clock()
		local ownsNow = Core.Owns(root)

		if entry.Owned and not ownsNow and Core.Center then
			if now - entry.LostAt < 5 then
				entry.Lost += 1
			else
				entry.Lost = 1
			end
			entry.LostAt = now
		end
		entry.Owned = ownsNow

		if entry.Lost >= 3 then
			Core.Ghosts[mob] = now + 15
			Core.Held[mob] = nil
			hum.WalkSpeed = entry.Speed
			return
		end

		if ownsNow then
			-- Tắt va chạm toàn bộ model (1s/lần) để quái không đẩy nhau ra
			if not entry.NoCollideAt or now - entry.NoCollideAt > 1 then
				entry.NoCollideAt = now
				for _, p in ipairs(mob:GetDescendants()) do
					if p:IsA("BasePart") then
						p.CanCollide = false
					end
				end
			end

			-- Chỉ loại quái khi KHÔNG kéo được về (bị server giật lại), không xét máu nữa
			local dist = (root.Position - targetCF.Position).Magnitude
			if dist <= 12 or (now - Core.CollectAt < 1.5) or Core.Center ~= nil then
				entry.ChangedAt = now
			elseif now - entry.ChangedAt > 4 then
				Core.Ghosts[mob] = now + 10
				Core.Held[mob] = nil
				hum.WalkSpeed = entry.Speed
				return
			end

			if not entry.Frozen then
				entry.Frozen = true
				hum.WalkSpeed = 0
			end

			if dist >= 1 then
				root.CFrame = targetCF
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
			end
		else
			entry.ChangedAt = now
		end
	end

	function Core.Release()
		for mob, entry in pairs(Core.Held) do
			local hum = mob and mob.Parent and mob:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.WalkSpeed = entry.Speed
			end
		end
		table.clear(Core.Held)
		table.clear(Core.Mobs)
		Core.Center = nil
		Core.Focus = nil
		Core.ActiveAnchor = nil
		Core.ActiveMobName = nil
		AntiSteal.Escape = nil
		getgenv().DaBringMob = false
	end

	function Core.Step(anchorCF, targetName)
		if not anchorCF or not Config.Enabled then
			Core.Release()
			return
		end

		local centerCF = Core.Center and CFrame.new(Core.Center) or anchorCF
		local myRoot = getMyRoot()
		if not myRoot or (myRoot.Position - centerCF.Position).Magnitude > 150 then
			Core.Release()
			return
		end

		if os.clock() - Core.ScannedAt > 0.3 then
			Core.Scan(anchorCF, targetName)
		end

		local spinAngle = os.clock() * 25
		local angleStep = (math.pi * 2) / math.max(#Core.Mobs, 1)

		for index, mob in ipairs(Core.Mobs) do
			local target = centerCF
			if Core.Focus and mob ~= Core.Focus then
				local a = spinAngle + index * angleStep
				target = centerCF + Vector3.new(math.cos(a) * 8, 0, math.sin(a) * 8)
			end
			pcall(Core.Hold, mob, target)
		end

		getgenv().DaBringMob = #Core.Mobs > 0
	end

	-- Logic phát hiện & né người chơi KS
	function AntiSteal.Flag(player, reason)
		local expires = AntiSteal.Flagged[player]
		if not expires or expires < os.clock() then
			print(("[BringMob/AntiSteal] Detected %s (%s)"):format(player.Name, tostring(reason)))
		end
		AntiSteal.Flagged[player] = os.clock() + 20
	end

	function AntiSteal.GetFarmingTarget(player)
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return nil
		end
		for _, mob in ipairs(Enemies:GetChildren()) do
			local alive, _, mobRoot = isMobAlive(mob)
			if alive then
				local diff = hrp.Position - mobRoot.Position
				if Vector2.new(diff.X, diff.Z).Magnitude <= 5 then
					return mob
				end
			end
		end
		return nil
	end

	function AntiSteal.Inspect(player, farmPos, now)
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum or hum.Health <= 0 then
			return
		end

		local pos = hrp.Position
		local prev = AntiSteal.Last[player]
		AntiSteal.Last[player] = { Position = pos, At = now }

		if (pos - farmPos).Magnitude > 300 then
			AntiSteal.Hover[player] = nil
			return
		end

		if hum.FloorMaterial ~= Enum.Material.Air then
			AntiSteal.Hover[player] = nil
			return
		end

		if AntiSteal.GetFarmingTarget(player) then
			AntiSteal.Flag(player, "Farming Over Mob")
			return
		end

		local horizSpeed = 0
		if prev then
			local flatDist = Vector3.new(pos.X - prev.Position.X, 0, pos.Z - prev.Position.Z).Magnitude
			horizSpeed = flatDist / math.max(now - prev.At, 0.05)
		end

		if horizSpeed > 150 then
			AntiSteal.Flag(player, ("Flying %d St/s"):format(math.floor(horizSpeed)))
			return
		end

		if math.abs(hrp.AssemblyLinearVelocity.Y) <= 3 then
			AntiSteal.Hover[player] = AntiSteal.Hover[player] or now
			if now - AntiSteal.Hover[player] > 0.4 then
				AntiSteal.Flag(player, "Hovering Near Farm")
			end
		else
			AntiSteal.Hover[player] = nil
		end
	end

	function AntiSteal.Near(farmPos)
		local now = os.clock()
		if now - AntiSteal.CheckedAt > 0.1 then
			AntiSteal.CheckedAt = now
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= LocalPlayer then
					AntiSteal.Inspect(player, farmPos, now)
				end
			end
		end
		for player, expires in pairs(AntiSteal.Flagged) do
			if expires > now and player.Parent then
				return player
			end
		end
		return nil
	end

	function AntiSteal.Spot(originPos, stealer)
		if AntiSteal.Escape and (AntiSteal.Escape - originPos).Magnitude > 101 then
			AntiSteal.Escape = nil
		end

		local escape = AntiSteal.Escape or originPos
		local char = stealer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return escape
		end

		local stealerFlat = Vector3.new(hrp.Position.X, originPos.Y, hrp.Position.Z)
		if (stealerFlat - escape).Magnitude >= 90 then
			return escape
		end

		local away = originPos - stealerFlat
		local dir = away.Magnitude > 1 and away.Unit or Vector3.new(1, 0, 0)
		local candidate = stealerFlat + dir * 95
		local fromOrigin = candidate - originPos

		if fromOrigin.Magnitude > 100 then
			AntiSteal.Escape = originPos + fromOrigin.Unit * 100
		else
			AntiSteal.Escape = candidate
		end

		return AntiSteal.Escape
	end

	-- 5. VÒNG LẶP HEARTBEAT DUY TRÌ GOM QUÁI
	RunService.Heartbeat:Connect(function()
		if not Core.ActiveAnchor then
			return
		end
		if type(Settings) == "table" then
			Config.Enabled = Settings["Bring Mob"] ~= false
			if tonumber(Settings["Bring Mob Count"]) then
				Config.Count = tonumber(Settings["Bring Mob Count"])
			end
		end
		if (os.clock() - Core.LastCallAt > Config.IdleRelease) or not Config.Enabled then
			Core.Release()
			return
		end
		pcall(Core.Step, Core.ActiveAnchor, Core.ActiveMobName)
	end)

	-- 6. HÀM TƯƠNG THÍCH TRỰC TIẾP VỚI SUS HUB
	local lastMob = nil

	function BringMob(mob)
		if type(Settings) == "table" and Settings["Bring Mob"] == false then
			Core.Release()
			return
		end
		if not mob then
			return
		end
		local alive, _, root = isMobAlive(mob)
		if not alive then
			return
		end

		if lastMob ~= mob or Core.ActiveMobName ~= mob.Name then
			lastMob = mob
			Core.ActiveMobName = mob.Name
			Core.ActiveAnchor = root.CFrame
			Core.CollectAt = os.clock()
			if type(DeleteIgnoredMob) == "function" then
				pcall(DeleteIgnoredMob)
			end
		end

		-- Anti-Steal tự chạy chung trong BringMob
		local stealer = AntiSteal.Near(Core.ActiveAnchor.Position)
		if stealer then
			Core.Center = AntiSteal.Spot(Core.ActiveAnchor.Position, stealer)
		else
			Core.Center = nil
		end

		Core.LastCallAt = os.clock()
		if type(sizepart) == "function" then
			pcall(sizepart, mob)
		end
	end

	function ResetImportedBring()
		lastMob = nil
		table.clear(AntiSteal.Hover)
		table.clear(AntiSteal.Flagged)
		Core.Release()
		if type(DeleteIgnoredMob) == "function" then
			pcall(DeleteIgnoredMob)
		end
	end

	getgenv().NightBringMob = {
		Config = Config,
		Core = Core,
		AntiSteal = AntiSteal,
		Release = Core.Release,
	}
end

task.wait(1)


-- [CORE 0.2] Quest, Inventory, Fruit & Chest Helpers

local V, y, P, Y =
	{ "BartiloQuest", "Trainees", "MarineQuest", "CitizenQuest" },
	{ "Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter" },
	{ "Cocoa Warrior", "Chocolate Bar Battler", "Candy Rebel", "Sweet Thief" },
	{ "Isle Champion", "Serpent Hunter", "Skull Slayer", "Sun-kissed Warrior" }
N = {}
e = { "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Posessed Mummy" }

getgenv().questpoint = {}

local H = SafeRequire(game:GetService("ReplicatedStorage"):FindFirstChild("Quests"), {})

Z = SafeRequire(game:GetService("ReplicatedStorage"):WaitForChild("GuideModule", 10), { Data = { NPCList = {} } })

function DontQuest()
	return Z.Data and Z.Data.QuestData ~= nil
end

function GetNameDoubleQuest()
	-- [FIX FARM 3] pcall toan bo: neu game doi cau truc QuestData (Task nil),
	-- next(nil) bao loi -> ca FarmMethod chet o day -> farm dung yen sau khi
	-- nhan quest. Loi thi tra nil deFarmMethod dung fallback duoi.
	local ok, r = pcall(function()
		if DontQuest() and Z.Data.QuestData.Task then
			for C, J in next, Z.Data.QuestData.Task, nil do
				return C
			end
		end
	end)
	if ok then
		return r
	end
	return nil
end

function CFrameQuest()
	local B = {}
	for C, J in next, H, nil do
		if C ~= "MarineQuest" then
			for F, F in next, J, nil do
				B[F.LevelReq] = C
			end
		end
	end
	getgenv().questpoint = {}
	for C, J in next, Z.Data.NPCList, nil do
		for F, q in next, J.Levels, nil do
			F = B[q]
			if C.Parent.Name ~= "Marine Leader" and F and not getgenv().questpoint[F] then
				getgenv().questpoint[F] = CFrame.new(J.Position)
			end
		end
	end
	getgenv().questpoint.SkyExp1Quest = CFrame.new(-7857.28516, 5544.34033, -382.321503)
end

local function B_Quest(C)
	local J = Z.Data.QuestData
	local F, q, c = J and (next(J.Task)), 0, {}
	for D, r in pairs(Z.Data.NPCList) do
		-- [FIX FARM] them kiem tra nil: NPC/quest moi trong GuideModule co the chua
		-- co trong module Quests -> H[r.InternalQuestName] = nil -> index nil bao loi
		--> ca vong lap farm bao loi lien tuc va khong bao gio di tra quest.
		if r.InternalQuestName and H[r.InternalQuestName] and not table.find(V, r.InternalQuestName) then
			for V, n in pairs(r.Levels) do
				D = H[r.InternalQuestName][V]
				if D then
					local u, W = next(D.Task)
					if W and W > 1 and n <= C and n >= q then
						c = {
							Level = n,
							Name = r.NPCName,
							QuestName = r.InternalQuestName,
							Pos = r.Position,
							Id = V,
							Mob = u,
							Count = W,
						}
						if F == u and V > 1 then
							J = H[r.InternalQuestName][V - 1]
							if J and J.Task then
								for H, C in pairs(J.Task) do
									if H ~= F and C > 1 then
										c.Mob = H
										c.Id = V - 1
										break
									end
								end
							end
						end
						q = n
					end
				end
			end
		end
	end
	return c
end

getgenv().BananaQuest = { Mob = nil, Need = 0, Killed = 0, AcceptedAt = 0 }

function BananaMarkQuestAccepted(mob, count)
	getgenv().BananaQuest = { Mob = mob, Need = count or 3, Killed = 0, AcceptedAt = tick() }
	print("[BananaFix] Da nhan quest:", mob, "x", count)
end

task.spawn(function()
	pcall(function()
		game:GetService("Workspace").Enemies.ChildRemoved:Connect(function(m)
			local q = getgenv().BananaQuest
			if q and q.Mob and typeof(m.Name) == "string" and m.Name:sub(1, #q.Mob) == q.Mob then
				local h = m:FindFirstChildWhichIsA("Humanoid")
				if not h or h.Health <= 0 then
					q.Killed = (q.Killed or 0) + 1
				end
			end
		end)
	end)
end)

function BananaQuestActive()
	local q = getgenv().BananaQuest
	if q and q.Mob and (tick() - (q.AcceptedAt or 0)) < 900 then
		-- quest hoan thanh theo tu dem cua script -> xoa de lan sau di nhan quest moi
		if (q.Killed or 0) >= (q.Need or 3) then
			getgenv().BananaQuest = { Mob = nil, Need = 0, Killed = 0, AcceptedAt = 0 }
			print("[BananaFix] Quest hoan thanh (tu dem), di nhan quest moi")
			return nil
		end
		return q
	end
	return nil
end

TakeQuestLevel = function()
	local V = B_Quest(t.Data.Level.Value)
	if not V or not V.Pos then
		return
	end
	local H, B, C =
		typeof(V.Pos) == "CFrame" and V.Pos.Position or V.Pos,
		t.Character and (t.Character:FindFirstChild("HumanoidRootPart")),
		t.Character and (t.Character:FindFirstChild("Humanoid"))
	if not B or not C then
		return
	end
	if (H - B.Position).Magnitude <= 8 and C.Health > 0 then
		wait(2)
		CommF:InvokeServer("StartQuest", tostring(V.QuestName), V.Id)
		-- [FIX FARM 4] ghi nhan quest vua nhan de farm khong phai doan rua UI
		BananaMarkQuestAccepted(V.Mob, V.Count)
	else
		toTarget(CFrame.new(H) * CFrame.new(0, 4, 2), true)
	end
end

function DetectPartSpawnMob(V, H)
	local function B(C)
		return C:gsub(" %p?Lv%.? %d+%p?", "")
	end
	local C = string.find(V, "Lv.") and (B(V)) or V
	for J, F in pairs(TableMobSpawn) do
		if F:IsA("Part") then
			J = string.find(F.Name, "Lv.") and (B(F.Name)) or F.Name
			if (J == V or J == C) and (not H or not F:FindFirstChild("Ignored")) then
				return F
			end
		end
	end
	for J, F in pairs(workspace._WorldOrigin.EnemySpawns:GetChildren()) do
		if F:IsA("Part") then
			J = string.find(F.Name, "Lv.") and (B(F.Name)) or F.Name
			if (J == V or J == C) and (not H or not F:FindFirstChild("Ignored")) then
				table.insert(TableMobSpawn, F)
				return F
			end
		end
	end
	return nil
end

function DeleteIgnoredMobSpawn()
	for V, V in pairs(TableMobSpawn) do
		if V:FindFirstChild("Ignored") then
			V.Ignored:Destroy()
		end
	end
end

function DetectNameTablePart(V)
	for H, H in next, V, nil do
		if not table.find(N, H) then
			return H
		end
	end
end

function QuestBoneAndkatakuri(V, H)
	local B = getgenv().questpoint[V]
	if not B then
		CFrameQuest()
		task.wait(1.5)
		B = getgenv().questpoint[V]
		if not B then
			return
		end
	end
	local C, J =
		t.Character and (t.Character:FindFirstChild("HumanoidRootPart")),
		t.Character and (t.Character:FindFirstChildOfClass("Humanoid"))
	if not C or not J then
		return
	end
	if (B.Position - C.Position).Magnitude <= 8 then
		if J.Health > 0 then
			CommF:InvokeServer("StartQuest", V, H)
			task.wait(0.5)
		end
	else
		toTarget(B * CFrame.new(0, 4, 2), true)
	end
end

function UsedualFlock()
	equiptool(NameWeapon(Settings["Select Weapon"] or "Melee"))
end

getgenv().StackFarm = true

getgenv().StackFarmOther = true

StackFarm = getgenv().StackFarm

StackFarmOther = getgenv().StackFarmOther

function DetectMobAura()
	local V, H = typeof(Settings["Distance Farm Aura"]) ~= "number" and (tonumber(Settings["Distance Farm Aura"]))
		or Settings["Distance Farm Aura"]
		or 300
	for B, C in pairs(game.Workspace.Enemies:GetChildren()) do
		if IsMobAlive(C) then
			B = (
				C.HumanoidRootPart.Position - game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position
			).magnitude
			if B < V then
				V, H = B, C.Name
			end
		end
	end
	return H
end

getgenv().StackFarm = true

getgenv().YPosFruit = 20

function CheckCDSkillTransformation(V, H)
	if not V or type(H) ~= "table" then return nil end
	local skillsGui = game:GetService("Players").LocalPlayer.PlayerGui.Main.Skills
	local folder = skillsGui and skillsGui:FindFirstChild(V.Name)
	if not folder then return nil end
	for _, F in ipairs(folder:GetChildren()) do
		if F:IsA("Frame") and F.Name ~= "Template" then
			local title = F:FindFirstChild("Title")
			local cd = F:FindFirstChild("Cooldown")
			if
				title
				and cd
				and not string.find(title.Text, "Transformation")
				and H[F.Name]
				and title.TextColor3 == Color3.new(1, 1, 1)
				and (cd.Size.X.Scale <= 0.01 or not cd.Visible)
			then
				return F, Settings["Skill " .. F.Name .. " " .. V.ToolTip]
			end
		end
	end
	return nil
end

function AutoAllSkill(V)
	local V, H, B, C, J =
		NameWeapon("Melee", true) or false,
		NameWeapon("Sword", true) or false,
		NameWeapon("Blox Fruit", true) or false,
		NameWeapon("Gun", true) or false,
		game:GetService("Players").LocalPlayer.PlayerGui.Main.Skills
	if V and not J:FindFirstChild(V.Name) then
		equiptool(V.Name)
		return
	end
	if H and not J:FindFirstChild(H.Name) then
		equiptool(H.Name)
		return
	end
	if B and not J:FindFirstChild(B.Name) then
		equiptool(B.Name)
		return
	end
	if C and not J:FindFirstChild(C.Name) then
		equiptool(C.Name)
		return
	end
	J = (function() if V and (CheckCDSkillTransformation(V, Settings["Select Skills " .. V.ToolTip])) then return (CheckCDSkillTransformation(V, Settings["Select Skills " .. V.ToolTip])) else return (function() if H and (CheckCDSkillTransformation(H, Settings["Select Skills " .. H.ToolTip])) then return (CheckCDSkillTransformation(H, Settings["Select Skills " .. H.ToolTip])) else return (function() if C and (CheckCDSkillTransformation(C, Settings["Select Skills " .. C.ToolTip])) then return (CheckCDSkillTransformation(C, Settings["Select Skills " .. C.ToolTip])) else return (function() if B and (CheckCDSkillTransformation(B, Settings["Select Skills " .. B.ToolTip])) then return (CheckCDSkillTransformation(B, Settings["Select Skills " .. B.ToolTip])) else return nil end end)() end end)() end end)() end end)()
	if J then
		B = J.Parent.Name
		equiptool(B)
		if t.Character:FindFirstChild(B) then
			game:GetService("VirtualInputManager"):SendKeyEvent(true, J.Name, false, game)
			if Settings["Use skill fast dont hold"] then
				task.wait(0.05)
			else
				local tool = t.Character and t.Character:FindFirstChildOfClass("Tool")
                local key = (Y and typeof(Y) == "Instance" and Y.Name) or (X and typeof(X) == "Instance" and X.Name) or "Z"
                task.wait(tonumber(tool and Settings["Skill " .. key .. " " .. tool.ToolTip]) or 0.5)
			end
			game:GetService("VirtualInputManager"):SendKeyEvent(false, J.Name, false, game)
		end
	end
end

local V, H =
	SafeRequire(game:GetService("ReplicatedStorage"):WaitForChild("ItemReplicationService", 10), nil),
	SafeRequire(game:GetService("ReplicatedStorage"):WaitForChild("ItemConfig", 10), nil)

function B()
	if not V or not H or not V.KEYS then return {} end
	local C, J = {}, V.KEYS
	for F, F in V:GetItems(J.QUANTITY) do
		if F.Value and F.Value > 0 then
			local q, c = pcall(function()
				return H.match(F.ItemId):unwrap()
			end)
			if q and c and c.Display then
				local H, q = c.Display.Category, c.Index and c.Index.StorageKey
				local D, r =
					(function() if H == "Blox Fruit" then return q or c.Display.Name or "ItemId_" .. F.ItemId else return c.Display.Name or q or "ItemId_" .. F.ItemId end end)(),
					V:ReadItem(J.MASTERY, F.ItemId, F.NetworkedUID) or 0
				table.insert(
					C,
					{ Name = D, Type = H, Count = F.Value, Mastery = r, ItemId = F.ItemId, UID = F.NetworkedUID }
				)
			end
		end
	end
	return C
end

do
	local V
	local H = 0
	function CheckItemInventory(C)
		if not V or tick() - H > 1 then
			V = {}
			for J, J in B() do
				V[J.Name] = true
			end
			H = tick()
		end
		return V[C] == true
	end
end

function DetectModelDestroyTyrant()
	local V, H, C =
		next,
		(workspace.Map:FindFirstChild("TikiOutpost") and (workspace.Map.TikiOutpost.IslandModel:FindFirstChild(
			"EagleBossArena",
			true
		))):GetChildren()
	for J, J in V, H, C do
		if J.Name == "Tree" and not J:GetAttribute("AlreadyDestroyedClient") then
			return J
		end
	end
end

local V = ""

local function H(C, J)
	local J
	local F, F = pcall(function()
		J =
			ExploitReq({ Url = ("%s/data/recent?name=%s&limit=%s"):format(V, C, 100):gsub(" ", "%%20"), Method = "GET" })
	end)
	if F then
		return false
	end
	return J.Body
end

local V

function SpecialHop(C)
	if getgenv().Key and #getgenv().Key == 32 then
		return
	end
	if V and tick() - V < 5 then
		return
	end
	local J, F = {}, H(C, 700)
	if not F then
		return
	end
	Servers = game:GetService("HttpService"):JSONDecode(F)
	for H, q in next, Servers.data, nil do
		if q and q.name == C then
			table.insert(J, H)
		end
	end
	V = tick()
	if #J > 0 then
		F = {}
		for V, V in next, Servers.data, nil do
			if V and V.name == C then
				local H, C, J, q, q = V.jobid, V.Players, V.placeid, f()
				H = (function() if string.find(H, "Sus") then return (q(H)) else return H end end)()
				if
					H
					and H ~= game.JobId
					and not table.find(F, H)
					and not CheckIsplayingRaid()
					and not Settings[H]
					and (C and C < game.Players.MaxPlayers or not V.Players)
					and (J and game.PlaceId == J or not J)
				then
					table.insert(F, H)
					game:GetService("ReplicatedStorage").__ServerBrowser:InvokeServer("teleport", tostring(H))
					SaveSettings(tostring(H), true)
					if type(getgenv().limit_type) == "function" then getgenv().limit_type("clearAll") end
				end
			end
		end
	end
end

function CheckTransformationHUDVisible()
	local ok, r = pcall(function()
		local hud = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("TransformationHUD")
		return (hud and hud:FindFirstChild("ImageLabel") and hud.ImageLabel.Visible) or false
	end)
	if ok then
		return r and true or false
	end
	return false
end

function GetPathFruit()
	local f, V, Y = next, game.Workspace:GetChildren()
	for H, H in f, V, Y do
		if (H:IsA("Tool") or (H:IsA("Model"))) and (string.find(H.Name, "Fruit")) and (H:FindFirstChild("Handle")) then
			return H
		end
	end
end

function GetPirateRaid(f)
	for V, V in ipairs(((function() if f then return game.ReplicatedStorage else return game.workspace.Enemies end end)()):GetChildren()) do
		if
			V:IsA("Model")
			and V.Name ~= "Oni2"
			and not string.find(V.Name, "Boss")
			and not string.find(V.Name, "Friend")
			and not string.find(V.Name, "Wraith")
			and V.Name ~= "rip_indra True Form"
			and (IsMobAlive(V))
			and (V.HumanoidRootPart.Position - Vector3.new(-5543, 313, -2964)).magnitude < 1000
		then
			return V
		end
	end
end

getgenv().CheckCountItem = function(f, V)
	local Y, H, C = next, B()
	for J, J in Y, H, C do
		if J.Name == f and J.Count and J.Count >= V then
			return true
		end
	end
	return false
end

function getbackpack()
	mybackpack = {}
	local f, V, Y = next, game.Players.LocalPlayer.Backpack:GetChildren()
	for H, H in f, V, Y do
		if H:IsA("Tool") and (table.find(whitelistedfruit, H.Name)) then
			table.insert(mybackpack, H.Name)
		end
	end
	f, Y, V = next, game.Players.LocalPlayer.Character:GetChildren()
	for H, H in f, Y, V do
		if H:IsA("Tool") and (table.find(whitelistedfruit, H.Name)) then
			table.insert(mybackpack, H.Name)
		end
	end
	return mybackpack
end

function CheckFruitplr()
	local f
	for V, V in pairs(t.Backpack:GetChildren()) do
		f = (function() if string.find(V.Name, "Fruit") then return V.Name else return f end end)()
	end
	for V, V in pairs(t.Character:GetChildren()) do
		f = (function() if string.find(V.Name, "Fruit") then return V.Name else return f end end)()
	end
	return f
end

function TakeFruitInventory(f)
	local V, Y, H = next, B()
	local C, J = 1 / 0
	for F, F in V, Y, H do
		if F.Type == "Blox Fruit" then
			if not f then
				for f, V in pairs(getgenv().tablefruitausea3) do
					if F.Name == f then
						if tonumber(V) < tonumber(C) then
							C, J = V, f
						end
					end
				end
			elseif not getgenv().tablefruitausea3[F.Name] then
				return F.Name
			end
		end
	end
	return J
end

function checkplatebarito()
	return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate1.BrickColor
			== BrickColor.new("Sand yellow") then return "Plate1" else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate2.BrickColor
				== BrickColor.new("Sand yellow") then return "Plate2" else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate3.BrickColor
					== BrickColor.new("Sand yellow") then return "Plate3" else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate4.BrickColor
						== BrickColor.new("Sand yellow") then return "Plate4" else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate5.BrickColor
							== BrickColor.new("Sand yellow") then return "Plate5" else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate6.BrickColor
								== BrickColor.new("Sand yellow") then return "Plate6" else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate7.BrickColor
									== BrickColor.new("Sand yellow") then return "Plate7" else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate8.BrickColor
										== BrickColor.new("Sand yellow") then return "Plate8" else return nil end end)() end end)() end end)() end end)() end end)() end end)() end end)() end end)()
end

function AutoQuestBarito()
	if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 0 then
		if
			string.find(game.Players.LocalPlayer.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text, "Swan Pirates")
			and (string.find(game.Players.LocalPlayer.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text, "50"))
			and game.Players.LocalPlayer.PlayerGui.Main.Quest.Visible
		then
			local f, V = "Swan Pirate", DetectMob("Swan Pirate")
			if not V then
				if typeof(f) == "table" then
					if #N >= 11 then
						N = {}
						return
					end
					local Y = DetectPartSpawnMob(DetectNameTablePart(f))
					if Y then
						table.insert(N, DetectNameTablePart(f))
						repeat
							wait()
							toTarget(Y.CFrame * CFrame.new(0, 60, 0))
						until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100 or (DetectMob(f))
						wait(1)
					end
				else
					local Y = DetectPartSpawnMob(f, true)
					if Y then
						Instance.new("IntValue", Y).Name = "Ignored"
						repeat
							wait()
							toTarget(Y.CFrame * CFrame.new(0, 60, 0))
						until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100 or (DetectMob(f))
						wait(1)
					else
						DeleteIgnoredMobSpawn()
					end
				end
			else
				repeat
					task.wait()
					sizepart(V)
					BringMob(V)
					UsedualFlock()
					ClickM1(V)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(V.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(V.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
				until not IsMobAlive(V)
			end
		elseif
			(t.Character.HumanoidRootPart.Position - CFrame.new(-456.28952, 73.0200958, 299.895966).Position).Magnitude
			> 8
		then
			toTarget(CFrame.new(-456.28952, 73.0200958, 299.895966))
		else
			game:GetService("ReplicatedStorage").Remotes.CommF_
				:InvokeServer(unpack({ [1] = "StartQuest", [2] = "BartiloQuest", [3] = 1 }))
		end
	elseif game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 1 then
		local f = CheckNameBoss("Jeremy")
		if f then
			repeat
				task.wait()
				sizepart(f)
				UsedualFlock()
				ClickM1(f)
				if Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(f.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
				else
					toTarget(f.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				end
			until not IsMobAlive(f)
		end
	elseif game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 2 then
		repeat
			task.wait()
			if (t.Character.HumanoidRootPart.Position - Vector3.new(-1835.65, 10.4325, 1679.75)).Magnitude > 100 then
				toTarget(CFrame.new(-1835.65, 10.4325, 1679.75))
			else
				t.Character.HumanoidRootPart.CFrame =
					game:GetService("Workspace").Map.Dressrosa.BartiloPlates[checkplatebarito()].CFrame
				task.wait()
				firetouchinterest(
					game:GetService("Workspace").Map.Dressrosa.BartiloPlates[checkplatebarito()],
					game.Players.LocalPlayer.Character.HumanoidRootPart,
					0
				)
				firetouchinterest(
					game:GetService("Workspace").Map.Dressrosa.BartiloPlates[checkplatebarito()],
					game.Players.LocalPlayer.Character.HumanoidRootPart,
					1
				)
			end
		until game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 3
	end
end

function PathFindChest()
	local V, Y, H = next, game:GetService("Workspace")._WorldOrigin.PlayerSpawns.Pirates:GetChildren()
	for C, C in V, Y, H do
		if C:IsA("Model") and (C:FindFirstChild("Part")) and not C:FindFirstChild("Ignored") then
			return C
		end
	end
end

function GetNearestChest()
	local V, Y, H = next, game:GetService("CollectionService"):GetTagged("_ChestTagged")
	local C, J, F = 1 / 0
	for q, c in V, Y, H do
		if not c:GetAttribute("IsDisabled") and not c:FindFirstChild("Ignored") then
			q = t:DistanceFromCharacter(c.Position)
			if q < C then
				C, J, F = q, i, c
			end
		end
	end
	return F
end


-- [CORE 0.3] Shared Sea / Boat / Volcano / Player Helpers

SeaBrigadeBoats = { "PirateBrigade", "PirateGrandBrigade" }
SeaSharkMobs = { "Fish Crew Member", "Shark" }
SeaRoughOffset = 0
DefaultWeaponSelectMap = { Melee = false, Sword = false, Gun = false, ["Blox Fruit"] = false }
VolcanoRockBusy = false
VolcanoRockIndex = 1
VolcanoRockOffsets = {
		[273] = CFrame.new(40, 0, 0),
		[286] = CFrame.new(40, 0, 0),
		[246] = CFrame.new(0, -40, 0),
		[486] = CFrame.new(40, 0, 0),
		[364] = CFrame.new(40, 0, 0),
		[682] = CFrame.new(0, 0, -40),
		[490] = CFrame.new(0, 40, 0),
		[691] = CFrame.new(40, 0, 0),
		[502] = CFrame.new(-40, 0, 0),
		[256] = CFrame.new(-40, 0, 0),
		[290] = CFrame.new(0, 40, 0),
		[427] = CFrame.new(0, 40, 0),
		[692] = CFrame.new(0, 0, 40),
		[316] = CFrame.new(0, 40, 0),
		[481] = CFrame.new(0, 40, 0),
		[594] = CFrame.new(0, 40, 0),
		[649] = CFrame.new(40, 0, 0),
		[285] = CFrame.new(0, -40, 0),
		[250] = CFrame.new(0, 40, 0),
		[454] = CFrame.new(-40, 0, 0),
	}

function checkboat()
	local V = t.Name
	V = (function() if Settings["Auto Sea Event With Friend"] and Settings["Auto Sea Event"] then return Settings["Select Friend"] else return V end end)()
	local y, P, Y = next, game:GetService("Workspace").Boats:GetChildren()
	for H, H in y, P, Y do
		if H:IsA("Model") then
			if H:FindFirstChild("Owner") and tostring(H.Owner.Value) == V and H.Humanoid.Value > 0 then
				return H
			end
		end
	end
	return false
end

getgenv().PosSEaY = -50
-- Độ cao đứng khi farm Sea Beast (studs). Tăng để né đòn tốt hơn, giảm nếu skill/M1 không trúng.
getgenv().SeaBeastFarmHeight = getgenv().SeaBeastFarmHeight or 300

function TeleportSeaEvents(V)
	if not V then
		return
	end
	if V:FindFirstChild("Engine") and (V:FindFirstChild("Health")) and V.Health.Value > 0 then
		-- [FIX] Cộng thêm SeaEventYBoost (slider "Sea Event Y Boost") để lướt skill không rơi xuống nước
		local y = (Settings["Use Click M1 Fruit For Sea Event"] and -25 or -15) + (Settings["Sea Event Y Boost"] or 30)
		toTarget(V.Engine.CFrame * CFrame.new(0, y, 0))
		return
	end
	if V.Name == "SeaBeast1" and V:FindFirstChild("HumanoidRootPart") then
		getgenv().PathSeaBeast = V
		if (Vector3.new(0, V.HumanoidRootPart.Position.Y, 0) - Vector3.new(0, -60, 0)).Magnitude <= 175 then
			if Settings["Use Click M1 Fruit For Sea Event"] then
				toTarget(V.HumanoidRootPart.CFrame * CFrame.new(0, getgenv().SeaBeastFarmHeight, 0), true)
			else
				toTarget(V.HumanoidRootPart.CFrame * CFrame.new(0, getgenv().SeaBeastFarmHeight, 50), true)
			end
		else
			toTarget(CFrame.new(V.HumanoidRootPart.Position.X, (getgenv().SeaBeastFarmHeight - 60) + (Settings["Sea Event Y Boost"] or 30), V.HumanoidRootPart.Position.Z), true)
		end
	else
		local y = V.Name
		if V:FindFirstChildWhichIsA("Humanoid") and V.Humanoid.Health > 0 and V:FindFirstChild("HumanoidRootPart") then
			local rootPos = V.HumanoidRootPart.Position
			local boost = Settings["Sea Event Y Boost"] or 30
			local height
			if Settings["Use Dragonstorm For Sea Event"] then
				height = (y == "Terrorshark" and 55 or 25) + boost
			elseif y == "Terrorshark" then
				-- [FIX TERRORSHARK MELEE] Truoc day bay 60 + 30 = 90+ studs, vuot nguong < 70 cua ClickM1/Melee.
				-- Giu do cao 36-50 studs tren dau Terrorshark de Melee/Sword danh trung on dinh.
				height = math.clamp(22 + boost * 0.6, 36, 50)
			else
				height = math.clamp(20 + boost, 20, 52)
			end
			toTarget(CFrame.new(rootPos.X, math.max(rootPos.Y + height, 15), rootPos.Z))
		end
	end
end

function DecectPartRoughSea()
	local y, P, Y = next, game.workspace._WorldOrigin.Locations:GetChildren()
	for H, H in y, P, Y do
		if
			H.Name == "Rough Sea"
			and t:DistanceFromCharacter(H.Position) <= 3000
			and Vector3.new(0.0010000000474974513, 0.0010000000474974513, 0.0010000000474974513) ~= workspace._WorldOrigin.RainEmitterPart.Size
			and not H:FindFirstChild("Ignored")
		then
			return H
		end
	end
end


function DetectNamePlayer()
	local b = {}
	for E, E in pairs(game:GetService("Players"):GetChildren()) do
		if E.Name ~= t.Name and not table.find(b, E.Name) then
			table.insert(b, E.Name)
		end
	end
	return b
end

-- [CORE 0.4] Cake Prince, Donor Scope & Observation Helpers

-- Imported label maintenance, without importing the donor's unrelated status/UI loop.
task.spawn(function()
    while task.wait(2) do
        if getgenv().StatusGearDraco and game.PlaceId == getgenv().CheckPlaceId then
            pcall(function()
                getgenv().StatusGearDraco.SetText("Draco: " .. CheckAcientOneDracoStatus())
            end)
        end
    end
end)

do
    local CakeNames = {"Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter"}
    local spawnIndex = 1
    local lastSummon = -math.huge
    local function enabled()
        return HostGlobal.Auto_Cake_Prince == true and not HostGlobal.AutoRaidCastle
    end
    local function bossTarget()
        -- Prefer the live world model; donor CheckNameBoss also finds streamed-out models.
        return DetectMob("Cake Prince") or CheckNameBoss("Cake Prince")
    end
    function ImportedFarmCakePrince()
        if not enabled() then return "Off / yielding to Auto Raid Castle" end
        if game.PlaceId ~= getgenv().CheckPlaceId then return "Cake Prince requires Sea 3" end
        local character = t.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 or not character:FindFirstChild("HumanoidRootPart") then
            return "Waiting for respawn"
        end
        Settings["Select Weapon"] = HostGlobal.ChooseWP or Settings["Select Weapon"] or "Melee"
        local V = bossTarget()
        if IsMobAlive(V) then
            -- Boss combat is the donor's Katakuri branch, not generic BringMob/Attack.Kill2.
            sizepart(V)
            local _dist = t:DistanceFromCharacter(V.HumanoidRootPart.Position)
            if _dist > 25 then
                if CheckTransformationHUDVisible()
                    and (Settings["Auto Finish Train Quest"] or Settings["Auto Finish Train Draco Quest"]) then
                    toTarget(V.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
                elseif Settings["Select Weapon"] == "Blox Fruit" then
                    toTarget(V.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
                else
                    toTarget(V.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
                end
            end
            if not enabled() or t.Character ~= character or not IsMobAlive(V) then return "Stopped" end
            UsedualFlock()
            ClickM1(V)
            return "Prioritizing Cake Prince"
        end
        -- Source status loop opens the portal with this two-step dialogue.
        if os.clock() - lastSummon >= 2 then
            lastSummon = os.clock()
            local response = CommF:InvokeServer("CakePrinceSpawner", true)
            if not enabled() then return "Stopped" end
            if type(response) == "string" and response:find("open the portal now", 1, true) then
                CommF:InvokeServer("CakePrinceSpawner")
                return "Summoning Cake Prince"
            end
            if bossTarget() then return "Boss spawned, switching target" end
        end
        -- Adapt donor CakeQuest2/2 to the host's existing AutoQuestAll control.
        -- Boss detection always takes precedence over accepting a normal mob quest.
        if HostGlobal.AutoQuestAll and t.Data.Level.Value >= 2275 and not HasQuest() then
            QuestBoneAndkatakuri("CakeQuest2", 2)
            return "Taking CakeQuest2"
        end
        local mob = DetectMob(CakeNames)
        if IsMobAlive(mob) then
            if bossTarget() or not enabled() then return "Switched to boss / stopped" end
            sizepart(mob)
            BringMob(mob)
            -- FarmMastery deliberately omitted: user removed that feature earlier.
            UsedualFlock()
            ClickM1(mob)
            if CheckTransformationHUDVisible()
                and (Settings["Auto Finish Train Quest"] or Settings["Auto Finish Train Draco Quest"]) then
                toTarget(mob.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
            elseif Settings["Select Weapon"] == "Blox Fruit" then
                toTarget(mob.HumanoidRootPart.CFrame * CFrame.new(-7, tonumber(getgenv().YPosFruit) or 20, 0))
            else
                toTarget(mob.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
            end
            return "Farming cake mobs to summon boss"
        end
        -- Same source spawn lookup/offset; own index avoids the shared global N.
        local name = CakeNames[spawnIndex]
        local spawnPart = DetectPartSpawnMob(name)
        if spawnPart then
            toTarget(spawnPart.CFrame * CFrame.new(0, 60, 0))
            if (spawnPart.Position - character.HumanoidRootPart.Position).Magnitude <= 100 then
                spawnIndex = spawnIndex % #CakeNames + 1
            end
        else
            spawnIndex = spawnIndex % #CakeNames + 1
        end
        return "Searching mob: " .. name
    end
end

-- Shared integration for the two imported groups; settings remain in the host store.
do
local ActualSettings, ActualSave = Settings, SaveSettings
local NativeTask = task
local scopes = {}
function NewDonorFeatureScope()
    local contexts = setmetatable({}, {__mode = "k"})
    local runs, handles, cleanup = {}, {}, {}
    local cancelled = {}
    local function valid(context)
        return not context or (runs[context.key] == context.token and ActualSettings[context.key] == true)
    end
    local function waitFor(seconds)
        local context = contexts[coroutine.running()]
        if not valid(context) then error(cancelled, 0) end
        local deadline = os.clock() + math.max(0, tonumber(seconds) or 0)
        repeat
            NativeTask.wait(math.min(0.1, math.max(0, deadline - os.clock())))
            if not valid(context) then error(cancelled, 0) end
        until os.clock() >= deadline
        return tonumber(seconds) or 0.03
    end
    local function spawnFor(fn, ...)
        local context = contexts[coroutine.running()]
        local args = table.pack(...)
        return NativeTask.spawn(function()
            local thread = coroutine.running()
            contexts[thread] = context
            local ok, err = pcall(function() if valid(context) then fn(table.unpack(args, 1, args.n)) end end)
            contexts[thread] = nil
            if not ok and err ~= cancelled then warn("[Sus donor feature]", err) end
        end)
    end
    local proxy = setmetatable({}, {
        __index = function(_, key)
            local context = contexts[coroutine.running()]
            if context and key == context.key and not valid(context) then return false end
            return ActualSettings[key]
        end,
        __newindex = function(_, key, value) ActualSettings[key] = value end,
    })
    local function save(...)
        if valid(contexts[coroutine.running()]) then ActualSave(...) end
    end
    local function wrapSection(section)
        local wrapped = setmetatable({}, {__index = section})
        wrapped.CreateToggle = function(config, callback)
            local key = config.Title
            local function apply(value)
                value = value == true
                if value and ActualSettings[key] and runs[key] then return end
                if value and (key == "Farm Observation" or key == "Auto UP Observation V2") then
                    local other = key == "Farm Observation" and "Auto UP Observation V2" or "Farm Observation"
                    if ActualSettings[other] then
                        if handles[other] then handles[other]:SetStage(false)
                        else ActualSave(other, false) end
                    end
                end
                runs[key] = (runs[key] or 0) + 1
                ActualSave(key, value)
                if not value and cleanup[key] then pcall(cleanup[key]) end
                if key == "Farm Observation" or key == "Auto UP Observation V2" then
                    if not value then
                        if key == "Auto UP Observation V2" then getgenv().ObservationV2Dodging = false end
                        StopTween()
                    end
                    getgenv().ObservationDodgeActive = ActualSettings["Farm Observation"] == true or getgenv().ObservationV2Dodging == true
                end
                local thread = coroutine.running()
                local previous = contexts[thread]
                contexts[thread] = value and {key = key, token = runs[key]} or nil
                local ok, err = pcall(callback, value)
                contexts[thread] = previous
                if not ok then warn("[Sus donor toggle]", key, err) end
            end
            -- Start saved toggles ourselves after control creation, avoiding initialization races.
            local saved = ActualSettings[key] == true
            local cfg = table.clone(config); cfg.Default = false
            local handle = section.CreateToggle(cfg, apply)
            handles[key] = handle
            if saved then handle:SetStage(true) end
            return handle
        end
        return wrapped
    end
    local function eventFor(key, callback)
        return function(...)
            if not ActualSettings[key] then return end
            local thread = coroutine.running()
            local previous = contexts[thread]
            contexts[thread] = {key = key, token = runs[key]}
            local ok, err = pcall(callback, ...)
            contexts[thread] = previous
            if not ok and err ~= cancelled then warn("[Sus donor event]", key, err) end
        end
    end
    return {Settings = proxy, Task = setmetatable({wait = waitFor, spawn = spawnFor}, {__index = NativeTask}),
        Spawn = spawnFor, Wait = waitFor, Save = save, Section = wrapSection, Event = eventFor, Cleanup = cleanup}
end
function ObservationEnabled()
    local lighting = game:GetService("Lighting")
    local blur = lighting:FindFirstChild("Blur")
    if blur and blur:IsA("BlurEffect") and blur.Enabled == true then
        return true
    end
    for _, obj in ipairs(lighting:GetChildren()) do
        if obj:IsA("BlurEffect") and obj.Enabled == true and obj.Name ~= "RedzLiquidGlassBlur" then
            return true
        end
    end
    local lp = game:GetService("Players").LocalPlayer
    local char = lp and lp.Character
    if char and (char:FindFirstChild("Observation") or char:FindFirstChild("Ken") or char:GetAttribute("ObservationActive") == true) then
        return true
    end
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local main = pg and (pg:FindFirstChild("Main") or pg:FindFirstChild("Main (minimal)"))
    local kenLabel = main and main:FindFirstChild("Observation", true)
    if kenLabel and kenLabel:IsA("GuiObject") and kenLabel.Visible == true then
        return true
    end
    return false
end
function SetObservationDodging(value)
    getgenv().ObservationV2Dodging = value == true
    getgenv().ObservationDodgeActive = ActualSettings["Farm Observation"] == true or value == true
end
function ObservationQuestTitle()
    local ok, title = pcall(function() return GetQuestTitle() end)
    return ok and tostring(title or "") or ""
end
end -- end shared donor scope helpers


-- [CORE 0.5] Shared Compatibility Workers (FastHit, Sniper, Awake, Noclip)

-- Compatibility API: callers elsewhere in Sus keep using Attack.Kill.
function ImportedKill(model, enabled)
    if not enabled or getgenv().ReceivingCDKDamage or not IsMobAlive(model) then return end
    local char = t.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    Settings["Select Weapon"] = HostGlobal.ChooseWP or Settings["Select Weapon"] or "Melee"
    sizepart(model)
    BringMob(model)
    UsedualFlock()
    if HostGlobal.Seriality ~= false then ClickM1(model) end
    local xOffset = Settings["Select Weapon"] == "Blox Fruit" and -7 or 7
    toTarget(model.HumanoidRootPart.CFrame * CFrame.new(xOffset, 20, 0))
end

function ImportedBringEnemy(mobOrPos, nameFilter)
    if not Settings["Bring Mob"] then return end
    local target
    if typeof(mobOrPos) == "Instance" and mobOrPos:IsA("Model") then
        target = mobOrPos
    else
        local char = t.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local pos = typeof(mobOrPos) == "CFrame" and mobOrPos.Position
            or typeof(mobOrPos) == "Vector3" and mobOrPos or root.Position
        local best = math.huge
        for _, mob in ipairs(workspace.Enemies:GetChildren()) do
            if IsMobAlive(mob) and (not nameFilter or mob.Name == nameFilter) then
                local dist = (mob.HumanoidRootPart.Position - pos).Magnitude
                if dist < best then target, best = mob, dist end
            end
        end
    end
    if target then BringMob(target) end
end

-- One donor FastHit worker replaces the three host FastAttack workers.
-- Other retained Sus routines equip/teleport directly instead of calling Attack.Kill.
task.spawn(function()
    while task.wait(0.08) do
        if HostGlobal.Seriality ~= false and not ImportedAttackBlocked() and not (type(SoulGuitarRunning) == "function" and SoulGuitarRunning()) and not getgenv().MasteryFinishing then
            pcall(function() BananaFastHit:Fast() end)
        end
    end
end)

-- These controls are driven by the donor's shared main loop rather than page callbacks.
-- Keep only workers relevant to the imported pages, not unrelated farming/shop workers.
task.spawn(function()
    while task.wait(0.5) do
        if Settings["Buy Blox Fruit Sniper Shop"] and type(BuyFruitShop) == "function" then pcall(BuyFruitShop) end
        if Settings["Auto Awake Fruit"] then
            pcall(function()
                CommF:InvokeServer("Awakener", "Check")
                CommF:InvokeServer("Awakener", "Awaken")
            end)
        end
    end
end)
game:GetService("RunService").Stepped:Connect(function()
    local char = t.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    -- WalkSpeed is owned by the PvP speed controller above.
    if Settings["Change JumpPower"] then hum.JumpPower = Settings["Input JumpPower"] or 200 end
    if not SecretQuestPhysicsPaused() and (ToggleNoclip() or Settings.Noclip) then
        for _, part in ipairs(SusParts(char)) do
            if part.CanCollide then part.CanCollide = false end
        end
    end
end)


function SecretQuestPhysicsPaused()
    local runtime = getgenv().SecretQuestRuntime
    return runtime ~= nil and runtime.PhysicsPaused() == true
end

-- [CORE 0.6] Skill Aim Hook & Core Exports

-- Skill aim integration.
if type(getrawmetatable) == "function" and type(newcclosure) == "function" and type(setreadonly) == "function" then
    local ok, err = pcall(function()
        local mt = getrawmetatable(game)
        local previous = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local args = {...}
            if getnamecallmethod() == "FireServer" and self.Name == "RemoteEvent"
                and AimPos and tostring(AimPos.X) ~= "nan"
                and (Settings["Auto Secret Quest"] or Settings["Auto Aimbot"] or Settings["Auto Sea Event"] or Settings["Auto Attack Leviathan"] or Settings["Auto Shipwright"] or Settings["Auto Quest Dragon Hunter"]
                    or Settings["Auto Quest Dojo Trainer"]
                    or Settings["Auto Event Prehistoric Island"] or Settings["Fully Event Prehistoric Island"]
                    or Settings["Fully Trial Draco"] or Settings["Kill players When complete Trial"]
                    or Settings["Auto Upgrade Race V2-V3"] or Settings["Auto Trial"]) then
                if #args == 1 and typeof(args[1]) == "Vector3" then args[1] = AimPos.Position end
                if #args == 1 and typeof(args[1]) == "CFrame" then args[1] = AimPos end
            end
            return previous(self, unpack(args))
        end)
        setreadonly(mt, true)
    end)
    if not ok then warn("[SkiTaKi Merge] Aim hook:", err) end
end


SusImported = {
    SecretQuestPhysicsPaused = SecretQuestPhysicsPaused,
    FarmCakePrince = ImportedFarmCakePrince,
    Kill = ImportedKill,
    BringMob = BringMob,
    BringEnemy = ImportedBringEnemy,
    ResetBring = ResetImportedBring,
    IsMobAlive = IsMobAlive,
    DetectMob = DetectMob,
    CheckNameBoss = CheckNameBoss,
    DeleteIgnoredMob = DeleteIgnoredMob,
    DetectPartMobBring = DetectPartMobBring,
    sizepart = sizepart,
    getcenter = getcenter,
    ToggleNoclip = function()
        return (type(BuyMeleeActive) == "function" and BuyMeleeActive()) or ToggleNoclip()
    end,
}
return SusImported

]====])


do
    local coreResult = SusImportedEnv.SusImported
    getgenv().SusImported = coreResult
    BringMob = coreResult.BringMob
    BringEnemy = coreResult.BringEnemy
    IsMobAlive = coreResult.IsMobAlive
    DetectMob = coreResult.DetectMob
    CheckNameBoss = coreResult.CheckNameBoss
    DeleteIgnoredMob = coreResult.DeleteIgnoredMob
    DetectPartMobBring = coreResult.DetectPartMobBring
    sizepart = coreResult.sizepart
    getcenter = coreResult.getcenter
    print("[Sus Core] Shared Engine loaded OK")
end




Tabs.Info:AddSection("Main Information")
Tabs.Info:AddDiscordInvite({
	Title = "Banana Cat Hub | Community",
	Description = "Join Discord to receive the latest updates..",
	Banner = "rbxassetid://92560098917679", 
	Logo = "rbxassetid://92560098917679",
	Invite = "",
	Members = 1181, 
	Online = 67, 
})
Tabs.Info:AddSection("Server Status")
ScriptStatus = Tabs.Info:AddParagraph({
    Title = "Release Date",
    Content = "6/12/2026"
})
Time = Tabs.Info:AddParagraph({
    Title = "Time Zone",
    Content = ""
})
function UpdateOS()
    local date = os.date("*t")
    local hour = (date.hour) % 24
    local ampm = hour < 12 and "AM" or "PM"
    local timezone = string.format("%02i:%02i:%02i %s", ((hour - 1) % 12) + 1, date.min, date.sec, ampm)
    local datetime = string.format("%02d/%02d/%04d", date.day, date.month, date.year)    
    local LocalizationService = game:GetService("LocalizationService")
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local name = player.Name
    local result, code    
    if not getgenv().countryRegionCode then
        result, code = pcall(function()
            return LocalizationService:GetCountryRegionForPlayerAsync(player)
        end)
        if result then
            getgenv().countryRegionCode = code
        else
            getgenv().countryRegionCode = "Unknown"
        end
    else
        code = getgenv().countryRegionCode
    end
    Time:SetDesc(datetime.." - "..timezone.." [ " .. code .. " ]")
end
task.spawn(function()
    while true do
        UpdateOS()
        wait(1)
    end
end)

do
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Lighting = game:GetService("Lighting")
    local LocalPlayer = Players.LocalPlayer

    local PERIOD = 4 * 3600       -- 14,400 giây (4 tiếng)
    local SPAWN_WINDOW = 300      -- 5 phút sau mỗi mốc 4h
    local MAX_VALID_AGE = 7 * 86400 -- Giới hạn 7 ngày để loại bỏ timestamp rác từ Studio
    local SEA2_IDS = { [4442272183] = true, [79091703265657] = true }
    local SEA3_IDS = { [7449423635] = true, [100117331123089] = true }

    local targetItem = SEA2_IDS[game.PlaceId] and "Fist of Darkness"
        or SEA3_IDS[game.PlaceId] and "God's Chalice"
        or nil

    local function isFinite(v)
        return type(v) == "number" and v == v and math.abs(v) < math.huge
    end

    local function getServerNow()
        local ok, tNow = pcall(function()
            return workspace:GetServerTimeNow()
        end)
        if ok and isFinite(tNow) and tNow > 1000000000 then
            return tNow
        end
        return os.time()
    end

    local function formatHMS(sec)
        sec = math.max(0, math.floor(sec))
        local h = math.floor(sec / 3600)
        local m = math.floor((sec % 3600) / 60)
        local s = sec % 60
        return string.format("%02dh %02dm %02ds", h, m, s)
    end

    local function normalizeUnixTimestamp(raw, serverNow)
        if not isFinite(raw) then return nil end
        local ts = raw
        if ts > 1600000000000 then
            ts = ts / 1000 -- Chuyển mili-giây -> giây
        end
        if ts > 1600000000 and ts <= serverNow + 60 then
            local age = serverNow - ts
            if age >= 0 and age <= MAX_VALID_AGE then
                return ts
            end
        end
        return nil
    end

    local joinedServerNow = getServerNow()
    local cachedOldestTimeIn = nil      -- Mốc TimeIn cũ nhất từng thấy trong server này
    local browserCreatedAt = nil        -- Mốc tạo server đọc từ __ServerBrowser (nếu có)
    local browserChecked = false
    local syncedClaimAt = nil           -- Mốc ai đó mới nhặt/cầm vật phẩm sau khi bạn vào
    local lastKnownHolder = nil

    -- 1. Đọc mốc TimeIn / ServerStartTime cũ nhất hợp lệ (KHÔNG so sánh chặn trần với DistributedGameTime)
    local function scanServerTimestamps(serverNow)
        local oldest = cachedOldestTimeIn

        local function consider(raw)
            local ts = normalizeUnixTimestamp(raw, serverNow)
            if ts and (not oldest or ts < oldest) then
                oldest = ts
            end
        end

        local origin = workspace:FindFirstChild("_WorldOrigin")
        local locations = origin and origin:FindFirstChild("Locations")
        if locations then
            for _, loc in ipairs(locations:GetChildren()) do
                consider(loc:GetAttribute("TimeIn"))
            end
        end

        -- Kiểm tra thêm các thuộc tính gốc của server nếu game có gán
        local attrKeys = { "TimeIn", "ServerStartTime", "StartTime", "CreatedAt", "CreationTime" }
        for _, container in ipairs({ workspace, origin, ReplicatedStorage, Lighting }) do
            if container then
                for _, key in ipairs(attrKeys) do
                    consider(container:GetAttribute(key))
                end
            end
        end

        cachedOldestTimeIn = oldest
        return oldest
    end

    -- 2. Tra cứu ngầm tuổi server từ __ServerBrowser của Blox Fruits (chạy 1 lần, không gây lag)
    local function extractBrowserCreatedAt(info, serverNow)
        if type(info) ~= "table" then return nil end
        local timeKeys = { "Created", "CreationTime", "StartTime", "ServerStart", "Timestamp", "Time", "Age", "Uptime" }
        for _, key in ipairs(timeKeys) do
            local val = info[key]
            if isFinite(val) then
                local ts = normalizeUnixTimestamp(val, serverNow)
                if ts then
                    return ts
                end
                -- Nếu server trả về số giây đã chạy (duration) thay vì Unix timestamp
                if val > 0 and val <= MAX_VALID_AGE then
                    return serverNow - val
                end
            end
        end
        return nil
    end

    task.spawn(function()
        local jobId = tostring(game.JobId or "")
        if jobId == "" then
            browserChecked = true
            return
        end

        local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
        if not browser then
            browserChecked = true
            return
        end

        local function invokeWithTimeout(timeoutSec, ...)
            local args = table.pack(...)
            local done, ok, res = false, false, nil
            local worker = task.spawn(function()
                ok, res = pcall(browser.InvokeServer, browser, table.unpack(args, 1, args.n))
                done = true
            end)
            local deadline = os.clock() + timeoutSec
            while not done and os.clock() < deadline do
                task.wait(0.1)
            end
            if not done then
                pcall(task.cancel, worker)
                return false, nil
            end
            return ok, res
        end

        -- Thử tìm nhanh trên tối đa 20 trang đầu (có nghỉ 0.15s mỗi trang để tránh lag PC)
        for page = 1, 20 do
            local ok, list = invokeWithTimeout(4, page)
            if not ok or type(list) ~= "table" or next(list) == nil then
                break
            end
            local info = list[jobId]
            if type(info) == "table" then
                local created = extractBrowserCreatedAt(info, getServerNow())
                if created then
                    browserCreatedAt = created
                end
                break
            end
            task.wait(0.15)
        end

        browserChecked = true
    end)

    -- 3. Theo dõi người cầm & chỉ đồng bộ mốc 4h mới khi vật phẩm MỚI xuất hiện sau lúc bạn vào
    local function scanCurrentHolder()
        if not targetItem then return nil end
        local myBp = LocalPlayer:FindFirstChildOfClass("Backpack")
        local myChar = LocalPlayer.Character
        if (myBp and myBp:FindFirstChild(targetItem)) or (myChar and myChar:FindFirstChild(targetItem)) then
            return LocalPlayer.Name
        end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild(targetItem) then
                return p.Name
            end
        end
        return nil
    end

    local function watchToolAdded(container)
        if not container or not targetItem then return end
        container.ChildAdded:Connect(function(child)
            if child:IsA("Tool") and child.Name == targetItem then
                local now = getServerNow()
                -- Chỉ coi là vừa nhặt mới nếu xảy ra sau khi đã vào server > 3 giây
                if (now - joinedServerNow) > 3 then
                    syncedClaimAt = now
                end
            end
        end)
    end

    watchToolAdded(LocalPlayer:FindFirstChildOfClass("Backpack"))
    if LocalPlayer.Character then watchToolAdded(LocalPlayer.Character) end
    LocalPlayer.CharacterAdded:Connect(function(char)
        watchToolAdded(char)
        task.defer(function()
            watchToolAdded(LocalPlayer:FindFirstChildOfClass("Backpack"))
        end)
    end)

    local function hookOtherPlayer(p)
        if p == LocalPlayer then return end
        if p.Character then watchToolAdded(p.Character) end
        p.CharacterAdded:Connect(watchToolAdded)
    end
    for _, p in ipairs(Players:GetPlayers()) do
        hookOtherPlayer(p)
    end
    Players.PlayerAdded:Connect(hookOtherPlayer)

    -- 4. Tính tuổi thật của server và thời gian còn lại tới mốc 4 tiếng
    local function GetAccurateChestPrediction()
        local serverNow = getServerNow()
        local sessionElapsed = math.max(0, serverNow - joinedServerNow)

        if not targetItem then
            return "Only Sea 2 (Fist of Darkness) and Sea 3 (God\'s Chalice)", "N/A", nil
        end

        local holder = scanCurrentHolder()
        if holder then
            lastKnownHolder = holder
        end

        -- Ưu tiên 1: Vừa bắt được sự kiện nhặt/cầm mới trực tiếp trong server
        if syncedClaimAt then
            local sinceClaim = math.max(0, serverNow - syncedClaimAt)
            local rem = PERIOD - (sinceClaim % PERIOD)
            local text = string.format(
                "%s: ~%s left\nSource: synced when the item appeared",
                targetItem,
                formatHMS(rem)
            )
            return text, formatHMS(rem), sinceClaim
        end

        -- Ưu tiên 2: Chọn mốc tạo server cũ nhất giữa __ServerBrowser và TimeIn
        local oldestTimeIn = scanServerTimestamps(serverNow)
        local chosenCreatedAt = nil
        local usedSource = nil

        if browserCreatedAt and (not oldestTimeIn or browserCreatedAt <= oldestTimeIn) then
            chosenCreatedAt = browserCreatedAt
            usedSource = "ServerBrowser (original server age)"
        elseif oldestTimeIn then
            chosenCreatedAt = oldestTimeIn
            usedSource = "TimeIn Server (UTC)"
        end

        -- Nếu không tìm thấy mốc thời gian gốc nào từ server -> KHÔNG bịa bằng DistributedGameTime
        if not chosenCreatedAt then
            local statusNote = browserChecked
                and "This server does not expose its start time (e.g. new private server or no TimeIn)."
                or "Detecting real server age via __ServerBrowser & TimeIn..."
            local extra = {
                string.format("%s: real server age unknown", targetItem),
                statusNote,
                string.format("Your time in this server: %s", formatHMS(sessionElapsed)),
            }
            if holder then
                table.insert(extra, "Currently held in server by: " .. holder)
            end
            return table.concat(extra, "\n"), "N/A", nil
        end

        local realAge = math.max(0, serverNow - chosenCreatedAt)
        local predatesJoin = chosenCreatedAt <= (joinedServerNow - 15)

        local cycleIndex = math.floor(realAge / PERIOD) + 1
        local intoCycle = realAge % PERIOD
        local remaining = PERIOD - intoCycle

        local accuracyNote
        if not predatesJoin then
            accuracyNote = "Low (mark created after you joined: new server or TimeIn per island visit)"
        elseif cycleIndex == 1 then
            accuracyNote = "High (±1–5 minutes)"
        else
            accuracyNote = "Fair (±5–10 minutes, depends on when the last chest opened)"
        end

        local statusLine
        if cycleIndex >= 2 and intoCycle <= SPAWN_WINDOW then
            statusLine = string.format(
                "%s: IN SPAWN WINDOW (+%dm after the 4h mark), check chests now!\nNext cycle: %s",
                targetItem,
                math.floor(intoCycle / 60),
                formatHMS(remaining)
            )
        else
            statusLine = string.format(
                "%s: ~%s left (Cycle #%d)",
                targetItem,
                formatHMS(remaining),
                cycleIndex
            )
        end

        local extra = {
            statusLine,
            string.format("Real server age: %s | Confidence: %s", formatHMS(realAge), accuracyNote),
            "Measured from: " .. usedSource,
        }
        if holder then
            table.insert(extra, "Currently held in server by: " .. holder)
        elseif lastKnownHolder then
            table.insert(extra, "Last seen holder: " .. lastKnownHolder)
        end

        return table.concat(extra, "\n"), formatHMS(remaining), realAge
    end

    getgenv().GetAccurateChestPrediction = GetAccurateChestPrediction

    Tabs.Info:AddSection({"Status"})
    local timer = Tabs.Info:AddParagraph({Title = "Time In Server: --", Text = ""})
    local serverTimer = Tabs.Info:AddParagraph({Title = "Server Age: --", Text = ""})
    local nextSpawn = Tabs.Info:AddParagraph({
        Title = "Chest Prediction " .. (targetItem or "Fist of Darkness / God's Chalice"),
        Content = "Detecting server age...",
    })

    local function update()
        local sessionElapsed = math.max(0, getServerNow() - joinedServerNow)
        timer:SetTitle("Time In Server: " .. formatHMS(sessionElapsed))
        local desc, _, realAge = GetAccurateChestPrediction()
        serverTimer:SetTitle("Server Age: " .. (isFinite(realAge) and formatHMS(realAge) or "Unknown"))
        nextSpawn:SetDesc(desc)
    end

    task.spawn(function()
        while true do
            local ok = pcall(update)
            if not ok then
                pcall(function()
                    serverTimer:SetTitle("Server Age: N/A")
                    nextSpawn:SetDesc("Could not read server time")
                end)
            end
            task.wait(1)
        end
    end)
end

Miragecheck = Tabs.Info:AddParagraph({
    Title = "Mirage Island",
    Content = "Status: "
})
previousStatus = ""
task.spawn(function()
    pcall(function()
        while true do
            wait(1)            
            local mirageIslandExists = game.Workspace._WorldOrigin.Locations:FindFirstChild('Mirage Island') ~= nil
            local currentStatus = mirageIslandExists and '✅️' or '❌️'
            if currentStatus ~= previousStatus then
                Miragecheck:SetDesc('Status: ' .. currentStatus)
                previousStatus = currentStatus
            end
        end
    end)
end)
Kitsunecheck = Tabs.Info:AddParagraph({
    Title = "Kitsune Island",
    Content = "Status: "
})
task.spawn(function()
    local previousStatus = ""
    while task.wait(1) do
        local currentStatus = game:GetService("Workspace").Map:FindFirstChild("KitsuneIsland") and '✅️' or '❌️'
        if currentStatus ~= previousStatus then
            Kitsunecheck:SetDesc('Status: ' .. currentStatus)
            previousStatus = currentStatus
        end
    end
end)
CPrehistoriccheck = Tabs.Info:AddParagraph({
    Title = "Dragon Island",
    Desc = "Status: "
})
task.spawn(function()
    local previousStatus = ""
    while task.wait(1) do
        local currentStatus = game.Workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island") and '✅️' or '❌️'
        if currentStatus ~= previousStatus then
            CPrehistoriccheck:SetDesc("Status: " .. currentStatus)
            previousStatus = currentStatus
        end
    end
end)
FrozenIsland = Tabs.Info:AddParagraph({
    Title = "Leviathan Island",
    Content = "Status: "
})
task.spawn(function()
    local previousStatus = ""
    while task.wait(1) do
        local currentStatus = game.Workspace._WorldOrigin.Locations:FindFirstChild('Frozen Dimension') and '✅️' or '❌️'
        if currentStatus ~= previousStatus then
            FrozenIsland:SetDesc('Status: ' .. currentStatus)
            previousStatus = currentStatus
        end
    end
end)
MobCakePrince = Tabs.Info:AddParagraph({
    Title = "Dimension Killed",
    Content = ""
})
task.spawn(function()
    while task.wait(5) do
        pcall(function()
            local cakePrince = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CakePrinceSpawner")
            local killStatus = "Cake Prince: ✅️"
            if type(cakePrince) == "string" and string.len(cakePrince) >= 86 then
                local killCount = string.sub(cakePrince, 39, 41)
                killStatus = "Kill: " .. killCount
            end
            MobCakePrince:SetDesc(killStatus)
        end)
    end
end)
CheckRip = Tabs.Info:AddParagraph({
    Title = "Rip_Indra",
    Content = "Status: "
})
task.spawn(function()
    local previousStatus = ""
    while task.wait(1) do
        local currentStatus = game:GetService("ReplicatedStorage"):FindFirstChild("rip_indra True Form") or game:GetService("Workspace").Enemies:FindFirstChild("rip_indra") and '✅️' or '❌️'
        if currentStatus ~= previousStatus then
            CheckRip:SetDesc("Status: " .. currentStatus)
            previousStatus = currentStatus
        end
    end
end)
CheckDoughKing = Tabs.Info:AddParagraph({
    Title = "Dough King",
    Content = "Status: "
})
task.spawn(function()
    local previousStatus = ""
    while task.wait(1) do
        local currentStatus = game:GetService("ReplicatedStorage"):FindFirstChild("Dough King") or game:GetService("Workspace").Enemies:FindFirstChild("Dough King") and '✅️' or '❌️'
        if currentStatus ~= previousStatus then
            CheckDoughKing:SetDesc("Status: " .. currentStatus)
            previousStatus = currentStatus
        end
    end
end)
EliteHunter = Tabs.Info:AddParagraph({
    Title = "Elite Hunter",
    Content = "Status: "
})
task.spawn(function()
    local previousStatus = ""
    while task.wait(5) do
        pcall(function()
            local currentStatus = (game:GetService("ReplicatedStorage"):FindFirstChild("Diablo") or game:GetService("ReplicatedStorage"):FindFirstChild("Deandre") or game:GetService("ReplicatedStorage"):FindFirstChild("Urban") or game:GetService("Workspace").Enemies:FindFirstChild("Diablo") or game:GetService("Workspace").Enemies:FindFirstChild("Deandre") or game:GetService("Workspace").Enemies:FindFirstChild("Urban")) and '✅️' or '❌️'
            local progress = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("EliteHunter","Progress")
            local desc = "Status: " .. currentStatus .. " | Killed: " .. tostring(progress)
            if desc ~= previousStatus then
                EliteHunter:SetDesc(desc)
                previousStatus = desc
            end
        end)
    end
end)
FM = Tabs.Info:AddParagraph({
    Title = "Full Moon",
    Content = ""
})
task.spawn(function()
    while task.wait(1) do
        local moonTextureId = game:GetService("Lighting").Sky.MoonTextureId
        local moonStatus = "Moon: 0/5"
        if moonTextureId == "http://www.roblox.com/asset/?id=9709149431" then
            moonStatus = "Moon: 5/5"
        elseif moonTextureId == "http://www.roblox.com/asset/?id=9709149052" then
            moonStatus = "Moon: 4/5"
        elseif moonTextureId == "http://www.roblox.com/asset/?id=9709143733" then
            moonStatus = "Moon: 3/5"
        elseif moonTextureId == "http://www.roblox.com/asset/?id=9709150401" then
            moonStatus = "Moon: 2/5"
        elseif moonTextureId == "http://www.roblox.com/asset/?id=9709149680" then
            moonStatus = "Moon: 1/5"
        end
        FM:SetDesc(moonStatus)
    end
end)
LegendarySword = Tabs.Info:AddParagraph({
    Title = "Legendary Sword",
    Content = "Status: "
})
task.spawn(function()
    local previousStatus = ""
    while task.wait(5) do
        pcall(function()
            local swordStatus = "Not Found Legend Swords"
            if game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LegendarySwordDealer", "1") then
                swordStatus = "Shisui"
            elseif game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LegendarySwordDealer", "2") then
                swordStatus = "Wando"
            elseif game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LegendarySwordDealer", "3") then
                swordStatus = "Saddi"
            end
            if swordStatus ~= previousStatus then
                LegendarySword:SetDesc(swordStatus)
                previousStatus = swordStatus
            end
        end)
    end
end)
StatusBone = Tabs.Info:AddParagraph({
    Title = "Bones",
    Content = ""
})
task.spawn(function()
    while task.wait(5) do
        pcall(function()
            StatusBone:SetDesc("You Have: " .. tostring(game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Bones", "Check")) .. " Bones")
        end)
    end
end)




Tabs.Main:AddSection({"Farming"})

-- [FIX v6] Sửa triệt để Auto Farm Level:
--  1) Kiểm tra hiển thị thật (tất cả cấp cha Visible/Enabled) cho cả TrackedQuestFrame lẫn Main.Quest
--     -> không đọc nhầm label ẩn "0/8" hay tiêu đề quest cũ làm kẹt vòng hủy/không đi nhận quest.
--  2) Xác nhận kết quả StartQuest thực tế từ server + khoảng cách nhận quest <= 20 studs.
--  3) Tự tuần tra qua TẤT CẢ điểm spawn của quái trong _WorldOrigin.EnemySpawns (không đứng chết ở 1 tọa độ).
--  4) Tự trang bị vũ khí (Melee mặc định nếu chưa chọn), bật Buso Haki, gom quái, giữ nhân vật lơ lửng
--     không rơi, dự phòng Tween khi _tp kẹt và dự phòng FastAttack (Modules.Net + Tool:Activate) khi Attack.Kill lỗi.
--  5) Chống race-condition tắt nhầm FarmLoop bằng _FL_RunToken khi bật/tắt toggle.

local _FL_TweenService = game:GetService("TweenService")
local _FL_Replicated   = game:GetService("ReplicatedStorage")
local _FL_Players      = game:GetService("Players")
local _FL_VirtualUser  = nil
pcall(function() _FL_VirtualUser = game:GetService("VirtualUser") end)

local _FL_ActiveTween  = nil
local _FL_RunToken     = 0
local _FL_LastBusoTry  = 0
local _FL_LastEquipTry = 0
local _FL_LastNetHit   = 0
local _FL_QuestsModule = nil
local _FL_QuestsTried  = false

local function _FL_LP()
    return plr or _FL_Players.LocalPlayer
end

local function _FL_IsUiShown(obj)
    if not obj then return false end
    local lp = _FL_LP()
    local pg = lp and lp:FindFirstChild("PlayerGui")
    if not pg then return false end
    local cur = obj
    while cur and cur ~= pg do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        if cur:IsA("LayerCollector") and not cur.Enabled then return false end
        cur = cur.Parent
    end
    return cur == pg
end

local function _FL_GetGuideQuestMob()
    local ok, hasQ, mobName = pcall(function()
        local gm = Z
        if (not gm or not gm.Data) and _FL_Replicated then
            local mod = _FL_Replicated:FindFirstChild("GuideModule")
            if mod and mod:IsA("ModuleScript") then
                gm = require(mod)
                Z = gm
            end
        end
        local qd = gm and gm.Data and gm.Data.QuestData
        if type(qd) ~= "table" then
            return false, nil
        end
        local firstMob = nil
        if type(qd.Task) == "table" then
            for k, v in pairs(qd.Task) do
                if type(k) == "string" and k ~= "" then
                    firstMob = k
                    if type(v) == "number" and v > 0 then
                        return true, k
                    end
                end
            end
        end
        return true, firstMob or tostring(qd.Name or "")
    end)
    if not ok then return false, nil end
    return hasQ == true, mobName
end

function _FL_QuestUiActive()
    -- Trả về: active (đang có quest), completed (đã đủ số lượng cur >= tot), guideMob (tên mob chuẩn nếu có)
    local guideHas, guideMob = _FL_GetGuideQuestMob()

    local ok, active, completed = pcall(function()
        local lp = _FL_LP()
        local pg = lp and lp:FindFirstChild("PlayerGui")
        if not pg then return guideHas, false end

        local foundCounter = false
        local hasOpenCounter = false
        local uiPresent = guideHas

        local function scanCounters(root)
            if not root then return end
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("TextLabel") and d.Text ~= "" then
                    for c, t in d.Text:gmatch("(%d+)%s*/%s*(%d+)") do
                        local curN, totN = tonumber(c), tonumber(t)
                        if curN and totN and totN > 0 and totN <= 100 then
                            foundCounter = true
                            if curN < totN then
                                hasOpenCounter = true
                            end
                        end
                    end
                end
            end
        end

        -- 1) TrackedQuestFrame: kiểm tra trực tiếp abandonQuestButton.Visible (không bị ảnh hưởng khi khung quest thu gọn)
        local tqf = pg:FindFirstChild("TrackedQuestFrame")
        local tqInner = tqf and tqf:FindFirstChild("Frame")
        if tqInner then
            local header = tqInner:FindFirstChild("header")
            local abandonBtn = header and header:FindFirstChild("abandonQuestButton")
            if abandonBtn and abandonBtn.Visible == true then
                uiPresent = true
                scanCounters(tqInner)
            elseif _FL_IsUiShown(tqInner) then
                uiPresent = true
                scanCounters(tqInner)
            end
        end

        -- 2) Classic Main.Quest / Main (minimal).Quest
        for _, mainName in ipairs({"Main", "Main (minimal)"}) do
            local main = pg:FindFirstChild(mainName)
            local q = main and main:FindFirstChild("Quest")
            if q and _FL_IsUiShown(q) then
                uiPresent = true
                scanCounters(q)
            end
        end

        if foundCounter then
            if hasOpenCounter then
                return true, false
            else
                return false, true
            end
        end

        if uiPresent or HasActiveQuest() then
            return true, false
        end

        return false, false
    end)

    if not ok then
        return guideHas, false, guideMob
    end
    return active == true, completed == true, guideMob
end

local function _FL_GetQuestsTable()
    if _FL_QuestsModule then return _FL_QuestsModule end
    if _FL_QuestsTried then return nil end
    _FL_QuestsTried = true
    local qMod = _FL_Replicated:FindFirstChild("Quests")
    if qMod and qMod:IsA("ModuleScript") then
        local ok, res = pcall(require, qMod)
        if ok and type(res) == "table" then
            _FL_QuestsModule = res
        end
    end
    return _FL_QuestsModule
end

_FL_lastLog = 0
function _FL_KillsNeeded(qname, qdata, mon)
    local ok, n = pcall(function()
        local Q = _FL_GetQuestsTable()
        local task_ = Q and Q[qname] and Q[qname][qdata] and Q[qname][qdata].Task
        if not task_ then return nil end
        if task_[mon] then return task_[mon] end
        local sum = 0
        for _, v in pairs(task_) do if type(v) == "number" then sum = sum + v end end
        return sum > 0 and sum or nil
    end)
    if ok and type(n) == "number" and n > 0 then return n end
    return 8
end

function _FL_DumpUi()
    pcall(function()
        local lp = _FL_LP()
        local tq = lp and lp.PlayerGui and lp.PlayerGui:FindFirstChild("TrackedQuestFrame")
        print("[FarmLevel] TrackedQuestFrame:", tq ~= nil)
        if tq then
            for _, d in ipairs(tq:GetDescendants()) do
                if d:IsA("TextLabel") and _FL_IsUiShown(d) then
                    print("  ", d:GetFullName(), d.Text)
                end
            end
        end
    end)
end

function _FL_Log(...)
    if tick() - _FL_lastLog < 2 then return end
    _FL_lastLog = tick()
    print("[FarmLevel]", ...)
end

-- Chuẩn hoá tên quái (xử lý cả lỗi chính tả bảng quest như Posessed/Possessed, dấu gạch, số nhiều, tag [Lv. ...])
function _FL_MobKey(name)
    local s = string.lower(tostring(name or ""))
    s = s:gsub("%[.-%]", " ")
    s = s:gsub("posessed", "possessed")
    s = s:gsub("[-']", " ")
    s = s:gsub("%s+", " ")
    s = s:gsub("^%s+", ""):gsub("%s+$", "")
    if #s > 4 then
        s = s:gsub("s$", "")
    end
    return s
end

local function _FL_MatchMobKey(candidateName, key1, key2)
    local ck = _FL_MobKey(candidateName)
    if ck == "" then return false end
    if key1 and key1 ~= "" and ck == key1 then return true end
    if key2 and key2 ~= "" and ck == key2 then return true end
    return false
end

function _FL_RealMobName(qname, qdata, fallback)
    local ok, real = pcall(function()
        local Q = _FL_GetQuestsTable()
        local task_ = Q and Q[qname] and Q[qname][qdata] and Q[qname][qdata].Task
        if type(task_) ~= "table" then return nil end
        local fallbackKey = _FL_MobKey(fallback)
        local only, count = nil, 0
        for name in pairs(task_) do
            count = count + 1
            only = name
            if _FL_MobKey(name) == fallbackKey then return name end
        end
        if count == 1 then return only end
        return nil
    end)
    if ok and type(real) == "string" and real ~= "" then return real end
    return fallback
end

-- Lấy toàn bộ danh sách điểm spawn của quái (sắp theo khoảng cách tới bãi gốc / NPC quest) để tuần tra khi hết quái
local function _FL_GetSpawnsFor(mobName, altName, refCF, defaultPosM)
    local list = {}
    local key1 = _FL_MobKey(mobName)
    local key2 = _FL_MobKey(altName)
    pcall(function()
        local origin = workspace:FindFirstChild("_WorldOrigin")
        local folder = origin and origin:FindFirstChild("EnemySpawns")
        if folder then
            for _, sp in ipairs(folder:GetChildren()) do
                if sp:IsA("BasePart") and _FL_MatchMobKey(sp.Name, key1, key2) then
                    table.insert(list, sp.CFrame)
                end
            end
        end
    end)
    if refCF and #list > 1 then
        table.sort(list, function(a, b)
            return (a.Position - refCF.Position).Magnitude < (b.Position - refCF.Position).Magnitude
        end)
    end
    if defaultPosM then
        local hasClose = false
        for _, cf in ipairs(list) do
            if (cf.Position - defaultPosM.Position).Magnitude < 35 then
                hasClose = true
                break
            end
        end
        if not hasClose then
            table.insert(list, 1, defaultPosM)
        end
    end
    return list
end

function _FL_FindSpawnFor(mobName, nearCF)
    local list = _FL_GetSpawnsFor(mobName, nil, nearCF, nil)
    return list[1] and (list[1] + Vector3.new(0, 15, 0)) or nil
end

local function _FL_IsEnemyAlive(v)
    if not v or not v.Parent then return false end
    local hum = v:FindFirstChildOfClass("Humanoid")
    local hrp = v:FindFirstChild("HumanoidRootPart")
    return hum ~= nil and hrp ~= nil and hum.Health > 0
end

-- Giữ nhân vật lơ lửng không rơi + xuyên vật cản khi đang bay farm; gỡ sạch khi tắt farm
local function _FL_SetFlightState(enabled)
    pcall(function()
        local lp = _FL_LP()
        local char = lp and lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not enabled then
            if _FL_ActiveTween then
                pcall(function() _FL_ActiveTween:Cancel() end)
                _FL_ActiveTween = nil
            end
            if hrp then
                local bv = hrp:FindFirstChild("__FL_HoverBV")
                if bv then bv:Destroy() end
            end
            return
        end
        if hum and (hum.Sit or hum.SeatPart ~= nil) then
            hum.Sit = false
            hum.Jump = true
        end
        if hrp then
            local bv = hrp:FindFirstChild("__FL_HoverBV")
            if not bv then
                bv = Instance.new("BodyVelocity")
                bv.Name = "__FL_HoverBV"
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Velocity = Vector3.new(0, 0, 0)
                bv.Parent = hrp
            else
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Velocity = Vector3.new(0, 0, 0)
            end
        end
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    p.CanCollide = false
                end
            end
        end
    end)
end

-- Di chuyển tới targetCF: ưu tiên _tp của hub, nhưng nếu _tp lỗi hoặc đứng yên > 0.6s thì tự dùng TweenService dự phòng
local _flMoveCheckPos, _flMoveCheckTime, _flUseFallbackUntil = nil, 0, 0
local function _FL_MoveTo(Root, targetCF)
    if not Root or not targetCF then return end
    _FL_SetFlightState(true)
    local dist = (Root.Position - targetCF.Position).Magnitude
    if dist <= 18 then
        if _FL_ActiveTween then
            pcall(function() _FL_ActiveTween:Cancel() end)
            _FL_ActiveTween = nil
        end
        Root.CFrame = CFrame.new(targetCF.Position) * (Root.CFrame - Root.CFrame.Position)
        _flMoveCheckPos = nil
        return
    end

    local now = tick()
    local useFallback = (typeof(_tp) ~= "function") or (now < _flUseFallbackUntil)
    if not useFallback then
        local okTp = pcall(_tp, targetCF)
        if not okTp then
            useFallback = true
            _flUseFallbackUntil = now + 10
        else
            if not _flMoveCheckPos then
                _flMoveCheckPos = Root.Position
                _flMoveCheckTime = now
            elseif now - _flMoveCheckTime >= 0.65 then
                local moved = (Root.Position - _flMoveCheckPos).Magnitude
                _flMoveCheckPos = Root.Position
                _flMoveCheckTime = now
                if moved < 2.5 and dist > 25 then
                    -- _tp của hub bị kẹt không nhúc nhích -> chuyển sang Tween dự phòng
                    useFallback = true
                    _flUseFallbackUntil = now + 8
                end
            end
        end
    end

    if useFallback then
        if _FL_ActiveTween then
            pcall(function() _FL_ActiveTween:Cancel() end)
            _FL_ActiveTween = nil
        end
        local speed = tonumber(_G.TweenSpeed) or (type(Settings) == "table" and tonumber(Settings["Tween Speed"])) or 320
        speed = math.clamp(speed, 180, 360)
        local goalCF = CFrame.new(targetCF.Position)
        local tw = _FL_TweenService:Create(
            Root,
            TweenInfo.new(math.max(dist / speed, 0.05), Enum.EasingStyle.Linear),
            { CFrame = goalCF }
        )
        _FL_ActiveTween = tw
        tw:Play()
    end
end

-- Tự động bật Buso Haki & cầm vũ khí (mặc định Melee nếu người dùng chưa chọn vũ khí trong menu)
local function _FL_EnsureBusoAndWeapon(char)
    if not char then return nil end
    local now = tick()
    if not char:FindFirstChild("HasBuso") and now - _FL_LastBusoTry > 3.5 then
        _FL_LastBusoTry = now
        pcall(function()
            _FL_Replicated.Remotes.CommF_:InvokeServer("Buso")
        end)
    end

    local equipped = char:FindFirstChildOfClass("Tool")
    if getgenv().MasteryFinishing then
        return equipped
    end

    local desired = _G.SelectWeapon or _G.Weapon or (type(Settings) == "table" and Settings["Select Weapon"]) or "Melee"
    if equipped and (equipped.Name == desired or equipped.ToolTip == desired) then
        return equipped
    end

    if now - _FL_LastEquipTry < 0.25 and equipped then
        return equipped
    end
    _FL_LastEquipTry = now

    local lp = _FL_LP()
    local bp = lp and lp:FindFirstChild("Backpack")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not bp or not hum then return equipped end

    local chosen = nil
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") and (tool.Name == desired or tool.ToolTip == desired) then
            chosen = tool
            break
        end
    end
    if not chosen then
        for _, pref in ipairs({ "Melee", "Sword", "Blox Fruit" }) do
            for _, tool in ipairs(bp:GetChildren()) do
                if tool:IsA("Tool") and tool.ToolTip == pref then
                    chosen = tool
                    break
                end
            end
            if chosen then break end
        end
    end
    if chosen then
        pcall(function() hum:EquipTool(chosen) end)
        return chosen
    end
    return equipped
end

-- Gom quái thông qua NightBringMob (có kiểm tra quyền mạng + né người chơi khác, không gây Ghost Mob)
local function _FL_BringMobs(anchorCF, key1, key2, primaryEnemy)
    if type(Settings) == "table" and Settings["Bring Mob"] == false then
        if getgenv().NightBringMob and type(getgenv().NightBringMob.Release) == "function" then
            pcall(getgenv().NightBringMob.Release)
        end
        return
    end
    if primaryEnemy and type(BringMob) == "function" then
        pcall(BringMob, primaryEnemy)
    end
end

-- Đánh quái dự phòng bằng Modules.Net (RegisterAttack + RegisterHit) + Tool:Activate + VirtualUser
local function _FL_BackupFastAttack(primaryEnemy, tool)
    local now = tick()
    if now - _FL_LastNetHit < 0.11 then return end
    _FL_LastNetHit = now

    pcall(function()
        if tool then tool:Activate() end
        if _FL_VirtualUser then
            _FL_VirtualUser:CaptureController()
            _FL_VirtualUser:ClickButton1(Vector2.new(1280, 672))
        end
    end)

    pcall(function()
        local modules = _FL_Replicated:FindFirstChild("Modules")
        local net = modules and modules:FindFirstChild("Net")
        local regAtk = net and net:FindFirstChild("RE/RegisterAttack")
        local regHit = net and net:FindFirstChild("RE/RegisterHit")
        if not (regAtk and regHit) then return end

        local lp = _FL_LP()
        local myRoot = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then return end

        local mainPart = primaryEnemy and (primaryEnemy:FindFirstChild("Head") or primaryEnemy:FindFirstChild("HumanoidRootPart"))
        local targets = {}
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, mob in ipairs(enemies:GetChildren()) do
                if _FL_IsEnemyAlive(mob) then
                    local part = mob:FindFirstChild("Head") or mob:FindFirstChild("HumanoidRootPart")
                    if part and (part.Position - myRoot.Position).Magnitude <= 65 then
                        mainPart = mainPart or part
                        table.insert(targets, { mob, part })
                    end
                end
            end
        end
        if mainPart and #targets > 0 then
            regAtk:FireServer(0)
            regHit:FireServer(mainPart, targets)
        end
    end)
end

function FarmLoop(runToken)
    local myRun = runToken or _FL_RunToken
    alreadyTeleported = false
    teleporting = false
    FarmPos = nil
    lastQuestAccept = 0

    local lastMon
    local realMon, waitSince = nil, nil
    local spawnList, spawnIdx = {}, 1
    local questCache, questCacheTime = nil, 0
    local acceptedKey = nil
    local acceptConfirmed = false
    local kills = 0
    local killsNeeded = 8
    local uiEverConfirmed = false
    local uiMissingSince = nil
    local seen = {}
    local lastSubmarineTry = 0
    local levelUpSwitchPending = false
    local startFailCount = 0
    local preQuestChecked = false

    local function isStillRunning()
        return farmRunning and _G.Level and _FL_RunToken == myRun
    end

    local function resetLocalQuestTracking()
        acceptedKey = nil
        acceptConfirmed = false
        uiEverConfirmed = false
        uiMissingSince = nil
        kills = 0
        seen = {}
        lastQuestAccept = 0
        startFailCount = 0
    end

    -- Bắt sự kiện lên cấp ngay lập tức để ngắt đánh và hủy quest cũ sang quest mới
    local levelConn = nil
    pcall(function()
        local lp = _FL_LP()
        local lvObj = lp and lp:FindFirstChild("Data") and lp.Data:FindFirstChild("Level")
        if lvObj then
            levelConn = lvObj:GetPropertyChangedSignal("Value"):Connect(function()
                if not isStillRunning() then return end
                local q = QuestNeta()
                if q and q[2] and q[3] then
                    local newKey = tostring(q[3]) .. ":" .. tostring(q[2])
                    if acceptedKey ~= nil and acceptedKey ~= newKey then
                        levelUpSwitchPending = true
                        questCache = nil
                    end
                end
            end)
        end
    end)

    -- Kiểm tra quest hiện tại có còn đang làm dở không (tuyệt đối không quay về NPC khi chưa xong quest)
    local function questIsActive(curKey)
        if levelUpSwitchPending or (acceptedKey ~= nil and acceptedKey ~= curKey) then
            return false
        end

        local uiActive, uiCompleted = _FL_QuestUiActive()
        if uiCompleted then
            resetLocalQuestTracking()
            return false
        end

        if uiActive then
            uiEverConfirmed = true
            uiMissingSince = nil
            acceptConfirmed = true
            return true
        end

        if acceptedKey == curKey and acceptConfirmed then
            -- Trong 3s đầu sau khi nhận quest, luôn giữ trạng thái đang làm quest
            if (tick() - lastQuestAccept) < 3.0 then
                return true
            end
            if uiEverConfirmed then
                -- Trước đó đã thấy abandonQuestButton / GuideModule bật -> chỉ coi là xong khi tắt hẳn >= 0.8s
                uiMissingSince = uiMissingSince or tick()
                if (tick() - uiMissingSince) >= 0.8 then
                    resetLocalQuestTracking()
                    return false
                end
                return true
            else
                -- Client không hiện UI quest: dựa vào bộ đếm số quái đã hạ (kills < killsNeeded)
                if kills < killsNeeded then
                    return true
                end
                resetLocalQuestTracking()
                return false
            end
        end

        return false
    end

    local function abandonOldQuestConfirmed()
        if type(StopTween) == "function" then
            pcall(StopTween)
        end
        if getgenv().NightBringMob and type(getgenv().NightBringMob.Release) == "function" then
            pcall(getgenv().NightBringMob.Release)
        end
        for attempt = 1, 4 do
            if not isStillRunning() then break end
            pcall(function()
                _FL_Replicated.Remotes.CommF_:InvokeServer("AbandonQuest")
            end)
            task.wait(0.35)
            local stillActive = _FL_QuestUiActive()
            if not stillActive then
                break
            end
        end
        questCache = nil
        resetLocalQuestTracking()
        levelUpSwitchPending = false
    end

    while isStillRunning() do
        task.wait(tonumber(Sec) or 0.1)

        local okLoop, errLoop = pcall(function()
            if not isStillRunning() then return end
            local lp = _FL_LP()
            local char = lp and lp.Character
            if not char then return end
            local Root = char:FindFirstChild("HumanoidRootPart")
            local Hum = char:FindFirstChildOfClass("Humanoid")
            if not Root or not Hum or Hum.Health <= 0 then return end
            Root.Anchored = false

            local myLevel = lp.Data.Level.Value
            local inSub   = IsInSubmergedIsland()
            local inSea3  = IsInThirdSea()
            local now     = tick()

            if not questCache or (now - questCacheTime) > 0.35 or levelUpSwitchPending then
                questCache = QuestNeta()
                questCacheTime = now
            end
            if not questCache or not questCache[1] or not questCache[4] or not questCache[6] then
                _FL_Log("QuestCheck khong co du lieu cho level", myLevel)
                return
            end

            local curKey = tostring(questCache[3]) .. ":" .. tostring(questCache[2])

            -- 1) Đã nhận quest khác trước đó (acceptedKey ~= curKey) hoặc vừa lên cấp -> HỦY NGAY LẬP TỨC
            if (acceptedKey ~= nil and acceptedKey ~= curKey) or levelUpSwitchPending then
                _FL_Log("Dat du cap sang quest moi (" .. tostring(acceptedKey) .. " -> " .. curKey .. "), tu dong huy quest cu")
                abandonOldQuestConfirmed()
                preQuestChecked = false
                return
            end

            local questActive = false
            local guideMob = nil
            if acceptedKey == curKey and acceptConfirmed then
                questActive = questIsActive(curKey)
            else
                local uiActive, uiCompleted, gMob = _FL_QuestUiActive()
                guideMob = gMob
                if uiActive and not uiCompleted then
                    questActive = true
                    uiEverConfirmed = true
                    uiMissingSince = nil
                end
            end

            -- 2) Trường hợp mới bật Farm Level khi đang có sẵn quest cũ từ trước (acceptedKey == nil)
            if questActive and acceptedKey == nil then
                if not preQuestChecked and type(guideMob) == "string" and guideMob ~= "" then
                    preQuestChecked = true
                    local normTitle = _FL_MobKey(guideMob)
                    local checkReal = _FL_RealMobName(questCache[3], questCache[2], questCache[1])
                    local k1 = _FL_MobKey(checkReal)
                    local k2 = _FL_MobKey(questCache[5] or questCache[1])
                    local matched = (k1 ~= "" and string.find(normTitle, k1, 1, true) ~= nil)
                        or (k2 ~= "" and string.find(normTitle, k2, 1, true) ~= nil)
                    if not matched then
                        _FL_Log("Quest cu san co khong khop cap (" .. guideMob .. "), huy:", checkReal)
                        abandonOldQuestConfirmed()
                        return
                    end
                end
                acceptedKey = curKey
                acceptConfirmed = true
                preQuestChecked = true
                lastQuestAccept = now
                local rName = _FL_RealMobName(questCache[3], questCache[2], questCache[1])
                killsNeeded = _FL_KillsNeeded(questCache[3], questCache[2], rName)
            end

            if inSub then alreadyTeleported = true; teleporting = false end

            -- Hỗ trợ tàu ngầm xuống Submerged Island ở Sea 3 (Lv >= 2600), có cooldown chống kẹt vô tận
            if myLevel >= 2600 and inSea3 and not inSub
               and not alreadyTeleported and not teleporting and (now - lastSubmarineTry > 15) then
                teleporting = true
                lastSubmarineTry = now
                local npcPos = CFrame.new(-16269.1016, 29.5177539, 1372.3204)
                local navStart = tick()
                repeat
                    task.wait(tonumber(Sec) or 0.1)
                    if (Root.Position - npcPos.Position).Magnitude > 12 then
                        _FL_MoveTo(Root, npcPos)
                    end
                until not isStillRunning()
                   or (Root.Position - npcPos.Position).Magnitude <= 15
                   or (tick() - navStart > 45)
                if not isStillRunning() then teleporting = false; return end
                task.wait(0.3)
                if (Root.Position - npcPos.Position).Magnitude <= 20 then
                    Root.CFrame = npcPos
                    pcall(function()
                        local subRemote = (type(Remotes) == "table" and Remotes.RFSubmarineWorkerSpeak)
                            or (_FL_Replicated:FindFirstChild("Modules")
                                and _FL_Replicated.Modules:FindFirstChild("Net")
                                and _FL_Replicated.Modules.Net:FindFirstChild("RF/SubmarineWorkerSpeak"))
                        if subRemote then
                            subRemote:InvokeServer("TravelToSubmergedIsland")
                        end
                    end)
                end
                local t0 = tick()
                repeat task.wait(0.2)
                until IsInSubmergedIsland() or tick() - t0 > 6 or not isStillRunning()
                if IsInSubmergedIsland() then alreadyTeleported = true end
                teleporting = false
                return
            end

            -- CHƯA CÓ QUEST -> bay tới NPC nhận quest và xác nhận đã nhận thành công
            if not questActive then
                local questPos = questCache[6]
                if (Root.Position - questPos.Position).Magnitude > 18 then
                    _FL_MoveTo(Root, questPos)
                    return
                end
                Root.CFrame = questPos
                task.wait(0.15)
                local okStart, resStart = pcall(function()
                    return _FL_Replicated.Remotes.CommF_:InvokeServer("StartQuest", questCache[3], questCache[2])
                end)

                -- Chờ tối đa 1.2s để UI / GuideModule cập nhật
                local uiNow = false
                local waitUntil = tick() + 1.2
                repeat
                    task.wait(0.15)
                    local act, comp = _FL_QuestUiActive()
                    uiNow = (act and not comp)
                until uiNow or tick() >= waitUntil or not isStillRunning()

                -- Trong Blox Fruits, StartQuest thành công thường trả về nil (hoặc 0/1/true), thất bại trả về chuỗi lỗi
                local serverAccepted = okStart and (uiNow or (type(resStart) ~= "string" and resStart ~= false))
                if serverAccepted then
                    lastQuestAccept = tick()
                    acceptedKey = curKey
                    acceptConfirmed = true
                    preQuestChecked = true
                    startFailCount = 0
                    kills = 0
                    seen = {}
                    uiEverConfirmed = uiNow
                    uiMissingSince = nil
                    levelUpSwitchPending = false
                    local rName = _FL_RealMobName(questCache[3], questCache[2], questCache[1])
                    killsNeeded = _FL_KillsNeeded(questCache[3], questCache[2], rName)
                    _FL_Log("Da nhan quest", questCache[3], questCache[2], "-> di farm", rName)
                else
                    startFailCount = startFailCount + 1
                    _FL_Log("StartQuest bi tu choi (lan " .. tostring(startFailCount) .. "):", tostring(resStart))
                    if startFailCount >= 2 then
                        startFailCount = 0
                        pcall(function()
                            _FL_Replicated.Remotes.CommF_:InvokeServer("AbandonQuest")
                        end)
                        task.wait(0.5)
                    else
                        task.wait(0.35)
                    end
                end
                return
            end

            -- ĐÃ CÓ QUEST -> tìm quái và đánh cho tới khi hoàn thành nhiệm vụ
            if questCache[1] ~= lastMon then
                FarmPos = nil
                lastMon = questCache[1]
                realMon = _FL_RealMobName(questCache[3], questCache[2], questCache[1])
                spawnList = _FL_GetSpawnsFor(realMon, questCache[5] or questCache[1], questCache[4] or questCache[6], questCache[4])
                spawnIdx = 1
                waitSince = nil
            end
            realMon = realMon or _FL_RealMobName(questCache[3], questCache[2], questCache[1])
            if #spawnList == 0 then
                spawnList = _FL_GetSpawnsFor(realMon, questCache[5] or questCache[1], questCache[4] or questCache[6], questCache[4])
                spawnIdx = 1
            end

            local currentKey = _FL_MobKey(realMon)
            local fallbackKey = _FL_MobKey(questCache[5] or questCache[1])

            local function findNearestEnemy()
                local enemies = workspace:FindFirstChild("Enemies")
                if not enemies then return nil end
                local best, bestDist = nil, math.huge
                for _, v in ipairs(enemies:GetChildren()) do
                    if _FL_IsEnemyAlive(v) and _FL_MatchMobKey(v.Name, currentKey, fallbackKey) then
                        local d = (v.HumanoidRootPart.Position - Root.Position).Magnitude
                        if d < bestDist then
                            bestDist = d
                            best = v
                        end
                    end
                end
                return best
            end

            local enemy = findNearestEnemy()
            if enemy then
                waitSince = nil
                local targetRef = enemy
                local lastHp = enemy:FindFirstChildOfClass("Humanoid") and enemy:FindFirstChildOfClass("Humanoid").Health or 0
                local lastDmgTime = tick()
                local lastLevelCheck = tick()

                repeat
                    task.wait(tonumber(Sec) or 0.1)
                    if not isStillRunning() then break end
                    if levelUpSwitchPending or (tick() - lastLevelCheck > 0.25) then
                        lastLevelCheck = tick()
                        local q = QuestNeta()
                        if levelUpSwitchPending or (q and q[2] and q[3] and tostring(q[3]) .. ":" .. tostring(q[2]) ~= curKey) then
                            _FL_Log("Du level cho quest moi, ngat danh de huy quest cu")
                            levelUpSwitchPending = true
                            questCache = nil
                            break
                        end
                    end
                    char = lp.Character
                    Root = char and char:FindFirstChild("HumanoidRootPart")
                    Hum  = char and char:FindFirstChildOfClass("Humanoid")
                    if not Root or not Hum or Hum.Health <= 0 then break end

                    local enemiesFolder = workspace:FindFirstChild("Enemies")
                    if enemiesFolder then
                        for _, v in ipairs(enemiesFolder:GetChildren()) do
                            if _FL_IsEnemyAlive(v) and _FL_MatchMobKey(v.Name, currentKey, fallbackKey) then
                                if (Root.Position - v.HumanoidRootPart.Position).Magnitude < 120 then
                                    seen[v] = true
                                end
                            end
                        end
                    end
                    for m in pairs(seen) do
                        if not _FL_IsEnemyAlive(m) then
                            kills = kills + 1
                            seen[m] = nil
                        end
                    end

                    if not _FL_IsEnemyAlive(enemy) then
                        enemy = findNearestEnemy()
                        if not enemy then break end
                        targetRef = enemy
                        lastHp = enemy:FindFirstChildOfClass("Humanoid").Health
                        lastDmgTime = tick()
                    end

                    local ehrp = enemy:FindFirstChild("HumanoidRootPart")
                    if not ehrp then break end
                    local anchorCF = ehrp.CFrame
                    local hoverCF = CFrame.new(anchorCF.Position + Vector3.new(0, 14, 0))

                    if (Root.Position - hoverCF.Position).Magnitude > 18 then
                        _FL
end)()
