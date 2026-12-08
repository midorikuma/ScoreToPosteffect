execute unless score @s zstp-sent matches ..2147483647 run return 0
execute if score @s zstp-at matches 0.. run function zstp:internal/release
return run function zstp:internal/transmit
