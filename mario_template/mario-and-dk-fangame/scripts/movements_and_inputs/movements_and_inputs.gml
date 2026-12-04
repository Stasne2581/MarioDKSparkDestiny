function movements_and_inputs() { // Lire les touches
    var _coop_world = scr_multiplayer_active() && variable_instance_exists(id, "coop_player_slot");
    var up, down, left, right, run;

    if (_coop_world) {
        var _actor = (object_index == asset_get_index("oDonkey_kong_world")) ? "dk" : "mario";
        var _state = scr_multiplayer_input_state(coop_player_slot, _actor);
        up = _state.up;
        down = _state.down;
        left = _state.left;
        right = _state.right;
        run = _state.world_sprint_held || _state.sprint_held;
    } else {
        var _is_world = (object_index == oPlayer_world || object_index == asset_get_index("oPlayer_world")
            || object_index == oDonkey_kong_world || object_index == asset_get_index("oDonkey_kong_world"));
        up = (variable_global_exists("key_up") && global.key_up)
            || keyboard_check(vk_up)
            || (scr_gamepad_axis_value(gp_axislv) < -0.5);
        down = (variable_global_exists("key_down") && global.key_down)
            || keyboard_check(vk_down)
            || (scr_gamepad_axis_value(gp_axislv) > 0.5);
        left = (variable_global_exists("key_left") && global.key_left)
            || keyboard_check(vk_left)
            || (scr_gamepad_axis_value(gp_axislh) < -0.5);
        right = (variable_global_exists("key_right") && global.key_right)
            || keyboard_check(vk_right)
            || (scr_gamepad_axis_value(gp_axislh) > 0.5);
        run = _is_world
            ? (variable_global_exists("key_world_sprint_held") && global.key_world_sprint_held)
            : (variable_global_exists("key_sprint_held")
                ? global.key_sprint_held
                : (keyboard_check(ord("X")) || scr_gamepad_button_check(gp_face3)));
    }

    var spd = run ? moveSpd * 1.5 : moveSpd;
    var nx = right - left;
    var ny = down - up;

    if (nx != 0 && ny != 0) {
        nx *= 0.7071;
        ny *= 0.7071;
    }

    xspd = nx * spd;
    yspd = ny * spd;

    if (nx != 0) {
        facing = sign(nx);
    }

}
