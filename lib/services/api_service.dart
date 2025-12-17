import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/buku.dart';

class ApiService {
  // http://10.0.2.2:8080
  // http://192.168.x.x:8080
  static const String baseUrl = 'http://localhost:8080';

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return jsonDecode(response.body);
        // return {'error': 'Login gagal. Status: ${response.statusCode}'};
      }
    } catch (e) {
      return {'error': 'Gagal terhubung ke server: $e'};
    }
  }

  Future<Map<String, dynamic>> register(String nama, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/registrasi'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'nama': nama, 'email': email, 'password': password}),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'error': 'Registrasi gagal. Status: ${response.statusCode}'};
      }
    } catch (e) {
      return {'error': 'Gagal terhubung ke server: $e'};
    }
  }

  Future<List<Buku>> getBooks() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/books'));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body.map((item) => Buku.fromJson(item)).toList();
      } else {
        throw Exception('Gagal memuat daftar buku. Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Gagal terhubung ke server: $e');
    }
  }

  Future<bool> addBook(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/books'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(data),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print('Error addBook: $e');
      return false;
    }
  }

  Future<bool> updateBook(int id, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/books/$id'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(data),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updateBook: $e');
      return false;
    }
  }

  Future<bool> deleteBook(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/books/$id'));
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleteBook: $e');
      return false;
    }
  }
}
