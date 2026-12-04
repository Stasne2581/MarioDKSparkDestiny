// --- Détection du joueur qui frappe le bloc ---
var p = instance_place(x, y + 1, oPlayer);
var player_below = (p != noone && p.yspd < 0 && p.y < y);
var ground_pound_hit = (p != noone)
    && variable_instance_exists(p, "is_air_attacking")
    && p.is_air_attacking
    && p.air_attack_type == "ground_pound";

// --- Front montant : nouveau coup uniquement quand le joueur commence à frapper ---
if ((player_below && !prev_player_below) || ground_pound_hit || is_hit) {

    // Déclenchement du rebond
    anim_timer = 5;
    hit_from_ground_pound = ground_pound_hit;

    // Compteur de coups
    hits += 1;

    // --- Pièce et coin seulement au premier coup ---
    if (hits == 1) {
        instance_create_layer(x + 8, y_start - 20, "obj", fake_coin_on_q_block);
        global.coins += 1;
        audio_play_sound(coin_sound, 2, false);
    }
}

// --- Animation du rebond ---
if (anim_timer > 0) {
    var rebound_height = 4;
    if (hit_from_ground_pound) {
        y = y_start;
    } else if (anim_timer > 2) {
        y = y_start - rebound_height; // monte
    } else {
        y = y_start;                  // redescend
    }
    anim_timer -= 1;
} else {
    y = y_start;
}

// --- Sprite du bloc ---
if (hits < 5) {
    sprite_index = spr_Brick_no_hit;
} else {
    sprite_index = Q_block_dead;
}

// --- Update pour le prochain Step ---
prev_player_below = player_below;
is_hit = false;
if (anim_timer <= 0) hit_from_ground_pound = false;
