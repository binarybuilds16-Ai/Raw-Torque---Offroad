shader_type spatial;
render_mode unshaded;
uniform sampler2D panorama : filter_linear, repeat_enable;
uniform bool studio = false;
uniform float wet = 0.;
uniform float brightness = 1.;
void fragment(){
	vec3 r = normalize(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL));
	vec2 uv = vec2(atan(r.x,r.z)*0.159155+0.5,0.5-asin(min(abs(r.y),1.))*0.31831);
	vec3 light = texture(panorama,uv).rgb;
	float edge = pow(1.0-max(dot(NORMAL,VIEW),0.0),3.0);
	float sky = smoothstep(-0.14,0.41,r.y);
	vec3 tint = vec3(.045,.081,.103)+vec3(.073,.113,.139)*sky;
	float outline = smoothstep(-.13,.06,r.y+.05*sin(17.*r.x)+.03*cos(31.*r.z));
	vec3 sheen = vec3(.079,.143,.189)*outline;
	if (studio) {
		float beam = smoothstep(.978,.999,cos(atan(r.x,r.z)*19.));
		sheen = vec3(.28,.39,.47)*(.19*sky+.51*beam);
	}
	ALBEDO = (tint+sheen+light/(1.+light)*(.26*sky+.29*edge+.14*wet))*brightness;
}
