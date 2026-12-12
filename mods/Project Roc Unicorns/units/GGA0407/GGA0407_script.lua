local Gait = import('/mods/Project Roc Unicorns/units/GGA0407/locomotion.lua')
local Base = import('/lua/seraphimunits.lua').SLandUnit
local Commands = import('/lua/sim/commands/shared.lua').UnitQueueDataToCommand
local WeaponBase = import('/lua/sim/Weapon.lua').Weapon
local Cannon = import('/lua/sim/weapons/DefaultProjectileWeapon.lua').DefaultProjectileWeapon
local PatrolCombatHold = 4

GGA0407 = ClassUnit(Base) {
    OnCreate = function(self)
        Base.OnCreate(self)
        self.LowerJoint = self.Trash:Add(CreateRotator(self, 'MountLower', 'x', -48.7, 0, 22))
        self.DeployJoint = self.Trash:Add(CreateRotator(self, 'GunDeploy', 'x', 48.7, 0, 22))
        self.LowerJoint:SetCurrentAngle(-48.7)
        self.DeployJoint:SetCurrentAngle(48.7)
    end,
    OnStopBeingBuilt = function(self, builder, layer)
        Base.OnStopBeingBuilt(self, builder, layer)
        Gait.Initialize(self)
        local weapon = self:GetWeaponByLabel('AAGun')
        if weapon then
            ChangeState(weapon, weapon.IdleState)
            self:ForkThread(function(unit)
                while not unit.Dead and not unit:BeenDestroyed() do
                    weapon:CheckMovementOrder()
                    weapon:CheckUnreachableTarget()
                    WaitTicks(2)
                end
            end)
        end
    end,
    Weapons = {
        AAGun = ClassWeapon(Cannon) {
            OnCreate = function(self)
                self.Deployed = false
                self.MoveRequested = false
                self.WeaponPackState = 'Packed'
                Cannon.OnCreate(self)
                if self.AimControl then self.AimControl:SetResetPoseTime(2) end
                self:AimManipulatorSetEnabled(true)
            end,

            -- Read intent before motion: SetImmobile prevents the motion callback
            -- from ever starting, but it does not remove the queued command.
            HasMovementOrder = function(self)
                local queue = self.unit:GetCommandQueue()
                local order = queue and queue[1]
                local info = order and Commands[order.commandType]
                local kind = info and info.Type
                if not kind or kind == 'Stop' then return false end
                -- Guard stays queued beside its target. Native motion packs us
                -- when the guarded unit moves again.
                if kind == 'Guard' then
                    return self.Moving or false
                end
                -- Target handoffs briefly clear the current target. Stay
                -- deployed through that gap, then resume patrol after the
                -- combat area has been quiet for a few seconds.
                if kind == 'Patrol' or kind == 'FormPatrol' then
                    local now = GetGameTimeSeconds()
                    if self:GetCurrentTarget() then self.LastPatrolTargetTime = now end
                    return self.Moving or now - (self.LastPatrolTargetTime or -100) >= PatrolCombatHold
                end
                if kind == 'Attack' or kind == 'FormAttack' then
                    local target = order.target
                    local pos = target and not target.Dead and not target:BeenDestroyed() and target:GetPosition()
                    if not pos and order.x and order.z then pos = {order.x, order.y or 0, order.z} end
                    if not pos and self:GetCurrentTarget() then pos = self:GetCurrentTargetPos() end
                    if not pos then return false end
                    local own = self.unit:GetPosition()
                    local dx, dz = pos[1]-own[1], pos[3]-own[3]
                    local needsApproach = dx*dx+dz*dz > self.Blueprint.MaxRadius*self.Blueprint.MaxRadius
                    if not needsApproach then
                        -- Automatic attacks replace patrol briefly. Remember
                        -- their live target even if the patrol phase has none.
                        self.LastPatrolTargetTime = GetGameTimeSeconds()
                    end
                    return needsApproach
                end
                return kind == 'Move' or kind == 'FormMove' or kind == 'AggressiveMove'
                    or kind == 'FormAggressiveMove' or kind == 'AssistMove'
            end,
            PackAndMove = function(self)
                if self.WeaponPackState ~= 'Packed' and self.WeaponPackState ~= 'Packing'
                    and not self.PackStarting then
                    self.MoveRequested = true
                    self.PackStarting = true
                    ChangeState(self, self.WeaponPackingState)
                end
            end,
            CheckMovementOrder = function(self)
                local requested = self:HasMovementOrder()
                if requested then
                    self.MoveRequested = true
                    if self.WeaponPackState ~= 'Packed' and self.WeaponPackState ~= 'Packing'
                        and not self.PackStarting then
                        self.PackStarting = true
                        ChangeState(self, self.WeaponPackingState)
                    end
                elseif not self.Moving and self.WeaponPackState == 'Packed' and not self.PackStarting then
                    if self.MoveRequested then
                        self.MoveRequested = false
                        ChangeState(self, self.IdleState)
                    end
                end
            end,

            -- Recheck only while waiting for an aimed shot. Never interrupt a
            -- salvo, charging or reload: that would bypass the firing cycle.
            CheckUnreachableTarget = function(self)
                if self.StateName ~= 'RackSalvoFireReadyState' or not self.Deployed
                    or self.WeaponPackState ~= 'Unpacked' or self.MoveRequested then return end
                if not self:GetCurrentTarget() then return end
                local pos = self:GetCurrentTargetPos()
                if not pos then return end
                local own = self.unit:GetPosition()
                local dx, dz = pos[1] - own[1], pos[3] - own[3]
                local distanceSquared = dx * dx + dz * dz
                local bp = self.Blueprint
                -- Supreme Commander Lua uses ^ for bitwise XOR, not powers.
                local minRadius = bp.MinRadius or 0
                if distanceSquared < minRadius * minRadius
                    or distanceSquared > bp.MaxRadius * bp.MaxRadius then
                    self:ResetTarget()
                end
            end,

            OnMotionHorzEventChange = function(self, new, old)
                self.Moving = new ~= 'Stopped'
                if self.Moving then self.MoveRequested = true end
                Cannon.OnMotionHorzEventChange(self, new, old)
                if new == 'Stopped' and self.WeaponPackState == 'Packed' and not self:HasMovementOrder() then
                    self.MoveRequested = false
                    ChangeState(self, self.IdleState)
                end
            end,

            IdleState = State(Cannon.IdleState) {
                Main = function(self)
                    Cannon.IdleState.Main(self)
                    -- Deploy after every completed stop, even without a target.
                    WaitTicks(3)
                    if self.unit.Gait and not self.Moving and not self.MoveRequested and not self:HasMovementOrder() and not self.Deployed then
                        ChangeState(self, self.WeaponUnpackingState)
                    end
                end,
                OnGotTarget = function(self)
                    if not self.Moving and not self.MoveRequested and not self:HasMovementOrder() and self.unit.Gait then
                        if self.Deployed and self.WeaponPackState == 'Unpacked' then
                            -- Already emplaced: retain the active aim controller
                            -- instead of entering the unpack state on every target.
                            WeaponBase.OnGotTarget(self)
                            self.unit:OnGotTarget(self)
                            if (self.Blueprint.RackSalvoChargeTime or 0) > 0 then
                                ChangeState(self, self.RackSalvoChargeState)
                            else
                                ChangeState(self, self.RackSalvoFireReadyState)
                            end
                        else
                            Cannon.IdleState.OnGotTarget(self)
                        end
                    end
                end,
                OnFire = function(self)
                    if not self.Moving and not self.MoveRequested and not self:HasMovementOrder() and self.unit.Gait then
                        Cannon.IdleState.OnFire(self)
                    end
                end,
            },

            PlayFxWeaponUnpackSequence = function(self)
                self.WeaponPackState = 'Unpacking'
                if not self.Deployed then
                    -- Plant diagonal pairs farther out, then settle the hull.
                    Gait.SetStance(self.unit, true)
                    while not Gait.StanceReady(self.unit, true) do WaitTicks(1) end
                    -- Equal and opposite angles keep the barrel horizontal.
                    self.unit.LowerJoint:SetSpeed(22)
                    self.unit.DeployJoint:SetSpeed(22)
                    self.unit.LowerJoint:SetGoal(0)
                    self.unit.DeployJoint:SetGoal(0)
                    WaitFor(self.unit.LowerJoint)
                    WaitFor(self.unit.DeployJoint)
                    self.Deployed = true
                end
                Cannon.PlayFxWeaponUnpackSequence(self)
                -- AI.NeedUnpack makes Immobile part of the engine fire gate.
                -- Remain planted while deployed. CheckMovementOrder observes
                -- queued orders before motion and packs/unlocks the unit.
                self.unit:SetImmobile(true)
            end,

            WeaponUnpackingState = State(Cannon.WeaponUnpackingState) {
                -- Keep the controller alive while the mount opens. Disabling
                -- and re-enabling it makes the visible turret jump to its aim.
                WeaponAimWantEnabled = true,
                Main = function(self)
                    self.unit:SetBusy(true)
                    if self.Blueprint.WeaponUnpackLocksMotion then
                        self.unit:SetImmobile(true)
                    end
                    self:PlayFxWeaponUnpackSequence()
                    if not self:GetCurrentTarget() then
                        ChangeState(self, self.IdleState)
                    elseif (self.Blueprint.RackSalvoChargeTime or 0) > 0 then
                        ChangeState(self, self.RackSalvoChargeState)
                    else
                        ChangeState(self, self.RackSalvoFireReadyState)
                    end
                end,
            },

            WeaponPackingState = State(Cannon.WeaponPackingState) {
                -- Losing a target does not disable a stationary deployed gun.
                WeaponWantEnabled = true,
                -- Target loss also enters this state. Keep aim alive across
                -- that transition instead of snapping the turret to reset.
                WeaponAimWantEnabled = true,
                Main = function(self)
                    -- Losing an aircraft does not collapse an emplaced AA gun.
                    if not self.Moving and not self:HasMovementOrder() then
                        self.MoveRequested = false
                    end
                    if not self.MoveRequested or self.WeaponPackState == 'Packed' then
                        self.PackStarting = false
                        if self.Deployed and self:GetCurrentTarget() then
                            ChangeState(self, self.RackSalvoFireReadyState)
                        else
                            ChangeState(self, self.IdleState)
                        end
                        return
                    end
                    -- Only a real movement/packing transition disables fire.
                    -- Keep the native enable-state cache consistent with it.
                    self.WeaponIsEnabled = false
                    self:SetWeaponEnabled(false)
                    self.WeaponCanFire = false
                    self.unit:SetBusy(true)
                    self.unit:SetImmobile(true)
                    self:PlayFxWeaponPackSequence()
                    self.unit:SetImmobile(false)
                    self.unit:SetBusy(false)
                    self.PackStarting = false
                    ChangeState(self, self.IdleState)
                end,
                OnGotTarget = function(self)
                    -- A new aircraft can arrive between native OnLostTarget
                    -- and this state's Main. Keep firing if we are not moving.
                    if self.MoveRequested and self:HasMovementOrder() then return end
                    self.MoveRequested = false
                    WeaponBase.OnGotTarget(self)
                    self.unit:OnGotTarget(self)
                    if self.Deployed and self.WeaponPackState == 'Unpacked' then
                        ChangeState(self, self.RackSalvoFireReadyState)
                    else
                        ChangeState(self, self.WeaponUnpackingState)
                    end
                end,
                OnFire = function(self) end,
            },

            PlayFxWeaponPackSequence = function(self)
                self.WeaponPackState = 'Packing'
                self.Deployed = false
                -- Keep aim active while the mount folds so the turret returns
                -- smoothly instead of snapping to its default yaw.
                self.unit.LowerJoint:SetSpeed(22)
                self.unit.DeployJoint:SetSpeed(22)
                self.unit.LowerJoint:SetGoal(-48.7)
                self.unit.DeployJoint:SetGoal(48.7)
                WaitFor(self.unit.LowerJoint)
                WaitFor(self.unit.DeployJoint)
                -- Reverse the stance transition only after the mount is down.
                Gait.SetStance(self.unit, false)
                while not Gait.StanceReady(self.unit, false) do WaitTicks(1) end
                Cannon.PlayFxWeaponPackSequence(self)
                self.MoveRequested = self.Moving or self:HasMovementOrder()
            end,
        },
    },
}
TypeClass = GGA0407
