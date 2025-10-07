import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/constants/colors.dart';
import 'package:todo_app/model/todo.dart';

class NewTodoItem extends StatefulWidget {
  const NewTodoItem({super.key});

  @override
  State<NewTodoItem> createState() => _NewTodoItemState();
}

class _NewTodoItemState extends State<NewTodoItem> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  var _isLoading = false;
  DateTime? _selectedDate;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime(2030));

    if (pickedDate == null) return;

    setState(() {
      _selectedDate = pickedDate;
    });
  }

  Future<void> _addTodoItem(String todoText, DateTime doDate) async {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) return;
    _formKey.currentState!.save();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Authentication required. Please login.')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final url = Uri.parse("http://10.0.2.2:3000/api/todo");
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Added 'Bearer'
        },
        body: json.encode({
          'todoText': todoText,
          'isDone': false,
          'doDate': doDate.toUtc().toIso8601String()
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = json.decode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Todo added Successfully')));
        _controller.clear();
        final newTodo = ToDo.fromJson(responseData['newTodo']);
        Navigator.of(context).pop(newTodo);
      } else {
        throw Exception('Failed to add your your todo!');
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add todo: ${error.toString()}'),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(
          color: Colors.white, // Change back button color
          size: 25, // Change size
        ),
        centerTitle: true,
        title: const Text(
          'Add your new todo',
          style: TextStyle(color: kPrimaryColor),
        ),
        backgroundColor: kSignInUpScaffoldColor,
      ),
      backgroundColor: kScaffoldColor,
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Image.asset(
              'assets/images/todo.png',
              width: 250,
              height: 250,
            ),
            Center(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextFormField(
                      style: const TextStyle(color: Colors.white70),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: kTextFieldColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(width: 2, color: Colors.black),
                        ),
                        labelStyle: const TextStyle(color: kPrimaryColor),
                        labelText: "Title",
                      ),
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please say what you want to do.";
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _controller.text = value!;
                      },
                      controller: _controller,
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            _selectedDate == null
                                ? "No date selected"
                                : "Picked Date: ${DateFormat('MM/dd/yyyy').format(_selectedDate!)}",
                            style: const TextStyle(color: kPrimaryColor),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _selectDate(context),
                          child: const Text(
                            'Select Date',
                            style: TextStyle(
                                color: kButtonColor,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: GestureDetector(
        onTap: () {
          if (_selectedDate == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please select a date')),
            );
            return;
          }
          _addTodoItem(_controller.text, _selectedDate!);
        },
        child: Container(
          height: 36,
          width: 124,
          decoration: BoxDecoration(
            color: kButtonColor,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  _isLoading ? "Adding..." : "Add",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Icon(Icons.add)
              ],
            ),
          ),
        ),
      ),
    );
  }
}
