if (!global.is_paused) exit;

var gw = display_get_gui_width();
var gh = display_get_gui_height();

// Draw blurred background
scr_menu_blur_bg_draw(1);

var panel_sprite = asset_get_index("spr_title_menu_panel");
var panel_w = 920;
var panel_h = gh;
var panel_x = -205;
var panel_y = (gh - panel_h) * 0.5;
var panel_offset_x = variable_global_exists("level_pause_menu_offset_x") ? global.level_pause_menu_offset_x : 0;

if (panel_sprite != -1) {
    draw_set_alpha(0.82);
    draw_sprite_stretched(panel_sprite, 0, panel_x + panel_offset_x, panel_y, panel_w, panel_h);
} else {
    draw_set_alpha(0.35);
    draw_set_color(c_black);
    draw_rectangle(panel_x + panel_offset_x, panel_y, panel_x + panel_offset_x + panel_w, panel_y + panel_h, false);
}

// Reset alpha
draw_set_alpha(1);
draw_set_color(c_white);
