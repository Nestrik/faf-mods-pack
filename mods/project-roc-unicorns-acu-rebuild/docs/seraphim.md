# Seraphim · улучшения командиров

[Общие правила и обозначения](mechanics.md) · [Все фракции](../README.md)

## ACU · XSL0001

Без улучшений у командира 11 500 здоровья, регенерация 10/с, строительная мощность 10, выработка 1 массы/с и 20 энергии/с. [Чертёж XSL0001](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_unit.bp)

### Спина · Back

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Ремонтная нано-система<br>[`DamageStabilization`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L323) | — | 1 800 | 56 000 | 1 800 | Прибавляет 2 000 к максимуму здоровья и 60/с к регенерации. |
| Улучшенная ремонтная нано-система<br>[`DamageStabilizationAdvanced`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L359) | `DamageStabilization` | 5 800 | 450 000 | 4 600 | Прибавляет 20 000 к максимуму здоровья и 150/с к регенерации. |
| Тактический ракетный комплекс<br>[`Missile`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L411) | — | 1 500 | 50 000 | 1 400 | Открывает производство и пуск тактической ракеты. Дальность 20–256, урон 6 000, радиус урона 2, запас 1. Боеприпас стоит 250 массы, 3 600 энергии и 700 ед. работы. |
| Персональный телепортатор<br>[`Teleporter`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L399) | — | 15 000 | 1 500 000 | 4 200 | Открывает команду телепортации. Энергия и время прыжка зависят от расстояния (формула в общей справке). |

### Левая рука · LCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Инженерный комплекс 2-го уровня<br>[`AdvancedEngineering`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L427) | — | 800 | 21 000 | 1 000 | Открывает чертежи T2 своей фракции. Строительная мощность 42, к базовым показателям +2 000 здоровья и +10 регенерации/с. |
| Инженерный комплекс 3-го уровня<br>[`T3Engineering`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L472) | `AdvancedEngineering` | 2 400 | 50 000 | 8 400 | Открывает чертежи T3 своей фракции. Строительная мощность 100, к базовым показателям +3 500 здоровья и +20 регенерации/с. |
| Усилитель рефракционного хронотрона<br>[`BlastAttack`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L517) | — | 5 400 | 270 000 | 4 600 | Добавляет 620 урона основной пушке. Радиус в чертеже и в скрипте различается, см. примечание ниже. |
| Ремонтное поле<br>[`RegenAura`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L126) | — | 700 | 18 000 | 700 | Аура радиусом 30. Множитель здоровья союзных целей ×1,1, коэффициент регенерации 0,02, минимум 3, пределы для T1/T2/T3/экспериментов/SACU 10/15/25/40/30. Самому ACU +500 здоровья и +10 регенерации/с. |
| Улучшенное ремонтное поле<br>[`AdvancedRegenAura`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L208) | `RegenAura` | 1 800 | 42 000 | 1 500 | Аура радиусом 35. Множитель здоровья союзных целей ×1,2, коэффициент регенерации 0,035, минимум 15, пределы для T1/T2/T3/экспериментов/SACU 20/50/120/240/140. Самому ACU +1500 здоровья и +20 регенерации/с. |

### Правая рука · RCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Увеличение скорострельности<br>[`RateOfFire`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L535) | — | 800 | 24 000 | 800 | Повышает скорострельность пушки до 2/с и дальность пушки и обоих вариантов сверхзаряда до 30. |
| Система распределения ресурсов<br>[`ResourceAllocation`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L289) | — | 5 000 | 175 000 | 2 800 | К базовой выработке добавляет 16 массы/с и 2 000 энергии/с. |
| Улучшенная система распределения ресурсов<br>[`ResourceAllocationAdvanced`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L306) | `ResourceAllocation` | 5 000 | 175 000 | 2 800 | К базовой выработке добавляет 32 массы/с и 4 000 энергии/с. |

В FAF 3841 у `BlastAttack` задано `NewDamageRadius = 2.7`. Обработчик установки читает `NewgeRadius or 5`, а снятие вычитает 2,7. По коду за цикл установки и снятия получается остаток +2,3 к модификатору радиуса. Поведение в матче требует проверки. [Установка и снятие](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L517)

Обе ступени ауры выбирают достроенные союзные юниты по фильтру `BUILTBYTIER3FACTORY, BUILTBYQUANTUMGATE, NEEDMOBILEBUILD, TRANSPORTATION, FIELDENGINEER`. У самого ACU отдельный постоянный бонус. В ветке наноремонта вторая ступень добавляет свой бонус к первой.

### Демонтаж

Каждая строка показывает отдельный приказ на снятие. В последней колонке перечислены рабочие улучшения из `RemoveEnhancements`. Служебный ID самого приказа опущен. Цена каждого приказа — 1 масса и 1 энергия.

