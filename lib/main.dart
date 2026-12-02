
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const String adminPassword = '5288762977a';
const String whatsappNumber = '967730772670';
const String instagramUrl = 'https://www.instagram.com/Lamst_fn77/';
const String facebookUrl = 'https://www.facebook.com/share/19nUheRGzq/';

const Color cream = Color(0xFFF7F3EB);
const Color beige = Color(0xFFE8DDCC);
const Color gold = Color(0xFFB69A65);
const Color charcoal = Color(0xFF252525);
const Color olive = Color(0xFF72745B);
const Color whatsappGreen = Color(0xFF258D55);

String newId() => DateTime.now().microsecondsSinceEpoch.toString();

Future<void> openWhatsApp(String message) async {
  final uri = Uri.parse(
    'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(message)}',
  );

  try {
    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened) debugPrint('تعذر فتح واتساب');
  } catch (e) {
    debugPrint('WhatsApp error: $e');
  }
}

Future<void> openExternal(String url) async {
  try {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) debugPrint('تعذر فتح الرابط');
  } catch (e) {
    debugPrint('Link error: $e');
  }
}

Future<String> saveImage(String path) async {
  final directory = await getApplicationDocumentsDirectory();
  final folder = Directory('${directory.path}/lamset_fan_images');

  if (!await folder.exists()) {
    await folder.create(recursive: true);
  }

  final extension = path.contains('.')
      ? path.substring(path.lastIndexOf('.'))
      : '.jpg';

  final file = File(
    '${folder.path}/${DateTime.now().microsecondsSinceEpoch}$extension',
  );

  await File(path).copy(file.path);
  return file.path;
}

// الأقسام
class ProductCategory {
  String id;
  String name;
  String imagePath;
  int code;
  int nextNumber;

  ProductCategory({
    required this.id,
    required this.name,
    this.imagePath = '',
    required this.code,
    this.nextNumber = 1,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'imagePath': imagePath,
    'code': code,
    'nextNumber': nextNumber,
  };

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: json['id']?.toString() ?? newId(),
      name: json['name'] ?? '',
      imagePath: json['imagePath'] ?? '',
      code: int.tryParse('${json['code']}') ?? 1,
      nextNumber: int.tryParse('${json['nextNumber']}') ?? 1,
    );
  }
}

// المنتجات
class Product {
  String id;
  String name;
  String description;
  String categoryId;
  String imagePath;
  int productNumber;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.imagePath,
    required this.productNumber,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'categoryId': categoryId,
    'imagePath': imagePath,
    'productNumber': productNumber,
  };

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? newId(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      categoryId: json['categoryId'] ?? '',
      imagePath: json['imagePath'] ?? '',
      productNumber: int.tryParse('${json['productNumber']}') ?? 0,
    );
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LamsetFanApp());
}

