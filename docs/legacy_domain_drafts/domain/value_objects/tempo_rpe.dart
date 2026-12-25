import 'training_enums.dart';

/// Темп выполнения (эксцентрика/пауза/концентрика/пауза)
class Tempo {
  final int eccentric;
  final int isometricBottom;
  final int concentric;
  final int isometricTop;

  const Tempo({
    required this.eccentric,
    required this.isometricBottom,
    required this.concentric,
    required this.isometricTop,
  });

  static const hypertrophy = Tempo(eccentric: 3, isometricBottom: 0, concentric: 1, isometricTop: 0);
  static const strength = Tempo(eccentric: 2, isometricBottom: 0, concentric: 0, isometricTop: 0);
  static const metabolic = Tempo(eccentric: 4, isometricBottom: 1, concentric: 2, isometricTop: 1);
  static const controlled = Tempo(eccentric: 3, isometricBottom: 2, concentric: 3, isometricTop: 1);

  int get totalTimePerRep => eccentric + isometricBottom + concentric + isometricTop;
  String get notation => '$eccentric-$isometricBottom-$concentric-$isometricTop';

  @override
  String toString() => 'Tempo($notation)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Tempo &&
          runtimeType == other.runtimeType &&
          eccentric == other.eccentric &&
          isometricBottom == other.isometricBottom &&
          concentric == other.concentric &&
          isometricTop == other.isometricTop;

  @override
  int get hashCode => Object.hash(eccentric, isometricBottom, concentric, isometricTop);
}

/// RPE (Rate of Perceived Exertion) — субъективная оценка усилия
class RPE {
  final double value;

  const RPE(this.value);

  factory RPE.fromRepsInReserve(int rir) => RPE(10 - rir);

  int get repsInReserve => (10 - value).round();
  bool get isFailure => value >= 10.0;
  bool get isNearFailure => value >= 8.5;
  bool get isEffectiveForHypertrophy => value >= 6.0;

  String get description {
    if (value >= 10) return 'Мускулярный фейл';
    if (value >= 9.5) return '0 повторов в запасе (технический фейл)';
    if (value >= 9) return '1 повтор в запасе';
    if (value >= 8.5) return '1-2 повторов в запасе';
    if (value >= 8) return '2 повторов в запасе';
    if (value >= 7) return '3 повторов в запасе';
    if (value >= 6) return '4 повторов в запасе';
    return 'Лёгкий подход';
  }

  @override
  String toString() => 'RPE $value (${repsInReserve} RIR)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is RPE && value == other.value;

  @override
  int get hashCode => value.hashCode;
}