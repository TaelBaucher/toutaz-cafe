import 'package:flutter/material.dart';
import 'package:toutaz_cafe/controllers/settingsController.dart';
import 'package:toutaz_cafe/ui/settings_widgets/add_product_form.dart';
import 'package:toutaz_cafe/ui/settings_widgets/change_password_form.dart';
import 'package:toutaz_cafe/ui/productSettingsPage.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final SettingsController _settingsController;

  @override
  void initState() {
    super.initState();
    _settingsController = SettingsController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Paramètres")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AddProductForm(controller: _settingsController),
            const SizedBox(height: 10),
            ChangePasswordForm(controller: _settingsController),
            const SizedBox(height: 20),
            const Text(
              "Produits",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: _settingsController.getProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Text("Erreur de chargement des produits");
                }
                
                final products = snapshot.data ?? [];
                
                if (products.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text("Aucun produit trouvé."),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: products.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ListTile(
                      title: Text(product['name'] ?? 'Inconnu', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("Prix: ${product['price']}€ • Stock: ${product['quantity']}"),
                      trailing: const Icon(Icons.edit, color: Colors.deepPurple),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProductSettingsPage(
                              product: product,
                              controller: _settingsController,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
