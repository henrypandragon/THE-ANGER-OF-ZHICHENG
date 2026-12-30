shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float swirl;
uniform float flash;

varying vec2 local_pos;
void vertex() {
	local_pos=(VERTEX-vec2(960.0,540.0))/1080.0;
}

void fragment() {
	vec2 p = local_pos;
	float r = length(p);
	float fall = 1.0 - smoothstep(0.0, 0.49, r);
	float a = swirl * fall * fall * 8.0;
	float cs = cos(a);
	float sn = sin(a);
	vec2 q = mat2(vec2(cs,sn),vec2(-sn,cs)) * p;
	q *= 1.0 - 0.53 * abs(swirl) * fall;
	vec2 offset = (q-p) * vec2(SCREEN_PIXEL_SIZE.x / SCREEN_PIXEL_SIZE.y, 1.0);
	vec3 c = textureLod(screen_tex, SCREEN_UV + offset, 0.0).rgb;
	// cos(12*theta + 43*r) = cos(6*beta), beta = 2*theta + 43*r/6.
	// Compute cos(beta) from the double angle, then use cos(3x) and cos(2x).
	float phase = r * (43.0 / 6.0);
	vec2 v = q + vec2(0.000001,0.0);
	vec2 twice = vec2(v.x*v.x-v.y*v.y,2.0*v.x*v.y);
	float b = dot(twice,vec2(cos(phase),-sin(phase))) / max(dot(v,v),1e-14);
	float triple = b*(4.0*b*b-3.0);
	float ray = clamp(2.0*triple*triple-1.0,0.0,1.0);
	float ray2 = ray*ray;
	float ray4 = ray2*ray2;
	float rays = ray4*ray4*ray2;
	COLOR = vec4(c + vec3(0.35,0.77,1.0)*abs(swirl)*fall*(0.28+0.7*rays)*flash,1.0);
}