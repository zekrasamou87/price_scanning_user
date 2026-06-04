import 'package:get/get.dart';
import 'package:price_scannig_user_app/screens/category_type_selection_screen.dart';
import 'package:price_scannig_user_app/screens/date_city_selection_screen.dart';
import 'package:price_scannig_user_app/screens/product_prices_screen.dart';
import 'package:price_scannig_user_app/screens/section_selection_screen.dart';

class AppPages {
  static const INITIAL = '/user/start';

  static final routes = [
    GetPage(name: '/user/start', page: () => DateCitySelectionScreen()),
    GetPage(name: '/user/sections', page: () => SectionSelectionScreen()),
    GetPage(
      name: '/user/categories',
      page: () => CategoryTypeSelectionScreen(),
    ),
    GetPage(name: '/user/products', page: () => ProductPricesScreen()),
  ];
}
