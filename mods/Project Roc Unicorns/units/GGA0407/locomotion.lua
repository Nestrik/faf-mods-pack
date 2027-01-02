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
 local spec=import('/mods/Project Roc Unicorns/units/GGA0407/leg_data.lua').Legs
 local q=horizontalOrientation(unit);local origin=unit:GetPosition()
 unit.Gait={legs={},rig={},last={origin[1],origin[2],origin[3]},lastQ=q,time=0,nextGroup=1,active=false,cooldown=0}
 for _,d in ipairs(spec) do
  local desired={d.ankle[1],d.ankle[2],d.ankle[3]}
  -- A slightly flexed stance leaves reach for planted steps in either direction.
  desired[1]=d.hip[1]+(desired[1]-d.hip[1])*.84
  desired[3]=d.hip[3]+(desired[3]-d.hip[3])*.84
  local edge=d.hipBone:find('_1_') and 1 or d.hipBone:find('_4_') and -1 or 0
  local leg={data=d,walkIdeal={desired[1],desired[2],desired[3]},ideal=desired,foot=ground(add(origin,footOffset(q,desired)),d.soleHeight),orientation=q,edge=edge}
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

-- Combat stance uses the same planted-foot solver as locomotion. No root warp
-- and no second set of manipulators competing with the walking rig.
function SetStance(unit, deployed)
 local g=unit.Gait;if not g then return end
 g.stanceGoal=deployed
 g.stanceReady=false
 g.stancePhase=deployed and 'Widen' or (g.bodyOffset or 0)<-.001 and 'Raise' or 'Fold'
 if deployed then g.feetWideReady=false end
end

function StanceReady(unit, deployed)
 local g=unit.Gait
 return g and g.stanceGoal==deployed and g.stanceReady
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
   m:SetSpeed(math.max(.01,math.min(720,math.abs(difference)/.08)))
   m:SetGoal(target)
  end
 end
end
local function playServo(unit)
 unit:PlayUnitSound('FootFallGeneric')
end

