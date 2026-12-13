shader_type canvas_item;
render_mode unshaded;
uniform float seconds = 0.0;
uniform float dawn : hint_range(0, 1) = 0.0;
uniform float echo_age = 10.0;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * .1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
float crags(float x) {
	float height = 0.0;
	float scale = 0.5;
	for(int octave=0; octave<6; octave++){
		height += noise(vec2(x,2.36)) * scale;
		scale *= .54;
		x = x * 2.13 - 6.45;
	}
	return height;
}
void fragment() {
	vec2 uv = UV;
	float horizon = .618;
	vec2 p = uv;
	float depth = max(0.,uv.y-horizon);
	float t = seconds * .28;
	float ripple = noise(vec2(uv.x*36.0+t, uv.y*590.0-t*3.0))-.5;
	float wave = noise(vec2(uv.x*11.0-t, uv.y*220.0+t*2.0))-.5;
	if(depth>0.){
		p.y = horizon-depth*.88 + (ripple+.6*wave)*(.015+depth*.28);
		p.x += (ripple+.6*wave)*(.009+depth*.13);
	}
	vec2 offset = (p-vec2(.708,.323))*vec2(1.77778,1.);
	float d = length(offset);
	float mist = noise(p*vec2(3.8,8.)+vec2(t*.025,0.))*.6+noise(p*vec2(12.,31.))*.28+noise(p*vec2(28.,69.))*.12;
	vec3 sky = mix(vec3(.024,.059,.113),vec3(.13,.49,.53),smoothstep(-.1,.63,p.y+.14*(mist-.5)));
	sky = mix(sky, mix(vec3(.24,.22,.37),vec3(.98,.57,.35),p.y*1.6),dawn);
	sky += vec3(.44,.42,.29)*exp(-d*4.6)*(.48+mist);
	sky += vec3(.52,.41,.23)*exp(-abs(d-.168)*12.)*.66;
	vec3 moon = vec3(1.,.885,.676) + (.075*noise(p*90.)+.1*mist-.07);
	sky = mix(sky,moon,1.-smoothstep(.164,.166,d));
	sky -= vec3(.10,.095,.074)*smoothstep(.47,.79,noise(p*vec2(5.,70.)+t*.04))*smoothstep(.10,.42,p.y);
	for (int layer=0;layer<5;layer++) {
		float i=float(layer);
		float peak = crags(p.x*(6.2+i*.64)+i*56.14);
		float y = .508 + i*.039 - (peak-.19)*.3 - abs(p.x-.7)*.15;
		float haze = smoothstep(y, y+.115, p.y);
		vec3 stone = mix(vec3(.14,.322,.36),vec3(.016,.076,.102),i*.25);
		stone = mix(stone, vec3(.415,.24,.26)*(1.-i*.18),dawn*.81);
		stone += vec3(.078,.125,.121)*haze*mist*(2.45-i*.40);
		stone += vec3(.15,.12,.073)*exp(-abs(p.x-.71)*6.)*(1.-i*.18);
		sky = mix(sky,stone,smoothstep(y,y+.0018,p.y));
	}
	if(depth>0.){
		sky = mix(sky, vec3(.006,.047,.075),.32+depth*1.16);
		float stripe = abs(p.x-.708+.02*wave);
		float path = exp(-stripe*stripe/(.00013+depth*depth*.104));
		sky += vec3(1.,.67,.34)*path * (.08+1.4*smoothstep(.16,.51,ripple+.48*wave));
		sky += vec3(.32,.52,.5)*smoothstep(.21,.54,ripple+.45*wave)*(.65-depth);
	}
	float left = 1.-smoothstep(.1,.60,uv.x);
	sky = mix(sky,vec3(.011,.045,.064),left*.71);
	sky *= 1.0-.55*pow(length((uv-.5)*vec2(1.2,1.05)),2.);
	sky += (hash(floor(uv*vec2(1600.,900.)))-.5)*.042;
	COLOR = vec4(sky,1.);
}
