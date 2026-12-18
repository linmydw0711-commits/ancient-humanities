import { Router } from 'express'
import { count, query } from '../db.js'
import { intParam, likeEscape, wrap } from '../http.js'
import { getSourcesByRecordIds } from '../services/sources.js'
import { splitTextualEventName } from './events.js'

const router = Router()

const PENDING_STATUSES = ['待考', '核验中', '存疑']
const RECORD_ISSUE_SQL = `(
  rc.\`文本校验状态\` = '存在疑误'
  OR rc.\`原文内容\` IS NULL
  OR (NOT EXISTS (SELECT 1 FROM record_edition_sources s WHERE s.\`记载著录号\` = rc.\`记载著录号\`)
      AND NOT EXISTS (SELECT 1 FROM record_volume_sources s WHERE s.\`记载著录号\` = rc.\`记载著录号\`))
)`

router.get(
  '/verification',
  wrap(async (req, res) => {
    const tab = ['event', 'record', 'interpretation'].includes(String(req.query.tab))
      ? String(req.query.tab)
      : 'person'
    const page = intParam(req.query.page, 1)
    const pageSize = 10
    const statusFilter = req.query.status
    const statuses = (Array.isArray(statusFilter) ? statusFilter : statusFilter ? [statusFilter] : [])
      .map((item) => String(item))
      .filter(Boolean)
    const judgment = String(req.query.judgment ?? '').trim()
    const q = String(req.query.q ?? '').trim()

    const [personCount, eventCount, recordCount, interpretationCount] = await Promise.all([
      count(
        `SELECT COUNT(*) AS c FROM person_correspondences WHERE \`核定状态\` IN (${PENDING_STATUSES.map(() => '?').join(', ')})`,
        PENDING_STATUSES,
      ),
      count(
        `SELECT COUNT(*) AS c FROM event_correspondences WHERE \`核定状态\` IN (${PENDING_STATUSES.map(() => '?').join(', ')})`,
        PENDING_STATUSES,
      ),
      count(`SELECT COUNT(*) AS c FROM records rc WHERE ${RECORD_ISSUE_SQL}`),
      count(
        "SELECT COUNT(*) AS c FROM record_interpretations WHERE `核验状态` IN ('未核验','核验中','存疑')",
      ),
    ])

    const counts = {
      person: personCount,
      event: eventCount,
      record: recordCount,
      interpretation: interpretationCount,
    }

    if (tab === 'person' || tab === 'event') {
      const isPerson = tab === 'person'
      const table = isPerson ? 'person_correspondences' : 'event_correspondences'
      const where = []
      const params = []

      const effectiveStatuses = statuses.length ? statuses : PENDING_STATUSES
      where.push(`c.\`核定状态\` IN (${effectiveStatuses.map(() => '?').join(', ')})`)
      params.push(...effectiveStatuses)

      if (judgment) {
        where.push('c.`对应判断` = ?')
        params.push(judgment)
      }

      if (q) {
        if (isPerson) {
          where.push('(h.`正名` LIKE ? OR t.`规范称谓` LIKE ?)')
        } else {
          where.push('(h.`事件名称` LIKE ? OR t.`文本事件名称` LIKE ?)')
        }
        const like = `%${likeEscape(q)}%`
        params.push(like, like)
      }

      const whereSql = `WHERE ${where.join(' AND ')}`

      const baseSql = isPerson
        ? `FROM ${table} c
             JOIN historical_persons h ON h.\`人物著录号\` = c.\`人物著录号\`
             JOIN textual_persons t ON t.\`文本人物著录号\` = c.\`文本人物著录号\`
             ${whereSql}`
        : `FROM ${table} c
             JOIN historical_events h ON h.\`事件名称\` = c.\`事件名称\`
             JOIN textual_events t ON t.\`文本事件名称\` = c.\`文本事件名称\`
             ${whereSql}`

      const total = await count(`SELECT COUNT(*) AS c ${baseSql}`, params)

      const rows = await query(
        isPerson
          ? `SELECT c.\`人物著录号\` AS personId, h.\`正名\` AS personName, h.\`朝代\` AS dynasty,
                    c.\`文本人物著录号\` AS textualPersonId, t.\`规范称谓\` AS textualPersonName,
                    c.\`对应判断\` AS judgment, c.\`核定状态\` AS status, c.\`依据摘要\` AS basis
               ${baseSql}
              ORDER BY c.\`人物著录号\`, c.\`文本人物著录号\`
              LIMIT ? OFFSET ?`
          : `SELECT c.\`事件名称\` AS eventName, h.\`事件类型\` AS eventType,
                    c.\`文本事件名称\` AS textualEventName, t.\`事件类型\` AS textualEventType,
                    c.\`对应判断\` AS judgment, c.\`核定状态\` AS status, c.\`依据摘要\` AS basis
               ${baseSql}
              ORDER BY c.\`事件名称\`, c.\`文本事件名称\`
              LIMIT ? OFFSET ?`,
        [...params, pageSize, (page - 1) * pageSize],
      )

      const statusOptionRows = await query(
        `SELECT DISTINCT \`核定状态\` AS value FROM ${table} WHERE \`核定状态\` IS NOT NULL ORDER BY \`核定状态\``,
      )
      const judgmentOptionRows = await query(
        `SELECT DISTINCT \`对应判断\` AS value FROM ${table} WHERE \`对应判断\` IS NOT NULL ORDER BY \`对应判断\``,
      )

      res.json({
        tab,
        total,
        page,
        pageSize,
        counts,
        filters: {
          statuses: statusOptionRows.map((row) => row.value),
          judgments: judgmentOptionRows.map((row) => row.value),
        },
        items: isPerson
          ? rows
          : rows.map((row) => ({ ...row, display: splitTextualEventName(row.textualEventName) })),
      })
      return
    }

    if (tab === 'record') {
      const where = [RECORD_ISSUE_SQL]
      const params = []
      if (q) {
        where.push('(rc.`记载著录号` LIKE ? OR rc.`原文内容` LIKE ?)')
        const like = `%${likeEscape(q)}%`
        params.push(like, like)
      }
      const whereSql = `WHERE ${where.join(' AND ')}`

      const total = await count(`SELECT COUNT(*) AS c FROM records rc ${whereSql}`, params)
      const rows = await query(
        `SELECT rc.\`记载著录号\` AS id, rc.\`记载类型\` AS type, rc.\`文本校验状态\` AS verifyStatus,
                rc.\`原文内容\` AS content,
                (SELECT COUNT(*) FROM record_interpretations i WHERE i.\`记载著录号\` = rc.\`记载著录号\`) AS interpretationCount
           FROM records rc ${whereSql}
          ORDER BY rc.\`记载著录号\`
          LIMIT ? OFFSET ?`,
        [...params, pageSize, (page - 1) * pageSize],
      )

      const sourceMap = await getSourcesByRecordIds(rows.map((row) => row.id))

      res.json({
        tab,
        total,
        page,
        pageSize,
        counts,
        filters: { statuses: [], judgments: [] },
        items: rows.map((row) => {
          const issues = []
          if (row.verifyStatus === '存在疑误') issues.push('存在疑误')
          if (!row.content) issues.push('原文未转录')
          if (!(sourceMap.get(row.id)?.total ?? 0)) issues.push('无出处')
          return {
            ...row,
            issues,
            sourceCount: sourceMap.get(row.id)?.total ?? 0,
            source: sourceMap.get(row.id)?.items?.[0] ?? null,
          }
        }),
      })
      return
    }

    const where = ["i.`核验状态` IN ('未核验','核验中','存疑')"]
    const params = []
    if (q) {
      where.push('(i.`记载著录号` LIKE ? OR i.`解读内容` LIKE ? OR i.`研究者署名` LIKE ?)')
      const like = `%${likeEscape(q)}%`
      params.push(like, like, like)
    }
    const whereSql = `WHERE ${where.join(' AND ')}`

    const total = await count(`SELECT COUNT(*) AS c FROM record_interpretations i ${whereSql}`, params)
    const rows = await query(
      `SELECT i.\`记载著录号\` AS recordId, i.\`解读序号\` AS interpretationNo, i.\`研究者署名\` AS researcher,
              i.\`核验状态\` AS verifyStatus, i.\`解读内容\` AS content, i.\`发表出处\` AS publication,
              i.\`发表年份\` AS publishYear
         FROM record_interpretations i ${whereSql}
        ORDER BY i.\`记载著录号\`, i.\`解读序号\`
        LIMIT ? OFFSET ?`,
      [...params, pageSize, (page - 1) * pageSize],
    )

    res.json({
      tab,
      total,
      page,
      pageSize,
      counts,
      filters: { statuses: [], judgments: [] },
      items: rows,
    })
  }),
)

export default router