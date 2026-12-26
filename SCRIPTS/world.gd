extends 'res://SCRIPTS/combat.gd'
var floors=[]
var cam=0.
var code=''
var unlocked=false
var wave=0
var pulse=0.
var read=false
var rest=false
var hint=''
var here=''
const groups=[[0],[0,2],[1,3],[4,2,4],[3,2,1],[5]]
const keys={KEY_A:'left',KEY_D:'right',KEY_SPACE:'jump',KEY_SHIFT:'slide',KEY_F:'guard',KEY_J:'hit',KEY_K:'rise',KEY_L:'spin',KEY_E:'use',KEY_Q:'tonic'}
func begin(n,resume=false):
 idx=n;code='';unlocked=false;read=false;wave=0;pulse=0.;world_time=0.;rest=resume and p.checkpoint==idx
 var y=[528,457,516,418,481,517][idx]
 floors=[[0,550,1050],[1190,y,850],[2200,550,1100],[3480,550,992],[720,398,290],[1020,282,310],[1420,212,460],[1860,319,312],[2810,384,355]]
 if idx>=2:floors.append([3250,320,408])
 match idx:
  1:floors.append_array([[401,426,171],[1762,366,349]])
  2:floors.append_array([[465,334,176],[2530,433,235]])
  3:floors.append_array([[2090,455,108],[402,433,196],[2520,395,169],[3760,245,241]])
  4:floors.append_array([[278,391,210],[1152,403,183],[2342,348,292]])
  5:floors.append_array([[368,412,224],[1852,420,242],[3761,445,160]])
 enemies.clear()
 if idx==5:spawn(2880,550,5)
 else:
  if not rest:spawn(691,550,groups[idx][0])
  if groups[idx].size()>1 and not rest:spawn(1650,y,groups[idx][1])
  if groups[idx].size()>2:spawn(2880,550,groups[idx][2])
 reset_actor();prompt();go('Field');toast(opening[idx]);until=t+5;tracks[1].pitch_scale=.73+idx*.085
func reset_actor():
 cancel();dead=0.;hp=100;stun=0.;inv=1.;vel=Vector2.ZERO;pos=Vector2(2290 if rest else 152,550);grounded=true;face=1;jumps=0;cam=maxf(0,pos.x-430)
func prompt():
 here='';hint=goals[idx]
 if idx==0 and pos.x>=410 and pos.x<925:hint='Cut: tap twice for combo, hold for heavy'
 if idx==0 and pos.x<410:hint='Move right   •   Jump twice to reach the ledge'
 if absf(pos.x-470)<95 and idx==0 and not p.bag[1]:here='daggers';hint='Abandoned blades'
 if absf(pos.x-1635)<156 and pos.y<248 and idx not in p.secret:here='hidden';hint='Lost record'
 if absf(pos.x-2460)<94 and grounded and pos.y>500 and not read:here='record';hint='Read inscription'
 if absf(pos.x-3030)<94 and idx==2 and not p.bag[5] and pos.y<425:here='key';hint='Take archive key'
 if pos.x>3670 and not unlocked:
  if alive():hint='Defeat the remaining guards'
  elif not read:hint='Read the stone at the checkpoint'
  elif idx==2 and not p.bag[5]:hint='Find the key above the barracks'
  else:here='lock';hint='Turn the seals'
 if pos.x>4090 and unlocked:here='exit';hint='Enter the passage'
func use():
 match here:
  'daggers':p.bag[1]=1;save();toast('Twin daggers   /   Equip in Armory')
  'hidden':
   if idx not in p.secret:p.secret.append(idx);reward(15,20,2);toast(whispers[idx]);until=t+5
  'key':p.bag[5]=1;save();toast('Archive key recovered')
  'record':
   read=true
   if idx!=5 and idx not in p.pages:p.pages.append(idx);reward(8,12,1)
   if idx==3:pulse=2.;fx(7)
   go('Inscription')
  'lock':code='';go('Mechanism')
  'exit':finish()
 prompt()
func finish():
 if idx==4 and p.choice=='':go('The order');return
 if idx==5 and idx not in p.pages:p.pages.append(idx)
 if idx==p.done:p.done+=1;p.gems+=1;reward(30,80,2)
 if p.checkpoint==idx:p.checkpoint=-1
 save();fx(7);go('Chapter complete')
