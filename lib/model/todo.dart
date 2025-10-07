class ToDo {
  String? id;
  String? todoText;
  bool isDone;
  DateTime? doDate;

  ToDo({
    required this.id,
    required this.todoText,
    this.doDate,
    this.isDone = false,
  });

  factory ToDo.fromJson(Map<String, dynamic> json) {
    return ToDo(
        id: json['_id'],
        todoText: json['todoText'],
        isDone: json['isDone'],
        doDate: DateTime.parse(json['doDate']));
  }
}
