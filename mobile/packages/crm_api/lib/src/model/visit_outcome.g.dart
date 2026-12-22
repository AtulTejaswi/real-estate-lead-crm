// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visit_outcome.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const VisitOutcome _$COMPLETED = const VisitOutcome._('COMPLETED');
const VisitOutcome _$NO_SHOW = const VisitOutcome._('NO_SHOW');
const VisitOutcome _$CANCELLED = const VisitOutcome._('CANCELLED');
const VisitOutcome _$RESCHEDULED = const VisitOutcome._('RESCHEDULED');

VisitOutcome _$valueOf(String name) {
  switch (name) {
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

final BuiltSet<VisitOutcome> _$values = BuiltSet<VisitOutcome>(
  const <VisitOutcome>[_$COMPLETED, _$NO_SHOW, _$CANCELLED, _$RESCHEDULED],
);

class _$VisitOutcomeMeta {
  const _$VisitOutcomeMeta();
  VisitOutcome get COMPLETED => _$COMPLETED;
  VisitOutcome get NO_SHOW => _$NO_SHOW;
  VisitOutcome get CANCELLED => _$CANCELLED;
  VisitOutcome get RESCHEDULED => _$RESCHEDULED;
  VisitOutcome valueOf(String name) => _$valueOf(name);
  BuiltSet<VisitOutcome> get values => _$values;
}

mixin _$VisitOutcomeMixin {
  // ignore: non_constant_identifier_names
  _$VisitOutcomeMeta get VisitOutcome => const _$VisitOutcomeMeta();
}

Serializer<VisitOutcome> _$visitOutcomeSerializer = _$VisitOutcomeSerializer();

class _$VisitOutcomeSerializer implements PrimitiveSerializer<VisitOutcome> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'COMPLETED': 'COMPLETED',
    'NO_SHOW': 'NO_SHOW',
    'CANCELLED': 'CANCELLED',
    'RESCHEDULED': 'RESCHEDULED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'COMPLETED': 'COMPLETED',
    'NO_SHOW': 'NO_SHOW',
    'CANCELLED': 'CANCELLED',
    'RESCHEDULED': 'RESCHEDULED',
  };

  @override
  final Iterable<Type> types = const <Type>[VisitOutcome];
  @override
  final String wireName = 'VisitOutcome';

  @override
  Object serialize(
    Serializers serializers,
    VisitOutcome object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  VisitOutcome deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => VisitOutcome.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
