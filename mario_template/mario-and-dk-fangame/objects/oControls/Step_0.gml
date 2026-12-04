/// --- STEP EVENT oControls ---

if (!variable_global_exists("minimized")) global.minimized = false;

function bind_is_gamepad(_bind) {
    return _bind >= 1000 && _bind < 2000;
}

function bind_is_joystick_axis(_bind) {
    return _bind >= 2000 && _bind < 2004;
}

function bind_axis_held(_bind) {
    if (!bind_is_joystick_axis(_bind)) return false;
    var _id = _bind - 2000;
    switch (_id) {
        case 0: return scr_gamepad_axis_value(gp_axislh) < -0.5;
        case 1: return scr_gamepad_axis_value(gp_axislh) > 0.5;
        case 2: return scr_gamepad_axis_value(gp_axislv) < -0.5;
        case 3: return scr_gamepad_axis_value(gp_axislv) > 0.5;
    }
    return false;
}

function bind_button(_bind) {
    return _bind - 1000;
}

function bind_check_pressed(_bind) {
    if (_bind <= 0 || _bind == vk_anykey) {
        return false;
    }

    if (bind_is_joystick_axis(_bind)) {
        return false;
    }

    if (bind_is_gamepad(_bind)) {
        return scr_gamepad_button_check_pressed(bind_button(_bind));
    }

    return keyboard_check_pressed(_bind);
}

function bind_check_held(_bind) {
    if (_bind <= 0 || _bind == vk_anykey) {
        return false;
    }

    if (bind_is_joystick_axis(_bind)) {
        return bind_axis_held(_bind);
    }

    if (bind_is_gamepad(_bind)) {
        return scr_gamepad_button_check(bind_button(_bind));
    }

    return keyboard_check(_bind);
}

function bind_check_released(_bind) {
    if (_bind <= 0 || _bind == vk_anykey) {
        return false;
    }

    if (bind_is_joystick_axis(_bind)) {
        return false;
    }

    if (bind_is_gamepad(_bind)) {
        return scr_gamepad_button_check_released(bind_button(_bind));
    }

    return keyboard_check_released(_bind);
}

