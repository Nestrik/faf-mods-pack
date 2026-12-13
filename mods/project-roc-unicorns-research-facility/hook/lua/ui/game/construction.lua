local BaseGetEnhancementPrefix = GetEnhancementPrefix

function GetEnhancementPrefix(unitID, iconID)
    if unitID == 'rfb0301' then
        return BaseGetEnhancementPrefix('uel0001', iconID)
    elseif unitID == 'rfb0302' then
        return BaseGetEnhancementPrefix('ual0001', iconID)
    elseif unitID == 'rfb0303' then
        return BaseGetEnhancementPrefix('url0001', iconID)
    elseif unitID == 'rfb0304' then
        return BaseGetEnhancementPrefix('xsl0001', iconID)
    end
    return BaseGetEnhancementPrefix(unitID, iconID)
end
