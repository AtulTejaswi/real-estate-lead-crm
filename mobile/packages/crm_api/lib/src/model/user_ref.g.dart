// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UserRef extends UserRef {
  @override
  final String id;
  @override
  final String name;

  factory _$UserRef([void Function(UserRefBuilder)? updates]) =>
      (UserRefBuilder()..update(updates))._build();

  _$UserRef._({required this.id, required this.name}) : super._();
  @override
  UserRef rebuild(void Function(UserRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UserRefBuilder toBuilder() => UserRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UserRef && id == other.id && name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UserRef')
          ..add('id', id)
          ..add('name', name))
        .toString();
  }
}

class UserRefBuilder implements Builder<UserRef, UserRefBuilder> {
  _$UserRef? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  UserRefBuilder() {
    UserRef._defaults(this);
  }

  UserRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UserRef other) {
    _$v = other as _$UserRef;
  }

  @override
  void update(void Function(UserRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UserRef build() => _build();

  _$UserRef _build() {
    final _$result =
        _$v ??
        _$UserRef._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'UserRef', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(name, r'UserRef', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
