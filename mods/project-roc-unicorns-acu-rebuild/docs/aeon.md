# Aeon · улучшения командиров

[Общие правила и обозначения](mechanics.md) · [Все фракции](../README.md)

## ACU · UAL0001

Без улучшений у командира 11 000 здоровья, регенерация 10/с, строительная мощность 10, выработка 1 массы/с и 20 энергии/с. [Чертёж UAL0001](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_unit.bp)

### Спина · Back

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Хроноглушитель<br>[`ChronoDampener`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L160) | — | 1 750 | 52 500 | 1 225 | Добавляет 3 000 здоровья и импульс оглушения раз в 5 с. Дальность следует за пушкой. Воздействует на подходящие мобильные цели, исключая авиацию, экспериментальные юниты и ACU. Длительность зависит от расстояния. |
| Система распределения ресурсов<br>[`ResourceAllocation`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L82) | — | 5 000 | 175 000 | 2 800 | К базовой выработке добавляет 18 массы/с и 1 700 энергии/с. |
| Улучшенная система распределения ресурсов<br>[`ResourceAllocationAdvanced`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L99) | `ResourceAllocation` | 5 000 | 175 000 | 2 800 | К базовой выработке добавляет 36 массы/с и 3 400 энергии/с. |
| Персональный щит<br>[`Shield`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L116) | — | 1 300 | 35 000 | 1 300 | Личный щит на 8 000 ед. Восстанавливает 30/с после 1 с без попаданий. После пробития перезаряжается 75 с. Расход 150 энергии/с. |
| Тяж. персон. щит<br>[`ShieldHeavy`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L133) | `Shield` | 2 300 | 123 750 | 2 450 | Личный щит на 25 000 ед. Восстанавливает 32/с после 1 с без попаданий. После пробития перезаряжается 160 с. Расход 250 энергии/с. |
| Персональный телепортатор<br>[`Teleporter`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L148) | — | 15 000 | 1 500 000 | 4 200 | Открывает команду телепортации. Энергия и время прыжка зависят от расстояния (формула в общей справке). |

### Левая рука · LCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Инженерный комплекс 2-го уровня<br>[`AdvancedEngineering`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L191) | — | 800 | 21 000 | 1 000 | Открывает чертежи T2 своей фракции. Строительная мощность 42, к базовым показателям +2 000 здоровья и +10 регенерации/с. |
| Инженерный комплекс 3-го уровня<br>[`T3Engineering`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L234) | `AdvancedEngineering` | 2 400 | 50 000 | 8 400 | Открывает чертежи T3 своей фракции. Строительная мощность 100, к базовым показателям +3 000 здоровья и +20 регенерации/с. |
| Каскадный усилитель<br>[`CrysalisBeam`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L276) | — | 400 | 12 000 | 400 | Увеличивает дальность пушки, ручного и автоматического сверхзаряда и хроноимпульса до 30. |
| Продвинутый каскадный усилитель<br>[`FAF_CrysalisBeamAdvanced`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L303) | `CrysalisBeam` | 900 | 31 000 | 1 100 | Увеличивает дальность пушки, ручного и автоматического сверхзаряда и хроноимпульса до 35. |

### Правая рука · RCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Улучшенная система сенсоров<br>[`EnhancedSensors`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L345) | — | 350 | 5 000 | 500 | Устанавливает обзор 80 и радиус Omni 36. |
| Улучшенный радиатор<br>[`HeatSink`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L330) | — | 400 | 12 000 | 400 | Повышает скорострельность основной пушки с 1 до 2 выстрелов/с. |

### Демонтаж

Каждая строка показывает отдельный приказ на снятие. В последней колонке перечислены рабочие улучшения из `RemoveEnhancements`. Служебный ID самого приказа опущен. Цена каждого приказа — 1 масса и 1 энергия.

