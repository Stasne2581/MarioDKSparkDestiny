if (enabled <= 0 || fog_alpha <= 0) {
    exit;
}

if (!variable_global_exists("map3d_textured_vertex_format")) {
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    global.map3d_textured_vertex_format = vertex_format_end();
}

fog_world_x = x + editor_3d_x_offset;
fog_world_y = y + editor_3d_y_offset;
fog_draw_z = fog_z + editor_3d_z_offset;

var _cx = fog_world_x;
var _cy = fog_world_y;
var _z0 = fog_draw_z;
var _z1 = fog_draw_z + max(32, fog_height);
var _rx = max(1, fog_radius_x);
var _ry = max(1, fog_radius_y);
var _feather_scale = max(0, fog_feather) / max(1, min(_rx, _ry));
var _segments = max(8, round(fog_segments));
var _layers = max(1, round(fog_layers));
if (os_type == os_switch) {
    _segments = min(_segments, max(12, round(fog_segments * 0.4)));
    _layers = min(_layers, max(2, round(fog_layers * 0.35)));
}
var _col = make_color_rgb(clamp(fog_red, 0, 255), clamp(fog_green, 0, 255), clamp(fog_blue, 0, 255));
var _uv = fog_uv;
var _u0 = _uv[0];
var _v0 = _uv[1];
var _u1 = _uv[2];
var _v1 = _uv[3];

if (!variable_instance_exists(id, "fog_cached_vb")) fog_cached_vb = -1;
if (!variable_instance_exists(id, "fog_cache_key")) fog_cache_key = "";

var _round = os_type == os_switch ? 8 : 1;
var _cache_key = string(floor(_cx / _round)) + "|" + string(floor(_cy / _round)) + "|" + string(floor(_z0 / _round)) + "|" + string(floor(_z1 / _round)) + "|" + string(_rx) + "|" + string(_ry) + "|" + string(_segments) + "|" + string(_layers) + "|" + string(_col) + "|" + string(draw_front_fog) + "|" + string(fog_alpha);
var _reuse_vb = fog_cached_vb != -1 && fog_cache_key == _cache_key;
var _vb = _reuse_vb ? fog_cached_vb : vertex_create_buffer();

if (!_reuse_vb) {
    vertex_begin(_vb, global.map3d_textured_vertex_format);

    for (var _layer = 0; _layer < _layers; _layer++) {
        var _layer_t = (_layers <= 1) ? 0 : _layer / (_layers - 1);
        var _scale = 1 + _feather_scale * _layer_t;
        var _layer_alpha = clamp(fog_alpha, 0, 1) / _layers * (0.75 + _layer_t * 0.55);

        for (var _i = 0; _i < _segments; _i++) {
            var _a0 = (_i / _segments) * 360;
            var _a1 = ((_i + 1) / _segments) * 360;
            var _x0 = _cx + lengthdir_x(_rx * _scale, _a0);
            var _y0 = _cy + lengthdir_y(_ry * _scale, _a0);
            var _x1 = _cx + lengthdir_x(_rx * _scale, _a1);
            var _y1 = _cy + lengthdir_y(_ry * _scale, _a1);
            var _mid_y = (_y0 + _y1) * 0.5;

            if (draw_front_fog <= 0 && _mid_y > _cy) {
                continue;
            }

            var _noise = 0.86 + 0.14 * sin((current_time / 1000) * 1.6 + _i * 1.37 + _layer * 2.1);
            var _alpha = clamp(_layer_alpha * _noise, 0, 1);

            var _seg_u0 = lerp(_u0, _u1, _i / _segments);
            var _seg_u1 = lerp(_u0, _u1, (_i + 1) / _segments);

            vertex_position_3d(_vb, _x0, _y0, _z0); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u0, _v1);
            vertex_position_3d(_vb, _x1, _y1, _z0); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u1, _v1);
            vertex_position_3d(_vb, _x1, _y1, _z1); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u1, _v0);

            vertex_position_3d(_vb, _x0, _y0, _z0); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u0, _v1);
            vertex_position_3d(_vb, _x1, _y1, _z1); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u1, _v0);
            vertex_position_3d(_vb, _x0, _y0, _z1); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u0, _v0);

            vertex_position_3d(_vb, _x1, _y1, _z0); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u1, _v1);
            vertex_position_3d(_vb, _x0, _y0, _z0); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u0, _v1);
            vertex_position_3d(_vb, _x0, _y0, _z1); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u0, _v0);

            vertex_position_3d(_vb, _x1, _y1, _z0); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u1, _v1);
            vertex_position_3d(_vb, _x0, _y0, _z1); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u0, _v0);
            vertex_position_3d(_vb, _x1, _y1, _z1); vertex_colour(_vb, _col, _alpha); vertex_texcoord(_vb, _seg_u1, _v0);
        }
    }

    vertex_end(_vb);

    if (fog_cached_vb != -1 && fog_cached_vb != _vb) {
        vertex_delete_buffer(fog_cached_vb);
    }

    fog_cached_vb = _vb;
    fog_cache_key = _cache_key;
}

gpu_set_ztestenable(true);
gpu_set_zwriteenable(false);
gpu_set_alphatestenable(false);
gpu_set_blendmode(bm_normal);
gpu_set_tex_filter(false);
matrix_set(matrix_world, matrix_build_identity());
vertex_submit(_vb, pr_trianglelist, fog_texture);
matrix_set(matrix_world, matrix_build_identity());
gpu_set_tex_filter(false);
gpu_set_alphatestenable(true);
gpu_set_ztestenable(true);
gpu_set_zwriteenable(true);
