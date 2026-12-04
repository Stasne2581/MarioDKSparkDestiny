function scr_water_follow_dk(){


/// scr_water_follow()

// --- Vérifie si Mario est dans l’eau ---
var in_water = place_meeting(x, y, oWater);

// --- Récupère Mario ---
var mario_bros3 = instance_find(oPlayer, 0);

if (in_water) {
    grav = gravity_water;

    // --- Mario nage vers le haut ---
    var mario_swims = false;
    if (keyboard_check(vk_up) || scr_gamepad_button_check(gp_face1)) {
        yspd = -1; // vitesse de nage
        mario_swims = true;
    }


    // --- Gestion du saut de DonkeyKong ---
    if (!variable_instance_exists(self, "dk_swim_timer")) {
        dk_swim_timer = -1;
    }

    // Si Mario nage → déclenche le compte à rebours
    if (mario_swims) {
        dk_swim_timer = 30;
    }

    // Décompte avant le saut de DK
    if (dk_swim_timer > 0) {
        dk_swim_timer -= 1;

        if (dk_swim_timer == 0) {
            var dk = instance_find(oDonkey_kong, 0);
            if (dk != noone) {
                dk.grav = gravity_water;
                dk.yspd = -1; // même vitesse de nage que Mario
                //dk.sprite_index = dk_swim; // sprite optionnel
                //audio_play_sound(dk_swim_sfx, 1, false); // son optionnel
            }
        }
    }

} else {
    // --- Quand Mario sort de l’eau ---
    grav = gravity_normal;
    

    dk_swim_timer = -1; // reset
}



}