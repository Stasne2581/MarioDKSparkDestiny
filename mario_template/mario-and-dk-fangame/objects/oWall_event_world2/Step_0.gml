// 2️⃣ Détection du joueur
if (place_meeting(x, y, oPlayer_world)) {
    if (room == worldmap1) {
        if (global.height_player_z == 499) {
                global.collisions_layer = 2;
            }
    }
}

// 2️⃣ Détection du joueur
if (!place_meeting(x, y, oPlayer_world)) {
    if (room == worldmap1) {
        if (global.height_player_z == 499) {
                global.collisions_layer = 0;
            }
    }
}
