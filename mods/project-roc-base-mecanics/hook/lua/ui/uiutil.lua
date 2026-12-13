local PreviousUIFile = UIFile
local hydroIcons = {
    rab1202 = 'uab1102', rab1302 = 'uab1102',
    reb1202 = 'ueb1102', reb1302 = 'ueb1102',
    rrb1202 = 'urb1102', rrb1302 = 'urb1102',
    rsb1202 = 'xsb1102', rsb1302 = 'xsb1102',
    rab1402 = 'uab1302', reb1402 = 'ueb1302',
    rrb1402 = 'urb1302', rsb1402 = 'xsb1302',
}

function UIFile(filespec, checkMods)
    local id = string.match(string.lower(filespec), '^/icons/units/(%w+)_icon%.dds$')
    if id and hydroIcons[id] then
        filespec = '/icons/units/' .. hydroIcons[id] .. '_icon.dds'
    end
    return PreviousUIFile(filespec, checkMods)
end
