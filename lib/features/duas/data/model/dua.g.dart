// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dua.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Dua _$DuaFromJson(Map<String, dynamic> json) => _Dua(
  id: json['id'] as String,
  arabic: json['arabic'] as String,
  transliteration: json['transliteration'] as String,
  meaning: Map<String, String>.from(json['meaning'] as Map),
  source:
      (json['source'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const {},
  verified: json['verified'] as bool? ?? false,
  url: json['url'] as String?,
  repeat: (json['repeat'] as num?)?.toInt() ?? 1,
  windows:
      (json['windows'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$DuaWindowTypeEnumMap, e))
          .toList() ??
      const [],
  occasions:
      (json['occasions'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$DuaOccasionEnumMap, e))
          .toList() ??
      const [],
  general: json['general'] as bool? ?? false,
  mine: json['mine'] as bool? ?? false,
);

Map<String, dynamic> _$DuaToJson(_Dua instance) => <String, dynamic>{
  'id': instance.id,
  'arabic': instance.arabic,
  'transliteration': instance.transliteration,
  'meaning': instance.meaning,
  'source': instance.source,
  'verified': instance.verified,
  'url': instance.url,
  'repeat': instance.repeat,
  'windows': instance.windows.map((e) => _$DuaWindowTypeEnumMap[e]!).toList(),
  'occasions': instance.occasions.map((e) => _$DuaOccasionEnumMap[e]!).toList(),
  'general': instance.general,
  'mine': instance.mine,
};

const _$DuaWindowTypeEnumMap = {
  DuaWindowType.lastThirdOfNight: 'lastThirdOfNight',
  DuaWindowType.adhanToIqama: 'adhanToIqama',
  DuaWindowType.afterPrayer: 'afterPrayer',
  DuaWindowType.fridayHour: 'fridayHour',
  DuaWindowType.morningAdhkar: 'morningAdhkar',
  DuaWindowType.eveningAdhkar: 'eveningAdhkar',
  DuaWindowType.iftar: 'iftar',
  DuaWindowType.suhoor: 'suhoor',
  DuaWindowType.qadrNight: 'qadrNight',
  DuaWindowType.arafah: 'arafah',
};

const _$DuaOccasionEnumMap = {
  DuaOccasion.waking: 'waking',
  DuaOccasion.sleep: 'sleep',
};
