// États : 0 = fade-in 1er texte, 1 = pause 1er texte, 2 = fade-out 1er texte
//          3 = fade-in 2e texte, 4 = pause 2e texte, 5 = fade-out 2e texte
scr_game_options_ensure();
scr_game_options_apply_audio();

// Charger les contrôles pour que la touche select fonctionne
var _ctrl = asset_get_index("oControls");
if (_ctrl != -1 && !instance_exists(_ctrl)) {
    instance_create_depth(0, 0, -1000000, _ctrl);
}

state = 0;

// Alpha pour fade
alpha_text = 0;
fade_speed = 0.02;
black_alpha = 0;
black_fade_speed = 0.035;

// Timer pour la pause
timer = 0;

// Textes
text1 = scr_tr(
    "Ce jeu est un fangame\n\net n'est pas approuve par\n\nNintendo ou des tiers,\n\nni affilie a ceux-ci",
    "This game is made by fans\n\nand is not endorsed by\n\nor affiliated with Nintendo\n\nor any third parties"
);
text2 = scr_tr(
    "Cree par\n\nl'equipe Mario and DK",
    "Made by\n\nMario and DK TEAM"
);

audio_play_sound(aim_sumbit_snd, 1, false);
