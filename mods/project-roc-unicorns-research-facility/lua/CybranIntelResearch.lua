local CStructureUnit = import('/lua/cybranunits.lua').CStructureUnit
local names = { 'CybranIntelResearch1', 'CybranIntelResearch2', 'CybranIntelResearch3' }
local researchLock = 'RocResearchLock'
local fireLock = 'RocResearchFire'

function LevelForEnhancement(enhancement)
    for level = 1, 3 do
        if names[level] == enhancement then return level end
    end
end

local function Eligible(unit)
    local c = unit.Blueprint.CategoriesHash
    return c.CYBRAN and c.MOBILE and c.LAND and not c.AIR and (c.TECH2 or c.TECH3)
end

-- Research intel is maintenance-free without changing the unit's other intel costs.
local function GrantIntel(unit, kind)
    local status = unit.IntelStatus
    if not status then return end
    unit.RocResearchIntel = unit.RocResearchIntel or {}
    local existing = unit.RocResearchIntel[kind]
    if existing then
        -- Some stock unit scripts apply their enhancement lock after the base
        -- OnStopBeingBuilt callback, even when research already grants intel.
        local disabled = status.AllIntelDisabledByEvent[kind]
        if disabled and disabled.Enhancement then
            existing.PreviousDisabled.Enhancement = true
            disabled.Enhancement = nil
            if table.empty(disabled) and not unit:IsIntelEnabled(kind) then
                unit:EnableIntel(kind)
                unit:OnIntelEnabled(kind)
            end
        end
        return
    end
    status.AllIntelMaintenanceFree = status.AllIntelMaintenanceFree or {}
    local disabled = status.AllIntelDisabledByEvent[kind] or {}
    unit.RocResearchIntel[kind] = {
        WasPaid = status.AllIntel[kind],
        WasFree = status.AllIntelMaintenanceFree[kind],
        PreviousDisabled = disabled,
    }
    status.AllIntel[kind] = nil
    status.AllIntelMaintenanceFree[kind] = true
    status.AllIntelDisabledByEvent[kind] = {}
    if not unit:IsIntelEnabled(kind) then
        unit:EnableIntel(kind)
        unit:OnIntelEnabled(kind)
    end
    if kind == 'Cloak' then
        -- FAF's finishing-build effects can reset the mesh in the same tick.
        unit:ForkThread(function(self)
            WaitTicks(1)
            if not self.Dead and self.RocResearchCloak and self:IsIntelEnabled('Cloak') then
                self:UpdateCloakEffect(true, 'Cloak')
            end
        end)
    end
end

local function RemoveIntel(unit, kind)
    local status = unit.IntelStatus
    local saved = unit.RocResearchIntel and unit.RocResearchIntel[kind]
    if not status or not saved then return end
    local current = status.AllIntelDisabledByEvent[kind] or {}
    current[fireLock] = nil
    for key, value in saved.PreviousDisabled do current[key] = value end
    status.AllIntelDisabledByEvent[kind] = current
    status.AllIntel[kind] = saved.WasPaid
    status.AllIntelMaintenanceFree[kind] = saved.WasFree
    unit.RocResearchIntel[kind] = nil
    if not saved.WasPaid and not saved.WasFree or not table.empty(current) then
        unit:DisableIntel(kind)
        unit:OnIntelDisabled(kind)
    end
end

local function HasActiveBeam(unit)
    for _, weapon in unit.RocResearchWeapons or {} do
        for _, info in weapon.Beams or {} do
            if info.Beam and info.Beam:IsEnabled() then return true end
        end
    end
    return false
end

local function RecloakThread(unit)
    while not unit.Dead and unit.RocResearchCloak do
        WaitTicks(1)
        local tick = GetGameTick()
        if HasActiveBeam(unit) then unit.RocResearchLastFire = tick end
        if tick - unit.RocResearchLastFire >= 30 then
            unit:EnableUnitIntel(fireLock, 'Cloak')
            break
        end
    end
    unit.RocResearchCloakThread = nil
end

local function WeaponFired(unit)
    if not unit or unit.Dead or not unit.RocResearchCloak then return end
    unit.RocResearchLastFire = GetGameTick()
    unit:DisableUnitIntel(fireLock, 'Cloak')
    if not unit.RocResearchCloakThread then
        unit.RocResearchCloakThread = unit:ForkThread(RecloakThread)
    end
