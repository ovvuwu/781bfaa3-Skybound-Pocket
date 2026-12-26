extends SceneTree
var g
func _initialize():call_deferred('test')
func test():
 if not OS.has_environment("TFC_ISOLATED_TEST"):
  push_error("Use an isolated XDG_DATA_HOME and set TFC_ISOLATED_TEST=1");quit(2);return
 g=load('res://SCENES/Empire.tscn').instantiate();root.add_child(g);g.set_physics_process(false)
 for s in ['Court','Modes','Story Campaign','Inventory','Shop','Armory','Season','Battle Pass','Daily Rewards','Quests','Records','Settings','Help','Profile','Clan','Leaderboard','Friends','Survival','Siege Warfare','Language','About']:
  g.go(s);await process_frame;await process_frame
  print(s,' ',g.buttons.size())
 g.menu_action('day0');g.menu_action('day0');print('daily ',g.p.days)
 for n in 6:
  g.begin(n);await process_frame
  for step in 18000:
   if g.page=='Chapter complete':break
   if g.page=='Inscription':g.action('resume')
   if g.page=='The order':g.action('keep');continue
   if g.page=='Mechanism':
    for digit in g.codes[n]:g.action('seal'+digit)
   if g.here not in ['', 'ladder','lever','cache']:g.action('use');continue
   var x=g.pos.x;var close=false
   for e in g.enemies:
    if e.hp>0 and absf(e.x-x)<115 and absf(e.y-g.pos.y)<90:
     close=true;g.face=sign(e.x-x);g.attack(1);break
   g.fingers={}
   if not close:
    g.fingers[0]='right'
    if g.ledge:g.jump()
    if (x>925 and x<1020 or x>1920 and x<2030 or x>3170 and x<3280 or (n==2 and x>2700 and x<2790)) and g.grounded:g.jump()
    if g.vel.y>0 and g.jumps==1 and (x<1190 or n==2 and x>2760 and x<2910):g.jump()
   g.traverse(1./120.)
   if step%1200==0:print('step ',step,' ',g.pos,' hp ',g.hp,' ',g.hint)
  print('chapter ',n+1,' ',g.page,' ',g.pos,' ',g.p.done);await process_frame
  if g.page!='Chapter complete':quit(1);return
 print(g.p);quit()
