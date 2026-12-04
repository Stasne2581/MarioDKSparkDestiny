y_start = y; // Position initiale
vspd = 0;    // Vitesse verticale

state = 0;   // État actuel du cycle
timer = 0;   // Pour les pauses

speed_factor = 0.25; // 1 = vitesse normale, 0.5 = 2x plus lent, 0.25 = 4x plus lent
cycle_time_scale = 1 / max(speed_factor, 0.01);

// Même pattern qu'avant, mais en interpolation fluide.
rise_small_duration = max(1, round(16 * cycle_time_scale));
dip_duration = max(1, round(16 * cycle_time_scale));
rise_big_duration = max(1, round(32 * cycle_time_scale));
drop_duration = max(1, round((160 / 8) * cycle_time_scale));
return_duration = max(1, round((128 / 6) * cycle_time_scale));
pause_duration = room_speed * 1;

motion_from_y = y;
motion_to_y = y;
motion_timer = 0;
motion_duration = 1;
motion_curve = 0;
state_initialized = false;
