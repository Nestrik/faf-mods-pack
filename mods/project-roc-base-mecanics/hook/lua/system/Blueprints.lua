local PreviousModBlueprints = ModBlueprints
local EnergyPerMass = 100

local function SetShieldAssistCosts(shield, economy)
    local energy = shield.AssistCostEnergyPerBuildRate
    local mass = shield.AssistCostMassPerBuildRate
    -- FAF uses the owner's repair costs unless both custom rates are present.
    if energy == nil or mass == nil then
        local buildTime = math.max(economy.BuildTime or 0.1, 0.1)
        energy = 0.75 * (economy.BuildCostEnergy or 0) / buildTime
        mass = 0.75 * (economy.BuildCostMass or 0) / buildTime
    end
    shield.AssistCostEnergyPerBuildRate = energy + EnergyPerMass * mass
    shield.AssistCostMassPerBuildRate = 0
end

local HydroUpgrades = {
    { base = 'ueb1102', t2 = 'reb1202', t3 = 'reb1302', t3Time = 4950 },
    { base = 'uab1102', t2 = 'rab1202', t3 = 'rab1302', t3Time = 6000 },
    { base = 'urb1102', t2 = 'rrb1202', t3 = 'rrb1302', t3Time = 4950 },
    { base = 'xsb1102', t2 = 'rsb1202', t3 = 'rsb1302', t3Time = 4950 },
}

local ExtractorUpgrades = {
    { base = 'ueb1302', target = 'reb1402' },
    { base = 'uab1302', target = 'rab1402' },
    { base = 'urb1302', target = 'rrb1402' },
    { base = 'xsb1302', target = 'rsb1402' },
}

local function ConfigureExtractorUpgrades(units)
    for _, upgrade in ipairs(ExtractorUpgrades) do
        local base = units[upgrade.base]
        local placeholder = units[upgrade.target]
        if base and placeholder then
            local bp = table.deepcopy(base)
            bp.BlueprintId = upgrade.target
            bp.Source = placeholder.Source
            bp.TechCategory = 'EXPERIMENTAL'
            for index = table.getn(bp.Categories), 1, -1 do
                if bp.Categories[index] == 'TECH3' or bp.Categories[index] == 'SHOWQUEUE' then
                    table.remove(bp.Categories, index)
                end
            end
            table.insert(bp.Categories, 'EXPERIMENTAL')
            bp.Defense.Health = base.Defense.MaxHealth * 2
            bp.Defense.MaxHealth = bp.Defense.Health
            bp.Economy.BuildCostMass = base.Economy.BuildCostMass * 2
            bp.Economy.BuildCostEnergy = base.Economy.BuildCostEnergy * 2
            bp.Economy.BuildTime = base.Economy.BuildTime * 2
            bp.Economy.MaintenanceConsumptionPerSecondEnergy = base.Economy.MaintenanceConsumptionPerSecondEnergy * 2
            bp.Economy.ProductionPerSecondMass = 36
            bp.Economy.BuildRate = nil
            bp.Economy.BuildableCategory = nil
            bp.Economy.RebuildBonusIds = table.deepcopy(base.Economy.RebuildBonusIds or { upgrade.base })
            table.insert(bp.Economy.RebuildBonusIds, upgrade.target)
            bp.General.UpgradesFrom = upgrade.base
            bp.General.UpgradesTo = nil
            bp.General.UpgradesFromBase = nil
            bp.Description = 'Experimental Mass Extractor'
            for index, weapon in ipairs(bp.Weapon or {}) do
                weapon.BlueprintId = upgrade.target .. '-' .. index .. '-' .. (weapon.Label or 'Unlabelled')
            end
            bp.Mod = true
            units[upgrade.target] = bp

            base.Economy.BuildRate = 15
            base.Economy.BuildableCategory = { upgrade.target }
            base.Economy.RebuildBonusIds = base.Economy.RebuildBonusIds or { upgrade.base }
            if not table.find(base.Economy.RebuildBonusIds, upgrade.target) then
                table.insert(base.Economy.RebuildBonusIds, upgrade.target)
            end
            base.General.UpgradesTo = upgrade.target
            base.General.CommandCaps = base.General.CommandCaps or {}
            base.General.CommandCaps.RULEUCC_Pause = true
            if not table.find(base.Categories, 'SHOWQUEUE') then
                table.insert(base.Categories, 'SHOWQUEUE')
            end
            base.Mod = true
        end
    end
