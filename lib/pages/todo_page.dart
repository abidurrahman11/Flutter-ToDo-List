import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:test_app/data/database.dart';
import 'package:test_app/util/dialog_box.dart';
import 'package:test_app/util/todo_tile.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {

  final _mybox = Hive.box('mybox'); // ref to hive box

  ToDoDatabase db = ToDoDatabase();

  @override
  void initState() {
    // if first time ever opened, load dafault data
    if (_mybox.get("TODOLIST") == null) {
      db.createInitialData();
    } else {
      db.loadData();
    }
    super.initState();
  }

  final _controller = TextEditingController();

  void checkBoxChanged (bool? value, int index ) {
    setState(() {
      db.toDoList[index][1] = !db.toDoList[index][1];
    });
    db.updateDatabase();
  }

  void saveNewTask() {
    setState(() {
      String text = _controller.text;
      if (text.isNotEmpty) {
        db.toDoList.add([_controller.text, false]);
        _controller.clear();
        Navigator.of(context).pop();
      }
    });
    db.updateDatabase();
  }

  void createNewTask() {
    showDialog(
      context: context,
      builder: (context) {
        return DialogBox(
          controller: _controller,
          onSave: saveNewTask,
          onCancel: () => Navigator.of(context).pop(),
        );
      },
    );
  }

  void deleteTask(int index) {
    setState(() {
      db.toDoList.removeAt(index);
    });
    db.updateDatabase();
  }

  void editTask(int index) {
    _controller.text = db.toDoList[index][0];
    showDialog(
      context: context,
      builder: (context) {
        return DialogBox(
          controller: _controller,
          onSave: () => saveEdits (index),
          onCancel: () => Navigator.of(context).pop(),
        );
      }
    );
  }

  void saveEdits(int index) {
    String text = _controller.text;
    setState(() {
      db.toDoList[index][0] = text;
      _controller.clear();
      Navigator.of(context).pop();
    });
    db.updateDatabase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[200],
      appBar: AppBar(
        title: Text("TO DO"),
        backgroundColor: Colors.blue[800],
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: createNewTask,
        child: Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: db.toDoList.length,
        itemBuilder: (context, index) {
          return TodoTile(
            taskName: db.toDoList[index][0],
            taskCompleted: db.toDoList[index][1],
            onChanged: (value) => checkBoxChanged(value, index),
            deleteTask: (context) => deleteTask(index),
            editTask: (context) => editTask(index),
          );
        },
      ),
    );
  }
}