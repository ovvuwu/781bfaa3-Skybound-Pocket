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
func mat(k):
 if cache.has(k):return cache[k]
 var m=StandardMaterial3D.new()
 if k in ['rock','wood','iron']:
  m.albedo_texture=load('res://ART/IMPERIAL/'+k+'.png');m.uv1_triplanar=true;m.uv1_world_triplanar=true;m.uv1_scale=Vector3.ONE*.36
  if k=='rock':m.normal_enabled=true;m.normal_texture=preload('res://ART/IMPERIAL/normal.png');m.normal_scale=.65;m.albedo_color=Color(.65,.63,.61)
 else:m.albedo_color=Color(k)
 m.roughness=.84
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
 hero=model.instantiate();add_child(hero);court=Node3D.new();road=Node3D.new();add_child(court);add_child(road)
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
func build(g):
 for n in road.get_children():n.queue_free()
 region=g.idx;far_art=backdrop(road,g.idx,Vector3(0,0,-40),Vector2(78,36))
 for f in g.floors:
  var h=6. if f[2]>=800 else .82
  var pt=Vector3((f[0]+f[2]*.5)/64.,(360.-f[1])/64.,0)
  block(road,pt+Vector3(0,-h/2,-1.05),Vector3(f[2]/64.,h,2.38))
  block(road,pt+Vector3(0,-.067,-1.),Vector3(f[2]/64.,.134,2.34),'99876a')
 for j in 15:
  var x=j*5.7;var z=-6.-j%3*3;var h=5.+(j*7+region)%6
  block(road,Vector3(x,-5+h/2,z),Vector3(1.15,h,1.45),'rock',region%2==0);block(road,Vector3(x,h-5,z),Vector3(1.83,.43,1.8))
  if j%3==0:block(road,Vector3(x+1.75,-2.9,-3.2),Vector3(1.6,1.8,1.6),'wood').rotation.y=.3
func sync(g):
 var field=g.page=='Field';var inspect=g.page in ['Profile','Inventory','Armory','Shop']
 visible=field or inspect or g.page=='Court'
 court.visible=visible and not field;road.visible=field;hero.visible=visible
 if not visible:return
 var q=g.p.quality
 if last_quality!=q:
  last_quality=q;get_viewport().scaling_3d_scale=[.68,.86,1.][q];get_viewport().msaa_3d=Viewport.MSAA_2X if q==2 else Viewport.MSAA_DISABLED;sun.shadow_enabled=q>0
 if field:
  if region!=g.idx:build(g)
  side.current=true;var x=(g.cam+640.)/64.;side.position=Vector3(x,0,360./(64.*tan(deg_to_rad(16.))))
  far_art.position.x=x*.8;hero.position=Vector3(g.pos.x/64.,(360.-g.pos.y)/64.,0);hero.rotation.y=g.face*1.29;env.fog_density=.008
  sun.light_energy=[.94,1.4,1.18,.91,1.33,1.12][g.idx];sun.light_color=[Color('b6d6fa'),Color('ffe2b5'),Color('ffdcc7'),Color('91d8df'),Color('ffb382'),Color('ffdc9a')][g.idx]
 else:
  cam.current=true;env.fog_density=.022;sun.light_energy=g.light_power if inspect else 1.12;sun.light_color=Color('ffe7c9')
  cam.position=Vector3(.06*sin(g.t*.32),1.11,5.32 if not inspect else 5.45/g.zoom_factor);cam.look_at(Vector3(0,.98,0));hero.rotation.y=g.angle if inspect else -.27
  hero.position=Vector3(0,0,0)
  if inspect:
   var target=Vector2(305 if g.page=='Profile' else 602,396);var at=cam.project_position(Vector2(target.x,target.y),cam.position.z);hero.position=Vector3(at.x,0,0)
  for f in flags:f[0].position.z=-6.+sin(g.t*2.7+f[1]*.55+f[2])*f[1]*.018
  for j in flames.size():flames[j].scale.y=1.+.37*sin(g.t*9+j*1.7)
 contact_shadow.visible=not field or g.grounded;contact_shadow.position=hero.position+Vector3(0,.014,0)
 hero.pose(g,field,g.try_move if inspect else 0.)
