sprite_index = spr_jump_fish;
image_speed = 0.18;

home_x = x;
home_y = y;
state = "swim";
wait_timer = 0;
if (!variable_instance_exists(id, "swim_speed")) swim_speed = max(0.05, abs(horizontal_speed));
if (!variable_instance_exists(id, "swim_range")) swim_range = 96;
if (!variable_instance_exists(id, "swim_bob_height")) swim_bob_height = 4;
if (!variable_instance_exists(id, "swim_bob_speed")) swim_bob_speed = 0.08;
facing = (horizontal_speed < 0) ? -1 : 1;
swim_phase = random(pi * 2);
xspd = facing * max(0.05, swim_speed);
yspd = 0;
grav = 0.28;
is_dead = false;
hp = 1;
