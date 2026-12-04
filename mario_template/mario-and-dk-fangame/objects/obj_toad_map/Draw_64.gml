if (scr_dialogue_is_active() && in_dialogue) {
    scr_dialogue_draw();
    exit;
}

if (can_talk && !in_dialogue && !scr_dialogue_is_active()) {
    var _player = instance_nearest(x, y, oPlayer_world);
    if (_player != noone && point_distance(x, y, _player.x, _player.y) < 30) {
        key_prompt_alpha = min(key_prompt_alpha + 0.08, 1);
    } else {
        key_prompt_alpha = max(key_prompt_alpha - 0.1, 0);
    }
} else {
    key_prompt_alpha = max(key_prompt_alpha - 0.1, 0);
}

if (key_prompt_alpha > 0.01) {
    var _proj = scr_3d_to_gui(x, y - 100, z - 30);
    var _sx = _proj[0];
    var _sy = _proj[1];

    if (_sx >= 0 && _sx <= display_get_gui_width()
        && _sy >= 0 && _sy <= display_get_gui_height()) {
        var _a = key_prompt_alpha;
        var _scale = 0.7 + 0.3 * _a;

        draw_set_alpha(_a);

        draw_set_color(c_white);
        draw_circle(_sx, _sy, 20 * _scale, false);

        var _spr = scr_dialogue_key_sprite();
        if (_spr != -1) {
            var _spr_scale = (20 * _scale * 2) / max(sprite_get_width(_spr), sprite_get_height(_spr));
            draw_sprite_ext(_spr, 0, _sx, _sy, _spr_scale, _spr_scale, 0, c_white, _a);
        } else {
            draw_set_color(c_black);
            draw_set_font(mario_ds);
            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);
            draw_text(_sx, _sy, scr_dialogue_key_name());
        }

        draw_set_alpha(1);
    }
}
