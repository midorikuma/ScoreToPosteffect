function zstp:init
execute if score #m4 -stp-work matches 16 run function zstp:internal/migrate_v228
execute if score #m4 stp._work matches 16 run function zstp:internal/migrate_names
scoreboard players add #loads zstp-sent 1
scoreboard players set #load_updates zstp-sent 0
scoreboard players set #load_retries zstp-sent 4
schedule function zstp:internal/reload 10t replace
