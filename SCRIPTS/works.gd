extends Node3D
var lift
var crumb
var chest
var lid
var lever
var plate
var shutter
var crate
var kit
var b
var skin
var family
func at(x,y,z=-.6):return Vector3(x/64.,(360.-y)/64.,z)
func add(p,sz,key='wall',angle=0.):kit.piece(b,p,sz,angle,skin+key if key in ['deck','road','wall','fracture'] else key)
func part(parent,p,sz,key):return kit.block(parent,p,sz,key)
func group(p):
 var n=Node3D.new();add_child(n);n.position=p;return n
func statue(p,h,ruined):
 add(p+Vector3.UP*.24,Vector3(1.64,.48,1.64),'fracture')
 for j in 8:
  var angle=TAU*j/8.;var r=.38*h;var pt=p+Vector3(cos(angle)*r,1.32*h,sin(angle)*r)
  add(pt,Vector3(.31,1.8*h,.34),'wall',.084*cos(angle))
 add(p+Vector3.UP*2.52*h,Vector3(1.08,.9,.67)*h,'wall')
 for d in [-1,1]:
  if ruined and d<0:continue
  add(p+Vector3(.65*d,2.42,0)*h,Vector3(.36,1.21,.52)*h,'fracture',.19*d)
  add(p+Vector3(.59*d,2.96,.08)*h,Vector3(.64,.28,.76)*h,'wall',-.16*d)
 if not ruined:
  kit.block(self,p+Vector3.UP*3.32*h,Vector3(.53,.82,.73)*h,skin+'wall',true)
  add(p+Vector3(0,3.36,.34)*h,Vector3(.48,.11,.12)*h,'iron')
  add(p+Vector3(.66,1.65,.5)*h,Vector3(.083,3.27,.09)*h,'987653')
func build(s,g,batches):
 kit=s;b=batches;family=g.land.family;skin='region/'+g.land.names[family]+'/'
 landmarks(g)
 for f in g.land.surfaces:
  if g.idx==1:skin='region/city/' if f[0]<1740 else 'region/grove/'
  if f[4] in ['lift','fragile']:continue
  var span=f[2]/64.;var count=ceili(span/.95);var rise=(f[1]-f[3])/64.;var a=atan2(rise,span);var main=f[4]=='road';var wood=not main and (family in [1,2] or f[0]==784);var deep=6. if main else .45
  var p=at(f[0]+f[2]/2.,(f[1]+f[3])/2.,-1.02)
  add(p-Vector3.UP*(deep/2.+.12),Vector3(span,deep,2.16),'wall' if main else ('deck' if wood else 'fracture'))
  for j in count:
   var u=(j+.5)/count-.5;var pt=p+Vector3(span*u,rise*u,0)
   add(pt-Vector3.UP*.117,Vector3(span/count/cos(a)-.006,.232,2.32),'deck' if wood else ('fracture' if j%5==3 else 'road'),a)
   add(pt+Vector3(0,-.29,.99),Vector3(span/count-.017,.19,.34),'wood' if wood else 'wall',a)
  if family==4:
   add(p+Vector3(0,-.033,1.12),Vector3(span,.105,.33),'cedde9',a)
  if not main:
   for d in [-1,1]:
    var q=p+Vector3(d*span*.31,-.65,0)
    add(q,Vector3(.33,.49,2.19),'wood' if wood else 'wall');add(q+Vector3(-d*.21,-.46,-.42),Vector3(.26,1.44,.34),'wood' if wood else 'fracture',-.52*d)
    add(q+Vector3(0,-1.9,-1.06),Vector3(.31 if wood else .58,3.9,.61),'wood' if wood else 'wall')
 for x in [2.,17.,31.,51.,66.]:
  var p=Vector3(x,-3.13,-3.1)
  if family==0:statue(p,1.28 if x==2 else .95,x==17 or x==51)
  for j in 9:
   add(p+Vector3(sin(j*5.3+x)*1.32,.19+.075*cos(j),1.+.47*cos(j*6.8)),Vector3(.13+j*.052,.17+.14*sin(j*4),.31),'fracture',sin(j*x)*.6)
 if family==0:
  for i in 3:
   var q=Vector3(5.+i*23.,-3.2,-7.3)
   for j in 11:add(q+Vector3(j*.53,.15*j,0),Vector3(.56,.3,2.2),'road')
   for j in 16:
    var a=(j+.5)*PI/16.;add(q+Vector3(2.6+cos(a)*4.6,4.+sin(a)*4.6,0),Vector3(.61,.925,2.1),'wall',a)
 # East service gallery. Draw and interaction coordinates share the same lane.
 for d in [-1,1]:add(at(2290+15*d,449,-.46),Vector3(.08,3.3,.08),'wood')
 for i in 11:add(at(2290,540-i*19,-.42),Vector3(.54,.066,.09),'wood')
 add(at(2290,356),Vector3(1.95,.28,1.17),'deck')
 plate=part(self,at(2350,550,.08),Vector3(1.22,.11,.19),'b49a69')
 shutter=group(at(2401,346,-.14))
 for i in 4:part(shutter,Vector3(i*.086,.96,0),Vector3(.044,1.92,.38),'iron')
 add(at(2374,320),Vector3(.34,.81,.29),'iron');lever=part(self,at(2374,296),Vector3(.105,.84,.14),'b49a69')
 lift=group(at(2581,390));crumb=group(at(2722,298))
 part(lift,Vector3.DOWN*.12,Vector3(142/64.,.24,1.49),skin+'deck');part(crumb,Vector3.DOWN*.13,Vector3(2.,.26,1.64),skin+'fracture')
 for d in [-1,1]:
  part(lift,Vector3(d*.97,2.98,-.36),Vector3(.055,6.,.055),'iron');part(lift,Vector3(d*.97,0,0),Vector3(.1,.38,1.58),'987653')
 crate=group(at(2865,384,-.12));part(crate,Vector3.UP*.42,Vector3(.76,.84,.65),skin+'deck')
 for d in [-1,1]:part(crate,Vector3(0,.42,.35),Vector3(.09,1.,.07),'wood').rotation.z=d*.75
 chest=group(at(3120,384,-.32));part(chest,Vector3.UP*.22,Vector3(.98,.44,.55),'wood');lid=part(chest,Vector3.UP*.52,Vector3(1.04,.18,.58),'987653')
 for d in [-1,1]:part(chest,Vector3(.36*d,.23,.285),Vector3(.071,.46,.04),'b49a69')
 b={};kit=null
