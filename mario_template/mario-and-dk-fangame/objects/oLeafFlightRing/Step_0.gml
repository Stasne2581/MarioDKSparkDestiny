if (global.is_paused || global.is_freeze) exit;

if (!ring_active) {
    ring_respawn_timer--;
    image_alpha = 0.22;

    if (ring_respawn_timer <= 0) {
        ring_active = true;
        image_alpha = 1;
    }

    exit;
}

image_angle += 2;
image_xscale = 1 + sin(current_time * 0.006) * 0.04;
image_yscale = image_xscale;

var _actor = instance_place(x, y, oPlayer);
if (_actor == noone) _actor = instance_place(x, y, oDonkey_kong);

if (_actor != noone) {
    var _has_leaf = variable_instance_exists(_actor, "is_leaf_powered") && _actor.is_leaf_powered;

    if (!require_leaf || _has_leaf) {
        scr_leaf_power_ensure_globals();
        global.leaf_power_active = true;
        global.p_meter_value = global.p_meter_max;
        global.p_meter_ready = true;

        with (_actor) {
            if (variable_instance_exists(id, "leaf_flying") && leaf_flying) {
                if (!variable_instance_exists(id, "leaf_flight_timer_max")) {
                    leaf_flight_timer_max = max(1, round(room_speed * global.p_meter_flight_seconds));
                }

                leaf_flight_timer = min(
                    leaf_flight_timer_max,
                    leaf_flight_timer + max(1, round(room_speed * other.flight_time_bonus))
                );
            }

            if (variable_instance_exists(id, "yspd")) yspd = min(yspd, -2.8);
        }

        ring_active = false;
        ring_respawn_timer = max(1, round(room_speed * respawn_seconds));
        audio_play_sound(power_up_sound, 1, false);
    }
}
