extends Node
var steam_app_id: int = 480 #Replace with your own app id!!
var steam_enabled: bool = false #In cases we have issue contacting steam or init steam this will avoid to call the server again
var achievements: Dictionary = {
    #enter your achievments key here as set up in steamworks, this is for non Stats based achievments only!
    # For values it should be set as false
    #"first_hunt": false
}
var statistics: Dictionary = {
    #keys here should be the stats keys set in steamworks in the Stats, and value the minimum value set for that stat
    #"catched_insects_stat": 0
}

func _init() -> void:
    var initialize_response: Dictionary = Steam.steamInitEx(steam_app_id, true)
    print("Did Steam initialize?: %s " % initialize_response)
    if initialize_response["status"] == Steam.STEAM_API_INIT_RESULT_OK:
        steam_enabled = true
    else:
        print("Fail to initialize Steam, disabling Steam functionalities: %s" % initialize_response)


func _ready() -> void:
    #Check if steam is running
    if steam_enabled:
        load_steam_stats()
        load_steam_achievements()
    ## uncoment the next line if you want to reset the stats and achievements for testing purpose
    # print(Steam.resetAllStats(true))

# Process statistics
func load_steam_stats() -> void:
    for this_stat in statistics.keys():
        var steam_stat: int = Steam.getStatInt(this_stat)
        # The set_statistic function below in the Setting Statistics section
        if statistics[this_stat] > steam_stat:
            print("Stat mismatch; local value is higher (%s), replacing Steam value (%s)" % [statistics[this_stat], steam_stat])
            set_statistic(this_stat, statistics[this_stat])
        elif statistics[this_stat] < steam_stat:
            print("Stat mismatch; local value is lower (%s), replacing with Steam value (%s)" % [statistics[this_stat], steam_stat])
            set_statistic(this_stat, steam_stat)
        else:
            print("Steam stat matches local file: %s" % this_stat)
    print("Steam statistics loaded")


# Process achievements
func load_steam_achievements() -> void:
    for this_achievement in achievements.keys():
        var steam_achievement: Dictionary = Steam.getAchievement(this_achievement)
        # The set_achievement function is below in the Setting Achievements section
        if not steam_achievement['ret']:
            print("Steam does not have this achievement, defaulting to local value: achieve%s" % this_achievement)
            continue
        if achievements[this_achievement] == steam_achievement['achieved']:
            print("Steam achievements match local file, skipping: %s" % this_achievement)
            continue
        set_achievement(this_achievement)
    print("Steam achievements loaded")

func set_achievement(this_achievement: String) -> void:
    if not achievements.has(this_achievement):
        print("This achievement does not exist locally: %s" % this_achievement)
        return
    achievements[this_achievement] = true

    if not Steam.setAchievement(this_achievement):
        print("Failed to set achievement: %s" % this_achievement)
        return
    print("Set acheivement: %s" % this_achievement)

    # Pass the value to Steam then fire it
    store_steam_stats()

#Stats based achievements are automaticaly set to complete whenever the stat reach the condition
# you have set in the achievement on Steam!!!
func set_statistic(this_stat: String, new_value: int = 0, is_lazy:bool = false) -> void:
    if not statistics.has(this_stat):
        print("This statistic does not exist locally: %s" % this_stat)
        return
    statistics[this_stat] = new_value

    if not Steam.setStatInt(this_stat, new_value):
        print("Failed to set stat %s to: %s" % [this_stat, new_value])
        return
    print("Set statistics %s succesfully: %s" % [this_stat, new_value])

    #Avoid doing unecessary steam request if we can avoid
    # usefull when you have a loop that increment a stat and you just want to update steam at the end of the loop!
    if is_lazy:
        return
    # Pass the value to Steam then fire it
    store_steam_stats()

# Calling storeStats will make a request to Steam!
func store_steam_stats() -> void:
    if not Steam.storeStats():
        print("Failed to store data on Steam, should be stored locally")
        return
    print("Data successfully sent to Steam")


## THIS SECTION IS HOW TO CALL IT IN YOUR GAME ##
# SET an achiement
# SteamManager.set_achievement("your_achievement_key")
# # Set a statistic, the second param is the actual stat value you want to store in steam,
# add true as third param if you want it to just update the local statistic dictionary but not 
# send a request to steam, but remember to call SteamManager.store_steam_stats() to manualy to send a request on Steam side!!
# SteamManager.set_statistic("your_stat_key", 0)
