extends RefCounted
const names=['tomb','city','grove','dunes','frost','depths']
var surfaces=[]
var lift_y=390.
var lift_on=false
var collapse=-1.
var broken=false
var pressed=false
var climbing=0.
var motor=0.
var family=0
var lift
var fragile
func add(x,y,w,end,role):
 var item=[float(x),float(y),float(w),float(end),role];surfaces.append(item);return item
func bake(route,n):
 family=n
 for f in route:
  var x=f[0];var w=f[2];var y=f[1]
  if w<800:
   add(x,y,w,y,'gallery' if x!=1420 else 'vault');continue
  var last=0.;var height=0.
  var points=[[.14,0],[.21,-12],[.31,0],[.61,0],[.74,8],[.86,0],[1.,0]]
  if x==0:points=[[.30,0],[.37,-12],[.44,0],[1.,0]]
  if x==2200:points=[[.48,0],[.62,-14],[.74,0],[1.,0]]
  if x==3408:points=[[.08,0],[.14,-8],[.24,0],[1.,0]]
  for point in points:
   add(x+w*last,y+height,w*(point[0]-last),y+point[1],'road');last=point[0];height=point[1]
 lift=add(2510,390,142,390,'lift');fragile=add(2658,298,128,298,'fragile')
func top(f,x):return lerpf(f[1],f[3],clampf((x-f[0])/f[2],0.,1.))
func carry(g,dt):
 var foot=g.pos;var on= g.grounded and g.vel.y>=0
 if on and absf(foot.x-2350)<40 and absf(foot.y-550)<3:pressed=true
 if lift_on:
  motor+=dt;var next=329.+61.*cos(motor*1.9)
  if (on and absf(foot.y-lift_y)<1 or g.ledge and absf(foot.y-lift_y-132)<1) and absf(foot.x-2581.)<90:g.pos.y+=next-lift_y
  if (g.ledge or g.pull>0) and absf(g.lip.x-2581)<76:g.lip.y=next
  lift_y=next;lift[1]=next;lift[3]=next
 if collapse<0 and on and absf(foot.y-298)<1 and absf(foot.x-2722)<70:collapse=0.
 if collapse>=0:
  collapse+=dt
  if collapse>4.:collapse=-1.
func floor_contact(g,old):
 var result=null;var best=1e6
 for f in surfaces:
  if f[4]=='fragile' and collapse>.53:continue
  var left=f[0];var right=f[0]+f[2];var x=g.pos.x
  if x<left-9 or x>right+9:continue
  var y=top(f,x);var margin=0. if f[4]=='road' and (x<left or x>right) else 1.5
  if margin==0 and x>10 and x<4472 and absf(f[1]-f[3])>0:continue
  var follow=absf(old.y-top(f,old.x))<.15 and g.vel.y<18
  if g.vel.y>=0 and ((old.y<=y+.12 and g.pos.y>=y) or follow) and y<best:result=f;best=y
 return result
