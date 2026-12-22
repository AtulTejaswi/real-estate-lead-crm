// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_actor.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AuditActorTypeEnum _$auditActorTypeEnum_USER = const AuditActorTypeEnum._(
  'USER',
);
const AuditActorTypeEnum _$auditActorTypeEnum_PLATFORM =
    const AuditActorTypeEnum._('PLATFORM');
const AuditActorTypeEnum _$auditActorTypeEnum_SYSTEM =
    const AuditActorTypeEnum._('SYSTEM');

AuditActorTypeEnum _$auditActorTypeEnumValueOf(String name) {
  switch (name) {
    case 'USER':
      return _$auditActorTypeEnum_USER;
    case 'PLATFORM':
      return _$auditActorTypeEnum_PLATFORM;
    case 'SYSTEM':
      return _$auditActorTypeEnum_SYSTEM;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AuditActorTypeEnum> _$auditActorTypeEnumValues =
    BuiltSet<AuditActorTypeEnum>(const <AuditActorTypeEnum>[
      _$auditActorTypeEnum_USER,
      _$auditActorTypeEnum_PLATFORM,
      _$auditActorTypeEnum_SYSTEM,
    ]);

Serializer<AuditActorTypeEnum> _$auditActorTypeEnumSerializer =
    _$AuditActorTypeEnumSerializer();

class _$AuditActorTypeEnumSerializer
    implements PrimitiveSerializer<AuditActorTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'USER': 'USER',
    'PLATFORM': 'PLATFORM',
    'SYSTEM': 'SYSTEM',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'USER': 'USER',
    'PLATFORM': 'PLATFORM',
    'SYSTEM': 'SYSTEM',
  };

  @override
  final Iterable<Type> types = const <Type>[AuditActorTypeEnum];
  @override
  final String wireName = 'AuditActorTypeEnum';

  @override
  Object serialize(
    Serializers serializers,
    AuditActorTypeEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  AuditActorTypeEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => AuditActorTypeEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$AuditActor extends AuditActor {
  @override
  final String? id;
  @override
  final String? name;
  @override
  final AuditActorTypeEnum? type;

  factory _$AuditActor([void Function(AuditActorBuilder)? updates]) =>
      (AuditActorBuilder()..update(updates))._build();

  _$AuditActor._({this.id, this.name, this.type}) : super._();
  @override
  AuditActor rebuild(void Function(AuditActorBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AuditActorBuilder toBuilder() => AuditActorBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AuditActor &&
        id == other.id &&
        name == other.name &&
        type == other.type;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AuditActor')
          ..add('id', id)
          ..add('name', name)
          ..add('type', type))
        .toString();
  }
}

class AuditActorBuilder implements Builder<AuditActor, AuditActorBuilder> {
  _$AuditActor? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AuditActorTypeEnum? _type;
  AuditActorTypeEnum? get type => _$this._type;
  set type(AuditActorTypeEnum? type) => _$this._type = type;

  AuditActorBuilder() {
    AuditActor._defaults(this);
  }

  AuditActorBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _type = $v.type;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AuditActor other) {
    _$v = other as _$AuditActor;
  }

  @override
  void update(void Function(AuditActorBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AuditActor build() => _build();

  _$AuditActor _build() {
    final _$result = _$v ?? _$AuditActor._(id: id, name: name, type: type);
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