function Update(unit,dt)
 local g=unit.Gait;if not g then return end
 g.time=g.time+dt
 local pos=unit:GetPosition()
 local origin={pos[1],pos[2],pos[3]}
 -- Widen, fan out the first and fourth pairs, then lower the hull.
 -- Packing reverses this: raise, fold those pairs, then narrow the others.
 local baseHeight=GetTerrainHeight(origin[1],origin[3])
 local bodyTarget=0
 if g.stancePhase=='Lower' or g.stancePhase=='Deployed' then bodyTarget=-.16 end
 g.bodyOffset=g.bodyOffset or 0
 g.bodyOffset=g.bodyOffset+clamp(bodyTarget-g.bodyOffset,-.2*dt,.2*dt)
 g.body:SetSpeed(.2)
 g.body:SetGoal(0,bodyTarget,0)
 local phase=g.stancePhase
 local wide=phase=='Widen' or phase=='Fan' or phase=='Lower' or phase=='Deployed' or phase=='Raise' or phase=='Fold'
 for _,leg in ipairs(g.legs) do
  local side=leg.walkIdeal[1]<0 and -1 or 1
  if leg.edge~=0 and (phase=='Fan' or phase=='Lower' or phase=='Deployed' or phase=='Raise') then
   -- The edge feet form a 45-degree diagonal in the horizontal plane.
   -- Reducing their lateral offset keeps the two-link IK within reach.
   leg.ideal[1]=leg.walkIdeal[1]+side*.07
   leg.ideal[3]=leg.walkIdeal[3]+leg.edge*.47
  else
   leg.ideal[1]=leg.walkIdeal[1]+(wide and side*.20 or 0)
   leg.ideal[3]=leg.walkIdeal[3]
  end
  if leg.edge~=0 and (phase=='Fold' or phase=='Narrow' or phase=='Packed') then
   leg.ideal[1]=leg.walkIdeal[1]
  end
 end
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
 local travel=length(velocity)+math.abs(omega)*1.667
 -- Update runs at 10 Hz. A one-tick transfer skips the entire airborne
 -- part of the arc, so even the fastest step needs a midpoint sample.
 local duration=clamp(.40/(1+travel),.20,.30)
 local moving=travel>.04
 if not moving and not g.stanceReady then duration=.32 end
 g.swings=g.swings or {}
 -- Advance existing transfers before scheduling the next pair.
 for group,step in pairs(g.swings) do
  local t=clamp((g.time-step.start+.000001)/step.duration,0,1)
  local blend=smooth(t)
  for _,leg in ipairs(g.legs) do
   if leg.data.group==group then
    leg.foot=add(mul(leg.stepFrom,1-blend),mul(leg.stepTo,blend))
    local lift=math.sin(math.pi*t)
    leg.foot[2]=leg.foot[2]+.16*lift*lift
    leg.orientation=qblend(leg.stepQ,leg.targetQ,blend)
    if t>=1 then leg.foot={leg.stepTo[1],leg.stepTo[2],leg.stepTo[3]} end
   end
  end
  if t>=1 then g.swings[group]=nil end
 end
 local active=0
 for _ in pairs(g.swings) do active=active+1 end
 -- Start one diagonal pair per tick so each side steps 1, 2, 3, 4 in a wave.
 -- Two pairs may be airborne at once, leaving at least four feet planted.
 if active<2 then
  local startGroup=g.nextGroup
  for offset=0,3 do
   local group=startGroup+offset
   if group>4 then group=group-4 end
   local error=0
   for _,leg in ipairs(g.legs) do
    if leg.data.group==group then
     local neutral=ground(add(origin,footOffset(q,leg.ideal)),leg.data.soleHeight)
     local delta=sub(neutral,leg.foot);delta[2]=0
     error=math.max(error,length(delta))
    end
   end
   if not g.swings[group] and error>(moving and .05 or .023) then
    g.swings[group]={start=g.time,duration=duration}
    -- One quiet servo pulse when a leg pair starts moving. At most five
    -- pulses per second even if several pairs transfer in close succession.
    if g.time-(g.lastServoSound or -1) >= .18 then
     playServo(unit)
     g.lastServoSound=g.time
    end
    for _,leg in ipairs(g.legs) do
     if leg.data.group==group then
      leg.stepFrom={leg.foot[1],leg.foot[2],leg.foot[3]};leg.stepQ=leg.orientation
      local angle=clamp(omega*(duration+.1),-.6,.6)
      local futureQ=qmul({0,math.sin(angle/2),0,math.cos(angle/2)},q)
      -- At the next group cycle the planted foot will have moved behind the
      -- hull. Land a little ahead of its neutral position so the stance spans
      -- roughly equal distances in front of and behind the hip.
      local lead=mul(velocity,duration*1.25)
      if length(lead)>.55 then lead=mul(norm(lead),.55) end
      leg.stepTo=ground(add(add(origin,lead),footOffset(futureQ,leg.ideal)),leg.data.soleHeight)
      leg.targetQ=futureQ
     end
    end
    g.nextGroup=group==4 and 1 or group+1
    active=active+1
    break
   end
  end
 end
 local feetReady=true
 for _,leg in ipairs(g.legs) do
  local neutral=ground(add(origin,footOffset(q,leg.ideal)),leg.data.soleHeight)
  if g.swings[leg.data.group] or length(sub(neutral,leg.foot))>.024 then feetReady=false end
 end
 if feetReady then
  if phase=='Widen' then g.stancePhase='Fan'
  elseif phase=='Fan' then g.stancePhase='Lower'
  elseif phase=='Fold' then g.stancePhase='Narrow'
  elseif phase=='Narrow' then g.stancePhase='Packed' end
 end
 if g.stancePhase=='Lower' and math.abs(g.bodyOffset+.16)<.001 and feetReady then g.stancePhase='Deployed' end
 if g.stancePhase=='Raise' and math.abs(g.bodyOffset)<.001 then g.stancePhase='Fold' end
 g.stanceReady=g.stanceGoal and g.stancePhase=='Deployed' or not g.stanceGoal and g.stancePhase=='Packed'
 for _,leg in ipairs(g.legs) do
  local d=leg.data
  -- Native bone origin includes the actual interpolated body slider position.
  local actualHip=unit:GetPosition(d.hipBone)
  local hip={actualHip[1],actualHip[2],actualHip[3]}
  local upper=sub(d.knee,d.hip);local lower=sub(d.ankle,d.knee)
  local knee,error=Solve(hip,leg.foot,rotate(q,d.pole),length(upper),length(lower))
  g.maxReachError=math.max(g.maxReachError or 0,error)
  local hq=qmul(arc(rotate(q,upper),sub(knee,hip)),q)
  local kq=qmul(arc(rotate(q,lower),sub(leg.foot,knee)),q)
  poseBone(unit,d.hipBone,qmul(inverse(q),hq),dt)
  poseBone(unit,d.shinBone,qmul(inverse(hq),kq),dt)
  poseBone(unit,d.footBone,qmul(inverse(kq),leg.orientation),dt)
 end
 if g.time >= (g.nextContactCheck or 2) then
  g.nextContactCheck=g.time+10
  local count,total,maximum=0,0,0
  for _,leg in ipairs(g.legs) do
   if not g.swings[leg.data.group] then
    local foot=unit:GetPosition(leg.data.footBone)
    local gap=foot[2]-GetTerrainHeight(foot[1],foot[3])-leg.data.soleHeight
    count=count+1;total=total+gap;maximum=math.max(maximum,math.abs(gap))
   end
  end
  if count>0 and maximum>.15 then
   LOG('Za-Slon ground contact: mean gap='..tostring(total/count)..', max='..tostring(maximum)..', origin clearance='..tostring(origin[2]-baseHeight))
  end
 end
 g.last={origin[1],origin[2],origin[3]}
 g.lastQ=q
end
