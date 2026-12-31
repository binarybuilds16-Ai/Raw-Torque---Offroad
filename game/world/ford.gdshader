shader_type spatial;
render_mode cull_disabled;
uniform bool mirror_enabled = false;
uniform sampler2D mirror_map : filter_linear, repeat_disable;
uniform sampler2D panorama : filter_linear, repeat_enable;
uniform sampler2D ripples : repeat_enable, filter_linear_mipmap;
varying vec3 p;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 flow=p.xz*vec2(.085,.39);
	vec2 wave=texture(ripples,flow-vec2(TIME*.046,0.)).rg;
	wave+=texture(ripples,flow.yx*.58+vec2(0.,TIME*.062)).gb;
	vec3 n=normalize(NORMAL+vec3(wave.x-.84,0.,wave.y-.7)*.24);
	vec3 reflected=normalize(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,n));
	vec2 uv=vec2(atan(reflected.x,reflected.z)*.159155+.5,.5-asin(abs(reflected.y))*.31831);
	vec3 light=texture(panorama,uv).rgb;
	float fresnel=pow(1.-clamp(dot(n,VIEW),0.,1.),3.);
	float bank=smoothstep(6.3,8.4,abs(p.z-56.-(sin(p.x*.115)*2.7+sin(p.x*.27)*.65)*smoothstep(5.,24.,abs(p.x-72.)))+wave.x);
	float foam=smoothstep(1.26,1.62,wave.x)*(.22+.64*bank);
	ALBEDO=mix(vec3(.066,.223,.227),light/(1.+light),.23+.6*fresnel)+foam;
	if(mirror_enabled){
		vec2 uv_mirror=vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+(wave-.8)*.024;
		vec3 mirror=texture(mirror_map,uv_mirror).rgb;
		float strength=(.29+.55*fresnel)*(1.-bank);
		ALBEDO *= 1.-strength;
		EMISSION = mirror*strength;
	}
	ROUGHNESS=.21;
	NORMAL=n;
	ALPHA=.58+.37*fresnel+.22*foam;
}
