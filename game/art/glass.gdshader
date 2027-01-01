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
	float sky = smoothstep(-0.04,0.60,r.y);
	vec3 tint = vec3(.022,.041,.052)+vec3(.06,.084,.102)*sky;
	// Break the reflected horizon into irregular tree crowns.
	float az = atan(r.x,r.z);
	float ridge = .12 + .075*sin(az*9.) + .04*cos(az*29.) + .023*sin(az*93.);
	float outline = smoothstep(ridge-.025,ridge+.025,r.y);
	vec3 sheen = vec3(.065,.102,.116)*outline;
	if (studio) {
		float beam = smoothstep(.978,.999,cos(atan(r.x,r.z)*19.));
		sheen = vec3(.28,.39,.47)*(.19*sky+.51*beam);
	}
	ALBEDO = (tint+sheen+light/(1.+light)*(.45*sky+.35*edge+.14*wet))*brightness;
}
