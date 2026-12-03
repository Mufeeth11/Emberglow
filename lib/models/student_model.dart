/// Represents a student record for attendance tracking in HiSkool.
class StudentModel {
  const StudentModel({
    required this.id,
    required this.rollNo,
    required this.name,
    this.guardianPhone,
    this.isPresent = true,
  });

  final String id;
  final int rollNo;
  final String name;
  final String? guardianPhone;
  final bool isPresent;

  /// Returns a copy of this student with the provided fields updated.
  StudentModel copyWith({
    String? id,
    int? rollNo,
    String? name,
    String? guardianPhone,
    bool? isPresent,
  }) {
    return StudentModel(
      id: id ?? this.id,
      rollNo: rollNo ?? this.rollNo,
      name: name ?? this.name,
      guardianPhone: guardianPhone ?? this.guardianPhone,
      isPresent: isPresent ?? this.isPresent,
    );
  }

  /// Serializes this student to a JSON-compatible map for local storage.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'rollNo': rollNo,
      'name': name,
      'guardianPhone': guardianPhone,
      'isPresent': isPresent,
    };
  }

  /// Creates a [StudentModel] from a persisted JSON map.
  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] as String,
      rollNo: (json['rollNo'] as num).toInt(),
      name: json['name'] as String,
      guardianPhone: json['guardianPhone'] as String?,
      isPresent: json['isPresent'] as bool? ?? true,
    );
  }

  /// Default sample dataset with at least two missing guardian phone numbers
  /// to exercise null-safe rendering.
  static List<StudentModel> sampleStudents() {
    return const <StudentModel>[
      StudentModel(
        id: 'STU-101',
        rollNo: 1,
        name: 'Aarav Sharma',
        guardianPhone: '+91 98765 43210',
      ),
      StudentModel(
        id: 'STU-102',
        rollNo: 2,
        name: 'Diya Nair',
        guardianPhone: null,
      ),
      StudentModel(
        id: 'STU-103',
        rollNo: 3,
        name: 'Kabir Verma',
        guardianPhone: '+91 98111 22334',
      ),
      StudentModel(
        id: 'STU-104',
        rollNo: 4,
        name: 'Meera Iyer',
        guardianPhone: '+91 99001 55667',
      ),
      StudentModel(
        id: 'STU-105',
        rollNo: 5,
        name: 'Rohan Deshmukh',
        guardianPhone: null,
      ),
      StudentModel(
        id: 'STU-106',
        rollNo: 6,
        name: 'Sana Khan',
        guardianPhone: '+91 97450 88990',
      ),
      StudentModel(
        id: 'STU-107',
        rollNo: 7,
        name: 'Vikram Patel',
        guardianPhone: '+91 98220 11447',
      ),
      StudentModel(
        id: 'STU-108',
        rollNo: 8,
        name: 'Ananya Sen',
        guardianPhone: null,
      ),
      StudentModel(
        id: 'STU-109',
        rollNo: 9,
        name: 'Ishaan Kulkarni',
        guardianPhone: '+91 96325 74185',
      ),
      StudentModel(
        id: 'STU-110',
        rollNo: 10,
        name: 'Neha Menon',
        guardianPhone: '+91 94470 33221',
      ),
    ];
  }
}

