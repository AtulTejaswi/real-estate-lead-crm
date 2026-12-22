// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_invite_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UserInviteRequest extends UserInviteRequest {
  @override
  final String email;
  @override
  final String name;
  @override
  final RoleCode role;
  @override
  final String? teamId;

  factory _$UserInviteRequest([
    void Function(UserInviteRequestBuilder)? updates,
  ]) => (UserInviteRequestBuilder()..update(updates))._build();

  _$UserInviteRequest._({
    required this.email,
    required this.name,
    required this.role,
    this.teamId,
  }) : super._();
  @override
  UserInviteRequest rebuild(void Function(UserInviteRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UserInviteRequestBuilder toBuilder() =>
      UserInviteRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UserInviteRequest &&
        email == other.email &&
        name == other.name &&
        role == other.role &&
        teamId == other.teamId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, teamId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UserInviteRequest')
          ..add('email', email)
          ..add('name', name)
          ..add('role', role)
          ..add('teamId', teamId))
        .toString();
  }
}

class UserInviteRequestBuilder
    implements Builder<UserInviteRequest, UserInviteRequestBuilder> {
  _$UserInviteRequest? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  RoleCode? _role;
  RoleCode? get role => _$this._role;
  set role(RoleCode? role) => _$this._role = role;

  String? _teamId;
  String? get teamId => _$this._teamId;
  set teamId(String? teamId) => _$this._teamId = teamId;

  UserInviteRequestBuilder() {
    UserInviteRequest._defaults(this);
  }

  UserInviteRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _name = $v.name;
      _role = $v.role;
      _teamId = $v.teamId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UserInviteRequest other) {
    _$v = other as _$UserInviteRequest;
  }

  @override
  void update(void Function(UserInviteRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UserInviteRequest build() => _build();

  _$UserInviteRequest _build() {
    final _$result =
        _$v ??
        _$UserInviteRequest._(
          email: BuiltValueNullFieldError.checkNotNull(
            email,
            r'UserInviteRequest',
            'email',
          ),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'UserInviteRequest',
            'name',
          ),
          role: BuiltValueNullFieldError.checkNotNull(
            role,
            r'UserInviteRequest',
            'role',
          ),
          teamId: teamId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
