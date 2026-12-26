extends 'res://SCRIPTS/menu.gd'
var pos=Vector2.ZERO
var vel=Vector2.ZERO
var face=1
var grounded=true
var jumps=0
var hp=100
var grace=0.
var inv=0.
var stun=0.
var slide=0.
var ledge=false
var pull=0.
var lip=Vector2.ZERO
var run_time=0.
var motion='idle'
var step_distance=0.
var tilt=0.
func body_height():return 66 if slide>0 else 121

var atk=-1
var elapsed=0.
var strike=0
var stage=0
var buffered=false
var chain=0.
var expiry=0.
var evasion=false
var recovery=0.
var drop_lock=0.
var analog=Vector2.ZERO
var pulse_pad={}
var length=0.
var contact=.5
var reach=0
var strength=0
var clip=0
var start_frame=0
var frames=1
var dead=0.
var enemies=[]
var impact=0.
var world_time=0.
var last_step=0.
func holding(k):return k in fingers.values()
func axis_x():
 var key=int(holding('right'))-int(holding('left'))
 return key if key else analog.x
func defending():return holding('guard') and grounded and not ledge and slide<=0 and dead<=0 and stun<=0 and atk<0
func buzz(ms):
 if p.controls.get('vibe',false) and OS.has_feature('mobile'):Input.vibrate_handheld(ms)
func cancel():
 pull=0.;atk=-1;chain=0.;stage=0;buffered=false;slide=0.;ledge=false;recovery=0.;drop_lock=0.
func can_cut():return atk>=0 and atk!=1 and strike>0 and elapsed>=length*.72
func jump():
 if dead>0 or stun>0 or (atk>=0 and not can_cut()) or slide>0:return
 if ledge or grounded or jumps<2:
  if ledge:
   ledge=false;pull=.32;vel=Vector2(0,-1);drop_lock=.42;motion='mantle';fx(4);return
  jumps=1 if ledge or grounded or grace>0 else 2;grounded=false;grace=0.;ledge=false;vel.y=-628;fx(4);chain=0;stage=0;atk=-1;buffered=false;pulse_pad.jump=t+.11
func attack(n,step=0):
 if dead>0 or stun>0 or atk>=0 or slide>0 or ledge:return
 if axis_x()!=0:face=sign(axis_x())
 atk=5 if not grounded else n;elapsed=0.;strike=0;chain=0.;buffered=false;stage=step if grounded else 0
 var w=p.blade;var j=maxi(0,stage-1)
 # Each phase owns exactly one contact and an independent recovery clock.
 var spec=[[0,0,16,.55,.46,139,24],[1,0,24,1.1,.61,156,52],[2,0,20,.8,.51,135,29],[3,0,24,.96,.46,163,34],[7,0,16,.48,.51,166,27],[5,0,24,.74,.36,146,35],[6,0,20,.53,.39,111,21],[7,0,16,.52,.48,166,26]][atk]
 if w==0 and stage==3:spec=[2,0,20,.69,.5,151,41]
 if w==1:
  spec=[[4,0,8,.32,.76,112,15],[4,8,5,.27,.59,116,17],[4,13,7,.37,.28,122,24]][j]
  if stage==0:spec=[6,0,20,.72,.43,121,38] if atk==1 else ([5,0,24,.65,.38,121,29] if atk==5 else ([3,0,24,.76,.48,142,27] if atk==3 else [6,0,20,.5,.38,115,22]))
 if w in [7,8]:
  var spear=w==7
  spec=[-1,0,1,[.48,.54,.69][j] if spear else [.69,.76,.91][j],.54,210 if spear else 152,[23,26,36][j] if spear else [34,36,47][j]]
  if atk==1:spec=[-1,0,1,.91 if spear else 1.24,.61,242 if spear else 174,49 if spear else 69]
  if atk==5:spec=[-1,0,1,.69,.34,180 if spear else 155,31 if spear else 46]
 clip=spec[0];start_frame=spec[1];frames=spec[2];length=spec[3];contact=spec[4];reach=mini(spec[5],{0:128,1:99,7:174,8:127}[w]+(10 if atk==1 else 0));strength=spec[6]
 expiry=world_time+length+.12;fx(2)
