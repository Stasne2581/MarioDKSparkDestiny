// Largeur des backgrounds pour la répétition infinie
bg_far_width  = sprite_get_width(spr_bg_far);
bg_cloud_width  = sprite_get_width(spr_cloud_dark);

bg_near_width = sprite_get_width(spr_bg_near);
bg_sea_layer_1_width = sprite_get_width(mer1);
bg_sea_layer_2_width = sprite_get_width(mer2);
bg_sea_layer_3_width = sprite_get_width(mer3);
bg_sea_layer_4_width = sprite_get_width(mer4);
bg_sea_layer_5_width = sprite_get_width(mer5);
bg_sea_layer_6_width = sprite_get_width(mer6);
bg_sea_layer_7_width = sprite_get_width(mer7);
bg_sea_layer_8_width = sprite_get_width(mer8);
bg_mid_width = sprite_get_width(mountain_patern_1);
bg_cloud_2_width = sprite_get_width(cloud_patern_2);

// Parallaxe verticale pour la mer
sea_scales = [0.50, 0.55, 0.60, 0.66, 0.72, 0.80, 0.88, 0.96];

sea_y_offsets = [0, 2, 2, 2, 2, 2, 2, 2];
sea_orig_y = array_create(8, 0);
for (var i = 0; i < 8; i++) {
    var _n = "sea_layer_" + string(i + 1);
    if (!layer_exists(_n)) continue;
    sea_orig_y[i] = layer_get_y(_n);
    var _lid = layer_get_id(_n);
    var _bid = layer_background_get_id(_lid);
    layer_background_xscale(_bid, sea_scales[i]);
    layer_background_yscale(_bid, sea_scales[i]);
}

sea_vertical_factors = [0, 0.007, 0.013, 0.025, 0.040, 0.060, 0.085, 0.120];

sea_front_y_offsets = [0, 2, 2, 2, 2, 2, 2, 2];
sea_front_orig_y = array_create(8, 0);

parallax_layers = [
    // tout en parallaxe classique (sens inverse)
    // montagnes en négatif (même sens que la caméra)
    ["bg_far", bg_far_width, -0.04, 0, 0],
    ["bg_mid", bg_mid_width, -0.1, 0, 0],
    ["bg_cloud", bg_cloud_width, -0.08, 0.08, 0],
    ["bg_cloud_2", bg_cloud_2_width, 0.015, 0.06, 0],
    ["bg_near", bg_near_width, 0.08, 0, 0],
    ["sea_layer_1", bg_sea_layer_1_width, 0.007, 0.04, 0],
    ["sea_layer_2", bg_sea_layer_2_width, 0.01, 0.06, 0],
    ["sea_layer_3", bg_sea_layer_3_width, 0.02, 0.08, 0],
    ["sea_layer_4", bg_sea_layer_4_width, 0.04, 0.10, 0],
    ["sea_layer_5", bg_sea_layer_5_width, 0.06, 0.13, 0],
    ["sea_layer_6", bg_sea_layer_6_width, 0.10, 0.16, 0],
    ["sea_layer_7", bg_sea_layer_7_width, 0.14, 0.20, 0],
    ["sea_layer_8", bg_sea_layer_8_width, 0.18, 0.25, 0]
];

sea_front_layer_names = [
    "sea_layer_1_1", "sea_layer_2_1", "sea_layer_3_1", "sea_layer_4_1",
    "sea_layer_5_1", "sea_layer_6_1", "sea_layer_7_1", "sea_layer_8_1"
];

sea_front_sprites = [mer_full2, mer2, mer3, mer4, mer5, mer6, mer7, mer8];

sea_front_scales = [1.00, 1.06, 1.12, 1.20, 1.28, 1.36, 1.46, 1.56];

// Devant le joueur: parallaxe classique (sens inverse)
sea_front_factors_move = [0.12, 0.03, 0.06, 0.10, 0.18, 0.28, 0.40, 0.55];
sea_front_factors_idle = [0.16, 0.06, 0.08, 0.10, 0.13, 0.16, 0.20, 0.25];
sea_front_depths = [1100, 1000, 900, 800, 700, 600, 500, 400];
sea_front_widths = array_create(array_length(sea_front_layer_names), 0);
sea_front_offsets = array_create(array_length(sea_front_layer_names), 0);
sea_front_enabled = false;

var front_base_y = 0;
var found_front_base_y = false;

for (var i = 1; i <= 8; i++)
{
    var base_layer_name = "sea_layer_" + string(i);

    if (layer_exists(base_layer_name))
    {
        var base_layer_y = layer_get_y(base_layer_name);

        if (!found_front_base_y || base_layer_y < front_base_y)
        {
            front_base_y = base_layer_y;
            found_front_base_y = true;
        }
    }
}

for (var i = 0; i < array_length(sea_front_layer_names); i++)
{
    if (layer_exists(sea_front_layer_names[i]))
    {
        sea_front_enabled = true;
        break;
    }
}

sea_front_enabled = sea_front_enabled || found_front_base_y;

if (sea_front_enabled)
{
    var next_front_y = front_base_y;

    for (var i = 0; i < array_length(sea_front_layer_names); i++)
    {
        var layer_name = sea_front_layer_names[i];
        var sprite_index1 = sea_front_sprites[i];
        var layer_id;
        var back_id;

        if (!layer_exists(layer_name))
        {
            layer_id = layer_create(sea_front_depths[i], layer_name);
            back_id = layer_background_create(layer_id, sprite_index1);
            layer_y(layer_id, next_front_y);
        }
        else
        {
            layer_id = layer_get_id(layer_name);
            back_id = layer_background_get_id(layer_id);
        }

        layer_depth(layer_id, sea_front_depths[i]);
        layer_background_sprite(back_id, sprite_index1);
        layer_background_htiled(back_id, true);
        layer_background_xscale(back_id, sea_front_scales[i]);
        layer_background_yscale(back_id, sea_front_scales[i]);

        sea_front_widths[i] = sprite_get_width(sprite_index1) * sea_front_scales[i];
        next_front_y += sprite_get_height(sprite_index1) * sea_front_scales[i];
    }

    for (var i = 0; i < array_length(sea_front_layer_names); i++)
    {
        if (layer_exists(sea_front_layer_names[i]))
            sea_front_orig_y[i] = layer_get_y(sea_front_layer_names[i]);
    }

}


// etc.
