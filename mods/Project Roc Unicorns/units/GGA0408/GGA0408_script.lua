local Weapon=import('/lua/sim/weapon.lua').Weapon
local BuffCalculate=import('/lua/sim/Buff.lua').BuffCalculate
local Base=import('/lua/seraphimunits.lua').SLandUnit
local Gun=import('/lua/sim/weapons/DefaultProjectileWeapon.lua').DefaultProjectileWeapon
local Aux=import('/mods/Project Roc Unicorns/lua/razlom_weapons.lua').AuxWeapon
-- Also stop an active continuous beam when the walker turns away.
local sky='/mods/Project Roc Unicorns/units/GGA0408/sky_'
local SkyBeam=Class(Aux.BeamType){
    FxBeam={sky..'aa_halo_beam.bp',sky..'aux_beam.bp'},
    FxBeamStartPoint={sky..'aa_eye_glow_emit.bp',sky..'aa_eye_sparks_emit.bp'},
    FxBeamEndPoint={sky..'aa_cut_glow_emit.bp',sky..'aa_cut_sparks_emit.bp'},
}
local ForwardBeam=ClassWeapon(Aux){
    BeamType=SkyBeam,
    IsAATargetInRange=function(self)
        if not Aux.IsAATargetInRange(self) then return false end
        local u=self.unit
        local q=u:GetOrientation()
        local p=u:GetPosition(self.Blueprint.TurretBoneYaw)
        local target=self:GetCurrentTargetPos()
        local dx,dz=target[1]-p[1],target[3]-p[3]
        local fx=2*(q[1]*q[3]+q[4]*q[2])
        local fz=1-2*(q[1]*q[1]+q[2]*q[2])
        local dot=dx*fx+dz*fz
        local c=math.cos(self.Blueprint.TurretYawRange*math.pi/180)
        return dot>0 and dot*dot>=c*c*(dx*dx+dz*dz)*(fx*fx+fz*fz)
    end,
}
local Entity=import('/lua/sim/entity.lua').Entity
local Resolve=import('/mods/Project Roc Unicorns/units/GGA0408/path.lua').Resolve
local prefix='/mods/Project Roc Unicorns/effects/emitters/blag_'
local folder='/mods/Project Roc Unicorns/units/GGA0408/'
-- FAF uses the Lua 5.0 parser, including for code outside the movement callbacks.
local function remainder(value,period)
    return value-math.floor(value/period)*period
end
local function clear(list)
    for i=1,table.getn(list) do list[i]:Destroy() end
end
local function flash(unit,point,mode,scale)
    local anchor=unit.LanceState.anchor
    anchor:SetPosition(point,true)
    local fx=CreateEmitterAtEntity(anchor,unit.Army,prefix..mode..'_emit.bp')
    if fx then fx:ScaleEmitter(scale) end
end
local function link(u,src,a,dst,b,label)
    return AttachBeamEntityToEntity(src,a,dst,b,u.Army,prefix..label..'_beam.bp')
end
local Stride=import(folder..'stride.lua')
local function stopChargeSound(u,state)
    if state.humming then
        state.humming=false
        u:StopUnitAmbientSound()
    end
end
local function finish(u)
    local state=u.LanceState
    if not state then return end
    stopChargeSound(u,state)
    u.LanceState=nil
    if not u.Dead and not state.killed then
        local turn=BuffCalculate(u,'BlagovestRelease','MoveMult',1)
        u:SetTurnMult(turn)
        if not u.GroundHold then u:SetImmobile(false) end
    end
    clear(state.fx)
    clear(state.storm)
    for _,ray in pairs(state.rays) do ray:Destroy() end
    clear(state.points)
    state.anchor:Destroy()
    if not u.Dead and u.Waist then u.Waist:SetTargetSpeed(-36) end
    if not u.Dead and u.Rotor then u.Rotor:SetAccel(450) u.Rotor:SetTargetSpeed(0) end
end
local function heading(u)
    local q=u:GetOrientation()
    return math.atan2(2*(q[1]*q[3]+q[4]*q[2]),1-2*(q[1]*q[1]+q[2]*q[2]))
end
local function turnBody(u,pos,dx,dz,tolerance)
    local h=heading(u)
    local delta=math.atan2(dx,dz)-h
    delta=delta-2*math.pi*math.floor((delta+math.pi)/(2*math.pi))
    local limit=u.Blueprint.Physics.TurnRate*math.pi/1800
    if math.abs(delta)>tolerance then
        h=h+math.min(limit,math.max(-limit,delta))
        u:RotateTowards({pos[1]+math.sin(h),pos[2],pos[3]+math.cos(h)})
        return true
    end
