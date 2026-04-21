/// Model data untuk user yang sedang login (hardcoded auth)
class User {
  final String username;
  final String displayName;

  const User({
    required this.username,
    required this.displayName,
  });
}

/// Daftar akun yang diperbolehkan login.
/// Tidak ada registrasi untuk mencegah penggunaan token AI berlebihan.
class AuthCredentials {
  static const List<Map<String, String>> accounts = [
    {
      'username': 'admin',
      'password': 'delcom2026',
      'displayName': 'Administrator',
    },
    {
      'username': 'dosen',
      'password': 'praktikum9',
      'displayName': 'Dosen Penguji',
    },
  ];

  /// Memvalidasi username dan password.
  /// Mengembalikan [User] jika valid, null jika tidak.
  static User? validate(String username, String password) {
    for (final acc in accounts) {
      if (acc['username'] == username && acc['password'] == password) {
        return User(
          username: acc['username']!,
          displayName: acc['displayName']!,
        );
      }
    }
    return null;
  }
}
