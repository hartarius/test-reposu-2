import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';
part 'category.g.dart';

/// Kategori modeli
@freezed
class Category with _$Category {
  const factory Category({
    required int id,
    required String slug,
    required String nameEn,
    String? nameTr,
    int? parentId,
    String? icon,
  }) = _Category;

  factory Category.fromJson(Map<String, dynamic> json) => _$CategoryFromJson(json);
}

/// Ülke modeli
@freezed
class Country with _$Country {
  const factory Country({
    required String code, // ISO 3166-1 alpha-2
    required String nameEn,
    String? nameTr,
    String? continent,
  }) = _Country;

  factory Country.fromJson(Map<String, dynamic> json) => _$CountryFromJson(json);
}
