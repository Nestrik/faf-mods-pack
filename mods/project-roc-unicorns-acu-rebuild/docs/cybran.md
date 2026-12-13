# Cybran · улучшения командиров

[Общие правила и обозначения](mechanics.md) · [Все фракции](../README.md)

## ACU · URL0001

Без улучшений у командира 10 000 здоровья, регенерация 18/с, строительная мощность 10, выработка 1 массы/с и 20 энергии/с. [Чертёж URL0001](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_unit.bp)

### Спина · Back

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Система распределения ресурсов<br>[`ResourceAllocation`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L286) | — | 5 000 | 175 000 | 2 800 | К базовой выработке добавляет 12 массы/с и 2 700 энергии/с. |
| Персональный генератор невидимости<br>[`StealthGenerator`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L146) | — | 650 | 14 000 | 800 | Скрывает командира от радара и сонара. Расход 50 энергии/с. Добавляет 2 000 здоровья. |
| Ремонтная нано-система<br>[`FAF_SelfRepairSystem`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L189) | `StealthGenerator` | 1 500 | 45 000 | 1 500 | Прибавляет 1 500 к максимуму здоровья и 50/с к регенерации. |
| Персональный генератор невидимости<br>[`CloakingGenerator`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L234) | `FAF_SelfRepairSystem` | 6 000 | 750 000 | 4 200 | Включает оптическую маскировку. Добавляет 12 000 здоровья. Расход 3 000 энергии/с. |
| Персональный телепортатор<br>[`Teleporter`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L132) | — | 15 000 | 1 500 000 | 4 200 | Открывает команду телепортации. Энергия и время прыжка зависят от расстояния (формула в общей справке). |

### Левая рука · LCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Инженерный комплекс 2-го уровня<br>[`AdvancedEngineering`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L302) | — | 800 | 21 000 | 1 000 | Открывает чертежи T2 своей фракции. Строительная мощность 42, к базовым показателям +2 000 здоровья и +10 регенерации/с. |
| Усовершенствованный инженерный комплекс Т3<br>[`T3Engineering`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L348) | `AdvancedEngineering` | 2 400 | 50 000 | 8 400 | Открывает чертежи T3 своей фракции. Строительная мощность 100, к базовым показателям +3 500 здоровья и +20 регенерации/с. |
| Усовершенствованный модуль охлаждения<br>[`CoolingUpgrade`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L393) | — | 800 | 24 000 | 800 | Повышает скорострельность пушки до 2/с, дальность пушки, лазера MLG и сверхзаряда до 30. |

### Правая рука · RCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Микроволновый лазер<br>[`MicrowaveLaserGenerator`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L434) | — | 4 000 | 500 000 | 2 800 | Включает непрерывный микроволновый луч MLG. Базовая дальность 22, урон в записи оружия 300. |
| Нанитовый торпед. аппарат<br>[`NaniteTorpedoTube`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L446) | — | 1 500 | 37 500 | 1 500 | Включает торпеды и сонар радиусом 60. Торпедный залп состоит из 4 выстрелов по 45 урона, дальность 60. |

### Демонтаж

Каждая строка показывает отдельный приказ на снятие. В последней колонке перечислены рабочие улучшения из `RemoveEnhancements`. Служебный ID самого приказа опущен. Цена каждого приказа — 1 масса и 1 энергия.

