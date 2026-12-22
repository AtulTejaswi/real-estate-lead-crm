// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_purpose.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const LeadPurpose _$BUY = const LeadPurpose._('BUY');
const LeadPurpose _$RENT = const LeadPurpose._('RENT');
const LeadPurpose _$INVEST = const LeadPurpose._('INVEST');

LeadPurpose _$valueOf(String name) {
  switch (name) {
    case 'BUY':
      return _$BUY;
    case 'RENT':
      return _$RENT;
    case 'INVEST':
      return _$INVEST;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<LeadPurpose> _$values = BuiltSet<LeadPurpose>(
  const <LeadPurpose>[_$BUY, _$RENT, _$INVEST],
);

class _$LeadPurposeMeta {
  const _$LeadPurposeMeta();
  LeadPurpose get BUY => _$BUY;
  LeadPurpose get RENT => _$RENT;
  LeadPurpose get INVEST => _$INVEST;
  LeadPurpose valueOf(String name) => _$valueOf(name);
  BuiltSet<LeadPurpose> get values => _$values;
}

mixin _$LeadPurposeMixin {
  // ignore: non_constant_identifier_names
  _$LeadPurposeMeta get LeadPurpose => const _$LeadPurposeMeta();
}

Serializer<LeadPurpose> _$leadPurposeSerializer = _$LeadPurposeSerializer();

class _$LeadPurposeSerializer implements PrimitiveSerializer<LeadPurpose> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'BUY': 'BUY',
    'RENT': 'RENT',
    'INVEST': 'INVEST',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'BUY': 'BUY',
    'RENT': 'RENT',
    'INVEST': 'INVEST',
  };

  @override
  final Iterable<Type> types = const <Type>[LeadPurpose];
  @override
  final String wireName = 'LeadPurpose';

  @override
  Object serialize(
    Serializers serializers,
    LeadPurpose object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  LeadPurpose deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => LeadPurpose.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
