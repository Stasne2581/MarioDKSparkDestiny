var _layer_name = layer_exists(secret_layer_name) ? secret_layer_name : secret_layer_fallback_name;
var _layer_id = layer_get_id(_layer_name);

if (_layer_id != secret_layer_id) {
    if (secret_layer_id != -1 && layer_exists(secret_layer_id)) {
        layer_set_visible(secret_layer_id, secret_tile_base_visible);
    }

    secret_layer_name = _layer_name;
    secret_layer_id = _layer_id;
    secret_tile_base_visible = (secret_layer_id != -1) ? layer_get_visible(secret_layer_id) : true;
}

var player = instance_find(oPlayer, 0);
var dk = instance_find(oDonkey_kong, 0);
var actor = noone;

var in_secret_passage = false;
secret_entry = noone;
secret_actor = noone;
secret_best_dist = 1000000000;

var _secret_actors = scr_multiplayer_active() ? [player, dk] : [player];
for (var _actor_i = 0; _actor_i < array_length(_secret_actors); _actor_i++) {
    var _candidate = _secret_actors[_actor_i];
    if (_candidate == noone || !instance_exists(_candidate)) continue;
    if (variable_instance_exists(_candidate, "coop_state") && _candidate.coop_state != "alive") continue;

    secret_candidate = _candidate;
    secret_actor_left = _candidate.bbox_left;
    secret_actor_top = _candidate.bbox_top;
    secret_actor_right = _candidate.bbox_right;
    secret_actor_bottom = _candidate.bbox_bottom;

    with (oSecretPassage) {
        var _margin_x = variable_instance_exists(id, "detect_margin_x") ? detect_margin_x : 24;
        var _margin_top = variable_instance_exists(id, "detect_margin_top") ? detect_margin_top : 16;
        var _margin_bottom = variable_instance_exists(id, "detect_margin_bottom") ? detect_margin_bottom : 112;

        var _left = bbox_left - _margin_x;
        var _top = bbox_top - _margin_top;
        var _right = bbox_right + _margin_x;
        var _bottom = bbox_bottom + _margin_bottom;

        var _overlaps = other.secret_actor_right >= _left
            && other.secret_actor_left <= _right
            && other.secret_actor_bottom >= _top
            && other.secret_actor_top <= _bottom;

        var _dist = point_distance(other.secret_candidate.x, other.secret_candidate.y, x, y);
        if (_overlaps && _dist < other.secret_best_dist) {
            other.secret_best_dist = _dist;
            other.secret_entry = id;
            other.secret_actor = other.secret_candidate;
            other.secret_detect_left = _left;
            other.secret_detect_top = _top;
            other.secret_detect_right = _right;
            other.secret_detect_bottom = _bottom;
        }
    }
}

actor = secret_actor;
in_secret_passage = secret_entry != noone;

if (player != noone) player.in_secret_passage = in_secret_passage && actor == player;
if (dk != noone) dk.in_secret_passage = in_secret_passage && actor == dk;

if (actor != noone) {
    if (variable_instance_exists(actor, "mask_sprite") && actor.mask_sprite != noone) {
        mask_sprite = actor.mask_sprite;
    } else if (player != noone && variable_instance_exists(player, "mask_sprite") && player.mask_sprite != noone) {
        mask_sprite = player.mask_sprite;
    }

    var _bbox_center_x = (actor.bbox_left + actor.bbox_right) * 0.5;
    var _bbox_center_y = (actor.bbox_top + actor.bbox_bottom) * 0.5;
    var _bbox_size = max(actor.bbox_right - actor.bbox_left, actor.bbox_bottom - actor.bbox_top) + mask_padding;

    if (!mask_initialized || (in_secret_passage && !secret_active)) {
        mask_actor_offset_x = round(_bbox_center_x - actor.x);
        mask_actor_offset_y = round(_bbox_center_y - actor.y);
        mask_target_size = max(1, round(_bbox_size));

        var _target_x = round(actor.x + mask_actor_offset_x);
        var _target_y = round(actor.y + mask_actor_offset_y);
        var _entry = secret_entry;

        if (_entry != noone) {
            var _entry_cx = (_entry.bbox_left + _entry.bbox_right) * 0.5;
            var _entry_cy = (_entry.bbox_top + _entry.bbox_bottom) * 0.5;
            mask_x = _target_x + sign(_target_x - _entry_cx) * 48;
            mask_y = _target_y + sign(_target_y - _entry_cy) * 32;
        } else {
            mask_x = _target_x;
            mask_y = _target_y;
        }

        var _target_scale = max(1, mask_target_size / max(1, sprite_get_width(mask_sprite)));
        mask_xscale = _target_scale;
        mask_yscale = _target_scale;
        mask_initialized = true;
    }

    var _target_x = round(actor.x + mask_actor_offset_x);
    var _target_y = round(actor.y + mask_actor_offset_y);
    var _target_scale = max(1, mask_target_size / max(1, sprite_get_width(mask_sprite)));

    mask_x = lerp(mask_x, _target_x, mask_follow_speed);
    mask_y = lerp(mask_y, _target_y, mask_follow_speed);
    mask_xscale = lerp(mask_xscale, _target_scale, 0.25);
    mask_yscale = mask_xscale;
    if (abs(mask_x - _target_x) < 0.05) mask_x = _target_x;
    if (abs(mask_y - _target_y) < 0.05) mask_y = _target_y;
    if (abs(mask_xscale - _target_scale) < 0.001) mask_xscale = _target_scale;
    mask_yscale = mask_xscale;
    mask_angle = 0;
    mask_alpha = 1;
}

if (secret_layer_id != -1) {
    depth = layer_get_depth(secret_layer_id) + secret_draw_depth_offset;
}

var should_draw_secret_tiles = in_secret_passage && (secret_layer_id != -1) && (mask_sprite != noone);

if (should_draw_secret_tiles) {
    var _cam = view_camera[0];
    var _sw = room_width;
    var _sh = room_height;

    if (_cam != -1) {
        _sw = ceil(camera_get_view_width(_cam));
        _sh = ceil(camera_get_view_height(_cam));
    }

    _sw = max(1, _sw);
    _sh = max(1, _sh);

    if (surface_exists(secret_surface)) {
        if (surface_get_width(secret_surface) != _sw || surface_get_height(secret_surface) != _sh) {
            surface_free(secret_surface);
            secret_surface = -1;
        }
    }

    if (!surface_exists(secret_surface)) {
        secret_surface = surface_create(_sw, _sh);
    }

    surface_ready = surface_exists(secret_surface);
} else {
    if (surface_exists(secret_surface)) {
        surface_free(secret_surface);
    }

    secret_surface = -1;
    surface_ready = false;
    if (!in_secret_passage) mask_initialized = false;
}

if (secret_layer_id != -1) {
    layer_set_visible(secret_layer_id, (should_draw_secret_tiles && surface_ready) ? false : secret_tile_base_visible);
}

secret_active = in_secret_passage;
