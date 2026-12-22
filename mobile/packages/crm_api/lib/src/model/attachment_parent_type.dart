//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attachment_parent_type.g.dart';

class AttachmentParentType extends EnumClass {

  @BuiltValueEnumConst(wireName: r'LEAD')
  static const AttachmentParentType LEAD = _$LEAD;
  @BuiltValueEnumConst(wireName: r'PROPERTY')
  static const AttachmentParentType PROPERTY = _$PROPERTY;
  @BuiltValueEnumConst(wireName: r'ORGANIZATION_LOGO')
  static const AttachmentParentType ORGANIZATION_LOGO = _$ORGANIZATION_LOGO;

  static Serializer<AttachmentParentType> get serializer => _$attachmentParentTypeSerializer;

  const AttachmentParentType._(String name): super(name);

  static BuiltSet<AttachmentParentType> get values => _$values;
  static AttachmentParentType valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class AttachmentParentTypeMixin = Object with _$AttachmentParentTypeMixin;

