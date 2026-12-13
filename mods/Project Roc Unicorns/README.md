# Project Roc Unicorns

## Raider (CRL0402)

Экспериментальный гусеничный танк Cybran T2 с двумя микроволновыми башнями и ракетной ПВО Myrmidon. Перенесён из Kibran Extrat Units вместе с игровой моделью, анимацией и исходниками. Строится на земле инженерами Cybran T2/T3 и командиром с инженерным улучшением T2/T3. В меню строительства отображается в T2. Масштаб модели уменьшен вдвое, область размещения — 4 × 4. У него 20 000 здоровья, стоимость 10 000 массы и 130 000 энергии, время строительства 13 750, скорость 2,8 и урон 100 за такт каждого луча. Боевые и экономические характеристики сохранены от прежнего T4 и требуют балансировки. [Предпросмотр модели](source-assets/CRL0402/preview.png). Меню, строительство, размеры и поведение в матче требуют проверки.

## Fourfold (UEL0213)

Мобильная экспериментальная ракетная установка ПВО UEF уровня T2, собранная из трёх предоставленных GLB: шасси, пускового блока и одного колеса. Восемь колёс установлены на отдельные кости и вращаются циклической SCA во время движения. Пусковой блок в исходной позе сложен; при захвате цели штатный `WeaponUnpacks` поднимает его за 3 секунды и ждёт завершения анимации до первого выстрела, как у штатной UEL0304. После прекращения огня анимация проигрывается обратно. Четыре точки выпуска следуют за блоком; залп из четырёх собственных перехватываемых тактических ракет. Размер строительства 2×4; строится на земле инженерами UEF T2/T3 и командиром с инженерным улучшением T2/T3. Баланс предварительный.

Игровая модель, анимации, иконка и снаряд находятся в `units/UEL0213`, `icons/units`, `textures/ui/common/icons/units` и `projectiles/UEL0213Rocket`. Исходные GLB и воспроизводимый экспорт — в `source-assets/UEL0213`. Геометрия и файлы проверены локально, но в матче не запускались; отдельно проверить сборку, отображение иконки, вращение колёс, развёртывание и запрет раннего выстрела, траектории всех четырёх ракет, обратное складывание и поведение M28AI. Поворот передних колёс и выдвижные опоры в этой сборке ещё не анимированы, поскольку их нет отдельными деталями в предоставленных GLB.

Fourfold: пусковой блок удлинён до земли в вертикальной позе и до блока за кабиной в походной. Квадратное сечение 1,181×1,181, четыре круглые трубы; крепление вынесено за корму, обновлены точки выпуска, 90-градусная анимация и иконка. Размер footprint остаётся 2×4. Контакт на ровной плоскости проверен по SCM, адаптация к неровному грунту отсутствует; в игре ещё не проверено.

Ракета теперь наследует TMissileCruiseProjectile, имеет TACTICAL/MISSILE, здоровье 1 и стандартную сферу столкновений: фильтр штатной UEF ПРО допускает такую цель. При выпуске оружие задаёт вертикальную скорость (0,10,0); первые 10 тиков поворот отключён, затем штатный TacticalMissileComponent управляет подъёмом, поворотом и заходом на цель. Гравитация отключена, слежение за целью включено, скорость растёт до 20. Проверено по локальным исходникам FAF и значениям blueprint. В матче необходимо подтвердить строго вертикальный выпуск из каждой трубы, попадания на дальностях 30 и 143, перехват ПРО, интервалы и масштаб взрыва. Предыдущие файлы сохранены в source-assets/UEL0213/archive/before-tactical-missiles-2026-11-21.

Fourfold: масштаб модели ракеты увеличен с 0,88 до 1,76, урон одной ракеты — с 1100 до 4400. Изменения проверены по файлам, в матче не проверялись.


После залпа Fourfold использует штатное складывание мобильной артиллерии: отдельное состояние перезарядки стойки отключено, скорострельность задана RateOfFire 10/180. Точный интервал между залпами и выполнение команды движения требуют проверки в матче.

Текущий урон — 2200 за ракету. Дальность — 30–240, оружие автоматически выбирает воздушные цели. Ракета сохраняет слежение за целью, её максимальная скорость — 40. При потере цели ракета до трёх секунд ищет ближайшую обнаруженную вражескую авиацию в радиусе 60 вокруг себя и может переключиться на неё; после переключения время полёта ограничено шестью секундами, а срок от запуска — 30 секундами. Если цель не найдена, ракета исчезает. При попадании в авиацию радиус урона — 4, при случайном наземном попадании — 2,5. Перехват ПРО, преследование движущейся авиации, площадной урон и попадания на максимальной дальности требуют проверки в матче.

