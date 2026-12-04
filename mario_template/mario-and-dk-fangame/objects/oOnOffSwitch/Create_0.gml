if (!variable_instance_exists(id, "initial_state")) initial_state = 1;

if (!variable_global_exists("on_off_room") || global.on_off_room != room) {
    global.on_off_room = room;
    global.on_off_state = round(initial_state) == 1;
    global.on_off_toggle_count = 0;
}

onoff_hit_requested = false;
onoff_hit_cooldown = 0;
onoff_bump = 0;
image_speed = 0;

if (!variable_global_exists("on_off_toggle_this_frame")) global.on_off_toggle_this_frame = false;
