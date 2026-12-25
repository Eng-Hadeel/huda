
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../models/app_user.dart';
import '../widgets/beauty_widgets.dart';

class CustomersScreen extends StatelessWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffaf7f5),
      appBar: AppBar(
        title: const Text('CUSTOMERS'),
        backgroundColor: Colors.white,
        foregroundColor: ink,
      ),
      body: FutureBuilder<List<AppUser>>(
        future: AppDatabase.instance.getCustomers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: rose),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load customers'),
            );
          }

          final customers = snapshot.data ?? [];

          if (customers.isEmpty) {
            return const Center(
              child: Text('No customers registered yet'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: customers.length,
            itemBuilder: (context, index) {
              final customer = customers[index];

              return Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(
                    color: Color(0xffeee5e1),
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xfff3e5e3),
                    child: Text(
                      customer.name.isNotEmpty
                          ? customer.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: rose,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    customer.name,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(customer.email),
                  trailing: const Icon(
                    Icons.person_outline,
                    color: rose,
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
