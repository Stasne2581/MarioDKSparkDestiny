// Taille caméra normale (ancienne)
camW_normal = 480;
camH_normal = 270;

// Taille caméra rocket (plus large)
camW_rocket = 960;
camH_rocket = 525;

// Taille actuelle (interpolée)
camWidth = camW_normal;
camHeight = camH_normal;

// Position cible
xToo = x;
yToo = y;

controlled_oPlayer = true

// Taille caméra normale (ancienne)
camW_normal = 480;
camH_normal = 270;

// Taille caméra rocket (plus large)
camW_rocket = 960;
camH_rocket = 525;



// Position cible
xToo = x;
yToo = y;

// Contrôle
controlled_oPlayer = true;
global.inRocket = false;

// Vitesse de transition du zoom
cam_zoom_lerp = 0.12;

// Initialisation des variables globales utilisées par oCamera
if (!variable_global_exists("camera_zoom_target")) {
    global.camera_zoom_target   = 1;
    global.camera_zoom_focus_x  = x;
    global.camera_zoom_focus_y  = y;
}

free_cam = false;
free_cam_speed = 4;
global.players_visible = true;
