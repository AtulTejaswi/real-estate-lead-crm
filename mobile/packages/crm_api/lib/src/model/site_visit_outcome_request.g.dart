// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site_visit_outcome_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SiteVisitOutcomeRequest extends SiteVisitOutcomeRequest {
  @override
  final VisitOutcome outcome;
  @override
  final String? feedback;
  @override
  final DateTime? rescheduledAt;

  factory _$SiteVisitOutcomeRequest([
    void Function(SiteVisitOutcomeRequestBuilder)? updates,
  ]) => (SiteVisitOutcomeRequestBuilder()..update(updates))._build();

  _$SiteVisitOutcomeRequest._({
    required this.outcome,
    this.feedback,
    this.rescheduledAt,
  }) : super._();
  @override
  SiteVisitOutcomeRequest rebuild(
    void Function(SiteVisitOutcomeRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SiteVisitOutcomeRequestBuilder toBuilder() =>
      SiteVisitOutcomeRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SiteVisitOutcomeRequest &&
        outcome == other.outcome &&
        feedback == other.feedback &&
        rescheduledAt == other.rescheduledAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, outcome.hashCode);
    _$hash = $jc(_$hash, feedback.hashCode);
    _$hash = $jc(_$hash, rescheduledAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SiteVisitOutcomeRequest')
          ..add('outcome', outcome)
          ..add('feedback', feedback)
          ..add('rescheduledAt', rescheduledAt))
        .toString();
  }
}

class SiteVisitOutcomeRequestBuilder
    implements
        Builder<SiteVisitOutcomeRequest, SiteVisitOutcomeRequestBuilder> {
  _$SiteVisitOutcomeRequest? _$v;

  VisitOutcome? _outcome;
  VisitOutcome? get outcome => _$this._outcome;
  set outcome(VisitOutcome? outcome) => _$this._outcome = outcome;

  String? _feedback;
  String? get feedback => _$this._feedback;
  set feedback(String? feedback) => _$this._feedback = feedback;

  DateTime? _rescheduledAt;
  DateTime? get rescheduledAt => _$this._rescheduledAt;
  set rescheduledAt(DateTime? rescheduledAt) =>
      _$this._rescheduledAt = rescheduledAt;

  SiteVisitOutcomeRequestBuilder() {
    SiteVisitOutcomeRequest._defaults(this);
  }

  SiteVisitOutcomeRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _outcome = $v.outcome;
      _feedback = $v.feedback;
      _rescheduledAt = $v.rescheduledAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SiteVisitOutcomeRequest other) {
    _$v = other as _$SiteVisitOutcomeRequest;
  }

  @override
  void update(void Function(SiteVisitOutcomeRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SiteVisitOutcomeRequest build() => _build();

  _$SiteVisitOutcomeRequest _build() {
    final _$result =
        _$v ??
        _$SiteVisitOutcomeRequest._(
          outcome: BuiltValueNullFieldError.checkNotNull(
            outcome,
            r'SiteVisitOutcomeRequest',
            'outcome',
          ),
          feedback: feedback,
          rescheduledAt: rescheduledAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
