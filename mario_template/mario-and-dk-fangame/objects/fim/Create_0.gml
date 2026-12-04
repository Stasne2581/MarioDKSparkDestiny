// Animation de l'objet avant activation.
endd = 0;
end_timer = 0;
end_speed = 60;
end_max = 5;

activated = false;
used = false;
end_room_started = false;
end_room_fallback_timer = 0;
local_results_active = false;
local_results_saved = false;
local_results_show_timer = 0;
local_results_phase = 0;
local_results_phase_timer = 0;
local_results_music = -1;
local_results_select_wait_release = true;

transition_timer = 0;
fade_time = max(1, room_speed);
black_hold_time = max(1, room_speed * 2);
slowmo_damp = 0.82;

local_results_intro_fade_time = max(1, round(room_speed * 0.55));
local_results_skip_delay = max(1, round(room_speed * 1.2));
local_results_fadeout_time = max(1, round(room_speed * 0.65));

global.last_level = room;
