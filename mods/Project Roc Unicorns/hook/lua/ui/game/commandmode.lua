-- Capture explicit ground attack before the UI leaves order mode.
local previousOMuutCommand = OnCommandIssued
function OnCommandIssued(command)
    local mode = GetCommandMode()
    local data = mode and mode[2]
    local target = command.Target
    local attack = command.CommandType == 'Attack' or data and (data.name == 'RULEUCC_Attack' or data.name == 'RULEUCC_AttackGround')
    local point = attack and target and target.Type == 'Position' and target.Position
    if point or (command.Clear and (command.CommandType=='AggressiveMove' or command.CommandType=='Move' or command.CommandType=='Script')) then
        for _, unit in pairs(command.Units or {}) do
            local bp = unit:GetBlueprint()
            if bp and bp.BlueprintId == 'gga0408' then
                SimCallback({Func='OMuutPointFire', Args={
                    X=point and point[1], Z=point and point[3], Cancel=not point,
                }}, true)
                break
            end
        end
    end
    return previousOMuutCommand(command)
end