end

-- Wrapping the actual muzzle operation covers projectile salvos, beam weapons,
-- and unit-specific overrides without replacing their weapon classes.
local function WatchWeapons(unit)
    if unit.RocResearchWeapons then return end
    unit.RocResearchWeapons = {}
    for index = 1, unit:GetWeaponCount() do
        local weapon = unit:GetWeapon(index)
        local bp = weapon and weapon.Blueprint
        if weapon and bp and not bp.DummyWeapon and not bp.FireOnDeath then
            table.insert(unit.RocResearchWeapons, weapon)
            local create = weapon.CreateProjectileAtMuzzle
            if create then
                weapon.CreateProjectileAtMuzzle = function(self, muzzle)
                    WeaponFired(self.unit)
                    return create(self, muzzle)
                end
            end
            local fired = weapon.OnWeaponFired
            if fired then
                weapon.OnWeaponFired = function(self)
                    WeaponFired(self.unit)
                    return fired(self)
                end
            end
        end
    end
end

local function SyncJammer(unit, unlocked)
    local disablers = unit.IntelStatus.AllIntelDisabledByEvent.Jammer
    if not unlocked then
        if not disablers or not disablers[researchLock] then
            unit:DisableUnitIntel(researchLock, 'Jammer')
        end
        return
    end

    if disablers then
        disablers[researchLock] = nil
        if not table.empty(disablers) then return end
    end
    -- The research unlock has no recharge. Do not put it in the shared intel
    -- recharge thread, which another intel change during construction can cancel.
    if not unit:IsIntelEnabled('Jammer') then
        unit:EnableIntel('Jammer')
        unit:OnIntelEnabled('Jammer')
    end
end

function SyncUnit(unit)
    if unit.Dead or not Eligible(unit) or not unit.IntelStatus then return end
    local brain = unit:GetAIBrain()
    local level = brain and (brain.RocCybranIntelResearchLevel or 0) or 0
    local t3 = unit.Blueprint.CategoriesHash.TECH3
    local jamming = level >= 1 and (t3 or level >= 2)
    local stealth = level >= 2 and (t3 or level >= 3)
    local cloak = t3 and level >= 3

    if unit.Blueprint.Intel.RocResearchJammer then
        SyncJammer(unit, jamming)
    end
    if stealth then GrantIntel(unit, 'RadarStealth') else RemoveIntel(unit, 'RadarStealth') end
    if cloak then
        unit.RocResearchCloak = true
        GrantIntel(unit, 'Cloak')
        WatchWeapons(unit)
    else
        unit.RocResearchCloak = false
        RemoveIntel(unit, 'Cloak')
    end
end

local function TrackNewUnits(brain)
    local OnUnitStopBeingBuilt = brain.OnUnitStopBeingBuilt
    brain.OnUnitStopBeingBuilt = function(self, unit, builder, layer)
        OnUnitStopBeingBuilt(self, unit, builder, layer)
        if not unit.Dead and Eligible(unit) then
            -- FAF dispatches this before the unit's derived OnStopBeingBuilt
            -- callbacks finish setting up intel and visuals.
            unit:ForkThread(function(built)
                WaitTicks(1)
                SyncUnit(built)
            end)
        end
    end
end

function SyncFacility(unit)
    local level = unit:GetAIBrain().RocCybranIntelResearchLevel or 0
    if level > 0 and not unit:HasEnhancement(names[level]) then
        CStructureUnit.CreateEnhancement(unit, names[level])
    end
end

function Unlock(unit)
    local brain = unit:GetAIBrain()
    if brain and brain.RocCybranIntelResearchFacility == unit then brain.RocCybranIntelResearchFacility = nil end
end

function Complete(brain, level)
    local previousLevel = brain.RocCybranIntelResearchLevel or 0
    if level <= previousLevel then return end
    if previousLevel == 0 then TrackNewUnits(brain) end
    brain.RocCybranIntelResearchLevel = level
    local units = brain:GetListOfUnits(categories.CYBRAN * categories.MOBILE * categories.LAND, false)
    for _, unit in units do SyncUnit(unit) end
    local facilities = brain:GetListOfUnits(categories.STRUCTURE * categories.CYBRAN, false)
    for _, unit in facilities do
        if not unit.Dead and unit:GetUnitId() == 'rfb0303' then SyncFacility(unit) end
    end
end
