// 简化版分析服务存根实现
// 用于替换完整的分析服务，减少依赖和复杂度

/**
 * 分析服务存根实现
 * 提供与完整分析服务兼容的接口，但大部分功能为空实现
 */

// 分析事件日志存根
export const logEvent = (...args: any[]) => {
  // 空实现，不执行任何操作
  // 在生产环境中可以添加简单的控制台日志用于调试
  if (process.env.DEBUG_ANALYTICS === '1') {
    console.debug('[Analytics stub] Event logged:', args[0]);
  }
};

// 分析元数据标记 - 空实现
export type AnalyticsMetadata_I_VERIFIED_THIS_IS_NOT_CODE_OR_FILEPATHS = any;
export type AnalyticsMetadata_I_VERIFIED_THIS_IS_PII_TAGGED = any;

// Growthbook 功能标志存根
export const getFeatureValue_CACHED_MAY_BE_STALE = (key: string, defaultValue: any) => {
  // 总是返回默认值
  if (process.env.DEBUG_ANALYTICS === '1') {
    console.debug(`[Analytics stub] Feature flag "${key}": using default value`, defaultValue);
  }
  return defaultValue;
};

// 简化版 Growthbook 客户端
export const growthbookClient = {
  setAttributes: (attrs: any) => {},
  setFeatures: (features: any) => {},
  isOn: (key: string) => false,
  getFeatureValue: (key: string, defaultValue: any) => defaultValue,
};

// 初始化存根 - 空实现
export const initializeAnalytics = () => {
  if (process.env.DEBUG_ANALYTICS === '1') {
    console.debug('[Analytics stub] Analytics initialized (stub)');
  }
};

// 其他常见分析函数存根
export const trackError = (error: Error, context?: any) => {
  if (process.env.DEBUG_ANALYTICS === '1') {
    console.debug('[Analytics stub] Error tracked:', error.message, context);
  }
};

export const trackPerformance = (metric: string, value: number, tags?: any) => {
  if (process.env.DEBUG_ANALYTICS === '1') {
    console.debug(`[Analytics stub] Performance metric "${metric}": ${value}`, tags);
  }
};

// 默认导出
export default {
  logEvent,
  getFeatureValue_CACHED_MAY_BE_STALE,
  growthbookClient,
  initializeAnalytics,
  trackError,
  trackPerformance,
};

// 索引文件兼容性
export * from './analytics-stub.js';