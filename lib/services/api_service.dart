import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.0.28:3000/api';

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
}