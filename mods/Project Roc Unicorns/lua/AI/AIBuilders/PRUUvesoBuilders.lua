local path = '/mods/Project Roc Unicorns/lua/AI/PRUUveso.lua'
local data = import(path)
local eco = '/lua/editor/EconomyBuildConditions.lua'
local count = '/lua/editor/UnitCountBuildConditions.lua'
local function conditions(entry, mass, energy)
    return {
        {path,'Allowed',{entry.id}},
        {eco,'GreaterThanEconIncome',{entry.income,0}},
        {eco,'GreaterThanEconTrend',{0,entry.energy or 0}},
        {eco,'GreaterThanEconStorageRatio',{mass,energy}},
        {count,'UnitCapCheckLess',{0.97}},
    }
end

local engineers = {BuilderGroupName='PRU Uveso Ground Projects',BuildersType='EngineerBuilder'}
for _, entry in ipairs(data.Projects) do
    local tests = conditions(entry,entry.tier == 3 and 0.70 or 0.40,0.85)
    local category = categories[entry.id]
    if entry.id == 'gga1104' then
        category = category + categories.gga1204 + categories.gga1304
    end
    table.insert(tests,{count,'HaveLessThanUnitsWithCategory',{entry.cap,category}})
    table.insert(engineers,Builder {
        BuilderName='PRU Construct '..entry.id, PlatoonTemplate='PRU Engineer '..entry.tier,
        Priority=entry.priority, InstanceCount=1, BuilderType='Any', BuilderConditions=tests,
        BuilderData={Construction={
            BuildingTemplateFile=path, BaseTemplateFile=path, BuildStructures={'PRU_'..entry.id},
            Location='LocationType', BuildClose=false, DesiresAssist=true,
        }},
    })
end
BuilderGroup(engineers)

local factories = {BuilderGroupName='PRU Uveso Land Production',BuildersType='FactoryBuilder'}
for _, entry in ipairs(data.Factories) do
    local tests = conditions(entry,0.23,0.55)
    table.insert(tests,{count,'HaveLessThanUnitsWithCategory',{entry.cap,categories[entry.id]}})
    table.insert(factories,Builder {
        BuilderName='PRU Produce '..entry.id, PlatoonTemplate='PRU Factory '..entry.id,
        Priority=entry.priority, BuilderType='Land', BuilderConditions=tests,
    })
end
BuilderGroup(factories)

local upgrades = {BuilderGroupName='PRU Uveso Nyalia Upgrades',BuildersType='PlatoonFormBuilder'}
for _, entry in ipairs(data.Upgrades) do
    local tests = conditions(entry,0.65,0.90)
    table.insert(tests,{count,'PoolGreaterAtLocation',{'LocationType',0,categories[entry.from]}})
    local powerTier = entry.tier == 2 and (categories.TECH2 + categories.TECH3) or categories.TECH3
    table.insert(tests,{count,'HaveGreaterThanUnitsWithCategory',{0,categories.STRUCTURE*powerTier*categories.ENERGYPRODUCTION}})
    table.insert(upgrades,Builder {
        BuilderName='PRU Upgrade To '..entry.id, PlatoonTemplate='PRU Upgrade '..entry.from,
        Priority=200, InstanceCount=1, BuilderType='Any', BuilderConditions=tests,
        BuilderData={OverideUpgradeBlueprint={[4]=entry.id}},
    })
end
BuilderGroup(upgrades)

BuilderGroup {
    BuilderGroupName='PRU Uveso PriTok Support', BuildersType='EngineerBuilder',
    Builder {
        BuilderName='PRU Assist Construction', PlatoonTemplate='PRU PriTok Assist',
        Priority=900, InstanceCount=2, BuilderType='Any',
        BuilderConditions={
            {count,'LocationEngineersBuildingAssistanceGreater',{'LocationType',0,categories.ALLUNITS}},
        },
        BuilderData={Assist={AssistLocation='LocationType',AssisteeType='Engineer',
            BeingBuiltCategories={'EXPERIMENTAL','TECH3','ALLUNITS'},AssistRange=120,
            AssistUntilFinished=true}},
    },
}


BuilderGroup {
    BuilderGroupName='PRU Deployed AA', BuildersType='PlatoonFormBuilder',
    Builder {
        BuilderName='PRU ZaSlon Base Cover', PlatoonTemplate='PRU ZaSlon Position',
        Priority=1000, InstanceCount=8, BuilderType='Any',
        BuilderConditions={{count,'PoolGreaterAtLocation',{'LocationType',0,categories.gga0407}}},
        BuilderData={LocationType='LocationType'},
    },
}
