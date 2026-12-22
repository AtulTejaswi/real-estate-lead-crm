// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reset_link_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ResetLinkResponse extends ResetLinkResponse {
  @override
  final DateTime? expiresAt;
  @override
  final String? resetLink;

  factory _$ResetLinkResponse([
    void Function(ResetLinkResponseBuilder)? updates,
  ]) => (ResetLinkResponseBuilder()..update(updates))._build();

  _$ResetLinkResponse._({this.expiresAt, this.resetLink}) : super._();
  @override
  ResetLinkResponse rebuild(void Function(ResetLinkResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ResetLinkResponseBuilder toBuilder() =>
      ResetLinkResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ResetLinkResponse &&
        expiresAt == other.expiresAt &&
        resetLink == other.resetLink;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, resetLink.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ResetLinkResponse')
          ..add('expiresAt', expiresAt)
          ..add('resetLink', resetLink))
        .toString();
  }
}

class ResetLinkResponseBuilder
    implements Builder<ResetLinkResponse, ResetLinkResponseBuilder> {
  _$ResetLinkResponse? _$v;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  String? _resetLink;
  String? get resetLink => _$this._resetLink;
  set resetLink(String? resetLink) => _$this._resetLink = resetLink;

  ResetLinkResponseBuilder() {
    ResetLinkResponse._defaults(this);
  }

  ResetLinkResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _expiresAt = $v.expiresAt;
      _resetLink = $v.resetLink;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ResetLinkResponse other) {
    _$v = other as _$ResetLinkResponse;
  }

  @override
  void update(void Function(ResetLinkResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ResetLinkResponse build() => _build();

  _$ResetLinkResponse _build() {
    final _$result =
        _$v ??
        _$ResetLinkResponse._(expiresAt: expiresAt, resetLink: resetLink);
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
