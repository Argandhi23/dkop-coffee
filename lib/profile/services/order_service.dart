// lib/features/profile/services/order_service.dart

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/cart_service.dart';
import '../models/order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Membuat pesanan baru di Firestore
  Future<void> createOrder(List<CartItem> cartItems, double total) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final orderData = {
      'userId': user.uid,
      'totalPrice': total,
      'createdAt': Timestamp.now(),
      'items': cartItems.map((cartItem) => {
        'name': cartItem.item.name,
        'quantity': cartItem.quantity,
        'price': cartItem.item.price,
      }).toList(),
    };
    
    await _firestore.collection('orders').add(orderData);
  }

  // Mengambil riwayat pesanan untuk pengguna yang sedang login
  Future<List<Order>> fetchOrders() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    final querySnapshot = await _firestore
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .get();

    return querySnapshot.docs.map((doc) => Order.fromFirestore(doc)).toList();
  }
}

final orderService = OrderService();