sprite_index = grrrol;
mask_index = grrrol;
image_speed = 0;

move_speed = 0.6;
facing = choose(-1, 1);
is_dead = false;

roll_angle = 0;
roll_speed = (move_speed / (sprite_width * pi)) * 360;

socket_left_x = -3;
socket_left_y = -3;
socket_right_x = 3;
socket_right_y = -3;
socket_orbit_radius = 2.5;

eye_left_angle = 0;
eye_right_angle = 2;
eye_speed = 2;
eye_dir = 1;
