// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visit_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const VisitStatus _$SCHEDULED = const VisitStatus._('SCHEDULED');
const VisitStatus _$COMPLETED = const VisitStatus._('COMPLETED');
const VisitStatus _$NO_SHOW = const VisitStatus._('NO_SHOW');
const VisitStatus _$CANCELLED = const VisitStatus._('CANCELLED');
const VisitStatus _$RESCHEDULED = const VisitStatus._('RESCHEDULED');

VisitStatus _$valueOf(String name) {
  switch (name) {
    case 'SCHEDULED':
      return _$SCHEDULED;
    case 'COMPLETED':
      return _$COMPLETED;
    case 'NO_SHOW':
      return _$NO_SHOW;
    case 'CANCELLED':
      return _$CANCELLED;
    case 'RESCHEDULED':
      return _$RESCHEDULED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<VisitStatus> _$values = BuiltSet<VisitStatus>(
  const <VisitStatus>[
    _$SCHEDULED,
    _$COMPLETED,
    _$NO_SHOW,
    _$CANCELLED,
    _$RESCHEDULED,
  ],
);

class _$VisitStatusMeta {
  const _$VisitStatusMeta();
  VisitStatus get SCHEDULED => _$SCHEDULED;
  VisitStatus get COMPLETED => _$COMPLETED;
  VisitStatus get NO_SHOW => _$NO_SHOW;
  VisitStatus get CANCELLED => _$CANCELLED;
  VisitStatus get RESCHEDULED => _$RESCHEDULED;
  VisitStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<VisitStatus> get values => _$values;
}

mixin _$VisitStatusMixin {
  // ignore: non_constant_identifier_names
  _$VisitStatusMeta get VisitStatus => const _$VisitStatusMeta();
}

Serializer<VisitStatus> _$visitStatusSerializer = _$VisitStatusSerializer();

class _$VisitStatusSerializer implements PrimitiveSerializer<VisitStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'SCHEDULED': 'SCHEDULED',
    'COMPLETED': 'COMPLETED',
    'NO_SHOW': 'NO_SHOW',
    'CANCELLED': 'CANCELLED',
    'RESCHEDULED': 'RESCHEDULED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'SCHEDULED': 'SCHEDULED',
    'COMPLETED': 'COMPLETED',
    'NO_SHOW': 'NO_SHOW',
    'CANCELLED': 'CANCELLED',
    'RESCHEDULED': 'RESCHEDULED',
  };

  @override
  final Iterable<Type> types = const <Type>[VisitStatus];
  @override
  final String wireName = 'VisitStatus';

  @override
  Object serialize(
    Serializers serializers,
    VisitStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  VisitStatus deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => VisitStatus.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
