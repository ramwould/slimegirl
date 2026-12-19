shader_type canvas_item;

const vec4 replacement_color = vec4(1.0, 1.0, 1.0, 1.0);
const float super_dim_amount = 0.35;

uniform bool use_extra_color_1 = false;
uniform bool use_extra_color_2 = false;
uniform vec4 extra_replace_color_1 : hint_color  = vec4(1.0, 0.0, 1.0, 1.0);
uniform vec4 extra_replace_color_2 : hint_color  = vec4(1.0, 0.0, 1.0, 1.0);

uniform vec4 color: hint_color = vec4(1.0);
uniform vec4 extra_color_1: hint_color = vec4(1.0);
uniform vec4 extra_color_2: hint_color = vec4(1.0);

uniform float max_color_distance = 0.01;

uniform bool super_dim = false;
uniform bool use_outline = false;

uniform vec4 outline_color : hint_color = vec4(0.0, 0.0, 0.0, 1.0);

bool same_color(vec3 color1, vec3 color2) {
    return distance(color1, color2) < max_color_distance;
}

bool is_outline_color(vec3 col) {
    if (same_color(col, replacement_color.rgb))
        return true;
    if (same_color(col, extra_replace_color_1.rgb))
        return true;
    if (same_color(col, extra_replace_color_2.rgb))
        return false;
}

void fragment() {
    vec4 col = texture(TEXTURE, UV);
    COLOR = col;
    if (same_color(col.rgb, replacement_color.rgb)) {
        COLOR.rgb = color.rgb;
        COLOR.a = texture(TEXTURE, UV).a;
    }
    if (use_extra_color_1 && same_color(col.rgb, extra_replace_color_1.rgb)) {
        COLOR.rgb = extra_color_1.rgb;
        COLOR.a = texture(TEXTURE, UV).a;
    }
    if (use_extra_color_2 && same_color(col.rgb, extra_replace_color_2.rgb)) {
        COLOR.rgb = extra_color_2.rgb;
//        COLOR.a = texture(TEXTURE, UV).a;
    }
    if (use_outline && col.a == 0.0) {
    float size_x = 1.0 / float(textureSize(TEXTURE, 0).x);
    float size_y = 1.0 / float(textureSize(TEXTURE, 0).y);

    float alpha = 0.0;

    vec4 right = texture(TEXTURE, UV + vec2(size_x, 0.0));
    vec4 left = texture(TEXTURE, UV + vec2(-size_x, 0.0));
    vec4 down = texture(TEXTURE, UV + vec2(0.0, size_y));
    vec4 up = texture(TEXTURE, UV + vec2(0.0, -size_y));
    
    alpha += float(right.a > 0.0 && is_outline_color(right.rgb));
    alpha += float(left.a > 0.0 && is_outline_color(left.rgb));
    alpha += float(down.a > 0.0 && is_outline_color(down.rgb));
    alpha += float(up.a > 0.0 && is_outline_color(up.rgb));

	vec4 tl = texture(TEXTURE, UV + vec2(-size_x, -size_y));
	vec4 tr = texture(TEXTURE, UV + vec2(size_x, -size_y));
	vec4 bl = texture(TEXTURE, UV + vec2(-size_x, size_y));
	vec4 br = texture(TEXTURE, UV + vec2(size_x, size_y));
	
	alpha += float(tl.a > 0.0 && is_outline_color(tl.rgb));
	alpha += float(tr.a > 0.0 && is_outline_color(tr.rgb));
	alpha += float(bl.a > 0.0 && is_outline_color(bl.rgb));
	alpha += float(br.a > 0.0 && is_outline_color(br.rgb));
		
    if (alpha > 0.0) {
        COLOR = vec4(outline_color.rgb, outline_color.a);
        }
    }

}