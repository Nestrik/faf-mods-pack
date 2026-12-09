# AI compatibility вЂ” 2026-12-07

## Explicit integration

Uveso and standard FAF skirmish AI personalities (including their AIX variants)
receive PRU construction, production, upgrade and assistance builder groups.
The gate excludes humans, M28, unrelated custom AI personalities and UvesoNull.
Seraphim faction and unit restrictions are checked. Existing economic thresholds
and count caps remain in effect. All 13 Seraphim blueprints are covered through
9 ground projects, 2 factory products and 2 Nyalia upgrades.

Za-Slon is now a T3 engineer-built project (cap 2). A dedicated high-priority
platoon holds its construction position as AA cover, allowing the weapon to
deploy and automatically acquire aircraft. It deliberately does not chase
aircraft with recurring move orders. This is base cover, not mobile escort.
Pri-Tok uses the existing construction-assistance plan; it has no independent
build menu. No fake EXPERIMENTAL or factory-built categories were added.

## Other AI implementations

Role categories remain available to dynamic selectors such as M28. This is NOT
a full M28 strategy adapter: engineer-built mobile T2/T3 units and the assistant
may need explicit production rules in such AIs. Their code is not modified and
no second controller is injected. Universal support for arbitrary AI mods is
not claimed. Standard category recognition alone does not prove production.

## Construction clearance

Za-Slon stays immobile while deployed: the native AI.NeedUnpack fire gate
requires that state. Releasing it after deployment prevented all shots despite
a valid target and a ready Lua weapon state. Queued movement orders are observed
before motion, then packing unlocks movement. Pri-Tok has no permanent immobility
lock; its BackUpDistance was 0, now 6. Za-Slon also explicitly uses 6.
Automatic construction clearance for deployed Za-Slon still needs live testing.

## Validation and pending game checks

The December 8 live FAF test confirmed Za-Slon fires at an enemy gunship outside
both nearby RaZlom AA radii, packs on a move order, reaches its destination,
redeploys and fires again. RaZlom AA also fires after replacing XOR-based range
checks with multiplication. Automatic construction clearance and AI production
remain unverified in-game. Remaining checks:

1. Build on a stationary deployed Za-Slon: it must fold and yield, then redeploy.
2. Repeat with idle Pri-Tok and Pri-Tok assisting construction.
3. Check ordinary move/guard orders and that moving Za-Slon cannot fire.
4. Give Seraphim Uveso sufficient economy and T3 engineers; verify construction
   of Za-Slon and Pri-Tok, stationary AA combat and construction assistance.
5. Repeat production checks with standard Adaptive AI.

Automatic clearance is an engine behavior; static checks do not prove that the
engine requests the expected nudge in every placement/assistance situation.
