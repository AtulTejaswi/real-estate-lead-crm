//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/stage_report_row.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'stage_report_response.g.dart';

/// StageReportResponse
///
/// Properties:
/// * [timezone] 
/// * [items] 
@BuiltValue()
abstract class StageReportResponse implements Built<StageReportResponse, StageReportResponseBuilder> {
  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  @BuiltValueField(wireName: r'items')
  BuiltList<StageReportRow> get items;

  StageReportResponse._();

  factory StageReportResponse([void updates(StageReportResponseBuilder b)]) = _$StageReportResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StageReportResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StageReportResponse> get serializer => _$StageReportResponseSerializer();
}

class _$StageReportResponseSerializer implements PrimitiveSerializer<StageReportResponse> {
  @override
  final Iterable<Type> types = const [StageReportResponse, _$StageReportResponse];

  @override
  final String wireName = r'StageReportResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StageReportResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'timezone';
    yield serializers.serialize(
      object.timezone,
      specifiedType: const FullType(String),
    );
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(StageReportRow)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StageReportResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StageReportResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'timezone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.timezone = valueDes;
          break;
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(StageReportRow)]),
          ) as BuiltList<StageReportRow>;
          result.items.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StageReportResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StageReportResponseBuilder();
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


