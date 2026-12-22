// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TaskStatus _$OPEN = const TaskStatus._('OPEN');
const TaskStatus _$COMPLETED = const TaskStatus._('COMPLETED');
const TaskStatus _$CANCELLED = const TaskStatus._('CANCELLED');

TaskStatus _$valueOf(String name) {
  switch (name) {
    case 'OPEN':
      return _$OPEN;
    case 'COMPLETED':
      return _$COMPLETED;
    case 'CANCELLED':
      return _$CANCELLED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TaskStatus> _$values = BuiltSet<TaskStatus>(const <TaskStatus>[
  _$OPEN,
  _$COMPLETED,
  _$CANCELLED,
]);

class _$TaskStatusMeta {
  const _$TaskStatusMeta();
  TaskStatus get OPEN => _$OPEN;
  TaskStatus get COMPLETED => _$COMPLETED;
  TaskStatus get CANCELLED => _$CANCELLED;
  TaskStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<TaskStatus> get values => _$values;
}

mixin _$TaskStatusMixin {
  // ignore: non_constant_identifier_names
  _$TaskStatusMeta get TaskStatus => const _$TaskStatusMeta();
}

Serializer<TaskStatus> _$taskStatusSerializer = _$TaskStatusSerializer();

class _$TaskStatusSerializer implements PrimitiveSerializer<TaskStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'OPEN': 'OPEN',
    'COMPLETED': 'COMPLETED',
    'CANCELLED': 'CANCELLED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'OPEN': 'OPEN',
    'COMPLETED': 'COMPLETED',
    'CANCELLED': 'CANCELLED',
  };

  @override
  final Iterable<Type> types = const <Type>[TaskStatus];
  @override
  final String wireName = 'TaskStatus';

  @override
  Object serialize(
    Serializers serializers,
    TaskStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  TaskStatus deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => TaskStatus.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