func press(k):
 if dead>0 or stun>0:return
 match k:
  'jump':jump();return
  'hit':
   if atk>=0:
    if stage in [1,2] and length-elapsed<=minf(p.controls.get('buffer',.3),length*.68):buffered=true;pulse_pad.hit=t+.1
    return
   if slide>0 or ledge:return
   var next=stage+1 if chain>0 and stage in [1,2] else 1
   attack(0 if next==1 else 4,next)
  'heavy','rise','spin':
   if atk>=0 or slide>0 or ledge or not grounded:return
   if k=='heavy' and defending():return
   attack({'heavy':1,'rise':2,'spin':3}[k])
  'slide','dodge':
   if not grounded or ledge or slide>0 or recovery>0 or (atk>=0 and not can_cut()):return
   if axis_x()!=0:face=sign(axis_x())
   cancel();evasion=k=='dodge';slide=.26 if evasion else .35;recovery=slide+.18
   if evasion:inv=maxf(inv,.135)
   fx(2)
  'tonic':
   if p.bag[3]>0 and hp<100:p.bag[3]-=1;hp=mini(100,hp+45);save()
  _:return
 pulse_pad[k]=t+.12
func release(_k):pass # finger ownership controls holds; releases never start attacks
func hurt(n,d):
 if inv>0 or dead>0:return
 var guard=defending() and face==-d and n<25
 hp=maxi(0,hp-(2 if guard else maxi(1,n-(5 if p.armor else 0))));cancel();inv=.76;stun=.1 if guard else .31;vel.x=d*(55 if guard else 245);fx(3 if guard else 5)
 if n>=22:buzz(28)
 if hp==0:dead=1.35;p.deaths+=1;fingers.clear();analog=Vector2.ZERO;save()
func spawn(x,y,k):
 var life=[48,95,55,110,88,340][k]
 enemies.append({'x':float(x),'y':float(y),'base':x,'k':k,'hp':life,'max':life,'state':'patrol','timer':0.,'face':-1,'seq':0,'flash':0.})
func alive():
 for e in enemies:
  if e.hp>0:return true
 return false
func deal():
 if not self.land.broken and absf(pos.y-384)<60 and (2865-pos.x)*face>0 and absf(2865-pos.x)<reach:self.land.broken=true;fx(6)
 fx(2)
 for e in enemies:
  var dx=(e.x-pos.x)*face;var dy=e.y-pos.y
  if e.hp<=0 or absf(dx)>(reach+(30 if e.k==5 else 0)) or (dx< -18 and atk!=3) or dy<(-206 if atk==2 else -106) or dy>(168 if atk==5 else 86):continue
  var tangent=maxf(0.,absf(dy)-64.)/180.
  if absf(dx)>reach*(1.-tangent*tangent)+(24 if e.k==5 else 0):continue
  var protected=e.state=='block' or (e.k in [1,3,5] and e.state not in ['recover','hit'])
  var power=strength+p.level*3
  if protected and atk!=1:power=maxi(3,int(power*.36))
  if e.k==3:power=int(power*.8)
  if atk==1:buzz(23)
  e.hp-=power;e.flash=.13;impact=.1;fx(3)
  if e.hp<=0:
   e.state='dead';e.timer=.64;p.kills+=1
   if p.daily!=date:p.daily=date;p.count=0
   p.count+=1;reward(5+e.k*2,10,1 if e.k>=3 else 0)
  elif not protected and e.k not in [3,5]:
   e.state='hit';e.timer=.26;e.x=clampf(e.x+face*16,e.base-205,e.base+205)
