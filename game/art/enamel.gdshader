shader_type spatial;
uniform sampler2D panorama : filter_linear, repeat_enable;
uniform vec4 tint : source_color;
uniform float brightness = 1.0;
uniform bool studio = false;
uniform sampler2D soil : source_color, repeat_enable, filter_linear_mipmap;
uniform float wet = 0.;
uniform float mud = 0.0;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 r = normalize(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL));
	float edge = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.);
	float horizon = smoothstep(-.18,.38,r.y);
	vec2 uv = vec2(atan(r.x,r.z)*.159155+.5,.5-asin(clamp(abs(r.y),0.,1.))*.31831);
	vec3 sky = texture(panorama,uv).rgb;
	vec3 reflected = sky/(1.+sky)*(.12+.88*horizon);
	if (studio) {
		float strip = smoothstep(.945,.997,cos(atan(r.x,r.z)*26.));
		reflected = vec3(.42,.57,.69)*(.15+.42*horizon+.63*strip);
	}
	float shade = .61+.39*smoothstep(.02,.71,local.y);
	// Fine orange-peel clearcoat. Fade the detail before it aliases at distance.
	vec2 q=vec2(local.x+local.z,local.y)*5.5;
	float peel=(texture(soil,q).r-.29)*(1.-smoothstep(.02,.12,length(fwidth(q))));
	float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),5.);
	ALBEDO = tint.rgb*shade;
	EMISSION = reflected*(.068+.26*edge)*brightness;
	METALLIC = .29;
	ROUGHNESS = clamp(mix(.27,.135,wet)+peel*.22,.10,.41);
	EMISSION += reflected*(.026+.12*fresnel);
	AO=shade;
	AO_LIGHT_AFFECT=.18;
	EMISSION += reflected*wet*(.075+.18*edge);
	ALBEDO *= 1.-wet*.12;
	SPECULAR = .37;
	if (mud > .001) {
		vec2 uv_soil = vec2(local.x+local.z,local.y+.21*local.x)*.86;
		vec3 dirt = texture(soil,uv_soil).rgb;
		float grit = texture(soil,uv_soil*3.47).g;
		float edge_y = -.21 + mud*(.36+dirt.r*.67+grit*.58);
		float cover = (1.-smoothstep(edge_y-.09,edge_y+.06,local.y))*smoothstep(.0,.24,mud);
		ALBEDO = mix(ALBEDO,dirt*vec3(.49,.34,.22)+vec3(.037,.022,.011),cover);
		EMISSION *= 1.-cover;
		METALLIC *= 1.-cover;
		ROUGHNESS = mix(ROUGHNESS,.76,cover);
	}
}
