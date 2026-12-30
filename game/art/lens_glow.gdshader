shader_type spatial;
render_mode blend_add, unshaded, shadows_disabled, depth_draw_never, fog_disabled;
void fragment(){
	vec2 d=UV*2.-1.;
	float r=dot(d,d);
	float core=exp(-r*24.);
	float glow=exp(-r*5.)*.34;
	float streak=exp(-abs(d.y)*65.)*exp(-d.x*d.x*3.);
	ALBEDO=vec3(1.,.89,.69);
	ALPHA=(core+glow+streak*.32)*smoothstep(.12,.85,dot(NORMAL,VIEW));
}
