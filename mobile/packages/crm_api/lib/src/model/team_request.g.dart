// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TeamRequest extends TeamRequest {
  @override
  final String name;

  factory _$TeamRequest([void Function(TeamRequestBuilder)? updates]) =>
      (TeamRequestBuilder()..update(updates))._build();

  _$TeamRequest._({required this.name}) : super._();
  @override
  TeamRequest rebuild(void Function(TeamRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TeamRequestBuilder toBuilder() => TeamRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TeamRequest && name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'TeamRequest',
    )..add('name', name)).toString();
  }
}

class TeamRequestBuilder implements Builder<TeamRequest, TeamRequestBuilder> {
  _$TeamRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  TeamRequestBuilder() {
    TeamRequest._defaults(this);
  }

  TeamRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TeamRequest other) {
    _$v = other as _$TeamRequest;
  }

  @override
  void update(void Function(TeamRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TeamRequest build() => _build();

  _$TeamRequest _build() {
    final _$result =
        _$v ??
        _$TeamRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'TeamRequest',
            'name',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
