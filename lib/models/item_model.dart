class LentItem {
  final String id;
  String name;
  String borrower;
  String borrowerContact;
  DateTime borrowedDate;
  DateTime dueDate;
  String notes;
  String? imagePath;
  bool isReturned;
  String condition;

  LentItem({
    required this.id,
    required this.name,
    required this.borrower,
    this.borrowerContact = '',
    required this.borrowedDate,
    required this.dueDate,
    this.notes = '',
    this.imagePath,
    this.isReturned = false,
    this.condition = 'Good',
  });

  bool get isOverdue => !isReturned && DateTime.now().isAfter(dueDate);

  int get daysLeft => dueDate.difference(DateTime.now()).inDays;

  double get progressValue {
    final total = dueDate.difference(borrowedDate).inDays;
    if (total <= 0) return 1.0;
    final elapsed = DateTime.now().difference(borrowedDate).inDays;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'borrower': borrower,
    'borrowerContact': borrowerContact,
    'borrowedDate': borrowedDate.toIso8601String(),
    'dueDate': dueDate.toIso8601String(),
    'notes': notes,
    'imagePath': imagePath,
    'isReturned': isReturned,
    'condition': condition,
  };

  factory LentItem.fromJson(Map<String, dynamic> json) => LentItem(
    id: json['id'],
    name: json['name'],
    borrower: json['borrower'],
    borrowerContact: json['borrowerContact'] ?? '',
    borrowedDate: DateTime.parse(json['borrowedDate']),
    dueDate: DateTime.parse(json['dueDate']),
    notes: json['notes'] ?? '',
    imagePath: json['imagePath'],
    isReturned: json['isReturned'] ?? false,
    condition: json['condition'] ?? 'Good',
  );
}
