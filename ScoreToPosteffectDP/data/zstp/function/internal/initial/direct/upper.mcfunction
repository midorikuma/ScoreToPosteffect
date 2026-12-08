execute if score #work zstp-sent matches 32768.. run function zstp:internal/initial/direct/high
execute if score #work zstp-sent matches 2048.. run function zstp:internal/initial/direct/g3
execute if score #work zstp-sent matches 2048.. run scoreboard players operation #work zstp-sent %= #m11 zstp-sent
execute if score #work zstp-sent matches 128.. run function zstp:internal/initial/direct/g2
execute if score #work zstp-sent matches 128.. run scoreboard players operation #work zstp-sent %= #m7 zstp-sent
