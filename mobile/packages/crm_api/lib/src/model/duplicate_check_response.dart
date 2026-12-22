//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crm_api/src/model/duplicate_check_response_matches_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'duplicate_check_response.g.dart';

/// DuplicateCheckResponse
///
/// Properties:
/// * [duplicateExists] 
/// * [matches] - In-scope matches only. Out-of-scope duplicates only set duplicateExists and outOfScopeCount.
/// * [outOfScopeCount] 
@BuiltValue()
abstract class DuplicateCheckResponse implements Built<DuplicateCheckResponse, DuplicateCheckResponseBuilder> {
  @BuiltValueField(wireName: r'duplicateExists')
  bool get duplicateExists;

  /// In-scope matches only. Out-of-scope duplicates only set duplicateExists and outOfScopeCount.
  @BuiltValueField(wireName: r'matches')
  BuiltList<DuplicateCheckResponseMatchesInner>? get matches;

  @BuiltValueField(wireName: r'outOfScopeCount')
  int? get outOfScopeCount;

  DuplicateCheckResponse._();

  factory DuplicateCheckResponse([void updates(DuplicateCheckResponseBuilder b)]) = _$DuplicateCheckResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DuplicateCheckResponseBuilder b) => b
      ..outOfScopeCount = 0;

  @BuiltValueSerializer(custom: true)
  static Serializer<DuplicateCheckResponse> get serializer => _$DuplicateCheckResponseSerializer();
}

class _$DuplicateCheckResponseSerializer implements PrimitiveSerializer<DuplicateCheckResponse> {
  @override
  final Iterable<Type> types = const [DuplicateCheckResponse, _$DuplicateCheckResponse];

  @override
  final String wireName = r'DuplicateCheckResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DuplicateCheckResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'duplicateExists';
    yield serializers.serialize(
      object.duplicateExists,
      specifiedType: const FullType(bool),
    );
    if (object.matches != null) {
      yield r'matches';
      yield serializers.serialize(
        object.matches,
        specifiedType: const FullType(BuiltList, [FullType(DuplicateCheckResponseMatchesInner)]),
      );
    }
    if (object.outOfScopeCount != null) {
      yield r'outOfScopeCount';
      yield serializers.serialize(
        object.outOfScopeCount,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    DuplicateCheckResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DuplicateCheckResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'duplicateExists':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.duplicateExists = valueDes;
          break;
        case r'matches':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(DuplicateCheckResponseMatchesInner)]),
          ) as BuiltList<DuplicateCheckResponseMatchesInner>?;
          if (valueDes == null) continue;
          result.matches.replace(valueDes);
          break;
        case r'outOfScopeCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.outOfScopeCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DuplicateCheckResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DuplicateCheckResponseBuilder();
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


