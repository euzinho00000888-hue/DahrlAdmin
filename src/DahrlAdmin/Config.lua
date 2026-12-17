-- Dahrl Admin - configurações
return {
	Prefix = ";",
	IconId = 0,            -- ID do adesivo (Decal) do ícone, depois de enviar no Creator Hub
	StudioIsOwner = true,  -- quem testar no Studio vira Dono
	Owners = {},           -- UserIds extras com cargo Dono. Ex: {123456}
	-- cargos fixos: [UserId] = 1 VIP, 2 Mod, 3 Admin, 4 Head Admin
	Users = {},
	-- segurança ao iniciar o servidor
	AntiSpeed = true,
	AntiFly = true,
	AntiSpam = true,
	MinAccountAge = 0,     -- dias
}
