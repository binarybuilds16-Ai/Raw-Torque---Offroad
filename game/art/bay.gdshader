shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 accent : source_color = vec3(.96,.46,.08);
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
	float angle=atan(local.z,local.x)*1.909859;
	float y=local.y+4.;
	float x=abs(fract(angle)-.5);
	float height=1.-smoothstep(1.3,2.1,abs(y-2.85));
	float panel=1.-smoothstep(.46,.49,x);
	vec3 steel=mix(vec3(.028,.042,.057),vec3(.125,.173,.205),panel*(.35+.65*height));
	float grooves=smoothstep(.095,.14,abs(fract(angle*16.)-.5));
	steel*=.76+.24*grooves;
	float rail=abs(y-.39);
	float strip=abs(x-.35);
	float channel=1.-smoothstep(.02,.036,strip);
	steel*=1.-.85*channel;
	float light=(1.-smoothstep(.008,.015,strip))*height;
	vec3 key=vec3(.77,.91,1.);
	vec3 glow=key*height*(light*1.4+.22*exp(-strip*18.));
	glow+=accent*(1.3*(1.-smoothstep(.024,.04,rail))+.36*exp(-rail*5.));
	glow+=accent*.7*(1.-smoothstep(.006,.02,abs(y-.54)));
	ALBEDO=steel+glow;
}
