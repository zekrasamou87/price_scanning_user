import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:price_scannig_user_app/controllers/user_controller.dart';

class CategoryTypeSelectionScreen extends StatelessWidget {
  final UserController controller = Get.find<UserController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: const Text(
          'اختر الفئة والنوع',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF5F7FF), Color(0xFFA9B5DF)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              children: [
                _buildLocationInfo(),
                const SizedBox(height: 20),

                // MAIN SCROLL AREA
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        _buildCategorySelection(),
                        const SizedBox(height: 16),
                        _buildTypeSelection(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- LOCATION HEADER ----------------
  Widget _buildLocationInfo() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFF8FAFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
            ),
            child: const Icon(Icons.location_on, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${controller.selectedCity.value?.name ?? ""} - ${controller.selectedSection.value?.name ?? ""}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'اختر الفئة والنوع للمتابعة',
                  style: TextStyle(fontSize: 13, color: Color(0xFF667EEA)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- CATEGORY SECTION ----------------
  Widget _buildCategorySelection() {
    return _buildCard(
      icon: Icons.category,
      title: 'اختر الفئة',
      count: controller.categories.length,
      child: Obx(() {
        if (controller.categories.isEmpty) {
          return _buildEmptyState('فئات', Icons.category_outlined);
        }
        return _buildCategoriesList();
      }),
    );
  }

  Widget _buildCategoriesList() {
    return Column(
      children:
          controller.categories.map((category) {
            final isSelected =
                controller.selectedCategory.value?.id == category.id;

            return _buildSelectableItem(
              label: category.name,
              icon: Icons.category,
              isSelected: isSelected,
              onTap: () {
                final isCurrentlySelected =
                    controller.selectedCategory.value?.id == category.id;

                controller.onCategoryChanged(
                  isCurrentlySelected ? null : category,
                );

                if (!isCurrentlySelected &&
                    controller.selectedType.value != null) {
                  _navigateToProducts();
                }
              },
            );
          }).toList(),
    );
  }

  // ---------------- TYPE SECTION ----------------
  Widget _buildTypeSelection() {
    return Obx(() {
      if (controller.selectedCategory.value == null) return const SizedBox();

      return _buildCard(
        icon: Icons.style,
        title: 'اختر النوع',
        count: controller.types.length,
        isLoading: controller.isLoadingTypes.value,
        child:
            controller.isLoadingTypes.value
                ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(Color(0xFF667EEA)),
                    ),
                  ),
                )
                : controller.types.isEmpty
                ? _buildEmptyState('أنواع', Icons.style_outlined)
                : _buildTypesList(),
      );
    });
  }

  Widget _buildTypesList() {
    return Column(
      children:
          controller.types.map((type) {
            final isSelected = controller.selectedType.value?.id == type.id;

            return _buildSelectableItem(
              label: type.name,
              icon: Icons.style,
              isSelected: isSelected,
              // isSelected: false,
              onTap: () {
                final isCurrentlySelected =
                    controller.selectedType.value?.id == type.id;

                controller.onTypeChanged(isCurrentlySelected ? null : type);

                if (!isCurrentlySelected &&
                    controller.selectedCategory.value != null) {
                  _navigateToProducts();
                }
              },
            );
          }).toList(),
    );
  }

  // ---------------- REUSABLE CARD ----------------
  Widget _buildCard({
    required IconData icon,
    required String title,
    required int count,
    bool isLoading = false,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFF8FAFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF667EEA).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: const Color(0xFF667EEA), size: 18),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
              const Spacer(),
              if (isLoading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Color(0xFF667EEA)),
                  ),
                )
              else if (count > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF667EEA).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Color(0xFF667EEA),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  // ---------------- SELECTABLE ITEM ----------------
  Widget _buildSelectableItem({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? const Color(0xFF667EEA) : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
        color:
            isSelected
                ? const Color(0xFF667EEA).withOpacity(0.12)
                : Colors.white,
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor:
              isSelected ? const Color(0xFF667EEA) : Colors.grey.shade200,
          child: Icon(
            icon,
            color: isSelected ? Colors.white : Colors.grey.shade600,
            size: 18,
          ),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color:
                isSelected ? const Color(0xFF667EEA) : const Color(0xFF2D3748),
          ),
        ),
        trailing: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child:
              isSelected
                  ? const Icon(
                    Icons.check_circle,
                    color: Color(0xFF667EEA),
                    size: 20,
                  )
                  : const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.grey,
                    size: 14,
                  ),
        ),
      ),
    );
  }

  // ---------------- EMPTY STATE ----------------
  Widget _buildEmptyState(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(icon, size: 40, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text(
            'لا توجد $title',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // ---------------- NAVIGATION ----------------
  void _navigateToProducts() {
    Future.delayed(const Duration(milliseconds: 250), () {
      if (controller.selectedCategory.value != null &&
          controller.selectedType.value != null) {
        Get.toNamed('/user/products');
      }
    });
  }
}
