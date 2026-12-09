class Agent {
  const Agent({
    required this.name,
    required this.role,
    required this.phone,
    required this.email,
    this.photoUrl,
  });

  final String name;
  final String role;
  final String phone;
  final String email;
  final String? photoUrl;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'ST';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  String get whatsappLink =>
      'https://wa.me/${phone.replaceAll(RegExp(r'[^0-9]'), '')}';

  String get phoneLink => 'tel:${phone.replaceAll(RegExp(r'[^0-9+]'), '')}';

  String get emailLink => 'mailto:$email';
}
