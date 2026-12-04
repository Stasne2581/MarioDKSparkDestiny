sprite_index = spr_piranha_fireball;
image_speed = 0.35;

if (!variable_instance_exists(id, "xspd")) xspd = 0;
if (!variable_instance_exists(id, "yspd")) yspd = 0;
if (!variable_instance_exists(id, "fire_life")) fire_life = room_speed * 5;
if (!variable_instance_exists(id, "is_dead")) is_dead = false;
