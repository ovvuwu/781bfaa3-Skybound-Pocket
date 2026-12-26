extends Node3D
const model=preload('res://SCENES/CHARACTER/Player.tscn')
var hero
var court
var road
var sun
var cam
var side
var flags=[]
var flames=[]
var cache={}
var region=-1
var far_art
var env
var last_quality=-1
var contact_shadow
var edge_light
var yaw=1.29
func mat(k):
 if cache.has(k):return cache[k]
 var m=StandardMaterial3D.new()
 if k.begins_with('region/'):
  var base='res://ART/REGIONS/'+k.substr(7);m.albedo_texture=load(base+'.png');m.normal_enabled=true;m.normal_texture=load(base+'_n.png');m.normal_scale=.82;m.uv1_triplanar=true;m.uv1_world_triplanar=true;m.uv1_scale=Vector3.ONE*.29;m.albedo_color=Color(.80,.80,.84)
 elif k in ['slate','shale']:
  m=mat('rock').duplicate();m.albedo_color=Color('54516b' if k=='slate' else '716575');m.uv1_scale=Vector3.ONE*.63
 elif k in ['rock','wood','iron']:
  m.albedo_texture=load('res://ART/IMPERIAL/'+k+'.png');m.uv1_triplanar=true;m.uv1_world_triplanar=true;m.uv1_scale=Vector3.ONE*.36
  if k=='rock':m.normal_enabled=true;m.normal_texture=preload('res://ART/IMPERIAL/normal.png');m.normal_scale=.65;m.albedo_color=Color(.65,.63,.61)
 else:m.albedo_color=Color(k)
 if k in ['rock','slate','shale','iron','wood']:
  var grain=load('res://ART/IMPERIAL/'+('steel' if k=='iron' else 'quarry')+'_detail.png');m.roughness_texture=grain;m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_ALPHA;m.detail_enabled=true;m.detail_blend_mode=BaseMaterial3D.BLEND_MODE_MUL;m.detail_normal=grain;m.detail_uv_layer=BaseMaterial3D.DETAIL_UV_2;m.uv2_triplanar=true;m.uv2_world_triplanar=true;m.uv2_scale=Vector3.ONE*1.6
 m.roughness=.88
 if k=='iron':m.metallic=.72;m.roughness=.95
 if k=='ff8c35':m.emission_enabled=true;m.emission=Color('ffa541');m.emission_energy_multiplier=2.4
 cache[k]=m;return m
func block(root,loc,dims,k='rock',cylinder=false):
 var n=MeshInstance3D.new();var m
 if cylinder:
  m=CylinderMesh.new();m.top_radius=dims.x*.5;m.bottom_radius=dims.z*.5;m.height=dims.y;m.radial_segments=16
 else:m=BoxMesh.new();m.size=dims
 n.mesh=m;n.material_override=mat(k);root.add_child(n);n.position=loc;return n
func backdrop(root,k,loc,sz):
 var n=MeshInstance3D.new();var m=QuadMesh.new();m.size=sz;n.mesh=m;var paint=StandardMaterial3D.new();paint.albedo_texture=load('res://ART/WORLD/'+str(k)+'.png');paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;paint.disable_fog=true;n.material_override=paint;n.cast_shadow=0;root.add_child(n);n.position=loc;return n
