/// Локальная модель упражнения для быстрого офлайн-доступа
class ExerciseItem {
  final String id;
  final String name;
  final String muscleGroup; // Грудь, Спина, Ноги, Ягодицы, Плечи, Руки, Кор
  final List<String> synergists;
  final String location; // 'gym', 'home', 'both'
  final List<String> equipment; // ['гантели', 'штанга', 'резинка', 'без инвентаря']
  final String forceVector; // Вектор нагрузки (биомеханика)
  final List<String> commonMistakes;
  final List<String> alternativeIds; // Для кнопки «Тренажёр занят»
  final String geekNote; // Спойлер «Биохимия / Биомеханика для гиков»
  final List<String> imageUrls; // Визуальные инструкции (старт / финиш)

  const ExerciseItem({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.synergists,
    required this.location,
    required this.equipment,
    required this.forceVector,
    required this.commonMistakes,
    required this.alternativeIds,
    required this.geekNote,
    this.imageUrls = const [],
  });
}

class LocalExerciseDataSource {
  static const List<ExerciseItem> exercises = [
    ExerciseItem(
      id: 'bench_press',
      name: 'Жим штанги лёжа',
      muscleGroup: 'Грудь',
      synergists: ['Передняя дельта', 'Трицепс'],
      location: 'gym',
      equipment: ['штанга', 'скамья'],
      forceVector: 'Горизонтальный жим от груди вверх (сведение плечевой кости)',
      commonMistakes: [
        'Разведение локтей под 90° (риск для плеча)',
        'Отрыв таза от скамьи',
      ],
      alternativeIds: ['dumbbell_press', 'pushups'],
      geekNote: 'Оптимальный угол плеча к корпусу 45–60° снижает нагрузку на суставную губу и максимально вовлекает грудные.',
    ),
    ExerciseItem(
      id: 'dumbbell_press',
      name: 'Жим гантелей лёжа',
      muscleGroup: 'Грудь',
      synergists: ['Передняя дельта', 'Трицепс'],
      location: 'both',
      equipment: ['гантели', 'скамья'],
      forceVector: 'Горизонтальный жим с большей амплитудой растяжения',
      commonMistakes: [
        'Слишком быстрое опускание без контроля',
        'Удар гантелей в верхней точке',
      ],
      alternativeIds: ['bench_press', 'pushups'],
      geekNote: 'Гантели позволяют естественную супинацию/пронацию кисти и глубже растягивают большую грудную мышцу.',
    ),
    ExerciseItem(
      id: 'pushups',
      name: 'Отжимания от пола',
      muscleGroup: 'Грудь',
      synergists: ['Трицепс', 'Передняя дельта', 'Кор'],
      location: 'home',
      equipment: ['без инвентаря'],
      forceVector: 'Горизонтальный жим собственного веса',
      commonMistakes: [
        'Провисание поясницы',
        'Неполная амплитуда',
      ],
      alternativeIds: ['dumbbell_press', 'bench_press'],
      geekNote: 'Включает стабилизаторы кора; постановка рук чуть шире плеч акцентирует грудные.',
    ),
    ExerciseItem(
      id: 'lat_pulldown',
      name: 'Тяга верхнего блока',
      muscleGroup: 'Спина',
      synergists: ['Бицепс', 'Задняя дельта'],
      location: 'gym',
      equipment: ['блочный тренажёр'],
      forceVector: 'Вертикальная тяга сверху вниз к верхней части груди',
      commonMistakes: [
        'Тяга за голову (лишний стресс для шейного отдела)',
        'Раскачка корпусом',
      ],
      alternativeIds: ['pullups', 'band_pulldown'],
      geekNote: 'Приведение плеча к корпусу в плоскости лопатки даёт максимальное сокращение широчайших.',
    ),
    ExerciseItem(
      id: 'pullups',
      name: 'Подтягивания широким хватом',
      muscleGroup: 'Спина',
      synergists: ['Бицепс', 'Предплечья', 'Задняя дельта'],
      location: 'both',
      equipment: ['турник'],
      forceVector: 'Вертикальная тяга собственного веса',
      commonMistakes: [
        'Рывки ногами',
        'Неполное опускание в нижней точке',
      ],
      alternativeIds: ['lat_pulldown', 'band_pulldown'],
      geekNote: 'Высокая механическая нагрузка на широчайшие и круглые мышцы спины.',
    ),
    ExerciseItem(
      id: 'band_pulldown',
      name: 'Тяга резинки сверху стоя/на коленях',
      muscleGroup: 'Спина',
      synergists: ['Бицепс', 'Задняя дельта'],
      location: 'home',
      equipment: ['резинка'],
      forceVector: 'Вертикальная тяга с нарастающим сопротивлением',
      commonMistakes: [
        'Подъём плеч к ушам',
      ],
      alternativeIds: ['pullups', 'lat_pulldown'],
      geekNote: 'Эластичное сопротивление создаёт пиковое напряжение в точке максимального сокращения.',
    ),
    ExerciseItem(
      id: 'leg_press',
      name: 'Жим ногами в тренажёре',
      muscleGroup: 'Ноги',
      synergists: ['Ягодицы', 'Бицепс бедра'],
      location: 'gym',
      equipment: ['тренажёр жим ногами'],
      forceVector: 'Разгибание коленного и тазобедренного суставов',
      commonMistakes: [
        'Отрыв поясницы от спинки в нижней точке',
        'Полное выпрямление («замок») коленей',
      ],
      alternativeIds: ['bulgarian_split_squat', 'goblet_squat'],
      geekNote: 'Постановка стоп ниже акцентирует квадрицепс, выше — ягодицы и заднюю поверхность бедра.',
    ),
    ExerciseItem(
      id: 'bulgarian_split_squat',
      name: 'Болгарские выпады',
      muscleGroup: 'Ягодицы',
      synergists: ['Квадрицепс', 'Кор'],
      location: 'both',
      equipment: ['гантели', 'без инвентаря'],
      forceVector: 'Одностороннее разгибание бедра и колена',
      commonMistakes: [
        'Завал колена внутрь',
        'Слишком короткий шаг',
      ],
      alternativeIds: ['leg_press', 'goblet_squat'],
      geekNote: 'Устраняет асимметрию ног и даёт мощное растяжение большой ягодичной мышцы.',
    ),
    ExerciseItem(
      id: 'goblet_squat',
      name: 'Гоблет-приседания с гантелью',
      muscleGroup: 'Ноги',
      synergists: ['Ягодицы', 'Кор'],
      location: 'both',
      equipment: ['гантели'],
      forceVector: 'Вертикальное приседание с противовесом спереди',
      commonMistakes: [
        'Отрыв пяток от пола',
        'Округление спины',
      ],
      alternativeIds: ['leg_press', 'bulgarian_split_squat'],
      geekNote: 'Вес перед грудью помогает держать корпус вертикальнее и глубже нагружать квадрицепсы.',
    ),
  ];

  List<ExerciseItem> getAll() => exercises;

  List<ExerciseItem> getAlternatives(String exerciseId) {
    final current = exercises.where((e) => e.id == exerciseId).firstOrNull;
    if (current == null) return [];
    return exercises.where((e) => current.alternativeIds.contains(e.id)).toList();
  }
}
