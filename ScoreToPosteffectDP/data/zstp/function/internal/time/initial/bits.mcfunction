scoreboard players operation #work zstp-sent = @s zstp-time
execute if score @s zstp-time matches 4096.. run function zstp:internal/time/initial/g3
execute if score #work zstp-sent matches 256.. run function zstp:internal/time/initial/g2
execute if score #work zstp-sent matches 256.. run scoreboard players operation #work zstp-sent %= #m8 zstp-sent
execute if score #work zstp-sent matches 16.. run function zstp:internal/time/initial/g1
execute if score #work zstp-sent matches 16.. run scoreboard players operation #work zstp-sent %= #m4 zstp-sent
execute if score #work zstp-sent matches ..4 run return run function zstp:internal/time/initial/initp/r0_4
execute if score #work zstp-sent matches ..8 run return run function zstp:internal/time/initial/initp/r5_8
execute if score #work zstp-sent matches ..12 run return run function zstp:internal/time/initial/initp/r9_c
execute if score #work zstp-sent matches ..13 run return run posteffect add @s zstp:t/i/d
execute if score #work zstp-sent matches ..14 run return run posteffect add @s zstp:t/i/e
return run posteffect add @s zstp:t/i/f