if (rebinding_index != -1) {
    block_all_input = true;
    rebind_timer++;

    // Ignore les premières frames pour ne pas capturer le bouton qui a ouvert le rebind.
    if (ignore_input_frames > 0) {
        ignore_input_frames--;
        exit;
    }

    var new_key = -1;

    // clavier
    if (keyboard_check_pressed(vk_anykey)) {
        var last_key = keyboard_lastkey;

        if (last_key != vk_nokey && last_key != vk_anykey) {
            new_key = last_key;
        }
    }

    // gamepad — scan ALL devices & ALL buttons directly
    if (new_key == -1) {
        var _count = scr_gamepad_device_count_safe();
        for (var d = 0; d < _count; d++) {
            if (!scr_gamepad_slot_readable(d)) continue;
            for (var b = 0; b <= 15; b++) {
                if (gamepad_button_check_pressed(d, b)) {
                    new_key = 1000 + b;
                    break;
                }
            }
            if (new_key != -1) break;
        }
        // debug
        if (new_key != -1) show_debug_message("GP CAPTURED: device=" + string(d-1) + " btn=" + string(new_key - 1000) + " key=" + string(new_key));
    }

    // stick analogique
    if (new_key == -1) {
        var _axis_lh = scr_gamepad_axis_value(gp_axislh);
        var _axis_lv = scr_gamepad_axis_value(gp_axislv);
        if (_axis_lh < -0.5) new_key = 2000;
        else if (_axis_lh > 0.5) new_key = 2001;
        else if (_axis_lv < -0.5) new_key = 2002;
        else if (_axis_lv > 0.5) new_key = 2003;
    }

    keyboard_clear(vk_anykey);

    if (new_key == -1) {
        if (rebind_timer >= rebind_max_time) {
            show_debug_message("REBIND TIMEOUT -> ancienne touche conservée");

            rebinding_index = -1;
            block_all_input = false;
            rebind_timer = 0;
            rebind_wait_release = true;
        }

        exit;
    }

    var _rebind_player = variable_global_exists("controls_menu_player") ? global.controls_menu_player : 1;
    var _is_gp_key = (new_key >= 1000);

    // ─ SI UNE TOUCHE EST TROUVÉE, on sauvegarde dans le bon groupe
    if (_rebind_player == 2) {
        // ─ Joueur 2 (toujours clavier pour l'instant)
        switch(rebinding_index) {
            case 0: global.bind_p2_jump          = new_key; break;
            case 1: global.bind_p2_crouch        = new_key; break;
            case 2: global.bind_p2_up            = new_key; break;
            case 3: global.bind_p2_down          = new_key; break;
            case 4: global.bind_p2_left          = new_key; break;
            case 5: global.bind_p2_right         = new_key; break;
            case 6: global.bind_p2_sprint        = new_key; break;
            case 7: global.bind_p2_ability_dk    = new_key; break;
            case 8: global.bind_p2_ability_mario = new_key; break;
            case 9: global.bind_p2_dive          = new_key; break;
            case 10: global.bind_p2_dk_launch    = new_key; break;
            case 11: global.bind_p2_select       = new_key; break;
            case 12: global.bind_p2_world_jump   = new_key; break;
            case 13: global.bind_p2_world_sprint = new_key; break;
            case 14: global.bind_p2_return       = new_key; break;
            case 15: global.bind_p2_map           = new_key; break;
            case 16: global.bind_p2_dk_punch      = new_key; break;
        }
    } else if (_is_gp_key) {
        // ─ Touche manette (new_key >= 1000 → gp binds)
        switch(rebinding_index) {
            case 0: global.bind_gp_jump          = new_key; break;
            case 1: global.bind_gp_crouch        = new_key; break;
            case 2: global.bind_gp_up            = new_key; break;
            case 3: global.bind_gp_down          = new_key; break;
            case 4: global.bind_gp_left          = new_key; break;
            case 5: global.bind_gp_right         = new_key; break;
            case 6: global.bind_gp_sprint        = new_key; break;
            case 7: global.bind_gp_ability_dk    = new_key; break;
            case 8: global.bind_gp_ability_mario = new_key; break;
            case 9: global.bind_gp_dive          = new_key; break;
            case 10: global.bind_gp_dk_launch    = new_key; break;
            case 11: global.bind_gp_select       = new_key; break;
            case 12: global.bind_gp_world_jump   = new_key; break;
            case 13: global.bind_gp_world_sprint = new_key; break;
            case 14: global.bind_gp_return       = new_key; break;
            case 15: global.bind_gp_map           = new_key; break;
            case 16: global.bind_gp_dk_punch      = new_key; break;
        }
    } else {
        // ─ Touche clavier
        switch(rebinding_index) {
            case 0: global.bind_jump          = new_key; break;
            case 1: global.bind_crouch        = new_key; break;
            case 2: global.bind_up            = new_key; break;
            case 3: global.bind_down          = new_key; break;
            case 4: global.bind_left          = new_key; break;
            case 5: global.bind_right         = new_key; break;
            case 6: global.bind_sprint        = new_key; break;
            case 7: global.bind_ability_dk    = new_key; break;
            case 8: global.bind_ability_mario = new_key; break;
            case 9: global.bind_dive          = new_key; break;
            case 10: global.bind_dk_launch    = new_key; break;
            case 11: global.bind_select       = new_key; break;
            case 12: global.bind_world_jump   = new_key; break;
            case 13: global.bind_world_sprint = new_key; break;
            case 14: global.bind_return       = new_key; break;
            case 15: global.bind_map           = new_key; break;
            case 16: global.bind_dk_punch      = new_key; break;
        }
    }

    show_debug_message("KEY SAVED: " + string(new_key));

    // Sync crouch = down (they share the same bind)
    global.bind_crouch = global.bind_down;
    global.bind_gp_crouch = global.bind_gp_down;
    global.bind_p2_crouch = global.bind_p2_down;

    save_binds();

    // ─ RESET
    rebinding_index = -1;
    block_all_input = false;
    rebind_timer = 0;
    rebind_wait_release = true;

    exit;

} else {
    block_all_input = false;
}


    
/// ==========================
/// KEYBOARD INPUTS
/// ==========================
global.key_jump_pressed      = bind_check_pressed(global.bind_jump);
global.key_jump_held         = bind_check_held(global.bind_jump);
global.key_jump_released     = bind_check_released(global.bind_jump);

global.key_crouch_pressed    = bind_check_pressed(global.bind_crouch);
global.key_crouch_held       = bind_check_held(global.bind_crouch);
global.key_crouch_released   = bind_check_released(global.bind_crouch);

global.key_up    = bind_check_held(global.bind_up);
global.key_down  = bind_check_held(global.bind_down);
global.key_left  = bind_check_held(global.bind_left);
global.key_right = bind_check_held(global.bind_right);