func _ready():
 var atmosphere=WorldEnvironment.new();add_child(atmosphere);env=Environment.new();atmosphere.environment=env;env.background_mode=Environment.BG_COLOR;env.background_color=Color('9aa5af');env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color('d2def4');env.ambient_light_energy=.53;env.fog_enabled=true;env.fog_light_color=Color('bcc1ca');env.fog_density=.016
 sun=DirectionalLight3D.new();add_child(sun);sun.rotation_degrees=Vector3(-48,-34,0);sun.light_color=Color('ffe3bc');sun.light_energy=1.38;sun.shadow_enabled=true;sun.directional_shadow_max_distance=36;sun.shadow_bias=.04
 edge_light=DirectionalLight3D.new();add_child(edge_light);edge_light.rotation_degrees=Vector3(-22,147,0);edge_light.light_color=Color('b9cde1');edge_light.light_energy=.44;edge_light.light_cull_mask=2
 hero=model.instantiate();add_child(hero);court=Node3D.new();road=Node3D.new();add_child(court);add_child(road)
 for part in hero.find_children('*','MeshInstance3D',true,false):part.layers=3
 cam=Camera3D.new();cam.name='LOBBY_CAMERA';cam.fov=29;add_child(cam);side=Camera3D.new();side.name='GAMEPLAY_CAMERA';side.fov=32;add_child(side)
 var gradient=GradientTexture2D.new();gradient.gradient=Gradient.new();gradient.gradient.colors=PackedColorArray([Color(.04,.03,.02,.66),Color(.04,.03,.02,0)]);gradient.fill=GradientTexture2D.FILL_RADIAL;gradient.fill_from=Vector2(.5,.5);gradient.fill_to=Vector2(.5,0)
 contact_shadow=Sprite3D.new();contact_shadow.texture=gradient;contact_shadow.rotation.x=-PI*.5;contact_shadow.pixel_size=.018;contact_shadow.scale.y=.65;add_child(contact_shadow)
 backdrop(court,'court' ,Vector3(0,1.85,-38),Vector2(43,24));block(court,Vector3(0,-.24,-5),Vector3(39,.48,32))
 for d in [-1,1]:
  var x=d*6.5
  block(court,Vector3(x*1.6,2.1,-13),Vector3(14,4.2,1.4));block(court,Vector3(x,3.93,-11),Vector3(4.6,7.86,5.1),'rock',true);block(court,Vector3(x,7.83,-11),Vector3(5.1,.52,5.1),'rock',true)
  for j in 14:
   var u=TAU*j/14;block(court,Vector3(x+2.22*sin(u),8.37,-11+2.22*cos(u)),Vector3(.59,.77,.53)).rotation.y=u
  for j in 7:block(court,Vector3(d*(3.65+j*1.1),4.5,-13),Vector3(.68,.72,1.3))
  for j in 3:block(court,Vector3(x,2.2+j*2.1,-8.56),Vector3(.3,1,.2),'iron')
  var plinth=Vector3(d*3.25,0,-5.3)
  block(court,plinth+Vector3(0,.4,0),Vector3(1.12,.8,1.12));block(court,plinth+Vector3(0,.88,0),Vector3(1.27,.16,1.27))
  block(court,plinth+Vector3(0,1.78,0),Vector3(.53,1.68,.91),'rock',true);block(court,plinth+Vector3(0,2.74,0),Vector3(.85,.5,.54),'rock',true)
  block(court,plinth+Vector3(0,3.19,0),Vector3(.32,.5,.44),'rock',true)
  var bx=d*3.85;block(court,Vector3(bx,2.67,-6),Vector3(.084,5.34,.084),'wood');block(court,Vector3(bx,5,-6),Vector3(1.65,.08,.08),'wood')
  for j in 12:
   var b=block(court,Vector3(bx,4.88-j*.182,-6),Vector3(1.22-.035*j,.197,.034),'842f23');flags.append([b,j,d])
  for j in 3:
   block(court,Vector3(d*(3.1+j*.79),.39,-2.2-j),Vector3(.78,.78,.8),'wood').rotation.y=j*.42
  var q=Vector3(d*2.25,0,-2.7);block(court,q+Vector3(0,.56,0),Vector3(.14,1.12,.22),'iron',true);block(court,q+Vector3(0,1.15,0),Vector3(.62,.22,.24),'iron',true)
  for j in 5:flames.append(block(court,q+Vector3(.11*sin(j*3),1.35,.08*cos(j)),Vector3(.01,.42,.16),'ff8c35',true))
  var fire=OmniLight3D.new();court.add_child(fire);fire.position=q+Vector3(0,1.54,0);fire.light_color=Color('ff8730');fire.omni_range=3.8;fire.light_energy=2.8
  for j in 3:
   var sp=Sprite3D.new();sp.texture=load('res://ART/ENEMIES/0.png');sp.pixel_size=.0049;court.add_child(sp);sp.position=Vector3(d*(2.1+j*.63),.82,-8-j*1.45);sp.flip_h=d<0
