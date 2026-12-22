//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'app_config_response.g.dart';

/// AppConfigResponse
///
/// Properties:
/// * [platform] 
/// * [minimumSupportedVersion] 
/// * [latestVersion] 
/// * [updateRequired] 
/// * [updateMessage] 
/// * [supportContact] 
/// * [helpUrl] 
@BuiltValue()
abstract class AppConfigResponse implements Built<AppConfigResponse, AppConfigResponseBuilder> {
  @BuiltValueField(wireName: r'platform')
  AppConfigResponsePlatformEnum get platform;
  // enum platformEnum {  ANDROID,  IOS,  WEB,  };

  @BuiltValueField(wireName: r'minimumSupportedVersion')
  String get minimumSupportedVersion;

  @BuiltValueField(wireName: r'latestVersion')
  String get latestVersion;

  @BuiltValueField(wireName: r'updateRequired')
  bool get updateRequired;

  @BuiltValueField(wireName: r'updateMessage')
  String? get updateMessage;

  @BuiltValueField(wireName: r'supportContact')
  String? get supportContact;

  @BuiltValueField(wireName: r'helpUrl')
  String? get helpUrl;

  AppConfigResponse._();

  factory AppConfigResponse([void updates(AppConfigResponseBuilder b)]) = _$AppConfigResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AppConfigResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AppConfigResponse> get serializer => _$AppConfigResponseSerializer();
}

class _$AppConfigResponseSerializer implements PrimitiveSerializer<AppConfigResponse> {
  @override
  final Iterable<Type> types = const [AppConfigResponse, _$AppConfigResponse];

  @override
  final String wireName = r'AppConfigResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AppConfigResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'platform';
    yield serializers.serialize(
      object.platform,
      specifiedType: const FullType(AppConfigResponsePlatformEnum),
    );
    yield r'minimumSupportedVersion';
    yield serializers.serialize(
      object.minimumSupportedVersion,
      specifiedType: const FullType(String),
    );
    yield r'latestVersion';
    yield serializers.serialize(
      object.latestVersion,
      specifiedType: const FullType(String),
    );
    yield r'updateRequired';
    yield serializers.serialize(
      object.updateRequired,
      specifiedType: const FullType(bool),
    );
    if (object.updateMessage != null) {
      yield r'updateMessage';
      yield serializers.serialize(
        object.updateMessage,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.supportContact != null) {
      yield r'supportContact';
      yield serializers.serialize(
        object.supportContact,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.helpUrl != null) {
      yield r'helpUrl';
      yield serializers.serialize(
        object.helpUrl,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AppConfigResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AppConfigResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'platform':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AppConfigResponsePlatformEnum),
          ) as AppConfigResponsePlatformEnum;
          result.platform = valueDes;
          break;
        case r'minimumSupportedVersion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.minimumSupportedVersion = valueDes;
          break;
        case r'latestVersion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.latestVersion = valueDes;
          break;
        case r'updateRequired':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.updateRequired = valueDes;
          break;
        case r'updateMessage':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.updateMessage = valueDes;
          break;
        case r'supportContact':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.supportContact = valueDes;
          break;
        case r'helpUrl':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.helpUrl = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AppConfigResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AppConfigResponseBuilder();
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


class AppConfigResponsePlatformEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ANDROID')
  static const AppConfigResponsePlatformEnum ANDROID = _$appConfigResponsePlatformEnum_ANDROID;
  @BuiltValueEnumConst(wireName: r'IOS')
  static const AppConfigResponsePlatformEnum IOS = _$appConfigResponsePlatformEnum_IOS;
  @BuiltValueEnumConst(wireName: r'WEB')
  static const AppConfigResponsePlatformEnum WEB = _$appConfigResponsePlatformEnum_WEB;

  static Serializer<AppConfigResponsePlatformEnum> get serializer => _$appConfigResponsePlatformEnumSerializer;

  const AppConfigResponsePlatformEnum._(String name): super(name);

  static BuiltSet<AppConfigResponsePlatformEnum> get values => _$appConfigResponsePlatformEnumValues;
  static AppConfigResponsePlatformEnum valueOf(String name) => _$appConfigResponsePlatformEnumValueOf(name);
}

