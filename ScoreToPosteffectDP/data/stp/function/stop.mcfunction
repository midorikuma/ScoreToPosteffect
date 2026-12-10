execute if score @s zstp-at matches 0.. run function zstp:internal/release
scoreboard players reset @s zstp-sent
posteffect add @s zstp:clear
posteffect add @s minecraft:end_of_frame
execute store result score @s zstp-at run schedule function zstp:internal/expire 1t append
