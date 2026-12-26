extends SceneTree
var g
func _initialize():call_deferred('run')
func ticks(n):
 for i in n:g._physics_process(1./120.)
func touch(id,pt,down=true):
 var e=InputEventScreenTouch.new();e.position=pt;e.index=id;e.pressed=down;g._input(e)
func drag(id,pt):
 var e=InputEventScreenDrag.new();e.index=id;e.position=pt;g._input(e)
func tap(k,id=3):
 touch(id,g.center(k));touch(id,g.center(k),false)
func heavy():
 touch(5,g.center('hit'));ticks(35);touch(5,g.center('hit'),false)
func fresh():
 g.begin(0);g.enemies.clear();g.pos.x=501;g.inv=0;g.prompt();g.p.blade=0
func run():
 if not OS.has_environment('TFC_ISOLATED_TEST'):quit(2);return
 var scene=load('res://SCENES/Empire.tscn');g=scene.instantiate();root.add_child(g);g.set_physics_process(false)
 fresh();var o=g.center('stick');var l=o-Vector2(97,0);var r=o+Vector2(97,0)
 for dir in [-1,1]:
  fresh();touch(0,o+Vector2(50*dir,0));ticks(20);assert(abs(g.vel.x)>0 and abs(g.vel.x)<236)
  drag(0,l if dir<0 else r);ticks(20);assert(g.vel.x*dir>320)
  tap('hit');ticks(2);assert(g.atk==0 and g.vel.x*dir>245);touch(0,o,false);ticks(79);assert(not g.vel.x and g.atk<0)
  fresh();touch(0,l if dir<0 else r);tap('dodge');ticks(1);assert(g.slide>0 and g.face==dir);touch(0,o,false);ticks(32);assert(abs(g.pos.x-501)>140 and abs(g.pos.x-501)<168);tap('hit');ticks(1);assert(g.atk==0)
 print('PASS walk, run, running attack, directional dodge, immediate attack')
 fresh();tap('jump');ticks(3);assert(g.jumps==1);tap('jump');ticks(1);assert(g.jumps==2);var y=g.vel.y;tap('jump');ticks(1);assert(g.vel.y>y);ticks(115);assert(g.grounded and g.jumps==0);tap('hit');ticks(1);assert(g.atk==0)
 fresh();touch(0,r);tap('hit',1);tap('jump',2);ticks(2);assert(g.atk==5 and g.vel.x>0 and g.vel.y<0);touch(0,o,false);ticks(114);assert(g.grounded and g.atk<0)
 fresh();touch(0,r);ticks(25);drag(0,o+Vector2(0,95));ticks(14);assert(g.slide>0 and not g.evasion)
 for climb in [false,true]:
  fresh();g.pos=Vector2(1184,558);g.vel=Vector2(196,57);g.grounded=false;touch(0,r);ticks(1);assert(g.ledge)
  if climb:tap('jump');ticks(1);assert(g.vel.y<0 and not g.ledge)
  else:drag(0,o+Vector2(0,99));ticks(1);assert(not g.ledge and g.vel.y>0)
 print('PASS double jump, third jump rejection, landing, three fingers, down slide, ledge climb/drop')
 fresh();assert(g.visible_pad('use'));g.pos.x=300;g.prompt();assert(g.layout.keys().filter(func(k):return g.visible_pad(k)).size()==4)
 touch(2,g.center('dodge'));ticks(24);assert(g.defending());touch(2,o,false);assert(not g.defending() and g.slide<=0)
 for move in [Vector2(0,-60),Vector2(-70,0)]:
  fresh();touch(1,g.center('hit'));drag(1,g.center('hit')+move);ticks(1);assert(g.atk==(2 if move.y<0 else 3));touch(1,o,false)
 fresh();g.hp=40;assert(g.visible_pad('tonic'));tap('tonic');ticks(1);assert(g.hp==85 and not g.visible_pad('tonic'))
 g.action('pause');g.action('config');g.action('back');assert(g.page=='Pause');g.action('restart');assert(g.page=='Field')
 print('PASS minimal HUD, hold guard, swipe attacks, healing, pause settings and restart')
 g.p.controls.separate=true
 fresh();touch(2,g.center('guard'));touch(0,l);ticks(20);assert(g.defending() and g.vel.x<0 and abs(g.vel.x)<100);drag(2,g.center('guard')+Vector2(50,0));assert(g.defending());g.hurt(25,-1);assert(g.hp==75 and g.stun>0);touch(2,o,false);ticks(50);assert(not g.defending() and g.vel.x<0)
 fresh();touch(2,g.center('guard'));ticks(1);tap('hit');ticks(1);assert(g.atk==0 and not g.defending());ticks(75);assert(g.defending());touch(2,o,false);assert(not g.defending())
 fresh();g.queue_key(-88,'heavy');tap('hit',2);ticks(1);assert(g.atk==1);tap('jump');ticks(1);assert(g.grounded);ticks(140);assert(g.atk<0)
 fresh();touch(0,g.center('hit'));ticks(205);assert(g.atk<0);touch(0,o,false);tap('hit');ticks(46);tap('hit');ticks(1);assert(g.buffered);g.hurt(12,-1);assert(g.atk<0 and not g.buffered);ticks(55);tap('jump');ticks(1);assert(not g.grounded)
 fresh();touch(0,r);g.hurt(200,1);tap('hit');ticks(10);assert(g.dead>0 and g.atk<0);ticks(166);assert(g.hp==100 and not g.fingers.size());tap('hit');ticks(2);assert(g.atk==0)
 print('PASS guard movement, guard break, guard attack transition, release, heavy priority, no auto-repeat, hit, death recovery')
 for w in [0,1,7,8]:
  fresh();g.p.blade=w;g.inv=10;g.spawn(568,550,5);var enemy=g.enemies[0];enemy.timer=10
  for stage in [1,2,3]:
   tap('hit');ticks(1)
   while g.stage<stage and g.atk>=0:ticks(1)
   assert(g.stage==stage);var life=enemy.hp
   while g.elapsed<g.length*.81:ticks(1)
   assert(enemy.hp<life)
  ticks(45);assert(g.atk<0);var before=enemy.hp;heavy();assert(g.atk==1);ticks(159);assert(enemy.hp<before);before=enemy.hp;tap('jump');tap('hit',2);ticks(115);assert(enemy.hp<before and g.grounded)
  print('PASS 3 staged contacts, heavy and aerial: ',w)
 fresh();g.pos.x=2460;g.prompt();touch(0,r);tap('hit');tap('use',2);ticks(1);assert(g.page=='Inscription' and g.atk<0);g.action('resume');tap('jump');ticks(1);assert(g.vel.y<0)
 fresh();touch(0,r);touch(1,g.center('guard'));g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT);assert(g.page=='Pause' and g.analog==Vector2.ZERO and g.fingers.is_empty());g.action('resume');ticks(5);assert(not g.defending())
 g.go('Controls');g.edit('Combat');g.edit('float');touch(4,g.center('jump'));drag(4,Vector2(630,445));touch(4,o,false);g.edit('size+');g.edit('vibe');var h=scene.instantiate();root.add_child(h);assert(h.center('jump')==Vector2(630,445) and h.p.controls.vibe and h.p.controls.pads.jump.z==51);h.queue_free()
 fresh();touch(0,Vector2(298,410));assert(g.axis_x()==0);drag(0,Vector2(419,410));ticks(17);assert(g.vel.x>315);touch(0,o,false);assert(g.axis_x()==0)
 g.edit('Reset');assert(g.center('jump')==Vector2(1160,477));print('PASS interaction, pause, custom layout save, floating joystick, reset');quit()
