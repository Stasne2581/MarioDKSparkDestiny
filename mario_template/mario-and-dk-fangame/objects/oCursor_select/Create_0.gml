/// --- Create Event oCursor_select ---


depth = -200;
visible = true;

// --- Position finale ---
target_y = y;

// --- Départ hors écran (bas) ---
y = room_height + sprite_height;

// --- Timers ---

slide_delay = room_speed * 0.7; // 0.7 seconde

// --- Slide ---
slide_speed_y = 0.12;



// --- Navigation ---
nav_delay    = 8;
nav_cooldown = 0;
cursor_play  = true;

// --- Sortie ---
next_room = noone;
