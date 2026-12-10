execute unless entity @s[type=minecraft:player,scores={stp.score=..2147483647,stp.r=..2147483647,stp.g=..2147483647,stp.b=..2147483647,stp.a=..2147483647}] run return run function zstp:initialize

execute if score @s zstp-at matches 0.. run function zstp:internal/release

scoreboard players operation @s zstp-sent = @s stp.score

scoreboard players operation @s zstp-r = @s stp.r
execute unless score @s zstp-r matches 0 run scoreboard players operation @s zstp-r *= #rgba_mul zstp-sent
execute unless score @s zstp-r matches 0..255 run scoreboard players operation @s zstp-r %= #m8 zstp-sent

scoreboard players operation @s zstp-g = @s stp.g
execute unless score @s zstp-g matches 0 run scoreboard players operation @s zstp-g *= #rgba_mul zstp-sent
execute unless score @s zstp-g matches 0..255 run scoreboard players operation @s zstp-g %= #m8 zstp-sent

scoreboard players operation @s zstp-b = @s stp.b
execute unless score @s zstp-b matches 0 run scoreboard players operation @s zstp-b *= #rgba_mul zstp-sent
execute unless score @s zstp-b matches 0..255 run scoreboard players operation @s zstp-b %= #m8 zstp-sent

scoreboard players operation @s zstp-a = @s stp.a
execute unless score @s zstp-a matches 0 run scoreboard players operation @s zstp-a *= #rgba_mul zstp-sent
execute unless score @s zstp-a matches 0..255 run scoreboard players operation @s zstp-a %= #m8 zstp-sent

execute store result score @s zstp-time run time query gametime
scoreboard players operation @s zstp-time %= #24000 zstp-sent

return run function zstp:internal/transmit
