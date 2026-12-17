-- Dahrl Admin | inspirado no HD Admin (ForeverHD). Código próprio.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local DSS = game:GetService("DataStoreService")
local TextService = game:GetService("TextService")

local Config = require(script.Config)

local Admin = { Config = Config, Commands = {}, List = {}, Logs = {}, Session = {}, Muted = {} }
Admin.RankNames = { [0] = "Jogador", [1] = "VIP", [2] = "Mod", [3] = "Admin", [4] = "Head Admin", [5] = "Dono" }

local old = RS:FindFirstChild("DahrlRemotes")
if old then old:Destroy() end
local remotes = Instance.new("Folder")
remotes.Name = "DahrlRemotes"
local function remote(class, name, parent)
	local r = Instance.new(class)
	r.Name = name
	r.Parent = parent
	return r
end
local runRemote = remote("RemoteEvent", "Run", remotes)
local eventRemote = remote("RemoteEvent", "Event", remotes)
local dataRemote = remote("RemoteFunction", "Data", remotes)
remotes.Parent = RS
Admin.State = remotes
-- isca: só um exploiter dispararia este remote
local bait = remote("RemoteEvent", "GiveAdmin", remotes)

local function store(name)
	local ok, ds = pcall(function() return DSS:GetDataStore(name) end)
	if ok then return ds end
	return nil
end
Admin.RankStore = store("DahrlRanks_v1")
Admin.BanStore = store("DahrlBans_v1")

function Admin.dsGet(ds, key)
	if not ds then return nil end
	local ok, v = pcall(function() return ds:GetAsync(tostring(key)) end)
	if ok then return v end
	return nil
end
function Admin.dsSet(ds, key, value)
	if not ds then return false end
	return (pcall(function()
		if value == nil then ds:RemoveAsync(tostring(key)) else ds:SetAsync(tostring(key), value) end
	end))
end

function Admin.event(plr, kind, ...)
	if plr and plr.Parent then eventRemote:FireClient(plr, kind, ...) end
end
function Admin.eventAll(kind, ...)
	eventRemote:FireAllClients(kind, ...)
end
function Admin.toast(plr, msg, style)
	Admin.event(plr, "toast", msg, style or "info")
end
function Admin.log(who, text)
	table.insert(Admin.Logs, 1, os.date("!%H:%M:%S") .. " UTC  " .. who .. ": " .. text)
	if #Admin.Logs > 200 then table.remove(Admin.Logs) end
end
function Admin.alert(text)
	Admin.log("SEGURANÇA", text)
	for _, p in ipairs(Players:GetPlayers()) do
		if Admin.rank(p) >= 2 then Admin.toast(p, "🛡️ " .. text, "warn") end
	end
end

-- texto escrito por jogador precisa passar pelo filtro do Roblox
function Admin.filter(text, fromId, toId)
	local ok, result = pcall(function()
		local r = TextService:FilterStringAsync(text, fromId)
		if toId then return r:GetNonChatStringForUserAsync(toId) end
		return r:GetNonChatStringForBroadcastAsync()
	end)
	if ok then return result end
	return "###"
end

local function baseRank(userId)
	if table.find(Config.Owners, userId) then return 5 end
	if game.CreatorType == Enum.CreatorType.User and userId == game.CreatorId then return 5 end
	if Config.StudioIsOwner and RunService:IsStudio() then return 5 end
	return Config.Users[userId] or 0
end

function Admin.rank(plr)
	return plr:GetAttribute("DahrlRank") or 0
end
function Admin.setRank(plr, rank, permanent)
	plr:SetAttribute("DahrlRank", rank)
	Admin.Session[plr.UserId] = rank
	if permanent then
		Admin.dsSet(Admin.RankStore, plr.UserId, rank > 0 and rank or nil)
	end
	Admin.event(plr, "refresh")
end

function Admin.add(name, aliases, rank, category, args, desc, fn, opts)
	local cmd = { name = name, rank = rank, category = category, args = args, desc = desc, fn = fn, opts = opts or {} }
	Admin.Commands[name] = cmd
	for _, a in ipairs(aliases) do Admin.Commands[a] = cmd end
	table.insert(Admin.List, cmd)
end

