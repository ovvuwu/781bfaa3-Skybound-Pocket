extends 'res://DATA/chronicle.gd'
var selected=0
var tab=0
var confirm=false
const future={'Clan':'Clans and alliances will arrive in a future update.','Leaderboard':'Global rankings and competitive leaderboards are coming soon.','Mail':'Online mail is not available.','Friends':'Social features are offline.','Siege Warfare':'Large-scale medieval battles, castle sieges, and organized warfare.','Survival':'Face increasingly dangerous enemies and survive the forgotten lands.','Language':'English only. Additional translations are planned.'}
func go(s):
 opened=t;compare=false;page=s;buttons.clear();fingers.clear();confirm=false;tab=0;selected=0
func current():return mini(5,p.done)
func wallet():
 for i in 3:
  var k=['gold','silver','gems'][i];var r=Rect2(456+i*146,17,138,54);plate(r,'iron',Color(.8,.84,.86,.88));emblem(k,Rect2(r.position+Vector2(10,9),Vector2(36,36)));text(str(p[k]),r.position.x+49,52,78,20);buttons.append([r,['Shop','Armory','Treasury'][i]])
func lobby():
 motes();var view=get_viewport().get_visible_rect().size;var ratio=1.7778 if DisplayServer.get_name()=="headless" else DisplayServer.window_get_size().aspect();var m=24 if ratio<=1.85 else 36
 var inset=DisplayServer.get_display_safe_area()
 if OS.has_feature('mobile') and inset.size.x>0:m=maxi(m,clampi(int(inset.position.x*1280./DisplayServer.window_get_size().x),0,78))
 var rail=clampf(view.x*.193+(1.78-ratio)*46,225,271);var right=view.x-m-rail
 var r=Rect2(m,17,301,83);panel(r);pic('UI/avatar',Rect2(m+9,23,79,69));text('EXILE',m+105,48,105,23,ivory,false);text('LV '+str(1+int(p.xp/100)),m+216,46,72,18,gold);text('Veteran' if p.done else 'Former soldier',m+105,73,180,17,Color('ccc3b4'),false);bar(m+105,82,173,p.xp%100/100.);buttons.append([r,'Profile']);wallet()
 for i in 3:
  var s=['Mail','Friends','Settings'][i];btn('',s,view.x-m-222+i*76,17,68,62)
 var step=72;var start=round((view.y-step*6)*.5)
 for i in 6:
  var s=['Inventory','Armory','Shop','Quests','Clan','Leaderboard'][i];btn(s,s,right,start+i*step,rail,64,false,22)
 for i in 4:
  var s=['Season','Battle Pass','Daily Rewards','Featured Event'][i];btn(['Fallen Empire','Battle Pass','Daily Rewards','Relic Hunt'][i],s,m,132+i*step,rail,64,false,20)
 bar(m+67,182,rail-87,p.done/6.)
 var y=view.y-274;var width=321;pic(bg(current()),Rect2(m,y,width,105));box(Rect2(m,y,width,105),Color(.03,.04,.04,.58));text('BOOK I    /    %02d'%[current()+1],m+16,y+27,280,16,gold,false);text(chapters[current()],m+16,y+57,290,23,ivory,false);text('Continue campaign',m+16,y+85,270,17,ivory,false);buttons.append([Rect2(m,y,width,105),'continue']);btn('PLAY','Modes',m,y+115,width,83,true,36);btn(goods[p.blade],'Armory',m,y+207,width,52,false,18)
 panel(Rect2(419,644,442,54));text('THE FORGOTTEN CIVILIZATION',425,679,430,23,gold)
func modes():
 for i in 3:
  var x=45+i*403;var name=['Story Campaign','Siege Warfare','Survival'][i];panel(Rect2(x,102,383,573));pic(bg([current(),6,7][i]),Rect2(x+9,111,365,201));text(name.to_upper(),x,350,383,25,gold)
  if i==0:
   text('THE FORGOTTEN CIVILIZATION',x,381,383,18);prose('Uncover the buried truth of a fallen empire. Survive ancient ruins, confront forgotten enemies, and discover the truth behind the power that should never have been awakened.',x+15,410,353,16);text('%d/6   •   %s'%[p.done,goals[current()]],x,562,383,17,teal)
  else:prose(future[name],x+20,414,343)
  btn('Campaign map' if not i else 'COMING SOON',name,x+20,590,343,63,i==0);buttons.append([Rect2(x,105,383,563),name])
