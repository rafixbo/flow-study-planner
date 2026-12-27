class Formula {
  String id;
  String chapterId;
  String name;
  String latex; // formula text
  String variables; // explanation of variables
  bool isBookmarked;

  Formula({
    required this.id,
    required this.chapterId,
    required this.name,
    required this.latex,
    required this.variables,
    this.isBookmarked = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'chapterId': chapterId,
    'name': name,
    'latex': latex,
    'variables': variables,
    'isBookmarked': isBookmarked,
  };

  factory Formula.fromJson(Map<String, dynamic> j) => Formula(
    id: j['id'],
    chapterId: j['chapterId'],
    name: j['name'],
    latex: j['latex'],
    variables: j['variables'],
    isBookmarked: j['isBookmarked'] ?? false,
  );
}
