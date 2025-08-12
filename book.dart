class Book {
  int? id;
  String title;
  String author;
  String genre;
  DateTime? readDate;

  Book({this.id, required this.title, required this.author, required this.genre, this.readDate});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'genre': genre,
      'readDate': readDate?.toIso8601String(),
    };
  }

  factory Book.fromMap(Map<String, dynamic> m) {
    return Book(
      id: m['id'] as int?,
      title: m['title'] ?? '',
      author: m['author'] ?? '',
      genre: m['genre'] ?? '',
      readDate: m['readDate'] != null ? DateTime.parse(m['readDate']) : null,
    );
  }
}
