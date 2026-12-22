//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/round_robin_scope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settings_patch_request.g.dart';

/// SettingsPatchRequest
///
/// Properties:
/// * [businessName] 
/// * [timezone] 
/// * [currency] 
/// * [retentionMonths] 
/// * [roundRobinScope] 
/// * [lostRequiresReason] 
/// * [supportContact] 
/// * [helpText] 
@BuiltValue()
abstract class SettingsPatchRequest implements Built<SettingsPatchRequest, SettingsPatchRequestBuilder> {
  @BuiltValueField(wireName: r'businessName')
  String? get businessName;

  @BuiltValueField(wireName: r'timezone')
  String? get timezone;

  @BuiltValueField(wireName: r'currency')
  String? get currency;

  @BuiltValueField(wireName: r'retentionMonths')
  int? get retentionMonths;

  @BuiltValueField(wireName: r'roundRobinScope')
  RoundRobinScope? get roundRobinScope;
  // enum roundRobinScopeEnum {  false,  ORGANIZATION,  BY_SOURCE,  };

  @BuiltValueField(wireName: r'lostRequiresReason')
  bool? get lostRequiresReason;

  @BuiltValueField(wireName: r'supportContact')
  String? get supportContact;

  @BuiltValueField(wireName: r'helpText')
  String? get helpText;

  SettingsPatchRequest._();

  factory SettingsPatchRequest([void updates(SettingsPatchRequestBuilder b)]) = _$SettingsPatchRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettingsPatchRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SettingsPatchRequest> get serializer => _$SettingsPatchRequestSerializer();
}

class _$SettingsPatchRequestSerializer implements PrimitiveSerializer<SettingsPatchRequest> {
  @override
  final Iterable<Type> types = const [SettingsPatchRequest, _$SettingsPatchRequest];

  @override
  final String wireName = r'SettingsPatchRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SettingsPatchRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.businessName != null) {
      yield r'businessName';
      yield serializers.serialize(
        object.businessName,
        specifiedType: const FullType(String),
      );
    }
    if (object.timezone != null) {
      yield r'timezone';
      yield serializers.serialize(
        object.timezone,
        specifiedType: const FullType(String),
      );
    }
    if (object.currency != null) {
      yield r'currency';
      yield serializers.serialize(
        object.currency,
        specifiedType: const FullType(String),
      );
    }
    if (object.retentionMonths != null) {
      yield r'retentionMonths';
      yield serializers.serialize(
        object.retentionMonths,
        specifiedType: const FullType(int),
      );
    }
    if (object.roundRobinScope != null) {
      yield r'roundRobinScope';
      yield serializers.serialize(
        object.roundRobinScope,
        specifiedType: const FullType(RoundRobinScope),
      );
    }
    if (object.lostRequiresReason != null) {
      yield r'lostRequiresReason';
      yield serializers.serialize(
        object.lostRequiresReason,
        specifiedType: const FullType(bool),
      );
    }
    if (object.supportContact != null) {
      yield r'supportContact';
      yield serializers.serialize(
        object.supportContact,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.helpText != null) {
      yield r'helpText';
      yield serializers.serialize(
        object.helpText,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SettingsPatchRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettingsPatchRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'businessName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.businessName = valueDes;
          break;
        case r'timezone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.timezone = valueDes;
          break;
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.currency = valueDes;
          break;
        case r'retentionMonths':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.retentionMonths = valueDes;
          break;
        case r'roundRobinScope':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(RoundRobinScope),
          ) as RoundRobinScope?;
          if (valueDes == null) continue;
          result.roundRobinScope = valueDes;
          break;
        case r'lostRequiresReason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.lostRequiresReason = valueDes;
          break;
        case r'supportContact':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.supportContact = valueDes;
          break;
        case r'helpText':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.helpText = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SettingsPatchRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettingsPatchRequestBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


