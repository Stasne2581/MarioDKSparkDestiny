if (cursor_play) {
    var scale = 1;
    draw_sprite_ext(Sprite40, 0, x, y, scale, scale, 0, c_white, 1);
}

if (!cursor_play) {
    var scale = 1;
    draw_sprite_ext(Sprite40, 0, x, y + 75, scale, scale, 0, c_white, 1);
}