func traverse(dt):
 world_time+=dt;pulse-=dt
 if dead>0:
  dead-=dt
  if dead<=0:reset_actor();prompt()
  return
 fight(dt)
 if dead>0:return
 var axis=int(holding('right'))-int(holding('left'))
 if ledge:
  if axis==-face:ledge=false;vel.y=90
  else:return
 if axis and atk<0 and stun<=0 and slide<=0:face=axis
 if stun<=0:vel.x=move_toward(vel.x,axis*(90 if holding('guard') or (atk>=0 and grounded) else 344),2600*dt)
 if slide>0:vel.x=face*562
 grace-=dt;var old=pos;vel.y=minf(1080,vel.y+1580*dt);pos+=vel*dt;pos.x=clampf(pos.x,44,4370 if unlocked else 3970);grounded=false
 for f in floors:
  if pos.x>=f[0]-9 and pos.x<=f[0]+f[2]+9 and vel.y>=0 and old.y<=f[1]+.1 and pos.y>=f[1]:
   grounded=true;grace=.11;jumps=0;pos.y=f[1];vel.y=0
   if atk==5:atk=-1
   if absf(vel.x)>86 and t-last_step>.31:last_step=t;fx(4)
   break
  if vel.y>0 and axis and atk<0 and absf(pos.x-(f[0] if axis>0 else f[0]+f[2]))<6 and pos.y>f[1]+18 and pos.y<f[1]+78:
   ledge=true;vel=Vector2.ZERO;pos.y=f[1]+56;toast('Jump to climb');break
 if not grounded and grace<=0 and jumps==0:jumps=1
 if pos.y>728:inv=0.;hp=1;hurt(250,1);return
 if idx in [1,2,3,4] and absf(pos.x-2610)<48 and pos.y>514 and fmod(world_time,2.8)>1.54:hurt(18,-1)
 if idx==4 and not alive() and wave<2:spawn(3000,550,[3,4][wave]);wave+=1;toast('Reinforcements   /   '+str(wave+1))
 if not rest and pos.x>=2220 and grounded and pos.y>=540:
  var clear=true
  for e in enemies:
   if e.base<2200 and e.hp>0:clear=false
  if clear:
   rest=true;hp=100;toast('Checkpoint • Health restored')
   if idx==current():p.checkpoint=idx;save()
 cam=lerpf(cam,clampf(pos.x-466,0,3192),1-exp(-dt*8));prompt()
func pad(s,k,x,y,r):
 if p.swap:x=1280-x
 if p.large:r+=6
 var v=Vector2(x,y);draw_circle(v,r,Color('885326eb') if holding(k) else Color('131412c9'));draw_arc(v,r,0,TAU,40,gold,2);text(s,x-r+4,y+6,r*2-8,19);buttons.append([Rect2(x-r,y-r,2*r,2*r),k])
func field():
 pic(bg(idx),Rect2(-cam*.125,-40,1696,796),Color(.87,.85,.83));motes()
 for f in floors:
  var x=f[0]-cam;var y=f[1]
  if x>1280 or x+f[2]<0:continue
  for j in range(0,f[2],512):
   var w=mini(512,f[2]-j);var h=192 if f[2]>=800 else 57
   draw_texture_rect_region(tex('WORLD/masonry'),Rect2(x+j,y,w,h),Rect2(0,0,w,h),Color('b7ada1') if idx!=3 else Color('799692'))
   if h==192:box(Rect2(x+j,y+h,w,150),Color('1e1b19'))
 for a in [[470,550,'Twin blades',idx==0 and not p.bag[1]],[1635,212,'Record',idx not in p.secret],[2460,550,'Seal  '+codes[idx],true],[3030,384,'Key',idx==2 and not p.bag[5]],[3995,550,'Open' if unlocked else 'Gate',true]]:
  if a[3]:
   var x=a[0]-cam;var y=a[1];panel(Rect2(x-24,y-83,48,83));text('◆',x-26,y-31,52,22,teal);text(a[2],x-88,y-100,176,18)
 if not unlocked:
  for j in 7:box(Rect2(3970-cam+j*13,100,8,450),Color('362c22'))
 if idx in [1,2,3,4]:
  var h=42 if fmod(world_time,2.8)>1.54 else 8
  for i in 7:
   var pt=Vector2(2558+i*15-cam,550);draw_colored_polygon(PackedVector2Array([pt,pt+Vector2(8,-h),pt+Vector2(15,0)]),Color('f6905e'))
 for e in enemies:enemy(e,cam)
 actor(pos-Vector2(cam,0))
 if pulse>0:draw_circle(pos-Vector2(cam,64),absf(2-pulse)*395,Color(.1,.92,1,pulse*.23))
 if impact>0:box(Rect2(0,0,1280,720),Color(1,.8,.4,impact))
 panel(Rect2(18,16,342,78));text(goods[p.blade]+'   /   '+str(hp)+' HP',24,50,327,19);bar(39,67,296,hp*.01,Color('c34531'))
 panel(Rect2(381,16,705,62));text('%02d   /   '%[idx+1]+hint,395,55,676,21);btn('II','pause',1162,15,93,67)
 pad('‹','left',94,620,58);pad('›','right',236,620,58);pad('Slide','slide',153,487,43);pad('Guard','guard',894,630,44);pad('Cut','hit',1167,602,69);pad('Jump','jump',1028,620,54);pad('Rise','rise',1060,476,43);pad('Spin','spin',1191,447,43)
 if p.bag[3]>0:pad('Heal','tonic',78,348,39)
 if here!='':pad('Use','use',935,481,52)