-- me, all, others, random, admins, nonadmins, friends, %time, nome, lista com vírgula
function Admin.targets(plr, query)
	local out, seen = {}, {}
	local function push(p)
		if not seen[p] then
			seen[p] = true
			table.insert(out, p)
		end
	end
	for token in string.gmatch(string.lower(query or "me"), "[^,]+") do
		local all = Players:GetPlayers()
		if token == "me" then
			push(plr)
		elseif token == "random" then
			push(all[math.random(#all)])
		else
			for _, p in ipairs(all) do
				local match = false
				if token == "all" then match = true
				elseif token == "others" then match = p ~= plr
				elseif token == "admins" then match = Admin.rank(p) >= 2
				elseif token == "nonadmins" then match = Admin.rank(p) < 2
				elseif token == "friends" then
					local ok, f = pcall(function() return plr:IsFriendsWith(p.UserId) end)
					match = ok and f
				elseif string.sub(token, 1, 1) == "%" then
					local team = string.sub(token, 2)
					match = p.Team ~= nil and string.sub(string.lower(p.Team.Name), 1, #team) == team
				else
					match = string.sub(string.lower(p.Name), 1, #token) == token
						or string.sub(string.lower(p.DisplayName), 1, #token) == token
				end
				if match then push(p) end
			end
		end
	end
	return out
end

local function runOne(plr, body)
	local words = string.split(body, " ")
	local name = string.lower(table.remove(words, 1) or "")
	local cmd = Admin.Commands[name]
	if not cmd then
		Admin.toast(plr, "Comando desconhecido: " .. name, "error")
		return
	end
	local myRank = Admin.rank(plr)
	if myRank < cmd.rank then
		Admin.toast(plr, "Requer cargo " .. Admin.RankNames[cmd.rank], "error")
		return
	end
	local ctx = { player = plr, rank = myRank, cmd = cmd }
	if string.sub(cmd.args, 1, 9) == "<jogador>" or string.sub(cmd.args, 1, 9) == "[jogador]" then
		local required = string.sub(cmd.args, 1, 1) == "<"
		local query = table.remove(words, 1)
		if required and not query then
			Admin.toast(plr, "Uso: " .. Config.Prefix .. cmd.name .. " " .. cmd.args, "error")
			return
		end
		ctx.targets = {}
		for _, t in ipairs(Admin.targets(plr, query)) do
			local r = Admin.rank(t)
			local allowed = t == plr or r < myRank or (not cmd.opts.strict and r == myRank)
			if cmd.opts.strict and t == plr then allowed = false end
			if allowed then table.insert(ctx.targets, t) end
		end
		if #ctx.targets == 0 then
			Admin.toast(plr, "Nenhum jogador válido (ou o cargo dele é alto demais)", "error")
			return
		end
	end
	ctx.words = words
	ctx.text = table.concat(words, " ")
	local ok, err = pcall(cmd.fn, ctx)
	if ok then
		Admin.log(plr.Name, Config.Prefix .. body)
		if err ~= false then Admin.toast(plr, "✓ " .. cmd.name, "success") end
	else
		warn("[Dahrl Admin] " .. cmd.name .. ": " .. tostring(err))
		Admin.toast(plr, "Erro ao executar " .. cmd.name, "error")
	end
end

local rate = {}
local function limited(plr, max, window, key)
	local k = plr.UserId .. key
	local now = os.clock()
	local r = rate[k]
	if not r or now - r.t > window then
		r = { t = now, n = 0 }
		rate[k] = r
	end
	r.n = r.n + 1
	return r.n > max, r.n
end
Admin.limited = limited

function Admin.run(plr, message)
	if string.sub(message, 1, #Config.Prefix) ~= Config.Prefix then return end
	if limited(plr, 15, 5, "cmd") and Admin.rank(plr) < 5 then
		Admin.toast(plr, "Calma! Muitos comandos.", "warn")
		return
	end
	-- vários comandos: ";ff me ;speed me 40"
	local parts = string.split(message, " " .. Config.Prefix)
	parts[1] = string.sub(parts[1], #Config.Prefix + 1)
	for i = 1, math.min(#parts, 5) do
		runOne(plr, parts[i])
	end
end

require(script.Commands)(Admin)
require(script.Security)(Admin)

runRemote.OnServerEvent:Connect(function(plr, message)
	local flood, n = limited(plr, 40, 5, "remote")
	if flood then
		if n == 41 and Admin.rank(plr) < 5 then
			Admin.alert(plr.Name .. " expulso por flood de remote")
			plr:Kick("Dahrl Admin: flood detectado")
		end
		return
	end
	if type(message) ~= "string" or #message > 300 then return end
	if Admin.rank(plr) < 1 and message ~= Config.Prefix .. "cmds" then return end
	Admin.run(plr, message)
end)

bait.OnServerEvent:Connect(function(plr)
	Admin.alert(plr.Name .. " usou o remote isca (exploit)")
	plr:Kick("Dahrl Admin: exploit detectado")
end)

dataRemote.OnServerInvoke = function(plr, what)
	if limited(plr, 20, 5, "data") then return nil end
	local rank = Admin.rank(plr)
	if what == "logs" then
		if rank >= 2 then return Admin.Logs end
		return {}
	end
	local list = {}
	for _, c in ipairs(Admin.List) do
		if rank >= c.rank then
			table.insert(list, { name = c.name, args = c.args, desc = c.desc, category = c.category, rank = c.rank })
		end
	end
	return { rank = rank, rankName = Admin.RankNames[rank], prefix = Config.Prefix, icon = Config.IconId, commands = list }
end

local function onPlayer(plr)
	local rank = baseRank(plr.UserId)
	local saved = Admin.Session[plr.UserId] or Admin.dsGet(Admin.RankStore, plr.UserId)
	if type(saved) == "number" then rank = math.max(rank, saved) end
	plr:SetAttribute("DahrlRank", rank)
	if not Admin.gate(plr) then return end

	plr.Chatted:Connect(function(msg)
		if Admin.State:GetAttribute("AntiSpam") and Admin.rank(plr) < 2 and limited(plr, 6, 5, "chat") then
			Admin.mute(plr, true)
			Admin.alert(plr.Name .. " silenciado 30s por spam")
			task.delay(30, function() if plr.Parent then Admin.mute(plr, false) end end)
		end
		if Admin.rank(plr) >= 1 then Admin.run(plr, msg) end
	end)

	local function onGui(gui)
		local holder = Instance.new("ScreenGui")
		holder.Name = "DahrlAdminGui"
		holder.ResetOnSpawn = false
		holder.DisplayOrder = 50
		holder.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		script.Client:Clone().Parent = holder
		holder.Parent = gui
	end
	task.spawn(function()
		local gui = plr:WaitForChild("PlayerGui", 30)
		if gui and not gui:FindFirstChild("DahrlAdminGui") then
			onGui(gui)
			if rank >= 1 then
				task.wait(3)
				Admin.toast(plr, "Dahrl Admin ativo. Cargo: " .. Admin.RankNames[rank], "success")
			end
		end
	end)
end

Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayer, p) end