end

-- Keep the original unit target. A point order never follows a unit.
local function track(u,state)
    local v=state.tracked
    if not v or v.Dead or v:BeenDestroyed() then return end
    local pos=u:GetPosition()
    local p=v:GetPosition()
    local x,z=p[1]-pos[1],p[3]-pos[3]
    local d=math.sqrt(x*x+z*z)
    if d<.01 or d>state.range then return end
    turnBody(u,pos,x,z,.0001)
    state.aimRange=d
    state.aimY=p[2]+(v.Blueprint.SizeY or 0)*.5
end

local function charge(u,state)
    local step=0
    while true do
        step=step+1
        if u.Dead or u.LanceState~=state or state.firing then return end
        if step>1 and step<=state.chargeTicks-4 and state.tracked then track(u,state) end
        if step==20 then
            for i=1,4 do
                for _,label in ipairs({'feed','arc'}) do
                    local ray=link(u,u,'Shuttle'..i,u,'Focus',label..(i-1))
                    if ray then table.insert(state.fx,ray) end
                end
            end
        end
        if step>=20 then
            local center=u:GetPosition('Focus')
            flash(u,center,'sphere',.12+.36*math.min(1,(step-20)/math.max(1,state.chargeTicks-20)))
            if remainder(step,3)==0 then
                clear(state.storm)
                state.storm={}
                for j=1,4 do
                    local path='Skin'..j..'_'
                    local count=math.min(9,1+math.floor((step-20)/5))
                    for part=1,count,3 do
                        local label='skin'..remainder(part+j+math.floor(step/3),4)
                        local endBone=part==7 and ('Skin'..(remainder(j,4)+1)..'_0') or (path..(part+2))
                        local ray=link(u,u,path..(part-1),u,endBone,label)
                        if ray then table.insert(state.storm,ray) end
                    end
                end
            end
        end
        WaitTicks(1)
    end
end
local function nearer(a,b)
    if a.d==b.d then return a.unit.EntityId<b.unit.EntityId end
    return a.d<b.d
end

-- Park the cliff flash on its own anchors for the whole discharge.
-- Neither the muzzle flash nor the sparks can move these back to Focus.
local function rockContact(u,state,origin,dx,dz,dist,spread,rise,tick,bp)
    if state.lastRock and tick-state.lastRock<3 then return end
    state.lastRock=tick
    local width=bp.BeamStartWidth+2*spread*dist
    local d=math.max(0,dist-.32)
    local y=origin[2]+rise*d+.40
    for k=-2,2 do
        local side=k*width*.2
        local x,z=origin[1]+dx*d-dz*side,origin[3]+dz*d+dx*side
        local anchor=state.points[8+k]
        -- Don't bury the lateral lights or lift them to the top of a cliff.
        if GetTerrainHeight(x,z)>y then
            x,z=origin[1]+dx*d,origin[3]+dz*d
        end
        anchor:SetPosition(Vector(x,y,z),true)
        local fx=CreateEmitterAtEntity(anchor,u.Army,prefix..'rock_emit.bp')
        if fx then fx:ScaleEmitter(math.max(.35,width*(k==0 and .32 or .14))) end
        if k==0 then
            -- A native light and upright Seraphim plasma sparks remain visible
            -- from the side, including on steep terrain.
            if CreateLightParticle then
                CreateLightParticle(anchor,-1,u.Army,math.max(4,math.ceil(width*2)),5,'glow_03','ramp_blue_16')
            end
            if not state.rockBurst then
                state.rockBurst=true
                local burst=CreateEmitterAtEntity(anchor,u.Army,'/effects/emitters/seraphim_experimental_phasonproj_hit_07_emit.bp')
                if burst then burst:ScaleEmitter(math.max(.3,width*.16)) end
                if LOG then LOG('OMuut terrain burst distance='..tostring(dist)..' light='..tostring(CreateLightParticle~=nil)..' sparks='..tostring(burst~=nil)) end
            end
        end
    end
end

local function contact(u,bp,origin,dx,dz,dist,spread,rise)
    local x,z=origin[1]+dx*dist,origin[3]+dz*dist
    local y=origin[2]+rise*dist
    local width=bp.BeamStartWidth+2*spread*dist
    flash(u,Vector(x,y,z),'glow',width/6)
    for k=-2,2 do
        local side=k*width*.2
        flash(u,Vector(x-dz*side,y,z+dx*side),'sphere',width*.105)
    end
