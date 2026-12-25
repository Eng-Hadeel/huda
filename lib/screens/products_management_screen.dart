
import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../models/product.dart';
import '../widgets/beauty_widgets.dart';

class ProductsManagementScreen extends StatefulWidget {
  const ProductsManagementScreen({super.key});

  @override
  State<ProductsManagementScreen> createState() =>
      _ProductsManagementScreenState();
}

class _ProductsManagementScreenState
    extends State<ProductsManagementScreen> {
  late Future<List<Product>> products;

final List<String> productImages = [
  'blash.png',
  'eyebrows.png',
  'foundeshin.png',
  'glossPNG.png',
  'hudagloss.png',
  'lipliner.png',
  'perfum.png',
  'PNGhero.png',
  'prodactBwder.png',
  'prodactHB.jpg',
  'prodactLipgloss.png',
  'prodctBlash.png',
  'prodctMscara.png',
];

  @override
  void initState() {
    super.initState();
    refresh();
  }

  void refresh() {
    products = AppDatabase.instance.getProducts();
  }

  Future<void> productForm({Product? product}) async {
    final name = TextEditingController(text: product?.name ?? '');
    final description =
        TextEditingController(text: product?.description ?? '');
    final price =
        TextEditingController(text: product?.price.toString() ?? '');
    final stock =
        TextEditingController(text: product?.stock.toString() ?? '20');

    String category = product?.category ?? 'Face';

    // Keep the product's current image selectable even if it is not in the default list.
    final images = <String>[
      if (product != null && !productImages.contains(product.image))
        product.image,
      ...productImages,
    ];
    String image = product?.image ?? images.first;

    bool saving = false;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: Text(
            product == null ? 'Add Product' : 'Edit Product',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Choose Product Image',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),

                const SizedBox(height: 12),

                // Image preview
                Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xfff8f0ed),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/$image',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.image_not_supported,
                        size: 60,
                        color: rose,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Select image from project assets
                DropdownButtonFormField<String>(
                  initialValue: image,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Product Image',
                    border: OutlineInputBorder(),
                  ),
                  items: images.map((img) {
                    return DropdownMenuItem<String>(
                      value: img,
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/images/$img',
                            width: 35,
                            height: 35,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.image, color: rose),
                          ),
                          const SizedBox(width: 10),
                          Text(img),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: saving
                      ? null
                      : (value) {
                          if (value != null) {
                            setDialog(() {
                              image = value;
                            });
                          }
                        },
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                  ),
                ),

                TextField(
                  controller: description,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                  ),
                ),

                TextField(
                  controller: price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Price (LYD)',
                  ),
                ),

                TextField(
                  controller: stock,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Stock',
                  ),
                ),

                const SizedBox(height: 10),

                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                  ),
                  items: ['Face', 'Eyes', 'Lips', 'Fragrance']
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c),
                        ),
                      )
                      .toList(),
                  onChanged: saving
                      ? null
                      : (value) {
                          if (value != null) {
                            setDialog(() {
                              category = value;
                            });
                          }
                        },
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: saving
                  ? null
                  : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final productName = name.text.trim();
                      final productPrice =
                          double.tryParse(price.text);
                      final productStock =
                          int.tryParse(stock.text);

                      if (productName.isEmpty ||
                          productPrice == null ||
                          productPrice <= 0 ||
                          productStock == null ||
                          productStock < 0) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please enter valid product details',
                            ),
                          ),
                        );
                        return;
                      }

                      setDialog(() {
                        saving = true;
                      });

                      final newProduct = Product(
                        id: product?.id,
                        name: productName,
                        description: description.text.trim(),
                        price: productPrice,
                        image: image,
                        category: category,
                        stock: productStock,
                      );

                      try {
                        if (product == null) {
                          await AppDatabase.instance.addProduct(
                            newProduct,
                          );
                        } else {
                          await AppDatabase.instance.updateProduct(
                            newProduct,
                          );
                        }

                        if (!mounted) return;

                        Navigator.pop(dialogContext);

                        setState(() {
                          refresh();
                        });
                      } catch (e) {
                        setDialog(() {
                          saving = false;
                        });

                        if (!mounted) return;

                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text('Error: $e'),
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: rose,
                foregroundColor: Colors.white,
              ),
              child: Text(
                saving ? 'Saving...' : 'Save',
              ),
            ),
          ],
        ),
      ),
    );

    name.dispose();
    description.dispose();
    price.dispose();
    stock.dispose();
  }

  Future<void> deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Delete ${product.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && product.id != null) {
      await AppDatabase.instance.deleteProduct(product.id!);

      if (!mounted) return;

      setState(() {
        refresh();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffaf7f5),

      appBar: AppBar(
        title: const Text('PRODUCT MANAGEMENT'),
        backgroundColor: Colors.white,
        foregroundColor: ink,
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: rose,
        foregroundColor: Colors.white,
        onPressed: () => productForm(),
        icon: const Icon(Icons.add),
        label: const Text('ADD PRODUCT'),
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

          final list = snapshot.data ?? [];

          if (list.isEmpty) {
            return const Center(
              child: Text('No products available'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final p = list[index];

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: SizedBox(
                    width: 55,
                    height: 55,
                    child: Image.asset(
                      'assets/images/${p.image}',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.image_not_supported,
                        color: rose,
                      ),
                    ),
                  ),

                  title: Text(
                    p.name,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: Text(
                    '${p.price.toStringAsFixed(2)} LYD • '
                    '${p.category} • Stock: ${p.stock}',
                  ),

                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        productForm(product: p);
                      }

                      if (value == 'delete') {
                        deleteProduct(p);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
