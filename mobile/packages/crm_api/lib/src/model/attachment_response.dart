//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/attachment_parent_type.dart';
import 'package:crm_api/src/model/scan_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attachment_response.g.dart';

/// AttachmentResponse
///
/// Properties:
/// * [id] 
/// * [parentType] 
/// * [parentId] 
/// * [fileName] 
/// * [contentType] 
/// * [sizeBytes] 
/// * [scanStatus] 
/// * [createdAt] 
@BuiltValue()
abstract class AttachmentResponse implements Built<AttachmentResponse, AttachmentResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'parentType')
  AttachmentParentType get parentType;
  // enum parentTypeEnum {  LEAD,  PROPERTY,  ORGANIZATION_LOGO,  };

  @BuiltValueField(wireName: r'parentId')
  String get parentId;

  @BuiltValueField(wireName: r'fileName')
  String get fileName;

  @BuiltValueField(wireName: r'contentType')
  String get contentType;

  @BuiltValueField(wireName: r'sizeBytes')
  int get sizeBytes;

  @BuiltValueField(wireName: r'scanStatus')
  ScanStatus get scanStatus;
  // enum scanStatusEnum {  PENDING,  CLEAN,  INFECTED,  FAILED,  };

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  AttachmentResponse._();

  factory AttachmentResponse([void updates(AttachmentResponseBuilder b)]) = _$AttachmentResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttachmentResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttachmentResponse> get serializer => _$AttachmentResponseSerializer();
}

class _$AttachmentResponseSerializer implements PrimitiveSerializer<AttachmentResponse> {
  @override
  final Iterable<Type> types = const [AttachmentResponse, _$AttachmentResponse];

  @override
  final String wireName = r'AttachmentResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttachmentResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'parentType';
    yield serializers.serialize(
      object.parentType,
      specifiedType: const FullType(AttachmentParentType),
    );
    yield r'parentId';
    yield serializers.serialize(
      object.parentId,
      specifiedType: const FullType(String),
    );
    yield r'fileName';
    yield serializers.serialize(
      object.fileName,
      specifiedType: const FullType(String),
    );
    yield r'contentType';
    yield serializers.serialize(
      object.contentType,
      specifiedType: const FullType(String),
    );
    yield r'sizeBytes';
    yield serializers.serialize(
      object.sizeBytes,
      specifiedType: const FullType(int),
    );
    yield r'scanStatus';
    yield serializers.serialize(
      object.scanStatus,
      specifiedType: const FullType(ScanStatus),
    );
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttachmentResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttachmentResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'parentType':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttachmentParentType),
          ) as AttachmentParentType;
          result.parentType = valueDes;
          break;
        case r'parentId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.parentId = valueDes;
          break;
        case r'fileName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.fileName = valueDes;
          break;
        case r'contentType':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.contentType = valueDes;
          break;
        case r'sizeBytes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.sizeBytes = valueDes;
          break;
        case r'scanStatus':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ScanStatus),
          ) as ScanStatus;
          result.scanStatus = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttachmentResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttachmentResponseBuilder();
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


