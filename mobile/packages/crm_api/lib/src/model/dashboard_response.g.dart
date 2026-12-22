// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DashboardResponse extends DashboardResponse {
  @override
  final Period period;
  @override
  final String timezone;
  @override
  final int activeLeads;
  @override
  final DashboardResponseNewLeads newLeads;
  @override
  final int dueToday;
  @override
  final int overdue;
  @override
  final DashboardResponseSiteVisits siteVisits;
  @override
  final int conversions;
  @override
  final int lost;
  @override
  final num? conversionRate;
  @override
  final num? firstResponseMinutesMedian;
  @override
  final num? followUpDisciplineRate;

  factory _$DashboardResponse([
    void Function(DashboardResponseBuilder)? updates,
  ]) => (DashboardResponseBuilder()..update(updates))._build();

  _$DashboardResponse._({
    required this.period,
    required this.timezone,
    required this.activeLeads,
    required this.newLeads,
    required this.dueToday,
    required this.overdue,
    required this.siteVisits,
    required this.conversions,
    required this.lost,
    this.conversionRate,
    this.firstResponseMinutesMedian,
    this.followUpDisciplineRate,
  }) : super._();
  @override
  DashboardResponse rebuild(void Function(DashboardResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DashboardResponseBuilder toBuilder() =>
      DashboardResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DashboardResponse &&
        period == other.period &&
        timezone == other.timezone &&
        activeLeads == other.activeLeads &&
        newLeads == other.newLeads &&
        dueToday == other.dueToday &&
        overdue == other.overdue &&
        siteVisits == other.siteVisits &&
        conversions == other.conversions &&
        lost == other.lost &&
        conversionRate == other.conversionRate &&
        firstResponseMinutesMedian == other.firstResponseMinutesMedian &&
        followUpDisciplineRate == other.followUpDisciplineRate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, period.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, activeLeads.hashCode);
    _$hash = $jc(_$hash, newLeads.hashCode);
    _$hash = $jc(_$hash, dueToday.hashCode);
    _$hash = $jc(_$hash, overdue.hashCode);
    _$hash = $jc(_$hash, siteVisits.hashCode);
    _$hash = $jc(_$hash, conversions.hashCode);
    _$hash = $jc(_$hash, lost.hashCode);
    _$hash = $jc(_$hash, conversionRate.hashCode);
    _$hash = $jc(_$hash, firstResponseMinutesMedian.hashCode);
    _$hash = $jc(_$hash, followUpDisciplineRate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DashboardResponse')
          ..add('period', period)
          ..add('timezone', timezone)
          ..add('activeLeads', activeLeads)
          ..add('newLeads', newLeads)
          ..add('dueToday', dueToday)
          ..add('overdue', overdue)
          ..add('siteVisits', siteVisits)
          ..add('conversions', conversions)
          ..add('lost', lost)
          ..add('conversionRate', conversionRate)
          ..add('firstResponseMinutesMedian', firstResponseMinutesMedian)
          ..add('followUpDisciplineRate', followUpDisciplineRate))
        .toString();
  }
}

