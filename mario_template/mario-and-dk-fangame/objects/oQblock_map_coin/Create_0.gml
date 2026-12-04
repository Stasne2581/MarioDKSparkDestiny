sprite_index = coin_take;
image_speed = 0.5;

if (!variable_instance_exists(id, "coin_z")) coin_z = 0;
if (!variable_instance_exists(id, "coin_x")) coin_x = x;
if (!variable_instance_exists(id, "coin_y")) coin_y = y;

x = coin_x;
y = coin_y;
z = coin_z;

zspd = -5;
zgrav = 0.25;

rot_speed = 12;
rot = 0;

life = 35;
fade_start = 20;
alpha = 1;
