///            - 
class ExerciseItem {
  final String id;
  final String name;
  final String muscleGroup; //  ,  ,  ,  ,  ,  ,  
  final List<String> synergists;
  final String location; // 'gym', 'home', 'both'
  final List<String> equipment; // [' ', ' ', ' ', '   ']
  final String forceVector; //     ( )
  final List<String> commonMistakes;
  final List<String> alternativeIds; //        
  final String geekNote; //     /      
  final List<String> imageUrls; //     (  /  )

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
      name: '     ',
      muscleGroup: ' ',
      synergists: ['   ', ' '],
      location: 'gym',
      equipment: [' ', ' '],
      forceVector: '          (     )',
      commonMistakes: [
        '      90 deg (     )',
        '       ',
      ],
      alternativeIds: ['dumbbell_press', 'pushups'],
      geekNote: '          45-60 deg                  .',
    ),
    ExerciseItem(
      id: 'dumbbell_press',
      name: '     ',
      muscleGroup: ' ',
      synergists: ['   ', ' '],
      location: 'both',
      equipment: [' ', ' '],
      forceVector: '           ',
      commonMistakes: [
        '         ',
        '         ',
      ],
      alternativeIds: ['bench_press', 'pushups'],
      geekNote: '       /               .',
    ),
    ExerciseItem(
      id: 'pushups',
      name: '     ',
      muscleGroup: ' ',
      synergists: [' ', '   ', ' '],
      location: 'home',
      equipment: ['   '],
      forceVector: '       ',
      commonMistakes: [
        '   ',
        '   ',
      ],
      alternativeIds: ['dumbbell_press', 'bench_press'],
      geekNote: '     ;              .',
    ),
    ExerciseItem(
      id: 'lat_pulldown',
      name: '     ',
      muscleGroup: ' ',
      synergists: [' ', '   '],
      location: 'gym',
      equipment: ['   '],
      forceVector: '               ',
      commonMistakes: [
        '      (         )',
        '   ',
      ],
      alternativeIds: ['pullups', 'band_pulldown'],
      geekNote: '                     .',
    ),
    ExerciseItem(
      id: 'pullups',
      name: '     ',
      muscleGroup: ' ',
      synergists: [' ', ' ', '   '],
      location: 'both',
      equipment: [' '],
      forceVector: '       ',
      commonMistakes: [
        '   ',
        '         ',
      ],
      alternativeIds: ['lat_pulldown', 'band_pulldown'],
      geekNote: '                 .',
    ),
    ExerciseItem(
      id: 'band_pulldown',
      name: '       /   ',
      muscleGroup: ' ',
      synergists: [' ', '   '],
      location: 'home',
      equipment: [' '],
      forceVector: '         ',
      commonMistakes: [
        '       ',
      ],
      alternativeIds: ['pullups', 'lat_pulldown'],
      geekNote: '                 .',
    ),
    ExerciseItem(
      id: 'leg_press',
      name: '       ',
      muscleGroup: ' ',
      synergists: [' ', '   '],
      location: 'gym',
      equipment: ['     '],
      forceVector: '         ',
      commonMistakes: [
        '             ',
        '    ( )  ',
      ],
      alternativeIds: ['bulgarian_split_squat', 'goblet_squat'],
      geekNote: '         ,              .',
    ),
    ExerciseItem(
      id: 'bulgarian_split_squat',
      name: '   ',
      muscleGroup: ' ',
      synergists: [' ', ' '],
      location: 'both',
      equipment: [' ', '   '],
      forceVector: '         ',
      commonMistakes: [
        '     ',
        '     ',
      ],
      alternativeIds: ['leg_press', 'goblet_squat'],
      geekNote: '                   .',
    ),
    ExerciseItem(
      id: 'goblet_squat',
      name: ' -     ',
      muscleGroup: ' ',
      synergists: [' ', ' '],
      location: 'both',
      equipment: [' '],
      forceVector: '         ',
      commonMistakes: [
        '       ',
        '   ',
      ],
      alternativeIds: ['leg_press', 'bulgarian_split_squat'],
      geekNote: '                     .',
    ),
  ];

  List<ExerciseItem> getAll() => exercises;

  List<ExerciseItem> getAlternatives(String exerciseId) {
    final current = exercises.where((e) => e.id == exerciseId).firstOrNull;
    if (current == null) return [];
    return exercises.where((e) => current.alternativeIds.contains(e.id)).toList();
  }
}
