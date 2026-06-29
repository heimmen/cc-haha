/**
 * Analytics metadata - stub implementation
 *
 * Stubbed out during CLI simplification. Functions return default/minimal values.
 */

export type AnalyticsMetadata_I_VERIFIED_THIS_IS_NOT_CODE_OR_FILEPATHS = never
export type AnalyticsMetadata_I_VERIFIED_THIS_IS_PII_TAGGED = never

export function sanitizeToolNameForAnalytics(
  toolName: string,
): AnalyticsMetadata_I_VERIFIED_THIS_IS_NOT_CODE_OR_FILEPATHS {
  return toolName as AnalyticsMetadata_I_VERIFIED_THIS_IS_NOT_CODE_OR_FILEPATHS
}

export function isToolDetailsLoggingEnabled(): boolean {
  return false
}

export function isAnalyticsToolDetailsLoggingEnabled(
  _mcpServerType: string | undefined,
  _mcpServerBaseUrl: string | undefined,
): boolean {
  return false
}

export function mcpToolDetailsForAnalytics(
  _toolName: string,
  _mcpServerType: string | undefined,
  _mcpServerBaseUrl: string | undefined,
): Record<string, never> {
  return {}
}

export function extractMcpToolDetails(
  _toolName: string,
): undefined {
  return undefined
}

export function extractSkillName(
  _toolName: string,
  _input: unknown,
): AnalyticsMetadata_I_VERIFIED_THIS_IS_NOT_CODE_OR_FILEPATHS | undefined {
  return undefined
}

export function extractToolInputForTelemetry(
  _input: unknown,
): string | undefined {
  return undefined
}

export function getFileExtensionForAnalytics(
  _filePath: string,
): AnalyticsMetadata_I_VERIFIED_THIS_IS_NOT_CODE_OR_FILEPATHS | undefined {
  return undefined
}

export function getFileExtensionsFromBashCommand(
  _command: string,
  _simulatedSedEditFilePath?: string,
): AnalyticsMetadata_I_VERIFIED_THIS_IS_NOT_CODE_OR_FILEPATHS | undefined {
  return undefined
}

export type EnvContext = Record<string, unknown>
export type ProcessMetrics = Record<string, unknown>
export type EventMetadata = Record<string, unknown>
export type EnrichMetadataOptions = Record<string, unknown>
export type FirstPartyEventLoggingCoreMetadata = Record<string, unknown>
export type FirstPartyEventLoggingMetadata = Record<string, unknown>

export async function getEventMetadata(
  _options: EnrichMetadataOptions = {},
): Promise<EventMetadata> {
  return {}
}

export function to1PEventFormat(
  _metadata: EventMetadata,
  _userMetadata: Record<string, unknown>,
  _additionalMetadata: Record<string, unknown> = {},
): FirstPartyEventLoggingMetadata {
  return {}
}
