pause_options = ["Reprendre", "Quitter", "Recommencer", "Contrôles", "Options"];
cursor_index = 0;
nav_cooldown = 0;
nav_delay = 10;
indicator_sprite = Sprite40;
pause_surface = -1;
slide_speed = 0.2;
pause_button_scale = 0.82;
pause_menu_offset_x = 0;
pause_menu_transition_progress = 1;
pause_menu_transition_duration = max(1, round(room_speed * 0.52));
pause_menu_offscreen_x = display_get_gui_width() * 1.18;
pause_closing = false;
pause_close_requested = false;
pause_close_progress = 0;
pause_close_duration = max(1, round(room_speed * 0.28));
pause_entry_timer = 0;
pause_entry_duration = max(1, round(room_speed * 0.34));
global.level_pause_menu_offset_x = 0;

// Coordonnées GUI
menu_center_y = display_get_gui_height() / 2;

var menu_left_edge = 110;
var long_button_right_x = menu_left_edge + sprite_get_width(spr_btn_resume) * pause_button_scale;
var small_button_right_x = menu_left_edge + sprite_get_width(spr_btn_redo) * pause_button_scale;
var bottom_y = menu_center_y + 255;
var spacing = 170;

menu_buttons = [

    // HAUT
    {sprite: spr_btn_resume,
        target_x: long_button_right_x,
        target_y: menu_center_y - 135,
        x:-620, y:menu_center_y - 135, sliding_in:false},

    {sprite: spr_btn_quit,
        target_x: long_button_right_x,
        target_y: menu_center_y + 45,
        x:-620, y:menu_center_y + 45, sliding_in:false},

    // BAS
    {sprite: spr_btn_redo,
        target_x: small_button_right_x,
        target_y: bottom_y,
        x: small_button_right_x,
        y: display_get_gui_height() + 75,
        sliding_in:false},

    {sprite: spr_btn_controls,
        target_x: small_button_right_x + spacing,
        target_y: bottom_y,
        x: small_button_right_x + spacing,
        y: display_get_gui_height() + 75,
        sliding_in:false},

    {sprite: spr_btn_options,
        target_x: small_button_right_x + spacing * 2,
        target_y: bottom_y,
        x: small_button_right_x + spacing * 2,
        y: display_get_gui_height() + 75,
        sliding_in:false}
];


// Position réelle de l'indicateur (animée)
indicator_x = 0;
indicator_y = 0;

// Cible vers laquelle il glisse
indicator_target_x = 0;
indicator_target_y = 0;

indicator_slide_speed = 0.25;


indicator_target_x = menu_buttons[0].x - 70;
indicator_target_y = menu_buttons[0].y;

indicator_x = indicator_target_x;
indicator_y = indicator_target_y;


pause_first_frame = false; // flag pour première frame de pause




menu_state = "main"; // main / controls
pause_submenu = "none";
controls_offset_y = display_get_gui_height();
controls_target_y = 0;
controls_slide_speed = 0.15;

controls_list = [
    "jump",
    "crouch",
    "up",
    "down",
    "left",
    "right",
    "sprint",
    "ability DK",
    "ability Mario",
    "dive/ground pound",
    "DK launch",
    "select",
    "jump world map",
    "sprint world map"
];


controls_index = 0;
waiting_for_input = false;



rebind_timer = 0;
rebind_max_time = room_speed * 5; // 5 secondes
rebind_cooldown = 0;


waiting_for_input = false;
rebind_timer = 0;
rebind_max_time = room_speed * 5;
rebind_wait_release = true

wait_release = false;   // NOUVEAU
block_all_input = false; // NOUVEAU
controls = instance_find(oControls, 0);
