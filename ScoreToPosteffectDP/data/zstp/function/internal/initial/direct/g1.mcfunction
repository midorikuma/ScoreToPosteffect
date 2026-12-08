execute if score #work zstp-sent matches 128.. run function zstp:internal/initial/direct/upper
execute unless score #work zstp-sent matches 8.. run return 0
execute if score #work zstp-sent matches ..47 run return run function zstp:internal/initial/direct/g1/r1_5
execute if score #work zstp-sent matches ..79 run return run function zstp:internal/initial/direct/g1/r6_9
execute if score #work zstp-sent matches ..103 run return run function zstp:internal/initial/direct/g1/ra_c
execute if score #work zstp-sent matches ..111 run return run posteffect add @s zstp:d/1/d
execute if score #work zstp-sent matches ..119 run return run posteffect add @s zstp:d/1/e
return run posteffect add @s zstp:d/1/f
