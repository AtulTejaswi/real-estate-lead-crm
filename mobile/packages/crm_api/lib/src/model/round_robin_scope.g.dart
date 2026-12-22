// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'round_robin_scope.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RoundRobinScope _$false_ = const RoundRobinScope._('false_');
const RoundRobinScope _$ORGANIZATION = const RoundRobinScope._('ORGANIZATION');
const RoundRobinScope _$BY_SOURCE = const RoundRobinScope._('BY_SOURCE');

RoundRobinScope _$valueOf(String name) {
  switch (name) {
    case 'false_':
      return _$false_;
    case 'ORGANIZATION':
      return _$ORGANIZATION;
    case 'BY_SOURCE':
      return _$BY_SOURCE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RoundRobinScope> _$values = BuiltSet<RoundRobinScope>(
  const <RoundRobinScope>[_$false_, _$ORGANIZATION, _$BY_SOURCE],
);

class _$RoundRobinScopeMeta {
  const _$RoundRobinScopeMeta();
  RoundRobinScope get false_ => _$false_;
  RoundRobinScope get ORGANIZATION => _$ORGANIZATION;
  RoundRobinScope get BY_SOURCE => _$BY_SOURCE;
  RoundRobinScope valueOf(String name) => _$valueOf(name);
  BuiltSet<RoundRobinScope> get values => _$values;
}

mixin _$RoundRobinScopeMixin {
  // ignore: non_constant_identifier_names
  _$RoundRobinScopeMeta get RoundRobinScope => const _$RoundRobinScopeMeta();
}

Serializer<RoundRobinScope> _$roundRobinScopeSerializer =
    _$RoundRobinScopeSerializer();

class _$RoundRobinScopeSerializer
    implements PrimitiveSerializer<RoundRobinScope> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'false_': 'false',
    'ORGANIZATION': 'ORGANIZATION',
    'BY_SOURCE': 'BY_SOURCE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'false': 'false_',
    'ORGANIZATION': 'ORGANIZATION',
    'BY_SOURCE': 'BY_SOURCE',
  };

  @override
  final Iterable<Type> types = const <Type>[RoundRobinScope];
  @override
  final String wireName = 'RoundRobinScope';

  @override
  Object serialize(
    Serializers serializers,
    RoundRobinScope object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  RoundRobinScope deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => RoundRobinScope.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
