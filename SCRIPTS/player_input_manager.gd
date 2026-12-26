extends 'res://SCRIPTS/combat.gd'
# Logical viewport coordinates. Layout values are never raw device pixels.
# 8-unit grid, mirrored by the existing accessibility preference.
const layout={'stick':Vector3(162,572,94),'hit':Vector3(1040,596,64),'jump':Vector3(1152,472,50),'dodge':Vector3(1184,604,50),'guard':Vector3(989,453,44),'use':Vector3(888,554,46),'tonic':Vector3(321,606,42)}
var pending={}
var heal_alpha=0.
var from_pause=false
const names={'hit':'Attack','heavy':'Heavy','guard':'Defend','use':'Use','jump':'Jump','slide':'Slide','dodge':'Dodge','rise':'Rise','spin':'Spin','tonic':'Heal','stick':'Joystick'}
const priority=['use','guard','dodge','slide','jump','heavy','hit','rise','spin','tonic']
var events=[]
var stick_origin=Vector2.ZERO
var knob=Vector2.ZERO
var context_alpha=0.
var edit_id=-666
var edit_key='hit'
var offset_touch=Vector2.ZERO
var old_pos=Vector3.ZERO
var bounds=Rect2(26,188,1228,510)
var down_time=0.
var down_used=false
var last_run=0.

var fading_label=''
var context_label=''
func _ready():
 super._ready();init_layout();update_bounds();get_viewport().size_changed.connect(update_bounds)
func update_bounds():
 bounds=Rect2(26,188,1228,510)
 if OS.has_feature('mobile'):
  var area=DisplayServer.get_display_safe_area();var tr=get_viewport().get_screen_transform().affine_inverse()
  var safe=Rect2(tr*Vector2(area.position),tr*Vector2(area.size)-tr.origin).grow(-8)
  if safe.size.x>900 and safe.size.y>460:bounds=bounds.intersection(safe)
func init_layout():
 if not p.controls.has('pads'):
  p.controls={'pads':layout.duplicate(),'preset':'Default','vibe':false,'float':false,'opacity':.73,'sens':1.,'dead':.17,'run':.78,'tol':10,'buffer':.30,'separate':false,'revision':8}
 elif not p.controls.has('revision'):
  p.controls.revision=4;p.controls.separate=false;p.controls.legacy=p.controls.pads;p.controls.pads=layout.duplicate();p.controls.preset='Default'
 if p.controls.revision<8:
  if p.controls.preset!='Custom':
   p.controls.pads=layout.duplicate()
   if p.controls.preset=='Combat':p.controls.pads.hit.z=75;p.controls.pads.guard.z=46
  p.controls.revision=8
func clear_input():
 pending.clear();fingers.clear();analog=Vector2.ZERO;knob=Vector2.ZERO;events.clear();down_time=0;down_used=false;last_run=0.;edit_id=-666;buffered=false;chain=0.
func go(s):
 clear_input();super.go(s)
func pad_data(k):
 var z=p.controls.pads[k];var r=z.z+(4 if p.large else 0)
 var pt=Vector2(1280-z.x if p.swap else z.x,z.y)
 pt=pt.clamp(bounds.position+Vector2.ONE*r,bounds.end-Vector2.ONE*r)
 return Vector3(pt.x,pt.y,r)
func center(k):
 var z=pad_data(k);return Vector2(z.x,z.y)
func crowded(k):
 for other in layout:
  if k!=other and center(k).distance_to(center(other))<pad_data(k).z+pad_data(other).z+2:return true
 return false
func visible_pad(k):
 if page=='Controls':return true
 if k=='use':return context_label!=''
 if k=='guard':return p.controls.separate
 if k=='tonic':return p.bag[3]>0 and hp<100 and hp>0
 return true
func pick(pt):
 var best='';var distance=INF
 for k in layout:
  if not visible_pad(k):continue
  var d=pt.distance_to(center(k))-pad_data(k).z
  if d<distance and d<=p.controls.tol:best=k;distance=d
 return best
func move_stick(pt):
 knob=((pt-stick_origin)/pad_data('stick').z).limit_length(1.)
 var amount=clampf((absf(knob.x)-p.controls.dead)*p.controls.sens/(1.-p.controls.dead),0,1)
 analog=Vector2(sign(knob.x)*amount,knob.y)
func release_id(id,tap=false):
 if pending.has(id):
  if tap and dead<=0 and stun<=0:events.append(pending[id].key)
  pending.erase(id)
 var k=fingers.get(id,'')
 fingers.erase(id)
 if k=='stick':analog=Vector2.ZERO;knob=Vector2.ZERO;down_time=0;down_used=false
 if id==edit_id:
  if crowded(edit_key):p.controls.pads[edit_key]=old_pos;toast('Keep controls separate')
  else:p.controls.preset='Custom';save()
  edit_id=-666
