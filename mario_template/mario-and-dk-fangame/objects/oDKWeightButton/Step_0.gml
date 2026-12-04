if (global.is_paused || global.is_freeze) exit;

if (hit_cooldown > 0) hit_cooldown--;

if (dk_weight_hit_requested && !button_pressed && hit_cooldown <= 0) {
    button_hits = min(hits_required, button_hits + 1);
    target_y = base_y + button_hits * press_depth;
    hit_cooldown = 10;
    audio_play_sound(ground_pound_idle_snd, 1, false);

    if (button_hits >= hits_required) {
        button_pressed = true;
    }
}

dk_weight_hit_requested = false;
y = lerp(y, target_y, 0.35);
if (abs(y - target_y) < 0.05) y = target_y;

if (button_pressed) {
    sprite_index = spr_dk_weight_button_pressed;

    if (!button_event_done) {
        var _event_key = "event_" + string(event_name);
        if (string(event_name) != "") variable_global_set(_event_key, true);

        if (!variable_global_exists("on_off_state")) global.on_off_state = true;
        if (!variable_global_exists("on_off_toggle_count")) global.on_off_toggle_count = 0;

        switch (event_mode) {
            case 1:
                global.on_off_state = !global.on_off_state;
                global.on_off_toggle_count++;
            break;

            case 2:
                if (!global.on_off_state) global.on_off_toggle_count++;
                global.on_off_state = true;
            break;

            case 3:
                if (global.on_off_state) global.on_off_toggle_count++;
                global.on_off_state = false;
            break;
        }

        if (event_mode >= 1 && event_mode <= 3) {
            scr_online_send_onoff_state();
        }

        button_event_done = true;
    }
} else if (button_hits >= 2) {
    sprite_index = spr_dk_weight_button_2;
} else if (button_hits >= 1) {
    sprite_index = spr_dk_weight_button_1;
} else {
    sprite_index = spr_dk_weight_button_0;
}
