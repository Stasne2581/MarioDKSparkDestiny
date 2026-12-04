function save_game_slot(){
/// @param slot (1, 2 ou 3)
function legacy_save_game_slot_json(slot) {
    var save_data = ds_map_create();
    var levels = ds_map_create();

    // Sauvegarde chaque niveau
    for (var i = 0; i < array_length(global.level_names); i++) {
        var info = ds_map_create();
        ds_map_add(info, "completed", global.level_completed[i]);
        ds_map_add_map(levels, global.level_names[i], info);
        ds_map_destroy(info);
    }

    ds_map_add_map(save_data, "levels", levels);
    ds_map_destroy(levels);

    var json = json_encode(save_data);
    var file_name = "save_" + string(slot) + ".json";

    if (os_type == os_switch) {
        __save_write_switch(file_name, json);
    } else {
        __save_write(file_name, json);
    }

    ds_map_destroy(save_data);

    show_debug_message("Sauvegarde effectuée : " + file_name);
}

}
