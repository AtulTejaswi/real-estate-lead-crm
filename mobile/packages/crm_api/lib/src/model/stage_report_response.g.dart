// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stage_report_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StageReportResponse extends StageReportResponse {
  @override
  final String timezone;
  @override
  final BuiltList<StageReportRow> items;

  factory _$StageReportResponse([
    void Function(StageReportResponseBuilder)? updates,
  ]) => (StageReportResponseBuilder()..update(updates))._build();

  _$StageReportResponse._({required this.timezone, required this.items})
    : super._();
  @override
  StageReportResponse rebuild(
    void Function(StageReportResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  StageReportResponseBuilder toBuilder() =>
      StageReportResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StageReportResponse &&
        timezone == other.timezone &&
        items == other.items;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StageReportResponse')
          ..add('timezone', timezone)
          ..add('items', items))
        .toString();
  }
}

class StageReportResponseBuilder
    implements Builder<StageReportResponse, StageReportResponseBuilder> {
  _$StageReportResponse? _$v;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  ListBuilder<StageReportRow>? _items;
  ListBuilder<StageReportRow> get items =>
      _$this._items ??= ListBuilder<StageReportRow>();
  set items(ListBuilder<StageReportRow>? items) => _$this._items = items;

  StageReportResponseBuilder() {
    StageReportResponse._defaults(this);
  }

  StageReportResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _timezone = $v.timezone;
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StageReportResponse other) {
    _$v = other as _$StageReportResponse;
  }

  @override
  void update(void Function(StageReportResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StageReportResponse build() => _build();

  _$StageReportResponse _build() {
    _$StageReportResponse _$result;
    try {
      _$result =
          _$v ??
          _$StageReportResponse._(
            timezone: BuiltValueNullFieldError.checkNotNull(
              timezone,
              r'StageReportResponse',
              'timezone',
            ),
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'StageReportResponse',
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
