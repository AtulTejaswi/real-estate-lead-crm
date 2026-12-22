//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'export_job_status.g.dart';

class ExportJobStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'QUEUED')
  static const ExportJobStatus QUEUED = _$QUEUED;
  @BuiltValueEnumConst(wireName: r'RUNNING')
  static const ExportJobStatus RUNNING = _$RUNNING;
  @BuiltValueEnumConst(wireName: r'COMPLETED')
  static const ExportJobStatus COMPLETED = _$COMPLETED;
  @BuiltValueEnumConst(wireName: r'FAILED')
  static const ExportJobStatus FAILED = _$FAILED;
  @BuiltValueEnumConst(wireName: r'EXPIRED')
  static const ExportJobStatus EXPIRED = _$EXPIRED;

  static Serializer<ExportJobStatus> get serializer => _$exportJobStatusSerializer;

  const ExportJobStatus._(String name): super(name);

  static BuiltSet<ExportJobStatus> get values => _$values;
  static ExportJobStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ExportJobStatusMixin = Object with _$ExportJobStatusMixin;

