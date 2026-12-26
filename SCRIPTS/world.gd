extends 'res://SCRIPTS/player_input_manager.gd'
var land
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
const keys={KEY_A:'left',KEY_D:'right',KEY_SPACE:'jump',KEY_X:'dodge',KEY_S:'down',KEY_H:'heavy',KEY_SHIFT:'slide',KEY_F:'guard',KEY_J:'hit',KEY_K:'rise',KEY_L:'spin',KEY_E:'use',KEY_Q:'tonic'}
func begin(n,resume=false):
 sector=-1;idx=n;code='';unlocked=false;read=false;wave=0;pulse=0.;world_time=0.;rest=resume and p.checkpoint==idx
 var y=[528,457,516,418,481,517][idx]
 floors=[[-330,333,328],[0,550,1050],[1190,y,850],[2200,550,1100],[3408,550,1064],[784,430,266],[1020,282,310],[1420,212,460],[1860,319,312],[2810,384,355]]
 if idx>=2:floors.append([3250,320,408])
 match idx:
  1:floors.append_array([[401,426,171],[1762,366,349]])
  2:floors.append_array([[465,334,176],[186,404,148]])
  3:floors.append_array([[2090,455,108],[402,433,196],[1235,326,159],[3760,245,241]])
  4:floors.append_array([[278,391,210],[1152,403,183],[1845,446,151]])
  5:floors.append_array([[368,412,224],[1852,420,242],[3761,445,160]])
 # Alternate, optional approaches above the main causeway.
 var bypass=[[[553,328,173],[1320,366,175]],[[643,311,199],[2085,250,135]],[[692,236,190],[1858,174,198]],[[684,296,184],[1910,203,185]],[[510,277,199],[1848,194,205]],[[607,297,217],[1970,202,254]]]
 floors.append_array(bypass[idx])
 floors.append([2228,347,196]);land=preload('res://SCRIPTS/terrain.gd').new();land.bake(floors,[0,1,4,5,3,5][idx])
 enemies.clear()
 if idx==5:spawn(2880,550,5)
 else:
  if not rest:spawn(691,550,groups[idx][0])
  if groups[idx].size()>1 and not rest:spawn(1650,y,groups[idx][1])
  if groups[idx].size()>2:spawn(2880,550,groups[idx][2])
 reset_actor();prompt();go('Field');toast(opening[idx]);until=t+5;tracks[1].pitch_scale=.73+idx*.085
func reset_actor():
 motion='idle';run_time=0.;tilt=0.;step_distance=0.;land.climbing=0.;clear_input();cancel();dead=0.;hp=100;stun=0.;inv=1.;vel=Vector2.ZERO;pos=Vector2(2290 if rest else 152,550);grounded=true;face=1;jumps=0;cam=maxf(-285,pos.x-466)
func prompt():
 here='';hint=goals[idx]
 if idx==0 and pos.x>=410 and pos.x<925:hint='Tap for combo   /   Hold for heavy'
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
 if grounded:
  if absf(pos.x-2370)<72 and absf(pos.y-347)<4 and not land.pressed:here='release';hint='Release the hatch and descend'
  if absf(pos.x-2290)<44 and absf(pos.y-550)<6 and land.pressed:here='ladder';hint='Climb to the winch'
  if absf(pos.x-2362)<65 and absf(pos.y-347)<4 and land.pressed and not land.lift_on:here='lever';hint='Release the counterweight'
  if absf(pos.x-3120)<62 and absf(pos.y-384)<3 and idx not in p.caches:here='cache';hint='Recover the garrison cache'
 context_label={'release':'Drop','ladder':'Climb','lever':'Pull','cache':'Open','exit':'Enter','record':'Read','key':'Take','daggers':'Take','lock':'Open','hidden':'Read'}.get(here,'')
