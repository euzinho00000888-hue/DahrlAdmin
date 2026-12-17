-- Dahrl Admin | interface
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local me = Players.LocalPlayer
local gui = script.Parent
local remotes = RS:WaitForChild("DahrlRemotes")
local run = remotes:WaitForChild("Run")
local event = remotes:WaitForChild("Event")
local data = remotes:WaitForChild("Data")
local info = data:InvokeServer("init") or { rank = 0, rankName = "Jogador", prefix = ";", icon = 0, commands = {} }

local C = {
	bg = Color3.fromRGB(14, 14, 22), panel = Color3.fromRGB(24, 24, 36), hover = Color3.fromRGB(36, 34, 54),
	text = Color3.fromRGB(241, 240, 250), dim = Color3.fromRGB(150, 147, 175),
	violet = Color3.fromRGB(139, 92, 246), cyan = Color3.fromRGB(34, 211, 238),
	red = Color3.fromRGB(244, 63, 94), green = Color3.fromRGB(52, 211, 153), amber = Color3.fromRGB(251, 191, 36),
}
local WHITE = Color3.new(1, 1, 1)

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r) make("UICorner", { CornerRadius = UDim.new(0, r or 10) }, o) return o end
local function stroke(o, color, t) make("UIStroke", { Color = color or C.violet, Transparency = t or 0.7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) return o end
local function gradient(o) make("UIGradient", { Color = ColorSequence.new(C.violet, C.cyan), Rotation = 25 }, o) return o end
local function frame(parent, size, pos, color, r)
	return round(make("Frame", { Size = size, Position = pos, BackgroundColor3 = color or C.panel, BorderSizePixel = 0 }, parent), r)
end
local function label(parent, text, size, pos, textSize, color, bold)
	return make("TextLabel", { Text = text, Size = size, Position = pos, BackgroundTransparency = 1, TextSize = textSize or 14,
		TextColor3 = color or C.text, Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, parent)
end
local function button(parent, text, size, pos, color, fn)
	local b = round(make("TextButton", { Text = text, Size = size, Position = pos, BackgroundColor3 = color or C.hover,
		TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = true, BorderSizePixel = 0 }, parent), 8)
	b.Activated:Connect(fn)
	return b
end
local function input(parent, hint, size, pos)
	local t = round(make("TextBox", { PlaceholderText = hint, Text = "", Size = size, Position = pos, BackgroundColor3 = C.panel,
		TextColor3 = C.text, PlaceholderColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 14, ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0 }, parent))
	make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, t)
	return stroke(t)
end
local function scroller(parent, size, pos)
	local s = make("ScrollingFrame", { Size = size, Position = pos, BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, ScrollBarImageColor3 = C.violet, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, parent)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, s)
	return s
end
local function clear(s)
	for _, o in ipairs(s:GetChildren()) do
		if o:IsA("GuiObject") then o:Destroy() end
	end
end
local function send(text) run:FireServer(info.prefix .. text) end

local function logo(parent, size, pos)
	if info.icon > 0 then
		return round(make("ImageLabel", { Size = size, Position = pos, BackgroundTransparency = 1,
			Image = "rbxthumb://type=Asset&id=" .. info.icon .. "&w=420&h=420" }, parent), 12)
	end
	local f = gradient(frame(parent, size, pos, WHITE, 12))
	make("TextLabel", { Text = "D", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = WHITE }, f)
	return f
end

-- janela principal
local window = stroke(frame(gui, UDim2.fromOffset(620, 370), UDim2.fromScale(0.5, 0.5), C.bg, 18), C.violet, 0.4)
window.AnchorPoint = Vector2.new(0.5, 0.5)
window.BackgroundTransparency = 0.04
window.Visible = false
window.Active = true
local scale = make("UIScale", {}, window)
local function fit()
	local v = workspace.CurrentCamera.ViewportSize
	scale.Scale = math.min(1, v.X / 650, v.Y / 420)
end
fit()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

local header = make("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Active = true }, window)
logo(header, UDim2.fromOffset(34, 34), UDim2.fromOffset(12, 9))
label(header, "Dahrl Admin", UDim2.fromOffset(200, 20), UDim2.fromOffset(56, 9), 18, C.text, true)
local rankLabel = label(header, info.rankName, UDim2.fromOffset(200, 14), UDim2.fromOffset(56, 30), 11, C.cyan)
button(header, "✕", UDim2.fromOffset(32, 32), UDim2.new(1, -42, 0, 10), C.panel, function() window.Visible = false end)

local side = make("Frame", { Size = UDim2.new(0, 128, 1, -64), Position = UDim2.fromOffset(10, 54), BackgroundTransparency = 1 }, window)
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, side)
local body = make("Frame", { Size = UDim2.new(1, -158, 1, -64), Position = UDim2.fromOffset(148, 54), BackgroundTransparency = 1 }, window)

local pages, tabs, builders = {}, {}, {}
local current = "Início"
local function show(name)
	current = name
	for n, p in pairs(pages) do
		p.Visible = n == name
		tabs[n].BackgroundColor3 = n == name and C.violet or C.panel
	end
	if builders[name] then task.spawn(builders[name]) end
end
for i, name in ipairs({ "Início", "Comandos", "Jogadores", "Segurança", "Registros" }) do
	pages[name] = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, body)
	tabs[name] = button(side, name, UDim2.new(1, 0, 0, 36), UDim2.new(), C.panel, function() show(name) end)
	tabs[name].LayoutOrder = i