end

-- One pulse shares a fixed budget. A surviving dome is the last recipient.
local function pulse(u,bp,origin,dx,dz,enemies,tick,spread,rise)
    local budget=bp.Damage/bp.PulseTicks
    local ratio=bp.BeamFalloff
    local spent={}
    while true do
        local dist,shield,victims,ground=Resolve(origin,dx,dz,bp.MaxRadius,bp.BeamWidth,enemies,GetTerrainHeight,bp.BeamStartWidth,spent,rise)
        local count=0
        local total,weight=0,1
        for i=1,table.getn(victims) do
            local hit=victims[i]
            if hit.d<dist or (not shield and hit.d==dist) then
                count=count+1
                victims[count]=hit
                total=total+weight
                weight=weight*ratio
            end
        end
        for i=table.getn(victims),count+1,-1 do victims[i]=nil end
        if shield then total=total+weight end
        if total==0 then return dist,shield,ground end
        if count>1 then table.sort(victims,nearer) end
        local share=budget/total
        for i=1,count do
            local hit=victims[i]
            spent[hit.unit]=true
            if not hit.unit.Dead and share>0 then
                local p=Vector(hit.p[1],origin[2]+rise*hit.d,hit.p[3])
                Damage(u,p,hit.unit,share,bp.DamageType)
                if remainder(tick,2)==1 then flash(u,p,'spark',1) end
            end
            share=share*ratio
        end
        if not shield then return dist,false,ground end
        contact(u,bp,origin,dx,dz,dist,spread,rise)
        -- Only a collapsed shield can pass unused energy to the next segment.
        local used=0
        if not shield:BeenDestroyed() and shield:IsUp() then
            used=math.min(share,math.max(0,shield:GetHealth()))
            if LOG and (tick==1 or used>=shield:GetHealth()) then
                LOG('OMuut dome hit id='..tostring(shield.Owner and shield.Owner.EntityId)..' pulse='..tostring(tick)..' distance='..tostring(dist)..' hp='..tostring(shield:GetHealth())..' damage='..tostring(used))
            end
            if used>0 then shield:OnDamage(u,used,Vector(dx,rise,dz),bp.DamageType) end
            if not shield:BeenDestroyed() and shield:IsUp() and shield:GetHealth()>0 then
                return dist,shield
            end
        end
        if used>=share then return dist,shield end
        spent[shield]=true
        budget=share-used
    end
end

