function scr_water_follow_mario(){

/// scr_water_follow()

// --- Vérifie si Donkey Kong est dans l’eau ---
var dk = instance_find(oDonkey_kong, 0);
if (dk == noone) exit; // si DK n'existe pas, on quitte

var dk_in_water = place_meeting(dk.x, dk.y, oWater);

// --- Si Donkey Kong est dans l’eau ---
if (dk_in_water) {
    dk.grav = gravity_water;

    // --- Vérifie si DK nage vers le haut ---
    var dk_swims = false;
    if (keyboard_check(vk_up) || scr_gamepad_button_check(gp_face1)) {
        dk.yspd = -1;
        dk_swims = true;
    }

    

    // --- Mario imite DK après 30 frames ---
    if (!variable_instance_exists(self, "mario_swim_timer")) {
        mario_swim_timer = -1;
    }

    // Si DK nage → démarre le compte à rebours
    if (dk_swims) {
        mario_swim_timer = 30;
    }

    // Décompte avant que Mario nage à son tour
    if (mario_swim_timer > 0) {
        mario_swim_timer -= 1;

        if (mario_swim_timer == 0) {
            // Mario nage
            grav = gravity_water;
            yspd = -1; // même vitesse de nage
            //sprite_index = mario_swim; // sprite optionnel
            //audio_play_sound(mario_swim_sfx, 1, false); // son optionnel
        }
    }

} else {
    // --- DK n’est plus dans l’eau ---
    dk.grav = gravity_normal;
    grav = gravity_normal;


    mario_swim_timer = -1; // reset
}




}