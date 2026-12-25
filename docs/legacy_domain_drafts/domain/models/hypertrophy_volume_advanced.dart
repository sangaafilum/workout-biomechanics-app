import '../value_objects/index.dart';

/// Таблицы объёмов для Advanced & Elite
class HypertrophyVolumeAdvanced {
  static const Map<MuscleGroup, int> advancedVolume = {
    MuscleGroup.chestUpper: 16, MuscleGroup.chestMiddle: 20, MuscleGroup.chestLower: 14,
    MuscleGroup.frontDelt: 10, MuscleGroup.sideDelt: 16, MuscleGroup.rearDelt: 16,
    MuscleGroup.tricepsLong: 14, MuscleGroup.tricepsLateral: 12, MuscleGroup.tricepsMedial: 8,
    MuscleGroup.latsUpper: 20, MuscleGroup.latsLower: 16,
    MuscleGroup.rhomboids: 14, MuscleGroup.trapsUpper: 8, MuscleGroup.trapsMiddle: 14, MuscleGroup.trapsLower: 8,
    MuscleGroup.bicepsLong: 14, MuscleGroup.bicepsShort: 12, MuscleGroup.brachialis: 8,
    MuscleGroup.forearmsFlexors: 8, MuscleGroup.forearmsExtensors: 6,
    MuscleGroup.quadsRectusFemoris: 18, MuscleGroup.quadsVastusLateralis: 18,
    MuscleGroup.quadsVastusMedialis: 16, MuscleGroup.quadsVastusIntermedius: 16,
    MuscleGroup.glutesMaximus: 18, MuscleGroup.glutesMedius: 12, MuscleGroup.glutesMinimus: 8,
    MuscleGroup.hamstringsBicepsFemorisLong: 16, MuscleGroup.hamstringsBicepsFemorisShort: 12,
    MuscleGroup.hamstringsSemitendinosus: 14, MuscleGroup.hamstringsSemimembranosus: 14,
    MuscleGroup.adductors: 8, MuscleGroup.abductors: 8,
    MuscleGroup.calvesGastrocnemius: 16, MuscleGroup.calvesSoleus: 16, MuscleGroup.tibialisAnterior: 6,
    MuscleGroup.absRectus: 16, MuscleGroup.absObliquesExternal: 14, MuscleGroup.absObliquesInternal: 8,
    MuscleGroup.absTransverse: 8, MuscleGroup.erectorSpinae: 14, MuscleGroup.multifidus: 6,
  };

  static const Map<MuscleGroup, int> eliteVolume = {
    MuscleGroup.chestUpper: 20, MuscleGroup.chestMiddle: 24, MuscleGroup.chestLower: 18,
    MuscleGroup.frontDelt: 12, MuscleGroup.sideDelt: 20, MuscleGroup.rearDelt: 20,
    MuscleGroup.tricepsLong: 18, MuscleGroup.tricepsLateral: 16, MuscleGroup.tricepsMedial: 10,
    MuscleGroup.latsUpper: 24, MuscleGroup.latsLower: 20,
    MuscleGroup.rhomboids: 18, MuscleGroup.trapsUpper: 10, MuscleGroup.trapsMiddle: 18, MuscleGroup.trapsLower: 10,
    MuscleGroup.bicepsLong: 18, MuscleGroup.bicepsShort: 16, MuscleGroup.brachialis: 10,
    MuscleGroup.forearmsFlexors: 10, MuscleGroup.forearmsExtensors: 8,
    MuscleGroup.quadsRectusFemoris: 22, MuscleGroup.quadsVastusLateralis: 22,
    MuscleGroup.quadsVastusMedialis: 20, MuscleGroup.quadsVastusIntermedius: 20,
    MuscleGroup.glutesMaximus: 22, MuscleGroup.glutesMedius: 16, MuscleGroup.glutesMinimus: 10,
    MuscleGroup.hamstringsBicepsFemorisLong: 20, MuscleGroup.hamstringsBicepsFemorisShort: 16,
    MuscleGroup.hamstringsSemitendinosus: 18, MuscleGroup.hamstringsSemimembranosus: 18,
    MuscleGroup.adductors: 10, MuscleGroup.abductors: 10,
    MuscleGroup.calvesGastrocnemius: 20, MuscleGroup.calvesSoleus: 20, MuscleGroup.tibialisAnterior: 8,
    MuscleGroup.absRectus: 20, MuscleGroup.absObliquesExternal: 18, MuscleGroup.absObliquesInternal: 10,
    MuscleGroup.absTransverse: 10, MuscleGroup.erectorSpinae: 18, MuscleGroup.multifidus: 8,
  };

  static Map<ExperienceLevel, Map<MuscleGroup, int>> get all => {
    ExperienceLevel.advanced: advancedVolume,
    ExperienceLevel.elite: eliteVolume,
  };
}