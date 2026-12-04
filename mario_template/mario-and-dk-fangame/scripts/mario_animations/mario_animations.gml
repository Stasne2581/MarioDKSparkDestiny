function mario_animations(){
// === CONTROLES ===

var upKey;
var downKey;
var leftKey;
var rightKey;
var runKey;

if (scr_multiplayer_active() && variable_instance_exists(id, "coop_player_slot")) {
    var _actor = (object_index == asset_get_index("oDonkey_kong_world")) ? "dk" : "mario";
    var _state = scr_multiplayer_input_state(coop_player_slot, _actor);
    upKey = _state.up;
    downKey = _state.down;
    leftKey = _state.left;
    rightKey = _state.right;
    runKey = _state.world_sprint_held || _state.sprint_held;
} else {
    upKey = (variable_global_exists("key_up") && global.key_up)
        || keyboard_check(vk_up)
        || (scr_gamepad_axis_value(gp_axislv) < -0.5);
    downKey = (variable_global_exists("key_down") && global.key_down)
        || keyboard_check(vk_down)
        || (scr_gamepad_axis_value(gp_axislv) > 0.5);
    leftKey = (variable_global_exists("key_left") && global.key_left)
        || keyboard_check(vk_left)
        || (scr_gamepad_axis_value(gp_axislh) < -0.5);
    rightKey = (variable_global_exists("key_right") && global.key_right)
        || keyboard_check(vk_right)
        || (scr_gamepad_axis_value(gp_axislh) > 0.5);
    runKey = (variable_global_exists("key_world_sprint_held") && global.key_world_sprint_held);
}

// === VARIABLES DE DIRECTION ===
if (on_ground_z) {
    if (rightKey) facing = 1;
    if (leftKey)  facing = -1;
}

// === SAUT WORLD MAP ===
if (!on_ground_z) {
    var _new_sprite = (facing == 1) ? mario_jump1_world : mario_jump1_l_world;

    if (sprite_index != _new_sprite) {
        if (rightKey) facing = 1;
        if (leftKey)  facing = -1;
        _new_sprite = (facing == 1) ? mario_jump1_world : mario_jump1_l_world;
        sprite_index = _new_sprite;
        image_index = 0;
        image_speed = 0.6;
    } else if (image_index >= image_number - 1) {
        image_index = image_number - 1;
        image_speed = 0;
    } else {
        image_speed = 0.6;
    }

    return;
}

if (sprite_index == mario_jump1_world || sprite_index == mario_jump1_l_world) {
    image_speed = 1;
}

// === CHANGEMENT DE SPRITE ===
if (upKey || downKey || leftKey || rightKey) {
    if (facing == 1) {
        sprite_index = runKey ? mario_sprint_world : mario_walk_world;
    } else {
        sprite_index = runKey ? mario_sprint_l_world : mario_walk_l_world;
    }
    image_speed = 1;
} else {
    if (facing == 1) sprite_index = mario_idle_world;
    else sprite_index = mario_idle_l_world;
    image_speed = 1;
}

}
