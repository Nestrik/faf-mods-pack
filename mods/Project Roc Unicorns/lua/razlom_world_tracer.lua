-- World-space particle ribbon. One independent anchor per projectile, rather
-- than six beams and two entities for every short section of its history.
-- ALIGN_TO_BONE selects the stationary, direction-aligned particle shader;
-- LocalVelocity=false leaves emitted positions in world coordinates.
local Entity = import('/lua/sim/entity.lua').Entity
local Root = '/mods/Project Roc Unicorns/effects/emitters/'
local ParticleLifetime = 6

local function stop(s)
    if s.done then return end
    s.done = true
    s.projectile = nil
    for _, emitter in ipairs(s.emitters) do
        emitter:SetEmitterCurveParam('EMITRATE_CURVE', 0, 0)
    end
end

function Finish(s, position)
    if not s or s.done then return end
    -- Do not warp at impact: interpolating across a final teleport can create
    -- an artificial streak. Last simulation sample is at most one tick old.
    stop(s)
end

function Run(s)
    while not s.done do
        WaitTicks(1)
        if not s.done then
            local projectile = s.projectile
            if projectile:BeenDestroyed() then
                stop(s)
            else
                local position = projectile:GetPosition()
                local previous = s.lastPosition
                local dx = position[1] - previous[1]
                local dy = position[2] - previous[2]
                local dz = position[3] - previous[3]
                local distanceSquared = dx * dx + dy * dy + dz * dz
                -- Align the ribbon with the actual travelled segment, not the
                -- projectile mesh orientation (which may lag or include roll).
                -- Keep the previous orientation when stationary; never normalize zero.
                if distanceSquared > 0.00000001 then
                    local inverseDistance = 1 / math.sqrt(distanceSquared)
                    s.anchor:SetOrientation(OrientFromDir({
                        dx * inverseDistance, dy * inverseDistance, dz * inverseDistance,
                    }), true)
                end
                Warp(s.anchor, position)
                -- Engine position vectors must not be retained by reference.
                s.lastPosition = {position[1], position[2], position[3]}
            end
        end
    end
    -- Independent of projectile.Trash. Particles complete their native colour
    -- ramp after impact, including when their position was outside the viewport.
    WaitTicks(ParticleLifetime * 10 + 2)
    for _, emitter in ipairs(s.emitters) do
        emitter:Destroy()
    end
    s.anchor:Destroy()
end

function Start(projectile)
    local anchor = Entity({Army = projectile.Army})
    anchor:SetCollisionShape('None')
    anchor:SetVizToFocusPlayer('Always')
    anchor:SetVizToAllies('Always')
    anchor:SetVizToEnemies('Intel')
    anchor:SetVizToNeutrals('Intel')
    local position = projectile:GetPosition()
    Warp(anchor, position)
    anchor:SetOrientation(projectile:GetOrientation(), true)
    local s = {
        anchor = anchor, projectile = projectile, emitters = {}, done = false,
        lastPosition = {position[1], position[2], position[3]},
    }
    for i = 1, 6 do
        s.emitters[i] = CreateAttachedEmitter(anchor, -1, projectile.Army,
            Root .. 'razlom_world_particle_' .. i .. '_emit.bp')
        -- Preserve the bright ribbon approved in the live FAF test.
        s.emitters[i]:SetEmitterParam('BLENDMODE', 3)
    end
    ForkThread(Run, s)
    return s
end
