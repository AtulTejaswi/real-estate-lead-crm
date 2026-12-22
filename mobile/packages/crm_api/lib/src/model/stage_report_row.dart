//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/stage_category.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'stage_report_row.g.dart';

/// StageReportRow
///
/// Properties:
/// * [stageId] 
/// * [stageName] 
/// * [category] 
/// * [leadCount] 
@BuiltValue()
abstract class StageReportRow implements Built<StageReportRow, StageReportRowBuilder> {
  @BuiltValueField(wireName: r'stageId')
  String get stageId;

  @BuiltValueField(wireName: r'stageName')
  String get stageName;

  @BuiltValueField(wireName: r'category')
  StageCategory get category;
  // enum categoryEnum {  OPEN,  WON,  LOST,  };

  @BuiltValueField(wireName: r'leadCount')
  int get leadCount;

  StageReportRow._();

  factory StageReportRow([void updates(StageReportRowBuilder b)]) = _$StageReportRow;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StageReportRowBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StageReportRow> get serializer => _$StageReportRowSerializer();
}

class _$StageReportRowSerializer implements PrimitiveSerializer<StageReportRow> {
  @override
  final Iterable<Type> types = const [StageReportRow, _$StageReportRow];

  @override
  final String wireName = r'StageReportRow';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StageReportRow object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'stageId';
    yield serializers.serialize(
      object.stageId,
      specifiedType: const FullType(String),
    );
    yield r'stageName';
    yield serializers.serialize(
      object.stageName,
      specifiedType: const FullType(String),
    );
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(StageCategory),
    );
    yield r'leadCount';
    yield serializers.serialize(
      object.leadCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StageReportRow object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StageReportRowBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'stageId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.stageId = valueDes;
          break;
        case r'stageName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.stageName = valueDes;
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(StageCategory),
          ) as StageCategory;
          result.category = valueDes;
          break;
        case r'leadCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.leadCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StageReportRow deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StageReportRowBuilder();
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