end

local function ConfigureHydroUpgrades(units)
    for _, hydro in ipairs(HydroUpgrades) do
        local base = units[hydro.base]
        if base and units[hydro.t2] and units[hydro.t3] then
            for tier = 2, 3 do
                local id = tier == 2 and hydro.t2 or hydro.t3
                local source = units[id].Source
                local bp = table.deepcopy(base)
                bp.BlueprintId = id
                bp.Source = source
                bp.TechCategory = 'TECH' .. tier
                bp.CategoriesHash = nil
                for index = table.getn(bp.Categories), 1, -1 do
                    local category = bp.Categories[index]
                    if category == 'TECH1' or category == 'BUILTBYTIER1ENGINEER' then
                        table.remove(bp.Categories, index)
                    end
                end
                table.insert(bp.Categories, 'TECH' .. tier)
                if not table.find(bp.Categories, 'BUILTBYTIER3COMMANDER') then
                    table.insert(bp.Categories, 'BUILTBYTIER3COMMANDER')
                end
                if tier == 2 then
                    table.insert(bp.Categories, 'SHOWQUEUE')
                end
                if tier == 3 then
                    for index = table.getn(bp.Categories), 1, -1 do
                        if bp.Categories[index] == 'BUILTBYTIER2ENGINEER' or bp.Categories[index] == 'BUILTBYTIER2COMMANDER' then
                            table.remove(bp.Categories, index)
                        end
                    end
                end
                bp.Defense.Health = tier == 2 and 3800 or 10600
                bp.Defense.MaxHealth = bp.Defense.Health
                bp.Economy.BuildCostMass = tier == 2 and 1000 or 3000
                bp.Economy.BuildCostEnergy = tier == 2 and 24750 or 74250
                bp.Economy.BuildTime = tier == 2 and 4000 or hydro.t3Time
                bp.Economy.ProductionPerSecondEnergy = tier == 2 and 500 or 3000
                bp.Economy.BuildRate = tier == 2 and 15 or nil
                bp.Economy.BuildableCategory = tier == 2 and { hydro.t3 } or nil
                bp.Economy.RebuildBonusIds = { hydro.base, hydro.t2, hydro.t3 }
                bp.General.UpgradesFrom = tier == 2 and hydro.base or hydro.t2
                bp.General.UpgradesTo = tier == 2 and hydro.t3 or nil
                bp.General.CommandCaps = bp.General.CommandCaps or {}
                bp.General.CommandCaps.RULEUCC_Pause = true
                bp.Description = tier == 2 and 'T2 Hydrocarbon Power Plant' or 'T3 Hydrocarbon Power Plant'
                for index, weapon in ipairs(bp.Weapon or {}) do
                    weapon.BlueprintId = id .. '-' .. index .. '-' .. (weapon.Label or 'Unlabelled')
                end
                bp.Mod = true
                units[id] = bp
            end
            base.Economy.BuildRate = 10
            base.Economy.BuildableCategory = { hydro.t2 }
            base.Economy.RebuildBonusIds = { hydro.base, hydro.t2, hydro.t3 }
            base.General.UpgradesTo = hydro.t2
            base.General.CommandCaps = base.General.CommandCaps or {}
            base.General.CommandCaps.RULEUCC_Pause = true
            table.insert(base.Categories, 'SHOWQUEUE')
            base.Mod = true
        end
    end
end

function ModBlueprints(allBlueprints)
    PreviousModBlueprints(allBlueprints)
    ConfigureHydroUpgrades(allBlueprints.Unit)
    ConfigureExtractorUpgrades(allBlueprints.Unit)

    for _, bp in pairs(allBlueprints.Unit) do
        if bp.CategoriesHash and bp.CategoriesHash.SHIELD and bp.Economy then
            if bp.Defense and bp.Defense.Shield then
                SetShieldAssistCosts(bp.Defense.Shield, bp.Economy)
            end
            for _, enhancement in pairs(bp.Enhancements or {}) do
                if type(enhancement) == 'table' and enhancement.ShieldMaxHealth then
                    SetShieldAssistCosts(enhancement, bp.Economy)
                end
            end
        end
    end
end
