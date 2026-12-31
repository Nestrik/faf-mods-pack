local Sin,Cos,Pi=math.sin,math.cos,math.pi
local Orb=import('/mods/Project Roc Unicorns/lua/vael_itha_phason_base.lua').GGP0401
GGP0409=ClassProjectile(Orb){
    FxTrailScale=1.8*(.085/.05),
    FxImpactLandScale=1.4,
    FxImpactUnitScale=1.4,
    OnCreate=function(self,water)
        Orb.OnCreate(self,water)
        self:SetVelocityAlign(false)
        self.Config={SpinDegreesPerSecond=65,PulseAmplitude=.055,PulsePeriodTicks=7}
        self.SpinTick=0
        self.Trash:Add(ForkThread(self.FlightVisualThread,self))
    end,
    UpdateOrbVisual = function(self, fade)
        local c = self.Config
        self.SpinTick = self.SpinTick + 1
        local angle = self.SpinTick * c.SpinDegreesPerSecond * Pi / 1800
        self:SetOrientation({ 0, Sin(angle / 2), 0, Cos(angle / 2) }, true)
        local pulse = 1 + c.PulseAmplitude * Sin(self.SpinTick * 2 * Pi / c.PulsePeriodTicks)
        self:SetDrawScale(self.Blueprint.Display.UniformScale * pulse * (fade or 1))
    end,

    FlightVisualThread = function(self)
        while not self:BeenDestroyed() and not self.Grounded do
            self:UpdateOrbVisual()
            WaitTicks(1)
        end
    end,

}
TypeClass=GGP0409
