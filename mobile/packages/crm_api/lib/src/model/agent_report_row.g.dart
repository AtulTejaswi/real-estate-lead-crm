// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_report_row.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AgentReportRow extends AgentReportRow {
  @override
  final String userId;
  @override
  final String name;
  @override
  final int activeLeads;
  @override
  final int newLeads;
  @override
  final int followUpsCompleted;
  @override
  final num? followUpDisciplineRate;
  @override
  final int visitsCompleted;
  @override
  final int conversions;
  @override
  final num? firstResponseMinutesMedian;

  factory _$AgentReportRow([void Function(AgentReportRowBuilder)? updates]) =>
      (AgentReportRowBuilder()..update(updates))._build();

  _$AgentReportRow._({
    required this.userId,
    required this.name,
    required this.activeLeads,
    required this.newLeads,
    required this.followUpsCompleted,
    this.followUpDisciplineRate,
    required this.visitsCompleted,
    required this.conversions,
    this.firstResponseMinutesMedian,
  }) : super._();
  @override
  AgentReportRow rebuild(void Function(AgentReportRowBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AgentReportRowBuilder toBuilder() => AgentReportRowBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AgentReportRow &&
        userId == other.userId &&
        name == other.name &&
        activeLeads == other.activeLeads &&
        newLeads == other.newLeads &&
        followUpsCompleted == other.followUpsCompleted &&
        followUpDisciplineRate == other.followUpDisciplineRate &&
        visitsCompleted == other.visitsCompleted &&
        conversions == other.conversions &&
        firstResponseMinutesMedian == other.firstResponseMinutesMedian;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, activeLeads.hashCode);
    _$hash = $jc(_$hash, newLeads.hashCode);
    _$hash = $jc(_$hash, followUpsCompleted.hashCode);
    _$hash = $jc(_$hash, followUpDisciplineRate.hashCode);
    _$hash = $jc(_$hash, visitsCompleted.hashCode);
    _$hash = $jc(_$hash, conversions.hashCode);
    _$hash = $jc(_$hash, firstResponseMinutesMedian.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AgentReportRow')
          ..add('userId', userId)
          ..add('name', name)
          ..add('activeLeads', activeLeads)
          ..add('newLeads', newLeads)
          ..add('followUpsCompleted', followUpsCompleted)
          ..add('followUpDisciplineRate', followUpDisciplineRate)
          ..add('visitsCompleted', visitsCompleted)
          ..add('conversions', conversions)
          ..add('firstResponseMinutesMedian', firstResponseMinutesMedian))
        .toString();
  }
}

class AgentReportRowBuilder
    implements Builder<AgentReportRow, AgentReportRowBuilder> {
  _$AgentReportRow? _$v;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _activeLeads;
  int? get activeLeads => _$this._activeLeads;
  set activeLeads(int? activeLeads) => _$this._activeLeads = activeLeads;

  int? _newLeads;
  int? get newLeads => _$this._newLeads;
  set newLeads(int? newLeads) => _$this._newLeads = newLeads;

  int? _followUpsCompleted;
  int? get followUpsCompleted => _$this._followUpsCompleted;
  set followUpsCompleted(int? followUpsCompleted) =>
      _$this._followUpsCompleted = followUpsCompleted;

  num? _followUpDisciplineRate;
  num? get followUpDisciplineRate => _$this._followUpDisciplineRate;
  set followUpDisciplineRate(num? followUpDisciplineRate) =>
      _$this._followUpDisciplineRate = followUpDisciplineRate;

  int? _visitsCompleted;
  int? get visitsCompleted => _$this._visitsCompleted;
  set visitsCompleted(int? visitsCompleted) =>
      _$this._visitsCompleted = visitsCompleted;

  int? _conversions;
  int? get conversions => _$this._conversions;
  set conversions(int? conversions) => _$this._conversions = conversions;

  num? _firstResponseMinutesMedian;
  num? get firstResponseMinutesMedian => _$this._firstResponseMinutesMedian;
  set firstResponseMinutesMedian(num? firstResponseMinutesMedian) =>
      _$this._firstResponseMinutesMedian = firstResponseMinutesMedian;

  AgentReportRowBuilder() {
    AgentReportRow._defaults(this);
  }

  AgentReportRowBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _userId = $v.userId;
      _name = $v.name;
      _activeLeads = $v.activeLeads;
      _newLeads = $v.newLeads;
      _followUpsCompleted = $v.followUpsCompleted;
      _followUpDisciplineRate = $v.followUpDisciplineRate;
      _visitsCompleted = $v.visitsCompleted;
      _conversions = $v.conversions;
      _firstResponseMinutesMedian = $v.firstResponseMinutesMedian;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AgentReportRow other) {
    _$v = other as _$AgentReportRow;
  }

  @override
  void update(void Function(AgentReportRowBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AgentReportRow build() => _build();

  _$AgentReportRow _build() {
    final _$result =
        _$v ??
        _$AgentReportRow._(
          userId: BuiltValueNullFieldError.checkNotNull(
            userId,
            r'AgentReportRow',
            'userId',
          ),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'AgentReportRow',
            'name',
          ),
          activeLeads: BuiltValueNullFieldError.checkNotNull(
            activeLeads,
            r'AgentReportRow',
            'activeLeads',
          ),
          newLeads: BuiltValueNullFieldError.checkNotNull(
            newLeads,
            r'AgentReportRow',
            'newLeads',
          ),
          followUpsCompleted: BuiltValueNullFieldError.checkNotNull(
            followUpsCompleted,
            r'AgentReportRow',
            'followUpsCompleted',
          ),
          followUpDisciplineRate: followUpDisciplineRate,
          visitsCompleted: BuiltValueNullFieldError.checkNotNull(
            visitsCompleted,
            r'AgentReportRow',
            'visitsCompleted',
          ),
          conversions: BuiltValueNullFieldError.checkNotNull(
            conversions,
            r'AgentReportRow',
            'conversions',
          ),
          firstResponseMinutesMedian: firstResponseMinutesMedian,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
