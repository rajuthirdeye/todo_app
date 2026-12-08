import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/todo_model.dart';

class TodoApiService {
  static const String baseUrl = 'https://dummyjson.com';

  // Get fetch all todos

  Future<List<TodoModel>> getTodos() async {
    final response = await http.get(Uri.parse('$baseUrl/todos?limit=5'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List todos = data['todos'];
      return todos.map((item) => TodoModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load todos');
    }
  }

  //Post Add Todo

  Future<TodoModel> addTodo(String title) async {
    final response = await http.post(
      Uri.parse('$baseUrl/todos/add'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'todo': title, 'completed': false, 'userId': 1}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return TodoModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add todo');
    }
  }

  // Put Update Todo
  // PUT: Update Todo
  Future<TodoModel> updateTodo(TodoModel todo) async {
    final response = await http.put(
      Uri.parse('$baseUrl/todos/${todo.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(todo.toJson()),
    );

    if (response.statusCode == 200) {
      return TodoModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update todo');
    }
  }

  // DELETE: Delete Todo
  Future<void> deleteTodo(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/todos/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete todo');
    }
  }
}
