//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crm_api/src/model/visit_outcome.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'site_visit_outcome_request.g.dart';

/// SiteVisitOutcomeRequest
///
/// Properties:
/// * [outcome] 
/// * [feedback] 
/// * [rescheduledAt] - Required when outcome=RESCHEDULED
@BuiltValue()
abstract class SiteVisitOutcomeRequest implements Built<SiteVisitOutcomeRequest, SiteVisitOutcomeRequestBuilder> {
  @BuiltValueField(wireName: r'outcome')
  VisitOutcome get outcome;
  // enum outcomeEnum {  COMPLETED,  NO_SHOW,  CANCELLED,  RESCHEDULED,  };

  @BuiltValueField(wireName: r'feedback')
  String? get feedback;

  /// Required when outcome=RESCHEDULED
  @BuiltValueField(wireName: r'rescheduledAt')
  DateTime? get rescheduledAt;

  SiteVisitOutcomeRequest._();

  factory SiteVisitOutcomeRequest([void updates(SiteVisitOutcomeRequestBuilder b)]) = _$SiteVisitOutcomeRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SiteVisitOutcomeRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SiteVisitOutcomeRequest> get serializer => _$SiteVisitOutcomeRequestSerializer();
}

class _$SiteVisitOutcomeRequestSerializer implements PrimitiveSerializer<SiteVisitOutcomeRequest> {
  @override
  final Iterable<Type> types = const [SiteVisitOutcomeRequest, _$SiteVisitOutcomeRequest];

  @override
  final String wireName = r'SiteVisitOutcomeRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SiteVisitOutcomeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'outcome';
    yield serializers.serialize(
      object.outcome,
      specifiedType: const FullType(VisitOutcome),
    );
    if (object.feedback != null) {
      yield r'feedback';
      yield serializers.serialize(
        object.feedback,
        specifiedType: const FullType(String),
      );
    }
    if (object.rescheduledAt != null) {
      yield r'rescheduledAt';
      yield serializers.serialize(
        object.rescheduledAt,
        specifiedType: const FullType(DateTime),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SiteVisitOutcomeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SiteVisitOutcomeRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'outcome':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(VisitOutcome),
          ) as VisitOutcome;
          result.outcome = valueDes;
          break;
        case r'feedback':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.feedback = valueDes;
          break;
        case r'rescheduledAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.rescheduledAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SiteVisitOutcomeRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SiteVisitOutcomeRequestBuilder();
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


