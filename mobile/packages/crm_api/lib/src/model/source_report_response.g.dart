// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source_report_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SourceReportResponse extends SourceReportResponse {
  @override
  final Period period;
  @override
  final String timezone;
  @override
  final BuiltList<SourceReportRow> items;

  factory _$SourceReportResponse([
    void Function(SourceReportResponseBuilder)? updates,
  ]) => (SourceReportResponseBuilder()..update(updates))._build();

  _$SourceReportResponse._({
    required this.period,
    required this.timezone,
    required this.items,
  }) : super._();
  @override
  SourceReportResponse rebuild(
    void Function(SourceReportResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SourceReportResponseBuilder toBuilder() =>
      SourceReportResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SourceReportResponse &&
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
    return (newBuiltValueToStringHelper(r'SourceReportResponse')
          ..add('period', period)
          ..add('timezone', timezone)
          ..add('items', items))
        .toString();
  }
}

class SourceReportResponseBuilder
    implements Builder<SourceReportResponse, SourceReportResponseBuilder> {
  _$SourceReportResponse? _$v;

  PeriodBuilder? _period;
  PeriodBuilder get period => _$this._period ??= PeriodBuilder();
  set period(PeriodBuilder? period) => _$this._period = period;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  ListBuilder<SourceReportRow>? _items;
  ListBuilder<SourceReportRow> get items =>
      _$this._items ??= ListBuilder<SourceReportRow>();
  set items(ListBuilder<SourceReportRow>? items) => _$this._items = items;

  SourceReportResponseBuilder() {
    SourceReportResponse._defaults(this);
  }

  SourceReportResponseBuilder get _$this {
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
  void replace(SourceReportResponse other) {
    _$v = other as _$SourceReportResponse;
  }

  @override
  void update(void Function(SourceReportResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SourceReportResponse build() => _build();

  _$SourceReportResponse _build() {
    _$SourceReportResponse _$result;
    try {
      _$result =
          _$v ??
          _$SourceReportResponse._(
            period: period.build(),
            timezone: BuiltValueNullFieldError.checkNotNull(
              timezone,
              r'SourceReportResponse',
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
          r'SourceReportResponse',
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