global.key_sprint_pressed    = bind_check_pressed(global.bind_sprint);
global.key_sprint_held       = bind_check_held(global.bind_sprint);
global.key_sprint_released   = bind_check_released(global.bind_sprint);

global.key_ability_dk     = bind_check_pressed(global.bind_ability_dk);
global.key_ability_dk_held = bind_check_held(global.bind_ability_dk);
global.key_ability_dk_released = bind_check_released(global.bind_ability_dk);
global.key_ability_mario  = bind_check_pressed(global.bind_ability_mario);

global.key_dive   = bind_check_pressed(global.bind_dive);
global.key_dk_launch_pressed  = bind_check_pressed(global.bind_dk_launch);
global.key_dk_launch_held     = bind_check_held(global.bind_dk_launch);
global.key_dk_launch_released = bind_check_released(global.bind_dk_launch);
global.key_dk_punch_pressed   = bind_check_pressed(global.bind_dk_punch);
global.key_dk_punch_held      = bind_check_held(global.bind_dk_punch);
global.key_dk_punch_released  = bind_check_released(global.bind_dk_punch);
global.key_select = bind_check_pressed(global.bind_select);
global.key_back_pressed = bind_check_pressed(global.bind_sprint);
global.key_pause_pressed = false;
global.key_switch_pressed = false;

global.key_world_jump_pressed  = bind_check_pressed(global.bind_world_jump);
global.key_world_jump_held     = bind_check_held(global.bind_world_jump);
global.key_world_jump_released = bind_check_released(global.bind_world_jump);
global.key_world_sprint_pressed  = bind_check_pressed(global.bind_world_sprint);
global.key_world_sprint_held     = bind_check_held(global.bind_world_sprint);
global.key_world_sprint_released = bind_check_released(global.bind_world_sprint);
global.key_return_pressed          = bind_check_pressed(global.bind_return);
global.key_return_held             = bind_check_held(global.bind_return);
global.key_return_released         = bind_check_released(global.bind_return);

global.key_map_pressed             = bind_check_pressed(global.bind_map);
global.key_map_held                = bind_check_held(global.bind_map);

/// ==========================
/// GAMEPAD INPUTS (from gp binds)
/// ==========================
/// helper: use gp bind if valid (1000-1999), else fallback to hardcoded default
function _gp_pressed(_bind, _fallback) {
    if (_bind >= 1000 && _bind < 2000) return bind_check_pressed(_bind);
    if (_bind >= 2000 && _bind < 2004) return false;
    return scr_gamepad_button_check_pressed(_fallback);
}
function _gp_held(_bind, _fallback) {
    if (_bind >= 1000 && _bind < 2000) return bind_check_held(_bind);
    if (_bind >= 2000 && _bind < 2004) return false;
    return scr_gamepad_button_check(_fallback);
}
function _gp_released(_bind, _fallback) {
    if (_bind >= 1000 && _bind < 2000) return bind_check_released(_bind);
    if (_bind >= 2000 && _bind < 2004) return false;
    return scr_gamepad_button_check_released(_fallback);
}

var g_jump_pressed  = _gp_pressed(global.bind_gp_jump, 0);
var g_jump_held     = _gp_held(global.bind_gp_jump, 0);
var g_jump_released = _gp_released(global.bind_gp_jump, 0);

var g_crouch_held = _gp_held(global.bind_gp_crouch, 1);

var g_up    = bind_check_held(global.bind_gp_up);
var g_down  = bind_check_held(global.bind_gp_down);
var g_left  = bind_check_held(global.bind_gp_left);
var g_right = bind_check_held(global.bind_gp_right);

var g_sprint_pressed  = _gp_pressed(global.bind_gp_sprint, 2);
var g_sprint_held     = _gp_held(global.bind_gp_sprint, 2);
var g_sprint_released = _gp_released(global.bind_gp_sprint, 2);

var g_ability_dk_pressed    = _gp_pressed(global.bind_gp_ability_dk, 2);
var g_ability_dk_held       = _gp_held(global.bind_gp_ability_dk, 2);
var g_ability_dk_released   = _gp_released(global.bind_gp_ability_dk, 2);
var g_ability_mario_pressed = _gp_pressed(global.bind_gp_ability_mario, 7);

