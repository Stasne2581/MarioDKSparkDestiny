function scr_vibration_intensity_multiplier() {
    if (!variable_global_exists("option_vibration")) return 1;
    var _v = global.option_vibration;

    if (variable_global_exists("isSwitch") && global.isSwitch) {
        if (_v == 3) _v = 2;
        else if (_v == 2) _v = 1;
    }

    switch (_v) {
        case 0: return 0;
        case 1: return 0.25;
        case 2: return 0.60;
        case 3: return 1;
    }
    return 1;
}

function scr_vibration_set(_strength) {
    var _mul = scr_vibration_intensity_multiplier();
    if (_mul <= 0) return;
    gamepad_set_vibration(0, _strength * _mul, _strength * _mul);
}

function scr_vibration(){
    if (global.vibration_timer > 0) {
        global.vibration_timer--;

        if (global.vibration_timer <= 0) {
            gamepad_set_vibration(0, 0, 0);
        }
    }
}

function vib_sprint() {
    scr_vibration_set(8.0);
    global.vibration_timer = (room_speed * 0.5);
}

function vib_gp() {
    scr_vibration_set(5.0);
    global.vibration_timer = (room_speed * 0.2);
}

function vib_wj() {
    scr_vibration_set(2.0);
    global.vibration_timer = (room_speed * 0.15);
}

function vib_degat() {
    scr_vibration_set(5.0);
    global.vibration_timer = (room_speed * 0.2);
}