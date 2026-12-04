if (!place_meeting(x, y, oPlayer) && !place_meeting(x, y, oDonkey_kong)) exit;

if (!variable_instance_exists(id, "star_id")) star_id = 2;
scr_star_coin_collect(star_id);

if (asset_get_index("snd_star_coin") != -1) audio_play_sound(snd_star_coin, 2, false);

instance_destroy();
