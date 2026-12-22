// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_response_site_visits.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DashboardResponseSiteVisits extends DashboardResponseSiteVisits {
  @override
  final int total;
  @override
  final int completed;
  @override
  final int noShow;
  @override
  final int cancelled;
  @override
  final int rescheduled;
  @override
  final int scheduled;

  factory _$DashboardResponseSiteVisits([
    void Function(DashboardResponseSiteVisitsBuilder)? updates,
  ]) => (DashboardResponseSiteVisitsBuilder()..update(updates))._build();

  _$DashboardResponseSiteVisits._({
    required this.total,
    required this.completed,
    required this.noShow,
    required this.cancelled,
    required this.rescheduled,
    required this.scheduled,
  }) : super._();
  @override
  DashboardResponseSiteVisits rebuild(
    void Function(DashboardResponseSiteVisitsBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  DashboardResponseSiteVisitsBuilder toBuilder() =>
      DashboardResponseSiteVisitsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DashboardResponseSiteVisits &&
        total == other.total &&
        completed == other.completed &&
        noShow == other.noShow &&
        cancelled == other.cancelled &&
        rescheduled == other.rescheduled &&
        scheduled == other.scheduled;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, total.hashCode);
    _$hash = $jc(_$hash, completed.hashCode);
    _$hash = $jc(_$hash, noShow.hashCode);
    _$hash = $jc(_$hash, cancelled.hashCode);
    _$hash = $jc(_$hash, rescheduled.hashCode);
    _$hash = $jc(_$hash, scheduled.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DashboardResponseSiteVisits')
          ..add('total', total)
          ..add('completed', completed)
          ..add('noShow', noShow)
          ..add('cancelled', cancelled)
          ..add('rescheduled', rescheduled)
          ..add('scheduled', scheduled))
        .toString();
  }
}

class DashboardResponseSiteVisitsBuilder
    implements
        Builder<
          DashboardResponseSiteVisits,
          DashboardResponseSiteVisitsBuilder
        > {
  _$DashboardResponseSiteVisits? _$v;

  int? _total;
  int? get total => _$this._total;
  set total(int? total) => _$this._total = total;

  int? _completed;
  int? get completed => _$this._completed;
  set completed(int? completed) => _$this._completed = completed;

  int? _noShow;
  int? get noShow => _$this._noShow;
  set noShow(int? noShow) => _$this._noShow = noShow;

  int? _cancelled;
  int? get cancelled => _$this._cancelled;
  set cancelled(int? cancelled) => _$this._cancelled = cancelled;

  int? _rescheduled;
  int? get rescheduled => _$this._rescheduled;
  set rescheduled(int? rescheduled) => _$this._rescheduled = rescheduled;

  int? _scheduled;
  int? get scheduled => _$this._scheduled;
  set scheduled(int? scheduled) => _$this._scheduled = scheduled;

  DashboardResponseSiteVisitsBuilder() {
    DashboardResponseSiteVisits._defaults(this);
  }

  DashboardResponseSiteVisitsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _total = $v.total;
      _completed = $v.completed;
      _noShow = $v.noShow;
      _cancelled = $v.cancelled;
      _rescheduled = $v.rescheduled;
      _scheduled = $v.scheduled;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DashboardResponseSiteVisits other) {
    _$v = other as _$DashboardResponseSiteVisits;
  }

  @override
  void update(void Function(DashboardResponseSiteVisitsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DashboardResponseSiteVisits build() => _build();

  _$DashboardResponseSiteVisits _build() {
    final _$result =
        _$v ??
        _$DashboardResponseSiteVisits._(
          total: BuiltValueNullFieldError.checkNotNull(
            total,
            r'DashboardResponseSiteVisits',
            'total',
          ),
          completed: BuiltValueNullFieldError.checkNotNull(
            completed,
            r'DashboardResponseSiteVisits',
            'completed',
          ),
          noShow: BuiltValueNullFieldError.checkNotNull(
            noShow,
            r'DashboardResponseSiteVisits',
            'noShow',
          ),
          cancelled: BuiltValueNullFieldError.checkNotNull(
            cancelled,
            r'DashboardResponseSiteVisits',
            'cancelled',
          ),
          rescheduled: BuiltValueNullFieldError.checkNotNull(
            rescheduled,
            r'DashboardResponseSiteVisits',
            'rescheduled',
          ),
          scheduled: BuiltValueNullFieldError.checkNotNull(
            scheduled,
            r'DashboardResponseSiteVisits',
            'scheduled',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