func atlas():
 pic('UI/map',Rect2(0,88,1280,632),Color(.74,.67,.57));box(Rect2(0,549,1280,171),Color('14100edb'))
 var points=[Vector2(137,442),Vector2(329,288),Vector2(524,176),Vector2(689,425),Vector2(898,247),Vector2(1123,142)]
 draw_polyline(PackedVector2Array(points),gold,4)
 for i in 6:
  var v=points[i];pic(bg(i),Rect2(v-Vector2(80,50),Vector2(160,90)));btn(('%02d '%[i+1] if i<=p.done else 'Locked  ')+places[i],'map'+str(i),v.x-113,v.y+40,226,58,i==current(),17)
 text(goals[current()],370,587,540,27);btn('New game','new',124,616,270);btn('Continue Campaign' if p.done<6 else 'Replay finale','continue',480,610,350,69,true);btn('Records','Records',895,616,245)
const icons=['hit','spin','Armory','tonic','ingot','key','sun','rise','heavy','guard','gloves','helm','guard','boots']
func equipped(i):return p.blade==i or (i==2 and p.armor) or (i==6 and p.aura) or i in p.worn
func stock():
 var shop=page=='Shop';var arm=page=='Armory'
 var categories=['Weapons','Armor','Shields','Consumables','Materials','Quest items','Cosmetics']
 var list=[]
 for i in goods.size():
  if types[i]==categories[tab]:list.append(i)
 if selected not in list:selected=list[0]
 for i in 7:btn(categories[i],'cat'+str(i),24,105+i*78,152,68,i==tab,18)
 for j in list.size():
  var n=list[j];var x=185+j%2*112;var y=105+int(j/2)*169;var r=Rect2(x,y,105,159);panel(r,n==selected);emblem(icons[n],Rect2(x+22,y+12,61,61));text(goods[n].split(' ')[-1],x+4,y+95,97,17);text('Rare' if n in [6,7,8,11] else 'Standard',x+2,y+119,101,14,gold);text('Equipped' if equipped(n) else 'x '+str(p.bag[n]),x+3,y+144,99,15,teal if equipped(n) else ivory);buttons.append([r,'item'+str(n)])
 panel(Rect2(825,105,429,565));text(types[selected].to_upper(),852,153,375,17,gold);text(goods[selected],848,202,380,31);prose(desc[selected],855,252,370,20)
 if compare:text(('Reach: %d vs %d   /   light: %d vs %d'%[weapon_info(selected)[0],weapon_info(p.blade)[0],weapon_info(selected)[1],weapon_info(p.blade)[1]]) if types[selected]=='Weapons' else ('Equipped' if equipped(selected) else 'Not equipped'),850,335,380,18,teal)
 else:text('Owned: '+str(p.bag[selected]),850,335,380,18)
 if shop:
  if price[selected]:btn('Buy   /   '+str(price[selected]),'buy',859,367,358,64,true)
  else:text('Found in the campaign',850,408,380)
  text('Real purchases unavailable',850,528,380,18)
 elif p.bag[selected] and selected not in [3,4,5]:
  if selected==0 and p.blade==0:text('Equipped',855,406,370,20,teal)
  else:btn('Unequip' if equipped(selected) else 'Equip','equip',859,367,358,64,true)
 else:text('Use in battle' if selected==3 else 'Inspect only',850,411,380)
 if not shop:
  btn('Compare loadout','compare',859,449,358,58)
  if arm:btn('Temper  /  3 iron + 10 silver','upgrade',859,526,358,60)
  else:btn('Armory','Armory',859,526,358,60)
 if arm and list.size()<=4:
  for slot in 6:
   var item=[11,2,10,13,p.blade,9][slot];var x=185+slot%3*75;var y=460+int(slot/3)*81;panel(Rect2(x,y,68,74),equipped(item));emblem(icons[item],Rect2(x+12,y+12,44,44));buttons.append([Rect2(x,y,68,74),'slot'+str(item)])
 text('Secondary slot: unavailable' if arm else 'Live equipment preview',850,633,380,17,Color('c2b9aa'))
 for j in 4:btn('',['turn','zoom','light','preview'][j],437+j*85,628,76,63)
