#!/usr/bin/env node
/**
 * 本地 → 线上（Railway）数据同步脚本
 *
 * 作用：把本地 Workbench 里改过的数据同步到线上库（新增、修改；删除需显式开启）。
 * 说明：服务端每次请求都直接查库、没有缓存，所以同步完刷新页面即可看到，无需重启线上服务。
 *
 * 用法：
 *   node scripts/sync-remote.mjs                       预演，只打印差异，不写库
 *   node scripts/sync-remote.mjs --apply               实际写入线上库
 *   node scripts/sync-remote.mjs --apply --prune       同时删除线上多出来的行（本地已删）
 *   node scripts/sync-remote.mjs --table=ancient_books 只同步指定表（逗号分隔）
 *   node scripts/sync-remote.mjs --apply --ssl         连接需要 TLS 时开启
 *
 * 连接信息（二选一）：
 *   1. 环境变量 REMOTE_DB_URL=mysql://user:password@host:port/database
 *   2. server/.env.remote 文件，内容同上（参考 .env.remote.example）
 * 本地库连接沿用 server/.env 里的 DB_HOST / DB_PORT / DB_USER / DB_PASSWORD / DB_NAME。
 */
import { existsSync } from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import mysql from 'mysql2/promise'
import dotenv from 'dotenv'

const DIR = path.dirname(fileURLToPath(import.meta.url))
const SERVER_DIR = path.resolve(DIR, '..')

dotenv.config({ path: path.join(SERVER_DIR, '.env') })
const remoteEnvPath = path.join(SERVER_DIR, '.env.remote')
const remoteFileVars = existsSync(remoteEnvPath)
  ? dotenv.config({ path: remoteEnvPath, processEnv: {} }).parsed ?? {}
  : {}

/* ---------------- 参数 ---------------- */
const opts = { apply: false, prune: false, ssl: false, force: false, tables: [], remoteUrl: '' }

function printHelp() {
  console.log(`本地 → 线上数据同步

用法：
  node scripts/sync-remote.mjs [选项]

选项：
  --apply              实际写入线上库（不加则只预演、打印差异）
  --prune              删除线上多出来的行（本地已删除的记录）
  --table=a,b          只同步指定表
  --remote-url=URL     线上库连接串 mysql://user:pass@host:port/db
  --ssl                线上库要求 TLS 时开启
  --force              允许把本地库当作线上库同步（仅用于自测）
  -h, --help           显示本帮助

线上连接信息默认读取环境变量 REMOTE_DB_URL，或 server/.env.remote 文件。`)
}

const args = process.argv.slice(2)
for (let i = 0; i < args.length; i += 1) {
  const arg = args[i]
  const next = () => args[(i += 1)] ?? ''
  if (arg === '--apply') opts.apply = true
  else if (arg === '--prune') opts.prune = true
  else if (arg === '--ssl') opts.ssl = true
  else if (arg === '--force') opts.force = true
  else if (arg === '-h' || arg === '--help') {
    printHelp()
    process.exit(0)
  } else if (arg === '--table') opts.tables = next().split(',')
  else if (arg.startsWith('--table=')) opts.tables = arg.slice(8).split(',')
  else if (arg === '--remote-url') opts.remoteUrl = next()
  else if (arg.startsWith('--remote-url=')) opts.remoteUrl = arg.slice(13)
  else {
    console.error(`未知参数：${arg}（用 --help 查看用法）`)
    process.exit(1)
  }
}
opts.tables = opts.tables.map((item) => item.trim()).filter(Boolean)

/* ---------------- 连接配置 ---------------- */
function readVar(...names) {
  for (const name of names) {
    const value = process.env[name] ?? remoteFileVars[name]
    if (value !== undefined && String(value) !== '') return String(value)
  }
  return ''
}

function buildRemoteOptions() {
  const url = opts.remoteUrl || readVar('REMOTE_DB_URL', 'MYSQL_PUBLIC_URL', 'MYSQL_URL', 'DATABASE_URL')
  if (url) {
    const parsed = new URL(url)
    return {
      host: parsed.hostname,
      port: Number(parsed.port || 3306),
      user: decodeURIComponent(parsed.username),
      password: decodeURIComponent(parsed.password),
      database: parsed.pathname.replace(/^\//, ''),
    }
  }
  return {
    host: readVar('REMOTE_DB_HOST', 'MYSQLHOST'),
    port: Number(readVar('REMOTE_DB_PORT', 'MYSQLPORT') || 3306),
    user: readVar('REMOTE_DB_USER', 'MYSQLUSER'),
    password: readVar('REMOTE_DB_PASSWORD', 'MYSQLPASSWORD'),
    database: readVar('REMOTE_DB_NAME', 'MYSQLDATABASE'),
  }
}

const localOptions = {
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
}

const remoteOptions = buildRemoteOptions()

for (const key of ['host', 'user', 'database']) {
  if (!remoteOptions[key]) {
    console.error('缺少线上库连接信息。请在 server/.env.remote 里配置 REMOTE_DB_URL，或设置环境变量。')
    console.error('可参考 server/.env.remote.example。')
    process.exit(1)
  }
}

const useSsl = opts.ssl || readVar('REMOTE_DB_SSL') === 'true'
const sameTarget =
  String(localOptions.host) === String(remoteOptions.host) &&
  Number(localOptions.port) === Number(remoteOptions.port) &&
  String(localOptions.database) === String(remoteOptions.database)

if (sameTarget && !opts.force) {
  console.error('本地库与线上库指向同一个地址和库名，已停止以免自伤。确需自测请加 --force。')
  process.exit(1)
}

/* ---------------- 工具函数 ---------------- */
const qi = (name) => `\`${String(name).replace(/`/g, '``')}\``