func use():
 match here:
  'release':land.pressed=true;pos=Vector2(2350,355);grounded=false;vel=Vector2.ZERO;fx(7)
  'ladder':land.climbing=.69;pos.x=2290;vel=Vector2.ZERO;grounded=false;here='';context_label='';return
  'lever':land.lift_on=true;fx(7)
  'cache':p.caches.append(idx);reward(19,22,3);toast('Supply cache    +19 gold    +3 iron')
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
 var prev_plate=land.pressed
 land.carry(self,dt)
 if not prev_plate and land.pressed:toast('Service hatch open   /   Ladder to the left');fx(7)
 if pull>0:
  pull=maxf(0.,pull-dt);var u=1.-pull/.32
  pos=lip+Vector2(face*lerpf(-16.,24.,smoothstep(.32,.95,u)),132.*(1.-smoothstep(0.,.87,u)))
  if pull<=0:grounded=true;jumps=0;vel=Vector2.ZERO;prompt()
  return
 if land.climbing>0:
  motion="ladder"
  if stun>0:land.climbing=0.
  else:
   land.climbing=maxf(0.,land.climbing-dt);pos.y=347.+203.*land.climbing/.69;grounded=land.climbing==0.;prompt();return
 var axis=axis_x()
 if ledge:
  if axis*face<-.4:ledge=false;vel.y=90;drop_lock=.3
  else:return
 if axis and atk<0 and stun<=0 and slide<=0 and not defending():face=sign(axis)
 if grounded and absf(axis)>.955 and vel.x*axis>310 and not defending() and atk<0 and slide<=0:run_time+=dt
 elif grounded or axis*vel.x<0:run_time=0.
 var sprint=run_time>.42 and absf(axis)>.955
 var speed=(448. if sprint else 352.) if absf(axis)>=p.controls.run else 192.*absf(axis)/p.controls.run
 motion='idle'
 if absf(vel.x)>10 or axis:
  motion='turn' if vel.x*axis<0 else ('stop' if not axis else ('start' if absf(vel.x)<64 else ('sprint' if sprint else ('run' if speed>=352 else 'walk'))))
 if defending():motion='guard'
 elif slide>0:motion='slide'
 elif atk>=0:motion='strike'
 elif not grounded:motion='rise' if vel.y<0 else 'fall'
 if defending():speed=91.*absf(axis)
 elif grounded and atk>=0:speed=minf(speed,87. if atk==1 else 292.)
 if stun<=0:vel.x=move_toward(vel.x,sign(axis)*speed,(4110 if axis*vel.x<0 else (2820 if grounded else 2110))*dt)
 if slide>0:vel.x=face*(621 if evasion else 490)
 grace-=dt;var old=pos;vel.y=minf(1080,vel.y+1580*dt);pos+=vel*dt;pos.x=clampf(pos.x,(-156 if pos.y<=343 else 22),4370 if unlocked else 3970);grounded=false
 if not land.pressed and pos.y<=351 and pos.y>224 and old.x<2400 and pos.x>2389:pos.x=2389;vel.x=0
 if not land.broken and pos.y<=386 and pos.y>330 and absf(pos.x-2865)<38:pos.x=2827 if old.x<2865 else 2903;vel.x=0
 var tile=land.floor_contact(self,old)
 if tile!=null:
  if vel.y>150:motion='land'
  step_distance+=absf(pos.x-old.x);tilt=atan2(tile[3]-tile[1],tile[2])*face
  grounded=true;grace=.11;jumps=0;pos.y=land.top(tile,pos.x);vel.y=0
  if atk==5:
   if strike==0:deal();strike=1
   atk=-1
  if absf(vel.x)>86 and t-last_step>.31:last_step=t;fx(4)
 elif drop_lock<=0 and slide<=0 and stun<=0 and vel.y>0 and absf(axis)>.1 and atk<0:
  for f in land.surfaces:
   if f[4]=='fragile' and land.collapse>.53:continue
   var edge=f[0] if axis>0 else f[0]+f[2];var y=land.top(f,edge)
   if absf(pos.x-edge)<6 and pos.y>y+18 and pos.y<y+78:
    face=sign(axis);ledge=true;motion='hang';lip=Vector2(edge,y);vel=Vector2.ZERO;pos=lip+Vector2(-face*16,132);toast('Jump to climb');break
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
 cam=lerpf(cam,clampf(pos.x-466,-285,3432),1-exp(-dt*8));prompt()