func menus():
 if page=='Court':lobby();return
 if page not in ['Profile','Inventory','Armory','Shop']:pic(bg(5 if page=='Records' else current()),Rect2(0,0,1280,720),Color(.35,.32,.29))
 panel(Rect2(17,13,1246,69));btn('‹  Back','back',26,20,137);text(page,180,56,233,25,gold);wallet()
 match page:
  'Modes':modes()
  'Story Campaign':atlas()
  'Inventory','Armory','Shop':stock()
  'Profile':
   panel(Rect2(551,113,647,550));text('EXILE   /   '+('Veteran' if p.done else 'Former soldier'),580,192,600,32,gold);text('Level %d     •     %d XP'%[1+int(p.xp/100),p.xp],580,262,600);bar(660,289,440,p.xp%100/100.)
   for i in 5:text(['Enemies defeated: '+str(p.kills),'Deaths: '+str(p.deaths),'Chapters: %d / 6'%p.done,'Records: '+str(p.pages.size()),'Badge: Archivist' if p.secret.size()==6 else 'Archivist: %d / 6'%p.secret.size()][i],580,352+i*57,600)
  'Treasury':text('Gems are earned from chapters. Premium spending unavailable.',125,368,1030,25)
  'Settings':
   btn('Detail: '+['Low','Medium','High'][p.quality],'quality',689,507,401,72)
   btn('Customize controls','Controls',689,414,401,72,true)
   for i in 5:
    var k=['music','sound','eco','swap','large'][i];btn(['Music','Audio effects','Graphics: Eco 30 FPS','Controls: swap sides','Controls: larger pads'][i]+('   ON' if p[k] else '   OFF'),'opt'+k,150,135+i*93,470,72)
   for i in 3:
    var s=['Language','Help','About'][i];btn(s,s,689,135+i*93,401,72)
  'Help','About':prose('Tap sword for combos. Hold for heavy. Swipe up for rise, sideways for spin. Tap dodge to evade, hold to guard. Pull down while running to slide. Jump twice. Use the hand to interact. Find the seal code, then tap the numbered stones in order. Leap to the upper path for lost records. Esc pauses.' if page=='Help' else 'The Forgotten Civilization   /   Book I\nAn offline story of a former soldier and a fallen empire.\nGodot 4.7   •   Development build',255,214,770,25)
  'Season','Featured Event':
   pic(bg(4),Rect2(295,108,690,337));text('SEASON 01   /   THE FALLEN EMPIRE' if page=='Season' else 'RELIC HUNT   /   Find hidden records',200,496,880,28);bar(340,534,600,(p.done if page=='Season' else p.secret.size())/6.);btn('Battle Pass' if page=='Season' else 'Quests','Battle Pass' if page=='Season' else 'Quests',440,584,400)
  'Battle Pass':
   text('Free track   •   1 tier per chapter                 Premium track: COMING SOON',100,139,1080)
   for i in 6:btn('Tier %d    /    20 gold + 1 iron     •     '%[i+1]+('Claimed' if str(i) in p.claimed else ('Claim' if p.done>i else 'Locked')),'tier'+str(i),255,167+i*80,770,66)
  'Daily Rewards':
   text('Visit on seven different days   /   Today: '+date,130,215,1020)
   for i in 7:btn('Day %d'%[i+1]+'   '+('✓' if i<p.days.size() else '+%d'%[(i+1)*5]),'day'+str(i),44+i*172,307,160,104,i==p.days.size())
   text('Gold rewards   •   One claim per local day',180,501,920)
  'Quests':
   for i in 6:text('%02d   %s    /    %s    •    30 gold   %s'%[i+1,chapters[i],goals[i],'Complete' if i<p.done else ('Active' if i==p.done else 'Locked')],85,144+60*i,1110,22,gold if i==p.done else ivory)
   text('Side quest: hidden records %d/6    •    15 gold each    /    Archivist badge at 6'%p.secret.size(),75,521,1130);btn('Daily: defeat 3 enemies   %d/3   •   '%mini(p.count if p.daily==date else 0,3)+('Claimed' if date in p.claimed else 'Claim 15 gold'),'daily',206,571,868)
  'Records':
   for i in 6:text(records[i] if i in p.pages else 'Sealed record  '+str(i+1),60,146+i*88,1160,20)
  'Reset story?':
   text('Reset chapters and discoveries? Equipment and earned rewards stay.',100,302,1080);btn('Reset story','reset',440,421,400)
  _:
   text('COMING SOON',100,310,1080,48,gold);prose(future.get(page,''),230,390,820,24)
