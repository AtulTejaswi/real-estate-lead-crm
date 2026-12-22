//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'round_robin_scope.g.dart';

class RoundRobinScope extends EnumClass {

  @BuiltValueEnumConst(wireName: r'false')
  static const RoundRobinScope false_ = _$false_;
  @BuiltValueEnumConst(wireName: r'ORGANIZATION')
  static const RoundRobinScope ORGANIZATION = _$ORGANIZATION;
  @BuiltValueEnumConst(wireName: r'BY_SOURCE')
  static const RoundRobinScope BY_SOURCE = _$BY_SOURCE;

  static Serializer<RoundRobinScope> get serializer => _$roundRobinScopeSerializer;

  const RoundRobinScope._(String name): super(name);

  static BuiltSet<RoundRobinScope> get values => _$values;
  static RoundRobinScope valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class RoundRobinScopeMixin = Object with _$RoundRobinScopeMixin;