local function discharge(u,state,dx,dz,bp)
    if u.Dead or u.LanceState~=state then return end
    -- Fire along the actual chassis even when a crossing unit outruns the legs.
    if state.tracked then
        local h=heading(u)
        dx,dz=math.sin(h),math.cos(h)
    end
    stopChargeSound(u,state)
    u:PlayUnitSound('OMuutDischarge')
    local origin=u:GetPosition('Focus')
    local rise=math.tan(u.Gait and u.Gait.elevation or 0)
    local range,width,ticks=bp.MaxRadius,bp.BeamWidth,bp.PulseTicks
    -- The original 60-unit fan starts at a single point. Add any extra
    -- length BEFORE that point, leaving the animated fade intact.
    local fanRange=60
    local fanSpread=(width-bp.BeamStartWidth)*.5/fanRange
    for i=1,11 do state.points[i]=Entity { Army=u.Army } end
    local joint=state.points[11]
    local function draw(slot,src,bone,dst,label)
        local old=state.rays[slot]
        if old then old:Destroy(); state.rays[slot]=nil end
        if label then
            local ray=link(u,src,bone,dst,-1,label)
            state.rays[slot]=ray
            if ray and ray.SetBeamParam then ray:SetBeamParam('LODCUTOFF',2000) end
        end
    end
    local spread=(width-bp.BeamStartWidth)*.5/range
    local reach=range+80
    for tick=1,ticks do
        if u.Dead or u.LanceState~=state then return end
        local x,z=origin[1],origin[3]
        local candidates=GetUnitsInRect(Rect(x-reach,z-reach,x+reach,z+reach)) or {}
        local enemies,seen={},{}
        for i=1,table.getn(candidates) do
            local v=candidates[i]
            if not v.Dead and not v:BeenDestroyed() and IsEnemy(u.Army,v.Army) then
                table.insert(enemies,v)
                seen[v]=true
            end
        end
        -- Cross-check the army spatial index. Shield carriers off the beam
        -- centreline can still block it, but must never receive two shares.
        if u.Brain then
            local generators=u.Brain:GetUnitsAroundPoint(categories.SHIELD,origin,reach,'Enemy') or {}
            for _,v in pairs(generators) do
                if not v.Dead and not v:BeenDestroyed() and IsEnemy(u.Army,v.Army) then
                    if not seen[v] then
                        seen[v]=true
                        table.insert(enemies,v)
                    end
                    if tick==1 and LOG and v.Blueprint.BlueprintId=='ual0307' then
                        local sh=v.MyShield
                        local p=v:GetPosition()
                        LOG('OMuut dome scan id='..tostring(v.EntityId)..' up='..tostring(sh and not sh:BeenDestroyed() and sh:IsUp())..' along='..tostring((p[1]-x)*dx+(p[3]-z)*dz)..' side='..tostring((p[1]-x)*dz-(p[3]-z)*dx)..' height='..tostring(p[2]-origin[2]))
                    end
                end
            end
        end
        local dist,shield,ground=pulse(u,bp,origin,dx,dz,enemies,tick,spread,rise)
        if ground then rockContact(u,state,origin,dx,dz,dist,spread,rise,tick,bp) end
        if tick==1 and LOG then
            LOG('OMuut continuous beam distance='..tostring(dist)..' rise='..tostring(rise)..' terrain='..tostring(ground)..' shield='..tostring(not not shield))
        end
        local lead=math.max(0,dist-fanRange)
        local src,bone=u,'Focus'
        if lead>.01 then
            joint:SetPosition(Vector(x+dx*lead,origin[2]+rise*lead,z+dz*lead),true)
            src,bone=joint,-1
        else
            lead=0
        end
        for i=-2,2 do
            local side=i*.5*fanSpread*(dist-lead)
            local tip=state.points[i+3]
            local frame=remainder(tick-1+i+10,10)
            local solid,fade='flow0'..frame,'fade'..frame
            if math.abs(i)==1 then
                solid,fade='wave'..frame,'waveend'..frame
            elseif math.abs(i)==2 then
                local arc=remainder(tick+i/2+4,4)
                solid,fade='edge'..arc,'edgeend'..arc
            end
            tip:SetPosition(Vector(x+dx*dist-dz*side,origin[2]+rise*dist,z+dz*dist+dx*side),true)
            draw(i+8,u,'Focus',joint,lead>0 and solid)
            draw(i+3,src,bone,tip,dist>.01 and (shield and solid or fade))
        end
        flash(u,origin,'sphere',.48)
        WaitTicks(1)
    end
    if u.LanceState==state then finish(u) end
end
-- FAF can translate an explicit ground click to AggressiveMove. Only
-- interpret that order as fire when the UI tagged the same destination.
local function groundPoint(u)
    local queue=u:GetCommandQueue()
    local c=queue[1]
    local p=u.OMuutPoint
    if p then
        local found=false
        for i=1,table.getn(queue) do
            local order=queue[i]
            local kind=order.commandType
            if (kind==35 or kind==36 or kind==2 or kind==4) and order.x and order.z then
                local direct=math.abs(order.x-p.x)<.05 and math.abs(order.z-p.z)<.05
                local queued=p.orderX and math.abs(order.x-p.orderX)<.01 and math.abs(order.z-p.orderZ)<.01
                if direct or queued then
                    if i==1 then return {p.x,GetTerrainHeight(p.x,p.z),p.z} end
                    found=true
                    break
                end
            end
        end
        if not found and GetGameTick()>p.tick+1 then u.OMuutPoint=nil end
    end
    if not c or (c.commandType~=10 and c.commandType~=11) then return end
    if c.x and c.z then
        local id=c.targetId or c.target
        return {c.x,c.y or GetTerrainHeight(c.x,c.z),c.z,orderTarget=id~=0 and id or nil}
    end
