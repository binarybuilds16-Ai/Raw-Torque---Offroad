shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, filter_linear, repeat_disable;
uniform float blur : hint_range(0., 0.02) = 0.;
uniform float grade : hint_range(0., 1.) = .6;
uniform vec2 focus = vec2(.5,.46);

void fragment(){
	vec2 p = SCREEN_UV-focus;
	float radius = dot(p,p);
	vec3 color = texture(frame,SCREEN_UV).rgb;
	if(blur>.0001){
		vec2 d = p*blur*smoothstep(.025,.30,radius);
		color = (color*2.+texture(frame,SCREEN_UV+d).rgb+texture(frame,SCREEN_UV-d).rgb
			+texture(frame,SCREEN_UV+2.*d).rgb+texture(frame,SCREEN_UV-2.*d).rgb)/6.;
	}
	float l = dot(color,vec3(.2126,.7152,.0722));
	vec3 film = (color-.42)*1.06+.42;
	film += vec3(-.014,.009,.024)*(1.-smoothstep(.04,.46,l));
	film += vec3(.038,.014,-.018)*smoothstep(.46,.92,l);
	film *= 1.-.13*smoothstep(.125,.5,radius);
	COLOR = vec4(mix(color,clamp(film,0.,1.),grade),1.);
}
