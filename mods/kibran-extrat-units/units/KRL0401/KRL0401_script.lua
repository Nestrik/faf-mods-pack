local MobileUnit = import('/lua/sim/units/mobileunit.lua').MobileUnit
local Entity = import('/lua/sim/entity.lua').Entity
local CybranWeapons = import('/lua/cybranweapons.lua')

-- Both meshes have the Brick's original, stationary root bone.
local RootBone = 'XRL0305'

local weapons = {
    ProtonLeft = ClassWeapon(CybranWeapons.CDFHvyProtonCannonWeapon) {},
    ProtonRight = ClassWeapon(CybranWeapons.CDFHvyProtonCannonWeapon) {},
    Zapper = ClassWeapon(CybranWeapons.CAMZapperWeapon) {},
}
for i = 1, 4 do
    weapons['Sam' .. i] = ClassWeapon(CybranWeapons.CAAMissileNaniteWeapon) {}
    weapons['Flak' .. i] = ClassWeapon(CybranWeapons.CAABurstCloudFlakArtilleryWeapon) {}
end

KRL0401 = ClassUnit(MobileUnit) {
    Weapons = weapons,

    OnCreate = function(self)
        MobileUnit.OnCreate(self)
        local chassis = Entity { Owner = self, Army = self.Army }
        chassis:SetMesh('/units/xrl0305/xrl0305_mesh')
        chassis:SetDrawScale(self.Blueprint.Display.UniformScale)
        chassis:AttachBoneTo(RootBone, self, RootBone)
        chassis:SetVizToFocusPlayer('Intel')
        chassis:SetVizToAllies('Intel')
        chassis:SetVizToEnemies('Intel')
        chassis:SetVizToNeutrals('Intel')
        self.BuildChassis = self.Trash:Add(chassis)
    end,

    OnStopBeingBuilt = function(self, builder, layer)
        MobileUnit.OnStopBeingBuilt(self, builder, layer)
        self.BuildChassis:Destroy()
        local p = self:GetPosition()
        local chassis = CreateUnitHPR('krb0001', self.Army, p[1], p[2], p[3], 0, 0, 0)
        -- Align the actual mesh roots while both skeletons play the Brick gait.
        chassis:AttachBoneTo(RootBone, self, RootBone)
        self.Chassis = self.Trash:Add(chassis)
        self:UpdateChassisWalk(self.HorzMotionState or 'Stopped')
    end,

    OnMotionHorzEventChange = function(self, new, old)
        MobileUnit.OnMotionHorzEventChange(self, new, old)
        self:UpdateChassisWalk(new)
    end,

    UpdateChassisWalk = function(self, state)
        if not self.Chassis or self.Chassis:BeenDestroyed() then return end
        if state == 'Stopped' then
            if self.HullAnimator then
                self.HullAnimator:Destroy()
                self.LegAnimator:Destroy()
                self.HullAnimator = nil
                self.LegAnimator = nil
            end
        elseif not self.HullAnimator then
            local display = self.Blueprint.Display
            -- The attached chassis has no movement speed of its own.
            self.HullAnimator = self.Trash:Add(CreateAnimator(self, false))
            self.LegAnimator = self.Trash:Add(CreateAnimator(self.Chassis, false))
            self.HullAnimator:PlayAnim(display.AnimationWalk, true):SetRate(display.AnimationWalkRate)
            self.LegAnimator:PlayAnim(display.AnimationWalk, true):SetRate(display.AnimationWalkRate)
        end
    end,
}
TypeClass = KRL0401
