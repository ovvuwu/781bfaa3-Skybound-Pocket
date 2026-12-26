extends SceneTree
var g
var video=false
var frame=0
func _initialize():call_deferred('run')
func advance(ticks,dir=0):
 g.fingers.clear()
 if dir:g.fingers[0]='right' if dir>0 else 'left'
 for j in ticks:
  g._physics_process(1./120.);frame+=1
  if video and frame%4==0:
   await process_frame;await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_jpg('../service8/%04d.jpg'%int(frame/4),.93)
 print(frame,' ',g.pos,' ',g.here,' ',g.land.lift_y,' ',g.land.broken)
func run():
 if not OS.has_environment('TFC_ISOLATED_TEST'):quit(2);return
 video='film' in OS.get_cmdline_user_args()
 g=load('res://SCENES/Empire.tscn').instantiate();root.add_child(g);g.set_physics_process(false);g.p.checkpoint=0;g.begin(0,true);g.until=0
 await advance(14,1);await advance(13,-1);await advance(24);assert(g.here=='ladder');g.action('use');await advance(99)
 await advance(14,1);await advance(21);assert(g.here=='lever');g.action('use');await advance(27);g.jump();await advance(75,1);await advance(60);assert(absf(g.pos.y-g.land.lift_y)<1.)
 await advance(68);g.jump();await advance(79,1);await advance(35);await advance(16,1);await advance(52);assert(g.grounded and g.pos.y==384);g.press('hit');await advance(78);assert(g.land.broken)
 await advance(90,1);await advance(21);assert(g.here=='cache');g.action('use');await advance(42);assert(0 in g.p.caches)
 for track in g.tracks:track.stop()
 await create_timer(.32).timeout;print('PASS hands-off checkpoint to treasure');quit()
