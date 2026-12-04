draw_set_font(mario_u);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_alpha(alpha_text);
draw_set_color(c_white);

// Dessiner le texte selon l'état
var _scale = 2.5;
if (state == 0 || state == 1 || state == 2) {
    draw_text_transformed(680, 300, text1, _scale, _scale, 0);
} else if (state == 3 || state == 4 || state == 5) {
    draw_text_transformed(680, 300, text2, _scale, _scale, 0);
}

if (variable_instance_exists(id, "black_alpha") && black_alpha > 0) {
    draw_set_alpha(black_alpha);
    draw_set_color(c_black);
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
}

// Remettre alpha à 1 pour les autres dessins
draw_set_alpha(1);
draw_set_color(c_white);
