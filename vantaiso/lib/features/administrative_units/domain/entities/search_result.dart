class SearchResult {
  final String? oldProvince;
  final String? oldDistrict;
  final String? oldWard;
  final String? newProvince;
  final String? newDistrict;
  final String? newWard;

  const SearchResult({
    this.oldProvince,
    this.oldDistrict,
    this.oldWard,
    this.newProvince,
    this.newDistrict,
    this.newWard,
  });

  @override
  String toString() =>
      'SearchResult('
      'oldProvince: $oldProvince, '
      'oldDistrict: $oldDistrict, '
      'oldWard: $oldWard, '
      'newProvince: $newProvince, '
      'newDistrict: $newDistrict, '
      'newWard: $newWard)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchResult &&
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
