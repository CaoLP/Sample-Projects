enum AccessRole {
  citizen,
  environmentalManager,
}

extension AccessRoleLabel on AccessRole {
  String get title {
    switch (this) {
      case AccessRole.citizen:
        return 'Người dân';
      case AccessRole.environmentalManager:
        return 'Cục quản lý môi trường';
    }
  }

  bool get canControlPump => this == AccessRole.environmentalManager;
}
