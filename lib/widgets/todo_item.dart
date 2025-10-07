import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:todo_app/screen/edit.dart';

import '../model/todo.dart';
import '../constants/colors.dart';

class ToDoItem extends StatelessWidget {
  final ToDo todo;
  final onToDoChanged;
  final onDeleteItem;
  final onEditItem;

  const ToDoItem({
    super.key,
    required this.todo,
    required this.onToDoChanged,
    required this.onDeleteItem,
    required this.onEditItem
  });

  @override
  Widget build(BuildContext context) {
    DateTime dateTime = DateTime.parse('${todo.doDate}');
    String formatedDate = DateFormat('MM/dd/yyyy').format(dateTime);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: ListTile(
        onTap: () {
          onToDoChanged(todo);
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        tileColor: kCardColor,
        leading: Icon(
          todo.isDone ? Icons.check_box : Icons.check_box_outline_blank,
          color: Colors.white54,
        ),
        title: Column(
          children: [
            Text(
              todo.todoText!,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                decoration: todo.isDone ? TextDecoration.lineThrough : null,
              ),
            ),
            Text(
              formatedDate,
              style: const TextStyle(color: Colors.white70),
            )
          ],
        ),
        trailing: Container(
            padding: const EdgeInsets.all(0),
            margin: const EdgeInsets.symmetric(vertical: 12),
            height: 35,
            width: 35,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
            ),
            child: PopupMenuButton(
              icon: const Icon(
                Icons.more_vert,
                color: Colors.white70,
              ),
              color: Colors.white70,
              onSelected: (value) {
                if (value == 'edit') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditTodoItemScreen(
                        todo: todo,
                        onSave: (editedTodo) {
                          onEditItem(editedTodo);
                        },
                      ),
                    ),
                  );
                } else if (value == 'delete') {
                  // Handle delete action
                  onDeleteItem(todo.id);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit),
                    title: Text('Edit'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete),
                    title: Text('Delete'),
                  ),
                ),
              ],
            )),
      ),
    );
  }
}
