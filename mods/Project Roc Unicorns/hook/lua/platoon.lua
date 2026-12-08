local PreviousPRUPlatoon = Platoon
Platoon = Class(PreviousPRUPlatoon) {
    -- The AA mount needs a stationary firing window. Do not chase aircraft,
    -- reset orders every tick, or countermand engine construction avoidance.
    PRUDeployedAA = function(self)
        local brain = self:GetBrain()
        self:Stop()
        while brain:PlatoonExists(self) do
            WaitSeconds(5)
        end
    end,
}
