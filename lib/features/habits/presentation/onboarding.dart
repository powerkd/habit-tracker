/// Whether the lightweight first-launch welcome shows instead of
/// the plain empty state: only when it has never been seen and
/// there are no habits. Existing users (habits already present,
/// including earlier this session before a delete-all) never see
/// it; main() also persists the seen flag for them at startup.
bool shouldShowOnboarding({
  required bool onboardingSeen,
  required bool hasHabits,
  required bool sawHabitsThisSession,
}) {
  return !onboardingSeen && !hasHabits && !sawHabitsThisSession;
}
