//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'property_status.g.dart';

class PropertyStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PLANNED')
  static const PropertyStatus PLANNED = _$PLANNED;
  @BuiltValueEnumConst(wireName: r'UNDER_CONSTRUCTION')
  static const PropertyStatus UNDER_CONSTRUCTION = _$UNDER_CONSTRUCTION;
  @BuiltValueEnumConst(wireName: r'READY')
  static const PropertyStatus READY = _$READY;
  @BuiltValueEnumConst(wireName: r'SOLD_OUT')
  static const PropertyStatus SOLD_OUT = _$SOLD_OUT;
  @BuiltValueEnumConst(wireName: r'INACTIVE')
  static const PropertyStatus INACTIVE = _$INACTIVE;

  static Serializer<PropertyStatus> get serializer => _$propertyStatusSerializer;

  const PropertyStatus._(String name): super(name);

  static BuiltSet<PropertyStatus> get values => _$values;
  static PropertyStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class PropertyStatusMixin = Object with _$PropertyStatusMixin;

