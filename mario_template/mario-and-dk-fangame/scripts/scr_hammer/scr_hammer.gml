function scr_hammer_attack() {
    if (global.have_hammer) {

        // --- Gestion du cooldown ---
        if (hammer_cooldown > 0) hammer_cooldown--;

        // --- Declenchement de l'attaque ---
        if (global.key_ability_mario && !is_hammer_attacking && hammer_cooldown <= 0) {
            is_hammer_attacking = true;
            hammer_timer = 60;          // duree totale
            hammer_cooldown = 35;       // delai avant prochaine attaque
            hammer_freezing = false;
            hammer_freezing2 = false;
            hammer_freeze_timer = 0;
            hammer_freeze_timer2 = 0;

            // Sprite et animation
            sprite_index = going_left ? spr_mario_hammer_l : spr_mario_hammer;
            image_index = 0;
            image_speed = 0.4;
        }

        // --- Si on n'attaque pas, on quitte ---
        if (!is_hammer_attacking) return;

        // --- Freeze sur la premiere frame (frame 0) ---
        if (!hammer_freezing2 && image_index == 0) {
            hammer_freezing2 = true;
            hammer_freeze_timer2 = 6;
            image_speed = 0;
        } else if (hammer_freezing2) {
            if (hammer_freeze_timer2 > 0) {
                hammer_freeze_timer2--;
                image_index = 0;
                image_speed = 0;
            } else {
                hammer_freezing2 = false;
                image_speed = 0.45;
                image_index = 1;
            }
        }

        // --- Freeze sur la frame 6 (derniere frame du coup) ---
        if (!hammer_freezing && image_index >= 6) {
            hammer_freezing = true;
            hammer_freeze_timer = 8;
            image_index = 6;
            image_speed = 0;
        } else if (hammer_freezing) {
            if (hammer_freeze_timer > 0) {
                hammer_freeze_timer--;
                image_index = 6;
                image_speed = 0;
            } else {
                hammer_freezing = false;
                image_speed = 0.25;
                image_index = 6.01;
            }
        }

        // --- Timer global ---
        hammer_timer--;
        if (hammer_timer <= 0) {
            is_hammer_attacking = false;
            hammer_freezing = false;
            hammer_freeze_timer = 0;
            hammer_freezing2 = false;
            hammer_freeze_timer2 = 0;
            image_speed = 0;
            sprite_index = going_left ? mario_idle_l : mario_idle;
            return;
        }

        // --- Detection de coup sur la frame 6 ---
        if (floor(image_index) == 6) {
            var hitbox_x1, hitbox_x2;
            if (going_left) {
                hitbox_x1 = x - 40;
                hitbox_x2 = x - 8;
            } else {
                hitbox_x1 = x + 8;
                hitbox_x2 = x + 40;
            }

            var hit_top = y - 20;
            var hit_bottom = y + 20;

            // Ennemis
            var enemy_list = ds_list_create();
            var enemy_count = collision_rectangle_list(hitbox_x1, hit_top, hitbox_x2, hit_bottom, oEnemyParent, false, true, enemy_list, false);

            for (var i = 0; i < enemy_count; i++) {
                var hit_enemy = enemy_list[| i];

                with (hit_enemy) {
                    if (!is_dead) {
                        if (variable_instance_exists(id, "hp")) hp = 1;
                        is_dead = true;

                        if (object_index == obj_goomba) {
                            sprite_index = spr_goomba_dead;
                            image_speed = 0;
                            yspd = -5;
                            alarm[0] = 180;
                        } else {
                            alarm[0] = 60;
                        }

                        scr_enemy_combo_register(other);
                    }
                }
            }

            ds_list_destroy(enemy_list);

            var crate_list = ds_list_create();
            var crate_count = collision_rectangle_list(hitbox_x1, hit_top, hitbox_x2, hit_bottom, oCrate, false, true, crate_list, false);

            for (var c = 0; c < crate_count; c++) {
                var hit_crate = crate_list[| c];
                if (hit_crate != noone && instance_exists(hit_crate)) hit_crate.crate_destroyed = true;
            }

            ds_list_destroy(crate_list);

            // Hammer events
            var event_list = ds_list_create();
            var event_count = 0;
            event_count += collision_rectangle_list(hitbox_x1, hit_top, hitbox_x2, hit_bottom, oHammer_event_A, false, true, event_list, false);
            event_count += collision_rectangle_list(hitbox_x1, hit_top, hitbox_x2, hit_bottom, oHammer_event_B, false, true, event_list, false);
            event_count += collision_rectangle_list(hitbox_x1, hit_top, hitbox_x2, hit_bottom, oHammer_event_C, false, true, event_list, false);
            event_count += collision_rectangle_list(hitbox_x1, hit_top, hitbox_x2, hit_bottom, oHammer_event_D, false, true, event_list, false);
            event_count += collision_rectangle_list(hitbox_x1, hit_top, hitbox_x2, hit_bottom, oHammer_event_E, false, true, event_list, false);

            for (var j = 0; j < event_count; j++) {
                var hit_event = event_list[| j];
                with (hit_event) is_touched = true;
            }

            ds_list_destroy(event_list);
        }

        // --- Fin normale de l'attaque ---
        if (image_index >= image_number - 1 && !hammer_freezing) {
            is_hammer_attacking = false;
            image_speed = 0;
            sprite_index = going_left ? mario_idle_l : mario_idle;
        }
    }
}
