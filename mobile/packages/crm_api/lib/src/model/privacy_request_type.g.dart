// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_request_type.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PrivacyRequestType _$ACCESS = const PrivacyRequestType._('ACCESS');
const PrivacyRequestType _$EXPORT = const PrivacyRequestType._('EXPORT');
const PrivacyRequestType _$CORRECTION = const PrivacyRequestType._(
  'CORRECTION',
);
const PrivacyRequestType _$ERASURE = const PrivacyRequestType._('ERASURE');
const PrivacyRequestType _$DO_NOT_CONTACT = const PrivacyRequestType._(
  'DO_NOT_CONTACT',
);
const PrivacyRequestType _$GRIEVANCE = const PrivacyRequestType._('GRIEVANCE');
const PrivacyRequestType _$NOMINATION = const PrivacyRequestType._(
  'NOMINATION',
);

PrivacyRequestType _$valueOf(String name) {
  switch (name) {
    case 'ACCESS':
      return _$ACCESS;
    case 'EXPORT':
      return _$EXPORT;
    case 'CORRECTION':
      return _$CORRECTION;
    case 'ERASURE':
      return _$ERASURE;
    case 'DO_NOT_CONTACT':
      return _$DO_NOT_CONTACT;
    case 'GRIEVANCE':
      return _$GRIEVANCE;
    case 'NOMINATION':
      return _$NOMINATION;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PrivacyRequestType> _$values = BuiltSet<PrivacyRequestType>(
  const <PrivacyRequestType>[
    _$ACCESS,
    _$EXPORT,
    _$CORRECTION,
    _$ERASURE,
    _$DO_NOT_CONTACT,
    _$GRIEVANCE,
    _$NOMINATION,
  ],
);

class _$PrivacyRequestTypeMeta {
  const _$PrivacyRequestTypeMeta();
  PrivacyRequestType get ACCESS => _$ACCESS;
  PrivacyRequestType get EXPORT => _$EXPORT;
  PrivacyRequestType get CORRECTION => _$CORRECTION;
  PrivacyRequestType get ERASURE => _$ERASURE;
  PrivacyRequestType get DO_NOT_CONTACT => _$DO_NOT_CONTACT;
  PrivacyRequestType get GRIEVANCE => _$GRIEVANCE;
  PrivacyRequestType get NOMINATION => _$NOMINATION;
  PrivacyRequestType valueOf(String name) => _$valueOf(name);
  BuiltSet<PrivacyRequestType> get values => _$values;
}

mixin _$PrivacyRequestTypeMixin {
  // ignore: non_constant_identifier_names
  _$PrivacyRequestTypeMeta get PrivacyRequestType =>
      const _$PrivacyRequestTypeMeta();
}

Serializer<PrivacyRequestType> _$privacyRequestTypeSerializer =
    _$PrivacyRequestTypeSerializer();

class _$PrivacyRequestTypeSerializer
    implements PrimitiveSerializer<PrivacyRequestType> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACCESS': 'ACCESS',
    'EXPORT': 'EXPORT',
    'CORRECTION': 'CORRECTION',
    'ERASURE': 'ERASURE',
    'DO_NOT_CONTACT': 'DO_NOT_CONTACT',
    'GRIEVANCE': 'GRIEVANCE',
    'NOMINATION': 'NOMINATION',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACCESS': 'ACCESS',
    'EXPORT': 'EXPORT',
    'CORRECTION': 'CORRECTION',
    'ERASURE': 'ERASURE',
    'DO_NOT_CONTACT': 'DO_NOT_CONTACT',
    'GRIEVANCE': 'GRIEVANCE',
    'NOMINATION': 'NOMINATION',
  };

  @override
  final Iterable<Type> types = const <Type>[PrivacyRequestType];
  @override
  final String wireName = 'PrivacyRequestType';

  @override
  Object serialize(
    Serializers serializers,
    PrivacyRequestType object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  PrivacyRequestType deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => PrivacyRequestType.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
