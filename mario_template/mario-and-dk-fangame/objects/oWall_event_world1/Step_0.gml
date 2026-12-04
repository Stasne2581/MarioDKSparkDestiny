



// 2️⃣ Détection du joueur
if (place_meeting(x, y, oPlayer_world)) {
    if (room == worldmap1) {
        // Si la touche "haut" est pressée
        if (keyboard_check(vk_up) || (scr_gamepad_axis_value(gp_axislv) < -0.5)) {
            // Descente progressive à vitesse constante
            if (global.height_player_z > 420) {
                global.height_player_z -= 2; // vitesse par frame
                global.collisions_layer = 1

                // Vérifie si on a atteint ou dépassé -80
                if (global.height_player_z <= 420) {
                    global.height_player_z = 420; // bloquer à la valeur cible
                    global.collisions_layer = 2
                }
                
                // On peut mettre à jour la couche après le début de la descente
                
            }
        }
    }
}
    
    
// 2️⃣ Détection du joueur
if (place_meeting(x, y, oPlayer_world)) {
    if (room == worldmap1) {
        // Si la touche "haut" est pressée
        if (keyboard_check(vk_down) || (scr_gamepad_axis_value(gp_axislv) > 0.5)) {
            // Descente progressive à vitesse constante
            if (global.height_player_z < 499) {
                global.height_player_z += 2; // vitesse par frame
                global.collisions_layer = 1

                // Vérifie si on a atteint ou dépassé -80
                if (global.height_player_z >= 499) {
                    global.height_player_z = 499; // bloquer à la valeur cible
                    global.collisions_layer = 0
                }
                
                // On peut mettre à jour la couche après le début de la descente
                
            }
        }
    }
}