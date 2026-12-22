// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_type.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TaskType _$CALL = const TaskType._('CALL');
const TaskType _$WHATSAPP = const TaskType._('WHATSAPP');
const TaskType _$MEETING = const TaskType._('MEETING');
const TaskType _$SITE_VISIT = const TaskType._('SITE_VISIT');
const TaskType _$EMAIL = const TaskType._('EMAIL');
const TaskType _$OTHER = const TaskType._('OTHER');

TaskType _$valueOf(String name) {
  switch (name) {
    case 'CALL':
      return _$CALL;
    case 'WHATSAPP':
      return _$WHATSAPP;
    case 'MEETING':
      return _$MEETING;
    case 'SITE_VISIT':
      return _$SITE_VISIT;
    case 'EMAIL':
      return _$EMAIL;
    case 'OTHER':
      return _$OTHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TaskType> _$values = BuiltSet<TaskType>(const <TaskType>[
  _$CALL,
  _$WHATSAPP,
  _$MEETING,
  _$SITE_VISIT,
  _$EMAIL,
  _$OTHER,
]);

class _$TaskTypeMeta {
  const _$TaskTypeMeta();
  TaskType get CALL => _$CALL;
  TaskType get WHATSAPP => _$WHATSAPP;
  TaskType get MEETING => _$MEETING;
  TaskType get SITE_VISIT => _$SITE_VISIT;
  TaskType get EMAIL => _$EMAIL;
  TaskType get OTHER => _$OTHER;
  TaskType valueOf(String name) => _$valueOf(name);
  BuiltSet<TaskType> get values => _$values;
}

mixin _$TaskTypeMixin {
  // ignore: non_constant_identifier_names
  _$TaskTypeMeta get TaskType => const _$TaskTypeMeta();
}

Serializer<TaskType> _$taskTypeSerializer = _$TaskTypeSerializer();

class _$TaskTypeSerializer implements PrimitiveSerializer<TaskType> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'CALL': 'CALL',
    'WHATSAPP': 'WHATSAPP',
    'MEETING': 'MEETING',
    'SITE_VISIT': 'SITE_VISIT',
    'EMAIL': 'EMAIL',
    'OTHER': 'OTHER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'CALL': 'CALL',
    'WHATSAPP': 'WHATSAPP',
    'MEETING': 'MEETING',
    'SITE_VISIT': 'SITE_VISIT',
    'EMAIL': 'EMAIL',
    'OTHER': 'OTHER',
  };

  @override
  final Iterable<Type> types = const <Type>[TaskType];
  @override
  final String wireName = 'TaskType';

  @override
  Object serialize(
    Serializers serializers,
    TaskType object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  TaskType deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => TaskType.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
