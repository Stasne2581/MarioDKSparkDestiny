for (var i = 0; i < array_length(layer_names); i++) {
    var lid = layer_get_id(layer_names[i]);

    // Vérifie que le layer existe
    if (lid == -1) continue;

    // Vérifie que c’est bien un sprite layer
    if (layer_get_type(lid) != lt_sprite) continue;

    // Distance verticale du layer par rapport à l'horizon
    var dy = layer_get_y(lid) - horizon_y;

    // Calcul de l'échelle en fonction de la distance
    var scale_factor = 1 + (dy / 500) * (i + 1) * stretch_factor;

    // Applique l'échelle
    layer_set_xscale(lid, scale_factor);
    layer_set_yscale(lid, scale_factor);

    // Décalage horizontal pour la parallaxe
    var sprite_id = layer_get_sprite(lid);
    var sprite_w = (sprite_id != noone) ? sprite_get_width(sprite_id) : 0;
    var x_offset = (sprite_w / 2 - oPlayer.x) * 0.05 * (i + 1);

    layer_set_x(lid, x_offset);
}