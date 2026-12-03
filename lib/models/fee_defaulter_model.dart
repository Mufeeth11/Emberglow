/// Represents a student with overdue school fees for the admin report.
class FeeDefaulterModel {
  const FeeDefaulterModel({
    required this.studentId,
    required this.rollNo,
    required this.studentName,
    required this.gradeSection,
    required this.amountDue,
    required this.overdueDays,
    this.guardianPhone,
  });

  final String studentId;
  final int rollNo;
  final String studentName;
  final String gradeSection;
  final double amountDue;
  final int overdueDays;
  final String? guardianPhone;

  static List<FeeDefaulterModel> sampleDefaulters() {
    return const <FeeDefaulterModel>[
      FeeDefaulterModel(
        studentId: 'STU-102',
        rollNo: 2,
        studentName: 'Diya Nair',
        gradeSection: 'Grade 10 - A',
        amountDue: 12500,
        overdueDays: 24,
        guardianPhone: null,
      ),
      FeeDefaulterModel(
        studentId: 'STU-105',
        rollNo: 5,
        studentName: 'Rohan Deshmukh',
        gradeSection: 'Grade 10 - A',
        amountDue: 8400,
        overdueDays: 15,
        guardianPhone: null,
      ),
      FeeDefaulterModel(
        studentId: 'STU-107',
        rollNo: 7,
        studentName: 'Vikram Patel',
        gradeSection: 'Grade 10 - A',
        amountDue: 18200,
        overdueDays: 42,
        guardianPhone: '+91 98220 11447',
      ),
      FeeDefaulterModel(
        studentId: 'STU-109',
        rollNo: 9,
        studentName: 'Ishaan Kulkarni',
        gradeSection: 'Grade 10 - A',
        amountDue: 6000,
        overdueDays: 9,
        guardianPhone: '+91 96325 74185',
      ),
    ];
  }
}

