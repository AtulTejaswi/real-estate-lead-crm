//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'duplicate_check_response_matches_inner.g.dart';

/// DuplicateCheckResponseMatchesInner
///
/// Properties:
/// * [leadId] 
/// * [leadNumber] 
/// * [name] 
/// * [matchedOn] 
/// * [assignedUserName] 
@BuiltValue()
abstract class DuplicateCheckResponseMatchesInner implements Built<DuplicateCheckResponseMatchesInner, DuplicateCheckResponseMatchesInnerBuilder> {
  @BuiltValueField(wireName: r'leadId')
  String? get leadId;

  @BuiltValueField(wireName: r'leadNumber')
  String? get leadNumber;

  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'matchedOn')
  DuplicateCheckResponseMatchesInnerMatchedOnEnum? get matchedOn;
  // enum matchedOnEnum {  PHONE,  EMAIL,  };

  @BuiltValueField(wireName: r'assignedUserName')
  String? get assignedUserName;

  DuplicateCheckResponseMatchesInner._();

  factory DuplicateCheckResponseMatchesInner([void updates(DuplicateCheckResponseMatchesInnerBuilder b)]) = _$DuplicateCheckResponseMatchesInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DuplicateCheckResponseMatchesInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DuplicateCheckResponseMatchesInner> get serializer => _$DuplicateCheckResponseMatchesInnerSerializer();
}

class _$DuplicateCheckResponseMatchesInnerSerializer implements PrimitiveSerializer<DuplicateCheckResponseMatchesInner> {
  @override
  final Iterable<Type> types = const [DuplicateCheckResponseMatchesInner, _$DuplicateCheckResponseMatchesInner];

  @override
  final String wireName = r'DuplicateCheckResponseMatchesInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DuplicateCheckResponseMatchesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.leadId != null) {
      yield r'leadId';
      yield serializers.serialize(
        object.leadId,
        specifiedType: const FullType(String),
      );
    }
    if (object.leadNumber != null) {
      yield r'leadNumber';
      yield serializers.serialize(
        object.leadNumber,
        specifiedType: const FullType(String),
      );
    }
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    if (object.matchedOn != null) {
      yield r'matchedOn';
      yield serializers.serialize(
        object.matchedOn,
        specifiedType: const FullType(DuplicateCheckResponseMatchesInnerMatchedOnEnum),
      );
    }
    if (object.assignedUserName != null) {
      yield r'assignedUserName';
      yield serializers.serialize(
        object.assignedUserName,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    DuplicateCheckResponseMatchesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DuplicateCheckResponseMatchesInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'leadId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.leadId = valueDes;
          break;
        case r'leadNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.leadNumber = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'matchedOn':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DuplicateCheckResponseMatchesInnerMatchedOnEnum),
          ) as DuplicateCheckResponseMatchesInnerMatchedOnEnum?;
          if (valueDes == null) continue;
          result.matchedOn = valueDes;
          break;
        case r'assignedUserName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.assignedUserName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DuplicateCheckResponseMatchesInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DuplicateCheckResponseMatchesInnerBuilder();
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


class DuplicateCheckResponseMatchesInnerMatchedOnEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PHONE')
  static const DuplicateCheckResponseMatchesInnerMatchedOnEnum PHONE = _$duplicateCheckResponseMatchesInnerMatchedOnEnum_PHONE;
  @BuiltValueEnumConst(wireName: r'EMAIL')
  static const DuplicateCheckResponseMatchesInnerMatchedOnEnum EMAIL = _$duplicateCheckResponseMatchesInnerMatchedOnEnum_EMAIL;

  static Serializer<DuplicateCheckResponseMatchesInnerMatchedOnEnum> get serializer => _$duplicateCheckResponseMatchesInnerMatchedOnEnumSerializer;

  const DuplicateCheckResponseMatchesInnerMatchedOnEnum._(String name): super(name);

  static BuiltSet<DuplicateCheckResponseMatchesInnerMatchedOnEnum> get values => _$duplicateCheckResponseMatchesInnerMatchedOnEnumValues;
  static DuplicateCheckResponseMatchesInnerMatchedOnEnum valueOf(String name) => _$duplicateCheckResponseMatchesInnerMatchedOnEnumValueOf(name);
}

