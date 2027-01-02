local Walker=import('/lua/seraphimunits.lua').SWalkingLandUnit
local Cannon=import('/lua/sim/weapons/DefaultProjectileWeapon.lua').DefaultProjectileWeapon
local Flak=import('/lua/seraphimweapons.lua').SAAOlarisCannonWeapon
local Laser=import('/lua/sim/defaultweapons.lua').DefaultBeamWeapon
local Aux=import('/mods/Project Roc Unicorns/lua/razlom_weapons.lua').AuxWeapon
local sky='/mods/Project Roc Unicorns/units/GGA0408/sky_'
local fx='/mods/Project Roc Unicorns/effects/emitters/'
local Pulse=Class(Aux.BeamType){
    FxBeam={'/mods/Project Roc Unicorns/units/GGA0409/needle_beam.bp','/mods/Project Roc Unicorns/units/GGA0409/coil_beam.bp','/mods/Project Roc Unicorns/units/GGA0409/veil_beam.bp'},
    FxBeamStartPoint={sky..'aa_eye_glow_emit.bp',sky..'aa_eye_sparks_emit.bp'},
    FxBeamEndPoint={sky..'aa_cut_glow_emit.bp',sky..'aa_cut_sparks_emit.bp'},
}
local root='/mods/Project Roc Unicorns/units/GGA0409/'
local gait=import(root..'stride.lua')
local function spin(u,active)
    if active==u.Spinning then return end
    u.Spinning=active
    for i,speed in ipairs({185,-265,345}) do
        u.Rotors[i]:SetTargetSpeed(active and speed or 0)
    end
end
local legs={'FrontL','FrontR','RearL','RearR'}
local joints={'Hip','OuterKnee','InnerKnee','Ankle'}
local radii={.45,.31,.24}
-- Test a finite ray from the swivel, including the length of the barrel.
local function blocked(u,pivot,p)
    if not p then return false end
    local o=u:GetPosition(pivot)
    local dx,dy,dz=p[1]-o[1],p[2]-o[2],p[3]-o[3]
    local len=dx*dx+dy*dy+dz*dz
    if len<.0001 then return false end
    for _,name in ipairs(legs) do
        local a=u:GetPosition(name..'Hip')
        for i=1,3 do
            local b=u:GetPosition(name..joints[i+1])
            local ex,ey,ez=b[1]-a[1],b[2]-a[2],b[3]-a[3]
            local x,y,z=a[1]-o[1],a[2]-o[2],a[3]-o[3]
            local de=dx*ex+dy*ey+dz*ez
            local da=dx*x+dy*y+dz*z
            local ea=ex*x+ey*y+ez*z
            local ee=ex*ex+ey*ey+ez*ez
            local t=math.max(0,math.min(1,(de*da-len*ea)/math.max(.000001,len*ee-de*de)))
            local s=math.max(0,math.min(1,(da+t*de)/len))
            t=math.max(0,math.min(1,(s*de-ea)/math.max(.000001,ee)))
            x,y,z=x+t*ex-s*dx,y+t*ey-s*dy,z+t*ez-s*dz
            if x*x+y*y+z*z<radii[i]*radii[i] then return true end
            a=b
        end
    end
    return false
end
local function beamShot(w,muzzle)
    if blocked(w.unit,w.Blueprint.TurretBonePitch,w:GetCurrentTargetPos()) then
        w:PlayFxBeamEnd()
        return
    end
    return Laser.CreateProjectileAtMuzzle(w,muzzle)
end
local function mainTarget(w)
    if not w:WeaponHasTarget() then return end
    local v=w:GetCurrentTarget()
    if v and v.Dead then return end
    local p=w:GetCurrentTargetPos()
    if not p then return end
    local o=w.unit:GetPosition()
    local x,z=p[1]-o[1],p[3]-o[3]
    local r2=x*x+z*z
    local bp=w.Blueprint
    if r2>=bp.MinRadius*bp.MinRadius-.001 and r2<=bp.MaxRadius*bp.MaxRadius+.001 then return p end
end

local begin
local function control(u)
    local w=u:GetWeaponByLabel('MainGun')
    while not u.Dead do
        if not u:IsUnitState('Attached') then
            local ready=not u.Stunned and not u:IsPaused() and u:GetFireState()~=1
            local target=ready and mainTarget(w)
            spin(u,target and true or false)
            if target and not u.Charging then begin(u,w) end
            gait.Update(u)
        end
        WaitTicks(1)
    end
end

