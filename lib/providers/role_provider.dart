import 'package:flutter/foundation.dart';

import '../models/user_role.dart';

/// Holds the active HiSkool user role for role-based navigation control.
class RoleProvider extends ChangeNotifier {
  RoleProvider({UserRole initialRole = UserRole.teacher}) : _role = initialRole;

  UserRole _role;

  UserRole get role => _role;
  bool get isAdmin => _role.isAdmin;

  /// Switches the active role and notifies listeners (including GoRouter).
  void setRole(UserRole nextRole) {
    if (_role == nextRole) {
      return;
    }
    _role = nextRole;
    notifyListeners();
  }

  /// Toggles between Teacher and School Admin roles.
  void toggleRole() {
    setRole(
      _role == UserRole.teacher ? UserRole.schoolAdmin : UserRole.teacher,
    );
  }
}

