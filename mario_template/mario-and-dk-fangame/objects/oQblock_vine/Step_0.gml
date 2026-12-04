// Sauvegarde position précédente
var prev_y = y;

if (!got_hit) {
    var hitter = scr_block_find_hitter(id, 8, 10);

    if (hitter != noone) {
        var hit_from_below = scr_block_hitter_from_below(hitter, id);
        var shell_from_below = scr_block_shell_hits_from_below(hitter, id, 8, 10);
        var shell_hit = scr_block_hitter_is_shell(hitter);
        var ground_pound_hit = scr_block_hitter_ground_pound(hitter);

        if (hit_from_below || shell_from_below || shell_hit || ground_pound_hit) {
            is_hit = true;
            got_hit = true;
            hit_from_ground_pound = ground_pound_hit;
            anim_timer = max(anim_timer, 10);
            sprite_index = Q_block_dead;
            image_index = 0;
            image_speed = 0;

            if (hit_from_below || shell_from_below) {
                scr_block_stop_hitter_y(hitter);
            }
        }
    }
}

if (is_hit) {
    if (!got_hit) {
        got_hit = true;
        sprite_index = Q_block_dead;
        image_index = 0;
        image_speed = 0;
    }

    sprite_index = Q_block_dead;

    if (!audio_is_playing(q_block_opening) && !champi_spawned) {
        audio_play_sound(q_block_opening, 1, false);
    }
    


    anim_timer--;

    if (anim_timer > 7) {

        

        if (hit_from_ground_pound) {
            y = y_start + 4; // 🔽 vers le bas
            image_index = 1;
            if (vine_instance == noone)
            {
                vine_instance = instance_create_layer(x + 8, y_start + 16, "obj", oVine);
                champi_spawned = true;
            }
        } else {
            y = y_start - 4; // 🔼 vers le haut
            image_index = 1;
            if (vine_instance == noone) {
                vine_instance = instance_create_layer(x + 8, y_start, "obj", oVine);
                champi_spawned = true;
            }
        }

    } else {
        y = y_start;
    }

} else {
    if (sprite_index != Q_block) {
        sprite_index = Q_block;
        image_index = 0;
    }
    image_speed = 0.8;
    y = y_start;
}

// --- 🔑 FAIRE SUIVRE MARIO ---
var delta_y = y - prev_y;

if (delta_y != 0) {
    var m = instance_place(x, y - 2, oPlayer);
    if (m != noone) {
        m.y += delta_y;
    }

    var dk = instance_place(x, y - 2, oDonkey_kong);
    if (dk != noone) {
        dk.y += delta_y;
    }
}

scr_online_track_block_state(id);
