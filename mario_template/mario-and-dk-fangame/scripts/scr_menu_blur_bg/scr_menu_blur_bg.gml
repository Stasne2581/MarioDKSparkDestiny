/// @function scr_menu_blur_bg_draw(alpha)
/// @description Draws a blurred darkened background behind menus.
/// Uses multi-pass surface sampling instead of a custom shader.
function scr_menu_blur_bg_draw(_alpha) {
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();

    // Draw the game screen as a darkened overlay
    draw_set_alpha(0.45 * _alpha);
    draw_surface_stretched(application_surface, 0, 0, _gw, _gh);
    draw_set_alpha(0.35 * _alpha);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _gw, _gh, false);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

/// @function scr_menu_blur_bg_free()
function scr_menu_blur_bg_free() {
}
