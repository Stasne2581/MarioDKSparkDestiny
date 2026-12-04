// --- Marquer l'étoile comme collectée
if (!variable_instance_exists(id, "star_id")) star_id = 0;
scr_star_coin_collect(star_id);

if (asset_get_index("snd_star_coin") != -1) audio_play_sound(snd_star_coin, 2, false);

// --- Détruire l'objet après collecte
instance_destroy();
