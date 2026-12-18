/** 统一的 API 错误类型 */
export class ApiError extends Error {
  constructor(status, code, message) {
    super(message)
    this.status = status
    this.code = code
  }
}

export function notFound(message = '未找到请求的资源') {
  return new ApiError(404, 'NOT_FOUND', message)
}

export function badRequest(message = '请求参数不合法') {
  return new ApiError(400, 'BAD_REQUEST', message)
}

/** 包裹 async 路由，把异常交给错误中间件 */
export function wrap(handler) {
  return (req, res, next) => Promise.resolve(handler(req, res, next)).catch(next)
}

/** 解析正整数查询参数 */
export function intParam(value, fallback, { min = 1, max = Number.MAX_SAFE_INTEGER } = {}) {
  const n = Number.parseInt(String(value ?? ''), 10)
  if (!Number.isFinite(n)) return fallback
  return Math.min(Math.max(n, min), max)
}

/** 转义 LIKE 通配符，供参数化查询使用 */
export function likeEscape(text) {
  return String(text).replace(/[\\%_]/g, (ch) => `\\${ch}`)
}

/** 解析逗号分隔的多值查询参数 */
export function listParam(value) {
  if (!value) return []
  return String(value)
    .split(',')
    .map((item) => item.trim())
    .filter(Boolean)
}