// --- Détection du joueur qui tape le bloc ---
var p = instance_place(x, y + 1, oPlayer);
if (p != noone) {
    if (p.yspd < 0 && p.y < y) {

        is_hit = true;
    }
}

if (anim_timer > 0) {
    var rebound_height = 4;           // Hauteur du rebond
    if (anim_timer > 2) {
        y = y_start - rebound_height; // Bloc monte
    } else {
        y = y_start;                  // Bloc redescend
    }
    anim_timer -= 1;
}

// --- Si le bloc n’a jamais été frappé ---
if (!got_hit) {

    if (is_hit) {

        image_speed = 0.2;

        // Lancer l’animation une seule fois
        if (!coin_animation) {
            coin_animation = true;
            sprite_index = Q_block_dead;
            got_hit = true;
        }

        // Sortie de la pièce
        if (coin_animation) {
            if (!coin_animation_end) {

                // Création de la pièce qui sort du bloc
                instance_create_layer(x + 8, y - 10, "obj", fake_coin_on_q_block);
                with (oPlayer) coins += 1;


                // Son
                audio_play_sound(coin_sound, 2, false);

                // On marque que c’est fait
                coin_animation_end = true;
            }
        }

    } else {
        sprite_index = inv_block;
    }
}