| Приказ и обработчик | Работа | Записи улучшений, которые очищает чертёж |
| --- | --- | --- |
| [`AdvancedEngineeringRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L334) | 0,1 | `AdvancedEngineering` |
| [`CloakingGeneratorRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L262) | 1 | `StealthGenerator`, `FAF_SelfRepairSystem`, `CloakingGenerator` |
| [`CoolingUpgradeRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L411) | 0,1 | `CoolingUpgrade` |
| [`FAF_SelfRepairSystemRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L216) | 0,1 | `StealthGenerator`, `FAF_SelfRepairSystem` |
| [`MicrowaveLaserGeneratorRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L440) | 10 | `MicrowaveLaserGenerator` |
| [`NaniteTorpedoTubeRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L457) | 10 | `NaniteTorpedoTube` |
| [`ResourceAllocationRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L294) | 0,1 | `ResourceAllocation` |
| [`StealthGeneratorRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L177) | 10 | `StealthGenerator` |
| [`T3EngineeringRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L380) | 0,1 | `AdvancedEngineering`, `T3Engineering` |
| [`TeleporterRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0001/URL0001_script.lua#L138) | 0,1 | `Teleporter` |

## SACU · URL0301

Без улучшений у командира 19 000 здоровья, регенерация 25/с, строительная мощность 56, выработка 1 массы/с и 20 энергии/с. [Чертёж URL0301](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_unit.bp)

### Спина · Back

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Нанитовая ракетная система<br>[`NaniteMissileSystem`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L154) | — | 800 | 20 000 | 3 000 | Включает зенитную установку NMissile. Дальность 60, залп из 3 ракет, в записи оружия 400 урона. |
| Ремонтная нано-система<br>[`SelfRepairSystem`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L168) | — | 2 200 | 103 500 | 6 000 | Прибавляет 375 здоровья/с к базовой регенерации. |
| Персональный генератор невидимости<br>[`StealthGenerator`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L132) | — | 400 | 7 400 | 1 800 | Скрывает командира от радара и сонара. Расход 100 энергии/с. |
| Персональный генератор невидимости<br>[`CloakingGenerator`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L86) | `StealthGenerator` | 5 000 | 382 200 | 13 800 | Включает оптическую маскировку. Добавляет 15 000 здоровья. Расход 3 500 энергии/с. |

### Левая рука · LCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Электромагнитный разряд<br>[`EMPCharge`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L264) | — | 1 000 | 60 000 | 3 600 | Включает оглушение при попадании дезинтегратора в радиусе 3. У T1 длительность 4 с, T2 — 3,5 с, T3 — 3 с, SACU — 0,3 с. У записей есть фильтры категорий целей. |
| Инженерный комплекс<br>[`Switchback`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L217) | — | 800 | 51 100 | 4 200 | Повышает строительную мощность с 56 до 98. |

### Правая рука · RCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Специализированный преобразователь<br>[`FocusConvertor`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L248) | — | 800 | 24 000 | 3 000 | Повышает урон дезинтегратора с 300 до 500 и дальность с 25 до 35. |
| Система распределения ресурсов<br>[`ResourceAllocation`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L201) | — | 4 500 | 90 000 | 8 400 | К базовой выработке добавляет 10 массы/с и 1 000 энергии/с. |

### Демонтаж

Каждая строка показывает отдельный приказ на снятие. В последней колонке перечислены рабочие улучшения из `RemoveEnhancements`. Служебный ID самого приказа опущен. Цена каждого приказа — 1 масса и 1 энергия.

| Приказ и обработчик | Работа | Записи улучшений, которые очищает чертёж |
| --- | --- | --- |
| [`CloakingGeneratorRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L115) | 0,1 | `StealthGenerator`, `CloakingGenerator` |
| [`EMPChargeRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L271) | 0,1 | `EMPCharge` |
| [`FocusConvertorRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L256) | 0,1 | `FocusConvertor` |
| [`NaniteMissileSystemRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L161) | 0,1 | `NaniteMissileSystem` |
| [`ResourceAllocationRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L209) | 0,1 | `ResourceAllocation` |
| [`SelfRepairSystemRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L193) | 0,1 | `SelfRepairSystem` |
| [`StealthGeneratorRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L145) | 0,1 | `StealthGenerator` |
| [`SwitchbackRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/URL0301/URL0301_script.lua#L239) | 0,1 | `Switchback` |

### Готовые комплектации квантовых врат

Стоимость базового URL0301 — 2 000 массы, 26 400 энергии и 14 400 ед. работы. В таблице указана полная цена юнита с выбранной комплектацией.

| Комплектация | Улучшения в порядке применения | Масса | Энергия | Работа |
| --- | --- | --- | --- | --- |
| `AntiAir` | `NaniteMissileSystem` | 2 800 | 46 400 | 17 400 |
| `Cloak` | `FocusConvertor` → `StealthGenerator` → `CloakingGenerator` | 8 200 | 440 000 | 33 000 |
| `Combat` | `EMPCharge` → `FocusConvertor` | 3 800 | 110 400 | 21 000 |
| `Engineer` | `Switchback` | 2 800 | 77 500 | 18 600 |
| `RAS` | `ResourceAllocation` | 6 500 | 116 400 | 22 800 |
| `Rambo` | `EMPCharge` → `FocusConvertor` → `SelfRepairSystem` | 6 000 | 213 900 | 27 000 |
| `Stealth` | `StealthGenerator` | 2 400 | 33 800 | 16 200 |
