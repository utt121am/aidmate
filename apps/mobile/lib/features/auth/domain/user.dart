class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.identifier,
    this.isDemo = false,
  });

  final String id;
  final String name;
  final String identifier;
  final bool isDemo;
}