This mod is a home for gameplay and balance changes to the Seraphim faction. It currently adds a compact, upgradeable T1 → T2 → T3 mass fabricator line, a T4 shielded power generator, one T2 hover assault tank, two Seraphim T3 artillery installations, a T3 point-defense turret, a T1 mobile missile launcher, and a prototype T2 mobile directional shield.

`GGA0402` Itha-Suun and `GGA0403` Itha-Vael are included in the independent
[Seraphim Additional Units](../seraphim-extra-units/README.md) mod on 25 October 2026.
These two tanks are no longer included here. GGA2404 Vael-Itha remains in
Project Roc Unicorns. Both mods can be enabled together.

## UEF: Thunderstorm missile launcher

`NEL0208` **Thunderstorm** перенесён из UEF Extra Unit; для его работы этот мод не требуется.

Thunderstorm — экспериментальная ракетная установка T2. Строится инженерами UEF T2/T3 и командиром UEF с инженерным улучшением T2/T3; на заводах недоступна. В мод подключена переработанная модель по предоставленному GLB: гусеничные ленты с циклом движения, автономный сенсорный модуль и пакет из 48 труб на поворотной платформе. Пусковой блок наклоняется вокруг заднего нижнего шарнира; две опоры сближены к центру поворотной платформы и соединены общей осью. Две точки выстрела следуют за блоком. Текстуры брони обновлены по референсам ОФЗ: голубовато-стальной металл, неравномерные тёмные пятна, панели, решётки, сварные швы и следы износа; цвет игрока сохранён. Траки перерисованы по референсу Fatboy: секции с металлическими кромками и стыками; используются собственные текстуры. Исходники модели и подготовленные ракурсы находятся в `source-assets/NEL0208`. Создана иконка строительства; оружию заданы приоритеты наземных юнитов и построек. По скриншоту со стандартной камерой площадка предварительно смещена на X = -0,5, Z = -1; смещение и автоматический захват цели требуют проверки в новом матче. Дальность стрельбы 50–180; взрывы повреждают и союзные войска. Скорость ракет увеличена для новой дальности; попадания на предельных дистанциях требуют проверки в матче. Стоимость — 3600 массы и 14000 энергии, время строительства — 15000 единиц работы. Стоимость, здоровье и параметры залпа предварительные.

Модель и настройки Thunderstorm требуют проверки в игре: размер выделения, строительство инженерами и командиром, отображение иконки, автонаведение на наземные цели, движение гусениц, положение установки и точек выстрела при наведении, попадания и яркость эффектов, точность интервалов (симуляция дискретная), разброс, баллистика и реальная перезарядка. По локальному коду M28AI экспериментальная наземная установка исключена из обычной категории непрямого огня и попадает в категорию Fatboy; строительство инженерами в логике ИИ отдельно не подтверждено. Фактический выбор и поведение M28AI не проверены и могут быть неподходящими.

## Aeon: Gemini missile defense

`AEM2301` **Gemini** is a prototype T3 Aeon missile defense transferred from
AeonMissileTurret. It retains its model, textures and weapon script:
two missiles per salvo, 2,400 damage each with a splash radius of 2, range 8–136, a nominal 10-second
cycle between salvos, 1,800 health and a cost of
3,000 mass / 22,000 energy / 1,600 build points. Its blueprint lists Aeon T3
engineers and appropriately upgraded commanders as builders. Balance is provisional.

Its game LOD0 uses the 3,000-triangle optimized mesh, retaining the original
five-bone skeleton and muzzle positions. The original SCM and conversion script
are archived under `source-assets/AEM2301`. The model is scaled to 156% of its original size and uses
an Aeon ground decal; the 1×1 footprint is unchanged. These changes still require
in-game checks, especially aiming and ground-decal placement.

The model and textures derive from the stock UAB2101 by Gas Powered Games.
The original sources, package notes and file validation are preserved in
[source-assets/AEM2301](source-assets/AEM2301/). A build icon based on the model preview is included; there is no optimized LOD1. The transferred unit has not been tested in a
match; construction, aiming, both muzzles, projectile flight and damage still
need verification. M28AI selection is not established.

## T4 experimental power generator

