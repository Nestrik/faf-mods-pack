local DummyUnit = import('/lua/sim/unit.lua').DummyUnit

KRB0001 = ClassDummyUnit(DummyUnit) {
    OnCreate = function(self)
        DummyUnit.OnCreate(self)
        self:SetCollisionShape('None')
        self:SetDoNotTarget(true)
        self:SetUnSelectable(true)
        self:SetCapturable(false)
        self:SetReclaimable(false)
    end,
}
TypeClass = KRB0001
