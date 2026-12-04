if (variable_instance_exists(id, "menu_gui_camera") && menu_gui_camera != -1) {
    camera_destroy(menu_gui_camera);
    menu_gui_camera = -1;
}

global.world_map_paused = false;
global.is_paused = false;
scr_game_options_apply_audio(1);
