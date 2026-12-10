scoreboard players reset @s zstp-at
execute unless score @s zstp-sent matches ..2147483647 run return run function zstp:internal/release_clear
function zstp:internal/erase/bits
execute if score @s zstp-g matches 1.. run function zstp:internal/color/erase/g
execute if score @s zstp-r matches 1.. run function zstp:internal/color/erase/r
execute if score @s zstp-a matches 1.. run function zstp:internal/color/erase/a
execute if score @s zstp-b matches 1.. run function zstp:internal/color/erase/b
posteffect remove @s zstp:hide
posteffect remove @s minecraft:end_of_frame
posteffect add @s zstp:hide4
execute unless score @s zstp-time matches 1.. run return 0
return run function zstp:internal/time/erase/bits
