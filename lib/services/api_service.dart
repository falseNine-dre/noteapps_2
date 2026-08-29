import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/note.dart';

const String _baseUrl =
    'https://script.google.com/macros/s/AKfycbxbC0CrCD_w8wvl5XAXUKW2gObUdb5AzYDEZ1n7j01xJSCI-Fl2SpqfTEh2X0qJ3KAcAA/exec';

class ApiService {
  Future<Map<String, dynamic>> _postForm(Map<String, String> body) async {
    final uri = Uri.parse(_baseUrl);
    final client = http.Client();
    try {
      var response = await client.post(
        uri,
        body: body,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      );

      // Ikuti redirect manual jika ada
      int maxRedirects = 5;
      while ((response.statusCode == 301 ||
              response.statusCode == 302 ||
              response.statusCode == 303) &&
          maxRedirects > 0) {
        final redirectUrl = response.headers['location'];
        if (redirectUrl == null) break;
        response = await client.get(Uri.parse(redirectUrl));
        maxRedirects--;
      }

      final bodyStr = response.body.trim();
      if (bodyStr.startsWith('<')) {
        throw Exception('Server mengembalikan HTML, bukan JSON.');
      }

      return jsonDecode(bodyStr);
    } finally {
      client.close();
    }
  }

  // AUTH
  Future<Map<String, dynamic>> login(String username, String password) async {
  final result = await _postForm({
    'endpoint': 'login',
    'username': username,
    'password': password,
  });
  print('LOGIN RESPONSE: $result'); // ← tambah ini
  return result;
  }

  Future<Map<String, dynamic>> register(
    String username,
    String email,
    String password,
  ) async {
    return await _postForm({
      'endpoint': 'register',
      'username': username,
      'email': email,
      'password': password,
    });
  }

  // NOTES (paginated + token)
  Future<Map<String, dynamic>> getNotesPaginated(
    String token,
    int page,
    int limit,
  ) async {
    final uri = Uri.parse(
      '$_baseUrl?endpoint=getnotespaginatedwithtoken&page=$page&limit=$limit&token=$token',
    );
    final response = await http.get(uri);
    print('GET NOTES RESPONSE: ${response.body}'); // ← debug
    return jsonDecode(response.body);
  }

  // SEARCH
  Future<List<Note>> searchNotes(String query) async {
    final uri = Uri.parse(
      '$_baseUrl?endpoint=searchnotes&query=${Uri.encodeComponent(query)}',
    );
    final response = await http.get(uri);
    final data = jsonDecode(response.body);
    if (data['data'] != null) {
      return (data['data'] as List).map((e) => Note.fromJson(e)).toList();
    }
    return [];
  }

  // DETAIL
  Future<Note?> getNoteById(int id) async {
    final uri = Uri.parse('$_baseUrl?endpoint=getnotebyid&id=$id');
    final response = await http.get(uri);
    final data = jsonDecode(response.body);
    if (data['data'] != null) {
      return Note.fromJson(data['data']);
    }
    return null;
  }

  // ADD
  Future<Map<String, dynamic>> addNote(String title, String description) async {
    final result = await _postForm({
      'endpoint': 'add_note',
      'title': title,
      'description': description,
    });
    print('ADD NOTE RESPONSE: $result'); // ← debug
    return result;
  }

  // UPDATE
  Future<Map<String, dynamic>> updateNote(
    int id,
    String title,
    String description,
  ) async {
    return await _postForm({
      'endpoint': 'update_note',
      'id': id.toString(),
      'title': title,
      'description': description,
    });
  }

  // DELETE
  Future<Map<String, dynamic>> deleteNote(int id) async {
    return await _postForm({
      'endpoint': 'delete_note',
      'id': id.toString(),
    });
  }
}