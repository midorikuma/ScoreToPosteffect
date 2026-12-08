scoreboard players set #work zstp-sent -1
scoreboard players operation #work zstp-sent -= @s zstp-sent
execute if score #work zstp-sent matches 128.. run function zstp:internal/erase/direct/upper
execute if score #work zstp-sent matches 8.. run function zstp:internal/erase/direct/g1
scoreboard players operation #work zstp-sent %= #m3 zstp-sent
execute if score #work zstp-sent matches ..2 run return run function zstp:internal/erase/direct/initn/r0_2
execute if score #work zstp-sent matches ..4 run return run function zstp:internal/erase/direct/initn/r3_4
execute if score #work zstp-sent matches ..5 run return run posteffect remove @s zstp:i2/b
execute if score #work zstp-sent matches ..6 run return run posteffect remove @s zstp:i2/d
return run posteffect remove @s zstp:i2/f
