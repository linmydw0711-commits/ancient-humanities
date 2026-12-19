import { Router } from 'express'
import { count, query, queryOne } from '../db.js'
import { intParam, likeEscape, notFound, wrap } from '../http.js'
import { getSourcesByRecordIds } from '../services/sources.js'
import { byPinyin, compareEventByTime } from '../utils/sort.js'

const router = Router()

/** 文本事件名称中的 TE001 前缀属于主键原文，展示时拆分 */
export function splitTextualEventName(raw) {
  const text = String(raw ?? '')
  const match = text.match(/^(TE\d+)[\s:：·-]*(.*)$/)
  if (!match) return { code: null, name: text }
  return { code: match[1], name: match[2] || text }
}

router.get(
  '/events',
  wrap(async (req, res) => {
    const tab = req.query.tab === 'textual' ? 'textual' : 'historical'
    const q = String(req.query.q ?? '').trim()
    const type = String(req.query.type ?? '').trim()
    const sort = String(req.query.sort ?? '').trim()
    const page = intParam(req.query.page, 1)
    const pageSize = 12

    const [historicalTotal, textualTotal] = await Promise.all([
      count('SELECT COUNT(*) AS c FROM historical_events'),
      count('SELECT COUNT(*) AS c FROM textual_events'),
    ])

    if (tab === 'historical') {
      const where = []
      const params = []
      if (q) {
        where.push('e.`事件名称` LIKE ?')
        params.push(`%${likeEscape(q)}%`)
      }
      if (type) {
        where.push('e.`事件类型` = ?')
        params.push(type)
      }
      const whereSql = where.length ? `WHERE ${where.join(' AND ')}` : ''
      const offset = (page - 1) * pageSize
      const selectSql = `SELECT e.\`事件名称\` AS name, e.\`发生时间\` AS time, e.\`排序纪年\` AS sortYear,
                  e.\`发生地点\` AS place, e.\`事件类型\` AS eventType,
                  (SELECT COUNT(DISTINCT p.\`人物著录号\`) FROM event_participations p WHERE p.\`事件名称\` = e.\`事件名称\`) AS participantCount
             FROM historical_events e ${whereSql}`

      /** 默认按事件名称；时间、拼音排序需先全量取出，再截取当前页 */
      const loadRows = async () => {
        if (sort === 'time' || sort === 'pinyin') {
          const rows = await query(selectSql)
          rows.sort(sort === 'time' ? compareEventByTime : (a, b) => byPinyin(a.name, b.name))
          return rows.slice(offset, offset + pageSize)
        }
        return query(`${selectSql} ORDER BY e.\`事件名称\` LIMIT ? OFFSET ?`, [...params, pageSize, offset])
      }

      const [total, types, rows] = await Promise.all([
        count(`SELECT COUNT(*) AS c FROM historical_events e ${whereSql}`, params),
        query(
          "SELECT DISTINCT `事件类型` AS value FROM historical_events WHERE `事件类型` IS NOT NULL AND `事件类型` <> '' ORDER BY `事件类型`",
        ),
        loadRows(),
      ])

      res.json({
        tab,
        total,
        page: Math.min(page, Math.max(1, Math.ceil(total / pageSize))),
        pageSize,
        counts: { historical: historicalTotal, textual: textualTotal },
        filters: { types: types.map((row) => row.value) },
        items: rows,
      })
      return
    }

    const where = []
    const params = []
    if (q) {
      where.push('t.`文本事件名称` LIKE ?')
      params.push(`%${likeEscape(q)}%`)
    }
    if (type) {
      where.push('t.`事件类型` = ?')
      params.push(type)
    }
    const whereSql = where.length ? `WHERE ${where.join(' AND ')}` : ''
    const offset = (page - 1) * pageSize
    const selectSql = `SELECT t.\`文本事件名称\` AS name, t.\`事件类型\` AS eventType,
                (SELECT COUNT(*) FROM event_mentions m WHERE m.\`文本事件名称\` = t.\`文本事件名称\`) AS mentionCount,
                (SELECT LEFT(r.\`原文内容\`, 60)
                   FROM event_mentions m
                   JOIN records r ON r.\`记载著录号\` = m.\`记载著录号\`
                  WHERE m.\`文本事件名称\` = t.\`文本事件名称\`
                  ORDER BY m.\`记载著录号\`, m.\`记述序号\`
                  LIMIT 1) AS snippet
           FROM textual_events t ${whereSql}`

    const loadRows = async () => {
      if (sort === 'pinyin') {
        const rows = await query(selectSql)
        rows.sort((a, b) =>
          byPinyin(splitTextualEventName(a.name).name, splitTextualEventName(b.name).name),
        )
        return rows.slice(offset, offset + pageSize)
      }
      return query(`${selectSql} ORDER BY t.\`文本事件名称\` LIMIT ? OFFSET ?`, [...params, pageSize, offset])
    }

    const [total, types, rows] = await Promise.all([
      count(`SELECT COUNT(*) AS c FROM textual_events t ${whereSql}`, params),
      query(
        "SELECT DISTINCT `事件类型` AS value FROM textual_events WHERE `事件类型` IS NOT NULL AND `事件类型` <> '' ORDER BY `事件类型`",
      ),
      loadRows(),
    ])

    res.json({
      tab,
      total,
      page: Math.min(page, Math.max(1, Math.ceil(total / pageSize))),
      pageSize,
      counts: { historical: historicalTotal, textual: textualTotal },
      filters: { types: types.map((row) => row.value) },
      items: rows.map((row) => ({ ...row, display: splitTextualEventName(row.name) })),
    })
  }),
)

