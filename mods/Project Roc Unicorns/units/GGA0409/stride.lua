-- World-space planted targets, rendered by native hierarchical bone manipulators.
local function add(a,b) return {a[1]+b[1],a[2]+b[2],a[3]+b[3]} end
local function sub(a,b) return {a[1]-b[1],a[2]-b[2],a[3]-b[3]} end
local function mul(a,s) return {a[1]*s,a[2]*s,a[3]*s} end
local function dot(a,b) return a[1]*b[1]+a[2]*b[2]+a[3]*b[3] end
local function cross(a,b) return {a[2]*b[3]-a[3]*b[2],a[3]*b[1]-a[1]*b[3],a[1]*b[2]-a[2]*b[1]} end
local function length(a) return math.sqrt(dot(a,a)) end
local function norm(a) return mul(a,1/math.max(0.000001,length(a))) end
local function clamp(x,a,b) return math.max(a,math.min(b,x)) end
local function smooth(t) return t*t*t*(10+t*(-15+6*t)) end
local function qmul(a,b)
 return {a[4]*b[1]+a[1]*b[4]+a[2]*b[3]-a[3]*b[2],a[4]*b[2]-a[1]*b[3]+a[2]*b[4]+a[3]*b[1],a[4]*b[3]+a[1]*b[2]-a[2]*b[1]+a[3]*b[4],a[4]*b[4]-a[1]*b[1]-a[2]*b[2]-a[3]*b[3]}
end
local function rotate(q,v)
 local t=mul(cross({q[1],q[2],q[3]},v),2)
 return add(v,add(mul(t,q[4]),cross({q[1],q[2],q[3]},t)))
end
local function arc(a,b)
 a=norm(a);b=norm(b);local v=cross(a,b);local w=1+dot(a,b)
 if w<0.00001 then v=norm(cross(a,{0,1,0}));w=0 end
 local l=math.sqrt(dot(v,v)+w*w)
 return {v[1]/l,v[2]/l,v[3]/l,w/l}
end
local function qblend(a,b,t)
 local s=a[1]*b[1]+a[2]*b[2]+a[3]*b[3]+a[4]*b[4]<0 and -1 or 1
 local q={};local l=0
 for j=1,4 do q[j]=a[j]*(1-t)+b[j]*t*s;l=l+q[j]*q[j] end
 for j=1,4 do q[j]=q[j]/math.sqrt(l) end
 return q
end
local function horizontalOrientation(unit)
 local q=unit:GetOrientation()
 local f=rotate(q,{0,0,1})
 local h=math.atan2(f[1],f[3])
 return {0,math.sin(h/2),0,math.cos(h/2)}
end
local function ground(p,height)
 return {p[1],GetTerrainHeight(p[1],p[3])+height,p[3]}
end

-- Solve the original two link lengths without moving the planted ankle.
function Solve(hip,ankle,pole,l1,l2)
 local delta=sub(ankle,hip);local distance=length(delta);local dir=norm(delta)
 local d=clamp(distance,math.abs(l1-l2)+.00001,l1+l2-.00001)
 local a=(l1*l1-l2*l2+d*d)/(2*d)
 local perpendicular=norm(sub(pole,mul(dir,dot(pole,dir))))
 local knee=add(hip,add(mul(dir,a),mul(perpendicular,math.sqrt(math.max(0,l1*l1-a*a)))))
 return knee,math.max(0,distance-(l1+l2))
end

local function inverse(q) return {-q[1],-q[2],-q[3],q[4]} end
local function euler(q)
 local x,y,z,w=q[1],q[2],q[3],q[4]
 return {math.atan2(2*(w*x+y*z),1-2*(x*x+y*y))*180/math.pi,
 math.asin(clamp(2*(w*y-z*x),-1,1))*180/math.pi,
 math.atan2(2*(w*z+x*y),1-2*(y*y+z*z))*180/math.pi}
end
local function poseBone(unit,bone,orientation,dt)
 local g=unit.Gait;local rig=g.rig[bone];local angles=euler(orientation)
 if not rig then
  rig={};g.rig[bone]=rig
  for i,axis in ipairs({'x','y','z'}) do
   local node=i==1 and bone or bone..'_Gait'..axis
   local m=CreateRotator(unit,node,axis,0,0,0,0)
   m:SetPrecedence(40)
   unit.Trash:Add(m);rig[i]=m
  end
 end
 for i=1,3 do
  local m=rig[i];local current=m:GetCurrentAngle()
  -- FA uses Lua 5.0: arithmetic modulo syntax is unsupported.
  local delta=angles[i]-current
  local difference=delta-360*math.floor((delta+180)/360)
  local target=current+difference
  if dt==0 then m:SetCurrentAngle(target) else
   m:SetSpeed(math.max(.01,math.min(720,math.abs(difference)/.10)))
   m:SetGoal(target)
  end
 end
end
local function yaw(a) return {0,math.sin(a*.5),0,math.cos(a*.5)} end
-- Foot targets are ankle centres. The sole stays one joint height below.
local ankleHeight=.53025
local function terrain(p)
 return ground(p,ankleHeight)
