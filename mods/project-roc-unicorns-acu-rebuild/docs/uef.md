# UEF · улучшения командиров

[Общие правила и обозначения](mechanics.md) · [Все фракции](../README.md)

## ACU · UEL0001

Без улучшений у командира 12 000 здоровья, регенерация 10/с, строительная мощность 10, выработка 1 массы/с и 20 энергии/с. [Чертёж UEL0001](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_unit.bp)

### Спина · Back

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Плечевой модуль C-D1<br>[`LeftPod`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L340) | — | 120 | 2 400 | 400 | Выпускает первый инженерный дрон UEA0001 со строительной мощностью 5. |
| Плечевой модуль C-D1<br>[`RightPod`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L371) | `LeftPod` | 120 | 2 400 | 400 | Добавляет второй UEA0001. Два дрона дают по 5 строительной мощности каждый. |
| Персональный щит<br>[`Shield`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L430) | — | 2 300 | 112 500 | 2 100 | Личный щит на 19 000 ед. Восстанавливает 30/с после 1 с без попаданий. После пробития перезаряжается 140 с. Расход 250 энергии/с. |
| Поле силового щита<br>[`ShieldGeneratorField`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L450) | — | 1 400 | 40 000 | 1 400 | Купольный щит на 5 000 ед. Восстанавливает 60/с после 1 с без попаданий. После пробития перезаряжается 45 с. Расход 200 энергии/с. Размер купола (ShieldSize) 20. |
| Тактический ракетный комплекс<br>[`TacticalMissile`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L709) | — | 1 500 | 50 000 | 1 400 | Открывает производство и пуск тактической ракеты. Дальность 20–256, урон 6 000, радиус урона 2, запас 1. Боеприпас стоит 250 массы, 3 600 энергии и 700 ед. работы. |
| "Дубинка": Ядерный ракетный комплекс<br>[`TacticalNukeMissile`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L730) | `TacticalMissile` | 5 400 | 315 000 | 5 600 | Заменяет тактическую ракету на Billy. Дальность 20–256, запас 1. Внутренняя зона 12 000 урона до радиуса 15, внешняя 250 до 25. Боеприпас стоит 3 000 массы, 316 260 энергии и 3 060 ед. работы. |

### Левая рука · LCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Инженерный комплекс 2-го уровня<br>[`AdvancedEngineering`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L475) | — | 800 | 21 000 | 1 000 | Открывает чертежи T2 своей фракции. Строительная мощность 42, к базовым показателям +2 000 здоровья и +10 регенерации/с. |
| Инженерный комплекс 3-го уровня<br>[`T3Engineering`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L524) | `AdvancedEngineering` | 2 400 | 50 000 | 8 400 | Открывает чертежи T3 своей фракции. Строительная мощность 100, к базовым показателям +3 000 здоровья и +20 регенерации/с. |
| Ремонтная нано-система<br>[`DamageStabilization`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L570) | — | 800 | 24 000 | 800 | Прибавляет 1 500 к максимуму здоровья и 40/с к регенерации. |
| Персональный телепортатор<br>[`Teleporter`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L416) | — | 15 000 | 1 500 000 | 4 200 | Открывает команду телепортации. Энергия и время прыжка зависят от расстояния (формула в общей справке). |

### Правая рука · RCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Тяжелое антиматериальное орудие<br>[`HeavyAntiMatterCannon`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L651) | — | 800 | 24 000 | 800 | Урон Zephyr возрастает со 100 до 200. Дальность пушки и обоих вариантов сверхзаряда возрастает с 22 до 30. |
| Система распределения ресурсов<br>[`ResourceAllocation`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L689) | — | 5 000 | 175 000 | 2 800 | К базовой выработке добавляет 14 массы/с и 2 500 энергии/с. |

На ACU личный и купольный щиты образуют две самостоятельные ветки. У SACU этой же фракции личный щит служит первой ступенью купольного.

### Демонтаж

Каждая строка показывает отдельный приказ на снятие. В последней колонке перечислены рабочие улучшения из `RemoveEnhancements`. Служебный ID самого приказа опущен. Цена каждого приказа — 1 масса и 1 энергия.

