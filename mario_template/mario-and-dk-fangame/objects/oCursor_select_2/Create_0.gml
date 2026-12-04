cursor_index = 1;

nav_cooldown = 0;
nav_delay = 10;

slide_speed = 0.12;
delay_time  = room_speed * 0.1;
delay_timer = 0;

sliding_in  = false;
sliding_out = false;
slide_done  = false;

item_count = 3;
item_offset = array_create(item_count, -room_height);
item_delay  = array_create(item_count, 0);

for (var i = 0; i < item_count; i++) {
    item_delay[i] = i * 6;
}

next_room = noone;

is_back = false;

// ─────────────────────────────
// SLIDE IN / OUT OFFSETS
// ─────────────────────────────
target_offset = 0;          // position finale (centre)


global.key_jump   = false;
global.key_crouch = false;
global.key_up     = false;
global.key_down   = false;
global.key_left   = false;
global.key_right  = false;
global.key_sprint = false;
global.key_ability_dk = false;
global.key_ability_dk_held = false;
global.key_ability_dk_released = false;
global.key_ability_mario = false;
global.key_dive  = false;
global.key_select = false;
