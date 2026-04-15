/// App-wide constants. Edit these to match your institution's details.
class AppConstants {
  AppConstants._();

  // ---------------------------------------------------------------------------
  // Firebase Hosting
  // ---------------------------------------------------------------------------
  /// The root URL of the Firebase Hosting site that serves the student public
  /// profile pages.  QR codes in the PDF ID card will encode paths under this.
  static const String firebaseHostingBase =
      'https://chaatra-pramaanadhaar-v1.web.app';

  /// Builds the public student profile URL for a given Firestore document ID.
  static String studentProfileUrl(String studentId) =>
      '$firebaseHostingBase/student/$studentId';

  // ---------------------------------------------------------------------------
  // Institution Details  (visible on the PDF ID card)
  // ---------------------------------------------------------------------------
  static const String institutionName = 'Chaatra PramaanAdhaar Vidyalaya';
  static const String institutionNameHi = 'छात्र प्रमाणाधार विद्यालय';

  /// Fallback campus name when the student record has none.
  static const String defaultCampusName = 'Main Campus';
}
