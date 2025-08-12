import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/book.dart';
import 'import_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DBHelper db = DBHelper();
  List<Book> books = [];
  String search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future _load() async {
    final b = await db.getAllBooks(query: search);
    setState(() => books = b);
  }

  Widget _buildItem(Book b) {
    final dateStr = b.readDate != null ? DateFormat('yyyy-MM-dd').format(b.readDate!) : '-';
    return ListTile(
      title: Text(b.title.isEmpty ? '(sin título)' : b.title),
      subtitle: Text('${b.author} • ${b.genre}'),
      trailing: Text(dateStr),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis libros')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(hintText: 'Buscar por título o autor'),
                    onChanged: (v) {
                      search = v;
                      _load();
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.upload_file),
                  onPressed: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => const ImportScreen()));
                    _load();
                  },
                )
              ],
            ),
          ),
          Expanded(child: ListView.builder(itemCount: books.length, itemBuilder: (_, i) => _buildItem(books[i])))
        ],
      ),
    );
  }
}
