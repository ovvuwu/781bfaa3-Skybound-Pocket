extends Node2D
const chapters=['The Awakening','The Buried Kingdom','The Silent Fortress','The Forgotten Passage','The Last Outpost','The First Revelation']
const places=['Ancient Burial Tomb','Ruined Outer City','Silent Fortress','Forgotten Passage','Last Imperial Outpost','Sealed Imperial Chamber']
const goals=['Find the sun seal','Unbar the city bridge','Unlock the war archive','Align the river gears','Break the last patrol','Defeat the Guardian']
const opening=['Stone above me. A sword beside me. Why is my name missing from the lid?','An empty market. The bread turned to ash before anyone came back.','No sentries on the walls. Someone is searching the barracks below.','That sound again. A wheel turning under the bones of the city.','Beyond the watchfires, a field of broken siege engines. I know this place.','Six empty thrones. One last oath still standing guard.']
const records=['A sun cut into my coffin. The same scar burns beneath my glove.','An evacuation order dated three days BEFORE the Great War reached the city.','CLASSIFIED: Keep the bearer alive. My pulse stains the ink blue.','A flash of memory: my combat brother holding my wrists. A mask of iron.','My signature on the volunteer roll. They called me the vessel, not a soldier.','Great War, final dispatch: transfer completed. One imperial soldier made a vessel to save the empire. The next page was torn out.']
const whispers=['My old drill: never turn your back to the eastern gate.','Every cart left by the same tunnel. No children on the casualty list.','A prisoner’s tally stops on the night the torches turned blue.','Someone scratched my name out of the stone, letter by letter.','Two swords crossed beneath a mask. We once shared this mark.','The chamber was sealed from the inside.']
const codes=['1','21','312','231','132','321']
const foes=['Fallen soldier','Ruin guard','Hunter','Armored soldier','Corrupted','Chamber Guardian']
const goods=['Service sword','Twin daggers','Leather brigandine','Field tonic','Iron','Archive key','Sun emblem','Ash spear','Battle axe','Shield','Bracers','Helm','Greaves','Boots']
const desc=['Balanced blade. Use Hammer for heavy.','Two fast blades. Shorter reach.','Reduces incoming damage by 5.','Restore 45 health in battle.','Temper weapons in the armory.','Opens the military archive.','Golden halo for the bearer.','Long thrust • provisional rig','Slow cleave • provisional rig','Off-hand defense','Forearm protection','Head protection','Leg protection','Foot protection']
const types=['Weapons','Weapons','Armor','Consumables','Materials','Quest items','Cosmetics','Weapons','Weapons','Shields','Armor','Armor','Armor','Armor']
const price=[0,45,65,12,8,0,80,55,65,42,32,48,38,30]
const serif=preload('res://ART/UI/NotoSerif-Bold.ttf')
const gold=Color('e5bd78')
const ivory=Color('fff2d2')
const teal=Color('89ded0')
var p={'caches':[],'worn':[],'quality':1,'controls':{},'gold':0,'silver':0,'gems':0,'xp':0,'kills':0,'deaths':0,'done':0,'secret':[],'pages':[],'claimed':[],'days':[],'bag':[1,0,0,1,0,0,0],'blade':0,'armor':false,'aura':false,'level':0,'choice':'','music':true,'sound':true,'eco':false,'swap':false,'large':false,'daily':'','count':0,'checkpoint':-1}
var page='Court'
var idx=0
var t=0.
var buttons=[]
var fingers={}
var textures={}
var sheets=[]
var notice=''
var until=0.
var tracks=[]
var date=Time.get_date_string_from_system()
func _ready():
 var cfg=ConfigFile.new()
 if cfg.load('user://empire.cfg')==OK:
  for k in p:p[k]=cfg.get_value('profile',k,p[k])
 while p.bag.size()<14:p.bag.append(0)
 for s in ['01_QUICK_SLASH','02_HEAVY_DOWNWARD_SLASH','03_RISING_SLASH','04_SPINNING_ATTACK','05_THREE_HIT_COMBO','06_AERIAL_ATTACK','07_DAGGER_CROSS','08_SWORD_THRUST']:
  sheets.append(load('res://ART/HERO/PR_HERO_ATK_'+s+'.png'))
 for i in 8:
  var a=AudioStreamPlayer.new()
  add_child(a);tracks.append(a)
  a.stream=load('res://AUDIO/'+str(i)+'.wav') if i<6 else [preload('res://slam.wav'),preload('res://warp.wav')][i-6]
  if i<2 and DisplayServer.get_name()!="headless":a.finished.connect(a.play.bind(0.0));a.play()
 settings()
 stage_view=preload('res://SCRIPTS/stage.gd').new();add_child(stage_view)
