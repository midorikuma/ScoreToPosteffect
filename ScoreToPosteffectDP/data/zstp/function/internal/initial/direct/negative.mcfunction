scoreboard players set #work zstp-sent -1
execute store result score #digit zstp-sent run scoreboard players operation #work zstp-sent -= @s zstp-sent
scoreboard players operation #digit zstp-sent %= #m3 zstp-sent
function zstp:internal/initial/direct/initn
return run function zstp:internal/initial/direct/g1
