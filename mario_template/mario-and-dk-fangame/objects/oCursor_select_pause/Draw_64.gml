/// --- DRAW EVENT oCursor_select_pause --- ///

if (!global.is_paused) exit;

// ─────────────────────────
// FOND FLOU (shader-based)
// ─────────────────────────
scr_menu_blur_bg_draw(1);

// ─────────────────────────
// DESSIN DES BOUTONS
// ─────────────────────────
var btn_scale = variable_instance_exists(id, "pause_button_scale") ? pause_button_scale : 0.82;
var _menu_offset_x = variable_instance_exists(id, "pause_menu_offset_x") ? pause_menu_offset_x : 0;
var _text_button_sprite = asset_get_index("btn_example");
var _entry_progress = 1;
if (variable_instance_exists(id, "pause_entry_timer") && variable_instance_exists(id, "pause_entry_duration")) {
    _entry_progress = clamp(pause_entry_timer / max(1, pause_entry_duration), 0, 1);
}

for (var i = 0; i < array_length(menu_buttons); i++) {
    var btn = menu_buttons[i];
    var _item_progress = clamp(_entry_progress * 1.25 - i * 0.07, 0, 1);
    var _item_pop = 1 + sin(_item_progress * 3.14159) * (1 - _item_progress) * 0.075;
    var _btn_selected = i == cursor_index && menu_state == "main" && !slide_in_progress;
    var _select_pop = _btn_selected ? 1 + 0.025 * sin(current_time * 0.012) : 1;
    var _draw_pop = _item_pop * _select_pop;
    var _row_alpha = _item_progress;

    var _is_text_button = (i < 2) || (is_struct(btn) && variable_struct_exists(btn, "text_button") && btn.text_button);

    if (_is_text_button && _text_button_sprite != -1) {
        var _btn_w = (is_struct(btn) && variable_struct_exists(btn, "custom_w")) ? btn.custom_w : sprite_get_width(btn.sprite) * btn_scale;
        var _btn_h = (is_struct(btn) && variable_struct_exists(btn, "custom_h")) ? btn.custom_h : sprite_get_height(btn.sprite) * btn_scale;
        var _draw_w = _btn_w * _draw_pop;
        var _draw_h = _btn_h * _draw_pop;
        var _btn_center_x = btn.x + _menu_offset_x - _btn_w * 0.5;
        var _btn_left = _btn_center_x - _draw_w * 0.5;
        var _btn_top = btn.y - _draw_h * 0.5;
        var _btn_label = "";
        if (i == 0) {
            _btn_label = scr_tr("CONTINUER", "CONTINUE");
        } else if (i == 1) {
            _btn_label = scr_tr("QUITTER NIVEAU", "EXIT COURSE");
        } else {
            var _label_fr = (is_struct(btn) && variable_struct_exists(btn, "label_fr")) ? btn.label_fr : "RECOMMENCER";
            var _label_en = (is_struct(btn) && variable_struct_exists(btn, "label_en")) ? btn.label_en : "RESTART";
            _btn_label = scr_tr(_label_fr, _label_en);
        }

        draw_set_alpha(_row_alpha);
        draw_sprite_stretched(_text_button_sprite, 0, _btn_left, _btn_top, _draw_w, _draw_h);

        draw_set_font(mario_ds);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);

        var _label_scale = min(1.0, max(0.58, (_draw_w - 45) / max(1, string_width(_btn_label)))) * _draw_pop;
        var _label_x = _btn_left + _draw_w * 0.5;
        var _label_y = btn.y - 6;

        draw_set_color(c_black);
        draw_text_transformed(_label_x + 3, _label_y + 3, _btn_label, _label_scale, _label_scale, 0);
        draw_text_transformed(_label_x - 2, _label_y + 2, _btn_label, _label_scale, _label_scale, 0);
        draw_set_color(_btn_selected ? c_yellow : c_white);
        draw_text_transformed(_label_x, _label_y, _btn_label, _label_scale, _label_scale, 0);

        draw_set_color(c_white);
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    } else {
        draw_set_alpha(_row_alpha);
        draw_sprite_ext(btn.sprite, 0, btn.x + _menu_offset_x, btn.y, btn_scale * _draw_pop, btn_scale * _draw_pop, 0, c_white, _row_alpha);
    }
}
draw_set_alpha(1);

if (menu_state == "controls_enter" || menu_state == "controls" || menu_state == "controls_exit") {
    if (variable_instance_exists(id, "pause_submenu") && pause_submenu == "options") {
        scr_options_menu_draw(1, "OPTION", "level");
    } else {
        scr_controls_menu_draw(1, "REBIND", "level");
    }
    exit;
}

