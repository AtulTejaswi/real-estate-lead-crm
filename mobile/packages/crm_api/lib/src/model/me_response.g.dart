// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MeResponse extends MeResponse {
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
  final OrganizationRef organization;
  @override
  final bool mfaEnabled;
  @override
  final bool mfaRequired;
  @override
  final BuiltList<String> permissions;

  factory _$MeResponse([void Function(MeResponseBuilder)? updates]) =>
      (MeResponseBuilder()..update(updates))._build();

  _$MeResponse._({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    required this.role,
    this.teamId,
    this.teamName,
    required this.organization,
    required this.mfaEnabled,
    required this.mfaRequired,
    required this.permissions,
  }) : super._();
  @override
  MeResponse rebuild(void Function(MeResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MeResponseBuilder toBuilder() => MeResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MeResponse &&
        id == other.id &&
        email == other.email &&
        name == other.name &&
        phone == other.phone &&
        role == other.role &&
        teamId == other.teamId &&
        teamName == other.teamName &&
        organization == other.organization &&
        mfaEnabled == other.mfaEnabled &&
        mfaRequired == other.mfaRequired &&
        permissions == other.permissions;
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
    _$hash = $jc(_$hash, organization.hashCode);
    _$hash = $jc(_$hash, mfaEnabled.hashCode);
    _$hash = $jc(_$hash, mfaRequired.hashCode);
    _$hash = $jc(_$hash, permissions.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MeResponse')
          ..add('id', id)
          ..add('email', email)
          ..add('name', name)
          ..add('phone', phone)
          ..add('role', role)
          ..add('teamId', teamId)
          ..add('teamName', teamName)
          ..add('organization', organization)
          ..add('mfaEnabled', mfaEnabled)
          ..add('mfaRequired', mfaRequired)
          ..add('permissions', permissions))
        .toString();
  }
}

class MeResponseBuilder implements Builder<MeResponse, MeResponseBuilder> {
  _$MeResponse? _$v;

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

  OrganizationRefBuilder? _organization;
  OrganizationRefBuilder get organization =>
      _$this._organization ??= OrganizationRefBuilder();
  set organization(OrganizationRefBuilder? organization) =>
      _$this._organization = organization;

  bool? _mfaEnabled;
  bool? get mfaEnabled => _$this._mfaEnabled;
  set mfaEnabled(bool? mfaEnabled) => _$this._mfaEnabled = mfaEnabled;

  bool? _mfaRequired;
  bool? get mfaRequired => _$this._mfaRequired;
  set mfaRequired(bool? mfaRequired) => _$this._mfaRequired = mfaRequired;

  ListBuilder<String>? _permissions;
  ListBuilder<String> get permissions =>
      _$this._permissions ??= ListBuilder<String>();
  set permissions(ListBuilder<String>? permissions) =>
      _$this._permissions = permissions;

  MeResponseBuilder() {
    MeResponse._defaults(this);
  }

  MeResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _email = $v.email;
      _name = $v.name;
      _phone = $v.phone;
      _role = $v.role;
      _teamId = $v.teamId;
      _teamName = $v.teamName;
      _organization = $v.organization.toBuilder();
      _mfaEnabled = $v.mfaEnabled;
      _mfaRequired = $v.mfaRequired;
      _permissions = $v.permissions.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MeResponse other) {
    _$v = other as _$MeResponse;
  }

  @override
  void update(void Function(MeResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MeResponse build() => _build();

  _$MeResponse _build() {
    _$MeResponse _$result;
    try {
      _$result =
          _$v ??
          _$MeResponse._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'MeResponse', 'id'),
            email: BuiltValueNullFieldError.checkNotNull(
              email,
              r'MeResponse',
              'email',
            ),
            name: BuiltValueNullFieldError.checkNotNull(
              name,
              r'MeResponse',
              'name',
            ),
            phone: phone,
            role: BuiltValueNullFieldError.checkNotNull(
              role,
              r'MeResponse',
              'role',
            ),
            teamId: teamId,
            teamName: teamName,
            organization: organization.build(),
            mfaEnabled: BuiltValueNullFieldError.checkNotNull(
              mfaEnabled,
              r'MeResponse',
              'mfaEnabled',
            ),
            mfaRequired: BuiltValueNullFieldError.checkNotNull(
              mfaRequired,
              r'MeResponse',
              'mfaRequired',
            ),
            permissions: permissions.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'organization';
        organization.build();

        _$failedField = 'permissions';
        permissions.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'MeResponse',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
