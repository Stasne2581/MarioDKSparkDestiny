varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform float u_time;
uniform vec2 u_resolution;
uniform float u_rain_strength;
uniform float u_rain_speed;
uniform float u_wind;
uniform float u_water_y;

float rain_hash(float n)
{
    return fract(sin(n) * 43758.5453123);
}

float rain_hash2(vec2 p)
{
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float rain_layer(vec2 uv, float density, float speed, float width, float alpha)
{
    vec2 q = uv;
    q.x += q.y * (0.48 + u_wind * 0.26);
    q.x += u_time * (0.10 + u_wind * 0.11);
    q.y += u_time * speed * u_rain_speed;

    vec2 grid = q * vec2(density, density * 0.33);
    vec2 cell = floor(grid);
    vec2 local = fract(grid);

    float rnd = rain_hash2(cell);
    float rnd2 = rain_hash2(cell + 17.37);
    float rnd3 = rain_hash2(cell + 71.91);
    float rnd4 = rain_hash2(cell + 5.49);

    float drop_x = 0.06 + rnd * 0.88;
    float drop_width = width * mix(0.58, 1.85, rnd2);
    float line = smoothstep(drop_width, 0.0, abs(local.x - drop_x));

    float start_y = 0.02 + rnd3 * 0.18;
    float drop_len = mix(0.28, 0.88, rnd4);
    float segment = smoothstep(start_y, start_y + 0.13, local.y) * (1.0 - smoothstep(start_y + drop_len, start_y + drop_len + 0.18, local.y));
    float broken = step(0.12, rnd2) * (1.0 - step(0.97, rnd3));
    float sparkle = mix(0.38, 1.0, rain_hash2(cell + 33.3));

    return line * segment * sparkle * broken * alpha;
}

float rain_scene_luma(vec2 uv)
{
    vec3 color = texture2D(gm_BaseTexture, clamp(uv, vec2(0.0), vec2(1.0))).rgb;
    return dot(color, vec3(0.299, 0.587, 0.114));
}

float rain_surface_mask(vec2 uv)
{
    vec2 px = 1.0 / max(u_resolution, vec2(1.0));
    float center = rain_scene_luma(uv);
    float up = rain_scene_luma(uv - vec2(0.0, px.y * 3.0));
    float down = rain_scene_luma(uv + vec2(0.0, px.y * 4.0));
    float left = rain_scene_luma(uv - vec2(px.x * 3.0, 0.0));
    float right = rain_scene_luma(uv + vec2(px.x * 3.0, 0.0));

    float vertical_edge = max(abs(center - up), abs(center - down));
    float horizontal_flatness = 1.0 - smoothstep(0.03, 0.16, abs(left - right));
    float lower_screen = smoothstep(0.24, 0.78, uv.y);

    return smoothstep(0.08, 0.22, vertical_edge) * horizontal_flatness * lower_screen;
}

float rain_splash_layer(vec2 uv)
{
    vec2 px = 1.0 / max(u_resolution, vec2(1.0));
    float surface = max(rain_surface_mask(uv), rain_surface_mask(uv + vec2(0.0, px.y * 7.0)));

    vec2 q = uv;
    q.x *= u_resolution.x / max(u_resolution.y, 1.0);
    q.x += u_wind * 0.08;

    vec2 grid = q * vec2(50.0, 68.0);
    vec2 cell = floor(grid);
    vec2 local = fract(grid) - 0.5;
    float rnd = rain_hash(cell.x * 47.9 + cell.y * 13.7);
    float active = step(0.45, rnd);
    float phase = fract(u_time * 4.8 + rnd);
    float life = 1.0 - smoothstep(0.15, 1.0, phase);

    vec2 p = local;
    p.y += phase * 0.42;
    float split_left = smoothstep(0.052, 0.0, abs(p.y - (p.x + 0.13) * 0.45));
    float split_right = smoothstep(0.052, 0.0, abs(p.y + (p.x - 0.13) * 0.45));
    float split_center = smoothstep(0.044, 0.0, abs(p.x)) * smoothstep(0.24, -0.12, p.y);
    float ripple = smoothstep(0.046, 0.0, abs(local.y + 0.30)) * smoothstep(0.62, 0.04, abs(local.x));

    float splash_shape = max(max(max(split_left, split_right), split_center * 0.9) * smoothstep(0.62, 0.03, length(p)), ripple * 0.85);
    return splash_shape * surface * active * life;
}

void main()
{
    vec2 screen_uv = v_vTexcoord;
    vec2 uv = screen_uv;
    uv.x *= u_resolution.x / max(u_resolution.y, 1.0);

    float rain = 0.0;
    float above_water = 1.0 - smoothstep(u_water_y - 0.006, u_water_y + 0.010, screen_uv.y);
    if (u_water_y > 1.04) above_water = 1.0;

    rain += rain_layer(uv, 37.0, 0.82, 0.046, 0.86);
    rain += rain_layer(uv + vec2(3.7, 1.9), 61.0, 1.24, 0.034, 0.66);
    rain += rain_layer(uv + vec2(8.2, 4.1), 101.0, 1.72, 0.025, 0.44);
    rain *= above_water;

    float splash = rain_splash_layer(v_vTexcoord) * above_water;
    float veil = smoothstep(0.15, 1.0, v_vTexcoord.y) * 0.10 * u_rain_strength;
    vec3 rain_color = vec3(0.66, 0.74, 0.82);
    float rain_alpha = clamp((rain * 0.82 + splash * 1.55) * u_rain_strength + veil * above_water, 0.0, 0.88);

    vec3 splash_color = mix(rain_color, vec3(0.82, 0.89, 0.94), splash);
    gl_FragColor = vec4(splash_color, rain_alpha) * v_vColour;
}
