//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lead_priority.g.dart';

class LeadPriority extends EnumClass {

  @BuiltValueEnumConst(wireName: r'LOW')
  static const LeadPriority LOW = _$LOW;
  @BuiltValueEnumConst(wireName: r'MEDIUM')
  static const LeadPriority MEDIUM = _$MEDIUM;
  @BuiltValueEnumConst(wireName: r'HIGH')
  static const LeadPriority HIGH = _$HIGH;
  @BuiltValueEnumConst(wireName: r'URGENT')
  static const LeadPriority URGENT = _$URGENT;

  static Serializer<LeadPriority> get serializer => _$leadPrioritySerializer;

  const LeadPriority._(String name): super(name);

  static BuiltSet<LeadPriority> get values => _$values;
  static LeadPriority valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class LeadPriorityMixin = Object with _$LeadPriorityMixin;

