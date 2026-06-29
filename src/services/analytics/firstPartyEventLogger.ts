/**
 * First party event logger - stub implementation
 *
 * Stubbed out during CLI simplification.
 */
export function is1PEventLoggingEnabled(): boolean {
  return false
}

export function logGrowthBookExperimentTo1P(
  _event: Record<string, unknown>,
): void {
  // No-op stub
}

export function logEventTo1P(
  _eventName: string,
  _metadata: Record<string, unknown>,
): void {
  // No-op stub
}

export function shutdown1PEventLogging(): Promise<void> {
  return Promise.resolve()
}