`GGA1401` **Uya-Iava** produces **15,000 energy/s** and carries a **26,000 HP shield dome, size 12**, with no energy upkeep. Its hull has **24,000 HP**. It costs **12,500 mass / 90,000 energy / 11,000 build points**. It uses exactly the stock Seraphim T3 generator's **8×8 construction skirt**, **5×5 footprint** and skirt offsets. Build it with Seraphim T3 engineers or commanders with T3 engineering. Its original rounded metallic model has an open energy throat, five tall petals, eleven lower petals, six root pods and three orbiting Seraphim shards. Two fragments travel clockwise and one counterclockwise, viewed from above, with a 32-second orbital period. Player-color inlays, two SCM LODs, core rotation, vertical drift and a custom construction icon are included.

The 2026-10-21 visual revisions replace the wide platter with a compact foundation and five tall, rounded swept petals like the stock T3 generator, then add two tiers of lower leaves and replace the floating calderas with closed, curved metallic shards. The 2026-10-22 addition places two more irregular islands above the crown: a central island spins clockwise in place once per 16 seconds, while a smaller satellite circles it counterclockwise once per 32 seconds, viewed from above. The original three orbiting shards remain. Visuals retain the stock XSB1301 ground-circle tarmac and `ST3PowerAmbient` rising light/ring/distortion effects, referenced directly from the game. Prior models are archived in the unit's source directory. Particle effects and orbital animation still require in-game verification.

The shield regenerates **1,000 HP/s after 3 seconds** and takes **10 seconds** to recharge after collapse or **5 seconds** after energy depletion. Power remains active when the shield is toggled off. The reactor retains standard T3 power adjacency. Destruction of a completed reactor releases the stock **Othuy residual-energy storm**, using Ythotha's spawn method and effects. Ordinary explosion visuals, blast damage, flying debris and explosion sounds are disabled; reclaimable wreckage remains. Unfinished construction and normal reclaim do not spawn a storm. It is a separate experimental build, not a T3 upgrade. [Model, balance, source checks and limitations](source-assets/GGA1401/README.md).

Optional M28AI v327 hooks recognize the reactor as power and allow replacing a normal Seraphim T3 generator choice when income reaches **80 mass/s and 10,000 energy/s**, stored mass is at least **5,000**, energy storage is at least **50%**, and no reactor exists. The original builder/restriction checks remain active; choices have a 60-second cooldown. Cheapest-only requests retain the ordinary generator. No false TECH3 or mass-production categories were added. File checks and exported-SCM previews do not confirm game behavior or actual AI selection. This unit has not yet been tested in a local match.

## Mass fabricator line

Each tier uses its corresponding model set originally from `seraphim_t1_fabricator`: T1 uses `zsb1106`, T2 uses `zsb1206`, and T3 uses `zsb1306`. Their two LODs, textures, and active work animations are stored inside this mod under each unit's folder. Placement uses the native 2×2 skirt and its `-0.5` offsets, without an explicit `Footprint` field. At full output, T1 uses 300 energy/s, T2 uses 400 energy/s, and T3 uses 2,700 energy/s.

The T1 fabricator is buildable by Seraphim engineers at T1–T3 and by commanders only after they reach T2, following the Hydrocarbon Power Plant builder categories. T1 and T2 have `BuildRate = 10`, matching the Hydrocarbon upgrade example, so they can perform their own next-tier upgrades; T3 is the final tier.

The build costs, build points and energy upkeep for the custom Seraphim line are listed below:

| Tier | Mass | Energy | Build points | Mass production | Energy consumption |
| --- | ---: | ---: | ---: | ---: | ---: |
| T1 | 36 | 360 | 60 | 2/s | 300/s |
| T2 | 900 | 5,400 | 900 | 6/s | 400/s |
| T3 | 4,600 | 31,625 | 2,875 | 18/s | 2,700/s |

The stock Seraphim T2 fabricator blueprint `XSB1104` is removed from the active unit blueprint table. The stock T3 fabricator `XSB1303` remains available alongside the mod's custom T3 fabricator.

## T3 point defense

Vothuun (`GGA2401`) has been removed. Its old archived blueprint under
`source-assets/material-adjustment-2026-10-22/archive/units/` was also removed:
FAF searches mod directories recursively for `.bp` files, including archives.

Adds `GGA2301`, a T3 direct-fire point-defense turret based on the stock Seraphim T2 `XSB2301` Uttaushala. Its Prism Spire model was rebuilt from the 2026-10-20 reference: six plated feet, three curved open frames, a floating double-point player-color crystal, an equatorial ring and a short beam lens. It has two mesh LODs and a 512×512 material atlas with polished silver armor, reflective gunmetal mechanisms, chrome borders and player-color lights/inlays. Paired flowing contours and nested oval markings follow the stock Seraphim material references; high SpecTeam reflection/specular values provide the metallic finish. A one-second activation gently opens the frames; idle slowly rotates and bobs the crystal. Decorative animations do not key the weapon's aiming or muzzle bones. The weapon keeps the stock ultrachromatic beam firing timing and sound cues. It is buildable by T3 Seraphim engineers and commanders, and has upgraded T3 durability and damage: 6,500 HP, 2,000 mass / 17,600 energy / 2,000 build-time cost, 24 vision, 60 range, and 175 beam damage. The rebuilt model still needs local-match visual and tracking confirmation.

