local Players = game:GetService("Players")

return function(Admin)
	local Config = Admin.Config
	local state = Admin.State
	local whitelist, track = {}, {}
	state:SetAttribute("AntiSpeed", Config.AntiSpeed)
	state:SetAttribute("AntiFly", Config.AntiFly)
	state:SetAttribute("AntiSpam", Config.AntiSpam)
	state:SetAttribute("MinAge", Config.MinAccountAge)
	state:SetAttribute("Locked", false)
	state:SetAttribute("Whitelist", false)
	state:SetAttribute("Panic", false)

	-- decide se o jogador pode ficar no servidor
	function Admin.gate(p)
		local rank = Admin.rank(p)
		if rank >= 5 then return true end
		local why
		local ban = Admin.dsGet(Admin.BanStore, p.UserId)
		if ban and (ban.untilTime == -1 or ban.untilTime > os.time()) then
			why = "Banido | " .. ban.reason
		elseif state:GetAttribute("Shutdown") then
			why = "Servidor desligando"
		elseif rank < 2 and state:GetAttribute("Locked") then
			why = "Servidor trancado"
		elseif rank < 1 and state:GetAttribute("Whitelist") and not whitelist[string.lower(p.Name)] then
			why = "Servidor só para convidados"
		elseif rank < 1 and p.AccountAge < state:GetAttribute("MinAge") then
			why = "Conta nova demais para este servidor"
		end
		if why then
			p:Kick("Dahrl Admin | " .. why)
			Admin.log("SEGURANÇA", p.Name .. " bloqueado: " .. why)
			return false
		end
		return true
	end

	local function toggle(cmd, attr, desc)
		Admin.add(cmd, {}, 3, "Segurança", "<on|off>", desc, function(ctx)
			local v = string.lower(ctx.words[1] or "")
			if v ~= "on" and v ~= "off" then
				Admin.toast(ctx.player, "Use on ou off", "error")
				return false
			end
			state:SetAttribute(attr, v == "on")
			Admin.alert(ctx.player.Name .. " " .. (v == "on" and "ativou " or "desativou ") .. cmd)
		end)
	end
	toggle("antispeed", "AntiSpeed", "Detecta speed hack e teleporte")
	toggle("antifly", "AntiFly", "Detecta fly hack")
	toggle("antispam", "AntiSpam", "Silencia spam no chat")
	toggle("lock", "Locked", "Tranca o servidor")
	toggle("whitelist", "Whitelist", "Só convidados e admins entram")

	Admin.add("wladd", {}, 3, "Segurança", "<usuário>", "Adiciona convidado", function(ctx)
		if ctx.words[1] then whitelist[string.lower(ctx.words[1])] = true end
	end)
	Admin.add("wlremove", {}, 3, "Segurança", "<usuário>", "Remove convidado", function(ctx)
		if ctx.words[1] then whitelist[string.lower(ctx.words[1])] = nil end
	end)
	Admin.add("minage", {}, 3, "Segurança", "[dias]", "Idade mínima da conta", function(ctx)
		state:SetAttribute("MinAge", math.clamp(tonumber(ctx.words[1]) or 0, 0, 3650))
	end)
	local frozen = {}
	Admin.add("panic", {}, 4, "Segurança", "", "Tranca, congela e silencia não-admins", function(ctx)
		state:SetAttribute("Panic", true)
		state:SetAttribute("Locked", true)
		for _, p in ipairs(Players:GetPlayers()) do
			if Admin.rank(p) < 2 then
				local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if root then
					root.Anchored = true
					frozen[root] = true
				end
				Admin.mute(p, true)
			end
		end
		Admin.eventAll("announce", "Segurança", "Modo pânico ativado. Aguarde a equipe.")
	end)
	Admin.add("unpanic", {}, 4, "Segurança", "", "Encerra o modo pânico", function()
		state:SetAttribute("Panic", false)
		state:SetAttribute("Locked", false)
		for root in pairs(frozen) do root.Anchored = false end
		table.clear(frozen)
		for _, p in ipairs(Players:GetPlayers()) do Admin.mute(p, false) end
	end)

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude

	local function check(p, dt)
		local c = p.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local t = track[p]
		if not root or not hum or hum.Health <= 0 or Admin.rank(p) >= 2 or hum.SeatPart or root.Anchored
			or (p:GetAttribute("DahrlExempt") or 0) > os.clock()
			or p:GetAttribute("DahrlFly") or p:GetAttribute("DahrlNoclip") then
			track[p] = nil
			return
		end
		if not t or t.char ~= c then
			track[p] = { char = c, last = root.Position, safe = root.CFrame, strikes = 0, air = 0, age = 0 }
			return
		end
		t.age = t.age + dt
		local delta = root.Position - t.last
		t.last = root.Position
		if t.age < 3 then return end
		local flat = Vector3.new(delta.X, 0, delta.Z).Magnitude
		if state:GetAttribute("AntiSpeed") and flat > hum.WalkSpeed * dt * 1.8 + 10 then
			t.strikes = t.strikes + 1
		else
			t.strikes = math.max(0, t.strikes - 0.25)
		end
		params.FilterDescendantsInstances = { c }
		local grounded = workspace:Raycast(root.Position, Vector3.new(0, -12, 0), params)
		local climbing = hum:GetState() == Enum.HumanoidStateType.Climbing or hum:GetState() == Enum.HumanoidStateType.Swimming
		if grounded or climbing or delta.Y < -1 then
			t.air = 0
			if grounded and t.strikes == 0 then t.safe = root.CFrame end
		else
			t.air = t.air + dt
		end
		local flying = state:GetAttribute("AntiFly") and t.air > 4
		if t.strikes >= 3 or flying then
			Admin.alert(p.Name .. (flying and ": possível fly" or ": possível speed/teleporte"))
			c:PivotTo(t.safe)
			t.last = t.safe.Position
			t.strikes, t.air = 0, 0
		end
	end

	task.spawn(function()
		while true do
			local dt = task.wait(0.5)
			for _, p in ipairs(Players:GetPlayers()) do check(p, dt) end
		end
	end)
	Players.PlayerRemoving:Connect(function(p) track[p] = nil end)
end
