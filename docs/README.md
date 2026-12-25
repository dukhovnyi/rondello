# Бібліотека тренувань: чернетка 0.7.0

96 вправ, 46 шаблонів блоків, 22 вправи для розминки й заминки, 12 тижневих схем (3 цілі × 2–5 днів). Дані для застосунку: [training-content.json](../Packages/Sources/ExerciseLibrary/Resources/training-content.json). Цей файл лише для перегляду, джерело істини — JSON.

**Чернетку ще не перевіряв тренер.** Дозування, темпи, рівні, заборони при обмеженнях і описи вправ (`summary`, `guide`) — мої оцінки. Їх треба перевірити до того, як планом користуватимуться люди.

## Як із цього виходить тиждень
1. За ціллю й кількістю днів береться тижнева схема, а з неї шаблони блоків.
2. Кожен слот шаблону описує роль, тип руху й час роботи. Код залишає вправи, які можливі в цьому залі, відповідають рівню й не заборонені обмеженнями.
3. Спершу береться вправа зі списку `prefer`. Якщо її немає, вибір робиться за seed, з перевагою вправ, яких цього тижня було менше.
4. Якщо підходящих вправ немає, пошук розширюється: запасні вправи того ж типу, сусідній тип руху, потім будь-яка роль, потім будь-який рух тієї ж ролі. Якщо й так порожньо, слот пропускається.
5. Доза = час роботи ÷ `secondsPerUnit`, округлена до `doseStep` і обмежена `maxDose`. У силових блоках вправи без штанги беруть `strengthReps`.
6. При заміні доза перераховується через той самий час роботи.

## Що ще не визначено
- **Стартових ваг поза режимом повернення немає.** Є лише межа зусилля `rpeCap`.
- **Числа** для тривалості, «ок» і «погано» описано в `engine-spec.md`, розділ 6; їх теж має перевірити тренер.
- **Кількість снарядів і наявні ваги** ще не враховуються, лише наявність.

## Режим повернення після перерви

Затверджено для прототипу 22.12.2026, **до перевірки тренером**. Вмикається після перерви від 14 днів: 2 тижні, якщо перерва коротша за 90 днів, інакше 4.

| Тиждень | Об'єм від шаблону | Межа RPE | Робота : відпочинок | Додаткові межі |
|---|---|---|---|---|
| 1 | 50% | 6 | 1 : 4 | до 3 сесій, до 70 приземлень, без AMRAP і For Time |
| 2 | 70% | 6 | 1 : 3 | до 3 сесій, до 100 приземлень, без AMRAP і For Time |
| 3 | 80% | 7 | 1 : 2 | |
| 4 | 90% | 7 | 1 : 2 | |

- Старт: 2–3 × 10 із запасом близько 4 повторів. Старі рекорди не враховуються, 1RM не тестується.
- Приріст: до 2,5% раз на 7 днів, лише якщо всі повтори виконано в межах RPE. Без дрібних дисків спершу додаються повтори.
- Без GHD sit-up і вправ рівня 3 протягом усього режиму.
- Біг: до 10% довше за найдовшу пробіжку за 30 днів; без історії 10–15 хв бігу з ходьбою.
- Вихід: тижні виконано без болю; пропущений тиждень повторюється.

