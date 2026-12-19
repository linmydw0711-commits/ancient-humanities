import 'dotenv/config'
import { createApp } from './app.js'
import { ensureDatabase, ensureSchema } from './db.js'

const port = Number(process.env.PORT || 3100)

ensureDatabase()
  .then(() => ensureSchema())
  .catch((err) => console.error('[server] 数据库初始化失败：', err.message))
  .finally(() => {
    createApp().listen(port, () => {
      console.log(`[server] 古籍数字人文数据库系统已启动：http://localhost:${port}`)
    })
  })