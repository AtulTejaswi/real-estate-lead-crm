// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duplicate_check_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DuplicateCheckResponse extends DuplicateCheckResponse {
  @override
  final bool duplicateExists;
  @override
  final BuiltList<DuplicateCheckResponseMatchesInner>? matches;
  @override
  final int? outOfScopeCount;

  factory _$DuplicateCheckResponse([
    void Function(DuplicateCheckResponseBuilder)? updates,
  ]) => (DuplicateCheckResponseBuilder()..update(updates))._build();

  _$DuplicateCheckResponse._({
    required this.duplicateExists,
    this.matches,
    this.outOfScopeCount,
  }) : super._();
  @override
  DuplicateCheckResponse rebuild(
    void Function(DuplicateCheckResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  DuplicateCheckResponseBuilder toBuilder() =>
      DuplicateCheckResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DuplicateCheckResponse &&
        duplicateExists == other.duplicateExists &&
        matches == other.matches &&
        outOfScopeCount == other.outOfScopeCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, duplicateExists.hashCode);
    _$hash = $jc(_$hash, matches.hashCode);
    _$hash = $jc(_$hash, outOfScopeCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DuplicateCheckResponse')
          ..add('duplicateExists', duplicateExists)
          ..add('matches', matches)
          ..add('outOfScopeCount', outOfScopeCount))
        .toString();
  }
}

class DuplicateCheckResponseBuilder
    implements Builder<DuplicateCheckResponse, DuplicateCheckResponseBuilder> {
  _$DuplicateCheckResponse? _$v;

  bool? _duplicateExists;
  bool? get duplicateExists => _$this._duplicateExists;
  set duplicateExists(bool? duplicateExists) =>
      _$this._duplicateExists = duplicateExists;

  ListBuilder<DuplicateCheckResponseMatchesInner>? _matches;
  ListBuilder<DuplicateCheckResponseMatchesInner> get matches =>
      _$this._matches ??= ListBuilder<DuplicateCheckResponseMatchesInner>();
  set matches(ListBuilder<DuplicateCheckResponseMatchesInner>? matches) =>
      _$this._matches = matches;

  int? _outOfScopeCount;
  int? get outOfScopeCount => _$this._outOfScopeCount;
  set outOfScopeCount(int? outOfScopeCount) =>
      _$this._outOfScopeCount = outOfScopeCount;

  DuplicateCheckResponseBuilder() {
    DuplicateCheckResponse._defaults(this);
  }

  DuplicateCheckResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _duplicateExists = $v.duplicateExists;
      _matches = $v.matches?.toBuilder();
      _outOfScopeCount = $v.outOfScopeCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DuplicateCheckResponse other) {
    _$v = other as _$DuplicateCheckResponse;
  }

  @override
  void update(void Function(DuplicateCheckResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DuplicateCheckResponse build() => _build();

  _$DuplicateCheckResponse _build() {
    _$DuplicateCheckResponse _$result;
    try {
      _$result =
          _$v ??
          _$DuplicateCheckResponse._(
            duplicateExists: BuiltValueNullFieldError.checkNotNull(
              duplicateExists,
              r'DuplicateCheckResponse',
              'duplicateExists',
            ),
            matches: _matches?.build(),
            outOfScopeCount: outOfScopeCount,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'matches';
        _matches?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'DuplicateCheckResponse',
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
