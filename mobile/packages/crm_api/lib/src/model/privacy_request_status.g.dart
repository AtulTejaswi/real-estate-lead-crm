// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_request_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PrivacyRequestStatus _$RECEIVED = const PrivacyRequestStatus._(
  'RECEIVED',
);
const PrivacyRequestStatus _$IN_PROGRESS = const PrivacyRequestStatus._(
  'IN_PROGRESS',
);
const PrivacyRequestStatus _$COMPLETED = const PrivacyRequestStatus._(
  'COMPLETED',
);
const PrivacyRequestStatus _$REJECTED = const PrivacyRequestStatus._(
  'REJECTED',
);

PrivacyRequestStatus _$valueOf(String name) {
  switch (name) {
    case 'RECEIVED':
      return _$RECEIVED;
    case 'IN_PROGRESS':
      return _$IN_PROGRESS;
    case 'COMPLETED':
      return _$COMPLETED;
    case 'REJECTED':
      return _$REJECTED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PrivacyRequestStatus> _$values = BuiltSet<PrivacyRequestStatus>(
  const <PrivacyRequestStatus>[
    _$RECEIVED,
    _$IN_PROGRESS,
    _$COMPLETED,
    _$REJECTED,
  ],
);

class _$PrivacyRequestStatusMeta {
  const _$PrivacyRequestStatusMeta();
  PrivacyRequestStatus get RECEIVED => _$RECEIVED;
  PrivacyRequestStatus get IN_PROGRESS => _$IN_PROGRESS;
  PrivacyRequestStatus get COMPLETED => _$COMPLETED;
  PrivacyRequestStatus get REJECTED => _$REJECTED;
  PrivacyRequestStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<PrivacyRequestStatus> get values => _$values;
}

mixin _$PrivacyRequestStatusMixin {
  // ignore: non_constant_identifier_names
  _$PrivacyRequestStatusMeta get PrivacyRequestStatus =>
      const _$PrivacyRequestStatusMeta();
}

Serializer<PrivacyRequestStatus> _$privacyRequestStatusSerializer =
    _$PrivacyRequestStatusSerializer();

class _$PrivacyRequestStatusSerializer
    implements PrimitiveSerializer<PrivacyRequestStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'RECEIVED': 'RECEIVED',
    'IN_PROGRESS': 'IN_PROGRESS',
    'COMPLETED': 'COMPLETED',
    'REJECTED': 'REJECTED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'RECEIVED': 'RECEIVED',
    'IN_PROGRESS': 'IN_PROGRESS',
    'COMPLETED': 'COMPLETED',
    'REJECTED': 'REJECTED',
  };

  @override
  final Iterable<Type> types = const <Type>[PrivacyRequestStatus];
  @override
  final String wireName = 'PrivacyRequestStatus';

  @override
  Object serialize(
    Serializers serializers,
    PrivacyRequestStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  PrivacyRequestStatus deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => PrivacyRequestStatus.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