class LamsetFanApp extends StatelessWidget {
  const LamsetFanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'لمسة فن',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: gold),
        fontFamily: 'Cairo',
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: charcoal,
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<ProductCategory> categories = [];
  List<Product> products = [];

  int currentTab = 0;
  String selectedCategoryId = '';
  bool isAdmin = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final categoryData = prefs.getString('lamset_fan_categories');
    final productData = prefs.getString('lamset_fan_products');

    if (categoryData != null) {
      categories = (jsonDecode(categoryData) as List)
          .map((e) => ProductCategory.fromJson(e))
          .toList();
    } else {
      categories = [
        ProductCategory(id: '1', name: 'غرف النوم', code: 1),
        ProductCategory(id: '2', name: 'الدواليب', code: 2),
        ProductCategory(id: '3', name: 'الطاولات', code: 3),
        ProductCategory(id: '4', name: 'التسريحات', code: 4),
        ProductCategory(id: '5', name: 'الديكورات', code: 5),
        ProductCategory(id: '6', name: 'كوش المناسبات', code: 6),
        ProductCategory(id: '7', name: 'الحديد والخشب', code: 7),
      ];
    }

    if (productData != null) {
      products = (jsonDecode(productData) as List)
          .map((e) => Product.fromJson(e))
          .toList();
    }

    // استعادة العدادات حتى لا تتكرر أرقام المنتجات المحذوفة
    for (final category in categories) {
      final numbers = products
          .where((p) => p.categoryId == category.id)
          .map((p) => p.productNumber)
          .where((n) => n >= category.code * 100 + 1)
          .toList();

      if (numbers.isNotEmpty) {
        final largest = numbers.reduce((a, b) => a > b ? a : b);
        final next = largest - category.code * 100 + 1;
        if (category.nextNumber < next) {
          category.nextNumber = next;
        }
      }
    }

    await saveData();

    if (mounted) setState(() => loading = false);
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'lamset_fan_categories',
      jsonEncode(categories.map((e) => e.toJson()).toList()),
    );

    await prefs.setString(
      'lamset_fan_products',
      jsonEncode(products.map((e) => e.toJson()).toList()),
    );
  }

  ProductCategory? getCategory(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  String categoryName(String id) {
    return getCategory(id)?.name ?? 'غير محدد';
  }

  int allocateNumber(ProductCategory category) {
    final number = category.code * 100 + category.nextNumber;
    category.nextNumber++;
    return number;
  }

  Future<bool> confirmDelete(String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('حذف'),
              ),
            ],
          ),
        ) ??
        false;
  }

  // دخول المدير
  Future<void> loginAdmin() async {
    final controller = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مدير التطبيق'),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'كلمة المرور',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx, controller.text == adminPassword);
            },
            child: const Text('دخول'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (result == true) {
      setState(() => isAdmin = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم دخول المدير')),
      );
    } else if (result == false && controller.text.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('كلمة المرور غير صحيحة')),
      );
    }

    controller.dispose();
  }

  // إضافة وتعديل الأقسام
  Future<void> editCategory({ProductCategory? category}) async {
    if (!isAdmin) return;

    final nameController = TextEditingController(
      text: category?.name ?? '',
    );

    String imagePath = category?.imagePath ?? '';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: Text(category == null ? 'إضافة قسم' : 'تعديل القسم'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'اسم القسم',
                  ),
                ),
                const SizedBox(height: 12),
                if (imagePath.isNotEmpty && File(imagePath).existsSync())
                  Image.file(File(imagePath), height: 110),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 85,
                    );
                    if (picked != null) {
                      imagePath = await saveImage(picked.path);
                      refresh(() {});
                    }
                  },
                  icon: const Icon(Icons.image),
                  label: const Text('اختيار صورة القسم'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  Navigator.pop(ctx, true);
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );

    if (result == true && mounted) {
      setState(() {
        if (category == null) {
          final usedCodes = categories.map((e) => e.code).toSet();
          int code = 1;
          while (usedCodes.contains(code)) {
            code++;
          }

          categories.add(ProductCategory(
            id: newId(),
            name: nameController.text.trim(),
            imagePath: imagePath,
            code: code,
          ));
        } else {
          category.name = nameController.text.trim();
          category.imagePath = imagePath;
        }
      });

      await saveData();
    }

    nameController.dispose();
  }

  Future<void> deleteCategory(ProductCategory category) async {
    if (!isAdmin) return;

    if (products.any((p) => p.categoryId == category.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا يمكن حذف قسم يحتوي على منتجات'),
        ),
      );
      return;
    }

    if (!await confirmDelete('هل تريد حذف القسم؟')) return;

    setState(() => categories.removeWhere((e) => e.id == category.id));
    await saveData();
  }

  Future<void> manageCategories() async {
    if (!isAdmin) return;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: const Text('إدارة الأقسام'),
          content: SizedBox(
            width: double.maxFinite,
            height: 350,
            child: Column(
              children: [
                FilledButton.icon(
                  onPressed: () async {
                    await editCategory();
                    refresh(() {});
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة قسم'),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: categories.length,
                    itemBuilder: (ctx, index) {
                      final category = categories[index];

                      return ListTile(
                        title: Text(category.name),
                        subtitle: Text('رمز القسم: ${category.code}'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              await editCategory(category: category);
                            } else {
                              await deleteCategory(category);
                            }
                            refresh(() {});
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('تعديل'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('حذف'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إغلاق'),
            ),
          ],
        ),
      ),
    );

    if (mounted) setState(() {});
  }

  // إضافة وتعديل المنتجات
  Future<void> editProduct({Product? product}) async {
    if (!isAdmin) return;

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف قسماً أولاً')),
      );
      return;
    }

    final result = await showDialog<Product>(
      context: context,
      builder: (_) => ProductFormDialog(
        categories: categories,
        product: product,
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (product == null) {
        final category = getCategory(result.categoryId);
        if (category != null) {
          result.productNumber = allocateNumber(category);
          products.add(result);
        }
      } else {
        final index = products.indexWhere((p) => p.id == product.id);
        if (index != -1) {
          result.productNumber = product.productNumber;
          products[index] = result;
        }
      }
    });

    await saveData();
  }

  Future<void> deleteProduct(Product product) async {
    if (!isAdmin) return;
    if (!await confirmDelete('هل تريد حذف المنتج؟')) return;

    setState(() {
      products.removeWhere((p) => p.id == product.id);
    });

    // لا نعيد استخدام رقم المنتج المحذوف
    await saveData();
  }

  // تكبير الصورة
  void showProductImage(Product product) {
    if (product.imagePath.isEmpty ||
        !File(product.imagePath).existsSync()) {
      return;
    }

    showDialog(
      context: context,
      barrierColor: Colors.black,
      builder: (_) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 0.7,
                maxScale: 5,
                child: Center(
                  child: Image.file(
                    File(product.imagePath),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 35,
              right: 15,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
            Positioned(
              bottom: 25,
              left: 10,
              right: 10,
              child: Text(
                '${product.name} - ${product.productNumber}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: currentTab,
          children: [
            homePage(),
            productsPage(),
            contactPage(),
          ],
        ),
      ),
      floatingActionButton: currentTab == 1 && isAdmin
          ? FloatingActionButton(
              backgroundColor: gold,
              foregroundColor: Colors.white,
              onPressed: () => editProduct(),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        height: 75,
        backgroundColor: beige,
        indicatorColor: gold.withOpacity(0.25),
        selectedIndex: currentTab,
        onDestinationSelected: (index) {
          setState(() {
            currentTab = index;
            if (index != 1) selectedCategoryId = '';
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'المنتجات',
          ),
          NavigationDestination(
            icon: Icon(Icons.contact_page_outlined),
            selectedIcon: Icon(Icons.contact_page),
            label: 'تواصل معنا',
          ),
        ],
      ),
    );
  }

  // الصفحة الرئيسية
  Widget homePage() {
    final featured = products.take(6).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: [
        Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                border: Border.all(color: gold, width: 2),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  'LF',
                  style: TextStyle(
                    color: gold,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'لمسة فن',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: charcoal,
                    ),
                  ),
                  Text(
                    'للحديد والخشب والديكورات',
                    style: TextStyle(color: olive, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),

        // البانر الرئيسي
        Container(
          height: 205,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: charcoal,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'لمسة فن',
                style: TextStyle(
                  color: gold,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'نصنع الجمال .. ونصمم التفاصيل',
                style: TextStyle(color: Colors.white, fontSize: 17),
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: gold),
                ),
                onPressed: () => setState(() => currentTab = 1),
                child: const Text('اكتشف منتجاتنا'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'أقسام المنتجات',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (isAdmin)
              TextButton(
                onPressed: manageCategories,
                child: const Text('إدارة الأقسام'),
              ),
          ],
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 118,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedCategoryId = category.id;
                    currentTab = 1;
                  });
                },
                child: Container(
                  width: 115,
                  margin: const EdgeInsets.only(left: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: beige),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.category_outlined,
                        size: 32,
                        color: olive,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 28),
        const Text(
          'منتجاتنا المميزة',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        if (featured.isEmpty)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(child: Text('ستظهر منتجاتنا هنا قريباً')),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: featured.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.70,
            ),
            itemBuilder: (context, index) =>
                productCard(featured[index]),
          ),
      ],
    );
  }

  // صفحة المنتجات
  Widget productsPage() {
    final list = selectedCategoryId.isEmpty
        ? products
        : products
            .where((p) => p.categoryId == selectedCategoryId)
            .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text(
                'لمسة فن',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 55,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              categoryChip('الكل', ''),
              ...categories.map(
                (c) => categoryChip(c.name, c.id),
              ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(
                  child: Text('لا توجد منتجات في هذا القسم حالياً'),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: list.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  itemBuilder: (context, index) =>
                      productCard(list[index]),
                ),
        ),
      ],
    );
  }

  Widget categoryChip(String title, String id) {
    final selected = selectedCategoryId == id;

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ChoiceChip(
        label: Text(title),
        selected: selected,
        backgroundColor: cream,
        selectedColor: beige,
        side: BorderSide(color: gold.withOpacity(0.5)),
        onSelected: (_) {
          setState(() => selectedCategoryId = id);
        },
      ),
    );
  }

  // بطاقة المنتج
  Widget productCard(Product product) {
    final hasImage = product.imagePath.isNotEmpty &&
        File(product.imagePath).existsSync();

    final message =
        'السلام عليكم ورحمة الله وبركاته\n'
        'أرغب بالاستفسار عن منتج من تطبيق لمسة فن:\n\n'
        'رقم المنتج: ${product.productNumber}\n'
        'اسم المنتج: ${product.name}\n'
        'القسم: ${categoryName(product.categoryId)}\n'
        'الوصف: ${product.description}\n\n'
        'أرجو تزويدي بالتفاصيل.';

    return Card(
      color: Colors.white,
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                InkWell(
                  onTap: () => showProductImage(product),
                  child: hasImage
                      ? Image.file(
                          File(product.imagePath),
                          fit: BoxFit.cover,
                        )
                      : const ColoredBox(
                          color: beige,
                          child: Icon(
                            Icons.image_outlined,
                            size: 50,
                            color: gold,
                          ),
                        ),
                ),

                // رقم المنتج أعلى يمين الصورة
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: charcoal.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${product.productNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                // زر الدردشة أسفل يسار الصورة
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: Material(
                    color: whatsappGreen,
                    borderRadius: BorderRadius.circular(12),
                    elevation: 3,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => openWhatsApp(message),
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(
                          Icons.chat,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                    ),
                  ),
                ),

                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.zoom_in,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(7, 9, 7, 3),
            child: Text(
              product.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: charcoal,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          Text(
            'رقم المنتج: ${product.productNumber}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          if (product.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(7),
              child: Text(
                product.description,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 11,
                ),
              ),
            ),
          if (isAdmin)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => editProduct(product: product),
                  icon: const Icon(Icons.edit, color: olive, size: 20),
                ),
                IconButton(
                  onPressed: () => deleteProduct(product),
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // صفحة التواصل
  Widget contactPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const Icon(Icons.auto_awesome, size: 55, color: gold),
        const SizedBox(height: 8),
        const Text(
          'لمسة فن',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text(
          'للحديد والخشب والديكورات',
          textAlign: TextAlign.center,
          style: TextStyle(color: olive),
        ),
        const SizedBox(height: 25),

        contactButton(
          icon: Icons.chat,
          title: 'واتساب / اتصال',
          subtitle: '730772670',
          color: whatsappGreen,
          onTap: () => openWhatsApp(
            'السلام عليكم، أريد التواصل مع لمسة فن',
          ),
        ),

        contactButton(
          icon: Icons.camera_alt,
          title: 'إنستجرام',
          subtitle: 'Lamst_fn77',
          color: const Color(0xFF9B547B),
          onTap: () => openExternal(instagramUrl),
        ),

        contactButton(
          icon: Icons.facebook,
          title: 'فيسبوك',
          subtitle: 'صفحة لمسة فن',
          color: const Color(0xFF1877F2),
          onTap: () => openExternal(facebookUrl),
        ),

        const ListTile(
          leading: Icon(Icons.location_on, color: gold),
          title: Text('موقعنا'),
          subtitle: Text('تعز - الحوبان - شارع البريد'),
        ),

        const SizedBox(height: 20),

        OutlinedButton.icon(
          onPressed: () {
            if (isAdmin) {
              setState(() => isAdmin = false);
            } else {
              loginAdmin();
            }
          },
          icon: Icon(
            isAdmin ? Icons.logout : Icons.admin_panel_settings,
          ),
          label: Text(
            isAdmin ? 'تسجيل خروج المدير' : 'مدير التطبيق',
          ),
        ),

        if (isAdmin) ...[
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: manageCategories,
            icon: const Icon(Icons.category),
            label: const Text('إدارة الأقسام'),
          ),
        ],
      ],
    );
  }

  Widget contactButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}

