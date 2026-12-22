// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TeamResponse extends TeamResponse {
  @override
  final String id;
  @override
  final String name;
  @override
  final int memberCount;
  @override
  final bool? active;

  factory _$TeamResponse([void Function(TeamResponseBuilder)? updates]) =>
      (TeamResponseBuilder()..update(updates))._build();

  _$TeamResponse._({
    required this.id,
    required this.name,
    required this.memberCount,
    this.active,
  }) : super._();
  @override
  TeamResponse rebuild(void Function(TeamResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TeamResponseBuilder toBuilder() => TeamResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TeamResponse &&
        id == other.id &&
        name == other.name &&
        memberCount == other.memberCount &&
        active == other.active;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, memberCount.hashCode);
    _$hash = $jc(_$hash, active.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TeamResponse')
          ..add('id', id)
          ..add('name', name)
          ..add('memberCount', memberCount)
          ..add('active', active))
        .toString();
  }
}

class TeamResponseBuilder
    implements Builder<TeamResponse, TeamResponseBuilder> {
  _$TeamResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _memberCount;
  int? get memberCount => _$this._memberCount;
  set memberCount(int? memberCount) => _$this._memberCount = memberCount;

  bool? _active;
  bool? get active => _$this._active;
  set active(bool? active) => _$this._active = active;

  TeamResponseBuilder() {
    TeamResponse._defaults(this);
  }

  TeamResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _memberCount = $v.memberCount;
      _active = $v.active;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TeamResponse other) {
    _$v = other as _$TeamResponse;
  }

  @override
  void update(void Function(TeamResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TeamResponse build() => _build();

  _$TeamResponse _build() {
    final _$result =
        _$v ??
        _$TeamResponse._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'TeamResponse', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'TeamResponse',
            'name',
          ),
          memberCount: BuiltValueNullFieldError.checkNotNull(
            memberCount,
            r'TeamResponse',
            'memberCount',
          ),
          active: active,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
