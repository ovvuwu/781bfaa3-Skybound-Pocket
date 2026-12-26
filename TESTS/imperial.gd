extends SceneTree
func _initialize():call_deferred('test')
func test():
 if not OS.has_environment('TFC_ISOLATED_TEST'):quit(2);return
 var scene=load('res://SCENES/Empire.tscn');var g=scene.instantiate();root.add_child(g);g.set_physics_process(false)
 for dims in [Vector2i(1280,720),Vector2i(1152,720),Vector2i(1200,540),Vector2i(960,720)]:
  root.size=dims
  for s in ['Court','Armory','Inventory','Shop','Profile','Settings']:
   g.go(s);await process_frame;await process_frame
   for a in g.buttons:
    assert(Rect2(0,0,1280,720).encloses(a[0]),str(a))
    for b in g.buttons:
     if a!=b:assert(not a[0].intersects(b[0]),str([a,b]))
   assert(g.stage_view.hero.get_bone_count()==16)
  print('PASS clickable regions ',dims)
 g.p.gold=1000;g.p.silver=100;g.p.bag[4]=10
 for n in [1,2,6,9,10,11,12,13,7,8]:
  g.go('Shop');g.selected=n;g.menu_action('buy');g.go('Armory');g.selected=n;g.menu_action('equip');assert(g.equipped(n));await process_frame
  if n not in [1,7,8]:assert(g.stage_view.hero.gear[n][0].visible)
 for s in ['Armory','Court','Inventory','Profile']:
  g.go(s);await process_frame;assert(g.p.blade==8 and g.stage_view.hero.gear[11][0].visible)
 g.begin(4);await process_frame;await process_frame
 assert(g.stage_view.side.current);var pt=g.stage_view.side.unproject_position(g.stage_view.hero.global_position);print('projection ',pt);assert(pt.distance_to(g.pos-Vector2(g.cam,0))<1.)
 for i in 3:
  g.p.quality=i;await process_frame;await process_frame
  assert(g.stage_view.last_quality==i)
 for a in g.tracks:a.stop()
 g.queue_free();await process_frame
 var h=scene.instantiate();root.add_child(h);await process_frame;await process_frame
 assert(h.p.blade==8 and h.p.worn.size()==5 and h.p.armor and h.p.aura and h.stage_view.hero.gear[9][0].visible)
 for a in h.tracks:a.stop()
 await create_timer(.25).timeout;print('PASS equipment, save, reload, cameras and detail presets');quit()
