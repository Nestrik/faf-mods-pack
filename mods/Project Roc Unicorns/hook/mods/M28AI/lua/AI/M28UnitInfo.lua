-- GGA2404 is tactical artillery despite being a TECH3 structure.
-- Keep its real tech/size categories and correct only M28's AI role filters.
-- This optional hook runs when M28AI imports its own UnitInfo module.
do
    local tacticalArtillery = categories.gga2404
    if tacticalArtillery and refCategoryFixedT2Arti and refCategoryFixedT3Arti then
        refCategoryFixedT2Arti = refCategoryFixedT2Arti + tacticalArtillery
        refCategoryFixedT3Arti = refCategoryFixedT3Arti - tacticalArtillery

        -- These category expressions were constructed before this hook runs.
        -- Update them explicitly so firebases and threat handling agree.
        if refCategoryFirebaseSuitable then
            refCategoryFirebaseSuitable = refCategoryFirebaseSuitable + tacticalArtillery
        end
        if refCategoryDangerousToLand then
            refCategoryDangerousToLand = refCategoryDangerousToLand + tacticalArtillery
        end
        if refCategoryExperimentalLevel then
            refCategoryExperimentalLevel = refCategoryExperimentalLevel - tacticalArtillery
        end
        if refCategoryBigThreatCategories then
            refCategoryBigThreatCategories = refCategoryBigThreatCategories - tacticalArtillery
        end
    end
end

-- Assist-only unit has no build menu. Keep the stationary AA out of escort duty.
if refCategoryEngineer and categories.gga0406 then
    refCategoryEngineer = refCategoryEngineer - categories.gga0406
end
if refCategoryMAA and categories.gga0407 then
    refCategoryMAA = refCategoryMAA - categories.gga0407
end