end
local function stridePoint(origin,q,leg)
 return terrain(add(origin,rotate(q,leg.rest)))
end
local function mix(a,b,t) return add(a,mul(sub(b,a),t)) end
function Initialize(u)
 local p=u:GetPosition(0)
 local q=horizontalOrientation(u)
 local g={rig={},last={p[1],p[2],p[3]},lastQ=q,phase=0,amplitude=0,group=1,remaining=0}
 u.Gait=g
 g.legs={
  {name='FrontL',group=2,hip={-1.665299964,2.614500010,0.687749970},upper={-0.737762797,-0.073499930,1.053634304},lower={0.249935961,-0.761250025,-0.356945461},shin={-0.183687866,-1.249500060,0.262333524},rest={-2.336814666,0.530249995,1.646772337}},
  {name='FrontR',group=1,hip={1.665299964,2.614500010,0.687749970},upper={0.737762797,-0.073499930,1.053634304},lower={-0.249935961,-0.761250025,-0.356945461},shin={0.183687866,-1.249500060,0.262333524},rest={2.336814666,0.530249995,1.646772337}},
  {name='RearL',group=1,hip={-1.665299964,2.614500010,-0.687749970},upper={-0.643124950,-0.073499930,-1.113925195},lower={0.217874980,-0.761250025,0.377370536},shin={-0.160124910,-1.249500060,-0.277344632},rest={-2.250674844,0.530249995,-1.701649261}},
  {name='RearR',group=2,hip={1.665299964,2.614500010,-0.687749970},upper={0.643124950,-0.073499930,-1.113925195},lower={-0.217874980,-0.761250025,0.377370536},shin={0.160124910,-1.249500060,-0.277344632},rest={2.250674844,0.530249995,-1.701649261}},
 }
 for _,leg in ipairs(g.legs) do
  leg.foot=stridePoint(g.last,q,leg)
  leg.orientation=q
  leg.l1=length(leg.upper)
  leg.l2=length(leg.lower)
  leg.l3=length(leg.shin)
 end
 g.slide=CreateSlider(u,'Sway')
 g.slide:SetWorldUnits(true)
 u.Trash:Add(g.slide)
 g.roll=CreateRotator(u,'Body','z',0,0,0,0)
 u.Trash:Add(g.roll)
 Update(u)
end

local function contact(u,leg)
 local p=add(leg.foot,rotate(leg.orientation,{0,0,.123375}))
 local y=GetTerrainHeight(p[1],p[3])
 local h=2*math.atan2(leg.orientation[2],leg.orientation[4])
 DamageArea(u,{p[1],y,p[3]},1,3500,'ExperimentalFootfall',false)
 if GetSurfaceHeight(p[1],p[3])<=y+.05 then
  CreateDecal({p[1],y,p[3]},h,'/mods/Project Roc Unicorns/units/GGA0409/sole.dds','','Albedo',.704,1.408,130,12,u.Army)
 end
end

