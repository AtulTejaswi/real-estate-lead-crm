// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_priority.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const LeadPriority _$LOW = const LeadPriority._('LOW');
const LeadPriority _$MEDIUM = const LeadPriority._('MEDIUM');
const LeadPriority _$HIGH = const LeadPriority._('HIGH');
const LeadPriority _$URGENT = const LeadPriority._('URGENT');

LeadPriority _$valueOf(String name) {
  switch (name) {
    case 'LOW':
      return _$LOW;
    case 'MEDIUM':
      return _$MEDIUM;
    case 'HIGH':
      return _$HIGH;
    case 'URGENT':
      return _$URGENT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<LeadPriority> _$values = BuiltSet<LeadPriority>(
  const <LeadPriority>[_$LOW, _$MEDIUM, _$HIGH, _$URGENT],
);

class _$LeadPriorityMeta {
  const _$LeadPriorityMeta();
  LeadPriority get LOW => _$LOW;
  LeadPriority get MEDIUM => _$MEDIUM;
  LeadPriority get HIGH => _$HIGH;
  LeadPriority get URGENT => _$URGENT;
  LeadPriority valueOf(String name) => _$valueOf(name);
  BuiltSet<LeadPriority> get values => _$values;
}

mixin _$LeadPriorityMixin {
  // ignore: non_constant_identifier_names
  _$LeadPriorityMeta get LeadPriority => const _$LeadPriorityMeta();
}

Serializer<LeadPriority> _$leadPrioritySerializer = _$LeadPrioritySerializer();

class _$LeadPrioritySerializer implements PrimitiveSerializer<LeadPriority> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'LOW': 'LOW',
    'MEDIUM': 'MEDIUM',
    'HIGH': 'HIGH',
    'URGENT': 'URGENT',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'LOW': 'LOW',
    'MEDIUM': 'MEDIUM',
    'HIGH': 'HIGH',
    'URGENT': 'URGENT',
  };

  @override
  final Iterable<Type> types = const <Type>[LeadPriority];
  @override
  final String wireName = 'LeadPriority';

  @override
  Object serialize(
    Serializers serializers,
    LeadPriority object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  LeadPriority deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => LeadPriority.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
