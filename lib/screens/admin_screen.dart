
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../models/app_user.dart';
import '../widgets/beauty_widgets.dart';
import 'customers_screen.dart';
import 'products_management_screen.dart';

class AdminScreen extends StatefulWidget {
  final AppUser user;
  final VoidCallback onLogout;

  const AdminScreen({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late Future<List<dynamic>> stats;

  @override
  void initState() {
    super.initState();
    stats = load();
  }

  Future<List<dynamic>> load() async {
    final customers = await AppDatabase.instance.getCustomers();
    final orders = await AppDatabase.instance.getOrders();
    final products = await AppDatabase.instance.getProducts();
    final sales = await AppDatabase.instance.totalSales();

    return [
      customers.length,
      orders.length,
      products.length,
      sales,
      orders,
    ];
  }

  void refresh() {
    setState(() {
      stats = load();
    });
  }

  void openCustomers() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CustomersScreen(),
      ),
    );
  }

void openOrders() {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (context) {
      return FutureBuilder<List<Map<String, Object?>>>(
        future: AppDatabase.instance.getOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: rose),
            );
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load orders'));
          }

          final orders = snapshot.data ?? [];

          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.8,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                const Text(
                  'ALL ORDERS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 15),

                if (orders.isEmpty)
                  const Center(child: Text('No orders available')),

                ...orders.map((order) => Card(
                  color: const Color(0xfffaf7f5),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xfff3e5e3),
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        color: rose,
                      ),
                    ),
                    title: Text(
                      order['customerName'].toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: ink,
                      ),
                    ),
                    subtitle: Text('Order #${order['id']}'),
                    trailing: Text(
                      '${(order['total'] as num).toStringAsFixed(2)} LYD',
                      style: const TextStyle(
                        color: rose,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () => showOrderDetails(order),
                  ),
                )),
              ],
            ),
          );
        },
      );
    },
  );
}

void showOrderDetails(Map<String, Object?> order) {
  final orderId = order['id'] as int;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (context) {
      return FutureBuilder<List<Map<String, Object?>>>(
        future: AppDatabase.instance.getOrderItems(orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 250,
              child: Center(
                child: CircularProgressIndicator(color: rose),
              ),
            );
          }

          if (snapshot.hasError) {
            return const Padding(
              padding: EdgeInsets.all(25),
              child: Text('Unable to load order details'),
            );
          }

          final items = snapshot.data ?? [];

          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.85,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'ORDER DETAILS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),

                const SizedBox(height: 18),

                _detailRow('Order Number', '#$orderId'),
                _detailRow('Customer', order['customerName'].toString()),
                _detailRow('Phone', order['phone'].toString()),
                _detailRow('Address', order['address'].toString()),
                _detailRow('Date', order['createdAt'].toString()),

                const Divider(height: 30),

                const Text(
                  'ORDERED PRODUCTS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),

                const SizedBox(height: 12),

                if (items.isEmpty)
                  const Text('No product details available'),

...items.map((item) {
  final quantity = item['quantity'] as int;
  final price = (item['unitPrice'] as num).toDouble();

  return Card(
    color: const Color(0xfffaf7f5),
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      contentPadding: const EdgeInsets.all(10),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(
          'assets/images/${item['image'] ?? ''}',
          width: 65,
          height: 65,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.image_not_supported_outlined,
            color: rose,
            size: 35,
          ),
        ),
      ),
      title: Text(
        item['productName'].toString(),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: ink,
        ),
      ),
      subtitle: Text(
        '${price.toStringAsFixed(2)} LYD × $quantity',
      ),
      trailing: Text(
        '${(price * quantity).toStringAsFixed(2)} LYD',
        style: const TextStyle(
          color: rose,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}),

                const Divider(height: 30),

                Text(
                  'TOTAL: ${(order['total'] as num).toStringAsFixed(2)} LYD',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: rose,
                  ),
                ),

                const SizedBox(height: 15),

                BeautyButton(
                  text: 'CLOSE',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Widget _detailRow(String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 105,
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: ink,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffaf7f5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'ADMIN DASHBOARD',
          style: TextStyle(
            color: ink,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 16,
          ),
        ),
        actions: [
          IconButton(
            onPressed: refresh,
            icon: const Icon(Icons.refresh, color: ink),
          ),
        ],
      ),

      body: FutureBuilder<List<dynamic>>(
        future: stats,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: rose),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load dashboard'),
            );
          }

          final data = snapshot.data!;
          final orders =
              data[4] as List<Map<String, Object?>>;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              // Welcome
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xfff3e5e3),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'WELCOME BACK',
                      style: TextStyle(
                        color: rose,
                        letterSpacing: 2,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.user.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: ink,
                      ),
                    ),
                    const Text(
                      'Manage your Huda Beauty store.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'OVERVIEW',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: ink,
                ),
              ),

              const SizedBox(height: 13),

              Row(
                children: [
                  Expanded(
                    child: _stat(
                      'CUSTOMERS',
                      data[0].toString(),
                      Icons.people_outline,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _stat(
                      'ORDERS',
                      data[1].toString(),
                      Icons.shopping_bag_outlined,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _stat(
                      'PRODUCTS',
                      data[2].toString(),
                      Icons.inventory_2_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _stat(
                      'TOTAL SALES',
                      '${(data[3] as double).toStringAsFixed(2)} LYD',
                      Icons.trending_up,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 27),

              const Text(
                'STORE MANAGEMENT',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: ink,
                ),
              ),

              const SizedBox(height: 12),

              _action(
                Icons.people_outline,
                'VIEW ALL CUSTOMERS',
                'Manage registered customers',
                openCustomers,
              ),

              _action(
                Icons.receipt_long_outlined,
                'VIEW ALL ORDERS',
                'Review customer orders',
                openOrders,
              ),

              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'RECENT ORDERS',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: ink,
                    ),
                  ),
                  TextButton(
                    onPressed: openOrders,
                    child: const Text(
                      'VIEW ALL',
                      style: TextStyle(color: rose),
                    ),
                  ),
                ],
              ),

              if (orders.isEmpty)
                const Card(
                  color: Colors.white,
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Text('No orders yet'),
                  ),
                ),

              ...orders.take(3).map((order) => Card(
                color: Colors.white,
                elevation: 0,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xfff3e5e3),
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      color: rose,
                    ),
                  ),
                  title: Text(
                    order['customerName'].toString(),
                  ),
                  subtitle: Text(
                    'Order #${order['id']}',
                  ),
                  trailing: Text(
                    '${(order['total'] as num).toStringAsFixed(2)} LYD',
                    style: const TextStyle(
                      color: rose,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )),

              const SizedBox(height: 20),
              BeautyButton(
  text: 'MANAGE PRODUCTS',
  onPressed: () async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProductsManagementScreen(),
      ),
    );
    refresh();
  },
),

const SizedBox(height: 12),

              BeautyButton(
                text: 'LOG OUT',
                outlined: true,
                onPressed: widget.onLogout,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xffeee5e1)),
      ),
      child: Column(
        children: [
          Icon(icon, color: rose, size: 27),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _action(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: rose, size: 27),
        title: Text(
          title,
          style: const TextStyle(
            color: ink,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 15,
          color: rose,
        ),
      ),
    );
  }
}
