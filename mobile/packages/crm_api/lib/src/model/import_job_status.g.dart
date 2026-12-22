// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_job_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ImportJobStatus _$UPLOADED = const ImportJobStatus._('UPLOADED');
const ImportJobStatus _$MAPPED = const ImportJobStatus._('MAPPED');
const ImportJobStatus _$VALIDATED = const ImportJobStatus._('VALIDATED');
const ImportJobStatus _$COMMITTING = const ImportJobStatus._('COMMITTING');
const ImportJobStatus _$COMPLETED = const ImportJobStatus._('COMPLETED');
const ImportJobStatus _$FAILED = const ImportJobStatus._('FAILED');
const ImportJobStatus _$CANCELLED = const ImportJobStatus._('CANCELLED');

ImportJobStatus _$valueOf(String name) {
  switch (name) {
    case 'UPLOADED':
      return _$UPLOADED;
    case 'MAPPED':
      return _$MAPPED;
    case 'VALIDATED':
      return _$VALIDATED;
    case 'COMMITTING':
      return _$COMMITTING;
    case 'COMPLETED':
      return _$COMPLETED;
    case 'FAILED':
      return _$FAILED;
    case 'CANCELLED':
      return _$CANCELLED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ImportJobStatus> _$values = BuiltSet<ImportJobStatus>(
  const <ImportJobStatus>[
    _$UPLOADED,
    _$MAPPED,
    _$VALIDATED,
    _$COMMITTING,
    _$COMPLETED,
    _$FAILED,
    _$CANCELLED,
  ],
);

class _$ImportJobStatusMeta {
  const _$ImportJobStatusMeta();
  ImportJobStatus get UPLOADED => _$UPLOADED;
  ImportJobStatus get MAPPED => _$MAPPED;
  ImportJobStatus get VALIDATED => _$VALIDATED;
  ImportJobStatus get COMMITTING => _$COMMITTING;
  ImportJobStatus get COMPLETED => _$COMPLETED;
  ImportJobStatus get FAILED => _$FAILED;
  ImportJobStatus get CANCELLED => _$CANCELLED;
  ImportJobStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<ImportJobStatus> get values => _$values;
}

mixin _$ImportJobStatusMixin {
  // ignore: non_constant_identifier_names
  _$ImportJobStatusMeta get ImportJobStatus => const _$ImportJobStatusMeta();
}

Serializer<ImportJobStatus> _$importJobStatusSerializer =
    _$ImportJobStatusSerializer();

class _$ImportJobStatusSerializer
    implements PrimitiveSerializer<ImportJobStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'UPLOADED': 'UPLOADED',
    'MAPPED': 'MAPPED',
    'VALIDATED': 'VALIDATED',
    'COMMITTING': 'COMMITTING',
    'COMPLETED': 'COMPLETED',
    'FAILED': 'FAILED',
    'CANCELLED': 'CANCELLED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'UPLOADED': 'UPLOADED',
    'MAPPED': 'MAPPED',
    'VALIDATED': 'VALIDATED',
    'COMMITTING': 'COMMITTING',
    'COMPLETED': 'COMPLETED',
    'FAILED': 'FAILED',
    'CANCELLED': 'CANCELLED',
  };

  @override
  final Iterable<Type> types = const <Type>[ImportJobStatus];
  @override
  final String wireName = 'ImportJobStatus';

  @override
  Object serialize(
    Serializers serializers,
    ImportJobStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  ImportJobStatus deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => ImportJobStatus.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