var works
var active_land
func build(g):
 for n in road.get_children():n.queue_free()
 region=g.idx;far_art=backdrop(road,g.idx,Vector3(0,0,-40),Vector2(78,36))
 far_art.material_override.albedo_texture=load('res://ART/OATH/horizon%d.png'%region)
 far_art.material_override.albedo_color=Color(.87,.86,.92)
 pennants.clear()
 # Recessed arcades: masonry grouped per material, not one draw per stone.
 foe_nodes.clear();lamps.clear();spikes.clear();var batches={}
 landmarks(batches)
 # Paired vaulted bays alternate with open sight lines to the far city.
 for i in 6:
  var x=7.64+i*12.15;var z=-2.98 if i%2==0 else -3.72
  if i%2==1 and region in [1,2,4]:z-=2.2
  if i not in [[0,2,5],[1],[2,4],[0,3],[4],[2,5]][region]:
   var torch=Vector3(x-7.16,.18,-2.52)
   piece(batches,torch-Vector3.UP*1.66,Vector3(.16,3.24,.16),0.,'iron')
   lamps.append(block(road,torch,Vector3(.01,.44,.23),'ff8c35',true))
   continue
  for bay in 2:
   var cx=x+bay*4.38
   if bay==0 or i%2==0:
    piece(batches,Vector3(cx,1.7,z-.84),Vector3(4.46,10.5,.6),0.,'282736')
    for row in 21:
     for col in 4:
      if region in [1,4] and row>12+col:continue
      var brick=Vector3(cx+(col-1.5)*1.09+.22*(row%2),-3.22+row*.48,z-.48+.05*sin(row*5+col))
      piece(batches,brick,Vector3(1.066,.454,.36),0.,['slate','slate','shale'][(row+col)%3])
   for j in 13:
    var a=PI*(j+.5)/13.;piece(batches,Vector3(cx+2.15*cos(a),.42+2.16*sin(a),z+.12),Vector3(.36 if j!=6 else .5,.516,.58),a,'shale')
   piece(batches,Vector3(cx,3.06,z+.09),Vector3(4.41,.22,1.22),0.,'slate')
  for j in 3:
   var base=Vector3(x-2.19+j*4.38,0,z+.19)
   piece(batches,base+Vector3(0,1.23,0),Vector3(.69,9.6,.98),0.,'slate')
   for h in [-3.05,.4,3.05]:piece(batches,base+Vector3(0,h,0),Vector3(.96,.2,1.14),0.,'shale')
   if j==2:continue
   var point=base+Vector3(0,-.17-1.14*((i+j)%2),.88)
   piece(batches,point-Vector3(0,.48,0),Vector3(.085,.81,.13),.19,'wood');piece(batches,point-Vector3(0,.19,0),Vector3(.29,.16,.29),0.,'iron')
   lamps.append(block(road,point,Vector3(.02,.31,.19),'ff8c35',true))
  var mast=Vector3(x-4.,-.38,-5.4);piece(batches,mast,Vector3(.06,5.44,.06),.06,'wood')
  for j in 8:
   var strip=block(road,mast+Vector3(-.23-j*.144,2.-.056*j,0),Vector3(.155,.9-.06*j,.034),'524459');pennants.append([strip,j])
  for j in 4:piece(batches,Vector3(x-4.5+.41*j,-5.39,3.1),Vector3(.47,1.1+sin(j)*.5,.7),j*.31, 'slate')
  if region in [1,2,4]:
   var h=7.+i%4;piece(batches,Vector3(x-5,-5+h*.5,-16.),Vector3(4,h,4))
   for j in 4:piece(batches,Vector3(x-6.5+j,h-4.6,-14.5),Vector3(.58,.8,.75))
 for j in 18:
  var v=Vector3(j*.23-1.05,-2.96,-.83-.35*sin(j*4));piece(batches,v,Vector3(.25,.08+.18*absf(sin(j*7)),.34),j*.53,'shale')
 works=preload('res://SCENES/REGIONS/Works.tscn').instantiate();road.add_child(works);works.build(self,g,batches);active_land=g.land
 piece(batches,Vector3(-3.,-5.97,-1.05),Vector3(6,6,2.38),0.,"slate")
 piece(batches,Vector3(-2.6,-1.57,-.94),Vector3(5.14,3.74,2.17),0.,'slate')
 piece(batches,Vector3(-2.6,.34,-.94),Vector3(5.14,.17,2.28),0.,'rock')
 piece(batches,Vector3(-.22,.04,-3.),Vector3(.52,6.25,.79),0.,'slate')
 piece(batches,Vector3(-2.4,2.09,-3.),Vector3(4.9,.2,.94))
 for h in [-1.3,.1,2.11]:piece(batches,Vector3(-.22,h,-3.),Vector3(.78,.21,1.12))
 gate=Node3D.new();road.add_child(gate);gate.position=Vector3(62.6,-2.97,-.65)
 for j in 8:block(gate,Vector3(j*.22-.77,3,0),Vector3(.19,6,.24),'wood')
 for j in 4:block(gate,Vector3(0,j*1.57+.54,.13),Vector3(1.88,.15,.1),'iron')
 for sign_x in [-1,1]:piece(batches,gate.position+Vector3(1.19*sign_x,3,-.2),Vector3(.54,6.1,.55))
 if region in [1,2,3,4]:
  for j in 7:spikes.append(block(road,Vector3((2566+j*15)/64.,-2.97,.05),Vector3(.006,.66,.21),'a66b46',true))
 for k in batches:
  var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=BoxMesh.new();mm.instance_count=batches[k].size()
  for j in mm.instance_count:mm.set_instance_transform(j,batches[k][j])
  var group=MultiMeshInstance3D.new();group.multimesh=mm;group.material_override=mat(k);road.add_child(group)
 for j in 2:
  var light=OmniLight3D.new();road.add_child(light);light.omni_range=5.4;light.light_color=Color('ff802d');pools[j]=light
