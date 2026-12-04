if ((variable_global_exists("start_menu_active") && global.start_menu_active)
    || (variable_global_exists("start_menu_fade_out_active") && global.start_menu_fade_out_active)) {
    instance_destroy();
    exit;
}

if (variable_global_exists("current_save_slot")) {
    if (os_type == os_switch) {
        load_game_switch(global.current_save_slot);
    } else {
        load_game(global.current_save_slot);
    }
}
instance_destroy();
