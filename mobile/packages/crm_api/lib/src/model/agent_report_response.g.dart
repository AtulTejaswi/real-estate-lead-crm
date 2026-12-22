// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_report_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AgentReportResponse extends AgentReportResponse {
  @override
  final Period period;
  @override
  final String timezone;
  @override
  final BuiltList<AgentReportRow> items;

  factory _$AgentReportResponse([
    void Function(AgentReportResponseBuilder)? updates,
  ]) => (AgentReportResponseBuilder()..update(updates))._build();

  _$AgentReportResponse._({
    required this.period,
    required this.timezone,
    required this.items,
  }) : super._();
  @override
  AgentReportResponse rebuild(
    void Function(AgentReportResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AgentReportResponseBuilder toBuilder() =>
      AgentReportResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AgentReportResponse &&
        period == other.period &&
        timezone == other.timezone &&
        items == other.items;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, period.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AgentReportResponse')
          ..add('period', period)
          ..add('timezone', timezone)
          ..add('items', items))
        .toString();
  }
}

class AgentReportResponseBuilder
    implements Builder<AgentReportResponse, AgentReportResponseBuilder> {
  _$AgentReportResponse? _$v;

  PeriodBuilder? _period;
  PeriodBuilder get period => _$this._period ??= PeriodBuilder();
  set period(PeriodBuilder? period) => _$this._period = period;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  ListBuilder<AgentReportRow>? _items;
  ListBuilder<AgentReportRow> get items =>
      _$this._items ??= ListBuilder<AgentReportRow>();
  set items(ListBuilder<AgentReportRow>? items) => _$this._items = items;

  AgentReportResponseBuilder() {
    AgentReportResponse._defaults(this);
  }

  AgentReportResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _period = $v.period.toBuilder();
      _timezone = $v.timezone;
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AgentReportResponse other) {
    _$v = other as _$AgentReportResponse;
  }

  @override
  void update(void Function(AgentReportResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AgentReportResponse build() => _build();

  _$AgentReportResponse _build() {
    _$AgentReportResponse _$result;
    try {
      _$result =
          _$v ??
          _$AgentReportResponse._(
            period: period.build(),
            timezone: BuiltValueNullFieldError.checkNotNull(
              timezone,
              r'AgentReportResponse',
              'timezone',
            ),
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'period';
        period.build();

        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'AgentReportResponse',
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
