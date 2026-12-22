// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'property_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PropertyStatus _$PLANNED = const PropertyStatus._('PLANNED');
const PropertyStatus _$UNDER_CONSTRUCTION = const PropertyStatus._(
  'UNDER_CONSTRUCTION',
);
const PropertyStatus _$READY = const PropertyStatus._('READY');
const PropertyStatus _$SOLD_OUT = const PropertyStatus._('SOLD_OUT');
const PropertyStatus _$INACTIVE = const PropertyStatus._('INACTIVE');

PropertyStatus _$valueOf(String name) {
  switch (name) {
    case 'PLANNED':
      return _$PLANNED;
    case 'UNDER_CONSTRUCTION':
      return _$UNDER_CONSTRUCTION;
    case 'READY':
      return _$READY;
    case 'SOLD_OUT':
      return _$SOLD_OUT;
    case 'INACTIVE':
      return _$INACTIVE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PropertyStatus> _$values = BuiltSet<PropertyStatus>(
  const <PropertyStatus>[
    _$PLANNED,
    _$UNDER_CONSTRUCTION,
    _$READY,
    _$SOLD_OUT,
    _$INACTIVE,
  ],
);

class _$PropertyStatusMeta {
  const _$PropertyStatusMeta();
  PropertyStatus get PLANNED => _$PLANNED;
  PropertyStatus get UNDER_CONSTRUCTION => _$UNDER_CONSTRUCTION;
  PropertyStatus get READY => _$READY;
  PropertyStatus get SOLD_OUT => _$SOLD_OUT;
  PropertyStatus get INACTIVE => _$INACTIVE;
  PropertyStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<PropertyStatus> get values => _$values;
}

mixin _$PropertyStatusMixin {
  // ignore: non_constant_identifier_names
  _$PropertyStatusMeta get PropertyStatus => const _$PropertyStatusMeta();
}

Serializer<PropertyStatus> _$propertyStatusSerializer =
    _$PropertyStatusSerializer();

class _$PropertyStatusSerializer
    implements PrimitiveSerializer<PropertyStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PLANNED': 'PLANNED',
    'UNDER_CONSTRUCTION': 'UNDER_CONSTRUCTION',
    'READY': 'READY',
    'SOLD_OUT': 'SOLD_OUT',
    'INACTIVE': 'INACTIVE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PLANNED': 'PLANNED',
    'UNDER_CONSTRUCTION': 'UNDER_CONSTRUCTION',
    'READY': 'READY',
    'SOLD_OUT': 'SOLD_OUT',
    'INACTIVE': 'INACTIVE',
  };

  @override
  final Iterable<Type> types = const <Type>[PropertyStatus];
  @override
  final String wireName = 'PropertyStatus';

  @override
  Object serialize(
    Serializers serializers,
    PropertyStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  PropertyStatus deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => PropertyStatus.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
