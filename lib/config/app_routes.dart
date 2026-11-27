abstract class AppRoutes {
  static const String initial = '/';
  static const String login = '/login';
  static const String search = '/search';
  static const String profile = '/profile';

  static const String me = 'me';
  static const String myProfile = '$profile/$me';

  static String profileOf(String login) =>
      '$profile/${login.isEmpty ? me : Uri.encodeComponent(login)}';
}
