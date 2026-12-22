// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ScanStatus _$PENDING = const ScanStatus._('PENDING');
const ScanStatus _$CLEAN = const ScanStatus._('CLEAN');
const ScanStatus _$INFECTED = const ScanStatus._('INFECTED');
const ScanStatus _$FAILED = const ScanStatus._('FAILED');

ScanStatus _$valueOf(String name) {
  switch (name) {
    case 'PENDING':
      return _$PENDING;
    case 'CLEAN':
      return _$CLEAN;
    case 'INFECTED':
      return _$INFECTED;
    case 'FAILED':
      return _$FAILED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ScanStatus> _$values = BuiltSet<ScanStatus>(const <ScanStatus>[
  _$PENDING,
  _$CLEAN,
  _$INFECTED,
  _$FAILED,
]);

class _$ScanStatusMeta {
  const _$ScanStatusMeta();
  ScanStatus get PENDING => _$PENDING;
  ScanStatus get CLEAN => _$CLEAN;
  ScanStatus get INFECTED => _$INFECTED;
  ScanStatus get FAILED => _$FAILED;
  ScanStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<ScanStatus> get values => _$values;
}

mixin _$ScanStatusMixin {
  // ignore: non_constant_identifier_names
  _$ScanStatusMeta get ScanStatus => const _$ScanStatusMeta();
}

Serializer<ScanStatus> _$scanStatusSerializer = _$ScanStatusSerializer();

class _$ScanStatusSerializer implements PrimitiveSerializer<ScanStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PENDING': 'PENDING',
    'CLEAN': 'CLEAN',
    'INFECTED': 'INFECTED',
    'FAILED': 'FAILED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PENDING': 'PENDING',
    'CLEAN': 'CLEAN',
    'INFECTED': 'INFECTED',
    'FAILED': 'FAILED',
  };

  @override
  final Iterable<Type> types = const <Type>[ScanStatus];
  @override
  final String wireName = 'ScanStatus';

  @override
  Object serialize(
    Serializers serializers,
    ScanStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  ScanStatus deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => ScanStatus.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
