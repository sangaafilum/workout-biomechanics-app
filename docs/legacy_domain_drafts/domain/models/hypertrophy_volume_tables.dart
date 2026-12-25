import '../value_objects/index.dart';

/// Таблицы объёмов для модели гипертрофии (Beginner & Intermediate)
class HypertrophyVolumeTables {
  static const Map<MuscleGroup, int> beginnerVolume = {
    MuscleGroup.chestUpper: 8, MuscleGroup.chestMiddle: 10, MuscleGroup.chestLower: 6,
    MuscleGroup.frontDelt: 6, MuscleGroup.sideDelt: 8, MuscleGroup.rearDelt: 8,
    MuscleGroup.tricepsLong: 6, MuscleGroup.tricepsLateral: 6, MuscleGroup.tricepsMedial: 4,
    MuscleGroup.latsUpper: 10, MuscleGroup.latsLower: 8,
    MuscleGroup.rhomboids: 6, MuscleGroup.trapsUpper: 4, MuscleGroup.trapsMiddle: 6, MuscleGroup.trapsLower: 4,
    MuscleGroup.bicepsLong: 6, MuscleGroup.bicepsShort: 6, MuscleGroup.brachialis: 4,
    MuscleGroup.forearmsFlexors: 4, MuscleGroup.forearmsExtensors: 2,
    MuscleGroup.quadsRectusFemoris: 10, MuscleGroup.quadsVastusLateralis: 10,
    MuscleGroup.quadsVastusMedialis: 8, MuscleGroup.quadsVastusIntermedius: 8,
    MuscleGroup.glutesMaximus: 10, MuscleGroup.glutesMedius: 6, MuscleGroup.glutesMinimus: 4,
    MuscleGroup.hamstringsBicepsFemorisLong: 8, MuscleGroup.hamstringsBicepsFemorisShort: 6,
    MuscleGroup.hamstringsSemitendinosus: 6, MuscleGroup.hamstringsSemimembranosus: 6,
    MuscleGroup.adductors: 4, MuscleGroup.abductors: 4,
    MuscleGroup.calvesGastrocnemius: 8, MuscleGroup.calvesSoleus: 8, MuscleGroup.tibialisAnterior: 2,
    MuscleGroup.absRectus: 8, MuscleGroup.absObliquesExternal: 6, MuscleGroup.absObliquesInternal: 4,
    MuscleGroup.absTransverse: 4, MuscleGroup.erectorSpinae: 6, MuscleGroup.multifidus: 2,
  };

  static const Map<MuscleGroup, int> intermediateVolume = {
    MuscleGroup.chestUpper: 12, MuscleGroup.chestMiddle: 15, MuscleGroup.chestLower: 10,
    MuscleGroup.frontDelt: 8, MuscleGroup.sideDelt: 12, MuscleGroup.rearDelt: 12,
    MuscleGroup.tricepsLong: 10, MuscleGroup.tricepsLateral: 8, MuscleGroup.tricepsMedial: 6,
    MuscleGroup.latsUpper: 15, MuscleGroup.latsLower: 12,
    MuscleGroup.rhomboids: 10, MuscleGroup.trapsUpper: 6, MuscleGroup.trapsMiddle: 10, MuscleGroup.trapsLower: 6,
    MuscleGroup.bicepsLong: 10, MuscleGroup.bicepsShort: 8, MuscleGroup.brachialis: 6,
    MuscleGroup.forearmsFlexors: 6, MuscleGroup.forearmsExtensors: 4,
    MuscleGroup.quadsRectusFemoris: 14, MuscleGroup.quadsVastusLateralis: 14,
    MuscleGroup.quadsVastusMedialis: 12, MuscleGroup.quadsVastusIntermedius: 12,
    MuscleGroup.glutesMaximus: 14, MuscleGroup.glutesMedius: 8, MuscleGroup.glutesMinimus: 6,
    MuscleGroup.hamstringsBicepsFemorisLong: 12, MuscleGroup.hamstringsBicepsFemorisShort: 8,
    MuscleGroup.hamstringsSemitendinosus: 10, MuscleGroup.hamstringsSemimembranosus: 10,
    MuscleGroup.adductors: 6, MuscleGroup.abductors: 6,
    MuscleGroup.calvesGastrocnemius: 12, MuscleGroup.calvesSoleus: 12, MuscleGroup.tibialisAnterior: 4,
    MuscleGroup.absRectus: 12, MuscleGroup.absObliquesExternal: 10, MuscleGroup.absObliquesInternal: 6,
    MuscleGroup.absTransverse: 6, MuscleGroup.erectorSpinae: 10, MuscleGroup.multifidus: 4,
  };
}