router.get(
  '/events/:eventName',
  wrap(async (req, res) => {
    const eventName = String(req.params.eventName)
    const event = await queryOne(
      `SELECT \`事件名称\` AS name, \`发生时间\` AS time, \`发生地点\` AS place,
              \`事件背景\` AS background, \`事件类型\` AS eventType, \`事件内容\` AS content
         FROM historical_events WHERE \`事件名称\` = ?`,
      [eventName],
    )
    if (!event) throw notFound('未找到该历史事件')

    const [participants, correspondences] = await Promise.all([
      query(
        `SELECT p.\`人物著录号\` AS personId, h.\`正名\` AS personName, h.\`朝代\` AS dynasty,
                p.\`参与角色\` AS role, p.\`参与方式\` AS manner
           FROM event_participations p
           JOIN historical_persons h ON h.\`人物著录号\` = p.\`人物著录号\`
          WHERE p.\`事件名称\` = ?
          ORDER BY p.\`人物著录号\``,
        [eventName],
      ),
      query(
        `SELECT c.\`文本事件名称\` AS textualEventName, t.\`事件类型\` AS eventType,
                c.\`对应判断\` AS judgment, c.\`核定状态\` AS status, c.\`依据摘要\` AS basis
           FROM event_correspondences c
           LEFT JOIN textual_events t ON t.\`文本事件名称\` = c.\`文本事件名称\`
          WHERE c.\`事件名称\` = ?
          ORDER BY c.\`文本事件名称\``,
        [eventName],
      ),
    ])

    const sameTextualEvents = correspondences
      .filter((item) => item.judgment === '同一')
      .map((item) => item.textualEventName)

    let mentions = []
    if (sameTextualEvents.length) {
      mentions = await query(
        `SELECT m.\`文本事件名称\` AS textualEventName, m.\`记载著录号\` AS recordId,
                m.\`记述序号\` AS mentionNo, m.\`当次事件角色\` AS role, m.\`记述状态\` AS mentionStatus,
                m.\`时间表达\` AS timeExpression, m.\`地点表达\` AS placeExpression, m.\`背景表达\` AS backgroundExpression,
                r.\`原文内容\` AS content, r.\`文本校验状态\` AS verifyStatus
           FROM event_mentions m
           JOIN records r ON r.\`记载著录号\` = m.\`记载著录号\`
          WHERE m.\`文本事件名称\` IN (${sameTextualEvents.map(() => '?').join(', ')})
          ORDER BY m.\`记载著录号\`, m.\`记述序号\``,
        sameTextualEvents,
      )
    }

    const relatedPersons = sameTextualEvents.length
      ? await query(
          `SELECT e.\`文本事件名称\` AS textualEventName, e.\`记载著录号\` AS recordId,
                  e.\`出现序号\` AS occurrenceNo, e.\`人物角色\` AS role,
                  e.\`文本人物著录号\` AS textualPersonId, t.\`规范称谓\` AS textualPersonName,
                  h.\`人物著录号\` AS historicalPersonId, h.\`正名\` AS historicalPersonName
             FROM event_related_persons e
             LEFT JOIN textual_persons t ON t.\`文本人物著录号\` = e.\`文本人物著录号\`
             LEFT JOIN person_correspondences c
                    ON c.\`文本人物著录号\` = e.\`文本人物著录号\` AND c.\`对应判断\` = '同一'
             LEFT JOIN historical_persons h ON h.\`人物著录号\` = c.\`人物著录号\`
            WHERE e.\`文本事件名称\` IN (${sameTextualEvents.map(() => '?').join(', ')})
            ORDER BY e.\`记载著录号\`, e.\`出现序号\``,
          sameTextualEvents,
        )
      : []

    const sourceMap = await getSourcesByRecordIds([...new Set(mentions.map((row) => row.recordId))])

    res.json({
      event,
      participants,
      correspondences: correspondences.map((item) => ({
        ...item,
        display: splitTextualEventName(item.textualEventName),
      })),
      mentions: mentions.map((row) => ({
        ...row,
        display: splitTextualEventName(row.textualEventName),
        source: sourceMap.get(row.recordId)?.items?.[0] ?? null,
        sourceCount: sourceMap.get(row.recordId)?.total ?? 0,
      })),
      relatedPersons,
    })
  }),
)

