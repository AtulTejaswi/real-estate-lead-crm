//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'export_resource.g.dart';

class ExportResource extends EnumClass {

  @BuiltValueEnumConst(wireName: r'LEADS')
  static const ExportResource LEADS = _$LEADS;
  @BuiltValueEnumConst(wireName: r'FOLLOW_UPS')
  static const ExportResource FOLLOW_UPS = _$FOLLOW_UPS;
  @BuiltValueEnumConst(wireName: r'SITE_VISITS')
  static const ExportResource SITE_VISITS = _$SITE_VISITS;

  static Serializer<ExportResource> get serializer => _$exportResourceSerializer;

  const ExportResource._(String name): super(name);

  static BuiltSet<ExportResource> get values => _$values;
  static ExportResource valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ExportResourceMixin = Object with _$ExportResourceMixin;

