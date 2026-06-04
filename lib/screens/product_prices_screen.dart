import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:price_scannig_user_app/controllers/user_controller.dart';
import 'package:price_scannig_user_app/models/product.dart';
import 'package:price_scannig_user_app/models/vendor.dart';

class ProductPricesScreen extends StatefulWidget {
  @override
  State<ProductPricesScreen> createState() => _ProductPricesScreenState();
}

class _ProductPricesScreenState extends State<ProductPricesScreen>
    with SingleTickerProviderStateMixin {
  final UserController userController =
      Get.find<UserController>(); // تغيير الاسم
  late TabController _tabController;
  // 🟢 إضافة Controllers للبائعين لحل المشكلة
  final Map<String, TextEditingController> _vendorControllers = {};

  // Track if we've loaded existing data
  var _hasLoadedExistingData = false;

  // Controllers for price fields
  final Map<String, TextEditingController> _priceControllers = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadExistingData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    // Dispose all price controllers
    _priceControllers.forEach((key, controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _loadExistingData() async {
    try {
      // الانتظار حتى تنتهي المنتجات من التحميل أولاً
      await Future.delayed(Duration(milliseconds: 1000));

      print('🔍 جاري التحقق من وجود عينات سابقة...');

      // Check if there are existing samples
      final hasExisting = await userController.hasExistingPriceSamples();
      print('📊 هل توجد عينات سابقة: $hasExisting');

      if (hasExisting && mounted) {
        // Show dialog to ask user if they want to load existing data
        await _showLoadExistingDialog();
      }
    } catch (e) {
      print('💥 خطأ في التحقق من البيانات الموجودة: $e');
    }
  }

  Future<void> _showLoadExistingDialog() async {
    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('بيانات موجودة'),
            content: Text(
              'تم العثور على بيانات مسح سابقة لهذا اليوم. هل تريد تحميلها؟',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('بدء جديد'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await _loadExistingSamples();
                },
                child: Text('تحميل البيانات'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF667EEA),
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _loadExistingSamples() async {
    try {
      await userController.loadExistingPriceSamples();
      _hasLoadedExistingData = true;

      // تحديث جميع الحقول بعد تحميل البيانات
      _updateAllPriceFields();

      Get.snackbar(
        'نجاح',
        'تم تحميل البيانات السابقة',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في تحميل البيانات السابقة: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _updateAllPriceFields() {
    // تحديث جميع حقول الأسعار عند تحميل البيانات
    for (var product in userController.products) {
      for (int vendorNum = 1; vendorNum <= 3; vendorNum++) {
        final minPrice = userController.getProductPrice(
          product.id,
          vendorNum,
          'min',
        );
        final maxPrice = userController.getProductPrice(
          product.id,
          vendorNum,
          'max',
        );

        final minKey = '${product.id}_${vendorNum}_min';
        final maxKey = '${product.id}_${vendorNum}_max';

        if (_priceControllers.containsKey(minKey)) {
          _priceControllers[minKey]!.text = minPrice?.toString() ?? '';
        }
        if (_priceControllers.containsKey(maxKey)) {
          _priceControllers[maxKey]!.text = maxPrice?.toString() ?? '';
        }
      }
    }
    setState(() {}); // إعادة بناء الواجهة
  }

  TextEditingController _getPriceController(String key, String initialValue) {
    if (!_priceControllers.containsKey(key)) {
      // Create controller only ONCE
      _priceControllers[key] = TextEditingController(text: initialValue);
    }

    return _priceControllers[key]!;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'إدخال الأسعار',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),

          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white.withOpacity(0.7),
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'البائع ١'),
              Tab(text: 'البائع ٢'),
              Tab(text: 'البائع ٣'),
            ],
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF5F7FF), Color(0xFFE3E9FF)],
            ),
          ),
          child: Obx(() {
            if (userController.isLoadingProducts.value) {
              return _buildLoadingState();
            }

            if (userController.products.isEmpty) {
              return _buildEmptyState();
            }

            return TabBarView(
              children: [
                _buildVendorTab(1),
                _buildVendorTab(2),
                _buildVendorTab(3),
              ],
            );
          }),
        ),
        bottomNavigationBar: _buildSubmitButton(),
        //  floatingActionButton: _buildSubmitButton(),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.shopping_bag, color: Colors.white, size: 40),
          ),
          SizedBox(height: 20),
          Text(
            'جاري تحميل المواد...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D3748),
            ),
          ),
          SizedBox(height: 8),
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            'لا توجد مواد',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'لا توجد مواد في هذا النوع',
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorTab(int vendorNumber) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // معلومات البائع
          _buildVendorInfo(vendorNumber),
          SizedBox(height: 20),

          // قائمة المواد
          Column(
            mainAxisSize: MainAxisSize.min,
            children:
                userController.products
                    .map(
                      (product) => _buildProductPriceRow(product, vendorNumber),
                    )
                    .toList(),
          ),
          SizedBox(height: 80), // Space for FAB
        ],
      ),
    );
  }

  Widget _buildVendorInfo(int vendorNumber) {
    return Obx(() {
      final vendor =
          userController.sampleVendors.length >= vendorNumber
              ? userController.sampleVendors[vendorNumber - 1]
              : Vendor(id: vendorNumber, name: '', phone: '', address: '');

      return Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        shadowColor: Color(0xFF667EEA).withOpacity(0.3),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Color(0xFFF8FAFF)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.person, color: Colors.white, size: 22),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'معلومات البائع $vendorNumber',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                _buildVendorTextField(
                  controllerKey: 'vendor_${vendorNumber}_name',
                  label: 'اسم البائع',
                  hint: 'أدخل اسم البائع',
                  icon: Icons.badge,
                  initialValue: vendor.name,
                  onChanged:
                      (value) => _updateVendorInfo(vendorNumber, 'name', value),
                ),
                SizedBox(height: 12),
                _buildVendorTextField(
                  controllerKey: 'vendor_${vendorNumber}_phone',
                  label: 'رقم الهاتف',
                  hint: 'أدخل رقم الهاتف',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  initialValue: vendor.phone ?? '',
                  onChanged:
                      (value) =>
                          _updateVendorInfo(vendorNumber, 'phone', value),
                ),
                SizedBox(height: 12),
                _buildVendorTextField(
                  controllerKey: 'vendor_${vendorNumber}_address',
                  label: 'العنوان',
                  hint: 'أدخل عنوان البائع',
                  icon: Icons.location_on,
                  maxLines: 2,
                  initialValue: vendor.address ?? '',
                  onChanged:
                      (value) =>
                          _updateVendorInfo(vendorNumber, 'address', value),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  void _updateVendorInfo(int vendorNumber, String field, String value) {
    if (userController.vendors.length < vendorNumber) {
      for (int i = userController.vendors.length; i < vendorNumber; i++) {
        userController.vendors.add(
          Vendor(id: i + 1, name: '', phone: '', address: ''),
        );
      }
    }

    Vendor vendor = userController.vendors[vendorNumber - 1];
    switch (field) {
      case 'name':
        vendor.name = value;
        break;
      case 'phone':
        vendor.phone = value;
        break;
      case 'address':
        vendor.address = value;
        break;
    }

    userController.vendors[vendorNumber - 1] = vendor;
    userController.vendors.refresh();
  }

  Widget _buildVendorTextField({
    required String label,
    required String hint,
    required IconData icon,
    required Function(String) onChanged,
    required String controllerKey,
    String initialValue = '',
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    // نضمن أن كل بائع يملك Controller ثابت
    if (!_vendorControllers.containsKey(controllerKey)) {
      _vendorControllers[controllerKey] = TextEditingController(
        text: initialValue,
      );
    }

    final textController = _vendorControllers[controllerKey]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
          ),
          child: TextFormField(
            controller: textController,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
              prefixIcon: Icon(icon, color: Color(0xFF667EEA)),
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  // Widget _buildVendorTextField({
  //   required String label,
  //   required String hint,
  //   required IconData icon,
  //   required Function(String) onChanged,
  //   String initialValue = '',
  //   TextInputType keyboardType = TextInputType.text,
  //   int maxLines = 1,
  // }) {
  //   final textController = TextEditingController(text: initialValue);

  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     mainAxisSize: MainAxisSize.min,
  //     children: [
  //       Text(
  //         label,
  //         style: TextStyle(
  //           fontSize: 14,
  //           fontWeight: FontWeight.w600,
  //           color: Color(0xFF2D3748),
  //         ),
  //       ),
  //       SizedBox(height: 6),
  //       Container(
  //         decoration: BoxDecoration(
  //           color: Colors.white,
  //           borderRadius: BorderRadius.circular(12),
  //           border: Border.all(color: Colors.grey.withOpacity(0.3)),
  //           boxShadow: [
  //             BoxShadow(
  //               color: Colors.grey.withOpacity(0.1),
  //               blurRadius: 4,
  //               offset: Offset(0, 2),
  //             ),
  //           ],
  //         ),
  //         child: TextFormField(
  //           controller: textController,
  //           keyboardType: keyboardType,
  //           maxLines: maxLines,
  //           decoration: InputDecoration(
  //             hintText: hint,
  //             border: InputBorder.none,
  //             contentPadding: EdgeInsets.symmetric(
  //               horizontal: 16,
  //               vertical: 12,
  //             ),
  //             prefixIcon: Icon(icon, color: Color(0xFF667EEA), size: 20),
  //             hintStyle: TextStyle(color: Colors.grey[500]),
  //           ),
  //           onChanged: onChanged,
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildProductPriceRow(Product product, int vendorNumber) {
    return Obx(() {
      final minPrice = userController.getProductPrice(
        product.id,
        vendorNumber,
        'min',
      );
      final maxPrice = userController.getProductPrice(
        product.id,
        vendorNumber,
        'max',
      );

      final minKey = '${product.id}_${vendorNumber}_min';
      final maxKey = '${product.id}_${vendorNumber}_max';

      final minController = _getPriceController(
        minKey,
        minPrice?.toString() ?? '',
      );
      final maxController = _getPriceController(
        maxKey,
        maxPrice?.toString() ?? '',
      );

      return Card(
        elevation: 4,
        margin: EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        shadowColor: Color(0xFF667EEA).withOpacity(0.2),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Color(0xFFF8FAFF)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Color(0xFF667EEA).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.shopping_basket,
                        color: Color(0xFF667EEA),
                        size: 16,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        product.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Color(0xFF667EEA).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        product.unit,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF667EEA),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildPriceField(
                        'الحد الأدنى',
                        product.id,
                        vendorNumber,
                        'min',
                        controller: minController,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _buildPriceField(
                        'الحد الأقصى',
                        product.id,
                        vendorNumber,
                        'max',
                        controller: maxController,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildPriceField(
    String label,
    int productId,
    int vendorNumber,
    String priceType, {
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF667EEA),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter
                  .digitsOnly, // allows 7, 600, 75000 normally
            ],
            decoration: InputDecoration(
              hintText: 'أدخل السعر',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              suffixText: 'ل.س',
              suffixStyle: TextStyle(
                color: Color(0xFF667EEA),
                fontWeight: FontWeight.w600,
              ),
            ),
            onChanged: (value) {
              final price = value.isNotEmpty ? double.tryParse(value) : null;

              userController.setProductPrice(
                productId,
                vendorNumber,
                priceType,
                price,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Obx(
      () => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(
            margin: EdgeInsets.all(16),
            child: FloatingActionButton.extended(
              onPressed: userController.isLoading.value ? null : () {},
              icon:
                  userController.isLoading.value
                      ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                      : Icon(Icons.save_alt_rounded),
              label:
                  userController.isLoading.value
                      ? Text('جاري الحفظ...')
                      : Text('حفظ البيانات'),
              backgroundColor:
                  userController.isLoading.value
                      ? Colors.grey[400]
                      : Color(0xFF667EEA),
              foregroundColor: Colors.white,
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.all(16),
            child: FloatingActionButton.extended(
              onPressed:
                  userController.isLoading.value ? null : () => _submitData(),
              icon:
                  userController.isLoading.value
                      ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                      : Icon(Icons.send_and_archive_outlined),
              label:
                  userController.isLoading.value
                      ? Text('جاري الحفظ...')
                      : Text('إرسال البيانات'),
              backgroundColor:
                  userController.isLoading.value
                      ? Colors.grey[400]
                      : Color(0xFF667EEA),
              foregroundColor: Colors.white,
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitData() async {
    try {
      final success = await userController.submitPriceSample();
      if (success) {
        Get.snackbar(
          'نجاح',
          'تم حفظ البيانات بنجاح',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );

        Future.delayed(Duration(seconds: 2), () {
          Get.until((route) => Get.currentRoute == '/user/start');
          userController.clearAll();
        });
      }
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في حفظ البيانات: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 3),
      );
    }
  }
}
