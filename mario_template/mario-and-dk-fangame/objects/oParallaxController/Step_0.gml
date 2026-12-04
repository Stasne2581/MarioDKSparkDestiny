if (!variable_instance_exists(id, "pc_init"))
{
    pc_init = true;
    prev_cam_x = oCamera.x;
    parallax_cam_y = oCamera.y;
    cam_ref_y = oCamera.y;
}

parallax_cam_y += (oCamera.y - parallax_cam_y) * 0.12;

var cam_dx = oCamera.x - prev_cam_x;
prev_cam_x = oCamera.x;

for (var i = 0; i < array_length(parallax_layers); i++)
{
    var l = parallax_layers[i];
    var _name = l[0];
    var _f_move = l[2];
    var _f_idle = l[3];

    l[4] += cam_dx * _f_move + _f_idle;
    layer_x(_name, -l[4]);
}

for (var i = 0; i < 8; i++)
{
    var _n = "sea_layer_" + string(i + 1);
    if (!layer_exists(_n)) continue;
    var _dy = (cam_ref_y - parallax_cam_y) * sea_vertical_factors[i];
    layer_y(_n, sea_orig_y[i] + sea_y_offsets[i] + _dy);
}

if (sea_front_enabled)
{
    for (var i = 0; i < array_length(sea_front_layer_names); i++)
    {
        var _n = sea_front_layer_names[i];
        if (!layer_exists(_n)) continue;

        sea_front_offsets[i] += cam_dx * sea_front_factors_move[i] + sea_front_factors_idle[i];
        layer_x(_n, -sea_front_offsets[i]);

        var _dy = (cam_ref_y - parallax_cam_y) * sea_vertical_factors[i];

        layer_y(_n, sea_front_orig_y[i] + sea_front_y_offsets[i] + _dy);
    }
}

