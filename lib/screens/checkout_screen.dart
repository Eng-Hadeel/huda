
import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../models/app_user.dart';
import '../services/cart_service.dart';
import '../widgets/beauty_widgets.dart';

class CheckoutScreen extends StatefulWidget {
  final AppUser user;
  final CartService cart;

  const CheckoutScreen({
    super.key,
    required this.user,
    required this.cart,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final phone = TextEditingController();
  final address = TextEditingController();

  bool loading = false;

  @override
  void initState() {
    super.initState();
    widget.cart.addListener(refreshCart);
  }

  void refreshCart() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.cart.removeListener(refreshCart);
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  Future<void> confirm() async {
    if (widget.cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your bag is empty')),
      );
      return;
    }

    if (phone.text.trim().isEmpty ||
        address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your phone and address'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await AppDatabase.instance.placeOrder(
        user: widget.user,
        phone: phone.text.trim(),
        address: address.text.trim(),
        total: widget.cart.total,
        items: widget.cart.items.map((e) => {
          'productName': e.product.name,
          'quantity': e.quantity,
          'unitPrice': e.product.price,
        }).toList(),
      );

      if (!mounted) return;

      widget.cart.clear();

      setState(() => loading = false);

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: const Color(0xfffdf9f7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: rose,
                size: 65,
              ),
              const SizedBox(height: 15),
              const Text(
                'ORDER CONFIRMED',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: ink,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Thank you for shopping with Huda Beauty. '
                'Your order has been saved successfully.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              BeautyButton(
                text: 'CONTINUE',
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is StateError
                ? error.message
                : 'Unable to save your order. Please try again.',
          ),
        ),
      );
    }
  }

  Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: ink,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffaf7f5),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'SHOPPING BAG',
          style: TextStyle(
            color: ink,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            fontSize: 16,
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [

          // Header
          const Text(
            'Your Beauty Bag',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: ink,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Review your selected products before checkout.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 25),

          // Cart Section
          sectionTitle(
            'YOUR ITEMS',
            '${widget.cart.count} items in your bag',
          ),

          const SizedBox(height: 14),

          if (widget.cart.items.isEmpty)
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    color: rose,
                    size: 45,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Your bag is empty',
                    style: TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            ...widget.cart.items.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: const Color(0xffeee5e1),
                  ),
                ),
                child: Row(
                  children: [

                    // Product Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 75,
                        height: 85,
                        color: const Color(0xfff8f3f0),
                        padding: const EdgeInsets.all(5),
                        child: Image.asset(
                          'assets/images/${item.product.image}',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) {
                            return const Icon(
                              Icons.face_retouching_natural,
                              color: rose,
                              size: 35,
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Product Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            '${item.product.price.toStringAsFixed(2)} LYD',
                            style: const TextStyle(
                              color: rose,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Row(
                            children: [
                              quantityButton(
                                icon: Icons.remove,
                                onTap: () {
                                  widget.cart.change(
                                    item.product,
                                    -1,
                                  );
                                },
                              ),

                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: ink,
                                  ),
                                ),
                              ),

                              quantityButton(
                                icon: Icons.add,
                                onTap: () {
                                  widget.cart.change(
                                    item.product,
                                    1,
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Delete
                    IconButton(
                      onPressed: () {
                        widget.cart.remove(item.product);
                      },
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xffbd7777),
                      ),
                    ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 18),

          // Order Summary
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xffeee5e1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ORDER SUMMARY',
                  style: TextStyle(
                    color: ink,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Subtotal',
                      style: TextStyle(color: Colors.black54),
                    ),
                    Text(
                      '${widget.cart.total.toStringAsFixed(2)} LYD',
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(color: Color(0xffeee5e1)),
                ),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL',
                      style: TextStyle(
                        color: ink,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '${widget.cart.total.toStringAsFixed(2)} LYD',
                      style: const TextStyle(
                        color: rose,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Delivery Details
          sectionTitle(
            'DELIVERY DETAILS',
            'Enter your information to complete your order.',
          ),

          const SizedBox(height: 18),

          BeautyField(
            controller: phone,
            label: 'Phone Number',
            keyboardType: TextInputType.phone,
          ),

          BeautyField(
            controller: address,
            label: 'Delivery Address',
          ),

          const SizedBox(height: 12),

          // Confirm Button
          BeautyButton(
            text: loading
                ? 'PROCESSING ORDER...'
                : 'PLACE ORDER',
            onPressed: loading ? () {} : confirm,
          ),

          const SizedBox(height: 15),

          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline,
                color: rose,
                size: 15,
              ),
              SizedBox(width: 6),
              Text(
                'Your order information is securely saved.',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 11,
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget quantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 27,
        height: 27,
        decoration: BoxDecoration(
          color: const Color(0xfff8eeee),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: rose,
        ),
      ),
    );
  }
}
