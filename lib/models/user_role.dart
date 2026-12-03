/// Active user role in HiSkool used for role-based navigation guards.
enum UserRole {
  teacher('Teacher'),
  schoolAdmin('School Admin');

  const UserRole(this.label);

  final String label;

  bool get isAdmin => this == UserRole.schoolAdmin;
}

