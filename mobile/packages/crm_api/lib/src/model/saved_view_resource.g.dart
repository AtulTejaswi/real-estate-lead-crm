// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_view_resource.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SavedViewResource _$LEADS = const SavedViewResource._('LEADS');
const SavedViewResource _$FOLLOW_UPS = const SavedViewResource._('FOLLOW_UPS');
const SavedViewResource _$SITE_VISITS = const SavedViewResource._(
  'SITE_VISITS',
);

SavedViewResource _$valueOf(String name) {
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

final BuiltSet<SavedViewResource> _$values = BuiltSet<SavedViewResource>(
  const <SavedViewResource>[_$LEADS, _$FOLLOW_UPS, _$SITE_VISITS],
);

class _$SavedViewResourceMeta {
  const _$SavedViewResourceMeta();
  SavedViewResource get LEADS => _$LEADS;
  SavedViewResource get FOLLOW_UPS => _$FOLLOW_UPS;
  SavedViewResource get SITE_VISITS => _$SITE_VISITS;
  SavedViewResource valueOf(String name) => _$valueOf(name);
  BuiltSet<SavedViewResource> get values => _$values;
}

mixin _$SavedViewResourceMixin {
  // ignore: non_constant_identifier_names
  _$SavedViewResourceMeta get SavedViewResource =>
      const _$SavedViewResourceMeta();
}

Serializer<SavedViewResource> _$savedViewResourceSerializer =
    _$SavedViewResourceSerializer();

class _$SavedViewResourceSerializer
    implements PrimitiveSerializer<SavedViewResource> {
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
  final Iterable<Type> types = const <Type>[SavedViewResource];
  @override
  final String wireName = 'SavedViewResource';

  @override
  Object serialize(
    Serializers serializers,
    SavedViewResource object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  SavedViewResource deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => SavedViewResource.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
