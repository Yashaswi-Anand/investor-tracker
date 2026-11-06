import '../../l10n/gen/app_localizations.dart';
import '../errors/failure.dart';

/// The reader-facing sentence for a failure. Logs keep the detail.
String failureText(AppLocalizations l10n, Object? failure) => switch (failure) {
  NetworkFailure() => l10n.errorNetwork,
  ServerFailure() || ParseFailure() => l10n.errorServer,
  _ => l10n.errorGeneric,
};
