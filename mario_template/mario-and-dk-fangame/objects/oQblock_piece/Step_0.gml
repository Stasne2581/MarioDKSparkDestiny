// --- Sauvegarde position précédente
var prev_y = y;

// --- Détection du joueur qui frappe le bloc ---
if (!got_hit) {
    var p = instance_place(x, y + 1, oPlayer);
    if (p == noone) {
        p = instance_place(x, y + 1, oDonkey_kong);
    }

    var hit_from_below = false;
    var ground_pound_hit = false;

    if (p != noone) {
        hit_from_below = variable_instance_exists(p, "yspd") && p.yspd < 0 && p.y < y;
        ground_pound_hit = (
            (variable_instance_exists(p, "is_air_attacking")
                && p.is_air_attacking
                && p.air_attack_type == "ground_pound")
            || (variable_instance_exists(p, "ground_pound_landing")
                && p.ground_pound_landing)
        );
    }

    if (p != noone && (hit_from_below || ground_pound_hit)) {
        is_hit = true;
        hit_from_ground_pound = ground_pound_hit;
        anim_timer = 6;

        if (hit_from_below && variable_instance_exists(p, "yspd")) {
            p.yspd = 0;
        }
    }
}

// --- Animation du bloc ---
if (anim_timer > 0) {
    var rebound_height = 4;

    if (hit_from_ground_pound) {
        y = y_start;
    } else {
        if (anim_timer > 2) y = y_start - rebound_height;
        else y = y_start;
    }

    anim_timer--;
}

// --- Déplacer Mario si nécessaire ---
var delta_y = y - prev_y;
if (delta_y != 0 && !hit_from_ground_pound) {
    var m = instance_place(x, y - 1, oPlayer);
    if (m != noone) m.y += delta_y;

    var dk = instance_place(x, y - 1, oDonkey_kong);
    if (dk != noone) dk.y += delta_y;
}

// --- Lancer l’animation et sortie de la pièce une seule fois ---
if (is_hit && !coin_animation) {
    coin_animation = true;
    sprite_index = Q_block_dead;
    image_index = 0;
    image_speed = 0;
    got_hit = true;

    // Création de la pièce
    instance_create_layer(x + 8, y - 10, "obj", fake_coin_on_q_block);
    global.coins += 1;

    // Son
    audio_play_sound(coin_sound, 2, false);

    coin_animation_end = true;
}

// Bloc normal si jamais frappé
if (!got_hit) {
    if (sprite_index != Q_block) {
        sprite_index = Q_block;
        image_index = 0;
    }
    image_speed = 0.8;
}

// Nettoyage
if (anim_timer <= 0) hit_from_ground_pound = false;

scr_online_track_block_state(id);
