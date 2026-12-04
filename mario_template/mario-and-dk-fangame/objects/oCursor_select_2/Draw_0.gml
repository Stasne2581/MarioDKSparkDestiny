var base_x = 60;
var base_y = 30;
var gap    = 40;

for (var i = 0; i < item_count; i++) {

    var yy = base_y + i * gap + item_offset[i];

    if (cursor_index == i + 1) {
        draw_sprite(Sprite40, 0, 34, yy);
    }

    draw_text(base_x, yy, "File " + string(i + 1));
}
