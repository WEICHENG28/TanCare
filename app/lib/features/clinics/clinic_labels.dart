import 'package:tancare/l10n/gen/app_localizations.dart';

/// Labels for clinic list codes.
extension ClinicLabels on AppLocalizations {
  /// County name for [code] (see `clinicCounties`).
  String county(String code) => switch (code) {
    'keelung' => countyKeelung,
    'taipei' => countyTaipei,
    'new_taipei' => countyNewTaipei,
    'taoyuan' => countyTaoyuan,
    'hsinchu_city' => countyHsinchuCity,
    'hsinchu_county' => countyHsinchuCounty,
    'miaoli' => countyMiaoli,
    'taichung' => countyTaichung,
    'changhua' => countyChanghua,
    'nantou' => countyNantou,
    'yunlin' => countyYunlin,
    'chiayi_city' => countyChiayiCity,
    'chiayi_county' => countyChiayiCounty,
    'tainan' => countyTainan,
    'kaohsiung' => countyKaohsiung,
    'pingtung' => countyPingtung,
    'yilan' => countyYilan,
    'hualien' => countyHualien,
    'taitung' => countyTaitung,
    'penghu' => countyPenghu,
    'kinmen' => countyKinmen,
    'lienchiang' => countyLienchiang,
    _ => code,
  };

  /// Name for a clinic species code.
  String clinicSpeciesName(String code) => switch (code) {
    'rabbit' => clinicSpeciesRabbit,
    'hamster' => clinicSpeciesHamster,
    'guinea_pig' => clinicSpeciesGuineaPig,
    'chinchilla' => clinicSpeciesChinchilla,
    'rodent' => clinicSpeciesRodent,
    'hedgehog' => clinicSpeciesHedgehog,
    'sugar_glider' => clinicSpeciesSugarGlider,
    'ferret' => clinicSpeciesFerret,
    'small_mammal' => clinicSpeciesSmallMammal,
    'bird' => clinicSpeciesBird,
    'reptile' => clinicSpeciesReptile,
    'tortoise' => clinicSpeciesTortoise,
    'amphibian' => clinicSpeciesAmphibian,
    _ => code,
  };
}