func menu_action(k):
 fx(4)
 if k=='turn':angle+=PI/4
 elif k=='preview':try_move=1.
 elif k=='compare':compare=not compare
 elif k=='zoom':zoom_factor=1. if zoom_factor>1. else 1.35
 elif k=='light':light_power=.74 if light_power>1. else 1.65
 elif k=='quality':p.quality=(p.quality+1)%3;save()
 elif k.begins_with('slot'):
  selected=int(k.substr(4));tab=['Weapons','Armor','Shields','Consumables','Materials','Quest items','Cosmetics'].find(types[selected])
 elif k.begins_with('cat'):tab=int(k.substr(3));compare=false
 elif k=='back' and page=='Settings' and get('from_pause'):set('from_pause',false);go('Pause')
 elif k=='back':go('Modes' if page in ['Siege Warfare','Survival','Story Campaign'] else ('Settings' if page in ['Language','Help','About'] else 'Court'))
 elif k=='new':go('Reset story?')
 elif k=='reset':
  p.done=0;p.pages=[];p.secret=[];p.choice='';p.checkpoint=-1;p.bag[5]=0;save();go('Story Campaign')
 elif k.begins_with('opt'):p[k.substr(3)]=not p[k.substr(3)];settings();save()
 elif k=='more':tab=1-tab;selected=tab*7
 elif k.begins_with('item'):selected=int(k.substr(4))
 elif k=='buy':
  if p.gold<price[selected]:toast('Not enough gold')
  elif p.bag[selected] and selected not in [3,4]:toast('Already owned')
  else:p.gold-=price[selected];p.bag[selected]+=1;save();toast('Added to inventory')
 elif k=='equip':
  if selected in [0,1,7,8]:p.blade=0 if p.blade==selected else selected
  elif selected==2:p.armor=not p.armor
  elif selected==6:p.aura=not p.aura
  elif selected in p.worn:p.worn.erase(selected)
  else:p.worn.append(selected)
  save();toast('Loadout updated')
 elif k=='upgrade':
  if p.level>=5:toast('Fully tempered')
  elif p.bag[4]>=3 and p.silver>=10:p.bag[4]-=3;p.silver-=10;p.level+=1;save()
  else:toast('Need 3 iron and 10 silver')
 elif k.begins_with('tier'):
  var n=k.substr(4)
  if int(n)<p.done and n not in p.claimed:p.claimed.append(n);reward(20,0,1)
  else:toast('No reward available')
 elif k.begins_with('day'):
  if int(k.substr(3))==p.days.size() and date not in p.days:p.days.append(date);reward(5*p.days.size(),0)
  else:toast('Claim the next available day once per day')
 elif k=='daily':
  if p.daily==date and p.count>=3 and date not in p.claimed:p.claimed.append(date);reward(15,0)
  else:toast('No reward available')
 else:go(k)

func weapon_info(n):
 var data={0:[139,24],1:[112,15],7:[210,23],8:[152,34]}[n].duplicate();data[1]+=p.level*3;return data
