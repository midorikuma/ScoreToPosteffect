execute if score @s zstp-sent matches 0 run return run posteffect add @s zstp:i2/0
execute if score @s zstp-sent matches 8.. run return run function zstp:internal/initial/direct/positive
execute if score @s zstp-sent matches ..-9 run return run function zstp:internal/initial/direct/negative
execute if score @s zstp-sent matches ..-4 run return run function zstp:internal/initial/bits/r-8_-4
execute if score @s zstp-sent matches ..1 run return run function zstp:internal/initial/bits/r-3_1
execute if score @s zstp-sent matches ..4 run return run function zstp:internal/initial/bits/r2_4
execute if score @s zstp-sent matches ..5 run return run posteffect add @s zstp:i2/a
execute if score @s zstp-sent matches ..6 run return run posteffect add @s zstp:i2/c
posteffect add @s zstp:i2/e