class DashboardResponseBuilder
    implements Builder<DashboardResponse, DashboardResponseBuilder> {
  _$DashboardResponse? _$v;

  PeriodBuilder? _period;
  PeriodBuilder get period => _$this._period ??= PeriodBuilder();
  set period(PeriodBuilder? period) => _$this._period = period;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  int? _activeLeads;
  int? get activeLeads => _$this._activeLeads;
  set activeLeads(int? activeLeads) => _$this._activeLeads = activeLeads;

  DashboardResponseNewLeadsBuilder? _newLeads;
  DashboardResponseNewLeadsBuilder get newLeads =>
      _$this._newLeads ??= DashboardResponseNewLeadsBuilder();
  set newLeads(DashboardResponseNewLeadsBuilder? newLeads) =>
      _$this._newLeads = newLeads;

  int? _dueToday;
  int? get dueToday => _$this._dueToday;
  set dueToday(int? dueToday) => _$this._dueToday = dueToday;

  int? _overdue;
  int? get overdue => _$this._overdue;
  set overdue(int? overdue) => _$this._overdue = overdue;

  DashboardResponseSiteVisitsBuilder? _siteVisits;
  DashboardResponseSiteVisitsBuilder get siteVisits =>
      _$this._siteVisits ??= DashboardResponseSiteVisitsBuilder();
  set siteVisits(DashboardResponseSiteVisitsBuilder? siteVisits) =>
      _$this._siteVisits = siteVisits;

  int? _conversions;
  int? get conversions => _$this._conversions;
  set conversions(int? conversions) => _$this._conversions = conversions;

  int? _lost;
  int? get lost => _$this._lost;
  set lost(int? lost) => _$this._lost = lost;

  num? _conversionRate;
  num? get conversionRate => _$this._conversionRate;
  set conversionRate(num? conversionRate) =>
      _$this._conversionRate = conversionRate;

  num? _firstResponseMinutesMedian;
  num? get firstResponseMinutesMedian => _$this._firstResponseMinutesMedian;
  set firstResponseMinutesMedian(num? firstResponseMinutesMedian) =>
      _$this._firstResponseMinutesMedian = firstResponseMinutesMedian;

  num? _followUpDisciplineRate;
  num? get followUpDisciplineRate => _$this._followUpDisciplineRate;
  set followUpDisciplineRate(num? followUpDisciplineRate) =>
      _$this._followUpDisciplineRate = followUpDisciplineRate;

  DashboardResponseBuilder() {
    DashboardResponse._defaults(this);
  }

  DashboardResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _period = $v.period.toBuilder();
      _timezone = $v.timezone;
      _activeLeads = $v.activeLeads;
      _newLeads = $v.newLeads.toBuilder();
      _dueToday = $v.dueToday;
      _overdue = $v.overdue;
      _siteVisits = $v.siteVisits.toBuilder();
      _conversions = $v.conversions;
      _lost = $v.lost;
      _conversionRate = $v.conversionRate;
      _firstResponseMinutesMedian = $v.firstResponseMinutesMedian;
      _followUpDisciplineRate = $v.followUpDisciplineRate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DashboardResponse other) {
    _$v = other as _$DashboardResponse;
  }

  @override
  void update(void Function(DashboardResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DashboardResponse build() => _build();

  _$DashboardResponse _build() {
    _$DashboardResponse _$result;
    try {
      _$result =
          _$v ??
          _$DashboardResponse._(
            period: period.build(),
            timezone: BuiltValueNullFieldError.checkNotNull(
              timezone,
              r'DashboardResponse',
              'timezone',
            ),
            activeLeads: BuiltValueNullFieldError.checkNotNull(
              activeLeads,
              r'DashboardResponse',
              'activeLeads',
            ),
            newLeads: newLeads.build(),
            dueToday: BuiltValueNullFieldError.checkNotNull(
              dueToday,
              r'DashboardResponse',
              'dueToday',
            ),
            overdue: BuiltValueNullFieldError.checkNotNull(
              overdue,
              r'DashboardResponse',
              'overdue',
            ),
            siteVisits: siteVisits.build(),
            conversions: BuiltValueNullFieldError.checkNotNull(
              conversions,
              r'DashboardResponse',
              'conversions',
            ),
            lost: BuiltValueNullFieldError.checkNotNull(
              lost,
              r'DashboardResponse',
              'lost',
            ),
            conversionRate: conversionRate,
            firstResponseMinutesMedian: firstResponseMinutesMedian,
            followUpDisciplineRate: followUpDisciplineRate,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'period';
        period.build();

        _$failedField = 'newLeads';
        newLeads.build();

        _$failedField = 'siteVisits';
        siteVisits.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'DashboardResponse',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
