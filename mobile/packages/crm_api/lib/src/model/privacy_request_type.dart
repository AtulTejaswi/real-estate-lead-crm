//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'privacy_request_type.g.dart';

class PrivacyRequestType extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ACCESS')
  static const PrivacyRequestType ACCESS = _$ACCESS;
  @BuiltValueEnumConst(wireName: r'EXPORT')
  static const PrivacyRequestType EXPORT = _$EXPORT;
  @BuiltValueEnumConst(wireName: r'CORRECTION')
  static const PrivacyRequestType CORRECTION = _$CORRECTION;
  @BuiltValueEnumConst(wireName: r'ERASURE')
  static const PrivacyRequestType ERASURE = _$ERASURE;
  @BuiltValueEnumConst(wireName: r'DO_NOT_CONTACT')
  static const PrivacyRequestType DO_NOT_CONTACT = _$DO_NOT_CONTACT;
  @BuiltValueEnumConst(wireName: r'GRIEVANCE')
  static const PrivacyRequestType GRIEVANCE = _$GRIEVANCE;
  @BuiltValueEnumConst(wireName: r'NOMINATION')
  static const PrivacyRequestType NOMINATION = _$NOMINATION;

  static Serializer<PrivacyRequestType> get serializer => _$privacyRequestTypeSerializer;

  const PrivacyRequestType._(String name): super(name);

  static BuiltSet<PrivacyRequestType> get values => _$values;
  static PrivacyRequestType valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class PrivacyRequestTypeMixin = Object with _$PrivacyRequestTypeMixin;

