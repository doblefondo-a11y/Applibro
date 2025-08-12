import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/db_helper.dart';
import '../models/book.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({Key? key}) : super(key: key);
  @override
  _ImportScreenState createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final DBHelper db = DBHelper();
  String _status = '';

  DateTime? tryParseDate(String s) {
    s = s.trim();
    try {
      return DateFormat('yyyy-MM-dd').parseStrict(s);
    } catch (_) {}
    try {
      return DateFormat('dd/MM/yyyy').parseStrict(s);
    } catch (_) {}
    final yr = RegExp(r'(20\d{2})');
    final m = yr.firstMatch(s);
    if (m != null) {
      try {
        return DateTime(int.parse(m.group(0)!));
      } catch (_) {}
    }
    return null;
  }

  Future<void> _import() async {
    final text = _ctrl.text;
    if (text.trim().isEmpty) return;
    final lines = text.split(RegExp(r'\r?\n')).map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    int imported = 0;
    for (final line in lines) {
      List<String> parts = line.split(RegExp(r'\s*\|\s*|\s*-\s*|\t|;'));
      String title = '';
      String author = '';
      String genre = '';
      DateTime? date;

      if (parts.length >= 4) {
        date = tryParseDate(parts[0]);
        title = parts[1];
        author = parts[2];
        genre = parts[3];
      } else if (parts.length == 3) {
        final maybeDate = tryParseDate(parts[0]);
        if (maybeDate != null) {
          date = maybeDate;
          title = parts[1];
          author = parts[2];
        } else {
          title = parts[0];
          author = parts[1];
          genre = parts[2];
        }
      } else if (parts.length == 2) {
        title = parts[0];
        author = parts[1];
      } else {
        final commas = line.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
        if (commas.length >= 3) {
          title = commas[0];
          author = commas[1];
          genre = commas[2];
          date = tryParseDate(commas.length > 3 ? commas[3] : '');
        } else {
          title = line;
        }
      }

      final book = Book(title: title, author: author, genre: genre, readDate: date);
      await db.insertBook(book);
      imported++;
    }

    setState(() {
      _status = 'Importados: $imported';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Importar desde texto')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const Text('Pega aquí la lista (una línea por libro). Soportado: "YYYY-MM-DD | Título | Autor | Género" o formatos similares.'),
            const SizedBox(height: 8),
            Expanded(
              child: TextField(
                controller: _ctrl,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton(onPressed: _import, child: const Text('Importar')),
                const SizedBox(width: 12),
                Text(_status),
              ],
            )
          ],
        ),
      ),
    );
  }
}
