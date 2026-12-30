shader_type spatial;
uniform vec3 accent : source_color = vec3(.96,.46,.08);
uniform bool platform = true;
varying vec3 local;
void vertex(){ local=VERTEX; }
float line(float d,float w){
	float aa=max(.0005,fwidth(d)*.55);
	return 1.-smoothstep(w-aa,w+aa,abs(d));
}
void fragment(){
	vec2 p=local.xz;
	float r=length(p);
	float a=atan(p.y,p.x);
	float brushed=.5+.5*sin(89.*p.x+4.*sin(p.y*6.))*(1.-smoothstep(.015,.035,fwidth(p.x)));
	float groove=0.;
	float light=0.;
	float shade=1.;
	vec3 steel=vec3(.235,.269,.29);
	if(platform){
		// Anisotropic machining bands fade below a pixel.
		float rings=sin(r*280.)*(1.-smoothstep(.005,.023,fwidth(r)));
		steel+=.018*rings;
		groove=line(r-2.43,.011)+line(r-2.7,.017);
		float outer=smoothstep(2.48,2.50,r)*(1.-smoothstep(2.64,2.66,r));
		float division=abs(sin(a*48.));
		light=outer*line(division,.21)*.57+line(r-2.73,.018);
		shade=.32+.68*smoothstep(.52,1.14,length(p/vec2(1.28,2.45)));
	}else{
		steel=vec3(.09,.128,.158);
		vec2 tile=abs(mod(p+1.,2.)-1.);
		groove=line(max(tile.x,tile.y)-1.,.01);
		light=.38*exp(-abs(r-2.93)*5.)+.5*line(r-3.35,.016);
		shade=.28+.72*smoothstep(2.85,3.34,r);
	}
	ALBEDO=(steel+.025*(brushed-.5))*shade*(1.-.72*min(1.,groove));
	METALLIC=.45;
	ROUGHNESS=.38+.14*brushed;
	EMISSION=accent*light;
}
