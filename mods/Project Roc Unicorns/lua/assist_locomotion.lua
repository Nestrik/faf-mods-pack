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

-- SCM root offset in world units, expressed in chassis axes.
-- Rotate it with the landing heading. Keep travel and body sway chassis-relative.
local function footOffset(q,point)
 return rotate(q,{point[1]-.5,point[2],point[3]-.5})
end

function Initialize(unit)
 local spec=import('/mods/Project Roc Unicorns/lua/assist_leg_data.lua').Legs
 local q=horizontalOrientation(unit);local origin=unit:GetPosition()
 unit.Gait={legs={},rig={},last={origin[1],origin[2],origin[3]},lastQ=q,time=0,nextGroup=1,active=false,cooldown=0}
 for _,original in ipairs(spec) do
  local d={}
  for key,value in pairs(original) do d[key]=value end
  d.soleHeight=.111042218981
  local desired={d.ankle[1],d.ankle[2],d.ankle[3]}
  -- A slightly flexed stance leaves reach for planted steps in either direction.
  desired[1]=d.hip[1]+(desired[1]-d.hip[1])*1.0
  desired[3]=d.hip[3]+(desired[3]-d.hip[3])*1.0
  local leg={data=d,ideal=desired,foot=ground(add(origin,footOffset(q,desired)),d.soleHeight),orientation=q}
  table.insert(unit.Gait.legs,leg)
 end
 unit.Gait.body=CreateSlider(unit,0)
 unit.Gait.body:SetWorldUnits(true)
 unit.Gait.body:SetGoal(0,0,0)
 unit.Gait.body:SetSpeed(.5)
 unit.Trash:Add(unit.Gait.body)
 Update(unit,0)
 unit:ForkThread(function(u)
  while not u.Dead and not u:BeenDestroyed() do
   WaitTicks(1)
   if not u.Dead then Update(u,.1) end
  end
 end)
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
   m:SetSpeed(math.max(.01,math.min(220,math.abs(difference)/.16)))
   m:SetGoal(target)
  end
 end
end
local function playLanding(unit)
 unit:PlayUnitSound('FootFallGeneric')
end

function Update(unit,dt)
 local g=unit.Gait;if not g then return end
 g.time=g.time+dt
 local landed=false
 for _,leg in ipairs(g.legs) do
  if leg.contactPending then leg.contactPending=false;landed=true end
 end
 if landed then playLanding(unit) end
 local pos=unit:GetPosition()
 local origin={pos[1],pos[2],pos[3]}
 local q=horizontalOrientation(unit)
 local measured=dt>0 and mul(sub(origin,g.last),1/dt) or {0,0,0}
 measured[2]=0
 if length(measured)>3 then measured={0,0,0} end
 local previous=g.velocity or {0,0,0}
 local blend=1-math.exp(-dt*7)
 local velocity=add(mul(previous,1-blend),mul(measured,blend))
 g.velocity=velocity
 -- Angular motion matters even when the centre is stationary.
 local heading=2*math.atan2(q[2],q[4])
 local oldHeading=2*math.atan2(g.lastQ[2],g.lastQ[4])
 local dh=heading-oldHeading
 dh=dh-2*math.pi*math.floor((dh+math.pi)/(2*math.pi))
 local omega=dt>0 and dh/dt or 0
 local travel=length(velocity)+math.abs(omega)*2.61
 local duration=clamp(.65/(1+travel),.2,.46)
 local moving=travel>.04
 -- A stance foot remains in world space until its own swing begins.
 if not g.swing then
  local errors={0,0}
  for _,leg in ipairs(g.legs) do
   local neutral=ground(add(origin,footOffset(q,leg.ideal)),leg.data.soleHeight)
   local delta=sub(neutral,leg.foot);delta[2]=0
   local group=leg.data.group
   errors[group]=math.max(errors[group],length(delta))
  end
  local group=g.nextGroup
  if errors[group]<.06 and errors[3-group]>.06 then group=3-group end
  if errors[group]>(moving and .10 or .035) then
   g.swing={group=group,start=g.time,duration=duration}
   for _,leg in ipairs(g.legs) do
    if leg.data.group==group then
     leg.stepFrom={leg.foot[1],leg.foot[2],leg.foot[3]}
     leg.stepQ=leg.orientation
     -- Lead by one swing; the opposite diagonal remains planted.
     local angle=clamp(omega*(duration+.1),-.95,.95)
     local futureQ=qmul({0,math.sin(angle/2),0,math.cos(angle/2)},q)
     local lead=mul(velocity,duration)
     if length(lead)>.5 then lead=mul(norm(lead),.5) end
     leg.stepTo=ground(add(add(origin,lead),footOffset(futureQ,leg.ideal)),leg.data.soleHeight)
     leg.targetQ=futureQ
    end
   end
  end
 end
 if g.swing then
  local t=clamp((g.time-g.swing.start)/g.swing.duration,0,1)
  local blend=smooth(t)
  for _,leg in ipairs(g.legs) do
   if leg.data.group==g.swing.group then
    leg.foot=add(mul(leg.stepFrom,1-blend),mul(leg.stepTo,blend))
    local lift=math.sin(math.pi*t)
    leg.foot[2]=leg.foot[2]+.18*lift*lift
    leg.orientation=qblend(leg.stepQ,leg.targetQ,blend)
    if t>=1 then leg.foot={leg.stepTo[1],leg.stepTo[2],leg.stepTo[3]} end
    if t>=1 then leg.landed=true end
   end
  end
  if t>=1 then g.nextGroup=3-g.swing.group;g.swing=nil end
 end
 for _,leg in ipairs(g.legs) do
  local d=leg.data
  -- Native bone origin includes the actual interpolated body slider position.
  local p=unit:GetPosition(d.name..'_Hip_link');local hip={p[1],p[2],p[3]}
  local upper=sub(d.knee,d.hip);local lower=sub(d.ankle,d.knee)
  local knee,error=Solve(hip,leg.foot,rotate(q,d.pole),length(upper),length(lower))
  g.maxReachError=math.max(g.maxReachError or 0,error)
  local hq=qmul(arc(rotate(q,upper),sub(knee,hip)),q)
  local kq=qmul(arc(rotate(q,lower),sub(leg.foot,knee)),q)
  poseBone(unit,d.name..'_Hip_link',qmul(inverse(q),hq),dt)
  poseBone(unit,d.name..'_Armored_shin',qmul(inverse(hq),kq),dt)
  poseBone(unit,d.name..'_Clawed_foot',qmul(inverse(kq),leg.orientation),dt)
  if leg.landed then leg.landed=false;leg.contactPending=true end
 end
 g.last={origin[1],origin[2],origin[3]}
 g.lastQ=q
end
