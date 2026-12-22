// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bulk_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BulkResponse extends BulkResponse {
  @override
  final BuiltList<BulkItemResult> results;
  @override
  final int? succeeded;
  @override
  final int? failed;

  factory _$BulkResponse([void Function(BulkResponseBuilder)? updates]) =>
      (BulkResponseBuilder()..update(updates))._build();

  _$BulkResponse._({required this.results, this.succeeded, this.failed})
    : super._();
  @override
  BulkResponse rebuild(void Function(BulkResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BulkResponseBuilder toBuilder() => BulkResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BulkResponse &&
        results == other.results &&
        succeeded == other.succeeded &&
        failed == other.failed;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, results.hashCode);
    _$hash = $jc(_$hash, succeeded.hashCode);
    _$hash = $jc(_$hash, failed.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BulkResponse')
          ..add('results', results)
          ..add('succeeded', succeeded)
          ..add('failed', failed))
        .toString();
  }
}

class BulkResponseBuilder
    implements Builder<BulkResponse, BulkResponseBuilder> {
  _$BulkResponse? _$v;

  ListBuilder<BulkItemResult>? _results;
  ListBuilder<BulkItemResult> get results =>
      _$this._results ??= ListBuilder<BulkItemResult>();
  set results(ListBuilder<BulkItemResult>? results) =>
      _$this._results = results;

  int? _succeeded;
  int? get succeeded => _$this._succeeded;
  set succeeded(int? succeeded) => _$this._succeeded = succeeded;

  int? _failed;
  int? get failed => _$this._failed;
  set failed(int? failed) => _$this._failed = failed;

  BulkResponseBuilder() {
    BulkResponse._defaults(this);
  }

  BulkResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _results = $v.results.toBuilder();
      _succeeded = $v.succeeded;
      _failed = $v.failed;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BulkResponse other) {
    _$v = other as _$BulkResponse;
  }

  @override
  void update(void Function(BulkResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BulkResponse build() => _build();

  _$BulkResponse _build() {
    _$BulkResponse _$result;
    try {
      _$result =
          _$v ??
          _$BulkResponse._(
            results: results.build(),
            succeeded: succeeded,
            failed: failed,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'results';
        results.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'BulkResponse',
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
