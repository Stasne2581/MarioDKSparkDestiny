function scr_draw_with_pivot_32_53()
{
    var spr = sprite_index;
    var frame = image_index;

    var pivot_x = -32;
    var pivot_y = -53;

    var dx = -pivot_x;
    var dy = -pivot_y;

    var dist = point_distance(0, 0, dx, dy);
    var dir  = point_direction(0, 0, dx, dy);

    var rx = lengthdir_x(dist, image_angle + dir);
    var ry = lengthdir_y(dist, image_angle + dir);

    draw_sprite_ext(
        spr,
        frame,
        x + rx,
        y + ry,
        image_xscale,
        image_yscale,
        image_angle,
        image_blend,
        image_alpha
    );
}
