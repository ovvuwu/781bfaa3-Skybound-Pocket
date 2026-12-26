extends 'res://DATA/chronicle.gd'
var selected=0
var tab=0
var confirm=false
const future={'Clan':'Clans and alliances will arrive in a future update.','Leaderboard':'Global rankings and competitive leaderboards are coming soon.','Mail':'Online mail is not available.','Friends':'Social features are offline.','Siege Warfare':'Large-scale medieval battles, castle sieges, and organized warfare.','Survival':'Face increasingly dangerous enemies and survive the forgotten lands.','Language':'English only. Additional translations are planned.'}
func go(s):
 page=s;buttons.clear();fingers.clear();confirm=false;tab=0;selected=0
func current():return mini(5,p.done)
func wallet():text('%d Gold     •     %d Silver     •     %d Gems'%[p.gold,p.silver,p.gems],425,49,434,19,gold)
func lobby():
 court();panel(Rect2(20,18,320,94));pic('UI/avatar',Rect2(29,27,81,74));text('Exile   •   Lv. '+str(1+int(p.xp/100)),115,52,218);text('Veteran' if p.done else 'Former soldier',115,79,215,17,gold);bar(124,90,188,p.xp%100/100.);buttons.append([Rect2(20,18,320,94),'Profile'])
 panel(Rect2(413,14,458,54));wallet()
 for i in 3:
  var s=['Mail','Friends','Settings'][i];btn(s,s,884+i*127,14,120,54)
 for i in 6:
  var s=['Inventory','Armory','Shop','Quests','Clan','Leaderboard'][i];btn(s.to_upper(),s,1000,145+i*78,253,68,false,23)
 for i in 4:
  var s=['Season','Battle Pass','Daily Rewards','Featured Event'][i];btn(['I   /   Fallen Empire','Battle Pass','Daily Rewards','Relic Hunt'][i],s,24,145+i*66,251,56)
 bar(43,188,210,p.done/6.)
 pic(bg(current()),Rect2(24,421,333,132));box(Rect2(24,421,333,132),Color(0,0,0,.53));text('THE FORGOTTEN CIVILIZATION',31,451,318,18,gold);text('%02d   %s'%[current()+1,goals[current()]],30,486,320);bar(40,499,300,p.done/6.);text('Continue  ›' if p.done<6 else 'Replay  ›',36,537,300);buttons.append([Rect2(24,421,333,132),'continue'])
 btn('PLAY','Modes',24,566,333,82,true,39);pic('UI/avatar',Rect2(26,657,61,52));buttons.append([Rect2(26,657,61,52),'Armory']);text('II  /  III    Locked presets',96,691,241,17)
 panel(Rect2(436,636,426,62));text('THE FORGOTTEN CIVILIZATION',445,675,408,23,gold)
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
func stock():
 var shop=page=='Shop';var arm=page=='Armory'
 if arm:idle(Vector2(315,603),410)
 var x=555 if arm else 75
 for i in 7:
  var n=i+tab*7
  var title=goods[n]+('   × '+str(p.bag[n]) if n<9 else '   •   Soon')
  btn(title,'item'+str(n),x,108+i*68,314,60,selected==n)
 btn('‹   More equipment   ›','more',x,596,314)
 var z=891 if arm else 555;var w=340 if arm else 620
 panel(Rect2(z,109,w,544));text(types[selected],z,165,w,22,gold);text(goods[selected],z,221,w,30)
 if not arm and selected in [7,8]:pole(Vector2(z+w/2,394),144,selected,1,-1.,-1,0,false,false)
 elif not arm:sprite(4 if selected==1 else 0,0,Vector2(z+w/2,394),145)
 prose(desc[selected],z+16,430,w-32,19)
 if selected>=9 or (shop and not price[selected]):text('COMING SOON' if selected>=9 else 'Not for sale',z,514,w)
 elif shop:btn('Buy   •   %d gold'%price[selected],'buy',z+20,473,w-40,58,true)
 elif selected in [0,1,2,6,7,8] and p.bag[selected]:btn('Equipped' if (selected==p.blade or (selected==2 and p.armor) or (selected==6 and p.aura)) else 'Equip','equip',z+20,473,w-40,58,true)
 else:text('In battle: Tonic' if selected==3 else 'Inspect only',z,510,w)
 if arm:btn('Temper +%d   /   3 iron + 10 silver'%p.level,'upgrade',z+13,563,w-26)
 if shop:text('Real purchases unavailable',z,598,w,18)
func menus():
 if page=='Court':lobby();return
 pic(bg(5 if page=='Records' else current()),Rect2(0,0,1280,720),Color(.35,.32,.29));panel(Rect2(17,13,1246,69));btn('‹  Back','back',26,20,137);text(page,180,56,233,25,gold);wallet()
 match page:
  'Modes':modes()
  'Story Campaign':atlas()
  'Inventory','Armory','Shop':stock()
  'Profile':
   idle(Vector2(348,583),430);text('EXILE   /   '+('Veteran' if p.done else 'Former soldier'),580,192,600,32,gold);text('Level %d     •     %d XP'%[1+int(p.xp/100),p.xp],580,262,600);bar(660,289,440,p.xp%100/100.)
   for i in 5:text(['Enemies defeated: '+str(p.kills),'Deaths: '+str(p.deaths),'Chapters: %d / 6'%p.done,'Records: '+str(p.pages.size()),'Badge: Archivist' if p.secret.size()==6 else 'Archivist: %d / 6'%p.secret.size()][i],580,352+i*57,600)
  'Settings':
   btn('Customize controls','Controls',689,414,401,72,true)
   for i in 5:
    var k=['music','sound','eco','swap','large'][i];btn(['Music','Audio effects','Graphics: Eco 30 FPS','Controls: swap sides','Controls: larger pads'][i]+('   ON' if p[k] else '   OFF'),'opt'+k,150,135+i*93,470,72)
   for i in 3:
    var s=['Language','Help','About'][i];btn(s,s,689,135+i*93,401,72)
  'Help','About':prose('Move: A / D. Jump twice: Space. Shift slides; X dodges. Hold guard with F. Tap J to cut, tap again in recovery for a combo. H for heavy. K rises, L spins. E interacts. Find the seal code, then tap the numbered stones in order. Leap to the upper path for lost records. Esc pauses.' if page=='Help' else 'The Forgotten Civilization   /   Book I\nAn offline story of a former soldier and a fallen empire.\nGodot 4.7   •   Development build',255,214,770,25)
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
 if k=='back':go('Modes' if page in ['Siege Warfare','Survival','Story Campaign'] else ('Settings' if page in ['Language','Help','About'] else 'Court'))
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
  if selected in [0,1,7,8]:p.blade=selected
  elif selected==2:p.armor=not p.armor
  else:p.aura=not p.aura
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
