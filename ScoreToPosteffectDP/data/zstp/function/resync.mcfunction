execute unless entity @s[type=minecraft:player] run return 0
function zstp:internal/purge
function zstp:internal/purge_legacy
scoreboard players reset @s zstp-at
return run function stp:update
