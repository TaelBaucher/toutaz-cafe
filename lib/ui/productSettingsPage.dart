import 'package:flutter/material.dart';
import 'package:toutaz_cafe/controllers/settingsController.dart';

class ProductSettingsPage extends StatefulWidget {
  final Map<String, dynamic> product;
  final SettingsController controller;

  const ProductSettingsPage({
    super.key,
    required this.product,
    required this.controller,
  });

  @override
  State<ProductSettingsPage> createState() => _ProductSettingsPageState();
}

class _ProductSettingsPageState extends State<ProductSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _quantityController;
  String? _typeController;

  final List<String> types = [
    "Soda", "Diabolo", "Jus de fruits", "Smoothie", "Sirop",
    "Thé", "Café", "Chocolat", "Snack salé", "Snack sucré"
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product['name'] ?? '');
    _priceController = TextEditingController(text: (widget.product['price'] ?? 0).toString());
    _quantityController = TextEditingController(text: (widget.product['quantity'] ?? 0).toString());
    _typeController = widget.product['type'];
    if (!types.contains(_typeController)) {
      if (types.isNotEmpty) {
        _typeController = types[0];
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate() && _typeController != null) {
      final oldName = widget.product['name'] as String;
      final result = await widget.controller.updateProduct(
        oldName,
        _nameController.text,
        _typeController!,
        double.parse(_priceController.text),
        int.parse(_quantityController.text),
      );

      if (!mounted) return;

      if (result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Produit mis à jour avec succès !"), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // Go back to settings page
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur: ${result.error}"), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _delete() async {
    final oldName = widget.product['name'] as String;
    
    // Show confirmation dialog before delete
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer le produit ?"),
        content: Text("Voulez-vous vraiment supprimer '$oldName' ? Cette action est irréversible."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final result = await widget.controller.retireProduct(oldName);

    if (!mounted) return;

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Produit supprimé !"), backgroundColor: Colors.orange),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: ${result.error}"), backgroundColor: Colors.red),
      );
    }
  }

  void _showTypeSelectionBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Icon(Icons.category_outlined),
                    SizedBox(width: 12),
                    Text("Sélectionner le type du produit"),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: types.length,
                  itemBuilder: (context, index) {
                    final type = types[index];
                    final isSelected = type == _typeController;
                    return InkWell(
                      onTap: () {
                        setState(() => _typeController = type);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        color: isSelected ? Colors.blue[50] : Colors.transparent,
                        child: Row(
                          children: [
                            Icon(isSelected ? Icons.check_circle : Icons.circle_outlined, 
                                 color: isSelected ? Colors.deepPurple : Colors.grey),
                            const SizedBox(width: 16),
                            Text(type, style: TextStyle(fontSize: 16, color: isSelected ? Colors.deepPurple : Colors.black)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier le produit"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _delete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: "Nom du produit", prefixIcon: const Icon(Icons.coffee_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (val) => (val == null || val.isEmpty) ? "Requis" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                readOnly: true,
                onTap: _showTypeSelectionBottomSheet,
                decoration: InputDecoration(
                  labelText: "Type de produit", 
                  hintText: _typeController ?? "Sélectionner",
                  prefixIcon: const Icon(Icons.category_outlined),
                  suffixIcon: const Icon(Icons.keyboard_arrow_down),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Prix", prefixIcon: const Icon(Icons.euro_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return "Requis";
                  if (double.tryParse(val) == null) return "Nombre invalide";
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Quantité en stock", prefixIcon: const Icon(Icons.numbers_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return "Requis";
                  if (int.tryParse(val) == null) return "Entier valide requis";
                  return null;
                },
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Enregistrer les modifications", style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
