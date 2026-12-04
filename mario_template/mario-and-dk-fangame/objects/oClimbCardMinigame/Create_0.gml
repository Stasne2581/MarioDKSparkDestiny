if (!variable_instance_exists(id, "board_width")) board_width = 420;
if (!variable_instance_exists(id, "board_height")) board_height = 296;
if (!variable_instance_exists(id, "ground_height")) ground_height = 32;
if (!variable_instance_exists(id, "card_cols")) card_cols = 5;
if (!variable_instance_exists(id, "card_rows")) card_rows = 3;
if (!variable_instance_exists(id, "bad_cards")) bad_cards = 5;
if (!variable_instance_exists(id, "card_changes")) card_changes = 10;
if (!variable_instance_exists(id, "card_width")) card_width = 48;
if (!variable_instance_exists(id, "card_height")) card_height = 56;
if (!variable_instance_exists(id, "return_room")) return_room = "worldmap1";
if (!variable_instance_exists(id, "card_reveal_padding")) card_reveal_padding = 18;

board_width = max(220, board_width);
board_height = max(160, board_height);
ground_height = clamp(ground_height, 12, board_height * 0.45);
card_cols = max(1, round(card_cols));
card_rows = max(1, round(card_rows));
card_width = max(24, card_width);
card_height = max(24, card_height);

var _total_cards = card_cols * card_rows;
bad_cards = clamp(round(bad_cards), 0, _total_cards);
card_changes = clamp(round(card_changes), 1, _total_cards);
randomize();

sprite_index = spr_climb_card_minigame_marker;
image_speed = 0;
depth = 60;

climb_enabled = true;
minigame_state = "play";
flips_used = 0;
bowser_hits = 0;
reward_lives = 0;
result_timer = 0;
result_text_time = 0;
result_return_time = 0;
result_lives_awarded = false;
transition_started = false;
drop_timer = 0;
reveal_cooldown = 0;
active_player = noone;

result_icon_step = max(3, round(room_speed * 0.12));
result_bowser_step = max(3, round(room_speed * 0.10));

card_values = array_create(_total_cards, 1);
card_revealed = array_create(_total_cards, false);
card_pop = array_create(_total_cards, 0);

for (var _i = 0; _i < bad_cards; _i++) {
    card_values[_i] = 0;
}

for (var _i = _total_cards - 1; _i > 0; _i--) {
    var _j = irandom(_i);
    var _swap = card_values[_i];
    card_values[_i] = card_values[_j];
    card_values[_j] = _swap;
}
