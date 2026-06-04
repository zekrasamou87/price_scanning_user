import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';

class ApiService extends GetxService {
  //static const String baseUrl = 'http://10.0.2.2/price_survey/api/';
  // static const String baseUrl = 'http://192.168.1.6/price_survey/api/';
  static const String baseUrl = 'https://joudco.website/price_survey/api/';
  // For real device: use your computer IP like 'http://192.168.1.100/price_survey/api/'

  Future<dynamic> _handleRequest(Future<http.Response> request) async {
    try {
      final response = await request;

      if (response.statusCode == 200) {
        var data = json.decode(utf8.decode(response.bodyBytes));
        if (data['success'] == true) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Unknown error');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // GET requests
  Future<dynamic> get(String endpoint, {Map<String, dynamic>? params}) async {
    var uri = Uri.parse('$baseUrl?endpoint=$endpoint');
    if (params != null) {
      uri = uri.replace(queryParameters: {...uri.queryParameters, ...params});
    }

    print('API GET: ${uri.toString()}');
    return await _handleRequest(http.get(uri));
  }

  // POST requests
  Future<dynamic> post(String endpoint, Map<String, dynamic> data) async {
    var uri = Uri.parse('$baseUrl?endpoint=$endpoint');
    print('API POST: ${uri.toString()}');

    return await _handleRequest(
      http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      ),
    );
  }

  // Specific methods
  Future<List<dynamic>> getCategories() async {
    var result = await get('categories');
    return result['data'];
  }

  Future<List<dynamic>> getCities() async {
    var result = await get('cities');
    return result['data'];
  }

  Future<List<dynamic>> getSections(int cityId) async {
    var result = await get('sections', params: {'city_id': cityId.toString()});
    return result['data'];
  }

  Future<List<dynamic>> getTypes({int? categoryId}) async {
    if (categoryId != null) {
      var result = await get(
        'types',
        params: {'category_id': categoryId.toString()},
      );
      return result['data'];
    }
    var result = await get('types');
    return result['data'];
  }

  Future<List<dynamic>> getProducts({int? typeId}) async {
    try {
      print('🔄 Getting products from API...');
      print('🎯 Type ID parameter: $typeId');

      Map<String, dynamic>? params;
      if (typeId != null && typeId > 0) {
        params = {'type_id': typeId.toString()};
        print('📡 Fetching products for type ID: $typeId');
      } else {
        print('📡 Fetching all products');
      }

      var result = await get('products', params: params);
      print('✅ API Response received for products');
      print('🔢 Number of products: ${result['data']?.length}');

      if (result['data'] is List) {
        return result['data'];
      } else {
        print('❌ Data is not a list, returning empty list');
        return [];
      }
    } catch (e) {
      print('💥 Error in getProducts: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> getVendors() async {
    var result = await get('vendors');
    return result['data'];
  }

  // CRUD Operations
  Future<bool> createType(Map<String, dynamic> typeData) async {
    var result = await post('types', typeData);
    return result['success'];
  }

  Future<bool> updateType(Map<String, dynamic> typeData) async {
    var result = await post('types', {...typeData, '_method': 'PUT'});
    return result['success'];
  }

  Future<bool> deleteType(int id) async {
    var result = await post('types', {'id': id, '_method': 'DELETE'});
    return result['success'];
  }

  Future<bool> createProduct(Map<String, dynamic> productData) async {
    var result = await post('products', productData);
    return result['success'];
  }

  Future<bool> updateProduct(Map<String, dynamic> productData) async {
    var result = await post('products', {...productData, '_method': 'PUT'});
    return result['success'];
  }

  Future<bool> deleteProduct(int id) async {
    var result = await post('products', {'id': id, '_method': 'DELETE'});
    return result['success'];
  }

  Future<bool> createCategory(Map<String, dynamic> categoryData) async {
    var result = await post('categories', categoryData);
    return result['success'];
  }

  Future<bool> updateCategory(Map<String, dynamic> categoryData) async {
    var result = await post('categories', {...categoryData, '_method': 'PUT'});
    return result['success'];
  }

  Future<bool> deleteCategory(int id) async {
    var result = await post('categories', {'id': id, '_method': 'DELETE'});
    return result['success'];
  }

  // Cities CRUD
  Future<bool> createCity(Map<String, dynamic> cityData) async {
    var result = await post('cities', cityData);
    return result['success'];
  }

  Future<bool> updateCity(Map<String, dynamic> cityData) async {
    var result = await post('cities', {...cityData, '_method': 'PUT'});
    return result['success'];
  }

  Future<bool> deleteCity(int id) async {
    var result = await post('cities', {'id': id, '_method': 'DELETE'});
    return result['success'];
  }

  // Sections CRUD
  Future<bool> createSection(Map<String, dynamic> sectionData) async {
    var result = await post('sections', sectionData);
    return result['success'];
  }

  Future<bool> updateSection(Map<String, dynamic> sectionData) async {
    var result = await post('sections', {...sectionData, '_method': 'PUT'});
    return result['success'];
  }

  Future<bool> deleteSection(int id) async {
    var result = await post('sections', {'id': id, '_method': 'DELETE'});
    return result['success'];
  }

  Future<Map<String, dynamic>> createPriceSample(
    Map<String, dynamic> priceSampleData,
  ) async {
    try {
      print('🔄 Creating price sample...');
      print('📊 Price sample data: $priceSampleData');

      var result = await post('price-samples', priceSampleData);

      print('✅ Price sample created successfully');
      return result;
    } catch (e) {
      print('💥 Error creating price sample: $e');
      rethrow;
    }
  }

  // Add this method to your ApiService class
  Future<List<dynamic>> getPriceSamples({
    int? cityId,
    int? sectionId,
    int? categoryId,
    int? typeId,
    int? productId,
    int? vendorId,
    String? date,
    String? dateFrom,
    String? dateTo,
    String sortBy = "ps.created_at DESC",
  }) async {
    try {
      Map<String, String> params = {};
      if (cityId != null) params['city_id'] = cityId.toString();
      if (sectionId != null) params['section_id'] = sectionId.toString();
      if (categoryId != null) params['category_id'] = categoryId.toString();
      if (typeId != null) params['type_id'] = typeId.toString();
      if (productId != null) params['product_id'] = productId.toString();
      if (vendorId != null) params['vendor_id'] = vendorId.toString();
      if (date != null && date.isNotEmpty) params['date'] = date;
      if (dateFrom != null && dateFrom.isNotEmpty)
        params['date_from'] = dateFrom;
      if (dateTo != null && dateTo.isNotEmpty) params['date_to'] = dateTo;
      if (sortBy.isNotEmpty) params['sort_by'] = sortBy;

      print('🔍 Fetching price samples with filters: $params');

      var result = await get('price-samples', params: params);

      if (result['data'] is List) {
        print('✅ Price samples found: ${result['data'].length}');
        return result['data'];
      } else {
        print('⚠️ No price samples found or invalid data format');
        return [];
      }
    } catch (e) {
      print('💥 Error fetching price samples: $e');
      rethrow;
    }
  }

  // Add these additional methods to your ApiService class

  Future<Map<String, dynamic>> getPriceSampleById(int id) async {
    try {
      var result = await get('price-samples', params: {'id': id.toString()});
      return result['data'];
    } catch (e) {
      print('💥 Error fetching price sample by ID: $e');
      rethrow;
    }
  }

  Future<bool> deletePriceSample(int id) async {
    try {
      var result = await post('price-samples', {'id': id, '_method': 'DELETE'});
      return result['success'];
    } catch (e) {
      print('💥 Error deleting price sample: $e');
      rethrow;
    }
  }
}
