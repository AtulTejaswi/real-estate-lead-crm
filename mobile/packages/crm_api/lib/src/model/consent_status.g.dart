// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consent_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ConsentStatus _$UNKNOWN = const ConsentStatus._('UNKNOWN');
const ConsentStatus _$CONSENTED = const ConsentStatus._('CONSENTED');
const ConsentStatus _$REFUSED = const ConsentStatus._('REFUSED');
const ConsentStatus _$WITHDRAWN = const ConsentStatus._('WITHDRAWN');

ConsentStatus _$valueOf(String name) {
  switch (name) {
    case 'UNKNOWN':
      return _$UNKNOWN;
    case 'CONSENTED':
      return _$CONSENTED;
    case 'REFUSED':
      return _$REFUSED;
    case 'WITHDRAWN':
      return _$WITHDRAWN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ConsentStatus> _$values = BuiltSet<ConsentStatus>(
  const <ConsentStatus>[_$UNKNOWN, _$CONSENTED, _$REFUSED, _$WITHDRAWN],
);

class _$ConsentStatusMeta {
  const _$ConsentStatusMeta();
  ConsentStatus get UNKNOWN => _$UNKNOWN;
  ConsentStatus get CONSENTED => _$CONSENTED;
  ConsentStatus get REFUSED => _$REFUSED;
  ConsentStatus get WITHDRAWN => _$WITHDRAWN;
  ConsentStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<ConsentStatus> get values => _$values;
}

mixin _$ConsentStatusMixin {
  // ignore: non_constant_identifier_names
  _$ConsentStatusMeta get ConsentStatus => const _$ConsentStatusMeta();
}

Serializer<ConsentStatus> _$consentStatusSerializer =
    _$ConsentStatusSerializer();

class _$ConsentStatusSerializer implements PrimitiveSerializer<ConsentStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'UNKNOWN': 'UNKNOWN',
    'CONSENTED': 'CONSENTED',
    'REFUSED': 'REFUSED',
    'WITHDRAWN': 'WITHDRAWN',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'UNKNOWN': 'UNKNOWN',
    'CONSENTED': 'CONSENTED',
    'REFUSED': 'REFUSED',
    'WITHDRAWN': 'WITHDRAWN',
  };

  @override
  final Iterable<Type> types = const <Type>[ConsentStatus];
  @override
  final String wireName = 'ConsentStatus';

  @override
  Object serialize(
    Serializers serializers,
    ConsentStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  ConsentStatus deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => ConsentStatus.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
