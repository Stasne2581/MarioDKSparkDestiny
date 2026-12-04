gml_pragma("global", "init_switch_stuff()");

function init_switch_stuff()
{
    if (os_type != os_switch) return;

    global.NXmainId = switch_accounts_open_preselected_user();
    global.NXUserID = global.NXmainId;
}

function __save_ensure_level_arrays()
{
    if (!variable_global_exists("level_names")) global.level_names = ["level_1_1__1", "Level_1_2__1", "Room1_3"];
    if (!variable_global_exists("level_completed")) global.level_completed = [];
    if (!variable_global_exists("level_stars")) global.level_stars = [];

    for (var init_i = 0; init_i < array_length(global.level_names); init_i++)
    {
        if (array_length(global.level_completed) <= init_i)
        {
            global.level_completed[init_i] = (init_i == 0) ? 1 : 0;
        }

        if (array_length(global.level_stars) <= init_i)
        {
            global.level_stars[init_i] = [0,0,0];
        }
    }
}

function __save_apply_level_unlocks()
{
    __save_ensure_level_arrays();
    var changed = false;

    if (array_length(global.level_completed) > 1)
    {
        if (global.level_completed[0] == 2 && global.level_completed[1] == 0)
        {
            global.level_completed[1] = 1;
            changed = true;
        }
    }

    return changed;
}

/// @function save_game(slot)
function save_game(slot)
{
    slot = __save_resolve_slot(slot);
    var filename = "save_" + string(slot) + ".sav";

    if (!variable_global_exists("life")) global.life = 5;
    if (!variable_global_exists("coins")) global.coins = 0;
    if (!variable_global_exists("coinss")) global.coinss = 0;
    __save_apply_level_unlocks();

    var save = {
        version: 1,
        player: {
            life: global.life,
            coins: global.coins,
            coinss: global.coinss
        },
        levels: []
    };

    for (var i = 0; i < array_length(global.level_names); i++)
{
    array_push(save.levels, {
        state: global.level_completed[i], // 🔥 maintenant c’est un INT (0/1/2)
        stars: global.level_stars[i]
    });
}

    var json = json_stringify(save);
    __save_write(filename, json);
}

/// @function save_game_switch(slot)
function save_game_switch(slot)
{
    if (os_type != os_switch)
    {
        save_game(slot);
        return;
    }

    __save_get_switch_user_id();
    save_game(slot);
}

/// @function load_game(slot)
function load_game(slot)
{
    slot = __save_resolve_slot(slot);
    var filename = "save_" + string(slot) + ".sav";
    var json = __save_read(filename);

    // ─────────────────────────────
    // PAS DE SAVE → INIT
    // ─────────────────────────────
    if (json == "")
    {
        global.life = 5;
        global.coins = 0;
        global.coinss = 0;

        global.level_completed = [];
        global.level_stars = [];

        for (var i = 0; i < array_length(global.level_names); i++)
        {
            if (i == 0)
                global.level_completed[i] = 1; // premier niveau jouable
            else
                global.level_completed[i] = 0;

            global.level_stars[i] = [0,0,0];
        }

        __save_apply_level_unlocks();
        return;
    }

    // ─────────────────────────────
    // LOAD SAVE
    // ─────────────────────────────
    var save = json_parse(json);

    if (!is_struct(save) || !variable_struct_exists(save, "player"))
    {
        show_debug_message("SAVE CORROMPUE");
        return;
    }

    global.life   = save.player.life;
    global.coins  = save.player.coins;
    global.coinss = save.player.coinss;

    global.level_completed = [];
    global.level_stars = [];

    // 🔥 UTILISE LA SAVE (IMPORTANT)
    for (var i = 0; i < array_length(save.levels); i++)
    {
        global.level_completed[i] = save.levels[i].state;
        global.level_stars[i] = save.levels[i].stars;
    }

    var changed_unlocks = __save_apply_level_unlocks();

    if (changed_unlocks)
    {
        save_game(slot);
    }
}

/// @function load_game_switch(slot)
function load_game_switch(slot)
{
    if (os_type != os_switch)
    {
        load_game(slot);
        return;
    }

    __save_get_switch_user_id();
    load_game(slot);
}