| Приказ и обработчик | Работа | Записи улучшений, которые очищает чертёж |
| --- | --- | --- |
| [`AdvancedEngineeringRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L224) | 0,1 | `AdvancedEngineering` |
| [`ChronoDampenerRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L182) | 0,1 | `ChronoDampener` |
| [`CrysalisBeamRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L289) | 0,1 | `CrysalisBeam` |
| [`EnhancedSensorsRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L352) | 0,1 | `EnhancedSensors` |
| [`FAF_CrysalisBeamAdvancedRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L316) | 0,1 | `CrysalisBeam`, `FAF_CrysalisBeamAdvanced` |
| [`HeatSinkRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L337) | 0,1 | `HeatSink` |
| [`ResourceAllocationRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L91) | 0,1 | `ResourceAllocation` |
| [`ResourceAllocationAdvancedRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L108) | 0,1 | `ResourceAllocation`, `ResourceAllocationAdvanced` |
| [`ShieldRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L125) | 0,1 | `Shield` |
| [`ShieldHeavyRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L140) | 0,1 | `Shield`, `ShieldHeavy` |
| [`T3EngineeringRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L266) | 0,1 | `AdvancedEngineering`, `T3Engineering` |
| [`TeleporterRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0001/UAL0001_script.lua#L154) | 0,1 | `Teleporter` |

## SACU · UAL0301

Без улучшений у командира 15 000 здоровья, регенерация 17/с, строительная мощность 56, выработка 1 массы/с и 20 энергии/с. [Чертёж UAL0301](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_unit.bp)

### Спина · Back

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Персональный щит<br>[`Shield`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L79) | — | 1 200 | 64 950 | 5 040 | Личный щит на 20 000 ед. Восстанавливает 40/с после 1 с без попаданий. После пробития перезаряжается 190 с. Расход 300 энергии/с. |
| Тяж. персон. щит<br>[`ShieldHeavy`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L96) | `Shield` | 1 800 | 100 000 | 7 000 | Личный щит на 40 000 ед. Восстанавливает 120/с после 1 с без попаданий. После пробития перезаряжается 180 с. Расход 600 энергии/с. |
| Ремонтная нано-система<br>[`SystemIntegrityCompensator`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L158) | — | 1 500 | 74 000 | 6 720 | Доводит регенерацию до 300 здоровья/с при базовых 17. |
| Персональный телепортатор<br>[`Teleporter`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L67) | — | 15 000 | 1 500 000 | 21 000 | Открывает команду телепортации. Энергия и время прыжка зависят от расстояния (формула в общей справке). |

### Левая рука · LCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Специализированный инженерный модуль<br>[`EngineeringFocusingModule`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L129) | — | 800 | 50 500 | 4 200 | Повышает строительную мощность с 56 до 98. |
| Модуль самопожертвования<br>[`Sacrifice`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L187) | — | 150 | 2 500 | 700 | Открывает самопожертвование SACU ради строительства цели. В Economy заданы коэффициенты массы и энергии 0,9. |

### Правая рука · RCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Система распределения ресурсов<br>[`ResourceAllocation`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L113) | — | 4 500 | 90 000 | 8 400 | К базовой выработке добавляет 10 массы/с и 1 000 энергии/с. |
| Дестабилизатор<br>[`StabilitySuppressant`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L199) | — | 1 250 | 46 200 | 6 048 | Добавляет 3,5 к радиусу поражения основной пушки и увеличивает дальность с 30 до 40. |

### Демонтаж

Каждая строка показывает отдельный приказ на снятие. В последней колонке перечислены рабочие улучшения из `RemoveEnhancements`. Служебный ID самого приказа опущен. Цена каждого приказа — 1 масса и 1 энергия.

| Приказ и обработчик | Работа | Записи улучшений, которые очищает чертёж |
| --- | --- | --- |
| [`EngineeringFocusingModuleRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L150) | 0,1 | `EngineeringFocusingModule` |
| [`ResourceAllocationRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L121) | 0,1 | `ResourceAllocation` |
| [`SacrificeRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L193) | 0,1 | `Sacrifice` |
| [`ShieldRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L88) | 0,1 | `Shield` |
| [`ShieldHeavyRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L105) | 0,1 | `Shield`, `ShieldHeavy` |
| [`StabilitySuppressantRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L208) | 0,1 | `StabilitySuppressant` |
| [`SystemIntegrityCompensatorRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L179) | 0,1 | `SystemIntegrityCompensator` |
| [`TeleporterRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UAL0301/UAL0301_script.lua#L73) | 0,1 | `Teleporter` |

### Готовые комплектации квантовых врат

Стоимость базового UAL0301 — 1 950 массы, 27 100 энергии и 14 400 ед. работы. В таблице указана полная цена юнита с выбранной комплектацией.

| Комплектация | Улучшения в порядке применения | Масса | Энергия | Работа |
| --- | --- | --- | --- | --- |
| `Engineer` | `EngineeringFocusingModule` | 2 750 | 77 600 | 18 600 |
| `NanoCombat` | `StabilitySuppressant` → `SystemIntegrityCompensator` | 4 700 | 147 300 | 27 168 |
| `RAS` | `ResourceAllocation` | 6 450 | 117 100 | 22 800 |
| `Rambo` | `StabilitySuppressant` → `Shield` → `ShieldHeavy` | 6 200 | 238 250 | 32 488 |
| `ShieldCombat` | `StabilitySuppressant` → `Shield` | 4 400 | 138 250 | 25 488 |
| `SimpleCombat` | `StabilitySuppressant` | 3 200 | 73 300 | 20 448 |
