class Variations {
  const Variations({
    required this.natural,
    required this.personal,
    required this.viral,
  });

  final String natural;
  final String personal;
  final String viral;

  factory Variations.fromJson(Map<String, dynamic> json) {
    String requireText(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw const FormatException(
          'The response did not include all three versions.',
        );
      }
      return value.trim();
    }

    return Variations(
      natural: requireText('natural'),
      personal: requireText('personal'),
      viral: requireText('viral'),
    );
  }

  String valueAt(int index) => switch (index) {
    0 => natural,
    1 => personal,
    _ => viral,
  };
}
