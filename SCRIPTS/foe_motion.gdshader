shader_type spatial;
render_mode cull_disabled;
uniform sampler2D skin : source_color, filter_linear_mipmap;
uniform vec4 dye : source_color;
uniform vec4 motion; // clock, gait, wind-up, follow-through
uniform vec3 reaction;
void vertex(){
 float y=clamp(VERTEX.y,0.,1.);
 float torso=smoothstep(.35,.82,y);
 float gait=motion.y;
 float side=sign(VERTEX.x-.014);
 float leg=(1.-smoothstep(.09,.49,y))*gait;
 float stride=sin(motion.x)*side;
 VERTEX.x+=.098*leg*stride+torso*(.052*motion.z-.074*motion.w+reaction.x*.05);
 VERTEX.y+=.048*leg*max(0.,cos(motion.x)*side)+torso*(.008*sin(.21*motion.x)-.041*motion.z-.032*reaction.x);
 float weapon=(1.-smoothstep(-.25,-.045,VERTEX.x))*smoothstep(.25,.56,y);
 VERTEX.x+=weapon*(.085*motion.z-.09*motion.w);
 VERTEX.y+=weapon*(.074*motion.z-.045*motion.w);
 VERTEX.z+=.024*torso*side*(motion.z-motion.w);
}
void fragment(){
 vec4 paint=texture(skin,UV);
 if(paint.a<.32)discard;
 ALBEDO=mix(paint.rgb,vec3(dot(paint.rgb,vec3(.21,.72,.07))),.16);
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 ALBEDO*=mix(vec3(1.),dye.rgb,.32);
 ROUGHNESS=.61;METALLIC=.18;
 EMISSION=dye.rgb*.095*rim+ALBEDO*(vec3(.165)+reaction.y*vec3(.52,.21,.059)+reaction.z*vec3(.84,.64,.46));
}
