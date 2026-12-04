//particules step

global.pt_dust = part_type_create();

// Apparence
part_type_shape(global.pt_dust, pt_shape_cloud);
part_type_size(global.pt_dust, 0.2, 0.6, 0, 0);
part_type_color1(global.pt_dust, c_white);
part_type_alpha2(global.pt_dust, 0.8, 0);
part_type_life(global.pt_dust, 10, 20);

// Mouvement
part_type_speed(global.pt_dust, 0.5, 1.5, 0, 0);
part_type_direction(global.pt_dust, 180, 360, 0, 0);
part_type_gravity(global.pt_dust, 0.1, 270);
