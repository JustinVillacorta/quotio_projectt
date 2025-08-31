/// User roles within an organization
enum UserRole {
  owner,
  admin,
  editor,
  viewer,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.owner:
        return 'Owner';
      case UserRole.admin:
        return 'Administrator';
      case UserRole.editor:
        return 'Editor';
      case UserRole.viewer:
        return 'Viewer';
    }
  }

  String get description {
    switch (this) {
      case UserRole.owner:
        return 'Full access to all features and organization management';
      case UserRole.admin:
        return 'Manage users, templates, and organization settings';
      case UserRole.editor:
        return 'Create and edit quotes, templates, and clients';
      case UserRole.viewer:
        return 'View quotes and reports only';
    }
  }

  List<String> get permissions {
    switch (this) {
      case UserRole.owner:
        return [
          'manage_organization',
          'manage_users',
          'manage_billing',
          'manage_templates',
          'manage_clients',
          'manage_quotes',
          'view_reports',
          'manage_themes',
        ];
      case UserRole.admin:
        return [
          'manage_users',
          'manage_templates',
          'manage_clients',
          'manage_quotes',
          'view_reports',
          'manage_themes',
        ];
      case UserRole.editor:
        return [
          'manage_templates',
          'manage_clients',
          'manage_quotes',
          'view_reports',
        ];
      case UserRole.viewer:
        return [
          'view_reports',
        ];
    }
  }

  bool hasPermission(String permission) {
    return permissions.contains(permission);
  }
}
