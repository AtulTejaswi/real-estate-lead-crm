//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'consent_status.g.dart';

class ConsentStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'UNKNOWN')
  static const ConsentStatus UNKNOWN = _$UNKNOWN;
  @BuiltValueEnumConst(wireName: r'CONSENTED')
  static const ConsentStatus CONSENTED = _$CONSENTED;
  @BuiltValueEnumConst(wireName: r'REFUSED')
  static const ConsentStatus REFUSED = _$REFUSED;
  @BuiltValueEnumConst(wireName: r'WITHDRAWN')
  static const ConsentStatus WITHDRAWN = _$WITHDRAWN;

  static Serializer<ConsentStatus> get serializer => _$consentStatusSerializer;

  const ConsentStatus._(String name): super(name);

  static BuiltSet<ConsentStatus> get values => _$values;
  static ConsentStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ConsentStatusMixin = Object with _$ConsentStatusMixin;