// ─────────────────────────
// FONCTION SECURISÉE POUR LES TOUCHES
// ─────────────────────────
function key_name_safe(_key) {

    if (_key == -1) return "None";

    // 🎮 GAMEPAD
    if (_key >= 1000) {
        var b = _key - 1000;

        switch (b) {
            case gp_face1: return "A";
            case gp_face2: return "B";
            case gp_face3: return "X";
            case gp_face4: return "Y";
            case gp_shoulderl: return "LB";
            case gp_shoulderr: return "RB";
            case gp_shoulderlb: return "LT";
            case gp_shoulderrb: return "RT";
            case gp_select: return "Select";
            case gp_start: return "Start";
            case gp_stickl: return "L Stick";
            case gp_stickr: return "R Stick";
            case gp_padu: return "D-Up";
            case gp_padd: return "D-Down";
            case gp_padl: return "D-Left";
            case gp_padr: return "D-Right";
            default: return "Pad " + string(b);
        }
    }

    // ⌨️ TOUCHES SPÉCIALES
    switch (_key) {
        case vk_up: return "Up";
        case vk_down: return "Down";
        case vk_left: return "Left";
        case vk_right: return "Right";
        case vk_space: return "Space";
        case vk_shift: return "Shift";
        case vk_control: return "Ctrl";
        case vk_alt: return "Alt";
        case vk_enter: return "Enter";
        case vk_escape: return "Escape";
        case vk_tab: return "Tab";
        case vk_backspace: return "Backspace";
        case vk_delete: return "Delete";
    }

    // 🔤 LETTRES
    if (_key >= ord("A") && _key <= ord("Z")) {
        return chr(_key);
    }

    // 🔢 CHIFFRES
    if (_key >= ord("0") && _key <= ord("9")) {
        return chr(_key);
    }

    // ❌ SINON → afficher le code (DEBUG utile)
    return "[" + string(_key) + "]";
}

// ─────────────────────────
// MENU CONTROLS (2 COLONNES)
// ─────────────────────────
if (menu_state == "controls") {
    draw_set_font(mario_ds);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    var start_y = display_get_gui_height()/2 - 120 + controls_offset_y;
    var left_x  = display_get_gui_width()/2 - 100; // colonne gauche
    var right_x = display_get_gui_width()/2 + 300; // colonne droite
    var spacing_y = 60;
    var reset_index = array_length(controls_list);

    for (var i = 0; i < array_length(controls_list); i++) {
        // Récupérer la valeur de touche
        var key_value;
        switch(i) {
            case 0: key_value = global.bind_jump; break;
            case 1: key_value = global.bind_crouch; break;
            case 2: key_value = global.bind_up; break;
            case 3: key_value = global.bind_down; break;
            case 4: key_value = global.bind_left; break;
            case 5: key_value = global.bind_right; break;
            case 6: key_value = global.bind_sprint; break;
            case 7: key_value = global.bind_ability_dk; break;
            case 8: key_value = global.bind_ability_mario; break;
            case 9: key_value = global.bind_dive; break;
            case 10: key_value = global.bind_dk_launch; break;
            case 11: key_value = global.bind_select; break;
        }

        var key_str = key_name_safe(key_value);

        // Colonnes et lignes
        var col_x = (i < 6) ? left_x : right_x; // 6 à gauche, le reste à droite
        var row_y = start_y + spacing_y * (i % 6); // max 6 par colonne

        // Couleur selon sélection
        draw_set_color(i == controls.rebinding_index ? c_red :
                       (i == controls.controls_index ? c_yellow : c_white));

        draw_text(col_x, row_y, controls_list[i] + " : " + key_str);
    }

    var reset_y = start_y + spacing_y * 6;
    draw_set_color(controls.controls_index == reset_index ? c_yellow : c_white);
    draw_text(display_get_gui_width()/2 + 100, reset_y, "default controls");

    // Message si en attente de rebinding
    if (controls.rebinding_index != -1) {
        draw_set_color(c_red);
        draw_text(display_get_gui_width()/2, start_y - 80, "Press any input...");
    }

    draw_set_color(c_white);
}

// ─────────────────────────
// INDICATEUR ANIMÉ (MENU PRINCIPAL)
// ─────────────────────────
var ind_x = indicator_x + 70 + _menu_offset_x;
var ind_y = indicator_y - 30;

if (menu_state == "main" && !slide_in_progress) {
    if (sprite_exists(Sprite40)) {
        draw_sprite_ext(Sprite40, 0, ind_x, ind_y, 4, 4, 0, c_white, 1);
    } else {
        draw_set_color(c_yellow);
        draw_circle(ind_x, ind_y, 10, false);
        draw_set_color(c_white);
    }
}
