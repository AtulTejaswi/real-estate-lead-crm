//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'scan_status.g.dart';

class ScanStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PENDING')
  static const ScanStatus PENDING = _$PENDING;
  @BuiltValueEnumConst(wireName: r'CLEAN')
  static const ScanStatus CLEAN = _$CLEAN;
  @BuiltValueEnumConst(wireName: r'INFECTED')
  static const ScanStatus INFECTED = _$INFECTED;
  @BuiltValueEnumConst(wireName: r'FAILED')
  static const ScanStatus FAILED = _$FAILED;

  static Serializer<ScanStatus> get serializer => _$scanStatusSerializer;

  const ScanStatus._(String name): super(name);

  static BuiltSet<ScanStatus> get values => _$values;
  static ScanStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ScanStatusMixin = Object with _$ScanStatusMixin;

