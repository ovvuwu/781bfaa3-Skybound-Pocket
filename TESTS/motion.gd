extends SceneTree
func _initialize():call_deferred('test')
func test():
 if not OS.has_environment('TFC_ISOLATED_TEST'):quit(2);return
 var g=load('res://SCENES/Empire.tscn').instantiate();root.add_child(g);g.set_physics_process(false);g.set_process(false)
 var hero=g.stage_view.hero
 for fps in [30,60,120]:
  for weapon in [0,1,7,8]:
   for move in [0,1,2,3,4,5]:
    g.begin(0);g.enemies.clear();g.p.blade=weapon;hero.pose(g,true,0.)
    if move==5:g.jump()
    g.attack(move);var visible=false
    for i in int(fps*1.6):
     for tick in int(120/fps):g.traverse(1./120.)
     hero.pose(g,true,0.);visible=visible or hero.trail.size()>1
     for b in hero.get_bone_count():assert(hero.get_bone_global_pose(b).is_finite())
    assert(visible and hero.trail.is_empty() and g.atk==-1)
  print('PASS poses and trail reset at ',fps)
 quit()
