import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'package:todo_app/screen/auth.dart';
import 'package:todo_app/widgets/main_drawer.dart';
import 'package:todo_app/screen/new_todo_item.dart';
import '../model/todo.dart';
import '../constants/colors.dart';
import '../widgets/todo_item.dart';

class Home extends StatefulWidget {
  const Home({super.key, required this.username});
  final String username;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  var _controller = TextEditingController();
  List<ToDo> _allTodos = [];
  List<ToDo> _foundToDo = [];
  late String _username;
  bool _isLoading = false;

  Future<void> _editTodo(ToDo todo) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = Uri.parse("http://10.0.2.2:3000/api/todo/${todo.id}");
      final response = await http.patch(url,
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token"
          },
          body:
              json.encode({"todoText": todo.todoText, "doDate": todo.doDate}));
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        setState(() {
          final index = _foundToDo.indexWhere((t) => t.id == todo.id);
          if (index != -1) {
            _foundToDo[index] = ToDo.fromJson(responseData['updatedTodo']);
            _allTodos = List.from(_foundToDo);
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Todo updated successfully')),
        );
      } else {
        throw Exception('Failed to update todo');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating todo: ${e.toString()}')),
      );
    }
  }

  Future<List<ToDo>> _fetchTodos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = Uri.parse("http://10.0.2.2:3000/api/todo");
      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token"
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> todos = data['todos']; // Access the todos array
        return todos.map((item) => ToDo.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load todos: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching todos: $e');
      throw Exception("Failed to load todos: ${e.toString()}");
    }
  }

  Future<void> _loadTodos() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final fetchedTodos = await _fetchTodos();
      setState(() {
        _allTodos = fetchedTodos;
        _foundToDo = fetchedTodos;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading todos: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _username = widget.username;
    _verifyToken();
    _loadTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: tdBGColor,
      backgroundColor: kScaffoldColor,
      appBar: _buildAppBar(),
      drawer: MainDrawer(onLogout: _logout),
      body: Stack(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 15,
            ),
            child: Column(
              children: [
                searchBox(),
                const SizedBox(height: 20),
                _header(),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _foundToDo.isEmpty
                          ? const Center(
                              child: Text(
                                'No todos found',
                                style: TextStyle(color: kPrimaryColor),
                              ),
                            )
                          : ListView.builder(
                              itemCount: _foundToDo.length,
                              itemBuilder: (context, index) {
                                return ToDoItem(
                                  key: ValueKey(_foundToDo[index].id),
                                  todo: _foundToDo[index],
                                  onToDoChanged: _handleToDoChange,
                                  onDeleteItem: _deleteToDoItem,
                                  onEditItem: _editTodo,
                                );
                              },
                            ),
                )
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newTodo = await Navigator.of(context).push<ToDo>(
              MaterialPageRoute(builder: (ctx) => const NewTodoItem()));
          if (newTodo != null) {
            setState(() {
              _allTodos.add(newTodo);
            });
          }
        },
        backgroundColor: kButtonColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        child: const Icon(
          Icons.add,
          color: Colors.black,
        ),
      ),
    );
  }

  Future<void> _verifyToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (ctx) => const AuthScreen()),
          );
        }
      }
      // You might want to add token validation with your backend here
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Session verification failed: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _logout() async {
    // 1. Clear all local authentication data
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AuthScreen()),
        (Route<dynamic> route) => false,
      );
    } catch (e) {
      debugPrint('Logout error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: ${e.toString()}')),
      );
    }
  }

  void _handleToDoChange(ToDo todo) {
    setState(() {
      todo.isDone = !todo.isDone;
    });
  }

  Future<void> _deleteToDoItem(String todoId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        print('No auth token found');
        return;
      }

      final url = Uri.parse('http://10.0.2.2:3000/api/todo/$todoId');

      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        setState(() {
          _allTodos.removeWhere((item) => item.id == todoId);
        });
      }
    } catch (e) {
      print('Error deleting todo: $e');
    }
  }

  void _runFilter(String enteredKeyword) {
    List<ToDo> results = [];
    if (enteredKeyword.isEmpty) {
      results = List.from(_allTodos);
    } else {
      results = _allTodos
          .where((item) => item.todoText!
              .toLowerCase()
              .contains(enteredKeyword.toLowerCase()))
          .toList();
    }

    setState(() {
      _foundToDo = results;
    });
  }

  Widget searchBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: kTextFieldColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextField(
        style: const TextStyle(color: Colors.white70),
        onChanged: (value) => _runFilter(value),
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(0),
          prefixIcon: Icon(
            Icons.search,
            color: kPrimaryColor,
            size: 20,
          ),
          prefixIconConstraints: BoxConstraints(
            maxHeight: 20,
            minWidth: 25,
          ),
          hintText: 'Search',
          hintStyle: TextStyle(
            color: kPrimaryColor,
          ),
        ),
        controller: _controller,
      ),
    );
  }

  Widget _header() {
    return Container(
      margin: const EdgeInsets.only(
        top: 30,
        bottom: 20,
      ),
      child: Column(
        children: [
          Text(
            'Welcome, $_username',
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: kPrimaryColor),
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            _foundToDo.isEmpty ? 'List Your Todos' : 'All your Todos',
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: kPrimaryColor),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: kSignInUpScaffoldColor,
      iconTheme: const IconThemeData(
        color: kPrimaryColor,
        size: 30,
      ),
      title: Container(
        margin: const EdgeInsets.only(left: 260),
        child: const CircleAvatar(
          backgroundImage: AssetImage('assets/images/hadi.jpg'),
          radius: 20,
        ),
      ),
    );
  }
}