function save_slot_info(slot)
{
    slot = clamp(round(slot), 1, 3);
    var filename = "save_" + string(slot) + ".sav";
    var json = __save_read(filename);
    var info = {
        exists: false,
        lives: 0,
        world: 1
    };

    if (json == "")
    {
        return info;
    }

    var save = json_parse(json);

    if (!is_struct(save) || !variable_struct_exists(save, "player"))
    {
        return info;
    }

    info.exists = true;
    info.lives = variable_struct_exists(save.player, "life") ? save.player.life : 5;

    if (variable_struct_exists(save, "world"))
    {
        info.world = max(1, save.world);
    }
    else if (variable_struct_exists(save.player, "world"))
    {
        info.world = max(1, save.player.world);
    }

    return info;
}

function save_slot_copy(from_slot, to_slot)
{
    from_slot = clamp(round(from_slot), 1, 3);
    to_slot = clamp(round(to_slot), 1, 3);

    var from_filename = "save_" + string(from_slot) + ".sav";
    var to_filename = "save_" + string(to_slot) + ".sav";
    var json = __save_read(from_filename);

    if (json == "")
    {
        return false;
    }

    __save_write(to_filename, json);
    return true;
}

function save_slot_delete(slot)
{
    slot = clamp(round(slot), 1, 3);
    return __save_delete("save_" + string(slot) + ".sav");
}

function __save_is_switch()
{
    if (os_type == os_switch)
    {
        return true;
    }

    return variable_global_exists("isSwitch") && global.isSwitch;
}

function __save_resolve_slot(_slot)
{
    var resolved_slot = 1;

    if (!is_undefined(_slot) && is_real(_slot) && _slot > 0)
    {
        resolved_slot = _slot;
    }
    else if (variable_global_exists("current_save_slot") && global.current_save_slot > 0)
    {
        resolved_slot = global.current_save_slot;
    }

    global.current_save_slot = resolved_slot;
    return resolved_slot;
}

function __save_get_switch_user_id()
{
    if (!__save_is_switch())
    {
        return -1;
    }

    if (!variable_global_exists("NXmainId"))
    {
        if (variable_global_exists("NXUserID"))
        {
            global.NXmainId = global.NXUserID;
        }
        else
        {
            init_switch_stuff();
        }
    }

    if (!variable_global_exists("NXUserID") && variable_global_exists("NXmainId"))
    {
        global.NXUserID = global.NXmainId;
    }

    return global.NXmainId;
}

function __save_switch_mount()
{
    var user_id = __save_get_switch_user_id();

    switch_save_data_unmount();
    switch_save_data_mount(user_id);
    return true;
}

function __save_switch_close(_commit)
{
    if (_commit)
    {
        switch_save_data_commit();
    }

    switch_save_data_unmount();
}

function ini_open_switch(_filename)
{
    if (!__save_switch_mount())
    {
        return false;
    }

    ini_open(_filename);
    return true;
}

function ini_open_from_string_switch(_string)
{
    if (!__save_switch_mount())
    {
        return false;
    }

    ini_open_from_string(_string);
    return true;
}

function ini_close_switch(_commit)
{
    if (is_undefined(_commit))
    {
        _commit = true;
    }

    var result = ini_close();

    if (_commit)
    {
        switch_save_data_commit();
    }

    switch_save_data_unmount();
    return result;
}

function file_text_open_read_switch(_file)
{
    var user_id = __save_get_switch_user_id();

    switch_save_data_unmount();
    switch_save_data_mount(user_id);
    return file_text_open_read(_file);
}

function file_text_open_write_switch(_file)
{
    var user_id = __save_get_switch_user_id();

    switch_save_data_unmount();
    switch_save_data_mount(user_id);
    return file_text_open_write(_file);
}

function file_text_open_append_switch(_file)
{
    var user_id = __save_get_switch_user_id();

    switch_save_data_unmount();
    switch_save_data_mount(user_id);
    return file_text_open_append(_file);
}

