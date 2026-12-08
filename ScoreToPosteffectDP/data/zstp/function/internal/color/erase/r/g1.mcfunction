scoreboard players operation #work zstp-sent %= #m4 zstp-sent
execute if score @s zstp-r matches 176.. run return run function zstp:internal/color/erase/r/g1/rb_f
execute if score @s zstp-r matches 112.. run return run function zstp:internal/color/erase/r/g1/r7_a
execute if score @s zstp-r matches 64.. run return run function zstp:internal/color/erase/r/g1/r4_6
execute if score @s zstp-r matches 48.. run return run posteffect remove @s zstp:c/2/1/3
execute if score @s zstp-r matches 32.. run return run posteffect remove @s zstp:c/2/1/2
return run posteffect remove @s zstp:c/2/1/1
