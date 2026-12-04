var _spr_name = sprite_get_name(sprite_index);
if (_spr_name == "palm_tree" || _spr_name == "palm_tree1" || _spr_name == "palm_tree2"
    || _spr_name == "bush" || _spr_name == "bush_front" || _spr_name == "bush1"
    || _spr_name == "sRock1" || _spr_name == "sRock2" || _spr_name == "sRock3"
    || _spr_name == "mushroom_ground_sprite") {
    shadow_z_off = -105;
    shadow_y_off_y = -300;
} else {
    shadow_z_off = 0;
    shadow_y_off_y = 0;
}

scr_map3d_draw_wall();