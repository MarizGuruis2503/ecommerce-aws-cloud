
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import '../models/cart_item.dart';

class ApiService {
  static const String baseUrl =
      'https://gwn9jkjkyf.execute-api.eu-north-1.amazonaws.com/Prod';

  Future<List<Product>> fetchProducts(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/products'),
            headers: {
              'Authorization': token,
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;

        return data
            .map((item) => Product.fromJson(
                  item as Map<String, dynamic>,
                ))
            .toList();
      }

      if (response.statusCode == 401) {
        throw Exception(
          'Your session has expired. Please log in again.',
        );
      }

      throw Exception(
        'Unable to load products: ${response.statusCode}',
      );
    } on SocketException {
      throw const SocketException('No internet connection.');
    } on TimeoutException {
      throw TimeoutException('The request timed out.');
    } on FormatException {
      throw const FormatException('The product data was invalid.');
    }
  }

  Future<Map<String, dynamic>> createOrder({
    required String token,
    required List<CartItem> items,
  }) async {
    if (items.isEmpty) {
      throw Exception('Your cart is empty.');
    }

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/orders'),
            headers: {
              'Authorization': token,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'items': items.map((item) {
                return {
                  'productId': item.product.id.toString(),
                  'quantity': item.quantity,
                };
              }).toList(),
            }),
          )
          .timeout(const Duration(seconds: 15));

      final data = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};

      if (response.statusCode == 200 ||
          response.statusCode == 202) {
        return data;
      }

      if (response.statusCode == 401) {
        throw Exception(
          'Your session has expired. Please log in again.',
        );
      }

      throw Exception(
        data['message'] ??
            data['error'] ??
            'Unable to place your order (${response.statusCode}).',
      );
    } on SocketException {
      throw const SocketException('No internet connection.');
    } on TimeoutException {
      throw TimeoutException(
        'The order request timed out. Please check your orders before trying again.',
      );
    } on FormatException {
      throw const FormatException(
        'The server returned an invalid response.',
      );
    }
  }
}
