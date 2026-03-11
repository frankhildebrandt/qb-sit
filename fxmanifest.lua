fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'SK Official'
description 'qb-sit Made by SK Official'
version '1.0.0'

client_scripts {
	'config.lua',
	'list.lua',
	'client.lua'
}

escrow_ignore {
	'config.lua',
	'list.lua',
	'client.lua'
}

dependencies {
	'/server:5181'
}

dependency '/assetpacks'