function Update(u)
 local g=u.Gait
 local p=u:GetPosition(0)
 local origin={p[1],p[2],p[3]}
 local q=horizontalOrientation(u)
 local delta=sub(origin,g.last)
 delta[2]=0
 local turn=qmul(inverse(g.lastQ),q)
 local angle=2*math.atan2(turn[2],turn[4])
 angle=angle-2*math.pi*math.floor((angle+math.pi)/(2*math.pi))
 local distance=length(delta)
 local travel=distance+math.abs(angle)*2.85
 local turning=math.abs(angle)*2.85/math.max(.0001,travel)
 g.last=origin;g.lastQ=q
 if travel>1.3 then
  for _,leg in ipairs(g.legs) do
   leg.foot=stridePoint(origin,q,leg);leg.orientation=q;leg.swing=nil
  end
  travel=0;distance=0;delta={0,0,0};angle=0;g.remaining=0
 end
 local moving=travel>.0005
 local sounded=false
 local abrupt=moving and g.prevDelta and (length(sub(delta,g.prevDelta))+math.abs(angle-g.prevAngle)*2.85>.115)
 g.prevDelta=delta;g.prevAngle=angle
 if abrupt then
  g.starting=false
  g.remaining=0
  local urgent,score=1,-1
  for _,leg in ipairs(g.legs) do
   local hp=add(add(origin,delta),rotate(qmul(q,yaw(angle)),leg.hip))
   local reach=length(sub(leg.foot,hp))
   if not leg.swing and reach>score then score=reach;urgent=leg.group end
  end
  g.group=urgent
 end
 if not moving and g.sleep then return end
 g.sleep=false
 local span=clamp(travel*8,.28,.83538-.14*turning)
 local advance=travel/span
 -- One diagonal carries the chassis while the other clears the ground.
 -- A landing is a world coordinate, retained until the next lift.
 local busy=false
 for _,leg in ipairs(g.legs) do
  if leg.swing then
   busy=true
   if abrupt then leg.swing.redirect=true end
  end
 end
 if moving and not busy and g.remaining<=.00001 then
  for _,leg in ipairs(g.legs) do
   if leg.group==g.group and not leg.swing then
    leg.swing={start=leg.foot,rotation=leg.orientation,t=0,first=not g.starting}
   end
  end
  g.group=3-g.group
  g.remaining=g.starting and 1 or .5
  g.starting=true
 end
 local active=false
 for _,leg in ipairs(g.legs) do
  local swing=leg.swing
  if swing then
   local rate=math.max(advance,.065)*(swing.first and 2 or 1)
   if swing.redirect then rate=math.max(rate,.38) end
   if not moving then rate=.17 end
   swing.t=math.min(1,swing.t+rate+.000001)
   local t=swing.t
   local ahead=(.5+(1-t)*(swing.first and .5 or 1))*math.min(1,advance/.065)
   local predict=ahead/math.max(.001,advance)
   local landingQ=qmul(q,yaw(angle*predict))
   local target=stridePoint(add(origin,mul(delta,predict)),landingQ,leg)
   if abrupt then swing.target=nil end
   if not swing.target then swing.target=target;swing.goalQ=landingQ end
   -- Limit changes to the projected landing point under braking.
   local shift=sub(target,swing.target)
   swing.target=terrain(add(swing.target,mul(shift,math.min(1,.125/math.max(.0001,length(shift))))))
   swing.goalQ=qblend(swing.goalQ,landingQ,.42)
   local t1=smooth(t)
   local foot=mix(swing.start,swing.target,t1)
   local lift=clamp(.15+.14*length(sub(swing.target,swing.start)),.16,.39)
   foot[2]=math.max(foot[2],GetTerrainHeight(foot[1],foot[3])+ankleHeight)+lift*16*t*t*(1-t)*(1-t)
   leg.foot=foot
   leg.orientation=qblend(swing.rotation,swing.goalQ,t1)
   if t>=1 then
    leg.foot=swing.target
    leg.orientation=swing.goalQ
    leg.swing=nil
    contact(u,leg)
    if not sounded then
     u:PlayUnitSound(leg.group==1 and 'BvaalStepA' or 'BvaalStepB')
     sounded=true
    end
   else active=true end
  end
 end
 g.remaining=g.remaining-advance
 if g.remaining<=.00001 then g.remaining=0 end
 if not moving and not active then g.remaining=0;g.starting=false end
 g.phase=g.phase+advance*math.pi
 local intensity=moving and math.min(1,travel*7) or 0
 g.amplitude=g.amplitude+clamp(intensity-g.amplitude,-.20,.16)
 local sway=math.sin(g.phase)*g.amplitude
 local roll=sway*.022
 local shift={sway*.055,-g.amplitude*(.063+.034*math.cos(2*g.phase)),0}
 -- The weapon and upper frame follow Body. Feet retain their world heading.
 local rq={0,0,math.sin(roll*.5),math.cos(roll*.5)}
 local bodyQ=qmul(q,rq)
 local deg=roll*180/math.pi
 g.roll:SetSpeed(math.max(.01,math.abs(deg-g.roll:GetCurrentAngle())*10))
 g.roll:SetGoal(deg)
 g.slide:SetSpeed(math.max(.01,10*length(sub(shift,g.shift or {0,0,0}))))
 g.slide:SetGoal(shift[1],shift[2],0)
 g.shift=shift
 local body=add(origin,rotate(q,shift))
 local inv=inverse(bodyQ)
 for _,leg in ipairs(g.legs) do
  local tip=sub(rotate(inv,sub(leg.foot,body)),leg.hip)
  -- Swing the hinge plane towards the planted foot. Keep the shin straight.
  local dx,dz=tip[1],tip[3]
  local dist=math.sqrt(dx*dx+dz*dz)
  local base=math.atan2(leg.shin[1],leg.shin[3])
  local plane=yaw(math.atan2(dx,dz)-base)
  local shin=rotate(plane,leg.shin)
  local joint=sub(tip,shin)
  local lo=math.abs(leg.l1-leg.l2)+.002
  local hi=leg.l1+leg.l2-.002
  local span=length(joint)
  if span<lo or span>hi then
   -- Steep slopes and tucked steps: incline the shin before stretching a link.
   local reach=clamp(span,lo,hi)
   local horizontal=norm({dx,0,dz})
   joint=Solve({0,0,0},tip,horizontal,reach,leg.l3)
   shin=sub(tip,joint)
  end
  local knee=Solve({0,0,0},joint,{0,1,0},leg.l1,leg.l2)
  local hq=qmul(arc(rotate(plane,leg.upper),knee),plane)
  local kq=qmul(arc(rotate(plane,leg.lower),sub(joint,knee)),plane)
  local sq=qmul(arc(rotate(plane,leg.shin),shin),plane)
  local dt=g.ready and .1 or 0
  poseBone(u,leg.name..'Hip',hq,dt)
  poseBone(u,leg.name..'OuterKnee',qmul(inverse(hq),kq),dt)
  poseBone(u,leg.name..'InnerKnee',qmul(inverse(kq),sq),dt)
  poseBone(u,leg.name..'Ankle',qmul(inverse(sq),qmul(inv,leg.orientation)),dt)
 end
 g.ready=true
 g.sleep=not moving and not active and g.amplitude==0
end