| Приказ и обработчик | Работа | Записи улучшений, которые очищает чертёж |
| --- | --- | --- |
| [`AdvancedEngineeringRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L507) | 0,1 | `AdvancedEngineering` |
| [`DamageStabilizationRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L596) | 0,1 | `DamageStabilization` |
| [`HeavyAntiMatterCannonRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L667) | 0,1 | `HeavyAntiMatterCannon` |
| [`LeftPodRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L354) | 0,1 | `LeftPod` |
| [`ResourceAllocationRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L699) | 0,1 | `ResourceAllocation` |
| [`RightPodRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L385) | 0,1 | `LeftPod`, `RightPod` |
| [`ShieldRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L439) | 0,1 | `Shield` |
| [`ShieldGeneratorFieldRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L465) | 0,1 | `ShieldGeneratorField` |
| [`T3EngineeringRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L556) | 0,1 | `AdvancedEngineering`, `T3Engineering` |
| [`TacticalMissileRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L717) | 0,1 | `TacticalMissile` |
| [`TacticalNukeMissileRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L744) | 0,1 | `TacticalMissile`, `TacticalNukeMissile` |
| [`TeleporterRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0001/UEL0001_script.lua#L422) | 0,1 | `Teleporter` |

## SACU · UEL0301

Без улучшений у командира 16 000 здоровья, регенерация 20/с, строительная мощность 56, выработка 1 массы/с и 20 энергии/с. [Чертёж UEL0301](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_unit.bp)

### Спина · Back

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Инженерный дроид C-D2<br>[`Pod`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L189) | — | 380 | 8 700 | 2 500 | Выпускает инженерный дрон UEA0003 со строительной мощностью 35 и чертежами инженера T3 UEF. |
| Генератор помех<br>[`RadarJammer`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L289) | — | 300 | 8 000 | 2 500 | Включает постановку радиолокационных помех в радиусе 26. Расход 100 энергии/с. |
| Персональный щит<br>[`Shield`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L220) | — | 2 000 | 100 200 | 7 200 | Личный щит на 26 000 ед. Восстанавливает 50/с после 1 с без попаданий. После пробития перезаряжается 170 с. Расход 500 энергии/с. |
| Поле силового щита<br>[`ShieldGeneratorField`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L238) | `Shield` | 3 500 | 360 800 | 10 800 | Купольный щит на 52 000 ед. Восстанавливает 150/с после 1 с без попаданий. После пробития перезаряжается 215 с. Расход 1000 энергии/с. Размер купола (ShieldSize) 20. |

### Левая рука · LCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Улучшенный модуль охлаждения<br>[`AdvancedCoolingUpgrade`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L320) | — | 1 000 | 44 700 | 5 040 | Повышает скорострельность основной пушки с 1 до 2 выстрелов/с. |
| Усилитель радара<br>[`SensorRangeEnhancer`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L274) | — | 600 | 20 000 | 3 000 | Устанавливает обзор 45 и радиус Omni 80. |

### Правая рука · RCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Фугасный плазменный заряд<br>[`HighExplosiveOrdnance`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L334) | — | 800 | 30 000 | 3 360 | Добавляет 2 к радиусу поражения плазменной пушки и повышает дальность с 25 до 35. |
| Система распределения ресурсов<br>[`ResourceAllocation`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L258) | — | 4 500 | 90 000 | 8 400 | К базовой выработке добавляет 10 массы/с и 1 000 энергии/с. |

### Демонтаж

Каждая строка показывает отдельный приказ на снятие. В последней колонке перечислены рабочие улучшения из `RemoveEnhancements`. Служебный ID самого приказа опущен. Цена каждого приказа — 1 масса и 1 энергия.

| Приказ и обработчик | Работа | Записи улучшений, которые очищает чертёж |
| --- | --- | --- |
| [`AdvancedCoolingUpgradeRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L327) | 0,1 | `AdvancedCoolingUpgrade` |
| [`HighExplosiveOrdnanceRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L342) | 0,1 | `HighExplosiveOrdnance` |
| [`PodRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L203) | 0,1 | `Pod` |
| [`RadarJammerRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L305) | 0,1 | `RadarJammer` |
| [`ResourceAllocationRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L266) | 0,1 | `ResourceAllocation` |
| [`SensorRangeEnhancerRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L281) | 0,1 | `SensorRangeEnhancer` |
| [`ShieldRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L229) | 0,1 | `Shield` |
| [`ShieldGeneratorFieldRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/UEL0301/UEL0301_script.lua#L250) | 0,1 | `Shield`, `ShieldGeneratorField` |

### Готовые комплектации квантовых врат

Стоимость базового UEL0301 — 2 100 массы, 25 200 энергии и 14 400 ед. работы. В таблице указана полная цена юнита с выбранной комплектацией.

| Комплектация | Улучшения в порядке применения | Масса | Энергия | Работа |
| --- | --- | --- | --- | --- |
| `BubbleShield` | `Shield` → `ShieldGeneratorField` | 7 600 | 486 200 | 32 400 |
| `Combat` | `AdvancedCoolingUpgrade` → `HighExplosiveOrdnance` | 3 900 | 99 900 | 22 800 |
| `Engineer` | `Pod` | 2 480 | 33 900 | 16 900 |
| `IntelJammer` | `RadarJammer` → `SensorRangeEnhancer` | 3 000 | 53 200 | 19 900 |
| `RAS` | `ResourceAllocation` | 6 600 | 115 200 | 22 800 |
| `Rambo` | `AdvancedCoolingUpgrade` → `HighExplosiveOrdnance` → `Shield` | 5 900 | 200 100 | 30 000 |
