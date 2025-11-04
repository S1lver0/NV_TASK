import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = 'https://task.tamatacna.com/api';

  // Projects
  static Future<List<dynamic>> getProjects() async {
    final headers = await AuthService.getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/proyectos'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load projects');
  }

  static Future<Map<String, dynamic>> createProject(Map<String, dynamic> project) async {
    final headers = await AuthService.getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/proyectos'),
      headers: headers,
      body: jsonEncode(project),
    );
    
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to create project');
  }

  // Tasks
  static Future<List<dynamic>> getProjectTasks(int projectId) async {
    final headers = await AuthService.getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/proyectos/$projectId/tareas'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load tasks');
  }

  static Future<List<dynamic>> getMyTasks() async {
    final headers = await AuthService.getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/mis-tareas'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load my tasks');
  }

  static Future<Map<String, dynamic>> getTask(int taskId) async {
    final headers = await AuthService.getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/tareas/$taskId'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load task');
  }

  static Future<Map<String, dynamic>> createTask(Map<String, dynamic> task) async {
    final headers = await AuthService.getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/tareas'),
      headers: headers,
      body: jsonEncode(task),
    );
    
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to create task');
  }

  static Future<void> updateTaskStatus(int taskId, int statusId) async {
    final headers = await AuthService.getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/tareas/$taskId/estado'),
      headers: headers,
      body: jsonEncode({'estado_id': statusId}),
    );
    
    if (response.statusCode != 200) {
      throw Exception('Failed to update task status');
    }
  }

  // Workers
  static Future<List<dynamic>> getWorkers() async {
    final headers = await AuthService.getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/usuarios/trabajadores'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load workers');
  }

  // Task States
  static Future<List<dynamic>> getTaskStates() async {
    final headers = await AuthService.getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/estados-tarea'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load task states');
  }

  // USER MANAGEMENT
  static Future<List<dynamic>> getUsers() async {
    final headers = await AuthService.getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/usuarios'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Error al cargar usuarios: ${response.body}');
  }

  static Future<void> createUser(Map<String, dynamic> userData) async {
    final headers = await AuthService.getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/usuarios'),
      headers: headers,
      body: jsonEncode(userData),
    );
    
    if (response.statusCode != 201) {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Error al crear usuario');
    }
  }

  static Future<void> updateUser(int userId, Map<String, dynamic> userData) async {
    final headers = await AuthService.getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/usuarios/$userId'),
      headers: headers,
      body: jsonEncode(userData),
    );
    
    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Error al actualizar usuario');
    }
  }

  static Future<void> deleteUser(int userId) async {
    final headers = await AuthService.getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/usuarios/$userId'),
      headers: headers,
    );
    
    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Error al eliminar usuario');
    }
  }

  static Future<Map<String, dynamic>> getUserStats(int userId) async {
    final headers = await AuthService.getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/usuarios/$userId/estadisticas'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Error al cargar estadísticas');
  }

  static Future<List<dynamic>> getRoles() async {
    final headers = await AuthService.getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/roles'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Error al cargar roles');
  }
}