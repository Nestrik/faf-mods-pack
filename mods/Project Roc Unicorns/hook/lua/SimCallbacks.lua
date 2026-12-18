-- Record intent only. Never replace or clear a mixed selection's native queue.
local previousOMuutCallback = DoCallback
function DoCallback(name, data, units)
    if name ~= 'OMuutPointFire' then
        return previousOMuutCallback(name, data, units)
    end
    if data and data.Cancel then
        for _, unit in pairs(SecureUnits(units)) do
            if unit.OMuutPoint then unit.OMuutPoint=nil end
        end
        return
    end
    if not data or type(data.X) ~= 'number' or type(data.Z) ~= 'number' then return end
    for _, unit in pairs(SecureUnits(units)) do
        if not unit.Dead and unit.Blueprint.BlueprintId == 'gga0408' then
            local queue = unit:GetCommandQueue()
            local index = table.getn(queue)
            local last = queue[index]
            local p = { x=data.X, z=data.Z, tick=GetGameTick() }
            if last and last.x and last.z and math.abs(last.x-data.X)<1 and math.abs(last.z-data.Z)<1 and (last.commandType==35 or last.commandType==36 or last.commandType==2 or last.commandType==4) then
                p.orderX, p.orderZ = last.x, last.z
            end
            unit.OMuutPoint = p
            LOG('OMuut explicit attack x='..tostring(p.x)..' z='..tostring(p.z)..' queue='..tostring(last and last.commandType))
        end
    end
end
