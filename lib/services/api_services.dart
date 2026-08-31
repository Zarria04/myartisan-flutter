import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiConfig {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
}

class ApiService {
  static Future<Map<String, dynamic>> registerClient({
    required String nom,
    required String prenom,
    required String email,
    required String password,
    required String telephone,
    required String ville,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/register');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'password': password,
        'telephone': telephone,
        'role': 'client',
        'ville': ville,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return {'success': true, 'data': data};
    } else {
      return {'success': false, 'data': data};
    }
  }

  static Future<Map<String, dynamic>> registerArtisan({
    required String nom,
    required String prenom,
    required String email,
    required String password,
    required String telephone,
    required String ville,
    required String cin,
    required String secteurActivite,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/register');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'password': password,
        'telephone': telephone,
        'role': 'artisan',
        'ville': ville,
        'cin': cin,
        'secteur_activite': secteurActivite,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return {'success': true, 'data': data};
    } else {
      return {'success': false, 'data': data};
    }
  }

    static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {'success': true, 'data': data};
    } else {
      return {'success': false, 'data': data};
    }
  }

    static Future<Map<String, dynamic>> searchArtisans({
    required String token,
    String? ville,
    String? secteurActivite,
  }) async {
    final queryParams = <String, String>{};
    if (ville != null && ville.isNotEmpty) queryParams['ville'] = ville;
    if (secteurActivite != null && secteurActivite.isNotEmpty) {
      queryParams['secteur_activite'] = secteurActivite;
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/artisans/search')
        .replace(queryParameters: queryParams);

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {'success': true, 'data': data};
    } else {
      return {'success': false, 'data': data};
    }
  }

  static Future<Map<String, dynamic>> getArtisanProfile({
    required String token,
    required int artisanId,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/artisans/$artisanId');

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {'success': true, 'data': data};
    } else {
      return {'success': false, 'data': data};
    }
  }

  static Future<Map<String, dynamic>> createDemande({
    required String token,
    required int artisanId,
    required String contactCanal,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/demandes');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'artisan_id': artisanId,
        'contact_canal': contactCanal,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return {'success': true, 'data': data};
    } else {
      return {'success': false, 'data': data};
    }
  }

  static Future<Map<String, dynamic>> getDemandes({
    required String token,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/demandes');

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {'success': true, 'data': data};
    } else {
      return {'success': false, 'data': data};
    }
  }

  static Future<Map<String, dynamic>> confirmerDemande({
    required String token,
    required int demandeId,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/demandes/$demandeId/confirmer');

    final response = await http.patch(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {'success': true, 'data': data};
    } else {
      return {'success': false, 'data': data};
    }
  }

    static Future<Map<String, dynamic>> createAvis({
    required String token,
    required int demandeId,
    required int note,
    String? categorie,
    String? commentaire,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/avis');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'demande_id': demandeId,
        'note': note,
        if (categorie != null) 'categorie': categorie,
        if (commentaire != null) 'commentaire': commentaire,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return {'success': true, 'data': data};
    } else {
      return {'success': false, 'data': data};
    }
  }

}