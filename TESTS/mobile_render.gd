extends SceneTree
func _initialize():call_deferred('test')
func test():
 if not OS.has_environment('TFC_ISOLATED_TEST'):quit(2);return
 var g=load('res://SCENES/Empire.tscn').instantiate();root.add_child(g)
 for dims in [Vector2i(1200,540),Vector2i(1152,720),Vector2i(844,390),Vector2i(1280,720),Vector2i(1024,768)]:
  root.size=dims;await process_frame;await process_frame
  for preset in ['Default','Combat']:
   g.edit(preset);g.go('Controls');await process_frame
   for side in [false,true]:
    g.p.swap=side;g.p.large=true
    for key in g.layout:
     var pt=g.center(key);var r=g.pad_data(key).z;assert(g.pick(pt)==key)
     assert(g.bounds.grow(.5).encloses(Rect2(pt-Vector2.ONE*r,Vector2.ONE*r*2)))
     assert(not g.crowded(key),key)
   g.p.swap=false;g.p.large=false
  print('Layout PASS ',dims)
 g.begin(0);g.enemies.clear();g.set_physics_process(false)
 for fps in [30,60,120]:
  g.reset_actor();g.pos.x=470;g.pointer(0,g.center('stick')+Vector2(99,0),true);g.pointer(1,g.center('hit'),true);g.pointer(1,g.center('hit'),false)
  for frame in int(fps*1.2):
   for tick in int(120/fps):g._physics_process(1./120.)
   if frame%10==0:await process_frame
  assert(g.atk==-1 and g.grounded and g.vel.x==448)
  print('Simulation ',fps,' position ',g.pos.x)
 for w in [0,1,7,8]:
  g.reset_actor();g.p.blade=w;g.press('heavy')
  for j in 10:
   for tick in 14:g._physics_process(1./120.)
   await process_frame
 for a in g.tracks:a.stop()
 await create_timer(.3).timeout;quit()
