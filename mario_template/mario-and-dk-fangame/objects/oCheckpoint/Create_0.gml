sprite_index = sCheckpoint;
image_index = 0;
image_speed = 1;

if (!variable_global_exists("checkpoint_active")) global.checkpoint_active = false;
if (!variable_global_exists("checkpoint_room")) global.checkpoint_room = noone;
if (!variable_global_exists("checkpoint_id")) global.checkpoint_id = "";

if (checkpoint_id == "") checkpoint_id = string(id);
sound_played = false;