end

-- Início
local home = pages["Início"]
local hero = gradient(frame(home, UDim2.new(1, 0, 0, 90), UDim2.new(), WHITE, 14))
label(hero, "Olá, " .. me.DisplayName, UDim2.new(1, -30, 0, 30), UDim2.fromOffset(16, 18), 22, WHITE, true)
label(hero, "Toque em Comandos ou use " .. info.prefix .. " no chat", UDim2.new(1, -30, 0, 20), UDim2.fromOffset(16, 52), 13, WHITE)
local function card(x, title)
	local f = stroke(frame(home, UDim2.new(1 / 3, -6, 0, 70), UDim2.new(x, x * 9, 0, 100)))
	label(f, title, UDim2.new(1, -16, 0, 16), UDim2.fromOffset(12, 10), 11, C.dim)
	return label(f, "-", UDim2.new(1, -16, 0, 28), UDim2.fromOffset(12, 30), 20, C.text, true)
end
local cPlayers, cCommands, cState = card(0, "JOGADORES"), card(1 / 3, "COMANDOS"), card(2 / 3, "SERVIDOR")
local quick = { { "Voar", "fly" }, { "Parar voo", "unfly" }, { "Renascer", "refresh" }, { "God", "god" }, { "Invisível", "invisible" }, { "Visível", "visible" } }
for i, q in ipairs(quick) do
	local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
	button(home, q[1], UDim2.new(1 / 3, -6, 0, 36), UDim2.new(col / 3, col * 3, 0, 184 + row * 44), C.hover, function() send(q[2]) end)
