if ((variable_global_exists("start_menu_active") && global.start_menu_active)
    || (variable_global_exists("start_menu_fade_out_active") && global.start_menu_fade_out_active)) {
    exit;
}

if (floor_limit_state == 1) {
    draw_sprite_stretched(
        side_fade_in,
        min(floor(floor_limit_image), sprite_get_number(side_fade_in) - 1),
        0,
        0,
        display_get_gui_width(),
        display_get_gui_height()
    );
} else if (floor_limit_state == 2) {
    draw_sprite_stretched(
        side_fade_out,
        min(floor(floor_limit_image), sprite_get_number(side_fade_out) - 1),
        0,
        0,
        display_get_gui_width(),
        display_get_gui_height()
    );
}
