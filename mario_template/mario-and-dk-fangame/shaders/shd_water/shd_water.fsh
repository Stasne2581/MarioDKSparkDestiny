varying vec2 v_vTexcoord;
varying vec4 v_vColour;
varying vec2 v_vWorldPos;

uniform sampler2D displacementMap;
uniform float time;
uniform float map_fog_clip_enabled;
uniform vec2 map_fog_center;
uniform vec2 map_fog_radius;
uniform float map_fog_feather;

void main() {
    vec2 time_offset = vec2(time, -time / 2.0) / 4.0;
    vec4 displace = texture2D(displacementMap, v_vTexcoord + time_offset);
    float brightness = ((displace.r + displace.g + displace.b) / 3.0) - 0.5;
    vec2 offset = vec2(brightness, 0.0) / 4.0;
    vec4 water = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord + offset);

    if (map_fog_clip_enabled > 0.5) {
        vec2 safe_radius = max(map_fog_radius, vec2(1.0));
        float dist_to_fog = length((v_vWorldPos - map_fog_center) / safe_radius);
        float feather = max(map_fog_feather, 0.0) / max(1.0, min(safe_radius.x, safe_radius.y));
        float keep = 1.0 - smoothstep(1.0, 1.0 + feather, dist_to_fog);
        water.a *= keep;
        if (water.a <= 0.01) {
            discard;
        }
    }

    gl_FragColor = water;
}
