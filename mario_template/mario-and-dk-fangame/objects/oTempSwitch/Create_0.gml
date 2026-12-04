if (!variable_global_exists("temp_switch_timer")) global.temp_switch_timer = 0;
if (!variable_global_exists("temp_switch_tick")) global.temp_switch_tick = -1;
if (!variable_global_exists("temp_switch_music_paused")) global.temp_switch_music_paused = false;
if (!variable_global_exists("temp_switch_paused_music_above")) global.temp_switch_paused_music_above = false;
if (!variable_global_exists("temp_switch_paused_music_under")) global.temp_switch_paused_music_under = false;

sprite_index = spr_temp_switch;
image_speed = 0;
pressed_flash = 0;
switch_cooldown = 0;
switch_used = false;
