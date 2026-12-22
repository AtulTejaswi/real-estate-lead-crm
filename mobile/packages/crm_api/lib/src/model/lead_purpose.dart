//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lead_purpose.g.dart';

class LeadPurpose extends EnumClass {

  @BuiltValueEnumConst(wireName: r'BUY')
  static const LeadPurpose BUY = _$BUY;
  @BuiltValueEnumConst(wireName: r'RENT')
  static const LeadPurpose RENT = _$RENT;
  @BuiltValueEnumConst(wireName: r'INVEST')
  static const LeadPurpose INVEST = _$INVEST;

  static Serializer<LeadPurpose> get serializer => _$leadPurposeSerializer;

  const LeadPurpose._(String name): super(name);

  static BuiltSet<LeadPurpose> get values => _$values;
  static LeadPurpose valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class LeadPurposeMixin = Object with _$LeadPurposeMixin;

