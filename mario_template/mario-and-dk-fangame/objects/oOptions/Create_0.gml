/// --- Create Event oOptions ---


depth = -100;
visible = true;
image_alpha = 1;

// --- Position finale ---
target_y = y;

// --- Départ hors écran (en bas) ---
y = room_height + sprite_height;

delay_time  = room_speed * 0.9; // 0.7 seconde

// --- Slide vertical ---
slide_speed = 0.12;
slide_out_done = false;

