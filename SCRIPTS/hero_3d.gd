extends Skeleton3D
# Coordinates on the supplied turnaround, converted to metres in the bind pose.
const reference=preload('res://ART/IMPERIAL/turn.png')
var joints={}
var origin={}
var gear={}
var mats={}
var held=[]
func material(key):
 if mats.has(key):return mats[key]
 var m=StandardMaterial3D.new();m.cull_mode=BaseMaterial3D.CULL_DISABLED
 if key in ['hide','linen','skin','trim']:
  m.albedo_texture=reference;m.albedo_color=Color(.98,.98,.98);m.roughness=.84 if key=='linen' else .59;m.metallic=.32 if key=='trim' else 0.
 else:
  m.albedo_color=Color(key);m.roughness=.43 if key in ['b49a69','86939e','4c5158'] else .78;m.metallic=.68 if m.roughness<.5 else 0.
 var grain='weave' if key=='linen' else ('steel' if m.metallic>.1 else 'hide')
 if key!='skin':
  var surface=load('res://ART/IMPERIAL/'+grain+'_detail.png');m.detail_enabled=true;m.detail_blend_mode=BaseMaterial3D.BLEND_MODE_MUL;m.detail_normal=surface;m.detail_uv_layer=BaseMaterial3D.DETAIL_UV_2;m.uv2_scale=Vector3.ONE*(7. if key in ['linen','hide'] else 1.);m.roughness_texture=surface;m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_ALPHA;m.roughness=minf(1.,m.roughness*1.28)
 if key=='skin':m.metallic=0.;m.roughness=.71;m.albedo_color=Color('efdcc9')
 if key=='86939e':m.metallic=.8;m.roughness=.74
 mats[key]=m;return m
func bone(id,parent,x,y,z=0.):
 var i=add_bone(id);var pt=Vector3(x,y,z);origin[id]=pt
 if parent!='':set_bone_parent(i,find_bone(parent));pt-=origin[parent]
 set_bone_rest(i,Transform3D(Basis.IDENTITY,pt));reset_bone_pose(i)
 var mount=BoneAttachment3D.new();mount.name=id+'Mount';add_child(mount);mount.bone_idx=i;joints[id]=mount
var covered=0.
var lean=0.
var weight=1.
var gait=0.
var prev_clock=-1.
var previous_field=false
var landing=0.
var airborne=false
var stance=0.
var tip=Vector3.ZERO
var trail=[]
var last_attack=-1
var last_phase=0.
func turn(id,x=0.,y=0.,z=0.):
 var i=find_bone(id);var target=Quaternion.from_euler(Vector3(x,y,z))
 set_bone_pose_rotation(i,get_bone_pose_rotation(i).slerp(target,weight).normalized())
func sample_arc(row,i,u):
 return cubic_interpolate(float(row[i]),float(row[i+1]),float(row[maxi(0,i-1)]),float(row[mini(6,i+2)]),u)
func mesh(id,m,key,pt):
 var n=MeshInstance3D.new();n.mesh=m;n.material_override=material(key);joints[id].add_child(n);n.position=pt-origin[id];return n
func oval(id,pt,sz,key):
 var m=SphereMesh.new();m.radial_segments=12;m.rings=7;var n=mesh(id,m,key,pt);n.scale=sz;return n
func brick(id,pt,sz,key):
 var m=BoxMesh.new();m.size=sz;return mesh(id,m,key,pt)
func shell(id,key,rows,side=1):
 var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in range(rows.size()-1):
  for i in 32:
   for b in [0,1,2,2,1,3]:
    var row=rows[j+(b>>1)];var angle=TAU*(i+(b%2))/32.;var sn=sin(angle);var co=cos(angle)
    var x=side*row[1]+row[2]*sn;var z=row[3]*co+(row[4] if row.size()>4 else 0.)
    var u=(156.+x*.92) if cos((i+.5)*TAU/32.)>=0 else (869.-x*.90)
    var before=rows[maxi(0,j+(b>>1)-1)];var after=rows[mini(rows.size()-1,j+(b>>1)+1)]
    var slope=((after[2]-before[2])*sn*sn+(after[3]-before[3])*co*co)/float(after[0]-before[0]);var normal=Vector3(sn,slope,co).normalized()
    tool.set_normal(normal);tool.set_uv2(Vector2(u/1024.,row[0]/424.));tool.set_uv(Vector2(u/1024.,row[0]/424.));tool.add_vertex(Vector3(x,415-row[0],z)/200.-origin[id])
 tool.generate_tangents();tool.index()
 var n=mesh(id,tool.commit(),key,origin[id]);return n
