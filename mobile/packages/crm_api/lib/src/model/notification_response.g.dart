// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const NotificationResponseTypeEnum
_$notificationResponseTypeEnum_FOLLOW_UP_DUE =
    const NotificationResponseTypeEnum._('FOLLOW_UP_DUE');
const NotificationResponseTypeEnum
_$notificationResponseTypeEnum_FOLLOW_UP_OVERDUE =
    const NotificationResponseTypeEnum._('FOLLOW_UP_OVERDUE');
const NotificationResponseTypeEnum
_$notificationResponseTypeEnum_VISIT_REMINDER =
    const NotificationResponseTypeEnum._('VISIT_REMINDER');
const NotificationResponseTypeEnum _$notificationResponseTypeEnum_ASSIGNMENT =
    const NotificationResponseTypeEnum._('ASSIGNMENT');
const NotificationResponseTypeEnum
_$notificationResponseTypeEnum_IMPORT_COMPLETED =
    const NotificationResponseTypeEnum._('IMPORT_COMPLETED');
const NotificationResponseTypeEnum _$notificationResponseTypeEnum_EXPORT_READY =
    const NotificationResponseTypeEnum._('EXPORT_READY');

NotificationResponseTypeEnum _$notificationResponseTypeEnumValueOf(
  String name,
) {
  switch (name) {
    case 'FOLLOW_UP_DUE':
      return _$notificationResponseTypeEnum_FOLLOW_UP_DUE;
    case 'FOLLOW_UP_OVERDUE':
      return _$notificationResponseTypeEnum_FOLLOW_UP_OVERDUE;
    case 'VISIT_REMINDER':
      return _$notificationResponseTypeEnum_VISIT_REMINDER;
    case 'ASSIGNMENT':
      return _$notificationResponseTypeEnum_ASSIGNMENT;
    case 'IMPORT_COMPLETED':
      return _$notificationResponseTypeEnum_IMPORT_COMPLETED;
    case 'EXPORT_READY':
      return _$notificationResponseTypeEnum_EXPORT_READY;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<NotificationResponseTypeEnum>
_$notificationResponseTypeEnumValues = BuiltSet<NotificationResponseTypeEnum>(
  const <NotificationResponseTypeEnum>[
    _$notificationResponseTypeEnum_FOLLOW_UP_DUE,
    _$notificationResponseTypeEnum_FOLLOW_UP_OVERDUE,
    _$notificationResponseTypeEnum_VISIT_REMINDER,
    _$notificationResponseTypeEnum_ASSIGNMENT,
    _$notificationResponseTypeEnum_IMPORT_COMPLETED,
    _$notificationResponseTypeEnum_EXPORT_READY,
  ],
);

Serializer<NotificationResponseTypeEnum>
_$notificationResponseTypeEnumSerializer =
    _$NotificationResponseTypeEnumSerializer();

class _$NotificationResponseTypeEnumSerializer
    implements PrimitiveSerializer<NotificationResponseTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'FOLLOW_UP_DUE': 'FOLLOW_UP_DUE',
    'FOLLOW_UP_OVERDUE': 'FOLLOW_UP_OVERDUE',
    'VISIT_REMINDER': 'VISIT_REMINDER',
    'ASSIGNMENT': 'ASSIGNMENT',
    'IMPORT_COMPLETED': 'IMPORT_COMPLETED',
    'EXPORT_READY': 'EXPORT_READY',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'FOLLOW_UP_DUE': 'FOLLOW_UP_DUE',
    'FOLLOW_UP_OVERDUE': 'FOLLOW_UP_OVERDUE',
    'VISIT_REMINDER': 'VISIT_REMINDER',
    'ASSIGNMENT': 'ASSIGNMENT',
    'IMPORT_COMPLETED': 'IMPORT_COMPLETED',
    'EXPORT_READY': 'EXPORT_READY',
  };

  @override
  final Iterable<Type> types = const <Type>[NotificationResponseTypeEnum];
  @override
  final String wireName = 'NotificationResponseTypeEnum';

  @override
  Object serialize(
    Serializers serializers,
    NotificationResponseTypeEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  NotificationResponseTypeEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => NotificationResponseTypeEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$NotificationResponse extends NotificationResponse {
  @override
  final String id;
  @override
  final NotificationResponseTypeEnum type;
  @override
  final String title;
  @override
  final String body;
  @override
  final String? entityType;
  @override
  final String? entityId;
  @override
  final DateTime? readAt;
  @override
  final DateTime createdAt;

  factory _$NotificationResponse([
    void Function(NotificationResponseBuilder)? updates,
  ]) => (NotificationResponseBuilder()..update(updates))._build();

  _$NotificationResponse._({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.entityType,
    this.entityId,
    this.readAt,
    required this.createdAt,
  }) : super._();
  @override
  NotificationResponse rebuild(
    void Function(NotificationResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  NotificationResponseBuilder toBuilder() =>
      NotificationResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NotificationResponse &&
        id == other.id &&
        type == other.type &&
        title == other.title &&
        body == other.body &&
        entityType == other.entityType &&
        entityId == other.entityId &&
        readAt == other.readAt &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, body.hashCode);
    _$hash = $jc(_$hash, entityType.hashCode);
    _$hash = $jc(_$hash, entityId.hashCode);
    _$hash = $jc(_$hash, readAt.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NotificationResponse')
          ..add('id', id)
          ..add('type', type)
          ..add('title', title)
          ..add('body', body)
          ..add('entityType', entityType)
          ..add('entityId', entityId)
          ..add('readAt', readAt)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class NotificationResponseBuilder
    implements Builder<NotificationResponse, NotificationResponseBuilder> {
  _$NotificationResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  NotificationResponseTypeEnum? _type;
  NotificationResponseTypeEnum? get type => _$this._type;
  set type(NotificationResponseTypeEnum? type) => _$this._type = type;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _body;
  String? get body => _$this._body;
  set body(String? body) => _$this._body = body;

  String? _entityType;
  String? get entityType => _$this._entityType;
  set entityType(String? entityType) => _$this._entityType = entityType;

  String? _entityId;
  String? get entityId => _$this._entityId;
  set entityId(String? entityId) => _$this._entityId = entityId;

  DateTime? _readAt;
  DateTime? get readAt => _$this._readAt;
  set readAt(DateTime? readAt) => _$this._readAt = readAt;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  NotificationResponseBuilder() {
    NotificationResponse._defaults(this);
  }

  NotificationResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _type = $v.type;
      _title = $v.title;
      _body = $v.body;
      _entityType = $v.entityType;
      _entityId = $v.entityId;
      _readAt = $v.readAt;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NotificationResponse other) {
    _$v = other as _$NotificationResponse;
  }

  @override
  void update(void Function(NotificationResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NotificationResponse build() => _build();

  _$NotificationResponse _build() {
    final _$result =
        _$v ??
        _$NotificationResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'NotificationResponse',
            'id',
          ),
          type: BuiltValueNullFieldError.checkNotNull(
            type,
            r'NotificationResponse',
            'type',
          ),
          title: BuiltValueNullFieldError.checkNotNull(
            title,
            r'NotificationResponse',
            'title',
          ),
          body: BuiltValueNullFieldError.checkNotNull(
            body,
            r'NotificationResponse',
            'body',
          ),
          entityType: entityType,
          entityId: entityId,
          readAt: readAt,
          createdAt: BuiltValueNullFieldError.checkNotNull(
            createdAt,
            r'NotificationResponse',
            'createdAt',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