func pointer(id,pt,down,drag=false):
 if drag:
  if id==edit_id:
   var v=pt-offset_touch
   p.controls.pads[edit_key]=Vector3(1280-v.x if p.swap else v.x,v.y,old_pos.z)
   var fixed=center(edit_key);p.controls.pads[edit_key]=Vector3(1280-fixed.x if p.swap else fixed.x,fixed.y,old_pos.z)
  elif fingers.get(id)=='stick':move_stick(pt)
  elif pending.has(id) and pending[id].key=='hit':
   var delta=pt-pending[id].pt
   if delta.y< -46 or absf(delta.x)>46:
    events.append('rise' if delta.y< -absf(delta.x) else 'spin');pending.erase(id)
  return
 if not down:release_id(id,true);return
 release_id(id)
 for a in buttons:
  if a[0].has_point(pt):
   pressed_key=a[1];press_time=t
   if page=='Controls':edit(a[1])
   else:call('action',a[1])
   return
 if page not in ['Controls','Field']:return
 var k=pick(pt)
 if page=='Controls':
  if k!='' and edit_id==-666:edit_key=k;edit_id=id;old_pos=p.controls.pads[k];offset_touch=pt-center(k)
  return
 if p.controls.float and k=='' and pt.y>265 and ((pt.x<525 and not p.swap) or (pt.x>755 and p.swap)):k='stick'
 if k=='stick':
  if holding('stick'):return
  fingers[id]=k;stick_origin=center(k)
  if p.controls.float:stick_origin=pt
  move_stick(pt)
 elif (k=='hit' and grounded and atk<0 and chain<=0 and not defending()) or (k=='dodge' and not p.controls.separate):
  if available(k) and not holding(k):
   fingers[id]=k;pending[id]={'key':k,'pt':pt,'age':0.}
 elif k!='':queue_key(id,k)
func queue_key(id,k):
 if fingers.has(id):return
 fingers[id]=k
 if k in priority:events.append(k)
func routine(dt):
 if context_label!='':fading_label=context_label
 context_alpha=move_toward(context_alpha,1. if context_label!='' else 0.,dt*9.)
 var down=analog.y>.69 or holding('down')
 if absf(axis_x())>=p.controls.run and grounded and absf(vel.x)>245:last_run=.18
 else:last_run-=dt
 if not down:down_time=0;down_used=false
 elif ledge:
  ledge=false;vel.y=110;drop_lock=.32;down_used=true
 elif grounded and last_run>0 and not down_used:
  down_time+=dt
  if down_time>=.09:events.append('slide');down_used=true
 heal_alpha=move_toward(heal_alpha,1. if visible_pad('tonic') else 0.,dt*9.)
 for id in pending.keys():
  var a=pending[id];a.age+=dt
  if dead>0 or stun>0 or 'use' in events:pending.erase(id);continue
  if a.key=='hit' and ('jump' in events or not grounded):events.append('hit');pending.erase(id)
  elif a.age>=(.28 if a.key=='hit' else .18):
   if a.key=='hit':events.append('heavy')
   else:fingers[id]='guard';events.append('guard')
   pending.erase(id)
 var batch=events.duplicate();events.clear()
 if dead>0 or stun>0:return
 if batch.count('jump')>1:events.append('jump')
 if pull>0 or self.land.climbing>0:return
 if 'use' in batch and context_label!='' and not ledge and slide<=0:
  if atk!=1:
   cancel();buzz(16);call('action','use');return
 if 'guard' in batch and holding('guard') and grounded and slide<=0:
  if can_cut():atk=-1;buffered=false;stage=0;chain=0.
  if atk<0:fx(4);return
 for k in priority:
  if k not in batch or k in ['use','guard']:continue
  if not available(k):continue
  press(k)
  if k=='jump' and not grounded and 'hit' in batch:press('hit')
  return
func available(k):
 if dead>0 or stun>0:return false
 match k:
  'hit':return not ledge and slide<=0 and (atk<0 or (stage in [1,2] and length-elapsed<=minf(p.controls.buffer,length*.68)))
  'jump':return (ledge or jumps<2 or grounded) and slide<=0 and (atk<0 or can_cut())
  'guard':return grounded and slide<=0 and (atk<0 or can_cut())
  'heavy','spin','rise':return grounded and atk<0 and slide<=0 and (k!='heavy' or not defending())
  'dodge','slide':return grounded and slide<=0 and recovery<=0 and (atk<0 or can_cut())
  'tonic':return hp<100
  'use':return context_label!='' and not ledge and slide<=0 and atk!=1
 return not ledge
