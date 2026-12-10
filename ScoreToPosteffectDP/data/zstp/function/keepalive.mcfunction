execute unless score @s zstp-sent matches ..2147483647 run return 0
execute unless score @s zstp-at matches 0.. run return run function zstp:internal/transmit
execute store result score @s zstp-at run schedule function zstp:internal/expire 1t append
