sprite_index = level_bubble;
image_index = 0;
image_speed = 0;





level_index = 1; // exemple : niveau 2


transition_sprite = transition_in_level_round;
level_room = "Level_1_2__1"; // la room que cette bulle représente
transition_started = false;
transition_finished = false;
transition_image = 0;
transition_speed = 0.4;
music_gain = 1;
music_fade_speed = 0.02;
target_room = inter1_2; // room à charger après la transition
if (height_ground_z == 0) height_ground_z = 201; // garde la valeur placée dans l'éditeur si elle existe

// hauteur VISUELLE uniquement


level2done = 0


level_data = [];

var save_filename = "save_" + string(global.current_save_slot) + ".sav";
var json = "";

if (os_type == os_switch) {
    json = __save_read_switch(save_filename);
} else {
    json = __save_read(save_filename);
}

if (json != "")
{
    var save = json_parse(json);

    if (is_struct(save) && variable_struct_exists(save, "levels"))
    {
        level_data = save.levels;
    }
}

if (array_length(level_data) == 0)
{
    level_data = [];
    for (var i = 0; i < array_length(global.level_names); i++)
    {
        level_data[i] = { state: (i == 0) ? 1 : 0, stars: [0,0,0] };
    }
}
