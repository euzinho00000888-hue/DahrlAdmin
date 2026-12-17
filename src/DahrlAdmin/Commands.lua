local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local SS = game:GetService("ServerStorage")
local TeleportService = game:GetService("TeleportService")
local TextChatService = game:GetService("TextChatService")

return function(Admin)
	local add = Admin.add
	local back, jails, warnings, spawnedTools = {}, {}, {}, {}

	local folder = workspace:FindFirstChild("DahrlObjects") or Instance.new("Folder")
	folder.Name = "DahrlObjects"
	folder.Parent = workspace

	local function parts(plr)
		local c = plr.Character
		if not c then return end
		return c, c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart")
	end
	local function each(name, aliases, rank, cat, args, desc, fn, opts)
		add(name, aliases, rank, cat, args, desc, function(ctx)
			for _, t in ipairs(ctx.targets) do
				local c, h, r = parts(t)
				if c and h and r then fn(t, c, h, r, ctx) end
			end
		end, opts)
	end
	local function num(ctx, default, min, max)
		return math.clamp(tonumber(ctx.words[1]) or default, min, max)
	end
	local function teleport(t, cf)
		local c, _, r = parts(t)
		if c and r then
			back[t] = r.CFrame
			t:SetAttribute("DahrlExempt", os.clock() + 4)
			c:PivotTo(cf)
		end
	end
	local function clearClass(c, class)
		for _, d in ipairs(c:GetDescendants()) do
			if d:IsA(class) and string.sub(d.Name, 1, 5) == "Dahrl" then d:Destroy() end
		end
	end
	local function effect(on, off, class, label)
		each(on, {}, 2, "Efeitos", "[jogador]", "Adiciona " .. label, function(_, c, _, r)
			clearClass(c, class)
			local e = Instance.new(class)
			e.Name = "Dahrl" .. class
			e.Parent = class == "ForceField" and c or r
		end)
		each(off, {}, 2, "Efeitos", "[jogador]", "Remove " .. label, function(_, c)
			clearClass(c, class)
		end)
	end

	-- PERSONAGEM
	each("kill", {}, 2, "Personagem", "<jogador>", "Mata", function(_, _, h) h.Health = 0 end)
	each("heal", {}, 2, "Personagem", "[jogador]", "Cura totalmente", function(_, _, h) h.Health = h.MaxHealth end)
	each("damage", { "dmg" }, 2, "Personagem", "<jogador> [valor]", "Causa dano", function(_, _, h, _, ctx) h.Health = h.Health - num(ctx, 25, 0, 1e9) end)
	each("health", {}, 3, "Personagem", "<jogador> [valor]", "Define a vida", function(_, _, h, _, ctx)
		h.MaxHealth = num(ctx, 100, 1, 1e9)
		h.Health = h.MaxHealth
	end)
	each("god", {}, 3, "Personagem", "[jogador]", "Vida infinita", function(t, _, h)
		t:SetAttribute("DahrlGod", true)
		h.MaxHealth = math.huge
		h.Health = math.huge
	end)
	each("ungod", {}, 3, "Personagem", "[jogador]", "Remove god", function(t, _, h)
		t:SetAttribute("DahrlGod", nil)
		h.MaxHealth = 100
		h.Health = 100
	end)
	each("speed", { "ws" }, 2, "Personagem", "[jogador] [valor]", "Velocidade", function(_, _, h, _, ctx) h.WalkSpeed = num(ctx, 16, 0, 500) end)
	each("jumppower", { "jp" }, 2, "Personagem", "[jogador] [valor]", "Força do pulo", function(_, _, h, _, ctx)
		h.UseJumpPower = true
		h.JumpPower = num(ctx, 50, 0, 1000)
	end)
	each("jump", {}, 2, "Personagem", "[jogador]", "Faz pular", function(_, _, h) h.Jump = true end)
	each("sit", {}, 2, "Personagem", "[jogador]", "Faz sentar", function(_, _, h) h.Sit = true end)
	each("trip", { "stun" }, 2, "Personagem", "<jogador>", "Derruba", function(_, _, h) h.PlatformStand = true task.delay(3, function() h.PlatformStand = false end) end)
	each("freeze", {}, 2, "Personagem", "<jogador>", "Congela", function(_, _, _, r) r.Anchored = true end)
	each("thaw", { "unfreeze" }, 2, "Personagem", "[jogador]", "Descongela", function(_, _, _, r) r.Anchored = false end)
	local function setVisible(c, visible)
		for _, d in ipairs(c:GetDescendants()) do
			if (d:IsA("BasePart") and d.Name ~= "HumanoidRootPart") or d:IsA("Decal") then
				if visible then
					d.Transparency = d:GetAttribute("DahrlT") or d.Transparency
				else
					if d:GetAttribute("DahrlT") == nil then d:SetAttribute("DahrlT", d.Transparency) end
					d.Transparency = 1
				end
			end
		end
	end
	each("invisible", { "invis", "vanish" }, 2, "Personagem", "[jogador]", "Fica invisível", function(_, c) setVisible(c, false) end)
	each("visible", { "vis" }, 2, "Personagem", "[jogador]", "Fica visível", function(_, c) setVisible(c, true) end)
	each("size", {}, 3, "Personagem", "<jogador> [0.2-10]", "Tamanho do corpo", function(_, c, _, _, ctx) c:ScaleTo(num(ctx, 1, 0.2, 10)) end)
	each("bighead", {}, 2, "Personagem", "[jogador] [escala]", "Cabeça grande", function(_, _, h, _, ctx)
		local v = h:FindFirstChild("HeadScale")
		if v then v.Value = num(ctx, 2.5, 0.2, 8) end
	end)
	each("char", {}, 3, "Personagem", "<jogador> <usuário>", "Copia o avatar de um usuário", function(_, _, h, _, ctx)
		local id = Players:GetUserIdFromNameAsync(ctx.words[1])
		h:ApplyDescription(Players:GetHumanoidDescriptionFromUserId(id))
	end)
	each("unchar", {}, 3, "Personagem", "[jogador]", "Restaura o avatar", function(t, _, h)
		h:ApplyDescription(Players:GetHumanoidDescriptionFromUserId(t.UserId))
	end)
	add("respawn", { "re" }, 2, "Personagem", "[jogador]", "Renasce", function(ctx)
		for _, t in ipairs(ctx.targets) do task.spawn(function() t:LoadCharacter() end) end
	end)
	add("refresh", { "ref" }, 1, "Personagem", "[jogador]", "Renasce no mesmo lugar", function(ctx)
		for _, t in ipairs(ctx.targets) do
			task.spawn(function()
				local _, _, r = parts(t)
				local cf = r and r.CFrame
				t:LoadCharacter()
				task.wait(0.2)
				if cf then teleport(t, cf) end
			end)
		end
	end)

	-- EFEITOS
	effect("ff", "unff", "ForceField", "campo de força")
	effect("fire", "unfire", "Fire", "fogo")
	effect("smoke", "unsmoke", "Smoke", "fumaça")
	effect("sparkles", "unsparkles", "Sparkles", "brilhos")
	effect("light", "unlight", "PointLight", "luz")
	each("explode", { "boom" }, 2, "Efeitos", "<jogador>", "Explode", function(_, _, h, r)
		local e = Instance.new("Explosion")
		e.BlastPressure = 0
		e.DestroyJointRadiusPercent = 0
		e.Position = r.Position
		e.Parent = folder
		h.Health = 0
	end)
	each("fling", {}, 3, "Efeitos", "<jogador>", "Arremessa", function(t, _, h, r)
		t:SetAttribute("DahrlExempt", os.clock() + 6)
		h.Sit = true
		r.AssemblyLinearVelocity = Vector3.new(math.random(-150, 150), 200, math.random(-150, 150))
	end)
	each("spin", {}, 2, "Efeitos", "<jogador> [velocidade]", "Gira", function(_, c, _, r, ctx)
		clearClass(c, "BodyAngularVelocity")
		local b = Instance.new("BodyAngularVelocity")
		b.Name = "DahrlSpin"
		b.MaxTorque = Vector3.new(0, 1e9, 0)
		b.AngularVelocity = Vector3.new(0, num(ctx, 20, 1, 200), 0)
		b.Parent = r
	end)
	each("unspin", {}, 2, "Efeitos", "[jogador]", "Para de girar", function(_, c) clearClass(c, "BodyAngularVelocity") end)
	each("paint", { "color" }, 2, "Efeitos", "<jogador> [BrickColor]", "Pinta o corpo", function(_, c, _, _, ctx)
		local color = BrickColor.new(ctx.text ~= "" and ctx.text or "Bright violet").Color
		for _, d in ipairs(c:GetDescendants()) do
			if d:IsA("BasePart") then d.Color = color end
		end
	end)
	each("neon", {}, 2, "Efeitos", "[jogador]", "Corpo neon", function(_, c)
		for _, d in ipairs(c:GetDescendants()) do
			if d:IsA("BasePart") then d.Material = Enum.Material.Neon end
		end
	end)
	each("name", {}, 3, "Efeitos", "<jogador> <texto>", "Muda o nome exibido", function(t, _, h, _, ctx)
		h.DisplayName = Admin.filter(ctx.text, ctx.player.UserId)
	end)
	each("unname", {}, 3, "Efeitos", "[jogador]", "Restaura o nome", function(t, _, h) h.DisplayName = t.DisplayName end)

	-- MOVIMENTO
	local function movement(name, kind, value, rank, desc)
		add(name, {}, rank, "Movimento", "[jogador] [velocidade]", desc, function(ctx)
			for _, t in ipairs(ctx.targets) do
				t:SetAttribute("Dahrl" .. kind, value or nil)
				Admin.event(t, kind, value, tonumber(ctx.words[1]))
			end
		end)
	end
	movement("fly", "Fly", true, 2, "Voar (funciona no celular)")
	movement("unfly", "Fly", false, 2, "Para de voar")
	movement("noclip", "Noclip", true, 3, "Atravessa paredes")
	movement("clip", "Noclip", false, 3, "Volta a colidir")

	-- TELEPORTE
	add("to", {}, 2, "Teleporte", "<jogador>", "Vai até o jogador", function(ctx)
		local _, _, r = parts(ctx.targets[1])
		if r then teleport(ctx.player, r.CFrame * CFrame.new(0, 0, 4)) end
	end)
	add("bring", {}, 2, "Teleporte", "<jogador>", "Traz até você", function(ctx)
		local _, _, r = parts(ctx.player)
		for i, t in ipairs(ctx.targets) do
			if r then teleport(t, r.CFrame * CFrame.new((i - 1) * 3, 0, -5)) end
		end
	end)
	add("tp", {}, 2, "Teleporte", "<jogador> <destino>", "Teleporta um até outro", function(ctx)
		local dest = Admin.targets(ctx.player, ctx.words[1])[1]
		local _, _, r = parts(dest or ctx.player)
		for _, t in ipairs(ctx.targets) do if r then teleport(t, r.CFrame * CFrame.new(0, 0, 4)) end end
	end)
	add("back", {}, 2, "Teleporte", "[jogador]", "Volta à posição anterior", function(ctx)
		for _, t in ipairs(ctx.targets) do if back[t] then teleport(t, back[t]) end end
	end)

	-- FERRAMENTAS
	add("give", {}, 3, "Ferramentas", "<jogador> <item>", "Dá uma ferramenta do ServerStorage", function(ctx)
		local q = string.lower(ctx.text)
		for _, tool in ipairs(SS:GetDescendants()) do
			if q ~= "" and tool:IsA("Tool") and string.sub(string.lower(tool.Name), 1, #q) == q then
				for _, t in ipairs(ctx.targets) do tool:Clone().Parent = t:FindFirstChildOfClass("Backpack") end
				return
			end
		end
		Admin.toast(ctx.player, "Ferramenta não encontrada no ServerStorage", "error")
		return false
	end)
	add("removetools", { "rtools" }, 2, "Ferramentas", "<jogador>", "Remove ferramentas", function(ctx)
		for _, t in ipairs(ctx.targets) do
			local bag = t:FindFirstChildOfClass("Backpack")
			if bag then bag:ClearAllChildren() end
			local _, h = parts(t)
			if h then
				h:UnequipTools()
				if bag then bag:ClearAllChildren() end
			end
		end
	end)

	-- MODERAÇÃO
	local strict = { strict = true }
	function Admin.mute(plr, muted)
		Admin.Muted[plr.UserId] = muted or nil
		local channels = TextChatService:FindFirstChild("TextChannels")
		if not channels then return end
		for _, ch in ipairs(channels:GetChildren()) do
			local source = ch:FindFirstChild(plr.Name)
			if source and source:IsA("TextSource") then source.CanSend = not muted end
		end
	end
	local function reason(ctx, from)
		local r = table.concat(ctx.words, " ", from or 1)
		if r == "" then return "Sem motivo informado" end
		return Admin.filter(r, ctx.player.UserId)
	end
	add("kick", {}, 2, "Moderação", "<jogador> [motivo]", "Expulsa", function(ctx)
		local why = reason(ctx)
		for _, t in ipairs(ctx.targets) do t:Kick("Dahrl Admin | " .. why) end
	end, strict)
	add("mute", {}, 2, "Moderação", "<jogador>", "Silencia no chat", function(ctx)
		for _, t in ipairs(ctx.targets) do Admin.mute(t, true) end
	end, strict)
	add("unmute", {}, 2, "Moderação", "<jogador>", "Remove o silêncio", function(ctx)
		for _, t in ipairs(ctx.targets) do Admin.mute(t, false) end
	end, strict)
	add("warn", {}, 2, "Moderação", "<jogador> [motivo]", "Aviso (3 = expulsão)", function(ctx)
		local why = reason(ctx)
		for _, t in ipairs(ctx.targets) do
			warnings[t.UserId] = (warnings[t.UserId] or 0) + 1
			Admin.event(t, "popup", "Aviso " .. warnings[t.UserId] .. "/3", why)
			if warnings[t.UserId] >= 3 then t:Kick("Dahrl Admin | 3 avisos") end
		end
	end, strict)
	add("warnings", {}, 2, "Moderação", "<jogador>", "Mostra os avisos", function(ctx)
		for _, t in ipairs(ctx.targets) do Admin.toast(ctx.player, t.Name .. ": " .. (warnings[t.UserId] or 0) .. " aviso(s)") end
		return false
	end)
	add("clearwarnings", {}, 3, "Moderação", "<jogador>", "Zera os avisos", function(ctx)
		for _, t in ipairs(ctx.targets) do warnings[t.UserId] = nil end
	end)
	local function removeJail(id)
		if jails[id] then
			jails[id].model:Destroy()
			jails[id] = nil
		end
	end
	each("jail", {}, 2, "Moderação", "<jogador>", "Prende numa cela", function(t, _, _, r)
		removeJail(t.UserId)
		local model = Instance.new("Model")
		model.Name = "Cela_" .. t.Name
		local cf = CFrame.new(r.Position)
		local function wall(offset, size)
			local p = Instance.new("Part")
			p.Anchored = true
			p.Size = size
			p.CFrame = cf * CFrame.new(offset)
			p.Material = Enum.Material.ForceField
			p.Color = Color3.fromRGB(139, 92, 246)
			p.Parent = model
		end
		wall(Vector3.new(0, -3.5, 0), Vector3.new(9, 1, 9))
		wall(Vector3.new(0, 5.5, 0), Vector3.new(9, 1, 9))
		wall(Vector3.new(4.5, 1, 0), Vector3.new(1, 9, 9))
		wall(Vector3.new(-4.5, 1, 0), Vector3.new(1, 9, 9))
		wall(Vector3.new(0, 1, 4.5), Vector3.new(9, 9, 1))
		wall(Vector3.new(0, 1, -4.5), Vector3.new(9, 9, 1))
		model.Parent = folder
		jails[t.UserId] = { model = model, cf = cf }
	end, strict)
	add("unjail", {}, 2, "Moderação", "<jogador>", "Solta da cela", function(ctx)
		for _, t in ipairs(ctx.targets) do removeJail(t.UserId) end
	end)
	task.spawn(function()
		while task.wait(1) do
			for id, j in pairs(jails) do
				local p = Players:GetPlayerByUserId(id)
				local _, _, r = parts(p or { Character = nil })
				if r and (r.Position - j.cf.Position).Magnitude > 7 then teleport(p, j.cf) end
			end
		end
	end)

	local units = { m = 60, h = 3600, d = 86400, w = 604800 }
	local function userId(name)
		local p = Players:FindFirstChild(name)
		if p then return p.UserId end
		local ok, id = pcall(function() return Players:GetUserIdFromNameAsync(name) end)
		return ok and id or tonumber(name)
	end
	add("ban", {}, 3, "Moderação", "<usuário> [10m|2h|7d|perm] [motivo]", "Bane (mesmo offline)", function(ctx)
		local name = ctx.words[1]
		local found = name and Admin.targets(ctx.player, name)
		if found and #found == 1 then name = found[1].Name end
		local id = name and userId(name)
		if not id then Admin.toast(ctx.player, "Usuário não encontrado", "error") return false end
		local online = Players:GetPlayerByUserId(id)
		local targetRank = online and Admin.rank(online) or Admin.dsGet(Admin.RankStore, id) or Admin.Config.Users[id] or 0
		if id == ctx.player.UserId or targetRank >= ctx.rank or (game.CreatorType == Enum.CreatorType.User and id == game.CreatorId) then
			Admin.toast(ctx.player, "Você não pode banir esse usuário", "error")
			return false
		end
		local n, u = string.match(ctx.words[2] or "", "^(%d+)([mhdw])$")
		local duration = n and tonumber(n) * units[u] or -1
		local why = reason(ctx, (n or ctx.words[2] == "perm") and 3 or 2)
		local saved = Admin.dsSet(Admin.BanStore, id, { untilTime = duration > 0 and os.time() + duration or -1, reason = why })
		local official = pcall(function()
			Players:BanAsync({ UserIds = { id }, Duration = duration, DisplayReason = why, PrivateReason = "Dahrl Admin por " .. ctx.player.Name, ApplyToUniverse = true })
		end)
		if online then online:Kick("Banido | " .. why) end
		if not saved and not official then
			Admin.toast(ctx.player, "Expulso, mas o ban não foi salvo (ative o acesso a API)", "warn")
			return false
		end
	end)
	add("unban", {}, 3, "Moderação", "<usuário>", "Remove o ban", function(ctx)
		local id = ctx.words[1] and userId(ctx.words[1])
		if not id then return false end
		Admin.dsSet(Admin.BanStore, id, nil)
		pcall(function() Players:UnbanAsync({ UserIds = { id }, ApplyToUniverse = true }) end)
	end)

	-- CARGOS
	local rankIds = { jogador = 0, vip = 1, mod = 2, admin = 3, headadmin = 4 }
	local function rankCommand(name, permanent, desc)
		add(name, {}, 4, "Cargos", "<jogador> <vip|mod|admin|headadmin>", desc, function(ctx)
			local r = rankIds[string.lower(ctx.words[1] or "")] or tonumber(ctx.words[1])
			if not r or r % 1 ~= 0 or r < 0 or r >= ctx.rank or r > 4 then
				Admin.toast(ctx.player, "Cargo inválido ou acima do permitido", "error")
				return false
			end
			for _, t in ipairs(ctx.targets) do
				Admin.setRank(t, r, permanent)
				Admin.toast(t, "Seu cargo agora é " .. Admin.RankNames[r], "success")
			end
		end, strict)
	end
	rankCommand("rank", false, "Cargo só neste servidor")
	rankCommand("permrank", true, "Cargo permanente")
	add("unrank", {}, 4, "Cargos", "<jogador>", "Remove o cargo", function(ctx)
		for _, t in ipairs(ctx.targets) do Admin.setRank(t, 0, true) end
	end, strict)
	add("admins", {}, 1, "Cargos", "", "Lista admins online", function(ctx)
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if Admin.rank(p) > 0 then table.insert(list, p.Name .. " (" .. Admin.RankNames[Admin.rank(p)] .. ")") end
		end
		Admin.event(ctx.player, "popup", "Admins online", table.concat(list, "\n"))
		return false
	end)

	-- SERVIDOR
	local function message(name, aliases, kind, rank, desc)
		add(name, aliases, rank, "Servidor", "<texto>", desc, function(ctx)
			if ctx.text == "" then return false end
			Admin.eventAll(kind, ctx.player.DisplayName, Admin.filter(ctx.text, ctx.player.UserId))
		end)
	end
	message("announce", { "m" }, "announce", 3, "Anúncio grande")
	message("hint", { "h" }, "hint", 2, "Aviso no topo")
	add("pm", {}, 2, "Servidor", "<jogador> <texto>", "Mensagem privada", function(ctx)
		for _, t in ipairs(ctx.targets) do
			Admin.event(t, "popup", "Mensagem de " .. ctx.player.DisplayName, Admin.filter(ctx.text, ctx.player.UserId, t.UserId))
		end
	end)
	add("countdown", {}, 3, "Servidor", "[segundos]", "Contagem regressiva", function(ctx)
		for i = math.floor(num(ctx, 10, 1, 60)), 0, -1 do
			task.delay(math.floor(num(ctx, 10, 1, 60)) - i, function()
				Admin.eventAll("hint", "Contagem", i == 0 and "JÁ!" or tostring(i))
			end)
		end
	end)

	local props = { "ClockTime", "Brightness", "FogEnd", "FogStart", "FogColor", "Ambient", "OutdoorAmbient" }
	local defaults, gravity = {}, workspace.Gravity
	for _, p in ipairs(props) do defaults[p] = Lighting[p] end
	local function world(name, args, desc, fn)
		add(name, {}, 3, "Mundo", args, desc, fn)
	end
	world("time", "[0-24]", "Hora do dia", function(ctx) Lighting.ClockTime = num(ctx, 14, 0, 24) end)
	world("day", "", "De dia", function() Lighting.ClockTime = 14 end)
	world("night", "", "De noite", function() Lighting.ClockTime = 0 end)
	world("brightness", "[valor]", "Brilho", function(ctx) Lighting.Brightness = num(ctx, 2, 0, 10) end)
	world("fog", "[distância]", "Névoa", function(ctx) Lighting.FogStart = 0 Lighting.FogEnd = num(ctx, 100, 10, 100000) end)
	world("disco", "", "Luzes coloridas por 15s", function()
		task.spawn(function()
			for _ = 1, 30 do
				Lighting.Ambient = Color3.fromHSV(math.random(), 1, 1)
				Lighting.OutdoorAmbient = Lighting.Ambient
				task.wait(0.5)
			end
			Lighting.Ambient = defaults.Ambient
			Lighting.OutdoorAmbient = defaults.OutdoorAmbient
		end)
	end)
	world("gravity", "[valor]", "Gravidade", function(ctx) workspace.Gravity = num(ctx, gravity, 0, 1000) end)
	world("resetworld", "", "Restaura luz e gravidade", function()
		for _, p in ipairs(props) do Lighting[p] = defaults[p] end
		workspace.Gravity = gravity
	end)
	world("clear", "", "Remove celas e objetos do admin", function()
		folder:ClearAllChildren()
		table.clear(jails)
	end)
	add("shutdown", {}, 4, "Servidor", "[motivo]", "Desliga o servidor", function(ctx)
		local why = reason(ctx)
		Admin.State:SetAttribute("Shutdown", true)
		for _, p in ipairs(Players:GetPlayers()) do p:Kick("Servidor desligado | " .. why) end
	end)
	add("rejoin", { "rj" }, 0, "Utilidades", "", "Reentra no jogo", function(ctx)
		TeleportService:TeleportAsync(game.PlaceId, { ctx.player })
	end)

	-- UTILIDADES
	add("cmds", { "commands", "menu" }, 0, "Utilidades", "", "Abre o painel", function(ctx)
		Admin.event(ctx.player, "open", "Comandos")
		return false
	end)
	add("logs", {}, 2, "Utilidades", "", "Abre os registros", function(ctx)
		Admin.event(ctx.player, "open", "Logs")
		return false
	end)
	add("view", { "watch" }, 2, "Utilidades", "<jogador>", "Observa um jogador", function(ctx)
		Admin.event(ctx.player, "view", ctx.targets[1])
	end)
	add("unview", {}, 2, "Utilidades", "", "Para de observar", function(ctx) Admin.event(ctx.player, "view", nil) end)
	add("info", {}, 2, "Utilidades", "<jogador>", "Dados do jogador", function(ctx)
		local t = ctx.targets[1]
		Admin.event(ctx.player, "popup", t.DisplayName .. " (@" .. t.Name .. ")",
			"UserId: " .. t.UserId .. "\nIdade da conta: " .. t.AccountAge .. " dias\nCargo: " .. Admin.RankNames[Admin.rank(t)])
		return false
	end)
	add("serverinfo", {}, 1, "Utilidades", "", "Dados do servidor", function(ctx)
		Admin.event(ctx.player, "popup", "Servidor",
			"Jogadores: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers .. "\nAtivo há " .. math.floor(workspace.DistributedGameTime / 60) .. " min\nJobId: " .. game.JobId)
		return false
	end)

	Players.PlayerAdded:Connect(function(p)
		p.CharacterAdded:Connect(function()
			task.wait(0.5)
			if Admin.Muted[p.UserId] then Admin.mute(p, true) end
		end)
	end)
	Players.PlayerRemoving:Connect(function(p) back[p] = nil end)
end
