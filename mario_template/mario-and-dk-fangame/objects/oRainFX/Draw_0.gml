for (var i = 0; i < drop_count; i++) {
    var _sx = drop_x[i];
    var _sy = drop_y[i];
    var _seed = ((i * 7 + 3) & 31) / 32;

    var _frame = floor(_seed * 5);
    var _a = 0.25 + _seed * 0.25;

    draw_sprite_ext(rain_parti, _frame, _sx, _sy, 0.7, 0.7, 0, c_white, _a);
}

if (!bg_mode) {
    for (var i = 0; i < splash_count; i++) {
        if (!splash_active[i]) continue;
        var _sa = clamp(1 - splash_life[i] / 30, 0, 1);
        draw_sprite_ext(rain_parti_pixel, 0, splash_x[i], splash_y[i], 4, 4, 0, c_white, _sa);
    }
}

draw_set_alpha(1);
draw_set_color(c_white);