var g_dive_pressed   = _gp_pressed(global.bind_gp_dive, 5);
var g_dk_launch_pressed = _gp_pressed(global.bind_gp_dk_launch, 6);
var g_dk_launch_held    = _gp_held(global.bind_gp_dk_launch, 6);
var g_dk_launch_released = _gp_released(global.bind_gp_dk_launch, 6);
var g_dk_punch_pressed  = _gp_pressed(global.bind_gp_dk_punch, 4);
var g_dk_punch_held     = _gp_held(global.bind_gp_dk_punch, 4);
var g_dk_punch_released = _gp_released(global.bind_gp_dk_punch, 4);

var g_select_pressed = _gp_pressed(global.bind_gp_select, 0);
var g_world_jump_pressed  = _gp_pressed(global.bind_gp_world_jump, 0);
var g_world_jump_held     = _gp_held(global.bind_gp_world_jump, 0);
var g_world_jump_released = _gp_released(global.bind_gp_world_jump, 0);

var g_world_sprint_pressed  = _gp_pressed(global.bind_gp_world_sprint, 2);
var g_world_sprint_held     = _gp_held(global.bind_gp_world_sprint, 2);
var g_world_sprint_released = _gp_released(global.bind_gp_world_sprint, 2);

var g_return_pressed  = _gp_pressed(global.bind_gp_return, 1);
var g_return_held     = _gp_held(global.bind_gp_return, 1);
var g_return_released = _gp_released(global.bind_gp_return, 1);

var g_map_pressed  = _gp_pressed(global.bind_gp_map, gp_face3);
var g_map_held     = _gp_held(global.bind_gp_map, gp_face3);

/// ==========================
/// MERGE KEYBOARD + GAMEPAD
/// ==========================
global.key_jump_pressed      = global.key_jump_pressed || g_jump_pressed;
global.key_jump_held         = global.key_jump_held || g_jump_held;
global.key_jump_released     = global.key_jump_released || g_jump_released;

global.key_crouch_pressed    = global.key_crouch_pressed || g_crouch_held; // seulement held pour crouch
global.key_crouch_held       = global.key_crouch_held || g_crouch_held;
global.key_crouch_released   = global.key_crouch_released; // pas de gamepad released

global.key_up    = global.key_up || g_up;
global.key_down  = global.key_down || g_down;
global.key_left  = global.key_left || g_left;
global.key_right = global.key_right || g_right;

global.key_sprint_pressed    = global.key_sprint_pressed || g_sprint_pressed;
global.key_sprint_held       = global.key_sprint_held || g_sprint_held;
global.key_sprint_released   = global.key_sprint_released || g_sprint_released;
global.key_back_pressed      = global.key_back_pressed || g_sprint_pressed;

global.key_ability_dk     = global.key_ability_dk || g_ability_dk_pressed;
global.key_ability_dk_held = global.key_ability_dk_held || g_ability_dk_held;
global.key_ability_dk_released = global.key_ability_dk_released || g_ability_dk_released;
global.key_ability_mario  = global.key_ability_mario || g_ability_mario_pressed;

global.key_dive   = global.key_dive || g_dive_pressed;
global.key_dk_launch_pressed  = global.key_dk_launch_pressed || g_dk_launch_pressed;
global.key_dk_launch_held     = global.key_dk_launch_held || g_dk_launch_held;
global.key_dk_launch_released = global.key_dk_launch_released || g_dk_launch_released;
global.key_dk_punch_pressed   = global.key_dk_punch_pressed || g_dk_punch_pressed;
global.key_dk_punch_held      = global.key_dk_punch_held || g_dk_punch_held;
global.key_dk_punch_released  = global.key_dk_punch_released || g_dk_punch_released;
global.key_select = global.key_select || g_select_pressed;
global.key_world_jump_pressed  = global.key_world_jump_pressed || g_world_jump_pressed;
global.key_world_jump_held     = global.key_world_jump_held || g_world_jump_held;
global.key_world_jump_released = global.key_world_jump_released || g_world_jump_released;
global.key_world_sprint_pressed  = global.key_world_sprint_pressed || g_world_sprint_pressed;
global.key_world_sprint_held     = global.key_world_sprint_held || g_world_sprint_held;
global.key_world_sprint_released = global.key_world_sprint_released || g_world_sprint_released;
global.key_return_pressed  = global.key_return_pressed || g_return_pressed;
global.key_return_held     = global.key_return_held || g_return_held;
global.key_return_released = global.key_return_released || g_return_released;

global.key_map_pressed  = global.key_map_pressed || g_map_pressed;
global.key_map_held     = global.key_map_held || g_map_held;