var pennants=[]
var pools=[null,null]
var gate
var spikes=[]
var lamps=[]
var foe_nodes=[]
func piece(b,pt,sz,angle=0.,key='rock'):
 if not b.has(key):b[key]=[]
 b[key].append(Transform3D(Basis(Vector3.BACK,angle)*Basis.from_scale(sz),pt))
func theatre(g,x,q):
 for w in wheels:
  if region==3:w.rotation.z=g.world_time*.16
 gate.visible=not g.unlocked
 for spike in spikes:spike.position.y=-3.3+(.66 if fmod(g.world_time,2.8)>1.54 else .125)
 for item in pennants:
  if absf(item[0].position.x-x)<14:item[0].position.z=-5.4+.024*item[1]*sin(g.world_time*2.2-item[1]*.67)
 var first=0
 while first+2<lamps.size() and x>(lamps[first].position.x+lamps[first+2].position.x)*.5:first+=1
 for j in 2:
  var lamp=lamps[first+j];var f=sin(g.world_time*11.+first+j);lamp.scale.y=1.+f*.21;pools[j].position=lamp.position+Vector3(0,0,.43);pools[j].visible=q>0 or j==0;pools[j].light_energy=5.5+f*.31
 for i in foe_nodes.size():foe_nodes[i].visible=false
 for i in g.enemies.size():
  var e=g.enemies[i]
  if i>=foe_nodes.size():
   var body=MeshInstance3D.new();road.add_child(body);foe_nodes.append(body)
  var n=foe_nodes[i];n.visible=(e.hp>0 or e.timer>0) and absf(e.x/64.-x)<13
  if not n.visible:continue
  if n.get_meta('kind',-1)!=e.k:
   n.set_meta('kind',e.k);n.mesh=load('res://ART/ENEMIES/guard%d.obj'%e.k);var skin=ShaderMaterial.new();skin.shader=preload('res://SCRIPTS/foe_motion.gdshader');skin.set_shader_parameter('skin',load('res://ART/ENEMIES/%d.png'%e.k));skin.set_shader_parameter('dye',[Color('d3c6ac'),Color('be9c75'),Color('a5c5d8'),Color('bec0d0'),Color('8cd5cd'),Color('e7ad73')][e.k]);n.material_override=skin;n.layers=3;n.set_meta('walk',0.);n.set_meta('phase',float(e.k));n.set_meta('lean',0.)
   var shade=contact_shadow.duplicate();n.add_child(shade);shade.position=Vector3(0,.008,0);shade.visible=true;shade.pixel_size=.008
  var h=[125,152,115,146,132,213][e.k]/64.;var dt=0. if g.page=='Pause' else minf(.067,get_process_delta_time());var blend=1.-exp(-18.*dt)
  var walking=lerpf(n.get_meta('walk'),1. if e.state in ['patrol','chase'] else 0.,blend);var ph=n.get_meta('phase')+dt*(6. if e.state=='patrol' else 12.)
  n.set_meta('walk',walking);n.set_meta('phase',ph)
  var wind=1.-smoothstep(0.,.63,e.timer) if e.state=='wind' else 0.
  var sweep=sin(PI*clampf(1.-e.timer/.16,0.,1.)) if e.state=='swing' else 0.
  var recoil=clampf(e.flash/.13,0.,1.);var fall=smoothstep(0.,.59,.64-e.timer) if e.hp<=0 else 0.
  var lean=lerpf(n.get_meta('lean'),.21*wind-.44*sweep+.16*recoil+1.54*fall+(.08 if e.state=='block' else 0.),blend);n.set_meta('lean',lean)
  n.position=Vector3(e.x/64.,(360.-e.y)/64.,-.025);n.rotation=Vector3(0,PI if e.face>0 else 0,-lean);n.scale=Vector3.ONE*h
  n.material_override.set_shader_parameter('motion',Vector4(ph,walking,wind,sweep));n.material_override.set_shader_parameter('reaction',Vector3(recoil,wind,recoil))
