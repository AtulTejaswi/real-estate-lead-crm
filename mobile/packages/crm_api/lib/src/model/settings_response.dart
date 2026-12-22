//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/round_robin_scope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settings_response.g.dart';

/// SettingsResponse
///
/// Properties:
/// * [businessName] 
/// * [logoAttachmentId] 
/// * [timezone] 
/// * [currency] 
/// * [retentionMonths] 
/// * [roundRobinScope] 
/// * [lostRequiresReason] 
/// * [supportContact] 
/// * [helpText] 
/// * [version] 
@BuiltValue()
abstract class SettingsResponse implements Built<SettingsResponse, SettingsResponseBuilder> {
  @BuiltValueField(wireName: r'businessName')
  String get businessName;

  @BuiltValueField(wireName: r'logoAttachmentId')
  String? get logoAttachmentId;

  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  @BuiltValueField(wireName: r'currency')
  String get currency;

  @BuiltValueField(wireName: r'retentionMonths')
  int get retentionMonths;

  @BuiltValueField(wireName: r'roundRobinScope')
  RoundRobinScope get roundRobinScope;
  // enum roundRobinScopeEnum {  false,  ORGANIZATION,  BY_SOURCE,  };

  @BuiltValueField(wireName: r'lostRequiresReason')
  bool get lostRequiresReason;

  @BuiltValueField(wireName: r'supportContact')
  String? get supportContact;

  @BuiltValueField(wireName: r'helpText')
  String? get helpText;

  @BuiltValueField(wireName: r'version')
  int? get version;

  SettingsResponse._();

  factory SettingsResponse([void updates(SettingsResponseBuilder b)]) = _$SettingsResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettingsResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SettingsResponse> get serializer => _$SettingsResponseSerializer();
}

class _$SettingsResponseSerializer implements PrimitiveSerializer<SettingsResponse> {
  @override
  final Iterable<Type> types = const [SettingsResponse, _$SettingsResponse];

  @override
  final String wireName = r'SettingsResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SettingsResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'businessName';
    yield serializers.serialize(
      object.businessName,
      specifiedType: const FullType(String),
    );
    if (object.logoAttachmentId != null) {
      yield r'logoAttachmentId';
      yield serializers.serialize(
        object.logoAttachmentId,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'timezone';
    yield serializers.serialize(
      object.timezone,
      specifiedType: const FullType(String),
    );
    yield r'currency';
    yield serializers.serialize(
      object.currency,
      specifiedType: const FullType(String),
    );
    yield r'retentionMonths';
    yield serializers.serialize(
      object.retentionMonths,
      specifiedType: const FullType(int),
    );
    yield r'roundRobinScope';
    yield serializers.serialize(
      object.roundRobinScope,
      specifiedType: const FullType(RoundRobinScope),
    );
    yield r'lostRequiresReason';
    yield serializers.serialize(
      object.lostRequiresReason,
      specifiedType: const FullType(bool),
    );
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
    if (object.version != null) {
      yield r'version';
      yield serializers.serialize(
        object.version,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SettingsResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettingsResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'businessName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessName = valueDes;
          break;
        case r'logoAttachmentId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.logoAttachmentId = valueDes;
          break;
        case r'timezone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.timezone = valueDes;
          break;
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.currency = valueDes;
          break;
        case r'retentionMonths':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.retentionMonths = valueDes;
          break;
        case r'roundRobinScope':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RoundRobinScope),
          ) as RoundRobinScope;
          result.roundRobinScope = valueDes;
          break;
        case r'lostRequiresReason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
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
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.version = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SettingsResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettingsResponseBuilder();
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


