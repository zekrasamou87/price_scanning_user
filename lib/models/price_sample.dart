import 'package:price_scannig_user_app/models/product.dart';
import 'package:price_scannig_user_app/models/vendor.dart';

class PriceSample {
  final int id;
  final int cityId;
  final int sectionId;
  final int categoryId;
  final int typeId;
  final DateTime sampleDate;
  final int? vendor1Id;
  final int? vendor2Id;
  final int? vendor3Id;
  final int submittedBy;
  final String status; // "draft" أو "submitted"
  final DateTime createdAt;
  final List<ProductPrice> productPrices;
  final List<Vendor> vendors;

  PriceSample({
    required this.id,
    required this.cityId,
    required this.sectionId,
    required this.categoryId,
    required this.typeId,
    required this.sampleDate,
    this.vendor1Id,
    this.vendor2Id,
    this.vendor3Id,
    required this.submittedBy,
    required this.status,
    required this.createdAt,
    this.productPrices = const [],
    this.vendors = const [],
  });

  factory PriceSample.fromJson(Map<String, dynamic> json) {
    return PriceSample(
      id: json['id'] ?? 0,
      cityId: json['city_id'] ?? 0,
      sectionId: json['section_id'] ?? 0,
      categoryId: json['category_id'] ?? 0,
      typeId: json['type_id'] ?? 0,
      sampleDate: DateTime.parse(json['sample_date']),
      vendor1Id: json['vendor1_id'],
      vendor2Id: json['vendor2_id'],
      vendor3Id: json['vendor3_id'],
      submittedBy: json['submitted_by'] ?? 0,
      status: json['status'] ?? 'draft',
      createdAt: DateTime.parse(json['created_at']),
      productPrices:
          (json['product_prices'] as List<dynamic>?)
              ?.map((e) => ProductPrice.fromJson(e))
              .toList() ??
          [],
      vendors:
          (json['vendors'] as List<dynamic>?)
              ?.map((e) => Vendor.fromJson(e))
              .toList() ??
          [],
    );
  }

  /// Get vendor by number (1,2,3)
  Vendor? getVendorByNumber(int number) {
    int? vendorId;
    if (number == 1) vendorId = vendor1Id;
    if (number == 2) vendorId = vendor2Id;
    if (number == 3) vendorId = vendor3Id;
    if (vendorId == null) return null;

    try {
      return vendors.firstWhere((v) => v.id == vendorId);
    } catch (_) {
      return null;
    }
  }
}

class ProductPrice {
  final int id;
  final int sampleId;
  final int productId;
  final int vendorNumber; // 1,2,3
  final double? priceMin;
  final double? priceMax;
  final DateTime createdAt;
  final Product? product;
  final Vendor? vendor;

  ProductPrice({
    required this.id,
    required this.sampleId,
    required this.productId,
    required this.vendorNumber,
    this.priceMin,
    this.priceMax,
    required this.createdAt,
    this.product,
    this.vendor,
  });

  factory ProductPrice.fromJson(Map<String, dynamic> json) {
    return ProductPrice(
      id: json['id'] ?? 0,
      sampleId: json['sample_id'] ?? 0,
      productId: json['product_id'] ?? 0,
      vendorNumber: json['vendor_number'] ?? 0,
      priceMin:
          (json['price_min'] != null) ? json['price_min'].toDouble() : null,
      priceMax:
          (json['price_max'] != null) ? json['price_max'].toDouble() : null,
      createdAt: DateTime.parse(json['created_at']),
      product:
          json['product'] != null ? Product.fromJson(json['product']) : null,
      vendor: json['vendor'] != null ? Vendor.fromJson(json['vendor']) : null,
    );
  }

  String get priceRange {
    if (priceMin == null && priceMax == null) return 'غير متوفر';
    if (priceMin == null) return '${priceMax!.toStringAsFixed(0)}';
    if (priceMax == null) return '${priceMin!.toStringAsFixed(0)}';
    return '${priceMin!.toStringAsFixed(0)} - ${priceMax!.toStringAsFixed(0)}';
  }

  double get averagePrice {
    if (priceMin == null && priceMax == null) return 0;
    if (priceMin == null) return priceMax!;
    if (priceMax == null) return priceMin!;
    return (priceMin! + priceMax!) / 2;
  }
}
