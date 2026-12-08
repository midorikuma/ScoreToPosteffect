execute store result score #next zstp-sent store result score #next2 zstp-sent run time query gametime
execute if score #next zstp-sent matches 2147483646 run scoreboard players remove #next zstp-sent 2147483647
execute if score #next2 zstp-sent matches 2147483645.. run scoreboard players remove #next2 zstp-sent 2147483647
scoreboard players add #next zstp-sent 1
scoreboard players add #next2 zstp-sent 2
execute as @a[scores={zstp-at=0..}] unless score @s zstp-at = #next zstp-sent unless score @s zstp-at = #next2 zstp-sent run function zstp:internal/release
