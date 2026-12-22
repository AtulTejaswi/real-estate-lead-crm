// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assign_lead_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssignLeadRequest extends AssignLeadRequest {
  @override
  final String? assigneeId;
  @override
  final String? reason;

  factory _$AssignLeadRequest([
    void Function(AssignLeadRequestBuilder)? updates,
  ]) => (AssignLeadRequestBuilder()..update(updates))._build();

  _$AssignLeadRequest._({this.assigneeId, this.reason}) : super._();
  @override
  AssignLeadRequest rebuild(void Function(AssignLeadRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssignLeadRequestBuilder toBuilder() =>
      AssignLeadRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssignLeadRequest &&
        assigneeId == other.assigneeId &&
        reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assigneeId.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssignLeadRequest')
          ..add('assigneeId', assigneeId)
          ..add('reason', reason))
        .toString();
  }
}

class AssignLeadRequestBuilder
    implements Builder<AssignLeadRequest, AssignLeadRequestBuilder> {
  _$AssignLeadRequest? _$v;

  String? _assigneeId;
  String? get assigneeId => _$this._assigneeId;
  set assigneeId(String? assigneeId) => _$this._assigneeId = assigneeId;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  AssignLeadRequestBuilder() {
    AssignLeadRequest._defaults(this);
  }

  AssignLeadRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assigneeId = $v.assigneeId;
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssignLeadRequest other) {
    _$v = other as _$AssignLeadRequest;
  }

  @override
  void update(void Function(AssignLeadRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssignLeadRequest build() => _build();

  _$AssignLeadRequest _build() {
    final _$result =
        _$v ?? _$AssignLeadRequest._(assigneeId: assigneeId, reason: reason);
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
