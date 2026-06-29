/**
 * Analytics service - stub implementation
 *
 * Stubbed out during CLI simplification. All functions are no-ops
 * that preserve the original export signatures.
 */

export type AnalyticsMetadata_I_VERIFIED_THIS_IS_NOT_CODE_OR_FILEPATHS = never
export type AnalyticsMetadata_I_VERIFIED_THIS_IS_PII_TAGGED = never

export function initializeAnalyticsGates(): void {
  // No-op stub
}

export function initializeAnalyticsSink(): void {
  // No-op stub
}

export function stripProtoFields<V>(
  metadata: Record<string, V>,
): Record<string, V> {
  return metadata
}

type LogEventMetadata = { [key: string]: boolean | number | undefined }

export type AnalyticsSink = {
  logEvent: (eventName: string, metadata: LogEventMetadata) => void
  logEventAsync: (
    eventName: string,
    metadata: LogEventMetadata,
  ) => Promise<void>
}

export function attachAnalyticsSink(_newSink: AnalyticsSink): void {
  // No-op stub
}

export function logEvent(
  _eventName: string,
  _metadata: LogEventMetadata,
): void {
  // No-op stub
}

export async function logEventAsync(
  _eventName: string,
  _metadata: LogEventMetadata,
): Promise<void> {
  // No-op stub
}

export function _resetForTesting(): void {
  // No-op stub
}