const sectors=[['Broken Bonds','The Empty Bier','Sun Gate'],['Dust Market','The Last Caravan','West Bridge'],['Chain Walk','Watch Barracks','War Archive'],['Hanging Cells','The Flood Engine','Black Sluice'],['Eclipse Ridge','The Lost Convoy','Ash Rampart'],['Tribunal','The Empty Seats','Cup of the Oath']]
var sector=-1
var caption_end=0.
var last_hint=''
var show_until=0.
func field():
 var part=2 if pos.x>=2700 else (1 if pos.x>=1190 else 0)
 if part!=sector:
  sector=part;caption_end=t+3.25
 if t<caption_end:
  var alpha=minf(1.,(caption_end-t)*2.4)
  text('%02d   /   %s'%[idx+1,sectors[idx][sector].to_upper()],414,94,452,18,Color(gold,alpha))
 for i in 40:box(Rect2(0,560+i*4,1280,4),Color(.026,.023,.065,.69*smoothstep(0.,34.,i)))
 if idx in [0,3]:motes()
 if idx in [2,4]:
  var snow=idx==2
  for i in (22 if p.eco else 66):
   var px=fposmod(373*i-cam*(.17+.11*(i%4))+world_time*(18+i%12 if snow else 129+i%87)+13*sin(world_time+i),1280.)
   var py=fposmod(89*i+world_time*(38+i%44 if snow else 6)+12*cos(world_time*.7+i),720.)
   if snow:draw_circle(Vector2(px,py),.83+.44*(i%3),Color(.83,.91,1,.47))
   elif py>310:draw_line(Vector2(px,py),Vector2(px+9,py-1),Color(.96,.67,.31,.19),1.4)

 for a in [[470,550,'Twin blades',idx==0 and not p.bag[1]],[1635,212,'Record',idx not in p.secret],[2460,550,'Seal  '+codes[idx],true],[3030,384,'Key',idx==2 and not p.bag[5]],[3995,550,'Open' if unlocked else 'Gate',true]]:
  if a[3] and absf(pos.x-a[0])<220 and absf(pos.y-a[1])<150:
   var x=a[0]-cam;var y=a[1];draw_circle(Vector2(x,y-60),6,teal);text(a[2],x-88,y-154,176,18)
 for e in enemies:enemy(e,cam)

 if pulse>0:draw_circle(pos-Vector2(cam,64),absf(2-pulse)*395,Color(.1,.92,1,pulse*.23))
 var blade_path=stage_view.hero.trail
 if atk>=0:
  for i in range(1,blade_path.size()):
   var a=blade_path[i-1];var b=blade_path[i];var u=stage_view.side.unproject_position(a[1]);var v=stage_view.side.unproject_position(b[1]);var fade=clampf(1.-(world_time-b[0])/.092,0.,1.)
   if u.distance_to(v)>126:continue
   for k in 4:
    draw_line(u.lerp(stage_view.side.unproject_position(a[2]),k*.045),v.lerp(stage_view.side.unproject_position(b[2]),k*.045),Color(.97,.9,.78,.48*fade*(1.-k*.22)),2.7,true)
 for e in enemies:
  if e.flash>0:
   var spark=Vector2(e.x-cam,e.y-67);var age=1.-e.flash/.13
   for j in (7 if atk==1 else 4):
    var ray=Vector2(face,-.31).rotated(sin(j*12.42)*1.64);var end=spark+ray*(4+age*(21+j*4))+Vector2(0,age*age*13)
    draw_line(end-ray*9.,end,Color(1.,.76,.45,1.-age),1.7,true)
 var inset=maxf(28,bounds.position.x);var top=28.
 if OS.has_feature('mobile'):top=maxf(top,(get_viewport().get_screen_transform().affine_inverse()*Vector2(DisplayServer.get_display_safe_area().position)).y+9.)
 var crest=Vector2(inset+39,top+32);var rail=crest+Vector2(16,-13)
 draw_line(rail,rail+Vector2(316,0),Color('15121d'),21);draw_line(rail,rail+Vector2(316,0),Color('835d43'),18);draw_line(rail,rail+Vector2(316,0),Color('300f16'),14)
 draw_line(rail,rail+Vector2(316*clampf(hp*.01,0.,1.),0),Color('be282c'),13);draw_line(rail-Vector2(0,4),rail+Vector2(316*maxf(hp,0)*.01,-4),Color('f8684e'),2)
 draw_line(rail+Vector2(0,19),rail+Vector2(308,19),Color('342939'),5);draw_line(rail+Vector2(0,19),rail+Vector2(308*(p.xp%100)*.01,19),Color('56aab9'),4)
 emblem('guard',Rect2(crest-Vector2.ONE*25,Vector2.ONE*50));draw_circle(crest+Vector2(11,21),15,Color('16111a'));text(str(1+int(p.xp/100)),crest.x-4,crest.y+27,30,16,gold)
 var q=Vector2(bounds.end.x-42,top+26);buttons.append([Rect2(q-Vector2.ONE*34,Vector2.ONE*68),'pause'])
 for j in [-1,0,1]:draw_line(q+Vector2(-19,13*j),q+Vector2(20,13*j),Color(ivory,.72),6,true)
 if hint!=last_hint or until>t:last_hint=hint;show_until=t+3.6
 if t<show_until and t>=until:
  var fade=clampf((show_until-t)*3.,0,1);box(Rect2(431,top,508,41),Color(.02,.03,.04,.55*fade));text(hint,433,top+28,504,20,Color(ivory,fade))
 draw_pads()
 if ledge:text('Jump to climb   /   Down to drop',386,158,508,23,gold)
