local Base = import('/lua/seraphimunits.lua').SConstructionUnit
local Gait = import('/mods/Project Roc Unicorns/lua/assist_locomotion.lua')

local BuildBeams = {
    '/mods/Project Roc Unicorns/effects/emitters/assist_build_beam_01_emit.bp',
    '/mods/Project Roc Unicorns/effects/emitters/assist_build_beam_02_emit.bp',
}

GGA0406 = ClassUnit(Base) {
    OnCreate = function(self)
        Base.OnCreate(self)
        self.FocusLift = CreateSlider(self, 'Focus')
        self.FocusLift:SetWorldUnits(true)
        self.FocusLift:SetSpeed(.6)
        self.Trash:Add(self.FocusLift)
        self.DiscYaw = CreateRotator(self, 'DiscAzimuth', 'y', 0, 0, 0, 0)
        self.DiscYaw:SetSpeed(150)
        self.Trash:Add(self.DiscYaw)
        self.DiscDeploy = CreateRotator(self, 'DiscDeploy', 'x', 0, 0, 0, 0)
        self.DiscDeploy:SetSpeed(100)
        self.DiscDeploy:SetPrecedence(20)
        self.Trash:Add(self.DiscDeploy)
    end,

    OnStopBeingBuilt = function(self, builder, layer)
        Base.OnStopBeingBuilt(self, builder, layer)
        Gait.Initialize(self)
        self:ForkThread(self.FocusThread)
        if self:GetAIBrain().M28AI then
            self:ForkThread(import('/mods/Project Roc Unicorns/lua/AI/PRUM28.lua').Assist)
        end
    end,

    FocusThread = function(self)
        local time = 0
        while not self.Dead do
            local target = self.AssistTarget
            if target and not target.Dead and self.FocusRaised then
                local pivot=self:GetPosition('DiscAzimuth')
                local goal=target:GetPosition()
                local dx,dz=goal[1]-pivot[1],goal[3]-pivot[3]
                local distance=math.sqrt(dx*dx+dz*dz)
                if distance>.001 then
                    local q=self:GetOrientation()
                    local heading=math.atan2(2*(q[1]*q[3]+q[4]*q[2]),1-2*(q[1]*q[1]+q[2]*q[2]))
                    local yaw=(math.atan2(dx,dz)-heading)*180/math.pi
                    local current=self.DiscYaw:GetCurrentAngle()
                    self.DiscYaw:SetGoal(yaw-360*math.floor((yaw-current+180)/360))
                end
                self.DiscDeploy:SetGoal(math.atan2(distance,goal[2]-pivot[2])*180/math.pi)
                self.FocusLift:SetGoal(0,1.62+.024*math.sin(time*1.6),0)
            elseif not target or target.Dead then
                if math.abs(self.DiscDeploy:GetCurrentAngle())<3 then
                    self.FocusLift:SetGoal(0,.0315*math.sin(time*1.5),0)
                end
                self.DiscDeploy:SetGoal(0)
            end
            time = time+.1
            WaitTicks(1)
        end
    end,

    CreateBuildEffects = function(self, target, order)
        if self.Dead or target.Dead then return end
        self.AssistTarget = target
        self:SetBuildRate(0)
        self.FocusRaised = false
        self.FocusLift:SetSpeed(1.8)
        self.FocusLift:SetGoal(0,1.62,0)
        WaitTicks(10)
        if self.Dead or target.Dead or self.AssistTarget ~= target then return end
        self.FocusRaised = true
        WaitTicks(12)
        if self.Dead or target.Dead or self.AssistTarget ~= target then return end
        self:SetBuildRate(self.Blueprint.Economy.BuildRate)
        for index = 1, 6 do
            local lens = 'Lens' .. index
            self.BuildEffectsBag:Add(CreateAttachedEmitter(self, lens, self.Army,
                '/effects/emitters/seraphim_build_01_emit.bp'))
            for _, beam in ipairs(BuildBeams) do
                self.BuildEffectsBag:Add(AttachBeamEntityToEntity(self, lens, target, -1, self.Army, beam))
            end
        end
    end,

    StopBuildingEffects = function(self, target)
        Base.StopBuildingEffects(self, target)
        self.AssistTarget = nil
        if not self.Dead then
            self:SetBuildRate(self.Blueprint.Economy.BuildRate)
            self.FocusRaised = false
        end
    end,

    OnPaused = function(self)
        Base.OnPaused(self)
        self:StopBuildingEffects(self.AssistTarget)
    end,
}
TypeClass = GGA0406
