if (!variable_instance_exists(id, "block_type")) block_type = 0;
if (!variable_instance_exists(id, "initial_state")) initial_state = 1;

block_type = clamp(round(block_type), 0, 1);

if (!variable_global_exists("on_off_room") || global.on_off_room != room) {
    global.on_off_room = room;
    global.on_off_state = round(initial_state) == 1;
    global.on_off_toggle_count = 0;
}

onoff_block_active = (block_type == 0 && global.on_off_state) || (block_type == 1 && !global.on_off_state);
onoff_block_was_active = onoff_block_active;
onoff_block_solid_sprite = block_type == 0 ? spr_onoff_block_on : spr_onoff_block_off;
onoff_block_ghost_sprite = block_type == 0 ? spr_onoff_block_on_ghost : spr_onoff_block_off_ghost;
image_speed = 0;
