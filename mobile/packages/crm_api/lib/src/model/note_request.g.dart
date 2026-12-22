// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NoteRequest extends NoteRequest {
  @override
  final String text;
  @override
  final String? correctsActivityId;

  factory _$NoteRequest([void Function(NoteRequestBuilder)? updates]) =>
      (NoteRequestBuilder()..update(updates))._build();

  _$NoteRequest._({required this.text, this.correctsActivityId}) : super._();
  @override
  NoteRequest rebuild(void Function(NoteRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NoteRequestBuilder toBuilder() => NoteRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NoteRequest &&
        text == other.text &&
        correctsActivityId == other.correctsActivityId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jc(_$hash, correctsActivityId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NoteRequest')
          ..add('text', text)
          ..add('correctsActivityId', correctsActivityId))
        .toString();
  }
}

class NoteRequestBuilder implements Builder<NoteRequest, NoteRequestBuilder> {
  _$NoteRequest? _$v;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  String? _correctsActivityId;
  String? get correctsActivityId => _$this._correctsActivityId;
  set correctsActivityId(String? correctsActivityId) =>
      _$this._correctsActivityId = correctsActivityId;

  NoteRequestBuilder() {
    NoteRequest._defaults(this);
  }

  NoteRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _text = $v.text;
      _correctsActivityId = $v.correctsActivityId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NoteRequest other) {
    _$v = other as _$NoteRequest;
  }

  @override
  void update(void Function(NoteRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NoteRequest build() => _build();

  _$NoteRequest _build() {
    final _$result =
        _$v ??
        _$NoteRequest._(
          text: BuiltValueNullFieldError.checkNotNull(
            text,
            r'NoteRequest',
            'text',
          ),
          correctsActivityId: correctsActivityId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
