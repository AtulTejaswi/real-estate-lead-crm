//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'task_status.g.dart';

class TaskStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'OPEN')
  static const TaskStatus OPEN = _$OPEN;
  @BuiltValueEnumConst(wireName: r'COMPLETED')
  static const TaskStatus COMPLETED = _$COMPLETED;
  @BuiltValueEnumConst(wireName: r'CANCELLED')
  static const TaskStatus CANCELLED = _$CANCELLED;

  static Serializer<TaskStatus> get serializer => _$taskStatusSerializer;

  const TaskStatus._(String name): super(name);

  static BuiltSet<TaskStatus> get values => _$values;
  static TaskStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class TaskStatusMixin = Object with _$TaskStatusMixin;