func overlay():
 pic(bg(idx),Rect2(0,0,1280,720),Color(.46,.43,.4));panel(Rect2(129,103,1022,509));text(chapters[idx],185,166,910,32,gold)
 match page:
  'Pause':
   text('Tap Cut again for combo. Hold for heavy. Use at glowing stones.',160,248,960,21);btn('Resume','resume',420,302,440,71,true);btn('Return to courtyard','home',420,418,440)
  'Inscription':
   prose(records[idx] if idx!=5 else 'The Guardian carries the last dispatch. Defeat it to break the seal.',199,255,882,26);text('Order of the seals   /   '+codes[idx],160,414,960,26,teal);btn('Return','resume',449,493,382)
  'Mechanism':
   text('Restore the sequence   /   '+code,180,277,920,29)
   for i in 3:btn(str(i+1),'seal'+str(i+1),348+i*202,338,177,84,true,31)
   btn('Leave','resume',448,507,384)
  'The order':
   prose('Orders from my own hand. If they find these names, no witness is safe.',220,285,840,26);btn('Hide the names','hide',229,426,391);btn('Keep the evidence','keep',658,426,391)
  'Chapter complete':
   if idx in [2,5]:
    pic('UI/master',Rect2(158,196,174,209));prose('The masked warrior: “Still leading with your left. I trained you better. Leave before they hear your blood.”' if idx==2 else records[5]+'  “That power is not yours, brother. Use it carelessly and it will destroy you.”',354,227,739,21)
   else:prose(opening[idx+1],205,263,870,26)
   text('THE TRUTH WAS BURIED. THE WAR WAS NEVER OVER.' if idx==5 else 'CHAPTER COMPLETE',190,415,900,25,gold)
   text('%d/6 chapters    •    %d fragments    •    First clear: 30 gold, 2 iron, 1 gem'%[p.done,p.pages.size()+p.secret.size()],170,469,940,18)
   btn('Next chapter' if idx<5 else 'Return to court','next',449,505,382,67,true)
func action(k):
 match k:
  'continue':begin(current(),true)
  'home':go('Court');tracks[1].pitch_scale=1.
  'resume':go('Field')
  'pause':cancel();go('Pause')
  'use':
   if hp>0:use()
  'hide','keep':p.choice=k;finish()
  'next':
   if idx<5:begin(idx+1)
   else:go('Court')
  _:
   if k.begins_with('map'):
    var n=int(k.substr(3))
    if n<=p.done:begin(n)
    else:toast('Finish the previous chapter')
   elif k.begins_with('seal'):
    code+=k.substr(4);fx(3)
    if code==codes[idx]:unlocked=true;fx(6);go('Field');prompt()
    elif not codes[idx].begins_with(code):code='';toast('Wrong order. Check the inscription.')
   elif page=='Field':press(k)
   else:menu_action(k)
func _input(e):
 var id=-1;var k='';var down=false
 if e is InputEventKey:
  if e.echo:return
  if e.keycode==KEY_ESCAPE and e.pressed:
   if page=='Field':action('pause')
   elif page in ['Pause','Mechanism','Inscription']:go('Field')
   elif page not in ['Chapter complete','The order']:menu_action('back')
   return
  if page!='Field' or not keys.has(e.keycode):return
  k=keys[e.keycode];id=-int(e.keycode)-10;down=e.pressed
 elif e is InputEventScreenTouch or e is InputEventMouseButton:
  if e is InputEventScreenTouch:id=e.index
  down=e.pressed
  if down:
   for a in buttons:
    if a[0].has_point(e.position):k=a[1];break
 elif e is InputEventScreenDrag:
  if fingers.get(e.index,'') in ['left','right','neutral']:
   fingers[e.index]='neutral'
   for a in buttons:
    if a[1] in ['left','right'] and a[0].has_point(e.position):fingers[e.index]=a[1]
  return
 else:return
 if down and k!='':fingers[id]=k;action(k)
 elif not down:
  if page=='Field':release(fingers.get(id,''))
  fingers.erase(id)
func _notification(what):
 if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_GO_BACK_REQUEST]:
  fingers.clear()
  if page=='Field':action('pause')
func _physics_process(dt):
 if page=='Field':traverse(dt)
func _process(dt):t+=dt;queue_redraw()
func _draw():
 buttons.clear()
 if page=='Field':field()
 elif page in ['Pause','Inscription','Mechanism','Chapter complete','The order']:overlay()
 else:menus()
 if t<until:panel(Rect2(171,105,938,57));text(notice,186,141,908,20)