end
builders["Início"] = function()
	cPlayers.Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers
	cCommands.Text = tostring(#info.commands)
	cState.Text = remotes:GetAttribute("Panic") and "Pânico" or remotes:GetAttribute("Locked") and "Trancado" or "Aberto"
end

-- Comandos
local cp = pages["Comandos"]
local search = input(cp, "Buscar comando ou categoria...", UDim2.new(1, 0, 0, 34), UDim2.new())
local cmdList = scroller(cp, UDim2.new(1, 0, 1, -82), UDim2.fromOffset(0, 40))
local line = input(cp, "Digite: kill all", UDim2.new(1, -86, 0, 36), UDim2.new(0, 0, 1, -36))
button(cp, "Executar", UDim2.fromOffset(80, 36), UDim2.new(1, -80, 1, -36), C.violet, function()
	if line.Text ~= "" then send(line.Text) end
end)
builders["Comandos"] = function()
	clear(cmdList)
	local q = string.lower(search.Text)
	local sorted = table.clone(info.commands)
	table.sort(sorted, function(a, b)
		if a.category == b.category then return a.name < b.name end
		return a.category < b.category
	end)
	for i, c in ipairs(sorted) do
		if q == "" or string.find(string.lower(c.name .. " " .. c.category .. " " .. c.desc), q, 1, true) then
			local row = button(cmdList, "", UDim2.new(1, -6, 0, 40), UDim2.new(), C.panel, function()
				line.Text = c.name .. (c.args ~= "" and " " or "")
			end)
			row.LayoutOrder = i
			label(row, info.prefix .. c.name .. "  " .. c.args, UDim2.new(1, -100, 0, 18), UDim2.fromOffset(10, 3), 13, C.text, true)
			label(row, c.desc, UDim2.new(1, -100, 0, 16), UDim2.fromOffset(10, 21), 11, C.dim)
			label(row, c.category, UDim2.fromOffset(84, 40), UDim2.new(1, -90, 0, 0), 11, C.cyan)
		end
	end
end
search:GetPropertyChangedSignal("Text"):Connect(builders["Comandos"])

-- Jogadores
local pp = pages["Jogadores"]
local playerList = scroller(pp, UDim2.fromScale(1, 1), UDim2.new())
local actions = { { "Ir", "to" }, { "Trazer", "bring" }, { "Ver", "view" }, { "Gelo", "freeze" }, { "Solta", "thaw" }, { "Matar", "kill" }, { "Kick", "kick" }, { "Ban", "ban" } }
builders["Jogadores"] = function()
	clear(playerList)
	for _, p in ipairs(Players:GetPlayers()) do
		local row = frame(playerList, UDim2.new(1, -6, 0, 76), UDim2.new())
		round(make("ImageLabel", { Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(8, 6), BackgroundColor3 = C.hover,
			Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=150&h=150" }, row), 16)
		label(row, p.DisplayName .. "  @" .. p.Name, UDim2.new(1, -56, 0, 32), UDim2.fromOffset(48, 6), 13, C.text, true)
		for i, a in ipairs(actions) do
			local danger = a[2] == "kick" or a[2] == "ban"
			local armed = false
			local b
			b = button(row, a[1], UDim2.new(1 / 8, -5, 0, 26), UDim2.new((i - 1) / 8, 4, 0, 44), danger and C.red or C.hover, function()
				if danger and not armed then
					armed = true
					b.Text = "Sim?"
					task.delay(3, function() armed = false if b.Parent then b.Text = a[1] end end)
					return
				end
				send(a[2] .. " " .. p.Name)
			end)
		end
	end
end

-- Segurança
local sp = scroller(pages["Segurança"], UDim2.fromScale(1, 1), UDim2.new())
local switches = { { "Anti speed/teleporte", "AntiSpeed", "antispeed" }, { "Anti fly", "AntiFly", "antifly" }, { "Anti spam", "AntiSpam", "antispam" }, { "Trancar servidor", "Locked", "lock" }, { "Lista de convidados", "Whitelist", "whitelist" } }
builders["Segurança"] = function()
	clear(sp)
	for _, s in ipairs(switches) do
		local on = remotes:GetAttribute(s[2])
		local row = frame(sp, UDim2.new(1, -6, 0, 42), UDim2.new())
		label(row, s[1], UDim2.new(1, -90, 1, 0), UDim2.fromOffset(12, 0), 14)
		button(row, on and "ON" or "OFF", UDim2.fromOffset(64, 28), UDim2.new(1, -74, 0, 7), on and C.green or C.hover, function()
			send(s[3] .. (on and " off" or " on"))
		end)
	end
	button(sp, "🚨 Ativar pânico", UDim2.new(1, -6, 0, 38), UDim2.new(), C.red, function() send("panic") end)
	button(sp, "Encerrar pânico", UDim2.new(1, -6, 0, 38), UDim2.new(), C.hover, function() send("unpanic") end)
end

-- Registros
local lp = scroller(pages["Registros"], UDim2.fromScale(1, 1), UDim2.new())
builders["Registros"] = function()
	local logs = data:InvokeServer("logs") or {}
	clear(lp)
	for i = 1, math.min(#logs, 60) do
		local l = label(lp, logs[i], UDim2.new(1, -8, 0, 0), UDim2.new(), 12, C.dim)
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.LayoutOrder = i
	end
end
remotes.AttributeChanged:Connect(function()
	if window.Visible and (current == "Segurança" or current == "Início") then builders[current]() end
end)
local function refreshPlayers()
	task.wait()
	if window.Visible and (current == "Jogadores" or current == "Início") then builders[current]() end
end
Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(function() task.wait(0.1) refreshPlayers() end)

-- arrastar (mouse e toque)
local function draggable(handle, target)
	local start, origin, moved
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			start, origin, moved = i.Position, target.Position, false
			local c
			c = i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then start = nil c:Disconnect() end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if start and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start
			if d.Magnitude > 6 then moved = true end
			target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
		end
	end)
	return function() return moved end
end
draggable(header, window)

local function toggleWindow()
	window.Visible = not window.Visible
	if window.Visible then
		show(current)
		local goal = scale.Scale
		scale.Scale = goal * 0.9
		TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = goal }):Play()
	end
end
local opener = make("TextButton", { Text = "", Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 12, 0.4, 0), BackgroundTransparency = 1, Visible = info.rank > 0 }, gui)
logo(opener, UDim2.fromScale(1, 1), UDim2.new())
local wasDragged = draggable(opener, opener)
opener.Activated:Connect(function() if not wasDragged() then toggleWindow() end end)
UIS.InputBegan:Connect(function(i, typing)
	if not typing and info.rank > 0 and i.KeyCode == Enum.KeyCode.RightControl then toggleWindow() end
end)

-- avisos
local toasts = make("Frame", { Size = UDim2.new(0, 260, 1, -20), Position = UDim2.new(1, -270, 0, 10), BackgroundTransparency = 1 }, gui)
make("UIListLayout", { Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder }, toasts)
local order = 0
local function toast(msg, style)
	order = order + 1
	local colors = { success = C.green, error = C.red, warn = C.amber, info = C.cyan }
	local f = stroke(frame(toasts, UDim2.new(1, 0, 0, 42), UDim2.new()), colors[style] or C.cyan, 0.2)
	f.LayoutOrder = order
	label(f, msg, UDim2.new(1, -20, 1, 0), UDim2.fromOffset(12, 0), 13)
	task.delay(4, function() f:Destroy() end)
end
local function banner(title, text, big)
	local f = stroke(frame(gui, UDim2.new(0.6, 0, 0, big and 96 or 50), UDim2.new(0.2, 0, big and 0.16 or 0.04, 0), C.bg, 14), C.cyan, 0.2)
	label(f, title, UDim2.new(1, -24, 0, 18), UDim2.fromOffset(12, 6), 12, C.cyan, true)
	label(f, text, UDim2.new(1, -24, 1, -28), UDim2.fromOffset(12, 24), big and 20 or 14, C.text, big)
	task.delay(big and 8 or 4, function() f:Destroy() end)
end
local function popup(title, text)
	local f = stroke(frame(gui, UDim2.fromOffset(320, 200), UDim2.fromScale(0.5, 0.5), C.bg, 16), C.violet, 0.2)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.ZIndex = 5
	label(f, title, UDim2.new(1, -30, 0, 24), UDim2.fromOffset(15, 12), 16, C.text, true)
	local s = scroller(f, UDim2.new(1, -30, 1, -96), UDim2.fromOffset(15, 44))
	label(s, text, UDim2.new(1, -6, 0, 0), UDim2.new(), 13, C.dim).AutomaticSize = Enum.AutomaticSize.Y
	button(f, "OK", UDim2.new(1, -30, 0, 34), UDim2.new(0, 15, 1, -44), C.violet, function() f:Destroy() end)
end

-- voo e noclip
local flyConn, flyParts, flySpeed, vertical = nil, {}, 60, 0
local function stopFly()
	if flyConn then flyConn:Disconnect() flyConn = nil end
	for _, o in ipairs(flyParts) do o:Destroy() end
	flyParts, vertical = {}, 0
	local h = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if h then h.PlatformStand = false end
end
local function startFly(speed)
	stopFly()
	local c = me.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	flySpeed = math.clamp(speed or 60, 5, 500)
	hum.PlatformStand = true
	local att = make("Attachment", {}, root)
	local lv = make("LinearVelocity", { Attachment0 = att, MaxForce = 1e9, RelativeTo = Enum.ActuatorRelativeTo.World, VectorVelocity = Vector3.zero }, root)
	local ao = make("AlignOrientation", { Attachment0 = att, Mode = Enum.OrientationAlignmentMode.OneAttachment, MaxTorque = 1e9, Responsiveness = 40 }, root)
	flyParts = { att, lv, ao }
	for i, v in ipairs({ { "▲", 1 }, { "▼", -1 } }) do
		local b = button(gui, v[1], UDim2.fromOffset(52, 52), UDim2.new(1, -200, 1, -190 + i * 60), C.violet, function() end)
		b.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then vertical = v[2] end
		end)
		b.InputEnded:Connect(function() vertical = 0 end)
		table.insert(flyParts, b)
	end
	flyConn = RunService.RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera.CFrame
		local move = hum.MoveDirection
		local flat = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z)
		local forward = flat.Magnitude > 0.01 and move:Dot(flat.Unit) or 0
		local up = vertical
		if not UIS:GetFocusedTextBox() then
			if UIS:IsKeyDown(Enum.KeyCode.E) then up = 1 elseif UIS:IsKeyDown(Enum.KeyCode.Q) then up = -1 end
		end
		lv.VectorVelocity = (move + Vector3.new(0, cam.LookVector.Y * forward + up, 0)) * flySpeed
		ao.CFrame = cam.Rotation
	end)
