import { readFile } from 'node:fs/promises'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import mysql from 'mysql2/promise'
import 'dotenv/config'

const INIT_SQL = path.join(path.dirname(fileURLToPath(import.meta.url)), '../data/cloud_init.sql')
const MIGRATION_DIR = path.join(path.dirname(fileURLToPath(import.meta.url)), '../data/migrations')

const connectionOptions = {
  host: process.env.DB_HOST || process.env.MYSQLHOST || '127.0.0.1',
  port: Number(process.env.DB_PORT || process.env.MYSQLPORT || 3306),
  user: process.env.DB_USER || process.env.MYSQLUSER,
  password: process.env.DB_PASSWORD || process.env.MYSQLPASSWORD,
  database: process.env.DB_NAME || process.env.MYSQLDATABASE,
  charset: 'utf8mb4',
  // MySQL 8 默认使用 caching_sha2_password；非 TLS 连接下需允许取回公钥，否则本机与云端都会握手失败
  allowPublicKeyRetrieval: true,
  ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: false } : undefined,
}

export const pool = mysql.createPool({
  ...connectionOptions,
  waitForConnections: true,
  connectionLimit: Number(process.env.DB_CONNECTION_LIMIT || 10),
  dateStrings: true,
  namedPlaceholders: true,
})

/** 首次部署到空库时自动建表并导入示例数据（设 AUTO_INIT=false 可关闭） */
export async function ensureDatabase() {
  if (process.env.AUTO_INIT === 'false') return
  const conn = await mysql.createConnection({ ...connectionOptions, multipleStatements: true })
  try {
    let needInit = false
    try {
      const [rows] = await conn.query('SELECT COUNT(*) AS total FROM ancient_books')
      needInit = Number(rows[0].total) === 0
    } catch (err) {
      if (err.code !== 'ER_NO_SUCH_TABLE') throw err
      needInit = true
    }
    if (!needInit) return
    const sql = await readFile(INIT_SQL, 'utf8')
    await conn.query(sql)
    console.log('[server] 空数据库已自动完成建表与数据导入')
  } finally {
    await conn.end()
  }
}

/**
 * 已上线库的结构与数据补丁：每次启动执行，语句本身幂等
 * 001 新增“排序纪年”列（列已存在则跳过，避免 ALTER 报错）
 * 002 补充人物关联数据（INSERT IGNORE，主键覆盖，可重复执行）
 * 003 规范研究解读的发表出处（UPDATE，幂等）
 * 004 补齐关键人物著述责任（INSERT IGNORE，幂等）
 */
export async function ensureSchema() {
  const conn = await mysql.createConnection({ ...connectionOptions, multipleStatements: true })
  try {
    const [columns] = await conn.query(
      `SELECT COUNT(*) AS total FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'historical_events' AND COLUMN_NAME = '排序纪年'`,
    )
    if (Number(columns[0].total) === 0) {
      await conn.query(await readFile(path.join(MIGRATION_DIR, '001_event_sort_year.sql'), 'utf8'))
      console.log('[server] 已为 historical_events 增加排序纪年列并回填')
    }
    await conn.query(await readFile(path.join(MIGRATION_DIR, '002_person_enrichment.sql'), 'utf8'))
    await conn.query(await readFile(path.join(MIGRATION_DIR, '003_wording.sql'), 'utf8'))
    await conn.query(await readFile(path.join(MIGRATION_DIR, '004_data_extras.sql'), 'utf8'))
    await conn.query(await readFile(path.join(MIGRATION_DIR, '005_interpretation_source.sql'), 'utf8'))
  } catch (err) {
    console.error('[server] 数据库补丁执行失败：', err.message)
  } finally {
    await conn.end()
  }
}

/** 执行查询，返回行数组 */
export async function query(sql, params = []) {
  const [rows] = await pool.query(sql, params)
  return rows
}

/** 执行查询，返回首行或 null */
export async function queryOne(sql, params = []) {
  const rows = await query(sql, params)
  return rows[0] ?? null
}

/** 标量计数 */
export async function count(sql, params = []) {
  const row = await queryOne(sql, params)
  if (!row) return 0
  return Number(Object.values(row)[0] ?? 0)
}