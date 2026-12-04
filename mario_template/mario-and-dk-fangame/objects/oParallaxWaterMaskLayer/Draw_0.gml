if (!instance_exists(mask_owner)) exit;
if (!mask_owner.ocean_mask_enabled) exit;
if (!layer_exists(water_layer_name)) exit;

var cam = view_camera[0];
if (cam == -1) exit;

var vx = camera_get_view_x(cam);
var vy = camera_get_view_y(cam);
var vw = ceil(camera_get_view_width(cam));
var vh = ceil(camera_get_view_height(cam));

function ocean_layer_positive_mod(_value, _size)
{
    var result = _value mod _size;
    if (result < 0) result += _size;
    return result;
}

function ocean_layer_ensure_surface(_surface, _w, _h)
{
    if (surface_exists(_surface))
    {
        if (surface_get_width(_surface) == _w && surface_get_height(_surface) == _h)
        {
            return _surface;
        }

        surface_free(_surface);
    }

    return surface_create(_w, _h);
}

function ocean_layer_get_player_y()
{
    if (instance_exists(oPlayer)) return oPlayer.y;
    if (instance_exists(oDonkey_kong)) return oDonkey_kong.y;
    return mask_owner.ocean_surface_mask_world_y;
}

function ocean_layer_draw_mask(_spr, _world_y, _scale, _vx, _vy, _vw)
{
    var mask_w = max(1, sprite_get_width(_spr) * _scale);
    var mask_y = _world_y - _vy;
    var start_x = -ocean_layer_positive_mod(_vx, mask_w) - mask_w;

    for (var xx = start_x; xx < _vw + mask_w; xx += mask_w)
    {
        draw_sprite_ext(_spr, 0, xx, mask_y, _scale, _scale, 0, c_white, 1);
    }
}

var layer_id = layer_get_id(water_layer_name);
var back_id = layer_background_get_id(layer_id);
if (back_id == -1) exit;

var spr = layer_background_get_sprite(back_id);
if (spr == -1) exit;

var scale_x = layer_background_get_xscale(back_id);
var scale_y = layer_background_get_yscale(back_id);
var alpha = layer_background_get_alpha(back_id);
var blend = layer_background_get_blend(back_id);
var spr_w = max(1, sprite_get_width(spr) * scale_x);

var horizon_offset = 0;
var apply_horizon_offset = (water_layer_name == "sea_layer_1") || (water_base_depth > mask_owner.ocean_player_layer_depth);

if (mask_owner.ocean_horizon_player_effect && apply_horizon_offset)
{
    var player_y = ocean_layer_get_player_y();
    horizon_offset = clamp((mask_owner.ocean_surface_mask_world_y - player_y) * mask_owner.ocean_horizon_player_factor, -mask_owner.ocean_horizon_player_max_offset, mask_owner.ocean_horizon_player_max_offset);
}

water_surface = ocean_layer_ensure_surface(water_surface, vw, vh);
mask_surface = ocean_layer_ensure_surface(mask_surface, vw, vh);

if (!surface_exists(water_surface) || !surface_exists(mask_surface)) exit;

surface_set_target(water_surface);
draw_clear_alpha(c_black, 0);
draw_set_alpha(alpha);

var layer_world_x = water_base_x;
var layer_world_y = water_base_y + horizon_offset;
var start_x = layer_world_x - vx - ocean_layer_positive_mod(vx - layer_world_x, spr_w) - spr_w;
var draw_y = layer_world_y - vy;

for (var xx = start_x; xx < vw + spr_w; xx += spr_w)
{
    draw_sprite_ext(spr, 0, xx, draw_y, scale_x, scale_y, 0, blend, 1);
}

surface_reset_target();

surface_set_target(mask_surface);
draw_clear_alpha(c_black, 0);
draw_set_color(c_white);
draw_set_alpha(1);

ocean_layer_draw_mask(surface_mask, mask_owner.ocean_surface_mask_world_y + mask_owner.ocean_surface_mask_y_offset + horizon_offset, mask_owner.ocean_surface_mask_scale, vx, vy, vw);
ocean_layer_draw_mask(sea_mask, mask_owner.ocean_sea_mask_world_y + mask_owner.ocean_sea_mask_y_offset + horizon_offset, mask_owner.ocean_sea_mask_scale, vx, vy, vw);

surface_reset_target();

surface_set_target(water_surface);
gpu_set_blendmode_ext(bm_zero, bm_src_alpha);
draw_surface(mask_surface, 0, 0);
gpu_set_blendmode(bm_normal);
surface_reset_target();

draw_set_alpha(1);
draw_set_color(c_white);
draw_surface(water_surface, vx, vy);
