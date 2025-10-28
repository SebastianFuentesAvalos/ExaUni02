import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Agregar item
  Future<void> addItem({
    required String title,
    required String description,
    required String userId,
  }) async {
    try {
      String itemId = _firestore.collection('items').doc().id;

      ItemModel item = ItemModel(
        id: itemId,
        title: title,
        description: description,
        userId: userId,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('items').doc(itemId).set(item.toJson());
    } catch (e) {
      print('Error agregando item: $e');
      rethrow;
    }
  }

  // Obtener items del usuario
  Stream<List<ItemModel>> getUserItems(String userId) {
    return _firestore
        .collection('items')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          List<ItemModel> items = snapshot.docs.map((doc) {
            Map<String, dynamic> data = doc.data();
            return ItemModel.fromJson(data);
          }).toList();

          // Ordenar en el cliente en lugar de en Firestore
          items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return items;
        });
  }

  // Eliminar item
  Future<void> deleteItem(String itemId) async {
    try {
      await _firestore.collection('items').doc(itemId).delete();
    } catch (e) {
      print('Error eliminando item: $e');
      rethrow;
    }
  }

  // Actualizar item
  Future<void> updateItem({
    required String itemId,
    required String title,
    required String description,
  }) async {
    try {
      await _firestore.collection('items').doc(itemId).update({
        'title': title,
        'description': description,
      });
    } catch (e) {
      print('Error actualizando item: $e');
      rethrow;
    }
  }
}
