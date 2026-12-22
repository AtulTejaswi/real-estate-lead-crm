// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UserUpdateRequest extends UserUpdateRequest {
  @override
  final String? name;
  @override
  final RoleCode? role;
  @override
  final String? teamId;

  factory _$UserUpdateRequest([
    void Function(UserUpdateRequestBuilder)? updates,
  ]) => (UserUpdateRequestBuilder()..update(updates))._build();

  _$UserUpdateRequest._({this.name, this.role, this.teamId}) : super._();
  @override
  UserUpdateRequest rebuild(void Function(UserUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UserUpdateRequestBuilder toBuilder() =>
      UserUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UserUpdateRequest &&
        name == other.name &&
        role == other.role &&
        teamId == other.teamId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, teamId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UserUpdateRequest')
          ..add('name', name)
          ..add('role', role)
          ..add('teamId', teamId))
        .toString();
  }
}

class UserUpdateRequestBuilder
    implements Builder<UserUpdateRequest, UserUpdateRequestBuilder> {
  _$UserUpdateRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  RoleCode? _role;
  RoleCode? get role => _$this._role;
  set role(RoleCode? role) => _$this._role = role;

  String? _teamId;
  String? get teamId => _$this._teamId;
  set teamId(String? teamId) => _$this._teamId = teamId;

  UserUpdateRequestBuilder() {
    UserUpdateRequest._defaults(this);
  }

  UserUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _role = $v.role;
      _teamId = $v.teamId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UserUpdateRequest other) {
    _$v = other as _$UserUpdateRequest;
  }

  @override
  void update(void Function(UserUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UserUpdateRequest build() => _build();

  _$UserUpdateRequest _build() {
    final _$result =
        _$v ?? _$UserUpdateRequest._(name: name, role: role, teamId: teamId);
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
