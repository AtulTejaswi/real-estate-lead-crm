// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_job_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ExportJobStatus _$QUEUED = const ExportJobStatus._('QUEUED');
const ExportJobStatus _$RUNNING = const ExportJobStatus._('RUNNING');
const ExportJobStatus _$COMPLETED = const ExportJobStatus._('COMPLETED');
const ExportJobStatus _$FAILED = const ExportJobStatus._('FAILED');
const ExportJobStatus _$EXPIRED = const ExportJobStatus._('EXPIRED');

ExportJobStatus _$valueOf(String name) {
  switch (name) {
    case 'QUEUED':
      return _$QUEUED;
    case 'RUNNING':
      return _$RUNNING;
    case 'COMPLETED':
      return _$COMPLETED;
    case 'FAILED':
      return _$FAILED;
    case 'EXPIRED':
      return _$EXPIRED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ExportJobStatus> _$values = BuiltSet<ExportJobStatus>(
  const <ExportJobStatus>[
    _$QUEUED,
    _$RUNNING,
    _$COMPLETED,
    _$FAILED,
    _$EXPIRED,
  ],
);

class _$ExportJobStatusMeta {
  const _$ExportJobStatusMeta();
  ExportJobStatus get QUEUED => _$QUEUED;
  ExportJobStatus get RUNNING => _$RUNNING;
  ExportJobStatus get COMPLETED => _$COMPLETED;
  ExportJobStatus get FAILED => _$FAILED;
  ExportJobStatus get EXPIRED => _$EXPIRED;
  ExportJobStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<ExportJobStatus> get values => _$values;
}

mixin _$ExportJobStatusMixin {
  // ignore: non_constant_identifier_names
  _$ExportJobStatusMeta get ExportJobStatus => const _$ExportJobStatusMeta();
}

Serializer<ExportJobStatus> _$exportJobStatusSerializer =
    _$ExportJobStatusSerializer();

class _$ExportJobStatusSerializer
    implements PrimitiveSerializer<ExportJobStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'QUEUED': 'QUEUED',
    'RUNNING': 'RUNNING',
    'COMPLETED': 'COMPLETED',
    'FAILED': 'FAILED',
    'EXPIRED': 'EXPIRED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'QUEUED': 'QUEUED',
    'RUNNING': 'RUNNING',
    'COMPLETED': 'COMPLETED',
    'FAILED': 'FAILED',
    'EXPIRED': 'EXPIRED',
  };

  @override
  final Iterable<Type> types = const <Type>[ExportJobStatus];
  @override
  final String wireName = 'ExportJobStatus';

  @override
  Object serialize(
    Serializers serializers,
    ExportJobStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  ExportJobStatus deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => ExportJobStatus.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
