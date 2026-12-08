import 'package:flutter/material.dart';

import '../models/todo_model.dart';
import '../services/todo_api_service.dart';

class TodoProvider extends ChangeNotifier {
  final TodoApiService _apiService = TodoApiService();

  List<TodoModel> _todos = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<TodoModel> get todos => _todos;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  int get totalTodos => _todos.length;

  int get completedTodos => _todos.where((todo) => todo.completed).length;

  int get pendingTodos => _todos.where((todo) => !todo.completed).length;

  // Find Todo by ID
  TodoModel? getTodoById(int id) {
    try {
      return _todos.firstWhere((todo) => todo.id == id);
    } catch (_) {
      return null;
    }
  }

  // GET Todos
  Future<void> fetchTodos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _todos = await _apiService.getTodos();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // POST Todo
  Future<void> addTodo(String title) async {
    final newTodo = await _apiService.addTodo(title);

    _todos.insert(0, newTodo);
    notifyListeners();
  }

  // PUT Todo
  Future<void> updateTodo(TodoModel todo) async {
    final updatedTodo = await _apiService.updateTodo(todo);

    final index = _todos.indexWhere((item) => item.id == todo.id);

    if (index != -1) {
      _todos[index] = updatedTodo;
      notifyListeners();
    }
  }

  // Toggle Completed / Pending
  Future<void> toggleTodo(TodoModel todo) async {
    final updatedTodo = todo.copyWith(completed: !todo.completed);

    await updateTodo(updatedTodo);
  }

  // DELETE Todo
  Future<void> deleteTodo(int id) async {
    await _apiService.deleteTodo(id);

    _todos.removeWhere((todo) => todo.id == id);
    notifyListeners();
  }
}