func overlay():
 if page=='Pause':
  box(Rect2(0,0,1280,720),Color(.02,.03,.035,.62));panel(Rect2(350,53,580,610));text(chapters[idx],365,113,550,29,gold);text(hint,360,154,560,18)
  for j in 5:btn(['Resume','Settings','Controls','Restart checkpoint','Return to courtyard'][j],['resume','config','bindings','restart','home'][j],425,186+77*j,430,64,j==0)
  text('Hold attack: heavy    /    Swipe up: rise    /    Across: spin',355,603,570,17)
  text('Run then pull down: slide    /    Hold dodge: guard',355,634,570,17);return
 pic(bg(idx),Rect2(0,0,1280,720),Color(.46,.43,.4));panel(Rect2(129,103,1022,509));text(chapters[idx],185,166,910,32,gold)
 match page:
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
  'config','bindings':from_pause=true;go('Settings' if k=='config' else 'Controls')
  'restart':begin(idx,rest)
  'continue':begin(current(),true)
  'home':go('Court');tracks[1].pitch_scale=1.
  'resume':go('Field')
  'pause':from_pause=false;go('Pause')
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
 if e is InputEventKey:
  if e.echo:return
  if e.keycode==KEY_ESCAPE and e.pressed:
   if page=='Field':action('pause')
   elif page in ['Pause','Mechanism','Inscription']:go('Field')
   elif page=='Controls':edit('back')
   elif page not in ['Chapter complete','The order']:menu_action('back')
   return
  if page!='Field' or not keys.has(e.keycode):return
  var id=-int(e.keycode)-10
  if e.pressed:queue_key(id,keys[e.keycode])
  else:release_id(id)
 elif e is InputEventScreenTouch:
  if e.canceled:release_id(e.index)
  else:pointer(e.index,e.position,e.pressed)
 elif e is InputEventScreenDrag:pointer(e.index,e.position,true,true)
 elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:pointer(-1,e.position,e.pressed)
 elif e is InputEventMouseMotion and (fingers.has(-1) or edit_id==-1):pointer(-1,e.position,true,true)
func _notification(what):
 if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_GO_BACK_REQUEST]:
  clear_input()
  if page=='Field':action('pause')
func _physics_process(dt):
 if page=='Field':routine(dt)
 if page=='Field':traverse(dt)
func _process(dt):
 t+=dt;try_move=maxf(0.,try_move-dt);stage_view.sync(self);queue_redraw()
func _draw():
 buttons.clear()
 if page=='Field':field()
 elif page=='Controls':editor()
 elif page in ['Pause','Inscription','Mechanism','Chapter complete','The order']:overlay()
 else:menus()
 if page!='Field' and t-opened<.18:box(Rect2(0,0,1280,720),Color(0,0,0,.42*(1.-(t-opened)/.18)))
 if page!='Pause' and t<until:panel(Rect2(171,105,938,57));text(notice,186,141,908,20)