router.get(
  '/textual-events/:textualEventName',
  wrap(async (req, res) => {
    const textualEventName = String(req.params.textualEventName)
    const event = await queryOne(
      `SELECT \`文本事件名称\` AS name, \`事件类型\` AS eventType FROM textual_events WHERE \`文本事件名称\` = ?`,
      [textualEventName],
    )
    if (!event) throw notFound('未找到该文本事件')

    const [mentions, correspondences, relatedPersons] = await Promise.all([
      query(
        `SELECT m.\`记载著录号\` AS recordId, m.\`记述序号\` AS mentionNo, m.\`当次事件角色\` AS role,
                m.\`记述状态\` AS mentionStatus, m.\`时间表达\` AS timeExpression,
                m.\`地点表达\` AS placeExpression, m.\`背景表达\` AS backgroundExpression,
                r.\`原文内容\` AS content, r.\`文本校验状态\` AS verifyStatus
           FROM event_mentions m
           JOIN records r ON r.\`记载著录号\` = m.\`记载著录号\`
          WHERE m.\`文本事件名称\` = ?
          ORDER BY m.\`记载著录号\`, m.\`记述序号\``,
        [textualEventName],
      ),
      query(
        `SELECT c.\`事件名称\` AS eventName, c.\`对应判断\` AS judgment, c.\`核定状态\` AS status,
                c.\`依据摘要\` AS basis, e.\`事件类型\` AS eventType
           FROM event_correspondences c
           LEFT JOIN historical_events e ON e.\`事件名称\` = c.\`事件名称\`
          WHERE c.\`文本事件名称\` = ?
          ORDER BY c.\`事件名称\``,
        [textualEventName],
      ),
      query(
        `SELECT e.\`记载著录号\` AS recordId, e.\`出现序号\` AS occurrenceNo, e.\`人物角色\` AS role,
                e.\`文本人物著录号\` AS textualPersonId, t.\`规范称谓\` AS textualPersonName,
                h.\`人物著录号\` AS historicalPersonId, h.\`正名\` AS historicalPersonName
           FROM event_related_persons e
           LEFT JOIN textual_persons t ON t.\`文本人物著录号\` = e.\`文本人物著录号\`
           LEFT JOIN person_correspondences c
                  ON c.\`文本人物著录号\` = e.\`文本人物著录号\` AND c.\`对应判断\` = '同一'
           LEFT JOIN historical_persons h ON h.\`人物著录号\` = c.\`人物著录号\`
          WHERE e.\`文本事件名称\` = ?
          ORDER BY e.\`记载著录号\`, e.\`出现序号\``,
        [textualEventName],
      ),
    ])

    const sourceMap = await getSourcesByRecordIds([...new Set(mentions.map((row) => row.recordId))])

    res.json({
      event: { ...event, display: splitTextualEventName(event.name) },
      mentions: mentions.map((row) => ({
        ...row,
        source: sourceMap.get(row.recordId)?.items?.[0] ?? null,
        sourceCount: sourceMap.get(row.recordId)?.total ?? 0,
      })),
      correspondences,
      relatedPersons,
    })
  }),
)

export default router