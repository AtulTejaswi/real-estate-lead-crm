// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_resource.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ExportResource _$LEADS = const ExportResource._('LEADS');
const ExportResource _$FOLLOW_UPS = const ExportResource._('FOLLOW_UPS');
const ExportResource _$SITE_VISITS = const ExportResource._('SITE_VISITS');

ExportResource _$valueOf(String name) {
  switch (name) {
    case 'LEADS':
      return _$LEADS;
    case 'FOLLOW_UPS':
      return _$FOLLOW_UPS;
    case 'SITE_VISITS':
      return _$SITE_VISITS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ExportResource> _$values = BuiltSet<ExportResource>(
  const <ExportResource>[_$LEADS, _$FOLLOW_UPS, _$SITE_VISITS],
);

class _$ExportResourceMeta {
  const _$ExportResourceMeta();
  ExportResource get LEADS => _$LEADS;
  ExportResource get FOLLOW_UPS => _$FOLLOW_UPS;
  ExportResource get SITE_VISITS => _$SITE_VISITS;
  ExportResource valueOf(String name) => _$valueOf(name);
  BuiltSet<ExportResource> get values => _$values;
}

mixin _$ExportResourceMixin {
  // ignore: non_constant_identifier_names
  _$ExportResourceMeta get ExportResource => const _$ExportResourceMeta();
}

Serializer<ExportResource> _$exportResourceSerializer =
    _$ExportResourceSerializer();

class _$ExportResourceSerializer
    implements PrimitiveSerializer<ExportResource> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'LEADS': 'LEADS',
    'FOLLOW_UPS': 'FOLLOW_UPS',
    'SITE_VISITS': 'SITE_VISITS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'LEADS': 'LEADS',
    'FOLLOW_UPS': 'FOLLOW_UPS',
    'SITE_VISITS': 'SITE_VISITS',
  };

  @override
  final Iterable<Type> types = const <Type>[ExportResource];
  @override
  final String wireName = 'ExportResource';

  @override
  Object serialize(
    Serializers serializers,
    ExportResource object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  ExportResource deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => ExportResource.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