func tick(g):
 for plant in fronds:plant.rotation.z=sin(plant.position.x+g.world_time*1.37)*.093
 for chain in sways:chain.rotation.z=.052*sin(g.world_time*1.62+chain.position.x)
 for pool in water:
  pool.position.y=-3.63+.09*sin(pool.position.x+g.world_time*1.83);pool.rotation.x=sin(g.world_time+pool.position.x)*.027
 var l=g.land;lift.position.y=(360.-l.lift_y)/64.;crumb.visible=l.collapse<.53;crumb.rotation.z=sin(l.collapse*60.)*.045 if l.collapse>0 else 0.
 shutter.position.y=.219+(2.05 if l.pressed else 0.);plate.position.y=-2.998 if l.pressed else -2.92;lever.rotation.z=.68 if l.lift_on else -.68
 crate.visible=not l.broken;lid.rotation.x=-1.15 if g.idx in g.p.caches else 0.

var fronds=[]
var water=[]
var sways=[]
func branch(p,angle,length,width,key):
 var delta=Vector3(-sin(angle),cos(angle),0)*length
 add(p+delta*.5,Vector3(width,length,width*.9),key,angle);return p+delta
func forest(x,height):
 var foot=Vector3(x,-3.4,-5.7);var lean=.16*sin(x)
 var fork=branch(foot,lean,height*.57,1.32,'deck')
 branch(fork,-lean*2,height*.66,.91,'deck')
 for d in [-1,1]:
  var bend=branch(fork,d*.87,height*.32,.55,'deck');branch(bend,d*.48,2.72,.30,'deck')
  var root=branch(foot+Vector3.UP*1.22,d*1.93,1.83,.46,'deck');branch(root,d*2.33,1.47,.28,'deck')
  for i in 7:
   var clump=bend+Vector3(d*(i*.46-1.42),1.27+.48*cos(i*4),.42*sin(i))
   kit.block(self,clump,Vector3(1.3,1.4+.41*sin(i*3),2.49),['293930','3a4a36','465235'][i%3],true)
   if i%3==0:
    var drape=group(clump);fronds.append(drape)
    for j in 4:part(drape,Vector3(j*.106,-.68-j*.19,.33),Vector3(.073,1.66+j*.43,.08),'52613c')