end
local noclipConn
local function noclip(on)
	if noclipConn then noclipConn:Disconnect() noclipConn = nil end
	if on then
		noclipConn = RunService.Stepped:Connect(function()
			if not me.Character then return end
			for _, p in ipairs(me.Character:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
		end)
	else
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if root then root.CanCollide = true end
	end
end
me.CharacterAdded:Connect(function() stopFly() noclip(false) end)

event.OnClientEvent:Connect(function(kind, a, b)
	if kind == "toast" then toast(a, b)
	elseif kind == "announce" then banner(a, b, true)
	elseif kind == "hint" then banner(a, b, false)
	elseif kind == "popup" then popup(a, b)
	elseif kind == "Fly" then
		if a then startFly(b) else stopFly() end
	elseif kind == "Noclip" then noclip(a)
	elseif kind == "view" then
		local c = (a or me).Character
		workspace.CurrentCamera.CameraSubject = c and c:FindFirstChildOfClass("Humanoid")
	elseif kind == "open" then
		current = a
		if not window.Visible then toggleWindow() else show(a) end
	elseif kind == "refresh" then
		info = data:InvokeServer("init") or info
		rankLabel.Text = info.rankName
		opener.Visible = info.rank > 0
		if info.rank == 0 then window.Visible = false stopFly() noclip(false) end
	end
end)
