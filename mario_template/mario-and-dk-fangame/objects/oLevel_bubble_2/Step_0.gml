if (variable_global_exists("start_menu_active") && global.start_menu_active) {
    exit;
}

if (variable_global_exists("world_map_paused") && global.world_map_paused) {
    exit;
}

if (variable_global_exists("world_map_level_entry_lock") && global.world_map_level_entry_lock > 0) {
    exit;
}

// --- index du niveau ---
var level_index = -1;

for (var i = 0; i < array_length(global.level_names); i++)
{
    if (global.level_names[i] == level_room)
    {
        level_index = i;
        break;
    }
}

if (level_index == -1) exit;


// ─────────────────────────────
// DÉBLOQUAGE (basé sur niveau précédent)
// ─────────────────────────────
if (level_index > 0)
{
    if (global.level_completed[level_index - 1] == 2)
    {
        if (global.level_completed[level_index] == 0)
        {
            global.level_completed[level_index] = 1;
        }
    }
}


// ─────────────────────────────
// ÉTAT VISUEL
// ─────────────────────────────
var state = global.level_completed[level_index];
level2done = (state == 2);

if (state == 2)
{
    image_index = 2;
}
else if (state == 1)
{
    image_index = 1;
}
else
{
    image_index = 0;
}


// ─────────────────────────────
// COLLISION + INPUT
// ─────────────────────────────
var _online_client = scr_online_gameplay_active() && global.online_role == "client";
if (!_online_client && !transition_started && scr_world_level_bubble_player_near(id, 96))
{
    if (state >= 1) // débloqué ou terminé
        {
            if (scr_world_level_select_pressed())
            {
                if (instance_exists(oWorldMapPauseMenu)) {
                    global.level_entry_bubble_id = id;
                    with (oWorldMapPauseMenu) {
                        menu_open = true;
                        menu_mode = "level_entry";
                        bubble_id = other.id;
                        menu_index = 0;
                        menu_select_cooldown = 8;
                        global.world_map_paused = true;
                        global.is_paused = true;
                    }
                }
            }
        }
}


// ─────────────────────────────
// TRANSITION
// ─────────────────────────────
if (transition_started && !transition_finished)
{
    transition_image += transition_speed;

    music_gain = max(0, music_gain - music_fade_speed);
    scr_game_options_apply_audio(music_gain);

    if (transition_image >= sprite_get_number(transition_sprite) - 1)
    {
        transition_finished = true;

        scr_game_options_apply_audio(0);
        audio_stop_all();
        global.checkpoint_active = false;
        global.coop_level_spawn_sync_room = noone;

        scr_online_sync_room_goto(target_room);
    }
}
