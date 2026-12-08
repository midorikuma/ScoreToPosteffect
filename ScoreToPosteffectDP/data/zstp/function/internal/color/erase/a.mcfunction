scoreboard players operation #work zstp-sent = @s zstp-a
execute if score @s zstp-a matches 16.. run function zstp:internal/color/erase/a/g1
execute if score #work zstp-sent matches 15.. run return run posteffect remove @s zstp:c/3/2/f
execute if score #work zstp-sent matches 10.. run return run function zstp:internal/color/erase/a/g0/ra_e
execute if score #work zstp-sent matches 6.. run return run function zstp:internal/color/erase/a/g0/r6_9
execute if score #work zstp-sent matches 2.. run return run function zstp:internal/color/erase/a/g0/r2_5
execute if score #work zstp-sent matches 1.. run return run posteffect remove @s zstp:c/3/2/1
return 0
