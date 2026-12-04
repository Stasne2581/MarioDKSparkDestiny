var _actor = scr_pipe_touching_actor(id);
if (scr_pipe_can_enter(_actor, id) && scr_pipe_input_matches(pipe_direction))
    scr_pipe_start(_actor, id);