func landmarks(g):
 var id=g.idx
 if id==0:
  for x in [8.,37.,62.]:
   var chain=group(Vector3(x,6.,-2.5));sways.append(chain)
   for i in 12:part(chain,Vector3(0,-.24*i,0),Vector3(.13 if i%2 else .06,.27,.085),'iron')
   part(chain,Vector3(0,-3.,0),Vector3(.46,.48,.5),'987653')
 if id==1:
  for x in [1.,13.,22.]:
   var p=Vector3(x,-3.3,-6.5);statue(p,1.17,true)
   for j in 4:
    var v=p+Vector3(j*1.71,0,-1.);var h=2.2+1.78*absf(sin(j+x))
    add(v+Vector3.UP*h,Vector3(1.61,2*h,2.2),'fracture');add(v+Vector3(0,h+.48,1.11),Vector3(.81,1.46,.16),'iron')
   add(p+Vector3(2.43,2.9,.18),Vector3(5.91,.29,1.89),'deck',.107)
  skin='region/grove/'
  for x in [29.,34.,43.,49.,56.,64.,69.]:forest(x,8.+sin(x))
  statue(Vector3(54.,-3.,-3.7),1.35,false);skin='region/city/'
 if id==2:
  for x in [1.,15.,26.,49.,62.]:
   var v=Vector3(x,-4.,-8.)
   kit.block(self,v+Vector3.UP*4.3,Vector3(3.61,8.6,4.38),skin+'wall',true)
   for d in [-1,1]:
    add(v+Vector3(d*1.4,8.87,0),Vector3(.67,1.21,1.21),'fracture');add(v+Vector3(d*1.4,9.54,0),Vector3(.86,.2,1.4),'d9e5f0')
   for j in 11:
    var h=.45+absf(sin(j*4+x))*2.12
    kit.block(self,v+Vector3(j*.32-1.65,8.41-h*.5,1.94),Vector3(.34,h,.014),'85a9c4',true)
  statue(Vector3(37.,-3.,-4.),1.48,false)
 if id==4:
  for x in [1.,21.,45.,60.]:
   var v=Vector3(x,-3.4,-6.);var h=6.+sin(x)
   kit.block(self,v+Vector3.UP*h*.5,Vector3(1.82,h,3.68),skin+'wall',true)
   for j in 4:add(v+Vector3(0,h-j*.27,0),Vector3(2.9-j*.2,.22,2.61),'fracture')
   for j in 9:add(v+Vector3(1.6+j*.39,.94-.13*j,.5),Vector3(.45,.28,1.72),'road')
  var well=Vector3(36.,-2.7,-3.15)
  kit.block(self,well,Vector3(2.1,1.1,2.2),skin+'wall',true)
  for d in [-1,1]:add(well+Vector3(d*.93,1.5,0),Vector3(.16,2.6,.16),'deck')
  add(well+Vector3.UP*2.74,Vector3(2.36,.22,.3),'wood');add(well+Vector3.UP*1.62,Vector3(.043,2.05,.04),'987653')
 if id in [3,5]:
  for j in 8:
   var p=Vector3(4+j*9.,-3.6,-4.);var pool=kit.block(self,p,Vector3(8.97,.22,5.2),'2c565c');water.append(pool)
   for i in 4:add(p+Vector3(2.12*i-3,1.73,-3.),Vector3(.53,4.5,.71),'iron')
   add(p+Vector3(0,3.81,-3.),Vector3(9,.4,1.03),'fracture')
   for k in 4:
    var glint=part(pool,Vector3(-3.3+2*k,.118,.34*cos(j+k)),Vector3(.89,.025,.093),'829899')
    glint.rotation.y=.09*k
 if id==5:
  for x in [5.,25.,39.,52.,62.]:statue(Vector3(x,-3.,-5.),1.86,x==25.)