func _ready():
 bone('Pelvis','',0,.99);bone('Chest','Pelvis',0,1.09);bone('Head','Chest',0,1.625);bone('Mantle','Pelvis',0,1.07)
 shell('Chest','linen',[[81,0,15,14],[95,0,35,22],[120,0,46,26],[153,0,40,23],[184,0,32,20],[205,0,34,19]])
 shell('Pelvis','hide',[[175,0,33,22],[182,0,38,24],[210,0,40,25],[223,0,37,23]])
 shell('Mantle','linen',[[203,0,37,23],[228,0,45,27],[261,0,49,29],[279,0,39,27],[289,0,13,26]])
 shell('Head','skin',[[32,0,1,2],[35,0,12,12],[43,0,18,17],[55,0,19,20],[64,0,18,19,1],[74,0,15,16,3],[82,0,10,11,6],[86,0,10,10],[96,0,12,12]])
 oval('Head',Vector3(0,1.8,-.06),Vector3(.19,.214,.135),'35261e');oval('Head',Vector3(0,1.76,-.145),Vector3(.092,.128,.085),'392921')
 oval('Head',Vector3(0,1.764,.099),Vector3(.021,.039,.023),'ab775d')
 gear[11]=[oval('Head',Vector3(0,1.854,0),Vector3(.235,.154,.251),'4c5158'),oval('Head',Vector3(0,1.822,0),Vector3(.24,.026,.259),'b49a69')]
 gear[2]=[shell('Chest','4c5158',[[113,0,41,25],[133,0,46,29],[160,0,40,26],[178,0,34,23]]),shell('Chest','b49a69',[[168,0,38,26],[172,0,37,25]])]
 gear[6]=[oval('Chest',Vector3(0,1.39,.147),Vector3(.083,.089,.018),'b49a69')]
 for j in 8:
  var a=j*PI/4.;var ray=brick("Chest",Vector3(.052*sin(a),1.39+.052*cos(a),.151),Vector3(.008,.023,.011),"b49a69");ray.rotation.z=-a;gear[6].append(ray)
 gear[10]=[];gear[13]=[];gear[12]=[]
 for side in [-1,1]:
  var s='L' if side==1 else 'R';var arm=s+'Arm';var fore=s+'Elbow';var hand=s+'Hand';var thigh=s+'Hip';var leg=s+'Knee';var foot=s+'Foot'
  bone(arm,'Chest',side*.239,1.505);bone(fore,arm,side*.325,1.19);bone(hand,fore,side*.377,.945)
  bone(thigh,'Pelvis',side*.105,.96);bone(leg,thigh,side*.17,.47);bone(foot,leg,side*.18,.141)
  shell(arm,'hide',[[91,40,4,9],[103,46,14,23],[120,50,16,23],[148,56,13,16]],side)
  oval(arm,Vector3(side*.241,1.564,0),Vector3(.159,.042,.236),'724a34').rotation.z=-side*.32
  shell(arm,'skin',[[139,54,11,14],[161,61,10,11],[182,66,10,11]],side)
  shell(fore,'trim',[[173,66,11,13],[188,69,12,13],[216,73,9,10],[226,74,8,9]],side)
  shell(hand,'skin',[[221,74,7,9],[233,75,8,10],[244,75,6,7]],side)
  for finger in 4:oval(hand,Vector3(side*.377,.869+absf(finger-1.5)*.005,(finger-1.5)*.017),Vector3(.033,.051,.018),'88593e')
  oval(hand,Vector3(.348*side,.9,.022),Vector3(.031,.059,.029),'a17052')
  shell(thigh,'hide',[[212,20,16,17],[268,26,21,21],[298,31,18,18],[323,33,15,16]],side)
  shell(leg,'hide',[[316,33,15,16],[330,34,19,18],[345,35,16,15],[378,36,12,13],[391,36,11,14]],side)
  shell(foot,'hide',[[380,36,11,13],[393,37,12,18,3],[405,40,14,27,11],[414,40,14,28,11],[415,40,12,25,11]],side)
  gear[10].append(oval(fore,Vector3(side*.36,1.046,.01),Vector3(.124,.167,.136),'b49a69'))
  gear[13].append(oval(foot,Vector3(side*.20,.043,.088),Vector3(.16,.086,.25),'4c5158'))
  gear[12].append(oval(leg,Vector3(side*.176,.353,.056),Vector3(.15,.27,.086),'4c5158'))
  if side==1:
   gear[9]=[oval(fore,Vector3(.445,1.05,.106),Vector3(.12,.64,.50),'4c5158'),oval(fore,Vector3(.509,1.05,.106),Vector3(.08,.26,.23),'b49a69')]
  for w in ([0,1,7,8] if side<0 else [1]):
   var root=Node3D.new();joints[hand].add_child(root);root.position=Vector3(0,-.059,0);var holder=hand+str(w);joints[holder]=root;origin[holder]=Vector3.ZERO
   held.append([root,w,side]);var pole=w>=7;var length=[.81,.34,0,0,0,0,0,1.44,.79][w]
   brick(holder,Vector3(0,0,.03),Vector3(.032,.034,.35),'563923');brick(holder,Vector3(0,0,.112),Vector3(.033,.215 if not pole else .05,.036),'b49a69')
   brick(holder,Vector3(0,0,.112+length/2),Vector3(.027,.032 if pole else .057,length),'563923' if pole else '86939e')
   if w==8:brick(holder,Vector3(0,.07,.84),Vector3(.062,.32,.155),'86939e').rotation.x=.16
   else:oval(holder,Vector3(0,0,length+.11),Vector3(.028,.056,.20),'86939e')
