image_speed = 0;
sprite_index = asset_get_index(color + "_toad");
if (sprite_index == -1) sprite_index = red_toad;
image_xscale = 0.9;
image_yscale = 0.9;

moveSpd = 0.8;
facing = 1;

floor_to_player_z = 200;
floor_height_step_margin = 2;
floor_height_step_ready = false;

var _zone = instance_position(x, y, oToad_walk_zone);
if (_zone != noone && variable_instance_exists(_zone, "zone_z")) {
    z = _zone.zone_z + floor_to_player_z;
} else {
    z = z_height + 200;
}
ground_z = z;
on_ground_z = true;
zspd = 0;


if (can_talk && dialogue_text == "") {
    can_talk = false;
}
in_dialogue = false;
key_prompt_alpha = 0;

wander_state = "idle";
wander_timer = 0;
wander_dir = 0;
wander_idle_time = irandom_range(30, 90);
wander_walk_time = irandom_range(40, 100);
wander_change_timer = 0;