func sync(g):
 var field=g.page in ['Field','Pause'];var inspect=g.page in ['Profile','Inventory','Armory','Shop']
 visible=field or inspect or g.page=='Court'
 court.visible=visible and not field;road.visible=field;hero.visible=visible
 if not visible:return
 var q=g.p.quality
 edge_light.visible=q>0;env.ambient_light_color=Color('b4bfca') if field else Color('dfd9ca');env.ambient_light_energy=.56 if field else .48
 env.adjustment_enabled=true;env.adjustment_contrast=1.045;env.adjustment_saturation=.85 if field else .91;env.adjustment_brightness=1.03
 if last_quality!=q:
  last_quality=q;get_viewport().scaling_3d_scale=[.68,.86,1.][q];get_viewport().msaa_3d=Viewport.MSAA_2X if q==2 else Viewport.MSAA_DISABLED;sun.shadow_enabled=q>0
 if field:
  if active_land!=g.land:build(g)
  works.tick(g)
  side.current=true;var x=(g.cam+640.)/64.;side.position=Vector3(x,0,360./(64.*tan(deg_to_rad(16.))))
  far_art.position.x=x*.84+4.2;hero.position=Vector3(g.pos.x/64.,(360.-g.pos.y)/64.,0);yaw=lerp_angle(yaw,g.face*1.29,1.-exp(-get_process_delta_time()*float(61 if g.atk>=0 else 28)));hero.rotation.y=yaw;env.fog_density=.011 if region in [0,3,5] else .012;env.fog_light_color=Color('3e4653')
  if region==1:
   var wood=smoothstep(22.,33.,x);env.fog_light_color=Color('52493d').lerp(Color('405e4f'),wood);env.fog_density=.012+wood*.019
  if region==2:env.fog_light_color=Color('768ba8');env.fog_density=.026
  theatre(g,x,q)
  sun.light_energy=[.94,1.4,1.18,.91,1.33,1.12][g.idx];sun.light_color=[Color('bdcad8'),Color('ffe2b5'),Color('a8c9ee'),Color('91d8df'),Color('e8bf9c'),Color('ffdc9a')][g.idx]
 else:
  cam.current=true;env.fog_light_color=Color('bcc1ca');env.fog_density=.022;sun.light_energy=g.light_power if inspect else 1.12;sun.light_color=Color('ffe9d3')
  cam.position=Vector3(.06*sin(g.t*.32),1.11,5.32 if not inspect else 5.45/g.zoom_factor);cam.look_at(Vector3(0,.98,0));hero.rotation.y=g.angle if inspect else -.27
  hero.position=Vector3(0,0,0)
  if inspect:
   var target=Vector2(305 if g.page=='Profile' else 602,396);var at=cam.project_position(Vector2(target.x,target.y),cam.position.z);hero.position=Vector3(at.x,0,0)
  for f in flags:f[0].position.z=-6.+sin(g.t*2.7+f[1]*.55+f[2])*f[1]*.018
  for j in flames.size():flames[j].scale.y=1.+.37*sin(g.t*9+j*1.7)
 contact_shadow.visible=not field or g.grounded;contact_shadow.position=hero.position+Vector3(0,.014,0)
 hero.pose(g,field,g.try_move if inspect else 0.)
var wheels=[]
func wheel_at(pt,radius,steel):
 var pivot=Node3D.new();road.add_child(pivot);pivot.position=pt;wheels.append(pivot)
 var m=TorusMesh.new();m.inner_radius=radius-.17;m.outer_radius=radius+.12;m.rings=40;m.ring_segments=8
 var rim=MeshInstance3D.new();rim.mesh=m;rim.material_override=mat(steel);pivot.add_child(rim);rim.rotation.x=PI/2
 for i in 5:block(pivot,Vector3.ZERO,Vector3(radius*2,.12,.18),steel).rotation.z=i*PI/5
