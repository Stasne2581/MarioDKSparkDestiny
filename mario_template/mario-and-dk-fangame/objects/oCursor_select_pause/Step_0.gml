/// --- PAUSE MENU STEP EVENT --- ///

// ─────────────────────────
// SORTIE SI PAS EN PAUSE
// ─────────────────────────
if (!global.is_paused) {
    pause_first_frame = false;
    slide_in_progress = true;
    pause_menu_offset_x = 0;
    global.level_pause_menu_offset_x = 0;
    pause_submenu = "none";
    pause_closing = false;
    pause_close_requested = false;
    pause_close_progress = 0;
    pause_entry_timer = 0;
    exit;
}

// ─────────────────────────
// INIT PREMIÈRE FRAME
// ─────────────────────────
if (!pause_first_frame) {
    pause_first_frame = true;
    slide_in_progress = true;
    cursor_index = 0;
    menu_state = "main";
    pause_submenu = "none";
    controls_offset_y = display_get_gui_height();
    pause_menu_offset_x = 0;
    pause_menu_transition_progress = 1;
    global.level_pause_menu_offset_x = 0;
    pause_closing = false;
    pause_close_requested = false;
    pause_close_progress = 0;
    pause_entry_timer = 0;
    if (!variable_instance_exists(id, "pause_entry_duration")) pause_entry_duration = max(1, round(room_speed * 0.34));

    if (instance_exists(oControls)) {
        controls.rebinding_index = -1;
        controls.block_all_input = false;
    }

    for (var i = 0; i < array_length(menu_buttons); i++) {
        if (i < 2) menu_buttons[i].x = -620;
        else menu_buttons[i].y = display_get_gui_height() + 75;
    }

    indicator_x = menu_buttons[0].x - 70;
    indicator_y = menu_buttons[0].y;
    indicator_target_x = indicator_x;
    indicator_target_y = indicator_y;
}

if (!variable_instance_exists(id, "pause_entry_timer")) pause_entry_timer = 0;
if (!variable_instance_exists(id, "pause_entry_duration")) pause_entry_duration = max(1, round(room_speed * 0.34));
pause_entry_timer = min(pause_entry_duration, pause_entry_timer + 1);

function _level_pause_begin_close(_play_sound) {
    if (pause_closing) return;

    pause_closing = true;
    pause_close_requested = false;
    pause_close_progress = 0;
    menu_state = "closing";
    slide_in_progress = false;

    if (_play_sound) {
        audio_play_sound(pause_menu_exit, 4, false);
    }
}

if (pause_close_requested) {
    _level_pause_begin_close(true);
}

if (pause_closing) {
    pause_close_progress = min(1, pause_close_progress + 1 / pause_close_duration);

    var _close_p = pause_close_progress;
    var _close_back = _close_p * _close_p * (2.45 * _close_p - 1.45);
    var _close_bounce = sin(_close_p * 6.28318) * (1 - _close_p) * 0.055;
    var _close_ease = clamp(_close_back + _close_bounce, 0, 1.18);

    pause_menu_offset_x = -pause_menu_offscreen_x * _close_ease;
    global.level_pause_menu_offset_x = pause_menu_offset_x;

    if (_close_p >= 1) {
        pause_closing = false;
        pause_close_requested = false;
        pause_close_progress = 0;
        pause_entry_timer = 0;
        pause_first_frame = false;
        pause_submenu = "none";
        menu_state = "main";
        pause_menu_offset_x = 0;
        global.level_pause_menu_offset_x = 0;
        global.is_paused = false;
        scr_game_options_apply_audio(1);
    }

    exit;
}

// ─────────────────────────
// SLIDE DES BOUTONS
// ─────────────────────────
var all_slid_in = true;
for (var i = 0; i < array_length(menu_buttons); i++) {
    var btn = menu_buttons[i];

    if (i < 2) btn.x = lerp(btn.x, btn.target_x, slide_speed);
    else btn.y = lerp(btn.y, btn.target_y, slide_speed);

    if (i < 2 && abs(btn.x - btn.target_x) > 0.5) all_slid_in = false;
    if (i >= 2 && abs(btn.y - btn.target_y) > 0.5) all_slid_in = false;

    menu_buttons[i] = btn;
}
slide_in_progress = !all_slid_in;

// ─────────────────────────
// INDICATEUR
// ─────────────────────────
if (!slide_in_progress) {
    var btn = menu_buttons[cursor_index];
    indicator_target_x = btn.x - 70;
    indicator_target_y = btn.y;
}

indicator_x = lerp(indicator_x, indicator_target_x, indicator_slide_speed);
indicator_y = lerp(indicator_y, indicator_target_y, indicator_slide_speed);

// ─────────────────────────
// INPUT (GLOBAL UNIQUEMENT)
// ─────────────────────────
var upKey     = global.key_up;
var downKey   = global.key_down;
var leftKey   = global.key_left;
var rightKey  = global.key_right;
var selectKey = global.key_select;
var touchKey = scr_gui_touch_pressed();

// ─────────────────────────
// 🔥 BLOQUE TOUT SI REBIND
// ─────────────────────────
if (controls != noone && instance_exists(oControls) && controls.block_all_input) {
    return; // IMPORTANT → pas exit, sinon surface bug
}

