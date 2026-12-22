// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UserResponseStatusEnum _$userResponseStatusEnum_INVITED =
    const UserResponseStatusEnum._('INVITED');
const UserResponseStatusEnum _$userResponseStatusEnum_ACTIVE =
    const UserResponseStatusEnum._('ACTIVE');
const UserResponseStatusEnum _$userResponseStatusEnum_DEACTIVATED =
    const UserResponseStatusEnum._('DEACTIVATED');

UserResponseStatusEnum _$userResponseStatusEnumValueOf(String name) {
  switch (name) {
    case 'INVITED':
      return _$userResponseStatusEnum_INVITED;
    case 'ACTIVE':
      return _$userResponseStatusEnum_ACTIVE;
    case 'DEACTIVATED':
      return _$userResponseStatusEnum_DEACTIVATED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UserResponseStatusEnum> _$userResponseStatusEnumValues =
    BuiltSet<UserResponseStatusEnum>(const <UserResponseStatusEnum>[
      _$userResponseStatusEnum_INVITED,
      _$userResponseStatusEnum_ACTIVE,
      _$userResponseStatusEnum_DEACTIVATED,
    ]);

Serializer<UserResponseStatusEnum> _$userResponseStatusEnumSerializer =
    _$UserResponseStatusEnumSerializer();

class _$UserResponseStatusEnumSerializer
    implements PrimitiveSerializer<UserResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'INVITED': 'INVITED',
    'ACTIVE': 'ACTIVE',
    'DEACTIVATED': 'DEACTIVATED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'INVITED': 'INVITED',
    'ACTIVE': 'ACTIVE',
    'DEACTIVATED': 'DEACTIVATED',
  };

  @override
  final Iterable<Type> types = const <Type>[UserResponseStatusEnum];
  @override
  final String wireName = 'UserResponseStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    UserResponseStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  UserResponseStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => UserResponseStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$UserResponse extends UserResponse {
  @override
  final String id;
  @override
  final String email;
  @override
  final String name;
  @override
  final String? phone;
  @override
  final RoleCode role;
  @override
  final String? teamId;
  @override
  final String? teamName;
  @override
  final UserResponseStatusEnum status;
  @override
  final bool mfaEnabled;
  @override
  final DateTime? lastLoginAt;
  @override
  final String? activationLink;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final int version;

  factory _$UserResponse([void Function(UserResponseBuilder)? updates]) =>
      (UserResponseBuilder()..update(updates))._build();

  _$UserResponse._({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    required this.role,
    this.teamId,
    this.teamName,
    required this.status,
    required this.mfaEnabled,
    this.lastLoginAt,
    this.activationLink,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  }) : super._();
  @override
  UserResponse rebuild(void Function(UserResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UserResponseBuilder toBuilder() => UserResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UserResponse &&
        id == other.id &&
        email == other.email &&
        name == other.name &&
        phone == other.phone &&
        role == other.role &&
        teamId == other.teamId &&
        teamName == other.teamName &&
        status == other.status &&
        mfaEnabled == other.mfaEnabled &&
        lastLoginAt == other.lastLoginAt &&
        activationLink == other.activationLink &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, teamId.hashCode);
    _$hash = $jc(_$hash, teamName.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, mfaEnabled.hashCode);
    _$hash = $jc(_$hash, lastLoginAt.hashCode);
    _$hash = $jc(_$hash, activationLink.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UserResponse')
          ..add('id', id)
          ..add('email', email)
          ..add('name', name)
          ..add('phone', phone)
          ..add('role', role)
          ..add('teamId', teamId)
          ..add('teamName', teamName)
          ..add('status', status)
          ..add('mfaEnabled', mfaEnabled)
          ..add('lastLoginAt', lastLoginAt)
          ..add('activationLink', activationLink)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('version', version))
        .toString();
  }
}

class UserResponseBuilder
    implements Builder<UserResponse, UserResponseBuilder> {
  _$UserResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  RoleCode? _role;
  RoleCode? get role => _$this._role;
  set role(RoleCode? role) => _$this._role = role;

  String? _teamId;
  String? get teamId => _$this._teamId;
  set teamId(String? teamId) => _$this._teamId = teamId;

  String? _teamName;
  String? get teamName => _$this._teamName;
  set teamName(String? teamName) => _$this._teamName = teamName;

  UserResponseStatusEnum? _status;
  UserResponseStatusEnum? get status => _$this._status;
  set status(UserResponseStatusEnum? status) => _$this._status = status;

  bool? _mfaEnabled;
  bool? get mfaEnabled => _$this._mfaEnabled;
  set mfaEnabled(bool? mfaEnabled) => _$this._mfaEnabled = mfaEnabled;

  DateTime? _lastLoginAt;
  DateTime? get lastLoginAt => _$this._lastLoginAt;
  set lastLoginAt(DateTime? lastLoginAt) => _$this._lastLoginAt = lastLoginAt;

  String? _activationLink;
  String? get activationLink => _$this._activationLink;
  set activationLink(String? activationLink) =>
      _$this._activationLink = activationLink;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  UserResponseBuilder() {
    UserResponse._defaults(this);
  }

  UserResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _email = $v.email;
      _name = $v.name;
      _phone = $v.phone;
      _role = $v.role;
      _teamId = $v.teamId;
      _teamName = $v.teamName;
      _status = $v.status;
      _mfaEnabled = $v.mfaEnabled;
      _lastLoginAt = $v.lastLoginAt;
      _activationLink = $v.activationLink;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UserResponse other) {
    _$v = other as _$UserResponse;
  }

  @override
  void update(void Function(UserResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UserResponse build() => _build();

  _$UserResponse _build() {
    final _$result =
        _$v ??
        _$UserResponse._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'UserResponse', 'id'),
          email: BuiltValueNullFieldError.checkNotNull(
            email,
            r'UserResponse',
            'email',
          ),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'UserResponse',
            'name',
          ),
          phone: phone,
          role: BuiltValueNullFieldError.checkNotNull(
            role,
            r'UserResponse',
            'role',
          ),
          teamId: teamId,
          teamName: teamName,
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'UserResponse',
            'status',
          ),
          mfaEnabled: BuiltValueNullFieldError.checkNotNull(
            mfaEnabled,
            r'UserResponse',
            'mfaEnabled',
          ),
          lastLoginAt: lastLoginAt,
          activationLink: activationLink,
          createdAt: BuiltValueNullFieldError.checkNotNull(
            createdAt,
            r'UserResponse',
            'createdAt',
          ),
          updatedAt: BuiltValueNullFieldError.checkNotNull(
            updatedAt,
            r'UserResponse',
            'updatedAt',
          ),
          version: BuiltValueNullFieldError.checkNotNull(
            version,
            r'UserResponse',
            'version',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
