local TShieldLandUnit = import('/lua/terranunits.lua').TShieldLandUnit
local Beam = import('/lua/terranweapons.lua').TOrbitalDeathLaserBeamWeapon
local UnitQueueDataToCommand = import('/lua/sim/commands/shared.lua').UnitQueueDataToCommand

local BuilderSearchRadius = 32
local BuildRangeMargin = 2
local SiteClearance = 3

local function GetActiveBuildSite(builder, army)
    if builder.Dead or builder.Army ~= army then
        return
    end

    local economy = builder.Blueprint.Economy
    if not economy or (economy.BuildRate or 0) <= 0 or builder:IsPaused() or builder:IsUnitState('Building') then
        return
    end

    local queue = builder:GetCommandQueue()
    local order = queue and queue[1]
    local command = order and UnitQueueDataToCommand[order.commandType]
    local blueprint = command and command.Type == 'BuildMobile' and order.blueprintId and __blueprints[order.blueprintId]
    if not blueprint or not blueprint.Physics then
        return
    end

    -- Use the same footprint origin and skirt offsets as Unit:GetSkirtRect.
    local footprint = blueprint.Footprint or {}
    local physics = blueprint.Physics
    local width = footprint.SizeX or math.ceil(blueprint.SizeX or 1)
    local depth = footprint.SizeZ or math.ceil(blueprint.SizeZ or 1)
    local skirtWidth, skirtDepth = physics.SkirtSizeX or 0, physics.SkirtSizeZ or 0
    local left = order.x - 0.5 * width + (physics.SkirtOffsetX or 0)
    local top = order.z - 0.5 * depth + (physics.SkirtOffsetZ or 0)
    local right = left + (skirtWidth > 0 and skirtWidth or width)
    local bottom = top + (skirtDepth > 0 and skirtDepth or depth)

    local bx, _, bz = builder:GetPositionXYZ()
    local dx = math.max(left - bx, bx - right, 0)
    local dz = math.max(top - bz, bz - bottom, 0)
    local range = (economy.MaxBuildDistance or 5) + BuildRangeMargin
    if dx * dx + dz * dz <= range * range then
        return left, top, right, bottom
    end
end

local function FindClearanceDestination(unit, x, z, left, top, right, bottom)
    local destinations = {
        { left - SiteClearance, 0, z },
        { right + SiteClearance, 0, z },
        { x, 0, top - SiteClearance },
        { x, 0, bottom + SiteClearance },
    }

    local nearest, nearestDistance
    for _, destination in ipairs(destinations) do
        local distance = math.abs(destination[1] - x) + math.abs(destination[3] - z)
        if not nearestDistance or distance < nearestDistance then
            destination[2] = GetTerrainHeight(destination[1], destination[3])
            if unit:CanPathTo(destination) then
                nearest, nearestDistance = destination, distance
            end
        end
    end
    return nearest
end

local function ClearBuildSites(unit)
    local footprint = unit.Blueprint.Footprint
    local radius = 0.5 * math.sqrt(footprint.SizeX ^ 2 + footprint.SizeZ ^ 2)
    while not unit.Dead do
        WaitTicks(10)
        local queue = unit:GetCommandQueue()
        if (not queue or not queue[1]) and unit:IsIdleState() and unit:GetCurrentLayer() == 'Land' then
            local x, _, z = unit:GetPositionXYZ()
            local nearby = GetUnitsInRect(Rect(
                x - BuilderSearchRadius, z - BuilderSearchRadius,
                x + BuilderSearchRadius, z + BuilderSearchRadius
            ))
            for _, builder in ipairs(nearby or {}) do
                local left, top, right, bottom = GetActiveBuildSite(builder, unit.Army)
                if left and x > left - radius and x < right + radius and z > top - radius and z < bottom + radius then
                    local destination = FindClearanceDestination(
                        unit, x, z, left - radius, top - radius, right + radius, bottom + radius
                    )
                    if destination then
                        IssueMove({ unit }, destination)
                        break
                    end
                end
            end
        end
    end
end

