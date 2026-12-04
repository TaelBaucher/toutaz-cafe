import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String?> fetchPassword() async {
    final doc = await _firestore.collection('config').doc('settings').get();
    return doc.data()?['password'];
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await _firestore.collection('config').doc('settings').update({
        'password': newPassword,
      });
    } catch (e) {
      throw Exception("Impossible de mettre à jour le mot de passe");
    }
  }
  Future<void> addProduct(String name, String type, double price, int quantity) async {
    try {
      await _firestore
          .collection("stocks")
          .doc(name)
          .set({"name": name, "type": type, "price": price, "quantity": quantity});
    } catch (e) {
      throw Exception("Impossible d'ajouter le produit suivant: $name");
    }
  }

  Future<void> retireProduct(String name) async {
    try {
      await _firestore.collection("stocks").doc(name).delete();
    } catch (e) {
      throw Exception("Impossible de supprimer le produit suivant: $name");
    }
  }

  Future<void> changeStock(String name, int quantity) async {
    try {
      await _firestore
          .collection("stocks")
          .doc(name)
          .update({"quantity": quantity});
    } catch (e) {
      throw Exception(
          "Impossible de changer le stock du produit suivant: $name");
    }
  }

  Future<void> changePrice(String name, double price) async {
    try {
      await _firestore.collection("stocks").doc(name).update({"price": price});
    } catch (e) {
      throw Exception(
          "Impossible de changer le stock du produit suivant: $name");
    }
  }

  Future<void> changeName(String name, String newName) async {
    try {
      final oldDoc = await _firestore.collection("stocks").doc(name).get();

      if (!oldDoc.exists) {
        throw Exception(
            "Impossible de changer le nom du produit suivant: $name");
      }

      await _firestore.collection("stocks").doc(newName).set(oldDoc.data()!);
      await _firestore.collection("stocks").doc(name).delete();
    } catch (e) {
      throw Exception("Impossible de changer le nom du produit suivant: $name");
    }
  }

  Stream<List<Map<String, dynamic>>> getProducts() {
    return _firestore.collection('stocks').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()..['id'] = doc.id).toList();
    });
  }

  Future<void> updateProduct(String oldName, String newName, String type, double price, int quantity) async {
    try {
      final newData = {
        "name": newName,
        "type": type,
        "price": price,
        "quantity": quantity
      };
      
      if (oldName != newName) {
        await _firestore.collection("stocks").doc(newName).set(newData);
        await _firestore.collection("stocks").doc(oldName).delete();
      } else {
        await _firestore.collection("stocks").doc(oldName).update(newData);
      }
    } catch (e) {
      throw Exception("Impossible de mettre à jour le produit: $oldName");
    }
  }
}
