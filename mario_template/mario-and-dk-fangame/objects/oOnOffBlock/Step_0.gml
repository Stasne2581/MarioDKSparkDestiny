if (!variable_global_exists("on_off_state")) global.on_off_state = true;
if (!variable_instance_exists(id, "onoff_block_was_active")) onoff_block_was_active = false;

var _should_be_active = (block_type == 0 && global.on_off_state) || (block_type == 1 && !global.on_off_state);
var _became_active = _should_be_active && !onoff_block_was_active;
onoff_block_active = _should_be_active;

if (onoff_block_active) {
    sprite_index = onoff_block_solid_sprite;
    mask_index = -1;
    image_alpha = 1;

    if (_became_active) {
        function _onoff_push_actor_above(_actor) {
            if (_actor == noone || !instance_exists(_actor)) return;

            var _overlap_left = max(_actor.bbox_left, bbox_left);
            var _overlap_right = min(_actor.bbox_right, bbox_right);
            var _overlap_top = max(_actor.bbox_top, bbox_top);
            var _overlap_bottom = min(_actor.bbox_bottom, bbox_bottom);
            var _overlap_w = _overlap_right - _overlap_left;
            var _overlap_h = _overlap_bottom - _overlap_top;

            if (_overlap_w <= 0 || _overlap_h <= 0) return;

            var _actor_w = max(1, _actor.bbox_right - _actor.bbox_left);
            var _actor_cx = (_actor.bbox_left + _actor.bbox_right) * 0.5;
            var _center_inside = _actor_cx > bbox_left + 2 && _actor_cx < bbox_right - 2;

            if (!_center_inside || _overlap_w < _actor_w * 0.35) return;

            var _old_y = _actor.y;
            var _feet_offset = _actor.bbox_bottom - _actor.y;
            var _target_y = bbox_top - 1 - _feet_offset;

            _actor.y = _target_y;

            var _has_space = !place_meeting(_actor.x, _actor.y, oWall)
                && !place_meeting(_actor.x, _actor.y, Brick_block)
                && !place_meeting(_actor.x, _actor.y, Brick_block_piece)
                && !place_meeting(_actor.x, _actor.y, oQblock)
                && !place_meeting(_actor.x, _actor.y, oGeyser);

            if (_has_space) {
                if (variable_instance_exists(_actor, "yspd")) _actor.yspd = 0;
                if (variable_instance_exists(_actor, "wanted_yspd")) _actor.wanted_yspd = 0;
                if (variable_instance_exists(_actor, "on_ground")) _actor.on_ground = true;
                if (variable_instance_exists(_actor, "canJump")) _actor.canJump = max(_actor.canJump, 2);
                if (_actor.object_index == oPlayer) global.on_ground = true;
            } else {
                _actor.y = _old_y;
            }
        }

        for (var _m = 0; _m < instance_number(oPlayer); _m++) {
            _onoff_push_actor_above(instance_find(oPlayer, _m));
        }

        for (var _d = 0; _d < instance_number(oDonkey_kong); _d++) {
            _onoff_push_actor_above(instance_find(oDonkey_kong, _d));
        }
    }
} else {
    sprite_index = -1;
    mask_index = -1;
    image_alpha = 0.55;
}

onoff_block_was_active = onoff_block_active;