end
-- The unit owns point fire. No live target or engine OnFire event is required.
local function groundCycle(u,gun,state,point)
    for i=1,gun.Blueprint.RackSalvoChargeTime*10 do
        WaitTicks(1)
        if u.Dead or state~=u.LanceState then return end
        local current=groundPoint(u)
        -- Continue a committed shot when its target moves or disappears.
        -- A replacement order or Stop still releases the hold.
        local same=current and current.orderTarget==point.orderTarget
        if same and not point.orderTarget then
            same=math.abs(current[1]-point[1])<.01 and math.abs(current[3]-point[3])<.01
        elseif not current and point.orderTarget and not u:GetCommandQueue()[1] then
            local id=point.orderTarget
            same=type(id)=='number' and GetEntityById(id)==nil
        end
        if not same
            or u:GetFireState()==1 or u.Stunned or u:IsUnitState('Attached') then
            u.NextCharge=GetGameTick()
            finish(u)
            return
        end
    end
    state.firing=true
    discharge(u,state,state.dx,state.dz,gun.Blueprint)
end
local function releasePoint(u)
    if not u.GroundHold then return end
    u.GroundHold=nil
    local speed=BuffCalculate(u,'OMuutRelease','MoveMult',1)
    u:SetSpeedMult(speed)
    u:SetTurnMult(speed)
    u:SetImmobile(false)
end
local function manageAttack(u)
    if u.GroundHold then
        -- Native attack orders can request movement again between salvos.
        u:SetSpeedMult(0)
        u:SetImmobile(true)
    end
    if u.LanceState then return end
    local point=groundPoint(u)
    local gun=u:GetWeaponByLabel('Resonance') or u:GetWeapon(1)
    local pos=u:GetPosition()
    local dx,dz=0,0
    if point then dx=point[1]-pos[1];dz=point[3]-pos[3] end
    local r2=dx*dx+dz*dz
    if not point or not gun or r2<.0001 or r2>gun.Blueprint.MaxRadius*gun.Blueprint.MaxRadius or u:IsUnitState('Attached') then
        releasePoint(u)
        return
    end
    if not u.GroundHold then
        u.GroundHold=true
        u:SetSpeedMult(0)
        u:SetImmobile(true)
        if LOG then LOG('OMuut hold range='..tostring(math.sqrt(r2))) end
    end
    if u:IsPaused() or u:GetFireState()==1 or u.Stunned then return end
    if turnBody(u,pos,dx,dz,.008) then return end
    if GetGameTick()<(u.NextCharge or 0) then return end
    -- Sway and foot recovery may finish during spin-up.
    if LOG then LOG('OMuut ground charge tick='..tostring(GetGameTick())) end
    gun.FixedPoint=point
    gun:PlayFxRackSalvoChargeSequence()
    if u.LanceState then u:ForkThread(groundCycle,gun,u.LanceState,point) end
end
local function moving(u)
    local c=u:GetCommandQueue()[1]
    return u.Travelling or (c and (c.commandType==2 or c.commandType==4))
end
local function control(u)
    local left=u:GetWeaponByLabel('AuxLeft')
    local right=u:GetWeaponByLabel('AuxRight')
    while not u.Dead and not u:BeenDestroyed() do
        WaitTicks(1)
        if not u.Dead and not u:BeenDestroyed() then
            if left and left:GetCurrentTarget() then left:CheckAATargetRange() end
            if right and right:GetCurrentTarget() then right:CheckAATargetRange() end
            Stride.Update(u)

        end
    end
end


local function orders(u)
    while not u.Dead and not u:BeenDestroyed() do
        local c=u:GetCommandQueue()[1]
        local kind=c and c.commandType or 0
        if kind~=u.LastOMuutOrder or (c and c.targetId~=u.LastOMuutTarget) then
            u.LastOMuutTarget=c and c.targetId
            u.LastOMuutOrder=kind
            if LOG and kind~=0 then
                LOG('OMuut order='..tostring(kind)..' targetId='..tostring(c.targetId)..' entity='..tostring(c.target and c.target~=0 or false)..' x='..tostring(c.x)..' z='..tostring(c.z))
            end
        end
        manageAttack(u)
        WaitTicks(1)
    end
