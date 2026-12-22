// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stage_category.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StageCategory _$OPEN = const StageCategory._('OPEN');
const StageCategory _$WON = const StageCategory._('WON');
const StageCategory _$LOST = const StageCategory._('LOST');

StageCategory _$valueOf(String name) {
  switch (name) {
    case 'OPEN':
      return _$OPEN;
    case 'WON':
      return _$WON;
    case 'LOST':
      return _$LOST;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StageCategory> _$values = BuiltSet<StageCategory>(
  const <StageCategory>[_$OPEN, _$WON, _$LOST],
);

class _$StageCategoryMeta {
  const _$StageCategoryMeta();
  StageCategory get OPEN => _$OPEN;
  StageCategory get WON => _$WON;
  StageCategory get LOST => _$LOST;
  StageCategory valueOf(String name) => _$valueOf(name);
  BuiltSet<StageCategory> get values => _$values;
}

mixin _$StageCategoryMixin {
  // ignore: non_constant_identifier_names
  _$StageCategoryMeta get StageCategory => const _$StageCategoryMeta();
}

Serializer<StageCategory> _$stageCategorySerializer =
    _$StageCategorySerializer();

class _$StageCategorySerializer implements PrimitiveSerializer<StageCategory> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'OPEN': 'OPEN',
    'WON': 'WON',
    'LOST': 'LOST',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'OPEN': 'OPEN',
    'WON': 'WON',
    'LOST': 'LOST',
  };

  @override
  final Iterable<Type> types = const <Type>[StageCategory];
  @override
  final String wireName = 'StageCategory';

  @override
  Object serialize(
    Serializers serializers,
    StageCategory object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  StageCategory deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => StageCategory.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
