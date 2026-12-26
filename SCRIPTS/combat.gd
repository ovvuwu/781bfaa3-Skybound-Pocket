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
var atk=-1
var elapsed=0.
var strike=0
var charge=-1.
var chain=0.
var dead=0.
var enemies=[]
var impact=0.
var world_time=0.
var last_step=0.
const duration=[.55,1.1,.8,.96,.95,.8,.68,.62]
const windows=[[.46],[.61],[.51],[.46],[.28,.51,.72],[.45],[.34,.61],[.48]]
const damage=[24,52,29,34,16,35,15,26]
func holding(k):return k in fingers.values()
func cancel():
 atk=-1;charge=-1.;chain=0.;slide=0.;ledge=false
func jump():
 if dead>0 or stun>0 or atk>=0 or slide>0:return
 if ledge or grounded or jumps<2:
  jumps=1 if ledge or grounded or grace>0 else 2;grounded=false;grace=0.;ledge=false;vel.y=-628;fx(4)
func attack(n):
 if dead>0 or stun>0 or atk>=0 or slide>0 or ledge:return
 atk=5 if not grounded else n;elapsed=0.;strike=0;chain=0.;charge=-1.
func press(k):
 if dead>0 or stun>0:return
 match k:
  'jump':jump()
  'hit':
   if atk<0 and slide<=0 and not ledge:charge=0.
   elif atk in [0,6] and elapsed/duration[atk]>.44:chain=.53
  'rise':attack(2)
  'spin':attack(3)
  'slide':
   if grounded and atk<0 and slide<=0 and inv<=0:slide=.34;inv=.46;charge=-1.
  'tonic':
   if p.bag[3]>0 and hp<100:p.bag[3]-=1;hp=mini(100,hp+45);save()
func release(k):
 if k=='hit' and charge>=0:
  charge=-1.;attack(4 if chain>0 else (6 if p.blade else 0))
func hurt(n,d):
 if inv>0 or dead>0:return
 var guard=holding('guard') and grounded and atk<0 and face==-d
 hp=maxi(0,hp-(2 if guard else maxi(1,n-(5 if p.armor else 0))));cancel();inv=.76;stun=.1 if guard else .31;vel.x=d*(55 if guard else 245);fx(3 if guard else 5)
 if hp==0:dead=1.35;p.deaths+=1;save()
func spawn(x,y,k):
 var life=[48,95,55,110,88,340][k]
 enemies.append({'x':float(x),'y':float(y),'base':x,'k':k,'hp':life,'max':life,'state':'patrol','timer':0.,'face':-1,'seq':0,'flash':0.})
func alive():
 for e in enemies:
  if e.hp>0:return true
 return false
func deal():
 fx(2)
 for e in enemies:
  var dx=(e.x-pos.x)*face;var dy=e.y-pos.y
  if e.hp<=0 or absf(dx)>([139,156,135,163,118,146,111,166][atk]+(30 if e.k==5 else 0)) or (dx< -34 and atk!=3) or dy<(-206 if atk==2 else -106) or dy>(168 if atk==5 else 86):continue
  var protected=e.state=='block' or (e.k in [1,3,5] and e.state not in ['recover','hit'])
  var power=damage[atk]+p.level*3
  if protected and atk!=1:power=maxi(3,int(power*.36))
  if e.k==3:power=int(power*.8)
  e.hp-=power;e.flash=.13;impact=.1;fx(3)
  if e.hp<=0:
   e.state='dead';e.timer=.64;p.kills+=1
   if p.daily!=date:p.daily=date;p.count=0
   p.count+=1;reward(5+e.k*2,10,1 if e.k>=3 else 0)
  elif not protected and e.k not in [3,5]:
   e.state='hit';e.timer=.26;e.x=clampf(e.x+face*16,e.base-205,e.base+205)
func fight(dt):
 impact=maxf(0,impact-dt);inv-=dt;stun-=dt;slide-=dt;chain-=dt
 if charge>=0:
  charge+=dt
  if charge>.36:attack(1)
 if atk>=0:
  elapsed+=dt
  if strike<windows[atk].size() and elapsed>=duration[atk]*windows[atk][strike]:deal();strike+=1
  if elapsed>=duration[atk]:
   if atk in [0,6]:
    atk=-1
    if chain>0:attack(4)
    else:chain=.21
   else:atk=-1
 for e in enemies:
  e.timer-=dt;e.flash-=dt
  if e.hp<=0:continue
  var dx=pos.x-e.x;var d=absf(dx);var k=e.k;var high=k==5 and e.hp<175
  var reach=[94,126,91,112,111,146][k]+(25 if high and e.seq%2==1 else 0)
  if e.state=='wind':
   if e.timer<=0:
    e.state='swing';e.timer=.16
    if d<reach+20 and absf(pos.y-e.y)<(124 if k==5 else 83) and dx*e.face>=-15:hurt([12,25,10,22,19,28][k],e.face)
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
 elif atk>=0:sprite(atk,int(elapsed/duration[atk]*4*(sheets[atk].get_width()/256)),v,124,face,tint)
 elif slide>0:sprite(5,18,v,84,face,tint,face*.32)
 elif not grounded:sprite(5,4 if vel.y<0 else 15,v,121,face,tint)
 elif holding('guard'):sprite(6,11,v,124,face,tint)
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
 var angle=0.;var c=Color.WHITE
 if e.state=='wind':angle=-e.face*.18;c=Color(1,.59,.4);text('!',v.x-30,v.y-h-25,60,31,gold)
 if e.state=='block':c=teal
 if e.flash>0:c=Color(2,1.4,1.2)
 if e.state=='swing':angle=e.face*.52;draw_arc(v-Vector2(0,60),h*.77,-1.3 if e.face>0 else 1.84,1.3 if e.face>0 else 4.44,20,gold,4)
 if e.hp<=0:angle=e.face*(.64-e.timer)*2.4;c.a=maxf(0,e.timer/.64)
 shadow(v,w*.36);draw_set_transform(v,angle,Vector2(-e.face,1));pic('ENEMIES/'+str(e.k),Rect2(-w/2,-h,w,h+sin(t*4+e.base)*2),c);draw_set_transform(Vector2.ZERO)
 if e.hp>0:bar(v.x-54,v.y-h-17,108,float(e.hp)/e.max,Color('cb6342'))
