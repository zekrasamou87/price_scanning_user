import 'package:get/get.dart';
import '../models/city.dart';
import '../models/section.dart';
import '../models/category.dart';
import '../models/type.dart';
import '../models/product.dart';
import '../models/vendor.dart';
import '../services/api_service.dart';

class UserController extends GetxController {
  final ApiService _apiService = Get.put(ApiService());

  // القوائم
  var cities = <City>[].obs;
  var sections = <Section>[].obs;
  var categories = <Category>[].obs;
  var types = <MyType>[].obs;
  var products = <Product>[].obs;
  var vendors = <Vendor>[].obs;
  var sampleVendors = <Vendor>[].obs;

  // القيم المحددة
  var selectedDate = DateTime.now().obs;
  var selectedCity = Rxn<City>();
  var selectedSection = Rxn<Section>();
  var selectedCategory = Rxn<Category>();
  var selectedType = Rxn<MyType>();

  // أسعار المواد
  var productPrices = <int, Map<String, double?>>{}.obs;

  // حالات التحميل
  var isLoading = false.obs;
  var isLoadingSections = false.obs;
  var isLoadingTypes = false.obs;
  var isLoadingProducts = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    try {
      isLoading(true);
      await Future.wait([loadCities(), loadCategories(), loadVendors()]);
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل البيانات: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadCities() async {
    try {
      final data = await _apiService.getCities();
      cities.assignAll(data.map((json) => City.fromJson(json)).toList());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> loadSections(int cityId) async {
    try {
      isLoadingSections(true);
      final data = await _apiService.getSections(cityId);
      sections.assignAll(data.map((json) => Section.fromJson(json)).toList());
      selectedSection.value = null;
    } catch (e) {
      rethrow;
    } finally {
      isLoadingSections(false);
    }
  }

  Future<void> loadCategories() async {
    try {
      final data = await _apiService.getCategories();
      categories.assignAll(
        data.map((json) => Category.fromJson(json)).toList(),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> loadTypes(int categoryId) async {
    try {
      isLoadingTypes(true);
      final data = await _apiService.getTypes(categoryId: categoryId);
      types.assignAll(data.map((json) => MyType.fromJson(json)).toList());
      selectedType.value = null;
    } catch (e) {
      rethrow;
    } finally {
      isLoadingTypes(false);
    }
  }

  Future<void> loadProducts(int typeId) async {
    try {
      isLoadingProducts(true);
      print('🔄 جاري تحميل المنتجات للنوع: $typeId');

      final data = await _apiService.getProducts(typeId: typeId);
      print('📦 البيانات الخام للمنتجات: ${data.length} عنصر');

      products.assignAll(data.map((json) => Product.fromJson(json)).toList());

      print('✅ تم تحميل المنتجات: ${products.length} منتج');
      for (var product in products) {
        print('   - ${product.name} (ID: ${product.id})');
      }

      _initializeProductPrices();
    } catch (e) {
      print('💥 خطأ في تحميل المنتجات: $e');
      rethrow;
    } finally {
      isLoadingProducts(false);
    }
  }

  Future<void> loadVendors() async {
    try {
      final data = await _apiService.getVendors();
      vendors.assignAll(data.map((json) => Vendor.fromJson(json)).toList());
      print(vendors.length);
    } catch (e) {
      rethrow;
    }
  }

  void _initializeProductPrices() {
    productPrices.clear();
    for (var product in products) {
      productPrices[product.id] = {
        'vendor1_min': null,
        'vendor1_max': null,
        'vendor2_min': null,
        'vendor2_max': null,
        'vendor3_min': null,
        'vendor3_max': null,
      };
    }
    print('💰 تم تهيئة أسعار ${productPrices.length} منتج');
  }

  // أضف إلى UserController
  String? getProductPriceAsString(
    int productId,
    int vendorNumber,
    String priceType,
  ) {
    final price = getProductPrice(productId, vendorNumber, priceType);
    return price != null ? price.toString() : '';
  }

  void setProductPrice(
    int productId,
    int vendorNumber,
    String priceType,
    double? value,
  ) {
    if (productPrices[productId] != null) {
      productPrices[productId]!['vendor${vendorNumber}_$priceType'] = value;
      productPrices.refresh(); // مهم: تحديث الـ observable
    }
  }

  double? getProductPrice(int productId, int vendorNumber, String priceType) {
    return productPrices[productId]?['vendor${vendorNumber}_$priceType'];
  }

  void onCityChanged(City? city) {
    selectedCity.value = city;
    selectedSection.value = null;
    sections.clear();
    if (city != null) loadSections(city.id);
  }

  void onCategoryChanged(Category? category) {
    selectedCategory.value = category;
    selectedType.value = null;
    types.clear();
    products.clear();
    productPrices.clear();
    if (category != null) loadTypes(category.id);
  }

  void onTypeChanged(MyType? type) {
    selectedType.value = type;
    products.clear();
    productPrices.clear();
    if (type != null) loadProducts(type.id);
  }

  Future<bool> submitPriceSample() async {
    try {
      if (selectedCity.value == null ||
          selectedSection.value == null ||
          selectedCategory.value == null ||
          selectedType.value == null) {
        throw Exception('يرجى اختيار جميع الحقول المطلوبة');
      }

      final priceSampleData = {
        'city_id': selectedCity.value!.id,
        'section_id': selectedSection.value!.id,
        'category_id': selectedCategory.value!.id,
        'type_id': selectedType.value!.id,
        'sample_date': selectedDate.value.toIso8601String().split('T')[0],
        'vendor1_id': vendors.isNotEmpty ? vendors[0].id : null,
        'vendor2_id': vendors.length > 1 ? vendors[1].id : null,
        'vendor3_id': vendors.length > 2 ? vendors[2].id : null,
        'vendor1_name': vendors.isNotEmpty ? vendors[0].name : null,
        'vendor2_name': vendors.length > 1 ? vendors[1].name : null,
        'vendor3_name': vendors.length > 2 ? vendors[2].name : null,
        'vendor1_phone': vendors.isNotEmpty ? vendors[0].phone : null,
        'vendor2_phone': vendors.length > 1 ? vendors[1].phone : null,
        'vendor3_phone': vendors.length > 2 ? vendors[2].phone : null,
        'vendor1_address': vendors.isNotEmpty ? vendors[0].address : null,
        'vendor2_address': vendors.length > 1 ? vendors[1].address : null,
        'vendor3_address': vendors.length > 2 ? vendors[2].address : null,
        'product_prices': _prepareProductPricesData(),
      };

      await _apiService.createPriceSample(priceSampleData);
      return true;
    } catch (e) {
      rethrow;
    }
  }

  List<Map<String, dynamic>> _prepareProductPricesData() {
    final List<Map<String, dynamic>> pricesData = [];

    for (var product in products) {
      final prices = productPrices[product.id];
      if (prices != null) {
        for (int vendorNum = 1; vendorNum <= 3; vendorNum++) {
          if (prices['vendor${vendorNum}_min'] != null ||
              prices['vendor${vendorNum}_max'] != null) {
            pricesData.add({
              'product_id': product.id,
              'vendor_number': vendorNum,
              'price_min': prices['vendor${vendorNum}_min'],
              'price_max': prices['vendor${vendorNum}_max'],
            });
          }
        }
      }
    }

    return pricesData;
  }

  void clearAll() {
    selectedDate.value = DateTime.now();
    selectedCity.value = null;
    selectedSection.value = null;
    selectedCategory.value = null;
    selectedType.value = null;
    sections.clear();
    types.clear();
    products.clear();
    productPrices.clear();
  }

  bool get canProceedToProducts {
    return selectedCity.value != null &&
        selectedSection.value != null &&
        selectedCategory.value != null &&
        selectedType.value != null;
  }

  // ========== الطرق الجديدة لتحميل العينات السابقة ==========

  Future<void> loadExistingPriceSamples() async {
    try {
      isLoading(true);
      print('🔄 جاري البحث عن عينات أسعار سابقة...');

      final samples = await _apiService.getPriceSamples(
        cityId: selectedCity.value?.id,
        sectionId: selectedSection.value?.id,
        categoryId: selectedCategory.value?.id,
        typeId: selectedType.value?.id,
        date: selectedDate.value.toIso8601String().split('T')[0],
      );

      print('📊 عدد العينات الموجودة: ${samples.length}');

      if (samples.isNotEmpty) {
        // تحميل أحدث عينة
        await _loadSampleIntoForm(samples.first);
      } else {
        print('ℹ️ لا توجد عينات سابقة');
      }
    } catch (e) {
      print('💥 خطأ في تحميل العينات السابقة: $e');
    } finally {
      isLoading(false);
    }
  }

  // تحميل عينة محددة في النموذج
  Future<void> _loadSampleIntoForm(Map<String, dynamic> sampleData) async {
    try {
      print('📥 جاري تحميل بيانات العينة في النموذج...');

      // طباعة هيكل العينة للتحقق
      _printSampleStructure(sampleData);

      // تحميل البائعين أولاً
      await _loadVendorsFromSample(sampleData);

      // ثم تحميل الأسعار
      await _loadProductPricesFromSample(sampleData);

      print('✅ تم تحميل العينة بنجاح في النموذج');
    } catch (e) {
      print('💥 خطأ في تحميل العينة: $e');
    }
  }

  // طباعة هيكل العينة للتحقق
  void _printSampleStructure(Map<String, dynamic> sampleData) {
    print('🔍 هيكل العينة المستلمة:');
    print('🏙️ المدينة: ${sampleData['city_id']}');
    print('📍 القسم: ${sampleData['section_id']}');
    print('📁 التصنيف: ${sampleData['category_id']}');
    print('🔧 النوع: ${sampleData['type_id']}');
    print('👥 البائع 1: ${sampleData['vendor1_id']}');
    print('👥 البائع 2: ${sampleData['vendor2_id']}');
    print('👥 البائع 3: ${sampleData['vendor3_id']}');

    // التحقق من أسماء البائعين
    print('🏪 أسماء البائعين:');
    print('   - البائع 1: ${sampleData['vendor1_name']}');
    print('   - البائع 2: ${sampleData['vendor2_name']}');
    print('   - البائع 3: ${sampleData['vendor3_name']}');

    // التحقق من أسعار المنتجات
    if (sampleData.containsKey('product_prices')) {
      final prices = sampleData['product_prices'];
      print('💰 عدد أسعار المنتجات: ${prices is List ? prices.length : 0}');

      if (prices is List && prices.isNotEmpty) {
        print('📊 أول 3 أسعار منتج:');
        for (int i = 0; i < (prices.length < 3 ? prices.length : 3); i++) {
          final price = prices[i];
          print(
            '   ${i + 1}. المنتج: ${price['product_id']}, البائع: ${price['vendor_number']}, الأدنى: ${price['price_min']}, الأقصى: ${price['price_max']}',
          );
        }
      }
    }
  }

  // تحميل البائعين من العينة
  Future<void> _loadVendorsFromSample(Map<String, dynamic> sampleData) async {
    print('👥 جاري تحميل بيانات البائعين...');

    // مسح البائعين الحاليين
    loadVendors();
    sampleVendors.clear();

    int vendor1Id = sampleData['vendor1_id'];
    int vendor2Id = sampleData['vendor2_id'];
    int vendor3Id = sampleData['vendor3_id'];

    Vendor? v1 = vendors.firstWhereOrNull((v) => v.id == vendor1Id);
    Vendor? v2 = vendors.firstWhereOrNull((v) => v.id == vendor2Id);
    Vendor? v3 = vendors.firstWhereOrNull((v) => v.id == vendor3Id);

    if (v1 != null) sampleVendors.add(v1);
    if (v2 != null) sampleVendors.add(v2);
    if (v3 != null) sampleVendors.add(v3);

    print("✅ تم تحديد ${sampleVendors.length} بائع من العينة");
    update();
  }

  // تحميل أسعار المنتجات من العينة
  Future<void> _loadProductPricesFromSample(
    Map<String, dynamic> sampleData,
  ) async {
    print('💰 جاري تحميل أسعار المنتجات...');

    // مسح الأسعار الحالية
    productPrices.clear();

    // تهيئة هيكل الأسعار للمنتجات الحالية
    for (var product in products) {
      productPrices[product.id] = {
        'vendor1_min': null,
        'vendor1_max': null,
        'vendor2_min': null,
        'vendor2_max': null,
        'vendor3_min': null,
        'vendor3_max': null,
      };
    }
    print('📦 تم تهيئة الأسعار لـ ${productPrices.length} منتج');

    // ملء البيانات من العينة
    int loadedPrices = 0;
    if (sampleData.containsKey('product_prices') &&
        sampleData['product_prices'] is List) {
      final productPricesList = sampleData['product_prices'] as List;

      for (var priceData in productPricesList) {
        final productId = priceData['product_id'];
        final vendorNumber = priceData['vendor_number'];
        final priceMin =
            priceData['price_min'] != null
                ? double.tryParse(priceData['price_min'].toString())
                : null;
        final priceMax =
            priceData['price_max'] != null
                ? double.tryParse(priceData['price_max'].toString())
                : null;

        if (productPrices[productId] != null) {
          final vendorKey = 'vendor$vendorNumber';
          productPrices[productId]!['${vendorKey}_min'] = priceMin;
          productPrices[productId]!['${vendorKey}_max'] = priceMax;
          loadedPrices++;

          print(
            '💵 تم تحميل السعر للمنتج $productId, البائع $vendorNumber: $priceMin-$priceMax',
          );
        } else {
          print(
            '⚠️ معرف المنتج $productId غير موجود في قائمة المنتجات الحالية',
          );
        }
      }
    }

    productPrices.refresh(); // مهم: تحديث الـ observable
    print('💰 تم تحميل $loadedPrices سعر منتج');
    print('📊 الحالة النهائية لأسعار المنتجات: $productPrices');
  }

  // التحقق من وجود عينات سابقة
  Future<bool> hasExistingPriceSamples() async {
    try {
      final samples = await _apiService.getPriceSamples(
        cityId: selectedCity.value?.id,
        sectionId: selectedSection.value?.id,
        categoryId: selectedCategory.value?.id,
        typeId: selectedType.value?.id,
        date: selectedDate.value.toIso8601String().split('T')[0],
      );
      return samples.isNotEmpty;
    } catch (e) {
      print('💥 خطأ في التحقق من العينات السابقة: $e');
      return false;
    }
  }
}
