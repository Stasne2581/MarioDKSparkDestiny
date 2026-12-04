// --- Texte de niveau ---
level_text = "1 - A";

// --- Fade ---
fade_alpha = 0;
fade_speed = 0.04;

// --- Timer pour l'affichage ---
display_time = room_speed * 3; // 3 secondes
timer = 0;

// --- State ---
state = 0; // 0 = fade in | 1 = wait | 2 = fade out

// --- Police ---
draw_font = Fontgame_copyright;

// --- Room cible ---
target_room = level_1_A1__1;

// --- Récupération du joueur ---
pl = instance_find(oPlayer, 0);

music_volume = 1; // volume actuel de la musique
