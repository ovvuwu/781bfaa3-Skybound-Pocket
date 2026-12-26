extends SceneTree
var g
func _initialize():call_deferred('run')
func tick(count):
 for j in count:g._physics_process(1./120.)
func run():
 if not OS.has_environment('TFC_ISOLATED_TEST'):quit(2);return
 g=load('res://SCENES/Empire.tscn').instantiate();root.add_child(g);g.set_physics_process(false)
 for n in 6:
  g.begin(n);g.enemies.clear();g.pos=Vector2(2350,550);tick(2);assert(g.land.pressed)
  g.pos.x=2290;tick(1);assert(g.here=='ladder');g.use();tick(88);assert(g.grounded and g.pos.y==347)
  g.pos.x=2352;tick(1);assert(g.here=='lever');g.use();tick(2);assert(g.land.lift_on)
  g.pos=Vector2(2580,g.land.lift_y);tick(75);assert(absf(g.pos.y-g.land.lift_y)<.01)
  g.pos=Vector2(2720,298);tick(84);assert(not g.grounded and g.pos.y>298)
  g.pos=Vector2(2819,384);g.grounded=true;g.vel=Vector2.ZERO;g.attack(0);tick(73);assert(g.land.broken)
  g.pos.x=3120;tick(1);assert(g.here=='cache');var gold=g.p.gold;g.use();g.use();assert(g.p.gold==gold+19);await process_frame
  print('PASS works ',n+1)
 quit()
