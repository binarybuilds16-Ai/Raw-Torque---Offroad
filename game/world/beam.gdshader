shader_type spatial;
render_mode blend_add, unshaded, shadows_disabled, depth_draw_never;
void fragment(){
	float edge = smoothstep(0.0,.65,abs(dot(NORMAL,VIEW)));
	ALBEDO = vec3(1.,.69,.36);
	ALPHA = .18*edge*pow(1.-UV.y,1.9);
}
