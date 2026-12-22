// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stage_change_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StageChangeRequest extends StageChangeRequest {
  @override
  final String stageId;
  @override
  final String? reason;
  @override
  final String? lostReasonId;
  @override
  final String? lostReasonNote;

  factory _$StageChangeRequest([
    void Function(StageChangeRequestBuilder)? updates,
  ]) => (StageChangeRequestBuilder()..update(updates))._build();

  _$StageChangeRequest._({
    required this.stageId,
    this.reason,
    this.lostReasonId,
    this.lostReasonNote,
  }) : super._();
  @override
  StageChangeRequest rebuild(
    void Function(StageChangeRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  StageChangeRequestBuilder toBuilder() =>
      StageChangeRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StageChangeRequest &&
        stageId == other.stageId &&
        reason == other.reason &&
        lostReasonId == other.lostReasonId &&
        lostReasonNote == other.lostReasonNote;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, stageId.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jc(_$hash, lostReasonId.hashCode);
    _$hash = $jc(_$hash, lostReasonNote.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StageChangeRequest')
          ..add('stageId', stageId)
          ..add('reason', reason)
          ..add('lostReasonId', lostReasonId)
          ..add('lostReasonNote', lostReasonNote))
        .toString();
  }
}

class StageChangeRequestBuilder
    implements Builder<StageChangeRequest, StageChangeRequestBuilder> {
  _$StageChangeRequest? _$v;

  String? _stageId;
  String? get stageId => _$this._stageId;
  set stageId(String? stageId) => _$this._stageId = stageId;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  String? _lostReasonId;
  String? get lostReasonId => _$this._lostReasonId;
  set lostReasonId(String? lostReasonId) => _$this._lostReasonId = lostReasonId;

  String? _lostReasonNote;
  String? get lostReasonNote => _$this._lostReasonNote;
  set lostReasonNote(String? lostReasonNote) =>
      _$this._lostReasonNote = lostReasonNote;

  StageChangeRequestBuilder() {
    StageChangeRequest._defaults(this);
  }

  StageChangeRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _stageId = $v.stageId;
      _reason = $v.reason;
      _lostReasonId = $v.lostReasonId;
      _lostReasonNote = $v.lostReasonNote;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StageChangeRequest other) {
    _$v = other as _$StageChangeRequest;
  }

  @override
  void update(void Function(StageChangeRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StageChangeRequest build() => _build();

  _$StageChangeRequest _build() {
    final _$result =
        _$v ??
        _$StageChangeRequest._(
          stageId: BuiltValueNullFieldError.checkNotNull(
            stageId,
            r'StageChangeRequest',
            'stageId',
          ),
          reason: reason,
          lostReasonId: lostReasonId,
          lostReasonNote: lostReasonNote,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