## T3 ball-lightning artillery

`GGA2404` **Vael-Itha** is back in Project Roc Unicorns. This stationary T3
ball-lightning artillery is buildable by Seraphim T3 engineers and commanders
with T3 engineering. Its model, textures, icons, projectiles, army-colored
particle effects and authoring sources are all supplied here. The correction
restores ownership and asset paths. Additional Units is not required.

The optional M28AI hook classifies GGA2404 as tactical artillery,
while retaining their real TECH3 categories. [Vael-Itha source and current
parameters](source-assets/GGA2404/README.md) · [History](docs/VAEL_ITHA.md).
The PR #3 integration replaces custom fire gating and unit-owned economy events
with native Phason charging and fire-ready states. The first 2,000-energy charge
starts after construction without a target; independent gondola/charge visuals
cannot block firing. Charge and flight use this mod's independent phason sphere, trails and
impacts at half scale. High arc, range 35–150, combat values, dark DDS/SCM and the
three-second ground-lightning hazard are retained. The October 25 continuous
hover repair (±0.08 game units over four seconds) is preserved. During shortages
the visual can finish growing while native payment still blocks firing.
[Weapon integration and validation limits](docs/VAEL_ITHA_WEAPON_REBUILD.md).
No new match was run.

## T1 mobile missile launcher

Adds the `GGA0101` **Thuunar** Seraphim T1 mobile long-range missile launcher, buildable from Seraphim T1–T3 land factories. The 2026-10-21 visual rebuild replaces the borrowed T2 `XSL0111` mesh and reload clip with an original compact two-track carrier and a newly modeled open, inclined twin-leaf launch cradle inspired by the same launcher. Its lower, simpler chassis omits the T2 unit's broad three-prong hull and tall rear fins. Rounded silver-steel armor carries thin player-color lines and crop-circle engravings, using the native `Seraphim` material channels. Two SCM LODs, three 512×512 material maps, a skeleton-compatible reload animation and a new transparent build icon are included.

Destroyed Thuunars use an explicit reclaimable prop with their own damaged SCM LODs, collapsed chassis, broken launch rail and scorched texture. `Wreckage.UseCustomMesh = true` tells FAF to retain this prop's mesh instead of substituting an automatically generated unit wreck mesh. Reclaim multipliers remain unchanged. The script uses the standard `SLandUnit` and `SLaanseMissileWeapon`; the stock projectile, firing cycle, 350 hull HP, 45 range, 85 missile damage, 90 mass / 800 energy and 450 build points are preserved.

The model, DDS mipmaps, bone bindings, reload clip and custom wreck path were checked from files, with previews rendered from the exported SCM and DDS. Loading, firing, track appearance, destruction and reclaim have **not** been tested in a match. [Model sources, regeneration and verification notes](source-assets/GGA0101/README.md).

## T2 mobile directional shield

Adds the prototype `GGA0102` Thuum Bulwark, now a **T2** unit buildable from Seraphim T2–T3 land factories, with the T2 strategic shield icon. Its existing blueprint ID is retained. It reuses the stock mobile shield generator model and standard shield behavior, with a custom curved forward panel and box collision volume intended to protect units behind it.

Starting balance: **250 hull HP**, **5,000 shield HP**, **300 mass / 2,400 energy / 1,200 build points**, **90 energy/s** while enabled, **60 shield HP/s** regeneration after a **3-second** damage-free delay, **30-second** recharge after shield depletion, and **5-second** recharge after energy depletion. Forward/reverse speed is **3.5**, vision is **20**, and transport class remains **2**. Panel geometry and collision dimensions are unchanged.

