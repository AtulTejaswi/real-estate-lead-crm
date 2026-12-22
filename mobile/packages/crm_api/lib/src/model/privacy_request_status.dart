//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'privacy_request_status.g.dart';

class PrivacyRequestStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'RECEIVED')
  static const PrivacyRequestStatus RECEIVED = _$RECEIVED;
  @BuiltValueEnumConst(wireName: r'IN_PROGRESS')
  static const PrivacyRequestStatus IN_PROGRESS = _$IN_PROGRESS;
  @BuiltValueEnumConst(wireName: r'COMPLETED')
  static const PrivacyRequestStatus COMPLETED = _$COMPLETED;
  @BuiltValueEnumConst(wireName: r'REJECTED')
  static const PrivacyRequestStatus REJECTED = _$REJECTED;

  static Serializer<PrivacyRequestStatus> get serializer => _$privacyRequestStatusSerializer;

  const PrivacyRequestStatus._(String name): super(name);

  static BuiltSet<PrivacyRequestStatus> get values => _$values;
  static PrivacyRequestStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class PrivacyRequestStatusMixin = Object with _$PrivacyRequestStatusMixin;

