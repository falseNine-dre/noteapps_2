class Note {
  final int id;
  final String title;
  final String description;

  Note({required this.id, required this.title, required this.description});

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: int.tryParse(json['id'].toString()) ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
  };
}
