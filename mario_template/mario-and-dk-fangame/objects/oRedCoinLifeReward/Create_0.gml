sprite_index = vie;
image_speed = 0.18;
depth = -1000000;

state = "follow_top";
xspd = -1;
yspd = 0;
grav = 0.28;
termVel = 8;
facing = -1;
on_ground = false;
pickup_enabled = false;
collected = false;

mushroom_anim_timer = irandom(59);
mushroom_anim_cycle = 72;
mushroom_anim_squash = 0;
mushroom_anim_stretch = 0;
mushroom_anim_lean = 0;
mushroom_anim_bob = 0;

var _sound_len = 1;
if (asset_get_index("item_red_ring") != -1) {
    _sound_len = max(0.1, audio_sound_length(item_red_ring));
    audio_play_sound(item_red_ring, 2, false);
}
wait_timer = max(1, round((_sound_len + 1) * room_speed));
