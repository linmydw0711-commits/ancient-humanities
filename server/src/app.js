import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import cors from 'cors'
import express from 'express'
import { ApiError } from './http.js'
import { pool } from './db.js'
import homeRouter from './routes/home.js'
import booksRouter from './routes/books.js'
import personsRouter from './routes/persons.js'
import eventsRouter from './routes/events.js'
import recordsRouter from './routes/records.js'
import searchRouter from './routes/search.js'
import verificationRouter from './routes/verification.js'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const webDist = path.resolve(__dirname, '../../web/dist')

export function createApp() {
  const app = express()

  app.use(cors())
  app.use(express.json({ limit: '1mb' }))

  app.get('/api/health', async (_req, res, next) => {
    try {
      const [rows] = await pool.query('SELECT 1 AS ok')
      res.json({ ok: rows[0].ok === 1, db: 'up' })
    } catch (error) {
      next(error)
    }
  })

  app.use('/api', homeRouter)
  app.use('/api', booksRouter)
  app.use('/api', personsRouter)
  app.use('/api', eventsRouter)
  app.use('/api', recordsRouter)
  app.use('/api', searchRouter)
  app.use('/api', verificationRouter)

  // 生产环境：由后端直接托管前端构建产物
  if (fs.existsSync(webDist)) {
    app.use(express.static(webDist))
    app.get(/^\/(?!api\/).*/, (_req, res) => {
      res.sendFile(path.join(webDist, 'index.html'))
    })
  }

  app.use((_req, res) => {
    res.status(404).json({ error: { code: 'NOT_FOUND', message: '接口不存在' } })
  })

  app.use((error, _req, res, _next) => {
    if (error instanceof ApiError) {
      res.status(error.status).json({ error: { code: error.code, message: error.message } })
      return
    }
    console.error('[api error]', error)
    res.status(500).json({ error: { code: 'INTERNAL_ERROR', message: '服务器内部错误' } })
  })

  return app
}