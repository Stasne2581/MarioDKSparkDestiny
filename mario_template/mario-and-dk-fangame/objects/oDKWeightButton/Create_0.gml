if (!variable_instance_exists(id, "hits_required")) hits_required = 3;
if (!variable_instance_exists(id, "press_depth")) press_depth = 4;
if (!variable_instance_exists(id, "event_name")) event_name = "dk_weight_button_1";
if (!variable_instance_exists(id, "event_mode")) event_mode = 0;

hits_required = max(1, round(hits_required));
event_mode = clamp(round(event_mode), 0, 3);

button_hits = 0;
button_pressed = false;
button_event_done = false;
dk_weight_hit_requested = false;
hit_cooldown = 0;
base_y = y;
target_y = y;
sprite_index = spr_dk_weight_button_0;
image_speed = 0;
