class Account {
  const Account({required this.id, required this.name, this.configDir});

  static const String defaultId = 'default';

  /// Null for the default account, which uses claude's own `~/.claude`.
  final String? configDir;
  final String id;
  final String name;

  bool get isDefault => id == defaultId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Account &&
          other.id == id &&
          other.name == name &&
          other.configDir == configDir;

  @override
  int get hashCode => Object.hash(id, name, configDir);
}
