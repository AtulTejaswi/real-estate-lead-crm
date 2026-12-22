//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'stage_category.g.dart';

class StageCategory extends EnumClass {

  @BuiltValueEnumConst(wireName: r'OPEN')
  static const StageCategory OPEN = _$OPEN;
  @BuiltValueEnumConst(wireName: r'WON')
  static const StageCategory WON = _$WON;
  @BuiltValueEnumConst(wireName: r'LOST')
  static const StageCategory LOST = _$LOST;

  static Serializer<StageCategory> get serializer => _$stageCategorySerializer;

  const StageCategory._(String name): super(name);

  static BuiltSet<StageCategory> get values => _$values;
  static StageCategory valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class StageCategoryMixin = Object with _$StageCategoryMixin;

