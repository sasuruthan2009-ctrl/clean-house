/// Immutable representation of the active customer session.
///
/// Clean House defaults to privacy-first guest mode without mandatory sign-in.
class CustomerSessionState {
  const CustomerSessionState({
    required this.isAuthenticated,
    this.displayName,
    this.sessionDetail,
  });

  const CustomerSessionState.guest()
      : isAuthenticated = false,
        displayName = null,
        sessionDetail = null;

  final bool isAuthenticated;
  final String? displayName;
  final String? sessionDetail;

  bool get isGuest => !isAuthenticated;

  String get effectiveName {
    final trimmed = displayName?.trim() ?? '';
    if (trimmed.isNotEmpty) return trimmed;
    return isAuthenticated ? 'Clean House Member' : 'Guest Access';
  }

  String get initials {
    final trimmed = displayName?.trim() ?? '';
    if (trimmed.isEmpty) return isAuthenticated ? 'CH' : 'G';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}

/// Authorized booking summary returned for an authenticated customer session.
class AuthorizedBookingSummary {
  const AuthorizedBookingSummary({
    required this.bookingId,
    required this.bookingCode,
    required this.serviceTitle,
    required this.scheduledLabel,
    required this.statusLabel,
  });

  final String bookingId;
  final String bookingCode;
  final String serviceTitle;
  final String scheduledLabel;
  final String statusLabel;
}