// ─────────────────────────
// NAVIGATION MENU PRINCIPAL
// ─────────────────────────
if (menu_state == "main" && !slide_in_progress) {

    if (!is_undefined(touchKey)) {
        var _btn_scale = variable_instance_exists(id, "pause_button_scale") ? pause_button_scale : 0.82;
        var _menu_offset_x = variable_instance_exists(id, "pause_menu_offset_x") ? pause_menu_offset_x : 0;

        for (var _touch_i = 0; _touch_i < array_length(menu_buttons); _touch_i++) {
            var _touch_btn = menu_buttons[_touch_i];
            var _touch_w = sprite_get_width(_touch_btn.sprite) * _btn_scale;
            var _touch_h = sprite_get_height(_touch_btn.sprite) * _btn_scale;

            if (is_struct(_touch_btn) && variable_struct_exists(_touch_btn, "custom_w")) _touch_w = _touch_btn.custom_w;
            if (is_struct(_touch_btn) && variable_struct_exists(_touch_btn, "custom_h")) _touch_h = _touch_btn.custom_h;

            if (scr_gui_point_in_rect(touchKey, _touch_btn.x + _menu_offset_x - _touch_w, _touch_btn.y - _touch_h * 0.5, _touch_w, _touch_h)) {
                cursor_index = _touch_i;
                selectKey = true;
                nav_cooldown = 0;
                break;
            }
        }
    }

    if (nav_cooldown <= 0) {

        if (cursor_index <= 1) {
            if (upKey && cursor_index == 1) cursor_index = 0;
            if (downKey && cursor_index == 0) cursor_index = 1;
            else if (downKey && cursor_index == 1) cursor_index = 2;
        } else {
            if (leftKey && cursor_index > 2) cursor_index--;
            if (rightKey && cursor_index < array_length(menu_buttons) - 1) cursor_index++;
            if (upKey) cursor_index = 1;
        }

        if (upKey || downKey || leftKey || rightKey) {
            nav_cooldown = nav_delay;
        }
    }

    if (selectKey && nav_cooldown <= 0) {
        switch (cursor_index) {
            case 0:
                _level_pause_begin_close(true);
            break;

            case 1:
                audio_play_sound(pause_menu_exit, 4, false);
                global.is_paused = false;
                scr_game_options_apply_audio(1);
                room_goto(menu_transition_1);
            break;

            case 2:
                audio_play_sound(pause_menu_exit, 4, false);
                global.is_paused = false;
                global.saved_room = room;
                global.checkpoint_active = false;
                scr_game_options_apply_audio(1);
                room_goto(menu_transition_pause);
            break;

            case 3:
                audio_play_sound(other_menu_switch, 4, false);
                pause_submenu = "rebind";
                menu_state = "controls_enter";
                pause_menu_transition_progress = 0;
                scr_controls_menu_begin_horizontal();
            break;

            case 4:
                audio_play_sound(other_menu_switch, 4, false);
                pause_submenu = "options";
                menu_state = "controls_enter";
                pause_menu_transition_progress = 0;
                scr_options_menu_begin_horizontal();
            break;
        }

        nav_cooldown = nav_delay;
    }
}

// ─────────────────────────
// TRANSITION HORIZONTALE VERS / DEPUIS LE REBIND
// ─────────────────────────
if (menu_state == "controls_enter" || menu_state == "controls_exit") {
    pause_menu_transition_progress = min(1, pause_menu_transition_progress + 1 / pause_menu_transition_duration);

    var _p = pause_menu_transition_progress;
    var _c1 = 1.72;
    var _c3 = _c1 + 1;
    var _ease = 1 + _c3 * power(_p - 1, 3) + _c1 * power(_p - 1, 2);
    var _offscreen = pause_menu_offscreen_x;
    var _submenu_options = variable_instance_exists(id, "pause_submenu") && pause_submenu == "options";

    if (menu_state == "controls_enter") {
        pause_menu_offset_x = -_offscreen * _ease;
        if (_submenu_options) {
            options_menu_offset_x = -_offscreen * (1 - _ease);
        } else {
            controls_menu_offset_x = -_offscreen * (1 - _ease);
        }

        if (_p >= 1) {
            pause_menu_offset_x = -_offscreen;
            if (_submenu_options) {
                options_menu_offset_x = 0;
            } else {
                controls_menu_offset_x = 0;
            }
            menu_state = "controls";
        }
    } else {
        pause_menu_offset_x = -_offscreen * (1 - _ease);
        if (_submenu_options) {
            options_menu_offset_x = -_offscreen * _ease;
        } else {
            controls_menu_offset_x = -_offscreen * _ease;
        }

        if (_p >= 1) {
            pause_menu_offset_x = 0;
            if (_submenu_options) {
                options_menu_offset_x = -_offscreen;
            } else {
                controls_menu_offset_x = -_offscreen;
            }
            controls_offset_y = display_get_gui_height();
            menu_state = "main";
            pause_submenu = "none";
            nav_cooldown = nav_delay;
        }
    }
}

global.level_pause_menu_offset_x = pause_menu_offset_x;

// ─────────────────────────
// MENU CONTROLS
// ─────────────────────────
if (menu_state == "controls") {
    var _close_controls = keyboard_check_pressed(vk_escape)
        || scr_bind_back_pressed();

    var _submenu_is_options = variable_instance_exists(id, "pause_submenu") && pause_submenu == "options";
    var _submenu_done = _submenu_is_options ? scr_options_menu_step(_close_controls) : scr_controls_menu_step(_close_controls);

    if (_submenu_done) {
        menu_state = "controls_exit";
        pause_menu_transition_progress = 0;
        controls_menu_exit_progress = 0;
        options_menu_exit_progress = 0;
        nav_cooldown = nav_delay;
    }
}

// ─────────────────────────
// COOLDOWN NAV
// ─────────────────────────
if (nav_cooldown > 0) nav_cooldown--;

// ─────────────────────────
// SURFACE PAUSE
// ─────────────────────────
if (pause_surface == -1 || !surface_exists(pause_surface)) {
    pause_surface = surface_create(display_get_gui_width(), display_get_gui_height());
    surface_set_target(pause_surface);
    draw_clear_alpha(c_black, 0);
    draw_self();
    surface_reset_target();
}
