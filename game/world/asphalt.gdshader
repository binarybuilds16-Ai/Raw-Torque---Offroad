shader_type spatial;
uniform sampler2D mirror : filter_linear,repeat_disable;
uniform bool has_mirror = false;
uniform float wet = 1.;
varying vec3 world;
float hash(vec2 a){
	vec3 q=fract(vec3(a.xyx)*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 a){
	vec2 i=floor(a),u=fract(a);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=world.xz;
	float grain=noise(p*56.);
	float n=noise(p*vec2(.89,.4))+.22*noise(p*4.)+.09*grain;
	float puddle=smoothstep(.46,.63,n)*wet;
	float d=abs(p.x);
	float paint=max(step(abs(d-4.),.054),step(abs(d-0.09),.041)*step(.4,fract(p.y*.16)));
	ALBEDO=mix(vec3(.19,.206,.22),vec3(.94,.68,.31),paint)*(.66+grain*.51)*(1.-wet*.36);
	ROUGHNESS=mix(.86,.14,puddle);
	if(has_mirror){
		float f=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
		vec2 uv=vec2(SCREEN_UV.x,1.-SCREEN_UV.y);
		uv.y+=(grain-.5)*.009+(noise(p*8.+TIME*.55)-.5)*.006;
		EMISSION=texture(mirror,uv).rgb*(.16+.72*f)*puddle;
	}
}
