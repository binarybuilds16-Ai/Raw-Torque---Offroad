shader_type spatial;
uniform sampler2D earth : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D meadow : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D stone : source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 vehicle;
uniform bool rain = false;
uniform bool detail = true;
varying vec3 pos;
varying vec2 lanes;
void vertex(){
	pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	lanes = UV;
}
void fragment(){
	vec2 p=pos.xz;
	float d=150.0-pos.z;
	float lane=min(abs(lanes.x),abs(lanes.y));
	float bank=abs(d-94.+(sin(p.x*.115)*2.7+sin(p.x*.27)*.65)*smoothstep(5.,24.,abs(p.x-72.)));
	vec3 base=texture(earth,p*0.198).rgb;
	vec3 grit=texture(meadow,mat2(vec2(.114,.081),vec2(-.081,.114))*p).rgb;
	vec3 cliff=texture(stone,p*.078+vec2(pos.y*0.033)).rgb;
	float noise=grit.r-base.g;
	float bend=lane+noise*1.6+sin(d*1.92)*.075;
	float grass=smoothstep(3.,5.,bend)*smoothstep(7.,10.,bank);
	grass*=smoothstep(12.,16.,max(abs(d),abs(pos.x))+noise*2.);
	float rut=1.-smoothstep(.14,.53,abs(lane-1.+noise*.33));
	float wet=max(1.-smoothstep(7.,10.,bank),1.-smoothstep(10.,14.,abs(d-139.)+noise*5.));
	float exposed=smoothstep(30.,54.,pos.y+noise*18.);
	exposed*=smoothstep(3.,6.,lane);
	wet=max(wet, smoothstep(27.,31.,p.x)*(1.-smoothstep(15.,19.,abs(d-465.))));
	exposed=max(exposed,(1.-smoothstep(27.,31.,p.x))*(1.-smoothstep(15.,19.,abs(d-465.))));
	vec3 trail=mix(base*vec3(.99,.96,.86),grit*vec3(.76,.68,.58),.39);
	trail*=1.-.22*rut;
	trail*=mix(vec3(1.),vec3(.38,.33,.32),wet);
	vec3 pasture=grit*vec3(.37,.51,.225)+cliff*vec3(.075,.1,.05);
	pasture*=.84+.16*sin(pos.x*.49+pos.z*.19);
	vec3 soil=mix(mix(trail,pasture,grass),cliff,exposed);
	float frost=smoothstep(588.,625.,d+noise*35.+sin(p.x*.25)*5.);
	vec3 snow=vec3(.44,.52,.63)*(.77+.35*grit.r+.24*cliff.r);
	snow*=1.-.38*rut-.22*(1.-grass);
	soil=mix(soil,snow,frost);
	if(detail){
		vec3 micro=texture(earth,p*.77).rgb;
		soil*=.73+micro.r*.78;
		float height=dot(soil,vec3(.3,.6,.1));
		vec2 slope=vec2(dFdx(height),dFdy(height));
		NORMAL=normalize(NORMAL+vec3(-slope.x,slope.y,0.)*.62);
	}
	float dune=smoothstep(15.,30.,-d);
	float salt=smoothstep(148.,158.,-d+noise*6.);
	float ripple=.944+.056*sin(p.y*13.+sin(p.x*.9)*3.+noise);
	vec3 sand=mix(vec3(.67,.373,.159),vec3(.714,.66,.547),salt);
	soil=mix(soil,sand*ripple*(.70+grit.r*.52+cliff.g*.38)*(1.-rut*.25),dune);
	float ice=(1.-smoothstep(6.,8.,abs(d-701.)))*(1.-smoothstep(2.8,3.3,lane));
	soil=mix(soil,vec3(.132,.248,.321)+grit*.28,ice);
	float puddle=0.;
	if (rain) {
		puddle=(1.-grass)*(1.-frost)*smoothstep(.05,.34,grit.r-base.r*.42+.09*sin(d*.91));
		soil=mix(soil*(.69+.31*frost),vec3(.092,.121,.148),puddle*.66);
	}
	float shadow=1.-smoothstep(0.45,2.1,length(pos-vehicle));
	ALBEDO=soil*(1.-.68*shadow);
	ROUGHNESS=mix(mix(.96,.39,wet*(1.-grass)),.17,max(ice,puddle));
}