end
GGA0408=ClassUnit(Base) {
    OnStopBeingBuilt=function(self,builder,layer)
        Base.OnStopBeingBuilt(self,builder,layer)
        self.Rotor=CreateRotator(self,'Rotor','z')
        self.Trash:Add(self.Rotor)
        self.Rotor:SetAccel(75)
        self.Rotor:SetTargetSpeed(0)
        self.Waist=CreateRotator(self,'Waist','z')
        self.Trash:Add(self.Waist)
        self.Waist:SetAccel(60)
        self.Waist:SetTargetSpeed(-36)
        Stride.Initialize(self)
        self:ForkThread(control)
        self:ForkThread(orders)
    end,
    OnMotionHorzEventChange=function(self,new,old)
        Base.OnMotionHorzEventChange(self,new,old)
        self.Travelling=new~='Stopped'
    end,
    CreateWreckageProp=function(self,overkillRatio)
        local wreck=Base.CreateWreckageProp(self,overkillRatio)
        if wreck then
            wreck:SetMesh(folder..'wreck_'..Random(1,3)..'_mesh')
        end
        self:HideBone(0,true)
        return wreck
    end,
    OnKilled=function(self,instigator,kind,ratio)
        if self.LanceState then self.LanceState.killed=true end
        finish(self)
        return Base.OnKilled(self,instigator,kind,ratio)
    end,
    Weapons={
        AuxLeft=ForwardBeam,
        AuxRight=ForwardBeam,
        Resonance=ClassWeapon(Gun){
            -- FiresAfterCharge starts this state on OnFire, after body alignment.
            RackSalvoChargeState=State(Gun.RackSalvoChargeState){
                Main=function(self)
                    local u=self.unit
                    if groundPoint(u) or u.GroundHold then
                        ChangeState(self,self.IdleState)
                        return
                    end
                    while not u.Dead and moving(u) and not u.GroundHold do WaitTicks(1) end
                    if u.Dead then return end
                    if groundPoint(u) or u.GroundHold or u.LanceState then
                        ChangeState(self,self.IdleState)
                        return
                    end
                    self:PlayFxRackSalvoChargeSequence()
                    local state=u.LanceState
                    if not state then
                        ChangeState(self,self.IdleState)
                        return
                    end
                    WaitTicks(self.Blueprint.RackSalvoChargeTime*10)
                    if not u.Dead and state==u.LanceState then
                        ChangeState(self,self.RackSalvoFiringState)
                    end
                end,
                OnLostTarget=function(self)
                    local u=self.unit
                    if not u.LanceState then
                        Gun.OnLostTarget(self)
                        return
                    end
                    -- Keep the normal notifications without switching back to Idle.
                    u:OnLostTarget(self)
                    Weapon.OnLostTarget(self)
                end,
            },
            PlayFxRackSalvoChargeSequence=function(self)
                local u=self.unit
                local point=self.FixedPoint
                self.FixedPoint=nil
                if u.LanceState or not u.Rotor or (not point and moving(u)) then return end
                if GetGameTick()<(u.NextCharge or 0) then return end
                local o=u:GetPosition()
                local p=point or self:GetCurrentTargetPos()
                if not p then return end
                local target
                local aimY=p[2]
                if point and not point.orderTarget then
                    aimY=GetTerrainHeight(p[1],p[3])
                else
                    if not point and self.GetCurrentTarget then
                        target=self:GetCurrentTarget()
                    elseif point and type(point.orderTarget)=='number' then
                        target=GetEntityById(point.orderTarget)
                    end
                    if target and not target.Dead and target.Blueprint and target.GetPosition then
                        p=target:GetPosition()
                        aimY=p[2]+(target.Blueprint.SizeY or 0)*.5
                    end
                end
                local x,z=p[1]-o[1],p[3]-o[3]
                local d=math.sqrt(x*x+z*z)
                if d<.01 then return end
                local state={aimY=aimY,aimRange=d,ground=point,dx=x/d,dz=z/d,fx={},storm={},points={},rays={},anchor=Entity {Army=u.Army}}
                if target and not target.Dead and target.Blueprint and target.GetPosition then
                    state.tracked=target
                end
                state.range=self.Blueprint.MaxRadius
                state.chargeTicks=self.Blueprint.RackSalvoChargeTime*10
                u.LanceState=state
                u.NextCharge=GetGameTick()+math.floor(10/self.Blueprint.RateOfFire+.5)
                u:SetImmobile(true)
                u:SetTurnMult(0)
                u.Rotor:SetAccel(75)
                u.Rotor:SetTargetSpeed(270)
                if u.Waist then u.Waist:SetTargetSpeed(-90) end
                state.humming=u:PlayUnitAmbientSound('OMuutCharge')
                u:ForkThread(charge,state)
            end,
            CreateProjectileAtMuzzle=function(self,muzzle)
                local u=self.unit
                local state=u.LanceState
                if not state or state.ground or state.firing then return end
                state.firing=true
                u:ForkThread(discharge,state,state.dx,state.dz,self.Blueprint)
            end,
        },
    },
}
TypeClass=GGA0408
