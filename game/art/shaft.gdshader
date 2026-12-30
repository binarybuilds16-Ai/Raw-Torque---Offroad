shader_type spatial;
render_mode blend_add, unshaded, shadows_disabled, depth_draw_never, fog_disabled, cull_back;
uniform float strength = .08;
void fragment(){
	float alignment=smoothstep(.0,.76,abs(dot(NORMAL,VIEW)));
	float fade=1.-UV.y;
	ALBEDO=vec3(1.,.84,.58);
	ALPHA=alignment*fade*fade*strength;
}
