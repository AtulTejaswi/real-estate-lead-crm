//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'visit_outcome.g.dart';

class VisitOutcome extends EnumClass {

  @BuiltValueEnumConst(wireName: r'COMPLETED')
  static const VisitOutcome COMPLETED = _$COMPLETED;
  @BuiltValueEnumConst(wireName: r'NO_SHOW')
  static const VisitOutcome NO_SHOW = _$NO_SHOW;
  @BuiltValueEnumConst(wireName: r'CANCELLED')
  static const VisitOutcome CANCELLED = _$CANCELLED;
  @BuiltValueEnumConst(wireName: r'RESCHEDULED')
  static const VisitOutcome RESCHEDULED = _$RESCHEDULED;

  static Serializer<VisitOutcome> get serializer => _$visitOutcomeSerializer;

  const VisitOutcome._(String name): super(name);

  static BuiltSet<VisitOutcome> get values => _$values;
  static VisitOutcome valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class VisitOutcomeMixin = Object with _$VisitOutcomeMixin;