// نموذج إضافة وتعديل المنتج
class ProductFormDialog extends StatefulWidget {
  final List<ProductCategory> categories;
  final Product? product;

  const ProductFormDialog({
    super.key,
    required this.categories,
    this.product,
  });

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  late TextEditingController nameController;
  late TextEditingController descriptionController;

  String? categoryId;
  String imagePath = '';

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.product?.name ?? '',
    );

    descriptionController = TextEditingController(
      text: widget.product?.description ?? '',
    );

    categoryId = widget.product?.categoryId ??
        widget.categories.first.id;

    imagePath = widget.product?.imagePath ?? '';
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> chooseImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (picked != null) {
      imagePath = await saveImage(picked.path);
      setState(() {});
    }
  }

  void saveProduct() {
    if (nameController.text.trim().isEmpty || imagePath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أدخل اسم المنتج واختر صورته'),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      Product(
        id: widget.product?.id ?? newId(),
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        categoryId: categoryId!,
        imagePath: imagePath,
        productNumber: widget.product?.productNumber ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.product == null ? 'إضافة منتج' : 'تعديل المنتج',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم المنتج',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'وصف المنتج',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: categoryId,
              decoration: const InputDecoration(
                labelText: 'القسم',
                border: OutlineInputBorder(),
              ),
              items: widget.categories.map((category) {
                return DropdownMenuItem(
                  value: category.id,
                  child: Text(category.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => categoryId = value);
              },
            ),
            const SizedBox(height: 12),
            if (imagePath.isNotEmpty && File(imagePath).existsSync())
              Image.file(
                File(imagePath),
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            OutlinedButton.icon(
              onPressed: chooseImage,
              icon: const Icon(Icons.add_photo_alternate),
              label: const Text('اختيار صورة المنتج'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: saveProduct,
          child: const Text('حفظ المنتج'),
        ),
      ],
    );
  }
}