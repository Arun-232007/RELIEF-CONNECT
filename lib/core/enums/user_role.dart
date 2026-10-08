enum UserRole { affected, volunteer, ngo, admin }

extension UserRoleX on UserRole {
  String get value => name;
}
