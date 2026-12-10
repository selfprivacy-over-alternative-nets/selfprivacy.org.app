/// Selects which matching recorded response to replay.
enum ReplayStrategy {
  /// Reuses the last matching response without consuming it.
  latest,

  /// Consumes matching responses in recording order, then throws on exhaustion.
  sequential,
}