The baseline was checked against the local FAF `units.nx5` and upstream [UEF Parashield](https://github.com/FAForever/fa/blob/develop/units/UEL0307/UEL0307_unit.bp), [Aeon Asylum](https://github.com/FAForever/fa/blob/develop/units/UAL0307/UAL0307_unit.bp), and [Seraphim Athanah](https://github.com/FAForever/fa/blob/develop/units/XSL0307/XSL0307_unit.bp). The stock T2 shields have 3,000–3,500 shield HP and cost 220 mass; Athanah is T3 with 10,000 shield HP at 720 mass. Thuum trades all-around coverage for a stronger forward panel, at a higher cost and energy upkeep than either stock T2 shield. Its weak hull remains vulnerable from the flanks and rear. Balance is provisional; facing, projectile interception, appearance and actual M28AI use still need local-match verification. No match was run for this conversion.

## Files

- `hook/lua/system/Blueprints.lua` — removes the stock T2 Seraphim fabricator blueprint; the stock T3 remains available.
- `units/GGA1104`, `units/GGA1204`, `units/GGA1304` — new T1, T2, and T3 fabricator blueprints and scripts, with their model assets.
- `units/GGA2301` — Ishal-Thar point defense, model, textures and animations.
- `source-assets/GGA2301` — Ishal-Thar source and generator.
- `units/GGA2404`, `projectiles/GGP2404`, `projectiles/GGP2404Charge` — Vael-Itha artillery and its projectiles.
- `effects/emitters/ball_*`, `textures/particles/ball_army_ramp.dds`, `lua/vael_itha_effects.lua` — Vael-Itha army-color lightning effects.
- `units/GGA0101` — T1 mobile missile launcher blueprint, script, original meshes, textures and reload animation.
- `props/GGA0101_wreck` — explicit reclaimable Thuunar wreck prop, damaged meshes and scorched texture.
- `units/GGA0102` — T2 mobile shield blueprint, script, and custom shield mesh.
- `icons/units/GGA*_icon.dds` and `textures/ui/common/icons/units/GGA*_icon.dds` — custom unit icons.
- `source-assets/GGA0101` — independent Thuunar model generator, editable OBJ, material sources, SCM previews and previous configuration archive.
- `source-assets/GGA0102` — source geometry and generator for the custom shield panel.

## Installation

### Material adjustment — 22 October 2026

The custom unit hulls received darker materials to sit closer to stock
Seraphim buildings: reduced albedo brightness and reflection, with metallic
gloss and player-color details retained. GGA1104/GGA1204/GGA1304 receive original
steel/gunmetal Seraphim textures, fine concentric inlays and the native Seraphim
shader, keeping their meshes and animations. The reused stock GGA0102
hull is unchanged. [Sources, original-material backup and DDS/SCM comparisons](source-assets/material-adjustment-2026-10-22/README.md).
File checks and rendered previews were performed; in-game appearance still
needs confirmation in a new local match.

Copy the entire `Project Roc Unicorns` folder into the FAF data `mods` directory and enable **Project Roc Unicorns**.

## M28AI compatibility

The original role audit used the locally installed M28AI v327. The T1 missile launcher now has the standard `SILO` role, and the T2 mobile
shield is available from T2–T3 land factories. The existing fabricator and T3 point
defense categories already match M28AI's economic and defensive filters.

An optional hook in this mod classifies `GGA2404` as tactical artillery for M28AI,
including its firebase/threat filters, while preserving its real T3 technology and
size. M28AI's own files are not modified and it is not a required dependency.
The stock AI's decisions about when to build units remain relevant: in particular,
its normal fabricator construction task targets T3, and mobile shield production
starts with T2 factories. No early T1/T2 fabricator strategy was added.

See [the complete role audit and limitations](docs/M28AI_COMPATIBILITY.md).
Source/category checks do not confirm actual M28AI behavior in a local match.


Local v5 land-placement adjustment for Vael-Itha GGA2404: LAND category and
MaxGroundVariation 1.1 (matching stock Seraphim T3 artillery), preserving the
4x4 build skirt and all combat/model parameters. Water building remains disabled.
This addresses a likely overstrict terrain-placement condition; new game
placement verification is pending.

## Cybran: Iron Nest

`GRB2401` Iron Nest is an experimental amphibious mobile Cybran artillery unit, configured to travel along the seabed. Underwater movement and weapon behavior require in-game verification. It has **22,000 health**, **0.5 regeneration**, **50 vision**, and **2 movement speed**. It costs **11,000 mass / 340,000 energy / 8,000 build time** and can be built by a Cybran T3 engineer or a commander with T3 Engineering.

Its weapon uses FAF's automatic targeting priorities, preferring land mobile units and retaining other valid surface targets. Its firing range remains 60–190; targets must be detected and the obstruction guard can block a shot. The collision box uses the stock Monkeylord's dimensions and vertical offset, while footfall damage remains active. This smaller box also changes where projectiles can hit; movement through small units and targeting require in-game verification.

The twin guns fire **8,900 damage per shell** at **60–190 range**, with one second between guns and a **10-second** cycle between salvos. Turret yaw speed is **15 degrees/s** and `FiringRandomness = 1.5`, half the local Gunther's value of 3.0. Splash radius remains **8**. Four native footfall detectors use the `ExperimentalFootfall` damage type at **1,000 damage**, radius **1**. During the 3-second death animation the chassis drops and the legs spread; at 2.4 seconds a **4,500 damage**, radius **4** impact is applied. A fully healthy wreck created by native destruction rules has **15,000 mass**; normal FAF overkill and incomplete-build conditions still apply.

The obstruction guard estimates a parabolic trajectory from the aimed direction and target, sampling terrain and testing visible hostile units' collision bounds. This is not the engine's own projectile simulation: it does not guarantee interception of every terrain feature, shield, prop, hidden object or moving target, and its behavior must be checked in a match. The model derives from the supplied SiegeWalker; source and preview files are in [source-assets/GRB2401](source-assets/GRB2401/). The footprint, selection indicator, movement, footfall, gun aiming, obstruction guard, fall damage, wreck creation and performance of the model still require in-game verification.

For development notes see [Cybran unit development](docs/CYBRAN_UNITS.md).

The 3 November tower revision stretches the shaft to twice its original height
while retaining a rounded, attached crystal. Its round base now fits edge to
edge within the 3×3 world-unit building square. Both LODs, the muzzle pivot,
collision height and construction icons were updated. The exported meshes and
preview were checked; the revised proportions and firing still need a match.

## Halo Nest и рой


Halo Nest имеет продольную гондолу, семь боковых и носовых сфер и кристалл с
электрическими разрядами. У него 8 000 здоровья и купольный щит на 30 000 здоровья;
перезарядка разрушенного щита занимает 20 секунд, потребление энергии — 900/с.
Стоимость — 15 000 массы, 275 000 энергии и 42 000 единиц времени постройки.
Он автоматически выпускает бесплатно по одному дрону за 3 секунды, до 20
одновременно, и восполняет потери. Дроны обладают 150 здоровья и максимальной скоростью
24, ищут обнаруженные наземные, воздушные цели и здания в радиусе 35 от танка, преследуют их и при сближении
взрываются на 2000 урона с радиусом 3. Без цели они направляются по круговым
траекториям радиусом от 3 до 12 вокруг танка. Точки орбиты обновляются каждую секунду и расположены впереди по окружности,
чтобы дроны могли начать движение и следовать за танком. При гибели носителя рой исчезает.
Дроны выглядят как шаровые молнии с электрическими искрами. Их выделение отключено;
они сохраняют воздушную категорию и уязвимость. Визуальный взрыв усилен,
урон и радиус урона не изменены. Ускорение и поворот заданы высокими значениями;
максимально допустимые значения движка не установлены.
Выпуск, дальность поиска и баланс танка являются начальными настройками.

Модели созданы в `source-assets/NEA0401`, игровые SCM и карты находятся
в соответствующих папках `units`. Фактическая форма траекторий зависит от
навигации, скорости дронов и движения танка. Модели и логика ещё не проверены
в игре: в частности, нужны проверка атаки воздушных целей, ПВО, строительства,
передачи и уничтожения танка, купола и поведения M28AI. Категории строителей
сверены с локальными blueprint Aeon; реальный `CanBuild` в матче не проверен.
Танк без стандартного оружия не обязательно будет выбран M28AI как боевой юнит.

## Возвращены Dush’Nai и Sha’Veyr

Эти два юнита со всеми ресурсами возвращены из Additional Units. Их игровые характеристики и бинарные ресурсы сохранены. Itha-Suun и Itha-Vael остаются в отдельном моде.


## T2 hover assault tank

`GGA0401` **Dush'Nai** replaces the original Itha-Yen model with an eight-petal
hover hull and paired floating gondolas. It has reflective dark steel, army-color
ornaments and fixed violet ring lining. Two optimized SCM LODs share a 16-bone
rig. Its construction icon now depicts this model.

One main gun fires a fast phason sphere with a Seraphim trail at **80 range**, dealing **2,000
damage** with **4 splash radius**, **1-second muzzle charge** and `RateOfFire =
0.3`. Projectile speed is **70**. The four inherited AA weapons and AA metadata are removed. Ground/water
speed remains **3.6**, reverse **2.5**. Durability is **6,000 hull HP** plus a
**14,000 HP personal shield**, regenerating **1,000 HP/s after 5 seconds**.
It costs **4,800 mass / 60,000 energy / 4,000 build points** and is available
to Seraphim T2 and T3 engineers and commanders with the corresponding engineering upgrade.
These balance and T2 availability changes have not yet been tested in a match.

After a shot the gondolas close, electrical links intensify, the original phason
model grows between the rings and the gondolas reopen. A full sphere waits for a
target. A blocked terrain corridor is rejected before the native salvo/clock;
the weapon searches actively known enemies with clear paths using its original
priorities. A path closing during charge cancels discharge and its clock. No
player orders, vision radius or projectile damage behavior are changed.

User checks confirm building, movement, firing, accepted charge animation and
AA removal. Latest blocked-target/progress recovery and the new icon have file
and mocked-state checks, with fresh match verification pending. Source/rebuild
instructions: [approved hover model](source-assets/GGA0401/approved-hover/README.md).


`GGA2302` **Sha'Veyr** is a separate T3 twin-comet defense with range 80.
It is buildable by Seraphim T3 engineers and commanders; its projectile,
effects, model and wreck are included. [Details](docs/ShaVeyr-GGA2302.md).

## December 2026 Seraphim update

See [Seraphim changes and validation](docs/seraphim-update-2026-12-06.md). This includes Pri-Tok and Za-Slon, current RaZlom and GroKhot effects, AI-Uveso support and user-authored Za-Slon materials.

## Sonic

Экспериментальный танк UEF T2 с направленной антенной и персональным куполом. Создаётся инженерами UEF T2/T3 и командиром UEF с инженерным улучшением T2/T3; размер строительства 2×3. У антенны отдельные кости горизонтального и вертикального наведения, точка луча находится на конце центрального излучателя. Наземные и воздушные цели; перед выстрелом проверяются рельеф и стены, штатный луч обрабатывает столкновения. Проверка не является полным тестом всех препятствий и поведения поиска цели.

Персональный щит `PersonalBubble` защищает сам танк и выдерживает 7000 урона. У корпуса 9000 здоровья. Базовый урон луча составляет 45 при дальности 55. Скорость танка — 2,2, стоимость постройки — 2600 массы и 18000 энергии. Баланс, размеры щита и попадания требуют проверки в матче.

Шасси взято из предоставленного GLB и упрощено; слитая верхняя установка заменена новой геометрией тарелки и платформы по модели, чтобы разделить управление костями. После замены шасси на перетекстурированную модель Meshy в SCM 4880 треугольников и 5078 записей вершин. Визуальные проверки SCM, включая расчётные поворот и наклон, находятся в `source-assets/UEL0210`. Геометрия и материалы предварительные; гусеницы не анимированы. Демонстрационная анимация GLB предназначена для редактора; в игре кости поворачиваются штатным механизмом наведения оружия, отдельный SCA их не анимирует.

Состав категорий соответствует наземному экспериментальному юниту с прямым огнём, ПВО и щитом. В локальном M28AI он попадает в категории `refCategoryLandExperimental` и `refCategoryMobileDFLand`; решение ИИ строить его и фактическое `CanBuild` в матче не проверены. В игре отдельно проверить обнаружение, иконку, строительство, движение, поворот и наклон, точку и направление луча, воздушные цели, препятствия, личный щит, баланс и ошибки в логе.

15 ноября: на почти горизонтальных участках корпуса объединены близкие по наклону грани с сохранением границ UV и материалов; 577 треугольников удалено. Три игровые DDS побайтно совпадают с предыдущей версией, скелет не изменился. Исходная игровая модель и генератор сохранены в source-assets/UEL0210/archive/before-horizontal-simplification-2026-11-15. Проверены ракурсы SCM и расчётные позы; в игре не проверено.

## Замена шасси 17 ноября 2026

В Sonic подключено шасси из `meshy-retexture/chassis_repaint.glb` с перерисованной текстурой. Старая основа полностью заменена, платформа и антенна сохранены. Основание платформы совмещено с палубой; вся антенна и соответствующие кости опущены на 0,06896 игровой единицы. Иерархия костей сохранена, точка луча следует за антенной. Размер строительства остаётся 2×3.

Игровой SCM содержит 4880 треугольников и 5078 записей вершин, из них новое шасси — 1500 треугольников. Материалы собраны в атлас 1024×1024; разрешение участка шасси 512×512. Обновлены игровая модель, материалы и значок строительства. Проверены ракурсы SCM и расчётные позы наведения. В матче новая версия не проверялась. Предыдущая модель сохранена в `source-assets/UEL0210/archive/before-meshy-chassis-2026-11-17`.

## Катки и движение гусениц

Катки на текстуре уменьшены: ряд занимает 0,90 длины исходной модели, масштаб проекции по высоте снижен с 0,32 до 0,24. Добавлены 60 простых траков, по 30 на сторону. В SCM 5600 треугольников и 64 кости; SCA содержит 121 кадр и 61 кость (корень и траки), длительность цикла около 2,953 с при скорости 2,2. Событие движения запускает аниматор, остановка ставит скорость анимации в ноль; направление задаётся штатным SetDirectionalAnim. Кости наведения исключены из SCA. Файловая проверка подтвердила совпадение конечных поз цикла и корректные числовые данные. Рендер SCM проверен; фактическое движение, задний ход, повороты и контакт ленты с корпусом требуют проверки в игре. Траки создаёт animated_tracks.py при экспорте SCM, в редакторском GLB они не добавлены. Предыдущая версия находится в source-assets/UEL0210/archive/before-moving-tracks.


Sonic: плотность столкновений повышена до 45000 узким хуком после стандартной обработки FAF (здоровье не меняется). Добавлены штатные следы гусениц на подходящей поверхности; размер и частота взяты по примеру UEF и подогнаны под шасси. Плотность, поведение столкновений и внешний вид следов требуют проверки в матче.

Sonic без приказов отъезжает за границу стройплощадки, когда строитель той же армии подходит выполнять текущий заказ. Точка выезда учитывает габариты танка и доступность маршрута. Расчётный зазор между корпусом и краем площадки составляет 3 игровые единицы.

## Mobile Hive (`CRL0401`)

Экспериментальный гусеничный инженер-амфибия Cybran с купольным щитом, защитой от тактических ракет и автоматической помощью в строительстве, ремонте и сборе обломков. Автоматические задачи выполняет сама станция, когда она стоит без приказов. [Характеристики и состояние проверки](docs/MobileHive.md).

## Bulwark T1 (`CRB1101`)

Стационарный купольный щит Cybran с площадкой 2 × 2, как у T1-генератора. На всех трёх уровнях установлен механический проектор. Четыре раздельные лопасти с бронепанелями цвета игрока и три вертикальных шпиля закреплены на общей поворотной платформе. При активном куполе она вращается со скоростью 10°/с, при отключении или пробитии останавливается. Исходник модели и [предпросмотр из SCM](source-assets/CRB1101/bulwark-preview.png) находятся в `source-assets/CRB1101`. Для пересборки запустите `build_bulwark.py` из этой папки с Python, numpy и Pillow. Диаметр щита 15 (радиус 7,5), как у UAL0307; прочность 1500, восстановление 20/с, перезарядка после разрушения 20 с. Цена прототипа — 120 массы, 1500 энергии, 600 единиц времени строительства; содержание — 35 энергии/с. Выбор сделан как более слабый и дешёвый вариант штатного щита T2 и требует проверки баланса.

Категории открывают постройку инженерам Cybran T1–T3 и командиру после улучшения строительства T2/T3. Штатная механика управляет куполом и питанием. Категория SHIELD предназначена для распознавания M28AI; фактический выбор постройки, меню, размер модели и работа щита пока не проверены в матче.

## Улучшения Bulwark

Bulwark T1 (`CRB1101`) улучшается в T2 (`CRB1201`), затем в T3 (`CRB1301`). Все три уровня используют одинаковые модель, площадку и диаметр щита 15. Т2 повторяет параметры щита ED1 (`URB4202`): 4000 прочности, регенерация 45/с, перезарядка 20 с, содержание 100 энергии/с. T3 повторяет первый штатный T3-щит ED4 (`URB4206`): 13000 прочности, регенерация 130/с, перезарядка 25 с, содержание 400 энергии/с. Смещение купола оставлено -3, чтобы сохранить текущую геометрию.

Прямое строительство T2 стоит 280 массы и 3500 энергии, T3 — 1500 массы и 25000 энергии. Расчётная доплата при улучшении по разнице стоимости составляет 160 массы / 2000 энергии для T1 → T2 и 1220 массы / 21500 энергии для T2 → T3. Цена выбрана ниже суммы штатной цепочки Cybran с учётом меньшего купола и требует проверки баланса. Объём строительства T2/T3 — 1000/3600; скорость улучшения T1/T2 — 10/25.

T2 доступен инженерам T2/T3 и командиру с улучшением строительства T2/T3; T3 — инженеру T3 и командиру с улучшением строительства T3. Категории соответствуют локальным фильтрам инженеров; фактическую доступность в меню, различие прямой и поэтапной стоимости, остановку и завершение улучшений, работу щита и выбор M28AI необходимо проверить в матче.