Джерела: [NSCA/CSCCa](https://dxpprod.nsca.com/contentassets/202023e9d6c440dab582d9d87c0f3729/cscca_and_nsca_joint_consensus_guidelines_for.1.pdf) (студенти-спортсмени; відсотки стосуються кондиційної роботи, на силову перенесено за аналогією), [ACSM 2009](https://pubmed.ncbi.nlm.nih.gov/19204579/), [когорта 5200 бігунів](https://pmc.ncbi.nlm.nih.gov/articles/PMC12421110). Без прямого джерела: межа 90 днів, RPE, 1:2, заборони форматів і вправ, старт бігу, правило виходу.

Приклади тижнів нижче показують звичайний режим, без цих обмежень.

## Приклади тижнів

### Race, 4 дні, race-зал без штанги

**День 1**

- Squat strength (5 sets): Goblet squat 10 reps
- Sled day (4 rounds): Run 400 m; Sled push 40 m; Sled pull 30 m

**День 2**

- Steady 30 (1 round): Treadmill run 4300 m
- Core finisher (3 rounds): Side plank 40 sec; Sit-up 16 reps

**День 3**

- Hinge strength (5 sets): KB deadlift 10 reps
- Erg and carry (4 rounds): SkiErg 700 m; Farmers carry 140 m; Burpee broad jump 20 m

**День 4**

- Half race simulation (1 round): SkiErg 500 m; Sled push 30 m; Sled pull 30 m; Burpee broad jump 40 m; Row 500 m; Farmers carry 100 m; Sandbag walking lunge 50 m; Wall ball shot 50 reps

### Hybrid, 3 дні, повний зал

**День 1**

- Squat strength (5 sets): Back squat 5 reps
- AMRAP 12: Air bike 13 cal; DB step-up 14 reps; DB thruster 8 reps

**День 2**

- Bench and row (4 sets): Bench press 8 reps; Bent-over row 8 reps
- Erg and carry (4 rounds): SkiErg 700 m; Farmers carry 140 m; Burpee broad jump 20 m

**День 3**

- Hinge strength (5 sets): Deadlift 5 reps
- 5 rounds For Time (5 rounds): Run 250 m; Glute bridge 15 reps; Barbell thruster 8 reps

### Functional, 3 дні, готель (гантелі, лавка, доріжка), обмеження: коліно

**День 1**

- Squat strength (5 sets): Wall sit 45 sec
- AMRAP 12: Incline treadmill walk 60 sec; DB floor press 13 reps; Alternating DB snatch 10 reps

**День 2**

- Press and pull (4 sets): DB shoulder press 10 reps; Prone Y-T-W raise 12 reps
- AMRAP 16: Incline treadmill walk 75 sec; Single-leg RDL (bodyweight) 14 reps; DB hang clean 8 reps; Sit-up 14 reps

**День 3**

- Hinge strength (5 sets): DB Romanian deadlift 10 reps
- 21-15-9 For Time (21-15-9): DB swing; Single-arm DB row

## Шаблони блоків

| Шаблон | Категорія | Формат | Хв | Слоти |
|---|---|---|---|---|
| Squat strength | strength | sets | 18 | squat 5 reps |
| Hinge strength | strength | sets | 18 | hinge 5 reps |
| Press and pull | strength | superset | 20 | push_v 6 reps; pull_v 6 reps |
| Bench and row | strength | superset | 20 | push_h 8 reps; pull_h 8 reps |
| Single-leg volume | strength | superset | 16 | lunge 12 reps; hinge 10 reps |
| Upper-body volume | strength | superset | 16 | push_h/push_v 10 reps; pull_h/pull_v 10 reps |
| Core finisher | strength | rounds | 6 | core 35 s; core 35 s |
| AMRAP 12 | metcon | amrap | 12 | mono 60 s; squat/lunge 35 s; push_h/push_v 25 s |
| AMRAP 16 | metcon | amrap | 16 | mono 75 s; hinge 35 s; pull_h/pull_v 25 s; core 30 s |
| AMRAP 8 | metcon | amrap | 8 | full_body/jump 30 s; hinge 25 s |
| EMOM 12 | metcon | emom | 12 | squat/lunge 40 s; pull_h/pull_v 30 s |
| EMOM 16 | metcon | emom | 16 | mono 40 s; hinge 35 s; push_h/push_v 30 s; core 35 s |
| 21-15-9 For Time | metcon | for_time | 10 | squat 21 reps; pull_h/pull_v/push_h 21 reps |
| 5 rounds For Time | metcon | for_time | 18 | mono 90 s; hinge 30 s; push_h/push_v 25 s |
| Chipper For Time | metcon | for_time | 20 | mono 180 s; squat 80 s; hinge 60 s; full_body 60 s; core 60 s; mono 180 s |
| 3 min on, 1 min off | metcon | intervals | 16 | mono 75 s; squat/lunge 45 s; full_body/hinge 40 s |
| Ladder 2-4-6-8-10 | metcon | for_time | 12 | hinge/squat 10 reps; push_h/push_v 10 reps |
| Steady 30 | engine | steady | 30 | mono 1500 s |
| Short intervals | engine | intervals | 20 | mono 90 s |
| Threshold 4 x 4 min | engine | intervals | 24 | mono 240 s |
| Alternating engine | engine | intervals | 24 | mono 150 s; mono 150 s |
| Sled day | engine | intervals | 24 | mono 140 s; sled/lunge 60 s; sled/pull_h 60 s |
| Run on tired legs | engine | for_time | 26 | mono 210 s; lunge 70 s; squat 70 s |
| Erg and carry | engine | for_time | 24 | mono 180 s; carry 80 s; full_body 60 s |
| Half race simulation | engine | for_time | 45 | mono 120 s; sled/lunge 45 s; sled/pull_h 55 s; full_body 120 s; mono 120 s; carry 60 s; lunge 120 s; squat 135 s |

## Вправи й заміни

Заміни стоять у порядку пріоритету. Застосунок бере першу, яка можлива в залі, відповідає рівню й не заборонена обмеженнями.

| Вправа | Рівень | Обладнання | Навантажує | Заміни |
|---|---|---|---|---|
| Back squat | 1 | barbell_20 + bumpers + rack or barbell_15 + bumpers + rack | knee, back | Front squat, Box squat, DB front squat, Goblet squat, Bulgarian split squat, Air squat, Wall sit |
| Front squat | 2 | barbell_20 + bumpers + rack or barbell_15 + bumpers + rack | knee, back, wrist | Back squat, DB front squat, Goblet squat, Air squat, Wall sit |
| Overhead squat | 3 | barbell_20 + bumpers or barbell_15 + bumpers | knee, back, overhead, wrist | Front squat, DB thruster, Goblet squat, Air squat, Wall sit |
| Goblet squat | 1 | dumbbells or kettlebells | knee | DB front squat, Bulgarian split squat, Air squat, Wall sit |
| DB front squat | 1 | dumbbells | knee | Goblet squat, Bulgarian split squat, Air squat, Wall sit |
| Air squat | 1 | none | knee | Goblet squat, Box step-up, Walking lunge, Wall sit |
| Box squat | 1 | barbell_20 + bumpers + rack + plyo_box or barbell_15 + bumpers + rack + plyo_box | back | Goblet squat, Back squat, Air squat, Wall sit |
| Wall sit | 1 | none | – | Goblet squat, Air squat |
| Bulgarian split squat | 2 | bench + dumbbells or plyo_box + dumbbells or bench or plyo_box | knee | DB step-up, DB walking lunge, Reverse lunge, Wall sit |
| DB walking lunge | 1 | dumbbells or kettlebells | knee | Sandbag walking lunge, DB step-up, Walking lunge, Wall sit |
| Sandbag walking lunge | 2 | sandbag | knee, back | DB walking lunge, DB step-up, Walking lunge, Wall sit |
| Walking lunge | 1 | none | knee | Reverse lunge, Box step-up, Air squat, Wall sit |
| Reverse lunge | 1 | none | knee | Walking lunge, Box step-up, Air squat, Wall sit |
| Box step-up | 1 | plyo_box or bench | knee | Reverse lunge, Walking lunge, Air squat, Wall sit |
| DB step-up | 1 | plyo_box + dumbbells or bench + dumbbells | knee | DB walking lunge, Box step-up, Reverse lunge, Wall sit |
| Wall ball shot | 1 | wall_ball + wall_target | knee, overhead | DB thruster, Barbell thruster, Goblet squat, Squat to overhead reach, Wall sit |
| DB thruster | 2 | dumbbells | knee, overhead | Wall ball shot, Barbell thruster, Goblet squat, Squat to overhead reach, Wall sit |
| Barbell thruster | 2 | barbell_20 + bumpers or barbell_15 + bumpers | knee, overhead, back, wrist | DB thruster, Wall ball shot, Goblet squat, Squat to overhead reach, Wall sit |
| Squat to overhead reach | 1 | none | knee | Air squat, Wall sit |
| Deadlift | 1 | barbell_20 + bumpers or barbell_15 + bumpers | back | KB deadlift, DB Romanian deadlift, Hip thrust, Single-leg RDL (bodyweight), Glute bridge |
| Romanian deadlift | 2 | barbell_20 + bumpers or barbell_15 + bumpers | back | DB Romanian deadlift, Deadlift, Hip thrust, Single-leg RDL (bodyweight) |
| DB Romanian deadlift | 1 | dumbbells or kettlebells | back | KB deadlift, Romanian deadlift, Single-leg RDL (bodyweight), Glute bridge |
| KB deadlift | 1 | kettlebells | back | DB Romanian deadlift, Deadlift, Single-leg RDL (bodyweight), Glute bridge |
| Russian KB swing | 1 | kettlebells | back | DB swing, KB deadlift, DB Romanian deadlift, Glute bridge |
| DB swing | 1 | dumbbells | back | Russian KB swing, DB Romanian deadlift, Glute bridge |
| Hip thrust | 1 | barbell_20 + bumpers + bench or barbell_15 + bumpers + bench | – | DB Romanian deadlift, Single-leg bridge, Glute bridge |
| Glute bridge | 1 | none | – | Single-leg bridge, Single-leg RDL (bodyweight) |
| Single-leg bridge | 1 | none | – | Hip thrust, Glute bridge, Single-leg RDL (bodyweight) |
| Single-leg RDL (bodyweight) | 1 | none | – | DB Romanian deadlift, Single-leg bridge, Glute bridge |
| Power clean | 2 | barbell_20 + bumpers or barbell_15 + bumpers | back, wrist | Hang power clean, DB hang clean, Sandbag clean, Russian KB swing, Single-leg RDL (bodyweight) |
| Hang power clean | 2 | barbell_20 + bumpers or barbell_15 + bumpers | back, wrist | Power clean, DB hang clean, Sandbag clean, Russian KB swing, Single-leg RDL (bodyweight) |
| DB hang clean | 1 | dumbbells | back | Russian KB swing, Hang power clean, Sandbag clean, Single-leg RDL (bodyweight) |
| Sandbag clean | 2 | sandbag | back | DB hang clean, Power clean, Russian KB swing, Single-leg RDL (bodyweight) |
| Alternating DB snatch | 2 | dumbbells | back, overhead | Russian KB swing, DB hang clean, Power snatch, Single-leg RDL (bodyweight) |
| Power snatch | 3 | barbell_20 + bumpers or barbell_15 + bumpers | back, overhead, wrist | Alternating DB snatch, Hang power clean, Russian KB swing, Single-leg RDL (bodyweight) |
| Devil press | 3 | dumbbells | back, overhead, press, wrist, impact | Alternating DB snatch, Burpee, Step-back burpee (no jump), Single-leg RDL (bodyweight) |
| Strict press | 1 | barbell_20 + bumpers + rack or barbell_15 + bumpers + rack | overhead | DB shoulder press, Push press, Landmine press, Pike push-up |
| Push press | 2 | barbell_20 + bumpers + rack or barbell_15 + bumpers + rack | overhead | DB shoulder press, Strict press, Landmine press, Pike push-up |
| DB shoulder press | 1 | dumbbells or kettlebells | overhead | Strict press, Landmine press, Pike push-up |
| Landmine press | 1 | landmine + barbell_20 or landmine + barbell_15 | press | DB shoulder press, DB floor press, Push-up |
| Pike push-up | 2 | none | overhead, wrist | DB shoulder press, Push-up |
| Handstand push-up | 3 | wall_space | overhead, wrist | DB shoulder press, Pike push-up |
| Wall walk | 3 | wall_space | overhead, wrist | Handstand push-up, DB shoulder press, Pike push-up |
| Bench press | 1 | barbell_20 + bumpers + rack + bench or barbell_15 + bumpers + rack + bench | press | DB bench press, DB floor press, Push-up |
| DB bench press | 1 | dumbbells + bench | press | Bench press, DB floor press, Push-up |
| DB floor press | 1 | dumbbells or kettlebells | press | DB bench press, Incline push-up, Push-up |
| Push-up | 1 | none | press, wrist | Incline push-up, DB floor press, Hand-release push-up |
| Hand-release push-up | 2 | none | press | Push-up, Incline push-up, DB floor press |
| Incline push-up | 1 | plyo_box or bench or rack | press | DB floor press, Push-up |
| Ring or bar dip | 3 | rings or parallettes | press | DB bench press, DB floor press, Push-up |
| Pull-up | 2 | pullup_bar | hang | Band-assisted pull-up, Ring row, Single-arm DB row, Band row, Prone Y-T-W raise |
| Band-assisted pull-up | 1 | pullup_bar + bands | hang | Ring row, Band row, Single-arm DB row, Prone Y-T-W raise |
| Chest-to-bar pull-up | 3 | pullup_bar | hang | Pull-up, Band-assisted pull-up, Ring row, Single-arm DB row, Prone Y-T-W raise |
| Ring muscle-up | 3 | rings | hang, press | Chest-to-bar pull-up, Pull-up, Ring row, Push-up, Prone Y-T-W raise |
| Rope climb | 3 | rope | hang | Pull-up, Band-assisted pull-up, Ring row, Single-arm DB row, Prone Y-T-W raise |
| Ring row | 1 | rings | – | Single-arm DB row, Band row, Prone Y-T-W raise |
| Bent-over row | 2 | barbell_20 + bumpers or barbell_15 + bumpers | back | Single-arm DB row, Ring row, Band row, Prone Y-T-W raise |
| Single-arm DB row | 1 | dumbbells or kettlebells | – | Ring row, Bent-over row, Band row, Prone Y-T-W raise |
| Band row | 1 | bands | – | Ring row, Single-arm DB row, Prone Y-T-W raise |
| Prone Y-T-W raise | 1 | none | – | Band row, Ring row, Single-arm DB row, Plank |
| Toes-to-bar | 3 | pullup_bar | hang | Hanging knee raise, Sit-up, Dead bug |
| Hanging knee raise | 2 | pullup_bar | hang | Sit-up, Dead bug |
| Sit-up | 1 | none | back | Dead bug, Plank |
| GHD sit-up | 3 | ghd | back | Sit-up, Dead bug |
| Back extension | 2 | ghd | back | DB Romanian deadlift, Glute bridge |
| Plank | 1 | none | – | Dead bug, Side plank |
| Side plank | 1 | none | – | Suitcase carry, Plank |
| Dead bug | 1 | none | – | Plank, Sit-up |
| Russian twist | 1 | none | back | Side plank, Dead bug |
| Burpee | 1 | none | impact, press, wrist | Step-back burpee (no jump), Ball slam, Squat to overhead reach |
| Burpee broad jump | 2 | none | impact, press, wrist, knee | Burpee, Step-back burpee (no jump), Squat to overhead reach |
| Burpee box jump-over | 2 | plyo_box | impact, press, wrist, knee | Burpee, Box jump, Step-back burpee (no jump), Squat to overhead reach |
| Step-back burpee (no jump) | 1 | none | press, wrist | Ball slam, Burpee, Squat to overhead reach |
| Box jump | 2 | plyo_box | impact, knee | Box step-up, Broad jump, Air squat, Wall sit |
| Broad jump | 2 | none | impact, knee | Box jump, Box step-up, Air squat, Wall sit |
| Ball slam | 1 | slam_ball | overhead, back | Russian KB swing, Burpee, Step-back burpee (no jump), Glute bridge |
| Farmers carry | 1 | farmers or kettlebells or dumbbells | back | Suitcase carry, Sandbag carry, Bear crawl, Plank |
| Sandbag carry | 1 | sandbag | back | Farmers carry, Suitcase carry, Bear crawl, Plank |
| Suitcase carry | 1 | kettlebells or dumbbells or farmers | – | Farmers carry, Side plank |
| Bear crawl | 1 | none | wrist | Suitcase carry, Plank |
| Sled push | 1 | sled_push | knee | DB walking lunge, Sandbag walking lunge, DB step-up, Walking lunge, Wall sit |
| Sled pull | 1 | sled_pull | back | Single-arm DB row, Ring row, Band row, Prone Y-T-W raise |
| Row | 1 | rower | – | SkiErg, BikeErg, Air bike, Run, Brisk walk |
| SkiErg | 1 | skierg | overhead | Row, Air bike, BikeErg, Run, Brisk walk |
| Air bike | 1 | air_bike | – | BikeErg, Row, SkiErg, Run, Brisk walk |
| BikeErg | 1 | bikeerg | – | Air bike, Row, SkiErg, Run, Brisk walk |
| Run | 1 | none | impact | Treadmill run, Row, BikeErg, Air bike, SkiErg, Brisk walk |
| Treadmill run | 1 | treadmill | impact | Run, Incline treadmill walk, Row, BikeErg, Air bike, Brisk walk |
| Incline treadmill walk | 1 | treadmill | – | Brisk walk, BikeErg |
| Brisk walk | 1 | none | – | Incline treadmill walk, Run |
| Single-unders | 1 | jump_rope | impact | Row, BikeErg, Air bike, Run, Brisk walk |
| Double-unders | 3 | jump_rope | impact | Single-unders, Row, Air bike, Run, Brisk walk |
