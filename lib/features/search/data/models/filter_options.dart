class FilterOptions {
  final double? minPrice;
  final double? maxPrice;
  final List<String>? tags;
  final String? sortBy;
  final String? sortOrder;
  final bool? isAvailable;
  final String? targetAgeGroup;
  final String? targetGender;

  const FilterOptions({
    this.minPrice,
    this.maxPrice,
    this.tags,
    this.sortBy,
    this.sortOrder,
    this.isAvailable,
    this.targetAgeGroup,
    this.targetGender,
  });

  static const Object _keep = Object();

  /// Pass `null` explicitly to clear a field (e.g. `targetGender: null`);
  /// leave it out to keep the current value.
  FilterOptions copyWith({
    Object? minPrice = _keep,
    Object? maxPrice = _keep,
    Object? tags = _keep,
    Object? sortBy = _keep,
    Object? sortOrder = _keep,
    Object? isAvailable = _keep,
    Object? targetAgeGroup = _keep,
    Object? targetGender = _keep,
  }) {
    return FilterOptions(
      minPrice: identical(minPrice, _keep) ? this.minPrice : minPrice as double?,
      maxPrice: identical(maxPrice, _keep) ? this.maxPrice : maxPrice as double?,
      tags: identical(tags, _keep) ? this.tags : tags as List<String>?,
      sortBy: identical(sortBy, _keep) ? this.sortBy : sortBy as String?,
      sortOrder:
          identical(sortOrder, _keep) ? this.sortOrder : sortOrder as String?,
      isAvailable:
          identical(isAvailable, _keep) ? this.isAvailable : isAvailable as bool?,
      targetAgeGroup: identical(targetAgeGroup, _keep)
          ? this.targetAgeGroup
          : targetAgeGroup as String?,
      targetGender: identical(targetGender, _keep)
          ? this.targetGender
          : targetGender as String?,
    );
  }

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};

    if (minPrice != null) params['minPrice'] = minPrice;
    if (maxPrice != null) params['maxPrice'] = maxPrice;
    // `tags` holds the selected categories (canonical keys).
    if (tags != null && tags!.isNotEmpty) params['category'] = tags!.join(',');
    if (sortBy != null) params['sortBy'] = sortBy;
    if (sortOrder != null) params['sortOrder'] = sortOrder;
    if (isAvailable != null) params['isAvailable'] = isAvailable;
    if (targetAgeGroup != null) params['targetAgeGroup'] = targetAgeGroup;
    if (targetGender != null) params['targetGender'] = targetGender;

    return params;
  }

  bool get hasActiveFilters {
    return minPrice != null ||
        maxPrice != null ||
        (tags != null && tags!.isNotEmpty) ||
        sortBy != null ||
        sortOrder != null ||
        isAvailable != null ||
        targetAgeGroup != null ||
        targetGender != null;
  }

  FilterOptions clear() {
    return const FilterOptions();
  }

  @override
  String toString() {
    return 'FilterOptions(minPrice: $minPrice, maxPrice: $maxPrice, tags: $tags, sortBy: $sortBy, sortOrder: $sortOrder, isAvailable: $isAvailable, targetAgeGroup: $targetAgeGroup, targetGender: $targetGender)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is FilterOptions &&
        other.minPrice == minPrice &&
        other.maxPrice == maxPrice &&
        _sameList(other.tags, tags) &&
        other.sortBy == sortBy &&
        other.sortOrder == sortOrder &&
        other.isAvailable == isAvailable &&
        other.targetAgeGroup == targetAgeGroup &&
        other.targetGender == targetGender;
  }

  @override
  int get hashCode {
    return minPrice.hashCode ^
        maxPrice.hashCode ^
        Object.hashAll(tags ?? const []) ^
        sortBy.hashCode ^
        sortOrder.hashCode ^
        isAvailable.hashCode ^
        targetAgeGroup.hashCode ^
        targetGender.hashCode;
  }
}

bool _sameList(List<String>? a, List<String>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

// Predefined sort options
class SortOptions {
  static const String priceAsc = 'basePrice';
  static const String priceDesc = 'basePrice';
  static const String titleAsc = 'title';
  static const String titleDesc = 'title';
  static const String newest = 'createdAt';
  static const String oldest = 'createdAt';
  static const String prepTimeAsc = 'prepTimeMinutes';
  static const String prepTimeDesc = 'prepTimeMinutes';

  static const Map<String, String> sortLabels = {
    'basePrice': 'Price',
    'title': 'Name',
    'createdAt': 'Date',
    'prepTimeMinutes': 'Prep Time',
  };

  static const Map<String, String> orderLabels = {
    'asc': 'Low to High',
    'desc': 'High to Low',
  };
}
