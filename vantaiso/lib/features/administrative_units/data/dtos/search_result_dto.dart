class SearchResultDto {
  final String? oldProvince;
  final String? oldDistrict;
  final String? oldWard;
  final String? newProvince;
  final String? newDistrict;
  final String? newWard;

  const SearchResultDto({
    this.oldProvince,
    this.oldDistrict,
    this.oldWard,
    this.newProvince,
    this.newDistrict,
    this.newWard,
  });

  factory SearchResultDto.fromJson(Map<String, dynamic> json) =>
      SearchResultDto(
        oldProvince: json['oldProvince'] as String?,
        oldDistrict: json['oldDistrict'] as String?,
        oldWard: json['oldWard'] as String?,
        newProvince: json['newProvince'] as String?,
        newDistrict: json['newDistrict'] as String?,
        newWard: json['newWard'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'oldProvince': oldProvince,
    'oldDistrict': oldDistrict,
    'oldWard': oldWard,
    'newProvince': newProvince,
    'newDistrict': newDistrict,
    'newWard': newWard,
  };

  @override
  String toString() =>
      'SearchResultDto('
      'oldProvince: $oldProvince, '
      'oldDistrict: $oldDistrict, '
      'oldWard: $oldWard, '
      'newProvince: $newProvince, '
      'newDistrict: $newDistrict, '
      'newWard: $newWard)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchResultDto &&
        other.oldProvince == oldProvince &&
        other.oldDistrict == oldDistrict &&
        other.oldWard == oldWard &&
        other.newProvince == newProvince &&
        other.newDistrict == newDistrict &&
        other.newWard == newWard;
  }

  @override
  int get hashCode =>
      oldProvince.hashCode ^
      oldDistrict.hashCode ^
      oldWard.hashCode ^
      newProvince.hashCode ^
      newDistrict.hashCode ^
      newWard.hashCode;
}
