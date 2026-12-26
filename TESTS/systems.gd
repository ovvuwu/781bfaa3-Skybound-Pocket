extends SceneTree
func _initialize():call_deferred('test')
func test():
 if not OS.has_environment("TFC_ISOLATED_TEST"):
  push_error("Use an isolated XDG_DATA_HOME and set TFC_ISOLATED_TEST=1");quit(2);return
 var scene=load('res://SCENES/Empire.tscn');var g=scene.instantiate();root.add_child(g)
 g.set_physics_process(false);await process_frame;await process_frame
 var e=InputEventScreenTouch.new();e.index=1;e.pressed=true;e.position=Vector2(156,610);g._input(e);assert(g.page=='Modes');await process_frame;await process_frame
 e.position=Vector2(165,290);g._input(e);assert(g.page=='Story Campaign');await process_frame;await process_frame;e.position=Vector2(620,645);g._input(e);assert(g.page=='Field');await process_frame;await process_frame
 for i in 6:
  g.inv=9;g.stun=0;g.cancel();g.grounded=i!=5;g.enemies.clear();g.spawn(240,550,5);g.attack(i);assert(g.atk==i)
  for j in 145:g.fight(1./120.)
  assert(g.enemies[0].hp<340 and g.atk==-1);print('Attack ',i+1,' ok')
 g.enemies.clear();g.grounded=true;g.inv=0;g.cancel();g.press('hit');g.release('hit');assert(g.atk==0)
 for j in 39:g.fight(1./120.)
 g.press('hit');g.release('hit')
 for j in 31:g.fight(1./120.)
 assert(g.atk==4);g.hurt(9,1);assert(g.atk==-1)
 g.menu_action('day0');g.menu_action('day0');assert(g.p.days.size()==1);g.reward(90,80,4);g.selected=1;g.menu_action('buy');g.menu_action('equip');g.menu_action('upgrade');var h=scene.instantiate();root.add_child(h);assert(h.p.blade==1 and h.p.level==1 and h.p.gold==50);print('PASS touch, combo, interruption, daily, upgrade, reload');quit()
