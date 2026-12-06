local Gait = import('/mods/Project Roc Unicorns/units/GGA0407/locomotion.lua')
local Base = import('/lua/seraphimunits.lua').SLandUnit
local Commands = import('/lua/sim/commands/shared.lua').UnitQueueDataToCommand
local Cannon = import('/lua/sim/weapons/DefaultProjectileWeapon.lua').DefaultProjectileWeapon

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
                if kind == 'Attack' or kind == 'FormAttack' then
                    local target = order.target
                    local pos = target and not target.Dead and not target:BeenDestroyed() and target:GetPosition()
                    if not pos and order.x and order.z then pos = {order.x, order.y or 0, order.z} end
                    if not pos then return false end
                    local own = self.unit:GetPosition()
                    local dx, dz = pos[1]-own[1], pos[3]-own[3]
                    return dx*dx+dz*dz > self.Blueprint.MaxRadius*self.Blueprint.MaxRadius
                end
                return kind == 'Move' or kind == 'FormMove' or kind == 'Patrol'
                    or kind == 'FormPatrol' or kind == 'Guard' or kind == 'AggressiveMove'
                    or kind == 'FormAggressiveMove' or kind == 'AssistMove'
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
                        Cannon.IdleState.OnGotTarget(self)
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
            end,

            WeaponPackingState = State(Cannon.WeaponPackingState) {
                WeaponWantEnabled = false,
                Main = function(self)
                    -- Losing an aircraft does not collapse an emplaced AA gun.
                    if not self.MoveRequested or self.WeaponPackState == 'Packed' then
                        self.PackStarting = false
                        ChangeState(self, self.IdleState)
                        return
                    end
                    self.unit:SetBusy(true)
                    self.unit:SetImmobile(true)
                    self:PlayFxWeaponPackSequence()
                    self.unit:SetImmobile(false)
                    self.unit:SetBusy(false)
                    self.PackStarting = false
                    ChangeState(self, self.IdleState)
                end,
                -- A newly acquired target must not cancel the user's move order.
                OnGotTarget = function(self) end,
                OnFire = function(self) end,
            },

            PlayFxWeaponPackSequence = function(self)
                self.WeaponPackState = 'Packing'
                self.Deployed = false
                -- Use the native controller lifecycle, without zero-width firing
                -- arcs or a controller kept alive against its weapon state.
                self:AimManipulatorSetEnabled(false)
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
