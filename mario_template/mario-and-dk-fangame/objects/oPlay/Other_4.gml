var _menu_world_room = asset_get_index("worldmap1");
if (_menu_world_room == -1 || room != _menu_world_room || !variable_global_exists("start_menu_active") || !global.start_menu_active) exit;

persistent = false;
menu_state = menu_splash;
menu_index = 0;
menu_timer = 0;
nav_cooldown = 0;
enter_cooldown = 8;
