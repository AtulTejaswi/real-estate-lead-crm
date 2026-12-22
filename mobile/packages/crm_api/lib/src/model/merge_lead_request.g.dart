// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'merge_lead_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MergeLeadRequestFieldChoicesEnum
_$mergeLeadRequestFieldChoicesEnum_SURVIVOR =
    const MergeLeadRequestFieldChoicesEnum._('SURVIVOR');
const MergeLeadRequestFieldChoicesEnum
_$mergeLeadRequestFieldChoicesEnum_SOURCE =
    const MergeLeadRequestFieldChoicesEnum._('SOURCE');

MergeLeadRequestFieldChoicesEnum _$mergeLeadRequestFieldChoicesEnumValueOf(
  String name,
) {
  switch (name) {
    case 'SURVIVOR':
      return _$mergeLeadRequestFieldChoicesEnum_SURVIVOR;
    case 'SOURCE':
      return _$mergeLeadRequestFieldChoicesEnum_SOURCE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MergeLeadRequestFieldChoicesEnum>
_$mergeLeadRequestFieldChoicesEnumValues =
    BuiltSet<MergeLeadRequestFieldChoicesEnum>(
      const <MergeLeadRequestFieldChoicesEnum>[
        _$mergeLeadRequestFieldChoicesEnum_SURVIVOR,
        _$mergeLeadRequestFieldChoicesEnum_SOURCE,
      ],
    );

Serializer<MergeLeadRequestFieldChoicesEnum>
_$mergeLeadRequestFieldChoicesEnumSerializer =
    _$MergeLeadRequestFieldChoicesEnumSerializer();

class _$MergeLeadRequestFieldChoicesEnumSerializer
    implements PrimitiveSerializer<MergeLeadRequestFieldChoicesEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'SURVIVOR': 'SURVIVOR',
    'SOURCE': 'SOURCE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'SURVIVOR': 'SURVIVOR',
    'SOURCE': 'SOURCE',
  };

  @override
  final Iterable<Type> types = const <Type>[MergeLeadRequestFieldChoicesEnum];
  @override
  final String wireName = 'MergeLeadRequestFieldChoicesEnum';

  @override
  Object serialize(
    Serializers serializers,
    MergeLeadRequestFieldChoicesEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  MergeLeadRequestFieldChoicesEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => MergeLeadRequestFieldChoicesEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$MergeLeadRequest extends MergeLeadRequest {
  @override
  final String survivorId;
  @override
  final BuiltMap<String, MergeLeadRequestFieldChoicesEnum>? fieldChoices;

  factory _$MergeLeadRequest([
    void Function(MergeLeadRequestBuilder)? updates,
  ]) => (MergeLeadRequestBuilder()..update(updates))._build();

  _$MergeLeadRequest._({required this.survivorId, this.fieldChoices})
    : super._();
  @override
  MergeLeadRequest rebuild(void Function(MergeLeadRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MergeLeadRequestBuilder toBuilder() =>
      MergeLeadRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MergeLeadRequest &&
        survivorId == other.survivorId &&
        fieldChoices == other.fieldChoices;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, survivorId.hashCode);
    _$hash = $jc(_$hash, fieldChoices.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MergeLeadRequest')
          ..add('survivorId', survivorId)
          ..add('fieldChoices', fieldChoices))
        .toString();
  }
}

class MergeLeadRequestBuilder
    implements Builder<MergeLeadRequest, MergeLeadRequestBuilder> {
  _$MergeLeadRequest? _$v;

  String? _survivorId;
  String? get survivorId => _$this._survivorId;
  set survivorId(String? survivorId) => _$this._survivorId = survivorId;

  MapBuilder<String, MergeLeadRequestFieldChoicesEnum>? _fieldChoices;
  MapBuilder<String, MergeLeadRequestFieldChoicesEnum> get fieldChoices =>
      _$this._fieldChoices ??=
          MapBuilder<String, MergeLeadRequestFieldChoicesEnum>();
  set fieldChoices(
    MapBuilder<String, MergeLeadRequestFieldChoicesEnum>? fieldChoices,
  ) => _$this._fieldChoices = fieldChoices;

  MergeLeadRequestBuilder() {
    MergeLeadRequest._defaults(this);
  }

  MergeLeadRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _survivorId = $v.survivorId;
      _fieldChoices = $v.fieldChoices?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MergeLeadRequest other) {
    _$v = other as _$MergeLeadRequest;
  }

  @override
  void update(void Function(MergeLeadRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MergeLeadRequest build() => _build();

  _$MergeLeadRequest _build() {
    _$MergeLeadRequest _$result;
    try {
      _$result =
          _$v ??
          _$MergeLeadRequest._(
            survivorId: BuiltValueNullFieldError.checkNotNull(
              survivorId,
              r'MergeLeadRequest',
              'survivorId',
            ),
            fieldChoices: _fieldChoices?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'fieldChoices';
        _fieldChoices?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'MergeLeadRequest',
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
