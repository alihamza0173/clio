import '../../domain/entities/account.dart';

class AccountModel extends Account {
  const AccountModel({required super.id, required super.name, super.configDir});

  factory AccountModel.fromEntity(Account account) => AccountModel(
    id: account.id,
    name: account.name,
    configDir: account.configDir,
  );

  factory AccountModel.fromJson(Map<String, dynamic> json) => AccountModel(
    id: json['id'] as String,
    name: json['name'] as String,
    configDir: json['configDir'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'configDir': configDir,
  };
}