local Entity=import('/lua/sim/entity.lua').Entity
-- One animated shell, following the body sway. Loop the charged frames while aiming.
local function storm(u,t)
    local frame=t
    if t>=16 then frame=8+t-8*math.floor(t/8) end
    local path=root..'storm'..(frame<10 and '0' or '')..frame..'_mesh'
    local sheet=u.StormShell
    if not sheet then
        sheet=Entity({Owner=u})
        u.StormShell=sheet
        sheet:SetCollisionShape('None')
        sheet:AttachBoneTo(-1,u,'Body')
        sheet:SetParentOffset(Vector(0,0,0))
        sheet:SetVizToFocusPlayer('Always')
        sheet:SetVizToAllies('Always')
        sheet:SetVizToEnemies('Intel')
        sheet:SetVizToNeutrals('Intel')
    end
    sheet:SetMesh(path,false)
    sheet:SetDrawScale(u.Blueprint.Display.UniformScale)
end
local chargeFX=import('/mods/Project Roc Unicorns/lua/vael_charge_visual.lua')
local ratio=.085/.05
local radii={1.358,1.77,2.015}
local function rings(u,tick)
    for i,radius in ipairs(radii) do
        local t=tick-2*(i-1)
        if t>=0 then
            local frame=t
            if t>=16 then frame=8+t-8*math.floor(t/8) end
            local sheet=u.RingShells[i]
            if not sheet then
                sheet=Entity({Owner=u})
                u.RingShells[i]=sheet
                sheet:SetCollisionShape('None')
                sheet:AttachBoneTo(-1,u,'Ring'..i)
                sheet:SetParentOffset(Vector(0,0,0))
                sheet:SetVizToFocusPlayer('Always')
                sheet:SetVizToAllies('Always')
                sheet:SetVizToEnemies('Intel')
                sheet:SetVizToNeutrals('Intel')
            end
            sheet:SetMesh(root..'corona'..(frame<10 and '0' or '')..frame..'_mesh',false)
            sheet:SetDrawScale(radius*u.Blueprint.Display.UniformScale)
        end
    end
end

local launched
local function flight(w,muzzle)
    local u=w.unit
    local proj=Cannon.CreateProjectileAtMuzzle(w,muzzle)
    if (not proj or proj:BeenDestroyed()) and not w.BvaalFailed then
        w.BvaalFailed=true
        LOG('Bvaal: projectile missing or destroyed at muzzle')
    end
    if proj and not proj:BeenDestroyed() then
        if not w.BvaalLaunched then
            w.BvaalLaunched=true
            LOG('Bvaal: first mortar projectile created')
        end
        launched(u,w)
    end
    return proj
end

local function release(u)
    u.Charging=false
    if u.StormShell then
        u.StormShell:Destroy()
        u.StormShell=nil
    end
    if u.LoadedOrb then
        chargeFX.UpdateOrb(u.OrbDisplay,0,false)
        u.OrbDisplay=nil
        u.LoadedOrb:Destroy()
        u.LoadedOrb=nil
    end
    if u.RingShells then
        for _,p in pairs(u.RingShells) do p:Destroy() end
        u.RingShells=nil
    end
end
local function reset(u)
    u.Sequence=(u.Sequence or 0)+1
    release(u)
    if not u.Rotors then return end
    for i=1,3 do

        u.Bands[i]:SetGoal(0,0,0)
    end
