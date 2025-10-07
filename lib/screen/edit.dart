import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/todo.dart';
import '../constants/colors.dart';

class EditTodoItemScreen extends StatefulWidget {
  final ToDo todo;
  final Function(ToDo) onSave;

  const EditTodoItemScreen({
    super.key,
    required this.todo,
    required this.onSave,
  });

  @override
  State<EditTodoItemScreen> createState() => _EditTodoItemState();
}

class _EditTodoItemState extends State<EditTodoItemScreen> {
  late TextEditingController _controller;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.todo.todoText);
    _selectedDate = widget.todo.doDate;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Todo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              final updatedTodo = ToDo(
                id: widget.todo.id,
                todoText: _controller.text,
                isDone: widget.todo.isDone,
                doDate: _selectedDate,
              );
              widget.onSave(updatedTodo);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Todo Text',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  _selectedDate == null
                      ? 'No date selected'
                      : 'Date: ${DateFormat.yMd().format(_selectedDate!)}',
                ),
                TextButton(
                  onPressed: () => _selectDate(context),
                  child: const Text('Select Date'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text('Completed'),
              value: widget.todo.isDone,
              onChanged: (value) {
                setState(() {
                  widget.todo.isDone = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}