function file_text_open_from_string_switch(_string)
{
    var user_id = __save_get_switch_user_id();

    switch_save_data_unmount();
    switch_save_data_mount(user_id);
    return file_text_open_from_string(_string);
}

function file_text_close_switch(_file)
{
    var s = file_text_close(_file);
    switch_save_data_commit();
    switch_save_data_unmount();
    return s;
}

function __file_text_close_switch_read(_file)
{
    var s = file_text_close(_file);
    switch_save_data_unmount();
    return s;
}

function __save_file_exists(_filename)
{
    var is_switch = __save_is_switch();

    if (is_switch)
    {
        if (!__save_switch_mount()) return false;

        var exists = file_exists(_filename);
        __save_switch_close(false);
        return exists;
    }

    return file_exists(_filename);
}

function __ini_open_platform(_filename)
{
    var is_switch = __save_is_switch();

    if (is_switch)
    {
        return ini_open_switch(_filename);
    }

    ini_open(_filename);
    return true;
}

function __ini_open_from_string_platform(_string)
{
    var is_switch = __save_is_switch();

    if (is_switch)
    {
        return ini_open_from_string_switch(_string);
    }

    ini_open_from_string(_string);
    return true;
}

function __ini_close_platform(_commit)
{
    var is_switch = __save_is_switch();

    if (is_switch)
    {
        return ini_close_switch(_commit);
    }

    return ini_close();
}

function __save_write_file(_filename, _json)
{
    var f = file_text_open_write(_filename);
    file_text_write_string(f, _json);
    file_text_close(f);
}

function __save_read_file(_filename)
{
    if (!file_exists(_filename)) return "";

    var json = "";
    var f = file_text_open_read(_filename);

    while (!file_text_eof(f))
    {
        json += file_text_read_string(f);
        file_text_readln(f);
    }

    file_text_close(f);
    return json;
}

/// @function __save_write(filename, json)
function __save_write(filename, json)
{
    var is_switch = __save_is_switch();

    if (is_switch)
    {
        var f_switch = file_text_open_write_switch(filename);

        file_text_write_string(f_switch, json);
        file_text_close_switch(f_switch);
        return;
    }

    __save_write_file(filename, json);
}

function __save_write_switch(filename, json)
{
    if (os_type != os_switch)
    {
        __save_write(filename, json);
        return;
    }

    __save_get_switch_user_id();
    __save_write(filename, json);
}

function __save_delete(filename)
{
    var is_switch = __save_is_switch();

    if (is_switch)
    {
        if (!__save_switch_mount()) return false;

        var deleted_switch = false;
        if (file_exists(filename))
        {
            file_delete(filename);
            deleted_switch = true;
        }

        __save_switch_close(deleted_switch);
        return deleted_switch;
    }

    if (!file_exists(filename))
    {
        return false;
    }

    file_delete(filename);
    return true;
}

/// @function __save_read(filename)
function __save_read(filename)
{
    var is_switch = __save_is_switch();

    if (is_switch)
    {
        if (!__save_file_exists(filename))
        {
            show_debug_message("SAVE SWITCH READ: fichier absent " + filename);
            return "";
        }

        var json = "";
        var f_switch = file_text_open_read_switch(filename);

        while (!file_text_eof(f_switch))
        {
            json += file_text_read_string(f_switch);
            file_text_readln(f_switch);
        }

        __file_text_close_switch_read(f_switch);
        return json;
    }

    return __save_read_file(filename);
}

function __save_read_switch(filename)
{
    if (os_type != os_switch)
    {
        return __save_read(filename);
    }

    __save_get_switch_user_id();
    return __save_read(filename);
}





function get_level_index()
{
    if (!variable_global_exists("level_names") || !is_array(global.level_names))
    {
        global.level_names = ["level_1_1__1", "Level_1_2__1", "Room1_3"];
    }

    var room_name = room_get_name(room);

    for (var i = 0; i < array_length(global.level_names); i++)
    {
        if (string_lower(string(global.level_names[i])) == string_lower(room_name))
        {
            return i;
        }
    }

    return -1; // pas trouvé
}