/** 统一成可比较的标量：日期字符串化、数字转字符串、Buffer 转十六进制 */
function normalize(value) {
  if (value === null || value === undefined) return null
  if (value instanceof Date) return value.toISOString()
  if (Buffer.isBuffer(value)) return value.toString('hex')
  if (typeof value === 'number') return String(value)
  return value
}

function rowKey(columns, row) {
  return columns.map((column) => JSON.stringify(normalize(row[column]))).join('\u0001')
}

function sameRow(columns, left, right) {
  return columns.every((column) => normalize(left[column]) === normalize(right[column]))
}

async function loadTableMeta(conn, table) {
  const [columns] = await conn.query(
    `SELECT COLUMN_NAME AS name FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? ORDER BY ORDINAL_POSITION`,
    [table],
  )
  const [keys] = await conn.query(
    `SELECT COLUMN_NAME AS name FROM information_schema.KEY_COLUMN_USAGE
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND CONSTRAINT_NAME = 'PRIMARY'
     ORDER BY ORDINAL_POSITION`,
    [table],
  )
  return {
    columns: columns.map((item) => item.name),
    keys: keys.map((item) => item.name),
  }
}

async function fetchRows(conn, table, columns) {
  const [rows] = await conn.query(`SELECT ${columns.map(qi).join(', ')} FROM ${qi(table)}`)
  return rows
}

async function countRows(conn, table) {
  const [rows] = await conn.query(`SELECT COUNT(*) AS total FROM ${qi(table)}`)
  return Number(rows[0].total)
}