func settings():
 Engine.max_fps=30 if p.eco else 60
 tracks[0].volume_db=-15 if p.music else -80
 tracks[1].volume_db=-12 if p.sound else -80
func fx(i):
 if p.sound and DisplayServer.get_name()!="headless":
  tracks[i].pitch_scale=randf_range(.92,1.08);tracks[i].volume_db=-9;tracks[i].play()
func save():
 var cfg=ConfigFile.new()
 for k in p:cfg.set_value('profile',k,p[k])
 if cfg.save('user://empire.cfg')!=OK:toast('Save failed')
func toast(s):
 notice=s;until=t+2.4
func reward(g,x,iron=0):
 p.gold+=g;p.xp+=x;p.silver+=int(x/2);p.bag[4]+=iron;save()
func tex(s):
 if not textures.has(s):textures[s]=load('res://ART/'+s+'.png')
 return textures[s]
func pic(s,r,c=Color.WHITE):draw_texture_rect(tex(s),r,false,c)
func bg(i):return ('OATH/plate' if i<6 else 'WORLD/')+str(i)
func box(r,c):draw_rect(r,c)
const sans=preload('res://ART/IMPERIAL/NotoSans-SemiBold.ttf')
const family=['Inventory','Armory','Shop','Quests','Clan','Leaderboard','Season','Battle Pass','Daily Rewards','Featured Event','Mail','Friends','Settings','Modes','gold','silver','gems','back','pause','map','helm','boots','gloves','ingot','eye','sun','key','arrows']
var angle=-.27
var zoom_factor=1.
var light_power=1.32
var try_move=0.
var opened=0.
var pressed_key=''
var press_time=-1.
var stage_view
var compare=false
func emblem(key,r,col=Color.WHITE):
 var s=key.replace(' ','_');pic('IMPERIAL/'+s if key in family else 'UI/'+s,r,col)
func text(s,x,y,w,size=22,c=ivory,center=true):
 var font=serif if size>=25 else sans
 var f=size
 while f>14 and font.get_string_size(str(s),0,-1,f).x>w:f-=1
 draw_string(font,Vector2(x,y+2),str(s),1 if center else 0,w,f,Color(0,0,0,.72))
 draw_string(font,Vector2(x,y),str(s),1 if center else 0,w,f,c)
func prose(s,x,y,w,size=20):draw_multiline_string(sans,Vector2(x,y),s,1,w,size,8,ivory)
func plate(r,style='iron',tint=Color.WHITE,cut=10.):
 var w=r.size.x;var h=r.size.y;var d=minf(cut,h*.31)
 var pts=PackedVector2Array([Vector2(d,0),Vector2(w-d,0),Vector2(w,d),Vector2(w,h-d),Vector2(w-d,h),Vector2(d,h),Vector2(0,h-d),Vector2(0,d)])
 var uv=PackedVector2Array()
 for i in pts.size():uv.append(pts[i]/r.size);pts[i]+=r.position
 draw_polygon(pts,PackedColorArray([tint]),uv,tex('IMPERIAL/'+style));draw_line(pts[0],pts[1],Color(1,.89,.69,.23*tint.a),2);draw_line(pts[4],pts[5],Color(0,0,0,.7*tint.a),3)
