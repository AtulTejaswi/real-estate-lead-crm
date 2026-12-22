//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'bulk_action.g.dart';

class BulkAction extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ASSIGN')
  static const BulkAction ASSIGN = _$ASSIGN;
  @BuiltValueEnumConst(wireName: r'CHANGE_STAGE')
  static const BulkAction CHANGE_STAGE = _$CHANGE_STAGE;
  @BuiltValueEnumConst(wireName: r'ADD_TAGS')
  static const BulkAction ADD_TAGS = _$ADD_TAGS;
  @BuiltValueEnumConst(wireName: r'REMOVE_TAGS')
  static const BulkAction REMOVE_TAGS = _$REMOVE_TAGS;

  static Serializer<BulkAction> get serializer => _$bulkActionSerializer;

  const BulkAction._(String name): super(name);

  static BuiltSet<BulkAction> get values => _$values;
  static BulkAction valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class BulkActionMixin = Object with _$BulkActionMixin;

