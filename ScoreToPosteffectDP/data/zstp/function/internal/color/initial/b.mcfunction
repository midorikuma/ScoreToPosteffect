scoreboard players operation #work zstp-sent = @s zstp-b
execute if score @s zstp-b matches 16.. run function zstp:internal/color/initial/b/g1
execute if score #work zstp-sent matches 15.. run return run posteffect add @s zstp:c/3/0/f
execute if score #work zstp-sent matches 10.. run return run function zstp:internal/color/initial/b/g0/ra_e
execute if score #work zstp-sent matches 6.. run return run function zstp:internal/color/initial/b/g0/r6_9
execute if score #work zstp-sent matches 2.. run return run function zstp:internal/color/initial/b/g0/r2_5
execute if score #work zstp-sent matches 1.. run return run posteffect add @s zstp:c/3/0/1
return 0
