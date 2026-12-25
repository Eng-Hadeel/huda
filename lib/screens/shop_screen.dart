
import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../models/app_user.dart';
import '../models/product.dart';
import '../services/cart_service.dart';
import '../widgets/beauty_widgets.dart';
import 'checkout_screen.dart';

class ShopScreen extends StatefulWidget {
  final AppUser user;
  final VoidCallback onLogout;

  const ShopScreen({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final CartService cart = CartService();

  late Future<List<Product>> products;

  String selectedCategory = 'ALL';

  final List<String> categories = [
    'ALL',
    'FACE',
    'EYES',
    'LIPS',
    'FRAGRANCE',
  ];

  @override
  void initState() {
    super.initState();
    products = AppDatabase.instance.getProducts();
    cart.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    cart.removeListener(_refresh);
    cart.dispose();
    super.dispose();
  }

  Future<void> openCheckout() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          user: widget.user,
          cart: cart,
        ),
      ),
    );

    // Reload the products so the stock shown here is up to date after an order.
    if (!mounted) return;
    setState(() {
      products = AppDatabase.instance.getProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffaf7f5),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'HUDA BEAUTY',
          style: TextStyle(
            color: ink,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: openCheckout,
                icon: const Icon(
                  Icons.shopping_bag_outlined,
                  color: ink,
                ),
              ),
              if (cart.count > 0)
                Positioned(
                  right: 5,
                  top: 5,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: rose,
                    child: Text(
                      '${cart.count}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout, color: ink),
          ),
        ],
      ),

      body: FutureBuilder<List<Product>>(
        future: products,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: rose),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load products'),
            );
          }

          final List<Product> list = snapshot.data ?? [];

          final filteredProducts = selectedCategory == 'ALL'
              ? list
              : list.where((product) {
                  return product.category.trim().toUpperCase() ==
                      selectedCategory;
                }).toList();

          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Home Banner
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.asset(
                        'assets/images/huda_banner.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) {
                          return Container(
                            color: const Color(0xfff1e8e0),
                            alignment: Alignment.center,
                            child: const Text(
                              'HUDA BEAUTY',
                              style: TextStyle(
                                fontSize: 24,
                                letterSpacing: 3,
                                fontWeight: FontWeight.bold,
                                color: ink,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              // Welcome Message
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 5, 18, 20),
                  child: Text(
                    'Welcome, ${widget.user.name}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: ink,
                    ),
                  ),
                ),
              ),

              // Categories Title
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 5, 16, 12),
                  child: Text(
                    'SHOP BY CATEGORY',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: ink,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),

              // Categories
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 42,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected =
                          selectedCategory == category;

                      return ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            selectedCategory = category;
                          });
                        },
                        selectedColor: rose,
                        backgroundColor: Colors.white,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : ink,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? rose
                              : const Color(0xffe8dcd7),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Products Title
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 23, 16, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'OUR PRODUCTS',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: ink,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        '${filteredProducts.length} ITEMS',
                        style: const TextStyle(
                          fontSize: 11,
                          color: rose,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Empty Category
              if (filteredProducts.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(35),
                    child: Center(
                      child: Text(
                        'No products found in this category',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: ink),
                      ),
                    ),
                  ),
                )

              // Products Grid
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final Product product =
                            filteredProducts[index];

                        return Card(
                          clipBehavior: Clip.antiAlias,
                          elevation: 1,
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: Container(
                                  color: const Color(0xfff8f3f0),
                                  padding: const EdgeInsets.all(8),
                                  child: Image.asset(
                                    'assets/images/${product.image}',
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stack) {
                                      return const Icon(
                                        Icons.face_retouching_natural,
                                        size: 60,
                                        color: rose,
                                      );
                                    },
                                  ),
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                child: Text(
                                  product.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: ink,
                                  ),
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Text(
                                  '${product.price.toStringAsFixed(2)} LYD',
                                  style: const TextStyle(
                                    color: rose,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: ElevatedButton.icon(
                                  onPressed: product.stock <= 0
                                      ? null
                                      : () {
                                          final added = cart.add(product);

                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                added
                                                    ? '${product.name} added to bag'
                                                    : 'Only ${product.stock} left in stock',
                                              ),
                                              duration:
                                                  const Duration(seconds: 1),
                                            ),
                                          );
                                        },
                                  icon: const Icon(
                                    Icons.add_shopping_cart,
                                    size: 16,
                                  ),
                                  label: Text(
                                    product.stock <= 0
                                        ? 'OUT OF STOCK'
                                        : 'ADD TO BAG',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: rose,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(9),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: filteredProducts.length,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.68,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                  ),
                ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 25),
              ),
            ],
          );
        },
      ),

      floatingActionButton: cart.count == 0
          ? null
          : FloatingActionButton.extended(
              backgroundColor: rose,
              foregroundColor: Colors.white,
              onPressed: openCheckout,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text('BAG • ${cart.count}'),
            ),
    );
  }
}
