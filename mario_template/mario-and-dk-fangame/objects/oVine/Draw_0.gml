var spr = sprite_index;
var frame = 0;

draw_sprite_part(
    spr,
    frame,
    0,
    sprite_get_height(spr) - current_height,
    sprite_get_width(spr),
    current_height,
    x - sprite_get_width(spr)/2,
    y - current_height
);
