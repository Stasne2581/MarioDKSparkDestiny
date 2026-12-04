if (!variable_instance_exists(id, "move_speed")) move_speed = 0.45;
if (!variable_instance_exists(id, "initial_state")) initial_state = 1;

if (!variable_global_exists("on_off_room") || global.on_off_room != room) {
    global.on_off_room = room;
    global.on_off_state = round(initial_state) == 1;
    global.on_off_toggle_count = 0;
}

xspd = 0;
yspd = 0;
grav = 0.25;
termVel = 6;
facing = -1;
gravity_dir = global.on_off_state ? 1 : -1;
on_ground = false;
is_dead = false;
death_timer = 0;
sprite_index = spr_onoff_gravity_enemy;
image_speed = 0.18;
