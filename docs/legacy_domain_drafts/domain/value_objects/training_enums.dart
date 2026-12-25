// Training enums and value objects for the fitness app

/// Пол пользователя — критически важно для подбора объёмов, интенсивности, упражнений
enum Gender { male, female }

/// Цель пользователя — определяет всю периодизацию и нутрициологию
enum Goal { hypertrophy, fatLoss, balance }

/// Где проходят тренировки — определяет доступное оборудование
enum TrainingLocation { gym, home }

/// Уровень подготовленности
enum ExperienceLevel { beginner, intermediate, advanced, elite }

/// Группы мышц (анатомически точные)
enum MuscleGroup {
  // Верх туловища — Push
  chestUpper,
  chestMiddle,
  chestLower,
  frontDelt,
  sideDelt,
  rearDelt,
  tricepsLong,
  tricepsLateral,
  tricepsMedial,

  // Верх туловища — Pull
  latsUpper,
  latsLower,
  rhomboids,
  trapsUpper,
  trapsMiddle,
  trapsLower,
  rearDelt,
  bicepsLong,
  bicepsShort,
  brachialis,
  forearmsFlexors,
  forearmsExtensors,

  // Ноги
  quadsRectusFemoris,
  quadsVastusLateralis,
  quadsVastusMedialis,
  quadsVastusIntermedius,
  glutesMaximus,
  glutesMedius,
  glutesMinimus,
  hamstringsBicepsFemorisLong,
  hamstringsBicepsFemorisShort,
  hamstringsSemitendinosus,
  hamstringsSemimembranosus,
  adductors,
  abductors,
  calvesGastrocnemius,
  calvesSoleus,
  tibialisAnterior,

  // Core
  absRectus,
  absObliquesExternal,
  absObliquesInternal,
  absTransverse,
  erectorSpinae,
  multifidus,
  pelvicFloor,
  diaphragm,
}

/// Тип мышечного волокна (для подбора реп-диапазонов)
enum FiberTypeDominance { slowTwitch, fastTwitch, mixed }

/// Класс упражнения по биомеханике
enum ExerciseClass {
  compound,
  isolation,
  accessory,
  mobility,
  cardio,
  plyometric,
  carries,
}

/// Направление силы (вектор нагрузки)
enum ForceVector {
  verticalPush,
  verticalPull,
  horizontalPush,
  horizontalPull,
  kneeDominant,
  hipDominant,
  lateral,
  rotation,
  antiRotation,
  carries,
}

/// Тип сокращения мышцы
enum ContractionType {
  concentric,
  eccentric,
  isometric,
  plyometric,
}