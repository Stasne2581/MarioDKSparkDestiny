var _frame_count = max(1, sprite_get_number(spr_level_pipe));
sprite_index = spr_level_pipe;
mask_index = spr_level_pipe;
image_speed = 0;
image_index = clamp(round(pipe_color), 0, _frame_count - 1);

var _dir = scr_pipe_get_dir(id);
var _dv = scr_pipe_dir(_dir);

if (round(piranha) > 0 && (piranha_instance == noone || !instance_exists(piranha_instance))) {
    piranha_instance = instance_create_depth(x + 0.5, y, depth + 1, oPiranhaPlant, {
        pipe_owner: id,
        pipe_direction: _dir
    });
}

var _actor = scr_pipe_touching_actor(id);
if (scr_pipe_can_enter(_actor, id) && scr_pipe_input_matches(_dir))
    scr_pipe_start(_actor, id);