/// ==========================
/// ANDROID TOUCH INPUTS
/// ==========================
if (!variable_global_exists("on_android")) global.on_android = (os_type == os_android);

if (!variable_instance_exists(id, "android_jump_prev")) {
    android_joy_touch = -1;
    android_joy_x = 0;
    android_joy_y = 0;
    android_joy_dx = 0;
    android_joy_dy = 0;
    android_joy_radius = 82;
    android_jump_prev = false;
    android_ground_prev = false;
    android_attack_prev = false;
    android_sprint_prev = false;
    android_switch_x = 0;
    android_switch_y = 0;
    android_switch_prev = false;
    android_pause_prev = false;
}

if (!variable_instance_exists(id, "android_switch_prev")) {
    android_switch_x = 0;
    android_switch_y = 0;
    android_switch_prev = false;
}

global.android_controls_active = global.on_android;

if (global.android_controls_active) {
    var _gui_w = display_get_gui_width();
    var _gui_h = display_get_gui_height();
    var _android_menu_active = scr_android_controls_menu_active();

    android_joy_radius = 82;
    android_joy_x = 140;
    android_joy_y = _gui_h - 140;

    android_jump_x = _gui_w - 186;
    android_jump_y = _gui_h - 92;
    android_ground_x = _gui_w - 96;
    android_ground_y = _gui_h - 116;
    android_attack_x = _gui_w - 102;
    android_attack_y = _gui_h - 224;
    android_sprint_x = _gui_w - 252;
    android_sprint_y = _gui_h - 184;
    android_switch_x = _gui_w - 176;
    android_switch_y = _gui_h - 330;
    android_pause_x = 70;
    android_pause_y = 70;
    android_button_radius = 58;

    var _joy_held = false;
    var _joy_dx = 0;
    var _joy_dy = 0;
    var _jump_held_touch = false;
    var _ground_held_touch = false;
    var _attack_held_touch = false;
    var _sprint_held_touch = false;
    var _switch_held_touch = false;
    var _pause_held_touch = false;
    var _max_touches = 8;

    if (android_joy_touch != -1 && !device_mouse_check_button(android_joy_touch, mb_left)) {
        android_joy_touch = -1;
    }

    for (var _touch = 0; _touch < _max_touches; _touch++) {
        if (!device_mouse_check_button(_touch, mb_left)) continue;

        var _tx = device_mouse_x_to_gui(_touch);
        var _ty = device_mouse_y_to_gui(_touch);

        var _joy_dist = point_distance(_tx, _ty, android_joy_x, android_joy_y);
        if (_touch == android_joy_touch
            || (android_joy_touch == -1 && _tx < _gui_w * 0.46 && _joy_dist <= android_joy_radius + 48)) {
            android_joy_touch = _touch;
            _joy_held = true;
            _joy_dx = clamp((_tx - android_joy_x) / android_joy_radius, -1, 1);
            _joy_dy = clamp((_ty - android_joy_y) / android_joy_radius, -1, 1);
            var _joy_len = point_distance(0, 0, _joy_dx, _joy_dy);
            if (_joy_len > 1) {
                _joy_dx /= _joy_len;
                _joy_dy /= _joy_len;
            }
            continue;
        }

        if (point_distance(_tx, _ty, android_jump_x, android_jump_y) <= android_button_radius) _jump_held_touch = true;
        if (point_distance(_tx, _ty, android_ground_x, android_ground_y) <= android_button_radius) _ground_held_touch = true;
        if (point_distance(_tx, _ty, android_attack_x, android_attack_y) <= android_button_radius) _attack_held_touch = true;
        if (point_distance(_tx, _ty, android_sprint_x, android_sprint_y) <= android_button_radius) _sprint_held_touch = true;
        if (point_distance(_tx, _ty, android_switch_x, android_switch_y) <= android_button_radius) _switch_held_touch = true;
        if (point_distance(_tx, _ty, android_pause_x, android_pause_y) <= android_button_radius) _pause_held_touch = true;
    }

    if (!_joy_held) {
        android_joy_touch = -1;
        _joy_dx = 0;
        _joy_dy = 0;
    }

    android_joy_dx = _joy_dx;
    android_joy_dy = _joy_dy;

    var _deadzone = 0.28;
    var _jump_pressed_touch = _jump_held_touch && !android_jump_prev;
    var _jump_released_touch = !_jump_held_touch && android_jump_prev;
    var _ground_pressed_touch = _ground_held_touch && !android_ground_prev;
    var _ground_released_touch = !_ground_held_touch && android_ground_prev;
    var _attack_pressed_touch = _attack_held_touch && !android_attack_prev;
    var _attack_released_touch = !_attack_held_touch && android_attack_prev;
    var _sprint_pressed_touch = _sprint_held_touch && !android_sprint_prev;
    var _sprint_released_touch = !_sprint_held_touch && android_sprint_prev;
    var _switch_pressed_touch = _switch_held_touch && !android_switch_prev;
    var _pause_pressed_touch = _pause_held_touch && !android_pause_prev;

    global.key_left = global.key_left || (_joy_dx < -_deadzone);
    global.key_right = global.key_right || (_joy_dx > _deadzone);
    global.key_up = global.key_up || (_joy_dy < -_deadzone);
    global.key_down = global.key_down || (_joy_dy > _deadzone);
    global.key_pause_pressed = global.key_pause_pressed || _pause_pressed_touch;

    if (_android_menu_active) {
        global.key_select = global.key_select || _jump_pressed_touch;
    } else {
        global.key_jump_pressed = global.key_jump_pressed || _jump_pressed_touch;
        global.key_jump_held = global.key_jump_held || _jump_held_touch;
        global.key_jump_released = global.key_jump_released || _jump_released_touch;
        global.key_world_jump_pressed = global.key_world_jump_pressed || _jump_pressed_touch;
        global.key_world_jump_held = global.key_world_jump_held || _jump_held_touch;
        global.key_world_jump_released = global.key_world_jump_released || _jump_released_touch;

        var _dk_controlled_touch = false;
        if (instance_exists(oDonkey_kong)) {
            var _dk_touch = instance_find(oDonkey_kong, 0);
            _dk_controlled_touch = _dk_touch != noone
                && variable_instance_exists(_dk_touch, "dk_is_controlled")
                && _dk_touch.dk_is_controlled;
        }

        if (_dk_controlled_touch) {
            global.key_ability_dk = global.key_ability_dk || _sprint_pressed_touch;
            global.key_ability_dk_held = global.key_ability_dk_held || _sprint_held_touch;
            global.key_ability_dk_released = global.key_ability_dk_released || _sprint_released_touch;
        } else {
            global.key_sprint_pressed = global.key_sprint_pressed || _sprint_pressed_touch;
            global.key_sprint_held = global.key_sprint_held || _sprint_held_touch;
            global.key_sprint_released = global.key_sprint_released || _sprint_released_touch;
            global.key_world_sprint_pressed = global.key_world_sprint_pressed || _sprint_pressed_touch;
            global.key_world_sprint_held = global.key_world_sprint_held || _sprint_held_touch;
            global.key_world_sprint_released = global.key_world_sprint_released || _sprint_released_touch;
        }

        global.key_switch_pressed = global.key_switch_pressed || _switch_pressed_touch;

        global.key_dive = global.key_dive || _ground_pressed_touch;
        global.key_crouch_pressed = global.key_crouch_pressed || _ground_pressed_touch;
        global.key_crouch_held = global.key_crouch_held || _ground_held_touch;
        global.key_crouch_released = global.key_crouch_released || _ground_released_touch;

        if (_dk_controlled_touch) {
            global.key_dk_launch_pressed = global.key_dk_launch_pressed || _attack_pressed_touch;
            global.key_dk_launch_held = global.key_dk_launch_held || _attack_held_touch;
            global.key_dk_launch_released = global.key_dk_launch_released || _attack_released_touch;
        } else {
            global.key_ability_mario = global.key_ability_mario || _attack_pressed_touch;
        }
    }

    android_jump_prev = _jump_held_touch;
    android_ground_prev = _ground_held_touch;
    android_attack_prev = _attack_held_touch;
    android_sprint_prev = _sprint_held_touch;
    android_switch_prev = _switch_held_touch;
    android_pause_prev = _pause_held_touch;
} else {
    android_joy_touch = -1;
    android_joy_dx = 0;
    android_joy_dy = 0;
    android_jump_prev = false;
    android_ground_prev = false;
    android_attack_prev = false;
    android_sprint_prev = false;
    android_switch_prev = false;
    android_pause_prev = false;
}

scr_game_options_ensure();
if (global.option_auto_sprint && !scr_android_controls_menu_active()) {
    global.key_sprint_held = true;
    global.key_world_sprint_held = true;
}

scr_online_tick_actor_presence();
scr_level_stream_step();
