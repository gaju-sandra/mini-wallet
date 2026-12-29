import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';

const apiUrl = 'http://localhost:4000';

// The tests replace this with a fake one
http.Client client = http.Client();

Future<List<dynamic>> _getList(String path) async {
  final response = await client
      .get(Uri.parse('$apiUrl$path'))
      .timeout(const Duration(seconds: 10));
  if (response.statusCode != 200) {
    throw Exception('The server answered ${response.statusCode}');
  }
  return jsonDecode(response.body);
}

Future<List<Account>> fetchAccounts() async {
  final list = await _getList('/accounts');
  return [for (final item in list) Account.fromJson(item)];
}

Future<List<Transfer>> fetchTransfers() async {
  final list = await _getList('/transfers');
  return [for (final item in list) Transfer.fromJson(item)];
}

// Sends one transfer. Gives back null if it worked, or the reason if it was rejected.
Future<String?> sendTransfer(String from, String to, int amount) async {
  final response = await client
      .post(
        Uri.parse('$apiUrl/transfers'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'from': from, 'to': to, 'amount': amount}),
      )
      .timeout(const Duration(seconds: 10));
  if (response.statusCode == 201) return null;
  if (response.statusCode == 400) return jsonDecode(response.body)['error'];
  throw Exception('The server answered ${response.statusCode}');
}