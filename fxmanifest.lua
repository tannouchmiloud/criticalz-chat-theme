
fx_version 'cerulean'
game 'gta5'
author 'Bullworth'
description 'SAMP-style chat theme - timestamps, scroll, transparent background'
version '1.0.0'

-- FiveM native chat theme registration
chat_theme 'samp'
chat_theme_extra '{"styleSheet":"theme.css","script":"theme.js","msgTemplates":{"default":"{0}: {1}","defaultAlt":"{0}"}}'

files {
  'theme.css',
  'theme.js',
}

client_script 'cl_config.lua'

server_script 'sv_theme.lua'
