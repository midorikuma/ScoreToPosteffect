posteffect remove @s zstp:hide4
function zstp:internal/initial/bits
execute if score @s zstp-g matches 1.. run function zstp:internal/color/initial/g
execute if score @s zstp-r matches 1.. run function zstp:internal/color/initial/r
execute if score @s zstp-a matches 1.. run function zstp:internal/color/initial/a
execute if score @s zstp-b matches 1.. run function zstp:internal/color/initial/b
execute if score @s zstp-time matches 1.. run function zstp:internal/time/initial/bits
posteffect add @s minecraft:end_of_frame
posteffect add @s zstp:hide
execute store result score @s zstp-at run schedule function zstp:internal/expire 1t append