func landmarks(b):
 wheels.clear()
 for i in [[0,2,5],[0,1],[1,3,5],[0,2,4],[1,3,4],[0,2,4]][region]:
  var x=5.+i*12.15
  var foot=Vector3(x,-3.15,-5.2)
  match region:
   0:
    # Split obelisks, chains and sarcophagi
    for d in [-1,1]:
     var post=foot+Vector3(d*3.65,0,0)
     piece(b,post+Vector3.UP*3.55,Vector3(1.18,7.1,1.23),0.,'shale')
     for top in [.25,6.45,6.78]:piece(b,post+Vector3.UP*top,Vector3(1.55,.25,1.56))
     for link in 23:
      var u=link/22.;piece(b,post+Vector3(-d*(.68+u*2.1),5.54-3.1*sin(u*1.75),.79),Vector3(.19,.087 if link%2 else .14,.09),-d*atan(2.58*cos(u*1.75)),'987653')
    piece(b,foot+Vector3.UP*.59,Vector3(3.8,1.18,1.35),0.,'slate');piece(b,foot+Vector3(.34,1.42,0),Vector3(4.,.32,1.7),.12,'shale')
   1,4:
    # Dismantled market canvas and military waystations
    for d in [-1,1]:
     var high=3.05+.5*d;piece(b,foot+Vector3(d*2.55,high*.5,0),Vector3(.12,high+.43,.12),.03*d,'wood')
     for j in 8:piece(b,foot+Vector3(d*(j+.5)*.32,2.32+(j+.5)*(.092+.064*d),0),Vector3(.36,.06,2.2),d*(.28+.19*d),'6d3530' if region==4 else '998364')
    for j in 5:piece(b,foot+Vector3(2.8+j*.47,.53,-.5),Vector3(.33,1.14+sin(j)*.49,.51),-.24,'wood')
    if region==4:wheel_at(foot+Vector3(-2.,.94,1.),.91,'wood')
   2:
    for j in 14:
     var p0=foot+Vector3(j*.87-6.,0,1.)
     piece(b,p0+Vector3.UP*.63,Vector3(.08,1.31,.15),0.,'iron')
     piece(b,p0+Vector3(.43,.71,0),Vector3(.08,1.39,.15),.66,'iron')
    piece(b,foot+Vector3.UP*1.33,Vector3(12.2,.12,.18),0.,'iron')
    for d in [-1,1]:piece(b,foot+Vector3(3.21*d,4.8,1.),Vector3(.095,9,.13),-.61*d,'iron')
   3:
    if i%2==0:wheel_at(foot+Vector3(1.6,3.24,0),3.43,'987653')
    for j in 3:
     var pt=foot+Vector3(-3+j*3.1,5.7+sin(i+j),0)
     for d in [-1,1]:piece(b,pt+Vector3(0,d*.79,0),Vector3(1.4,.13,1.3),0.,'iron')
     for bar in 6:piece(b,pt+Vector3(-.64+.255*bar,0,.57),Vector3(.047,1.58,.08),0.,'iron')
     piece(b,pt+Vector3.UP*2.,Vector3(.068,2.48,.07),0.,'iron')
   5:
    # Empty council thrones and hammered brass cups
    for d in [-1,1]:
     var throne=foot+Vector3(d*3.32,0,0)
     piece(b,throne+Vector3.UP*1.4,Vector3(1.54,2.8,.51),0.,'wood');piece(b,throne+Vector3(0,.55,.4),Vector3(1.7,.87,1.34))
     for a in [-1,1]:piece(b,throne+Vector3(a*.76,1.53,.18),Vector3(.12,3.08,.38),0.,'987653')
    block(road,foot+Vector3.UP*1.24,Vector3(3.45,.24,3.45),'shale',true);block(road,foot+Vector3.UP*.59,Vector3(.85,1.18,1.58),'rock',true)
    for h in [[1.48,.18,.66,.16],[1.77,.15,.54,.16],[2.24,1.06,.62,.22]]:block(road,foot+Vector3.UP*h[0],Vector3(h[1],h[2],h[3]),'b49a69',true)