/* ---------------- 主流程 ---------------- */
async function main() {
  const local = await mysql.createConnection({ ...localOptions, charset: 'utf8mb4', dateStrings: true })
  let remote
  try {
    remote = await mysql.createConnection({
      ...remoteOptions,
      charset: 'utf8mb4',
      dateStrings: true,
      connectTimeout: 20000,
      ssl: useSsl ? { rejectUnauthorized: false } : undefined,
    })
  } catch (err) {
    console.error(`连接线上库失败：${err.message}`)
    console.error('检查 server/.env.remote 里的地址/账号/密码；线上库若未开放公网，需要先在 Railway 里打开 TCP 代理或改用其他方式。')
    await local.end()
    process.exit(1)
  }

  console.log(`本地库：${localOptions.host}:${localOptions.port}/${localOptions.database}`)
  console.log(`线上库：${remoteOptions.host}:${remoteOptions.port}/${remoteOptions.database}`)
  console.log(opts.apply ? '模式：写入（--apply）' : '模式：预演（不写库，确认无误后加 --apply）')
  if (opts.prune) console.log('删除：已开启（--prune，会删除线上多出的行）')
  console.log('')

  const [localTablesRaw] = await local.query(
    `SELECT TABLE_NAME AS name FROM information_schema.TABLES
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_TYPE = 'BASE TABLE' ORDER BY TABLE_NAME`,
  )
  const [remoteTablesRaw] = await remote.query(
    `SELECT TABLE_NAME AS name FROM information_schema.TABLES
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_TYPE = 'BASE TABLE' ORDER BY TABLE_NAME`,
  )
  const remoteTables = new Set(remoteTablesRaw.map((item) => item.name))
  let localTables = localTablesRaw.map((item) => item.name)
  if (opts.tables.length) localTables = localTables.filter((name) => opts.tables.includes(name))

  const plan = []
  const skipped = []
  let totalInsert = 0
  let totalUpdate = 0
  let totalDelete = 0

  for (const table of localTables) {
    if (!remoteTables.has(table)) {
      skipped.push({ table, reason: '线上缺这张表（先执行 cloud_init.sql 或迁移脚本）' })
      continue
    }
    const localMeta = await loadTableMeta(local, table)
    const remoteMeta = await loadTableMeta(remote, table)
    const sameColumns =
      localMeta.columns.length === remoteMeta.columns.length &&
      localMeta.columns.every((column, index) => column === remoteMeta.columns[index])
    if (!sameColumns) {
      skipped.push({ table, reason: '两边字段不一致（本地新增/删除了列，需要先改线上表结构）' })
      continue
    }
    if (!localMeta.keys.length) {
      skipped.push({ table, reason: '没有主键，无法按行比对' })
      continue
    }

    const localRows = await fetchRows(local, table, localMeta.columns)
    const remoteRows = await fetchRows(remote, table, localMeta.columns)
    const remoteMap = new Map(remoteRows.map((row) => [rowKey(localMeta.keys, row), row]))

    const inserts = []
    const updates = []
    for (const row of localRows) {
      const key = rowKey(localMeta.keys, row)
      const remoteRow = remoteMap.get(key)
      if (!remoteRow) {
        inserts.push(row)
        continue
      }
      remoteMap.delete(key)
      if (!sameRow(localMeta.columns, row, remoteRow)) updates.push(row)
    }
    const deletes = opts.prune ? [...remoteMap.values()] : []

    plan.push({ table, meta: localMeta, inserts, updates, deletes, unchanged: localRows.length - inserts.length - updates.length })
    totalInsert += inserts.length
    totalUpdate += updates.length
    totalDelete += deletes.length
  }

  const pad = (text, width) => {
    const value = String(text)
    const visual = [...value].reduce((sum, char) => sum + (char.charCodeAt(0) > 255 ? 2 : 1), 0)
    return value + ' '.repeat(Math.max(0, width - visual))
  }

  console.log(`${pad('表名', 30)}${pad('新增', 8)}${pad('更新', 8)}${pad('删除', 8)}一致`)
  for (const item of plan) {
    if (!item.inserts.length && !item.updates.length && !item.deletes.length) continue
    console.log(
      `${pad(item.table, 30)}${pad(item.inserts.length, 8)}${pad(item.updates.length, 8)}${pad(item.deletes.length, 8)}${item.unchanged}`,
    )
  }
  console.log('')
  console.log(`合计：新增 ${totalInsert} 行，更新 ${totalUpdate} 行，删除 ${totalDelete} 行`)

  if (skipped.length) {
    console.log('')
    for (const item of skipped) console.log(`跳过 ${item.table}：${item.reason}`)
  }

  const pending = totalInsert + totalUpdate + totalDelete
  if (!pending) {
    console.log('两边数据已一致，无需同步。')
    await local.end()
    await remote.end()
    return skipped.length ? 1 : 0
  }
  if (!opts.apply) {
    console.log('')
    console.log('以上为预演结果，未写入。确认无误后执行：node scripts/sync-remote.mjs --apply')
    await local.end()
    await remote.end()
    return 0
  }

  console.log('')
  console.log('开始写入线上库……')
  await remote.query('SET FOREIGN_KEY_CHECKS = 0')
  try {
    await remote.beginTransaction()
    for (const item of plan) {
      const { table, meta, inserts, updates, deletes } = item
      const valueColumns = meta.columns.map(qi).join(', ')
      for (const row of inserts) {
        await remote.query(
          `INSERT INTO ${qi(table)} (${valueColumns}) VALUES (${meta.columns.map(() => '?').join(', ')})`,
          meta.columns.map((column) => row[column]),
        )
      }
      const updateColumns = meta.columns.filter((column) => !meta.keys.includes(column))
      for (const row of updates) {
        if (!updateColumns.length) continue
        await remote.query(
          `UPDATE ${qi(table)} SET ${updateColumns.map((column) => `${qi(column)} = ?`).join(', ')}
           WHERE ${meta.keys.map((column) => `${qi(column)} <=> ?`).join(' AND ')}`,
          [...updateColumns.map((column) => row[column]), ...meta.keys.map((column) => row[column])],
        )
      }
      for (const row of deletes) {
        await remote.query(
          `DELETE FROM ${qi(table)} WHERE ${meta.keys.map((column) => `${qi(column)} <=> ?`).join(' AND ')}`,
          meta.keys.map((column) => row[column]),
        )
      }
    }
    await remote.commit()
  } catch (err) {
    await remote.rollback()
    console.error(`写入失败，已整体回滚：${err.message}`)
    await local.end()
    await remote.end()
    process.exit(1)
  } finally {
    await remote.query('SET FOREIGN_KEY_CHECKS = 1').catch(() => {})
  }

  console.log('写入完成，开始核对行数……')
  let mismatch = 0
  for (const item of plan) {
    const localCount = await countRows(local, item.table)
    const remoteCount = await countRows(remote, item.table)
    if (localCount !== remoteCount) {
      mismatch += 1
      console.log(`  不一致 ${item.table}：本地 ${localCount} 行 / 线上 ${remoteCount} 行`)
    }
  }
  if (mismatch) {
    console.log(`有 ${mismatch} 张表行数不一致，请检查后再同步一次。`)
  } else {
    console.log('全部表行数一致，同步完成。线上服务无需重启，刷新页面即可看到新数据。')
  }

  await local.end()
  await remote.end()
  return mismatch || skipped.length ? 1 : 0
}

main()
  .then((code) => process.exit(code ?? 0))
  .catch((err) => {
    console.error(err)
    process.exit(1)
  })