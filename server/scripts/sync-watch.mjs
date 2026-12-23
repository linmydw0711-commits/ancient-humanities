#!/usr/bin/env node
/**
 * 本地库监听：Workbench 一改数据，就自动同步到线上库。
 *
 * 用法：
 *   node scripts/sync-watch.mjs                每 8 秒检查一次，有变化就同步
 *   node scripts/sync-watch.mjs --interval=5   改检查间隔（秒）
 *   node scripts/sync-watch.mjs --prune        同步时同步删除（本地删了线上也删）
 *   node scripts/sync-watch.mjs --sync-now     启动时先同步一次再监听
 *
 * 线上连接信息与 sync-remote.mjs 共用：server/.env.remote 或 REMOTE_DB_URL。
 * 本进程需要一直开着（关掉窗口就停止监听）。
 */
import { spawn } from 'node:child_process'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import mysql from 'mysql2/promise'
import dotenv from 'dotenv'

const DIR = path.dirname(fileURLToPath(import.meta.url))
const SERVER_DIR = path.resolve(DIR, '..')
dotenv.config({ path: path.join(SERVER_DIR, '.env') })

const SYNC_SCRIPT = path.join(DIR, 'sync-remote.mjs')
const qi = (name) => `\`${String(name).replace(/`/g, '``')}\``

const argv = process.argv.slice(2)
let interval = 8
let syncNow = false
const passthrough = []
for (const arg of argv) {
  if (arg.startsWith('--interval=')) interval = Math.max(2, Number(arg.slice(11)) || 8)
  else if (arg === '--sync-now') syncNow = true
  else passthrough.push(arg)
}

const localOptions = {
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
}

const stamp = () => new Date().toLocaleTimeString('zh-CN', { hour12: false })

/** 用 CHECKSUM TABLE 给整库做一次“指纹”，不一致说明本地有改动 */
async function fingerprint() {
  const conn = await mysql.createConnection(localOptions)
  try {
    const [tables] = await conn.query(
      `SELECT TABLE_NAME AS name FROM information_schema.TABLES
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_TYPE = 'BASE TABLE' ORDER BY TABLE_NAME`,
    )
    if (!tables.length) return ''
    const [rows] = await conn.query(`CHECKSUM TABLE ${tables.map((item) => qi(item.name)).join(', ')}`)
    return rows.map((row) => `${row.Table}:${row.Checksum}`).join('|')
  } finally {
    await conn.end()
  }
}

function runSync() {
  return new Promise((resolve) => {
    const child = spawn(process.execPath, [SYNC_SCRIPT, '--apply', ...passthrough], {
      cwd: SERVER_DIR,
      stdio: 'inherit',
    })
    child.on('exit', (code) => resolve(code === 0))
    child.on('error', (err) => {
      console.error(`[${stamp()}] 启动同步失败：${err.message}`)
      resolve(false)
    })
  })
}

let running = true
process.on('SIGINT', () => {
  running = false
  console.log(`\n[${stamp()}] 已停止监听。`)
  process.exit(0)
})

async function main() {
  console.log(`[${stamp()}] 开始监听本地库 ${localOptions.host}:${localOptions.port}/${localOptions.database}`)
  console.log(`[${stamp()}] 检查间隔 ${interval} 秒；在 Workbench 里改完数据，几秒后会自动同步到线上。按 Ctrl+C 停止。`)

  let baseline = null
  if (syncNow) await runSync()

  while (running) {
    let current = null
    try {
      current = await fingerprint()
    } catch (err) {
      console.error(`[${stamp()}] 读取本地库失败（MySQL 是否在运行？）：${err.message}`)
      await new Promise((r) => setTimeout(r, interval * 1000))
      continue
    }

    if (baseline === null) {
      baseline = current
    } else if (current !== baseline) {
      console.log(`[${stamp()}] 检测到本地数据变化，开始同步……`)
      const ok = await runSync()
      if (ok) {
        baseline = current
        console.log(`[${stamp()}] 同步完成，继续监听。`)
      } else {
        console.error(`[${stamp()}] 同步失败，下个周期会重试（请检查线上库连接）。`)
      }
    }

    await new Promise((r) => setTimeout(r, interval * 1000))
  }
}

main().catch((err) => {
  console.error(err)
  process.exit(1)
})