func draw_pads():
 var editing=page=='Controls'
 for k in layout:
  if not visible_pad(k) and not (k=='use' and context_alpha>0 or k=='tonic' and heal_alpha>0):continue
  var v=center(k);var r=pad_data(k).z;var lit=edit_key==k if editing else (holding(k) or pulse_pad.get(k,0)>t)
  var valid=editing or available(k);var alpha=p.controls.opacity*(1. if valid or lit else .49)
  if not editing:
   if k=='use':alpha*=context_alpha
   if k=='tonic':alpha*=heal_alpha
   if k=='dodge' and not p.controls.separate and holding('guard'):lit=true
  if k=='stick' and not editing and holding(k):v=stick_origin.clamp(bounds.position+Vector2.ONE*r,bounds.end-Vector2.ONE*r)
  if lit and k!='stick':r*=.94
  var edge=Color('ffd888') if lit else (Color('c4c7d1') if valid else Color('90877d'))
  if lit and k!='stick':v.y+=2.6
  var style='grip' if k=='stick' else ('pressed' if lit else 'cap')
  pic('UI/pad_'+style,Rect2(v-Vector2.ONE*r,Vector2.ONE*r*2),Color(1,1,1,alpha*(.77 if k=='stick' else 1.)))
  if k=='stick':
   var thumb=v+knob*r*.61;var size=r*(.39 if lit else .415);pic('UI/pad_boss',Rect2(thumb-Vector2.ONE*size,Vector2.ONE*size*2),Color(1,1,1,alpha));continue
  if k=='hit':
   for j in 4:
    var d=Vector2.RIGHT.rotated(j*PI*.5);var a=d.rotated(.54);var b=d.rotated(-.54)
    draw_polyline(PackedVector2Array([v+a*r,v+d*r*1.115,v+b*r]),Color(gold,alpha),2.6,true)
   for hold in pending.values():
    if hold.key=='hit':draw_arc(v,r*.74,-PI/2,-PI/2+TAU*minf(1.,hold.age/.28),38,Color(gold,alpha),3.,true)
  if lit:draw_arc(v,r-6,-2.75,.22,28,Color(gold,alpha),3,true)
  var icon='guard' if k=='dodge' and holding('guard') and not p.controls.separate else k
  emblem(icon,Rect2(v-Vector2.ONE*r*.56,Vector2.ONE*r*1.12),Color(1,1,1,alpha))
  if k=='use' and not editing:text(fading_label,v.x-66,v.y-r-9,132,17,Color(ivory,alpha))
func edit(k):
 var c=p.controls
 match k:
  'back':save();go('Settings');return
  'Default','Combat','Reset':
   var prior=p.controls.duplicate(true);p.controls={};init_layout();c=p.controls
   if k!='Reset':
    for prop in prior:
     if prop not in ['pads','preset']:c[prop]=prior[prop]
   else:p.swap=false;p.large=false
   if k=='Combat':c.preset=k;c.pads.hit.z=75;c.pads.guard.z=46
  'Custom':c.preset=k
  'float','vibe','separate':c[k]=not c[k]
  'size+','size-':
   var old=c.pads[edit_key];var v=old;v.z=clampf(v.z+(5 if k=='size+' else -5),34,124 if edit_key=='stick' else 88);c.pads[edit_key]=v
   if crowded(edit_key):c.pads[edit_key]=old;toast('Move the adjacent control first')
   else:c.preset='Custom'
  _:
   var limits={'sens':[.7,1.6,.1],'dead':[.05,.35,.05],'opacity':[.4,1.,.1],'run':[.55,.95,.05],'tol':[0,22,2],'buffer':[.15,.45,.05]}
   if limits.has(k):
    var l=limits[k];c[k]+=l[2]
    if c[k]>l[1]+.001:c[k]=l[0]
 save()
func editor():
 pic(bg(2),Rect2(0,0,1280,720),Color(.26,.23,.21));var c=p.controls
 for i in 5:
  var k=['back','Default','Combat','Custom','Reset'][i];btn('‹ Settings' if i==0 else k,k,18+i*155,12,145,52,c.preset==k,18)
 text(names[edit_key],810,46,180,20,gold);btn('Size -','size-',998,12,120,52);btn('Size +','size+',1128,12,131,52)
 for i in 9:
  var k=['float','vibe','separate','opacity','sens','dead','run','tol','buffer'][i]
  var value=('On' if c[k] else 'Off') if i<3 else ('%.2f'%c[k])
  btn(['Floating','Vibration','Guard pad','Opacity','Sensitivity','Dead zone','Run','Tolerance','Buffer'][i]+' '+value,k,12+i*140,76,135,55,false,16)
 text('Drag to move   /   Tap to resize   /   Hold sword: heavy   /   Hold dodge: guard',140,176,1000,20)
 draw_pads()