func fight(dt):
 if slide>0 and slide<=dt:vel.x=0. if evasion else face*minf(absf(axis_x())*352.,absf(vel.x))
 impact=maxf(0,impact-dt);inv-=dt;stun-=dt;slide-=dt;chain-=dt
 recovery-=dt;drop_lock-=dt
 if atk>=0:
  elapsed+=dt
  if strike==0 and elapsed>=length*contact:deal();strike=1
  if elapsed>=length or world_time>=expiry:
   atk=-1
   if stage in [1,2]:
    chain=.22
    if buffered:attack(4,stage+1)
   else:stage=0;buffered=false
 for e in enemies:
  e.timer-=dt;e.flash-=dt
  if e.hp<=0:continue
  var dx=pos.x-e.x;var d=absf(dx);var k=e.k;var high=k==5 and e.hp<175
  var reach=[94,126,91,112,111,146][k]+(25 if high and e.seq%2==1 else 0)
  if e.state=='wind':
   if e.timer<=0:
    e.state='swing';e.timer=.16
    if d<reach+20 and pos.y-body_height()<e.y-(76 if k in [2,3] else 38) and pos.y>e.y-(124 if k==5 else 83) and dx*e.face>=-15:hurt([12,25,10,22,19,28][k],e.face)
    fx(2)
   continue
  if e.timer>0:continue
  if e.state=='swing':e.state='recover';e.timer=.83 if high else .92;continue
  if e.state=='recover' and k in [0,1,3] and e.seq%2==1:e.state='block';e.timer=.61;continue
  if e.state=='recover' and k==2:e.x=clampf(e.x-e.face*48,e.base-205,e.base+205);e.state='dodge';e.timer=.21;continue
  if d>430 or absf(pos.y-e.y)>149:
   e.state='patrol';e.x=move_toward(e.x,e.base+sin(world_time+e.base)*48,dt*42);continue
  e.face=1 if dx>0 else -1
  if d<reach:
   e.seq+=1;e.state='wind';e.timer=.59 if high else [.54,.95,.34,.75,.55,.98][k]
  else:
   e.state='chase';e.x=clampf(e.x+e.face*dt*[104,61,198,79,135,91][k],e.base-205,e.base+205)
func actor(v):
 shadow(v,51)
 if p.aura:draw_arc(v-Vector2(0,99),40,0,TAU,32,gold,2)
 var tint=Color('ffddbb') if p.armor else Color.WHITE
 if inv>0 and int(inv*13)%2==0:tint=Color(1,.6,.5,.7)
 if dead>0:sprite(0,0,v,123,face,tint,-face*minf(1.48,(1.35-dead)*3))
 elif p.blade in [7,8]:pole(v,124,p.blade,face,elapsed/length if atk>=0 else -1.,atk,stage,slide>0,defending())
 elif atk>=0:
  var frame=start_frame+mini(frames-1,int(elapsed/length*frames))
  sprite(clip,frame,v,124,face,tint)
  if p.blade==0 and atk in [3,5]:
   var a=elapsed/length*TAU-PI;var hand=v+Vector2(22*face,-66)
   draw_line(hand,hand+Vector2(cos(a)*face,sin(a))*77,ivory,4)
 elif slide>0:sprite(5,18,v,84,face,tint,face*.32)
 elif not grounded:sprite(5,4 if vel.y<0 else 15,v,121,face,tint)
 elif defending():sprite(6 if p.blade else 1,11 if p.blade else 3,v,124,face,tint)
 else:
  var moving=absf(vel.x)>25
  var bob=absf(sin(t*14))*6 if moving else sin(t*2)*1.2
  if moving and stun<=0:
   var image=sheets[4 if p.blade else 0]
   draw_set_transform(v,0,Vector2(face,1))
   draw_texture_rect_region(image,Rect2(-128,-143-bob,256,107),Rect2(0,0,256,107),tint)
   for leg in 2:
    var phase=t*14+PI*leg
    for j in 10:
     var f=j/9.
     var lift=maxf(0,sin(phase))*10
     var dx=f*(cos(phase)*19+(1 if leg==0 else -1)*17)
     var rise=lerpf(bob,lift,f)
     draw_texture_rect_region(image,Rect2(-128+128*leg+dx,-39+4*j-rise,128,5.4),Rect2(128*leg,104+4*j,128,4),tint)
   draw_set_transform(Vector2.ZERO)
  else:sprite(4 if p.blade else 0,0,v-Vector2(0,bob),124,face,tint,face*(-.21 if stun>0 else 0.))
func enemy(e,cam):
 if e.hp<=0 and e.timer<=0:return
 var v=Vector2(e.x-cam,e.y);var h=[125,152,115,146,132,213][e.k];var w=h*1.03
 if e.x-cam< -160 or e.x-cam>1440:return
 if e.state=='wind':draw_arc(v-Vector2(0,h+14),14,-PI*.88,-PI*.12,18,Color('ffc482'),3)
 if e.hp>0 and e.hp<e.max:bar(v.x-35,v.y-h-14,70,float(e.hp)/e.max,Color('cb6342'))
 if e.flash>0:
  var origin=v+Vector2(e.face*h*.16,-h*.55)
  for j in 4:
   var d=Vector2.from_angle(j*.84-1.2);draw_line(origin+d*6,origin+d*(10+j*3),Color('ffda91'),2)
