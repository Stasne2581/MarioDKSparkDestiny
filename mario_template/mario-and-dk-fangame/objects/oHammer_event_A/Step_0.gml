if (is_touched == true) {
    if (room == level_1_1__1) {
        // Récupère l'instance de l'objet obj_event_test
        var ev = instance_find(obj_event_test, 0);
        if (ev != noone) {
            // Initialise un mouvement fluide de 120 pixels vers le bas
            ev.target_y = ev.y + 120;
            ev.moving_down = true;
        }
    }
    if (room == level_1_A1__1) {
        // Récupère l'instance de l'objet obj_event_test
        var ev = instance_find(obj_event_test, 0);
        if (ev != noone) {
            // Initialise un mouvement fluide de 120 pixels vers le bas
            ev.target_y = ev.y + 120;
            ev.moving_down = true;
        }
    }
    if (room == level_1_2__1) {
    var ev2 = instance_find(obj_event_lvl1_2, 0);
    if (ev2 != noone && !ev2.move_triggered) {
        
        ev2.target_y = ev2.y - 120; // 40 px vers le haut
        ev2.speed_y  = 1;          // vitesse moyenne
        ev2.moving_up = true;
        ev2.move_triggered = true; // ← empêche de relancer le mouvement
    }
}

    
    
    
    
    
    
    
    
    // bouton hammer
    if button_got_pressed = false {
        audio_play_sound(switch_button_sound, 2, false)
        button_got_pressed = true
        if already_pressed = false {
            sprite_index = hammer_switch_on
            already_pressed = true
        }
    }

}

