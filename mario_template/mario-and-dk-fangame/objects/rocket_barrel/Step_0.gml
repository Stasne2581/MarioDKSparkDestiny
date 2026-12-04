

// ─────────────────────────────
// COLLISIONS
// ─────────────────────────────
if (place_meeting(x + speed_x, y, oWall)) {
    instance_destroy();
    oPlayer.visible = true;
    global.inRocket = false;
    global.rocketactive = false;
}

if (place_meeting(x, y, oPlayer)) {
    oPlayer.visible = false;
    global.inRocket = true;
}

// Activation joueur
global.oPlayeractive = !global.inRocket;

if (global.inRocket && !global.rocketactive) {

    if (keyboard_check(vk_up)) {

        // on accumule le temps
        start_hold_time++;

        // shake pendant la charge
        shake_x = irandom_range(-shake_strength, shake_strength);
        shake_y = irandom_range(-shake_strength, shake_strength);

        // démarrage validé
        if (start_hold_time >= start_hold_max && !global.launchingrocket) {
        global.launchingrocket = true;
        launch_progress = 0;
        vy = 0;
}

}


    } else {
        // relâchement = reset
        start_hold_time = 0;
        shake_x = 0;
        shake_y = 0;
    }


if (global.launchingrocket) {

    // interpolation de l'angle vers -90 (sens correct)
    image_angle += (base_angle - image_angle) * launch_lerp;

    // déplacement selon l'angle (courbe vers le HAUT)
    var mx = lengthdir_x(launch_speed, image_angle);
    var my = lengthdir_y(launch_speed, image_angle);

    x += mx;
    y += my;

    // fin de la séquence
    if (abs(image_angle - base_angle) < 1) {
        image_angle = base_angle;
        global.launchingrocket = false;
        global.rocketactive = true;
    }

    exit;
}




if global.rocketactive = true {
// Avance automatique
x += speed_x;
if song_played = false {
    audio_stop_all()
    audio_play_sound(rocket_barrel_song, 1, false, 2)
    song_played = true
}
// Contrôle vertical progressif
if (keyboard_check(vk_up)) {
    vy -= thrust;
} else {
    vy += grav;
}

// Clamp vitesse verticale
vy = clamp(vy, max_up, max_down);

// Applique le mouvement
y += vy;

    
// ratio vertical (-1 à 1)
var t = vy / max_down;
t = clamp(t, -1, 1);

// angle cible ABSOLU
var target_angle = base_angle - (t * angle_max);


// interpolation
image_angle = image_angle + (target_angle - image_angle) * angle_lerp;

    
}

