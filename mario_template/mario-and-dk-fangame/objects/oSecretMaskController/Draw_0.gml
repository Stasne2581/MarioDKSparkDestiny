var _cam = view_camera[0];
var _vx = 0;
var _vy = 0;

if (_cam != -1)
{
    _vx = round(camera_get_view_x(_cam));
    _vy = round(camera_get_view_y(_cam));
}

var _can_draw_secret = mask_sprite != noone
    && surface_exists(secret_surface)
    && secret_layer_id != -1
    && secret_active;

if (_can_draw_secret)
{
    var secret_tilemap = layer_tilemap_get_id(secret_layer_id);

    if (secret_tilemap != -1)
    {
        surface_set_target(secret_surface);
        draw_clear_alpha(c_black, 0);

        draw_tilemap(secret_tilemap, -_vx, -_vy);

        // Efface les pixels de la layer secrète à l'intérieur du cercle du masque.
        gpu_set_blendmode_ext_sepalpha(bm_zero, bm_inv_src_alpha, bm_zero, bm_inv_src_alpha);
        draw_sprite_ext(
            mask_sprite,
            0,
            round(mask_x) - _vx,
            round(mask_y) - _vy,
            mask_xscale,
            mask_yscale,
            mask_angle,
            c_white,
            mask_alpha
        );
        gpu_set_blendmode(bm_normal);
        surface_reset_target();

        draw_surface(secret_surface, _vx, _vy);
    }
}

if (debug_draw_mask && mask_sprite != noone)
{
    var _debug_col = secret_active ? c_lime : c_fuchsia;

    draw_set_alpha(0.18);
    with (oSecretPassage)
    {
        draw_rectangle_color(bbox_left, bbox_top, bbox_right, bbox_bottom, c_yellow, c_yellow, c_red, c_red, false);
    }

    draw_set_alpha(0.7);
    with (oSecretPassage)
    {
        draw_rectangle_color(bbox_left, bbox_top, bbox_right, bbox_bottom, c_yellow, c_yellow, c_red, c_red, true);
    }

    draw_set_alpha(0.45);
    draw_sprite_ext(mask_sprite, 0, mask_x, mask_y, mask_xscale, mask_yscale, mask_angle, _debug_col, 1);

    draw_set_alpha(1);
    draw_set_color(c_white);
}