| Приказ и обработчик | Работа | Записи улучшений, которые очищает чертёж |
| --- | --- | --- |
| [`AdvancedEngineeringRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L459) | 0,1 | `AdvancedEngineering` |
| [`AdvancedRegenAuraRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L273) | 0,1 | `AdvancedRegenAura` |
| [`BlastAttackRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L526) | 0,1 | `BlastAttack` |
| [`DamageStabilizationRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L351) | 0,1 | `DamageStabilization` |
| [`DamageStabilizationAdvancedRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L387) | 0,1 | `DamageStabilizationAdvanced` |
| [`MissileRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L419) | 0,1 | `Missile` |
| [`RateOfFireRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L550) | 0,1 | `RateOfFire` |
| [`RegenAuraRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L191) | 0,1 | `RegenAura` |
| [`ResourceAllocationRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L298) | 0,1 | `ResourceAllocation` |
| [`ResourceAllocationAdvancedRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L315) | 0,1 | `ResourceAllocation`, `ResourceAllocationAdvanced` |
| [`T3EngineeringRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L504) | 0,1 | `AdvancedEngineering`, `T3Engineering` |
| [`TeleporterRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0001/XSL0001_script.lua#L405) | 0,1 | `Teleporter` |

## SACU · XSL0301

Без улучшений у командира 15 500 здоровья, регенерация 15/с, строительная мощность 56, выработка 3 массы/с и 300 энергии/с. [Чертёж XSL0301](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_unit.bp)

### Спина · Back

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Усилитель радара<br>[`EnhancedSensors`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L204) | — | 650 | 32 100 | 3 100 | Устанавливает обзор 36 и радиус Omni 60. Увеличивает дальность пушки и обоих вариантов сверхзаряда до 35. |
| Пусковая установка тактических ракет<br>[`Missile`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L88) | — | 1 500 | 46 000 | 4 200 | Открывает производство и пуск тактической ракеты. Дальность 15–256, урон 6 000, радиус урона 2, запас 1. Боеприпас стоит 250 массы, 3 600 энергии и 700 ед. работы. |
| Персональный щит<br>[`Shield`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L104) | — | 1 050 | 107 500 | 6 720 | Личный щит на 20 000 ед. Восстанавливает 22/с после 1 с без попаданий. После пробития перезаряжается 160 с. Расход 300 энергии/с. |

### Левая рука · LCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Ремонтная нано-система<br>[`DamageStabilization`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L168) | — | 2 300 | 74 300 | 5 900 | Прибавляет 14 000 к максимуму здоровья и 250/с к регенерации. |
| Улучшение производительности<br>[`EngineeringThroughput`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L139) | — | 450 | 47 400 | 4 200 | Повышает строительную мощность с 56 до 98. |

### Правая рука · RCH

| Улучшение и ID | Требуется | Масса | Энергия | Работа | Эффект |
| --- | --- | --- | --- | --- | --- |
| Перегрузка<br>[`Overcharge`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L121) | — | 4 500 | 283 500 | 12 600 | Открывает ручной и автоматический сверхзаряд. Базовая дальность 25, порог энергии 7 500, интервал 7,5 с. Параметры урона сверхзаряда — от 1 250 до 15 000, по ACU 400, по строениям 800. |
| Персональный телепортатор<br>[`Teleporter`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L76) | — | 15 000 | 1 500 000 | 21 000 | Открывает команду телепортации. Энергия и время прыжка зависят от расстояния (формула в общей справке). |

### Демонтаж

Каждая строка показывает отдельный приказ на снятие. В последней колонке перечислены рабочие улучшения из `RemoveEnhancements`. Служебный ID самого приказа опущен. Цена каждого приказа — 1 масса и 1 энергия.

| Приказ и обработчик | Работа | Записи улучшений, которые очищает чертёж |
| --- | --- | --- |
| [`DamageStabilizationRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L196) | 0,1 | `DamageStabilization` |
| [`EngineeringThroughputRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L160) | 0,1 | `EngineeringThroughput` |
| [`EnhancedSensorsRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L217) | 0,1 | `EnhancedSensors` |
| [`MissileRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L96) | 0,1 | `Missile` |
| [`OverchargeRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L129) | 0,1 | `Overcharge` |
| [`ShieldRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L113) | 0,1 | `Shield` |
| [`TeleporterRemove`](https://github.com/FAForever/fa/blob/f643861f1a37c4f7d72d66582d7cd495c442a515/units/XSL0301/XSL0301_script.lua#L82) | 0,1 | `Teleporter` |

### Готовые комплектации квантовых врат

Стоимость базового XSL0301 — 2 400 массы, 30 200 энергии и 14 400 ед. работы. В таблице указана полная цена юнита с выбранной комплектацией.

| Комплектация | Улучшения в порядке применения | Масса | Энергия | Работа |
| --- | --- | --- | --- | --- |
| `AdvancedCombat` | `EnhancedSensors` → `DamageStabilization` → `Overcharge` | 9 850 | 420 100 | 36 000 |
| `Combat` | `EnhancedSensors` | 3 050 | 62 300 | 17 500 |
| `Engineer` | `EngineeringThroughput` | 2 850 | 77 600 | 18 600 |
| `Missile` | `EngineeringThroughput` → `Missile` | 4 350 | 123 600 | 22 800 |
| `NanoCombat` | `EnhancedSensors` → `DamageStabilization` | 5 350 | 136 600 | 23 400 |
| `Rambo` | `Overcharge` → `Shield` → `DamageStabilization` | 10 250 | 495 500 | 39 620 |