end
local function charge(u,id,w)
    local cycle=math.floor(10/w.Blueprint.RateOfFire+0.5)
    local pause=math.max(0,(u.LastLaunch or -100)+5-GetGameTick())
    if pause>0 then WaitTicks(pause) end
    if u.Dead or u.Sequence~=id then return end
    for i=1,3 do
        u.Bands[i]:SetGoal(0,0,(i-2)*.14)
    end
    u.RingShells={}
    local tick=0
    local nextLog=60
    local lost=0
    while not u.Dead and u.Sequence==id do
        if mainTarget(w) then lost=0 else lost=lost+1 end
        if lost>=3 or u:GetFireState()==1 or u:IsUnitState('Attached') then
            reset(u)
            return
        end
        -- Visual charge never delays the weapon.
        if tick>=nextLog then
            nextLog=tick+50
            local pos=mainTarget(w)
            if pos then
                local o=u:GetPosition()
                local a=u:GetPosition('Pitch')
                local b=u:GetPosition('Muzzle')
                local pitch=math.atan2(b[2]-a[2],VDist2(a[1],a[3],b[1],b[3]))*57.29578
                local v=w:GetCurrentTarget()
                local name='point-or-blip'
                local speed=-1
                if v and v.IsUnit and not v.Dead then
                    name=tostring(v.UnitId)..'#'..tostring(v.EntityId)
                    local x,y,z=moho.unit_methods.GetVelocity(v)
                    speed=10*math.sqrt(x*x+z*z)
                end
                LOG(string.format('Bvaal: wait unit=%s tick=%d full=%.1fs target=%s x=%.1f z=%.1f range=%.1f pitch=%.1f speed=%.1f state=%s weaponCanFire=%s fireState=%s paused=%s stunned=%s',
                    tostring(u.EntityId),GetGameTick(),math.max(0,tick-(u.LastLaunch and cycle-6 or 19))*.1,name,pos[1],pos[3],
                    VDist2(o[1],o[3],pos[1],pos[3]),pitch,speed,tostring(w.StateName),
                    tostring(w.WeaponCanFire),tostring(u:GetFireState()),tostring(u:IsPaused()),tostring(u.Stunned)))
            end
        end
        local stage=math.min(19,tick)
        storm(u,tick)
        if not u.LoadedOrb then
            local ball=Entity({Owner=u})
            u.LoadedOrb=ball
            u.OrbDisplay={ChargeVisual=ball,Army=u.Army}
            ball:SetMesh('/mods/Project Roc Unicorns/effects/entities/VaelCharge/VaelCharge_mesh',false)
            ball:SetCollisionShape('None')
            ball:AttachBoneTo(-1,u,'Ring3')
            ball:SetParentOffset(Vector(0,0,0))
            ball:SetVizToFocusPlayer('Always')
            ball:SetVizToAllies('Always')
            ball:SetVizToEnemies('Intel')
            ball:SetVizToNeutrals('Intel')
        end
        local t=stage/19
        if u.LastLaunch then
            t=math.max(0,math.min(1,(GetGameTick()-u.LastLaunch-5)/(cycle-6)))
        end
        local grow=t*t*(3-2*t)
        u.LoadedOrb:SetDrawScale(.05*ratio*(.05+.95*grow))
        chargeFX.UpdateOrb(u.OrbDisplay,ratio*math.max(.05,grow),true)
        rings(u,tick)
        tick=tick+1
        WaitTicks(1)
    end
end
begin=function(u,w)
    if u.Charging or u.Dead then return end
    u.Charging=true
    u.Sequence=(u.Sequence or 0)+1
    u:ForkThread(charge,u.Sequence,w)
end
launched=function(u,w)
    reset(u)
    local now=GetGameTick()
    LOG('Bvaal: launch unit='..tostring(u.EntityId)..' tick='..now..' deltaTicks='..(now-(u.LastLaunch or now)))
    u.LastLaunch=now
    begin(u,w)
end
local Mortar=ClassWeapon(Cannon){
    CreateProjectileAtMuzzle=flight,
    PlayFxMuzzleSequence=function(self,muzzle)
        Cannon.PlayFxMuzzleSequence(self,muzzle)
        local u=self.unit
        local flash=CreateEmitterAtBone(u,muzzle,u.Army,fx..'gga2404_impact_flash_emit.bp')
        if flash then flash:ScaleEmitter(.46) end
    end,
}
GGA0409=ClassUnit(Walker){
    -- The procedural gait emits one OnAnimCollision at each landing.
    -- A second detector would duplicate hits and fight the planted legs.
    CreateFootFallManipulators=function(self,footfall)
        return true
    end,
    Weapons={
        MainGun=Mortar,
        ChinL=ClassWeapon(Laser){BeamType=Pulse,CreateProjectileAtMuzzle=beamShot},
        ChinR=ClassWeapon(Laser){BeamType=Pulse,CreateProjectileAtMuzzle=beamShot},
        AAL=ClassWeapon(Flak){},
        AAR=ClassWeapon(Flak){},
    },
    OnStopBeingBuilt=function(self,builder,layer)
        Walker.OnStopBeingBuilt(self,builder,layer)
        self.Rotors={}
        self.Bands={}
        for i=1,3 do
            local bone='Ring'..i
            local rotor=CreateRotator(self,bone,'z')
            self.Trash:Add(rotor)
            rotor:SetAccel(320)
            self.Rotors[i]=rotor
            local band=CreateSlider(self,bone)
            self.Trash:Add(band)
            band:SetSpeed(.75)
            self.Bands[i]=band
        end
        gait.Initialize(self)
        self:ForkThread(control)
    end,
    OnKilled=function(self,instigator,kind,ratio)
        release(self)
        Walker.OnKilled(self,instigator,kind,ratio)
    end,
}
TypeClass=GGA0409

