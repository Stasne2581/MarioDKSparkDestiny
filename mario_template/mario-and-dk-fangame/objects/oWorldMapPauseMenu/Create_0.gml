depth = -1000000;
visible = true;
persistent = false;
map_fog_ignore = true;

menu_open = false;
menu_state = "main";
menu_index = 0;
menu_timer = 0;
menu_anim = 0;
menu_nav_cooldown = 0;
menu_select_cooldown = 0;
menu_returning_to_title = false;
menu_mode = "pause";
bubble_id = noone;
_entry_sound_played = false;

menu_gui_camera = -1;
menu_panel_sprite = asset_get_index("spr_title_menu_panel");
menu_indicator_sprite = asset_get_index("Sprite40");
menu_button_sprite = -1;

menu_left_x = 110;
menu_top_y = 178;
menu_spacing_y = 128;
menu_button_w = 570;
menu_button_h = 102;
menu_button_scale = 1;
menu_slide_speed = 0.24;
indicator_slide_speed = 0.28;
slide_in_progress = true;
pause_first_frame = false;

menu_buttons = [
    {
        label: "RESUME",
        target_x: menu_left_x,
        target_y: menu_top_y,
        x: -720,
        y: menu_top_y
    },
    {
        label: "OPTION",
        target_x: menu_left_x,
        target_y: menu_top_y + menu_spacing_y,
        x: -720,
        y: menu_top_y + menu_spacing_y
    },
    {
        label: "REBIND",
        target_x: menu_left_x,
        target_y: menu_top_y + menu_spacing_y * 2,
        x: -720,
        y: menu_top_y + menu_spacing_y * 2
    },
    {
        label: "RETURN TO TITLE",
        target_x: menu_left_x,
        target_y: menu_top_y + menu_spacing_y * 3,
        x: -720,
        y: menu_top_y + menu_spacing_y * 3
    }
];

indicator_x = menu_buttons[0].x - 60;
indicator_y = menu_buttons[0].y - 20;
indicator_target_x = indicator_x;
indicator_target_y = indicator_y;

global.world_map_paused = false;
global.world_map_level_entry_lock = 0;
