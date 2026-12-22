// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachment_parent_type.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttachmentParentType _$LEAD = const AttachmentParentType._('LEAD');
const AttachmentParentType _$PROPERTY = const AttachmentParentType._(
  'PROPERTY',
);
const AttachmentParentType _$ORGANIZATION_LOGO = const AttachmentParentType._(
  'ORGANIZATION_LOGO',
);

AttachmentParentType _$valueOf(String name) {
  switch (name) {
    case 'LEAD':
      return _$LEAD;
    case 'PROPERTY':
      return _$PROPERTY;
    case 'ORGANIZATION_LOGO':
      return _$ORGANIZATION_LOGO;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttachmentParentType> _$values = BuiltSet<AttachmentParentType>(
  const <AttachmentParentType>[_$LEAD, _$PROPERTY, _$ORGANIZATION_LOGO],
);

class _$AttachmentParentTypeMeta {
  const _$AttachmentParentTypeMeta();
  AttachmentParentType get LEAD => _$LEAD;
  AttachmentParentType get PROPERTY => _$PROPERTY;
  AttachmentParentType get ORGANIZATION_LOGO => _$ORGANIZATION_LOGO;
  AttachmentParentType valueOf(String name) => _$valueOf(name);
  BuiltSet<AttachmentParentType> get values => _$values;
}

mixin _$AttachmentParentTypeMixin {
  // ignore: non_constant_identifier_names
  _$AttachmentParentTypeMeta get AttachmentParentType =>
      const _$AttachmentParentTypeMeta();
}

Serializer<AttachmentParentType> _$attachmentParentTypeSerializer =
    _$AttachmentParentTypeSerializer();

class _$AttachmentParentTypeSerializer
    implements PrimitiveSerializer<AttachmentParentType> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'LEAD': 'LEAD',
    'PROPERTY': 'PROPERTY',
    'ORGANIZATION_LOGO': 'ORGANIZATION_LOGO',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'LEAD': 'LEAD',
    'PROPERTY': 'PROPERTY',
    'ORGANIZATION_LOGO': 'ORGANIZATION_LOGO',
  };

  @override
  final Iterable<Type> types = const <Type>[AttachmentParentType];
  @override
  final String wireName = 'AttachmentParentType';

  @override
  Object serialize(
    Serializers serializers,
    AttachmentParentType object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  AttachmentParentType deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => AttachmentParentType.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
