var _sprite = phase == "open" ? open_sprite : close_sprite;
var _frame = clamp(floor(transition_image), 0, sprite_get_number(_sprite) - 1);

draw_sprite(
    _sprite,
    _frame,
    display_get_gui_width() * 0.5,
    display_get_gui_height() * 0.5
);

if (phase == "loading") {
    draw_set_halign(fa_center);
    draw_set_valign(fa_center);
    draw_set_color(c_white);
    draw_text(display_get_gui_width() * 0.5, display_get_gui_height() * 0.5 + 40, "Chargement...");
}