-- A direct line from the emitter must clear terrain and intervening wall units.
-- The collision beam itself handles other physical impacts in the engine.
local function HasClearLine(weapon)
    if not weapon:WeaponHasTarget() then return true end
    local target = weapon:GetCurrentTargetPos()
    if not target then return true end
    local origin = weapon.unit:GetPosition('Turret_Muzzle')
    local dx, dy, dz = target[1]-origin[1], target[2]-origin[2], target[3]-origin[3]
    local steps = math.max(1, math.ceil(math.sqrt(dx*dx+dz*dz)*2))
    for i = 1, steps-1 do
        local t = i / steps
        if GetTerrainHeight(origin[1]+dx*t, origin[3]+dz*t) > origin[2]+dy*t+.03 then return false end
    end
    local intended = weapon:GetCurrentTarget()
    if intended and intended.GetSource and not intended:BeenDestroyed() then intended = intended:GetSource() end
    local walls = GetUnitsInRect(Rect(math.min(origin[1],target[1])-2, math.min(origin[3],target[3])-2, math.max(origin[1],target[1])+2, math.max(origin[3],target[3])+2))
    local length2 = dx*dx+dz*dz
    for _, wall in ipairs(walls or {}) do
        if length2 > .000001 and wall ~= intended and wall ~= weapon.unit and not wall.Dead and not wall:BeenDestroyed() and EntityCategoryContains(categories.WALL, wall) then
            local pos, bp = wall:GetPosition(), wall:GetBlueprint()
            local ox, oz = origin[1]-pos[1]-(bp.CollisionOffsetX or 0), origin[3]-pos[3]-(bp.CollisionOffsetZ or 0)
            local radius = math.max(bp.SizeX or 1,bp.SizeZ or 1)*.5+.1
            local dot = ox*dx+oz*dz
            local disc = dot*dot-length2*(ox*ox+oz*oz-radius*radius)
            if disc >= 0 then
                local half = math.sqrt(disc)
                local enter, leave = math.max(.001,(-dot-half)/length2), math.min(.999,(-dot+half)/length2)
                local bottom = pos[2]+(bp.CollisionOffsetY or 0)-.1
                local top = bottom+(bp.SizeY or 1)+.2
                if math.abs(dy)<.000001 then
                    if enter<=leave and origin[2]>=bottom and origin[2]<=top then return false end
                else
                    local a,b = (bottom-origin[2])/dy,(top-origin[2])/dy
                    enter,leave=math.max(enter,math.min(a,b)),math.min(leave,math.max(a,b))
                    if enter<=leave then return false end
                end
            end
        end
    end
    return true
end

UEL0210 = ClassUnit(TShieldLandUnit) {
    OnStopBeingBuilt = function(self, builder, layer)
        TShieldLandUnit.OnStopBeingBuilt(self, builder, layer)
        self.Trash:Add(ForkThread(ClearBuildSites, self))
    end,

    OnMotionHorzEventChange = function(self, new, old)
        TShieldLandUnit.OnMotionHorzEventChange(self, new, old)
        if self.Dead then return end
        if new == 'Stopped' then
            if self.TrackAnimator then self.TrackAnimator:SetRate(0) end
        elseif old == 'Stopped' then
            if not self.TrackAnimator then
                self.TrackAnimator = self.Trash:Add(CreateAnimator(self, true))
                self.TrackAnimator:PlayAnim(self.Blueprint.Display.AnimationWalk, true)
                self.TrackAnimator:SetDirectionalAnim(true)
            end
            self.TrackAnimator:SetRate(self.Blueprint.Display.AnimationWalkRate or 1)
        end
    end,

    Weapons = {
        MainGun = ClassWeapon(Beam) {
            CanWeaponFire = function(self)
                return Beam.CanWeaponFire(self) and HasClearLine(self)
            end,
            CreateProjectileAtMuzzle = function(self, muzzle)
                if HasClearLine(self) then return Beam.CreateProjectileAtMuzzle(self, muzzle) end
            end,
        },
    },
}
TypeClass = UEL0210
