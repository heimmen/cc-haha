/**
 * GrowthBook feature flags - stub implementation
 *
 * Stubbed out during CLI simplification. All functions return default values.
 */

export type GrowthBookUserAttributes = Record<string, unknown>

export function getApiBaseUrlHost(): string | undefined {
  return undefined
}

export function getGrowthBookConfigOverrides(): Record<string, unknown> {
  return {}
}

export function getAllGrowthBookFeatures(): Record<string, unknown> {
  return {}
}

export function setGrowthBookConfigOverride(
  _feature: string,
  _value: unknown,
): void {
  // No-op stub
}

export function clearGrowthBookConfigOverrides(): void {
  // No-op stub
}

export function onGrowthBookRefresh(
  _listener: () => void | Promise<void>,
): () => void {
  return () => {}
}

export function hasGrowthBookEnvOverride(_feature: string): boolean {
  return false
}

export async function initializeGrowthBook(): Promise<null> {
  return null
}

export async function getFeatureValue_DEPRECATED<T>(
  _feature: string,
  defaultValue: T,
): Promise<T> {
  return defaultValue
}

export function getFeatureValue_CACHED_MAY_BE_STALE<T>(
  _feature: string,
  defaultValue: T,
): T {
  return defaultValue
}

export function getFeatureValue_CACHED_WITH_REFRESH<T>(
  _feature: string,
  defaultValue: T,
  _refreshIntervalMs: number,
): T {
  return defaultValue
}

export function checkStatsigFeatureGate_CACHED_MAY_BE_STALE(
  _gate: string,
): boolean {
  return false
}

export async function checkSecurityRestrictionGate(
  _gate: string,
): Promise<boolean> {
  return false
}

export async function checkGate_CACHED_OR_BLOCKING(
  _gate: string,
): Promise<boolean> {
  return false
}

export function refreshGrowthBookAfterAuthChange(): void {
  // No-op stub
}

export function resetGrowthBook(): void {
  // No-op stub
}

export async function refreshGrowthBookFeatures(): Promise<void> {
  // No-op stub
}

export function setupPeriodicGrowthBookRefresh(): void {
  // No-op stub
}

export function stopPeriodicGrowthBookRefresh(): void {
  // No-op stub
}

export async function getDynamicConfig_BLOCKS_ON_INIT<T>(
  _configName: string,
  defaultValue: T,
): Promise<T> {
  return defaultValue
}

export function getDynamicConfig_CACHED_MAY_BE_STALE<T>(
  _configName: string,
  defaultValue: T,
): T {
  return defaultValue
}
