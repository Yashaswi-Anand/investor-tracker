/// One screen of the first-run introduction.
final class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.body,
    this.imageUrl,
  });

  final String title;
  final String body;

  /// Optional: a slide without an image shows the app logo instead.
  final String? imageUrl;
}

/// A home-screen section, in the order the config lists them.
final class HomeSection {
  const HomeSection({required this.id, this.visible = true, this.flag});

  /// Matches a section this build knows how to draw. Unknown ids are
  /// skipped, so the server can list a section before the app that draws it
  /// has shipped.
  final String id;
  final bool visible;

  /// A feature flag that must also be on for the section to show.
  final String? flag;
}