func panel(r,hot=false):plate(r,'bronze' if hot else 'iron',Color(.74,.78,.81,.96),13)
func btn(s,key,x,y,w,h=56,hot=false,size=21):
 var r=Rect2(x,y,w,h);buttons.append([r,key]);var down=key==pressed_key and t-press_time<.135
 var off=key in ['Mail','Friends','Clan','Leaderboard','Siege Warfare','Survival'] or s=='Locked' or s=='Claimed'
 var icon=key if key in family else {'continue':'Modes','Controls':'Settings','Help':'Quests','About':'Season','buy':'gold','equip':'Armory','upgrade':'heavy','turn':'arrows','zoom':'eye','light':'sun','preview':'hit','Story Campaign':'map','resume':'Modes','home':'Season','Records':'Quests','next':'Modes','compare':'arrows'}.get(key,'')
 if key in ['back','pause']:s=''
 if down:r=r.grow(-2);r.position.y+=2
 var lit=r.has_point(get_viewport().get_mouse_position())
 var color=Color(.64,.69,.74) if off else (Color(.8,.78,.75) if down else (Color(1.2,1.14,1.05) if lit else Color.WHITE))
 plate(r,'bronze' if hot else 'iron',color,24 if key=='Modes' else 10)
 if hot:draw_line(Vector2(x+24,y+4),Vector2(x+w-24,y+4),Color('ffdda3'),2)
 var pad=14.;var fg=Color('a1a5a4') if off else ivory
 if icon!='':
  var dim=minf(h*.67,54);var px=x+(w-dim)*.5 if s=='' else x+pad
  emblem(icon,Rect2(px,r.get_center().y-dim*.5,dim,dim),fg);pad+=dim+9
 if s!='':text(s,x+pad,r.get_center().y+size*.34,w-pad-12,size,fg,icon=='' or hot)
 if key=='Daily Rewards' and date not in p.days and p.days.size()<7:draw_circle(Vector2(x+w-15,y+14),5,Color('d97343'))
func bar(x,y,w,f,col=gold):
 box(Rect2(x,y,w,8),Color('110f0d'));box(Rect2(x,y,w*clampf(f,0,1),7),col);draw_line(Vector2(x,y),Vector2(x+w*clampf(f,0,1),y),Color(1,1,1,.37),1)
func sprite(a,j,pos,h,face=1,tint=Color.WHITE,angle=0.):
 var sheet=sheets[a];var cols=int(sheet.get_width()/256);j=clampi(j,0,cols*4-1)
 draw_set_transform(pos,angle,Vector2(face*h/124.,h/124.));draw_texture_rect_region(sheet,Rect2(-128,-143,256,144),Rect2(j%cols*256,int(j/cols)*144,256,144),tint);draw_set_transform(Vector2.ZERO)
func shadow(pos,w):
 draw_set_transform(pos,0,Vector2(1,.16));draw_circle(Vector2.ZERO,w,Color(0,0,0,.48));draw_set_transform(Vector2.ZERO)
func idle(pos,h):
 shadow(pos,h*.39)
 var b=sin(t*2.2);var shift=pow(maxf(0,sin(t*.9)),10)
 if p.aura:draw_arc(pos-Vector2(0,h*.82),h*.26,0,TAU,50,gold,2)
 if p.blade in [7,8]:pole(pos,h,p.blade,1,-1.,-1,0,false,false);return
 var a=4 if p.blade else 0
 var c=Color('ffddbb') if p.armor else Color.WHITE
 var sc=h/124.
 for i in 24:
  var f=float(i)/24;var j=143-i*6
  draw_texture_rect_region(sheets[a],Rect2(pos.x+sc*(-128+f*(2*b+shift*3)),pos.y-i*sc*(6+.045*b)-sc*(6.12+.045*b),256*sc,sc*(6.14+.045*b)),Rect2(0,j-6,256,6),c)
