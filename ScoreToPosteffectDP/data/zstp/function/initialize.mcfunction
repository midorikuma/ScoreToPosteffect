execute unless entity @s[type=minecraft:player] run return 0
scoreboard players add @s stp.score 0
scoreboard players add @s stp.r 0
scoreboard players add @s stp.g 0
scoreboard players add @s stp.b 0
execute unless score @s stp.a matches ..2147483647 run scoreboard players set @s stp.a 255
execute unless entity @s[type=minecraft:player,scores={stp.score=..2147483647,stp.r=..2147483647,stp.g=..2147483647,stp.b=..2147483647,stp.a=..2147483647}] run return run function zstp:internal/input_error
return run function stp:update