# Hand-authored pitch samples following the sheet preparation, strike and return poses.
const arcs=[ [.3,.6,1.2,1.65,1.35,.82,.4], [.4,1.16,2.47,2.83,1.18,.72,.4], [.24,.13,.45,1.32,2.12,1.36,.35], [.32,1.04,1.47,1.54,1.41,.9,.36], [.3,.75,1.52,1.04,1.57,.84,.37], [.48,1.72,2.3,1.59,.62,.36,.3], [.33,.84,1.65,1.14,1.53,.92,.33], [.34,.5,1.29,1.58,1.44,.85,.33] ]
func pose(g,field,preview):
 if g.page=='Pause':return
 var clock=g.world_time if field else g.t
 var reset=prev_clock<0 or clock<prev_clock or previous_field!=field
 var dt=clampf(clock-prev_clock,0.,.075) if not reset else 0.;previous_field=field;prev_clock=clock
 weight=1. if reset else 1.-exp(-dt*(48. if field and g.atk>=0 else 22.))
 if field and g.atk>=0 and g.impact>(.051 if g.atk==1 else .074):weight*=.16
 if reset:covered=g.step_distance;lean=0.;landing=0.;trail.clear();stance=0.;airborne=false
 if field and airborne and g.grounded:landing=1.
 airborne=field and not g.grounded;landing=maxf(0.,landing-dt*4.7)
 var compress=sin(landing*PI)*.105
 var t=clock;var p=g.p;var breath=sin(t*2.12);var shift=pow(maxf(0,sin(t*.84)),9);var speed=absf(g.vel.x) if field else 0.
 var a=g.atk if field else (0 if preview>0 else -1);var phase=g.elapsed/g.length if field and a>=0 else 1.-preview
 var src=g.clip if field and a>=0 else 0
 var local_frame=clampf(phase,0,1)
 if src>=0 and a>=0 and field:
  var total=4*int(g.sheets[src].get_width()/256)
  local_frame=(g.start_frame+local_frame*(g.frames-1))/maxf(1,total-1)
 var sample_at=clampf(local_frame*6,0,5.999);var frame=int(sample_at)
 var swing=sin(PI*clampf(phase,0,1)) if a>=0 else 0.;var crouch=field and g.slide>0;var guard=field and g.defending();var air=field and not g.grounded
 var pace=smoothstep(198.,352.,speed);var sprint=smoothstep(354.,446.,speed)
 var step=clampf(g.step_distance-covered,0.,36.) if field else 0.;covered=g.step_distance
 var climbing=field and (g.ledge or g.pull>0 or g.land.climbing>0)
 var ladder=field and g.land.climbing>0
 var pull=sin(PI*g.pull/.32) if field else 0.
 var drive=0. if not field else {'start':.14,'turn':-.22,'stop':-.13,'sprint':.17,'run':.075}.get(g.motion,0.)
 lean=lerpf(lean,drive,1.-exp(-dt*15.))
 var speed_ratio=smoothstep(0.,92.,speed)*(.61+.29*pace+.1*sprint) if not air and not crouch else 0.
 stance=lerpf(stance,speed_ratio,1.-exp(-dt*20.));gait=fmod(gait+TAU*step/(104.+48.*pace+25.*sprint),TAU)
 var stride=sin(gait)*stance
 var force=0.;var coil=0.;var follow=0.
 if a>=0:
  var c=g.contact if field else .46;var u=phase-c
  force=smoothstep(-.19,0.,u)*(1.-smoothstep(.055,.34,u));coil=smoothstep(0.,maxf(.05,c-.15),phase)*(1.-smoothstep(-.16,0.,u));follow=smoothstep(0.,.14,u)*(1.-smoothstep(.14,.37,u))
  if a==1 or p.blade==8:force*=1.24
  if g.stage==2 and field:coil*=-1.;follow*=-1.
 var hit=field and g.stun>0;var death=clampf((1.35-g.dead)*3,0,1) if field and g.dead>0 else 0.
 var root=Vector3(.016*sin(t*1.09),.99-(.48 if crouch else 0.)-.82*death-compress-.056*force-.053*absf(stride),.108*force-.06*coil-.092*float(hit))
 set_bone_pose_position(0,get_bone_pose_position(0).lerp(root,weight))
 turn('Pelvis',-death*1.5,smoothstep(.05,.89,phase)*TAU if a==3 else .18*coil-.21*force,.018*breath)
 turn('Chest',.021*breath+.15*stance+lean+.49*pull+.17*force+.9*compress-.09*coil+(.55 if crouch else (-.34 if hit else 0.)),.045*sin(t)+.39*coil-.57*force-.29*follow,.015*sin(t*.9))
 turn('Head',-.04*breath,-.13+.13*sin(t*.66)+.25*force-.2*coil,.025*breath);turn('Mantle',-.14*stance+.048*sin(t*2.9)+.13*compress,.04*sin(t*2)+.14*sin(gait-.49)*stance)
 for item in held:
  item[0].visible=item[1]==p.blade;item[0].rotation.x=lerpf(item[0].rotation.x,1.09-.23*shift-(.49 if p.blade==7 else 0.)+swing*(.55 if p.blade!=8 else .1)-.43*coil+.31*follow,weight)
 for k in gear:
  var on=p.armor if k==2 else (p.aura if k==6 else k in p.worn)
  for part in gear[k]:part.visible=on
 for s in ['L','R']:
  var d=1 if s=='L' else -1;var m=stride*d
  if climbing:
   var reach_cycle=d*sin(g.land.climbing*16.) if ladder else 0.
   turn(s+'Hip',-.56-.48*reach_cycle-.61*pull);turn(s+'Knee',.97+.5*reach_cycle+.57*pull);turn(s+'Foot',-.3)
   turn(s+'Arm',-2.5+.52*reach_cycle+.89*pull,0.,d*.04);turn(s+'Elbow',-.51-.64*pull);turn(s+'Hand',.21);continue
  turn(s+'Hip',(-1.32 if crouch else (-.73+.28*clampf(g.vel.y/600.,-1,1) if air and d==1 else m*(.64+.15*sprint)-.135*force-.8*compress)),0.,d*.02)
  turn(s+'Knee',1.94 if crouch else (.71 if air else maxf(0.,-cos(gait)*d)*stance*(.64+.4*pace+.32*sprint)+.28*force+1.7*compress));turn(s+'Foot',-.39*m-.8*compress+(g.tilt if field and not air else 0.))
  var lift=.12+.03*breath+.24*shift-(.28+.19*pace+.12*sprint)*m
  if d==-1 and a>=0:
   lift=lerpf(.15,2.59 if a==1 or p.blade==8 else 1.39,swing)
   if src>=0:lift=sample_arc(arcs[src],frame,sample_at-frame)
   elif p.blade==7:lift=.35+.98*swing
  if d==1 and p.blade==1 and a>=0:lift=.21+1.22*absf(sin(phase*TAU))
  if a>=0 and d==-1:lift=lerpf(lift,1.22 if p.blade!=7 else 1.48,clampf(force*.82,0.,1.))
  if guard:lift=1.04+.044*sin(t*3.)
  if field and g.ledge:lift=2.8
  turn(s+'Arm',-lift,d*.12,d*(.05+swing*.24));turn(s+'Elbow',-.28-.08*breath+.21*force-.32*coil-.28*stance-(.74 if guard else 0.),0.,-.1*d)
  turn(s+'Hand',.07*breath+.1*shift+swing*(1.5 if a==1 else .5),.06*d,0.)

 if a<0 or not field or last_attack!=a or phase<last_phase:trail.clear()
 last_attack=a;last_phase=phase
 if field and a>=0 and dt>0:
  var hand=get_bone_global_pose(find_bone('RHand'));var grip=joints['RHand'+str(p.blade)]
  tip=global_transform*hand*grip.transform*Vector3(0,0,{0:.99,1:.52,7:1.61,8:.92}[p.blade])
  if absf(phase-g.contact)<.19:trail.append([clock,tip,global_transform*hand.origin])
  while not trail.is_empty() and clock-trail[0][0]>.092:trail.pop_front()
