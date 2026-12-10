execute store result score #next zstp-sent run time query gametime
execute if score #next zstp-sent matches 2147483646 run scoreboard players remove #next zstp-sent 2147483647
scoreboard players add #next zstp-sent 1
execute as @a[scores={zstp-at=0..}] unless score @s zstp-at = #next zstp-sent run function zstp:internal/release
