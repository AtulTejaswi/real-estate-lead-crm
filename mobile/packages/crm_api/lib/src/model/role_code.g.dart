// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role_code.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RoleCode _$ADMIN = const RoleCode._('ADMIN');
const RoleCode _$MANAGER = const RoleCode._('MANAGER');
const RoleCode _$AGENT = const RoleCode._('AGENT');

RoleCode _$valueOf(String name) {
  switch (name) {
    case 'ADMIN':
      return _$ADMIN;
    case 'MANAGER':
      return _$MANAGER;
    case 'AGENT':
      return _$AGENT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RoleCode> _$values = BuiltSet<RoleCode>(const <RoleCode>[
  _$ADMIN,
  _$MANAGER,
  _$AGENT,
]);

class _$RoleCodeMeta {
  const _$RoleCodeMeta();
  RoleCode get ADMIN => _$ADMIN;
  RoleCode get MANAGER => _$MANAGER;
  RoleCode get AGENT => _$AGENT;
  RoleCode valueOf(String name) => _$valueOf(name);
  BuiltSet<RoleCode> get values => _$values;
}

mixin _$RoleCodeMixin {
  // ignore: non_constant_identifier_names
  _$RoleCodeMeta get RoleCode => const _$RoleCodeMeta();
}

Serializer<RoleCode> _$roleCodeSerializer = _$RoleCodeSerializer();

class _$RoleCodeSerializer implements PrimitiveSerializer<RoleCode> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ADMIN': 'ADMIN',
    'MANAGER': 'MANAGER',
    'AGENT': 'AGENT',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ADMIN': 'ADMIN',
    'MANAGER': 'MANAGER',
    'AGENT': 'AGENT',
  };

  @override
  final Iterable<Type> types = const <Type>[RoleCode];
  @override
  final String wireName = 'RoleCode';

  @override
  Object serialize(
    Serializers serializers,
    RoleCode object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  RoleCode deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => RoleCode.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