func motes():
 for i in (18 if p.eco else 65):
  var q=fposmod(i*39+t*(7+i%18),720);draw_circle(Vector2(fposmod(i*179+sin(t+i)*11+t*6,1280),720-q),1+i%3*.45,Color(1,.8,.47,.35*sin(q/720*PI)))
func court():
 pic('WORLD/court',Rect2(-16+sin(t*.25)*9,-10,1312,742))
 for side in [-1,1]:
  var x=640+side*292+sin(t*.37)*6
  draw_line(Vector2(x,512),Vector2(x,121),Color('483023'),5)
  for i in 44:
   var y=135+sin(t*3+i*.13)*i*.18
   draw_line(Vector2(x+side*i*2,y),Vector2(x+side*i*2,y+105-i*.5),Color(.38+.09*sin(i*.21+t*3),.075,.05),3)
  for i in 24:
   var u=fposmod(i*.71+t*.24,1);draw_circle(Vector2(x+sin(i+u*6)*u*32,418-u*150),5+u*17,Color(.35,.32,.29,.08*(1-u)))
  draw_line(Vector2(x,540),Vector2(x,433),Color('35221b'),9)
  for i in 13:
   var u=fposmod(t*1.3+i*.17,1);draw_circle(Vector2(x+sin(i+t*6)*6,433-u*42),10*(1-u),Color(1,.47+.4*u,.1,.72))
  for i in 30:
   var pt=Vector2(x+i*side*11,595+i%7*6);draw_line(pt,pt+Vector2(sin(t*2+i)*6,-12-i%16),Color('555332'),2)
  pic('ENEMIES/0',Rect2(x-side*100+sin(t*.55)*24,385+sin(t*4),37,49),Color(.55,.5,.46,.67))
 for i in 4:
  var v=Vector2(fposmod(t*52+i*29,1800)-160,124+sin(t+i)*15);var d=sin(t*7+i)*5
  draw_polyline(PackedVector2Array([v+Vector2(-8,d),v,v+Vector2(8,d)]),Color('353334'),2)
 idle(Vector2(619,615),462);motes()
# Temporary articulated polearm over the supplied unarmed turnaround.
func pole(v,h,w,dir,u,kind,step,low,guard):
 var spear=w==7;var a=-.74 if spear else -1.1;var offset=0.;var scale_factor=h/124.
 if u>=0:
  var f=smoothstep(.14,.6,u)*(1.-smoothstep(.63,1.,u))
  if spear:
   offset=f*(67 if kind==1 else 42);a=lerpf(a,[.01,-.17,.12][maxi(0,step-1)],f)
  else:a=lerpf(-2.23,.66,f) if step!=2 else lerpf(.84,-1.,f)
  if kind==5:a=lerpf(-1.1,.87,smoothstep(0,.38,u))
  if kind==3:a=u*TAU-PI
  if kind==2:a=lerpf(.8,-1.4,u)
 elif guard:a=-1.45
 draw_set_transform(v,0,Vector2(dir,1)*scale_factor)
 var lift=30 if low else 0
 draw_texture_rect(tex('HERO/side'),Rect2(-24,-124+lift,46,124-lift),false)
 var hand=Vector2(23+offset,-62+lift*.6)
 draw_line(Vector2(0,-88+lift*.6),hand,Color('6f4731'),11)
 var d=Vector2.from_angle(a);var normal=d.orthogonal();var tip=hand+d*(126 if spear else 101)
 draw_line(hand-d*(58 if spear else 24),tip,Color('61391f'),7);draw_line(hand-d*22,tip,gold,2)
 draw_circle(hand,6,Color('9c6542'))
 if spear:draw_colored_polygon(PackedVector2Array([tip+d*27,tip+normal*7,tip-d*12,tip-normal*7]),ivory)
 else:draw_colored_polygon(PackedVector2Array([tip+d*8,tip+d*18+normal*35,tip-d*25+normal*32,tip-d*16,tip-normal*17]),ivory)
 draw_set_transform(Vector2.ZERO)
