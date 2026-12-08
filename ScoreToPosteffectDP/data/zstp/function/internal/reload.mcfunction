execute store result score #load_updates zstp-sent if entity @a
execute as @a run function zstp:initialize
execute if score #load_updates zstp-sent matches 1.. run return 0
execute unless score #load_retries zstp-sent matches 1.. run return 0
scoreboard players remove #load_retries zstp-sent 1
schedule function zstp:internal/reload 20t replace
