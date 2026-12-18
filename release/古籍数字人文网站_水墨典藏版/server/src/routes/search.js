import { Router } from 'express'
import { query } from '../db.js'
import { intParam, likeEscape, wrap } from '../http.js'
import { splitTextualEventName } from './events.js'

const router = Router()

const TYPE_ORDER = ['book', 'edition', 'person', 'event', 'record']

function makeSnippet(text, keyword, radius = 30) {
  if (!text) return ''
  if (!keyword) return text.slice(0, radius * 2)
  const index = text.toLowerCase().indexOf(keyword.toLowerCase())
  if (index < 0) return text.slice(0, radius * 2)
  const start = Math.max(0, index - radius)
  const end = Math.min(text.length, index + keyword.length + radius)
  return `${start > 0 ? '…' : ''}${text.slice(start, end)}${end < text.length ? '…' : ''}`
}

function score(text, keyword) {
  if (!text || !keyword) return 0
  const lower = text.toLowerCase()
  const key = keyword.toLowerCase()
  if (lower === key) return 4
  if (lower.startsWith(key)) return 3
  if (lower.includes(key)) return 1
  return 0
}

router.get(
  '/search',
  wrap(async (req, res) => {
    const startedAt = Date.now()
    const rawQ = String(req.query.q ?? '').trim()
    const type = String(req.query.type ?? 'all').trim()
    const sort = String(req.query.sort ?? 'group').trim()
    const bookFilter = String(req.query.book ?? '').trim()
    const dynasty = String(req.query.dynasty ?? '').trim()
    const eventType = String(req.query.eventType ?? '').trim()
    const recordStatus = String(req.query.status ?? '').trim()
    const makingType = String(req.query.makingType ?? '').trim()
    const onlyWithContent = String(req.query.hasContent ?? '') === '1'
    const page = intParam(req.query.page, 1)
    const pageSize = 10

    if (rawQ.length > 50) {
      res.status(400).json({ error: { code: 'BAD_REQUEST', message: '关键词长度不得超过 50 字' } })
      return
    }

    const hasFilters = Boolean(
      bookFilter || dynasty || eventType || recordStatus || makingType || onlyWithContent,
    )
    const browse = Boolean(rawQ || hasFilters)

    const [facets, books] = await Promise.all([
      (async () => {
        const [dynasties, eventTypes, recordStatuses, makingTypes] = await Promise.all([
          query(
            "SELECT DISTINCT `朝代` AS value FROM historical_persons WHERE `朝代` IS NOT NULL AND `朝代` <> '' ORDER BY `朝代`",
          ),
          query(
            "SELECT DISTINCT `事件类型` AS value FROM historical_events WHERE `事件类型` IS NOT NULL AND `事件类型` <> '' ORDER BY `事件类型`",
          ),
          query(
            "SELECT DISTINCT `文本校验状态` AS value FROM records WHERE `文本校验状态` IS NOT NULL AND `文本校验状态` <> '' ORDER BY `文本校验状态`",
          ),
          query(
            "SELECT DISTINCT `制作方式` AS value FROM editions WHERE `制作方式` IS NOT NULL AND `制作方式` <> '' ORDER BY `制作方式`",
          ),
        ])
        return {
          dynasties: dynasties.map((row) => row.value),
          eventTypes: eventTypes.map((row) => row.value),
          recordStatuses: recordStatuses.map((row) => row.value),
          makingTypes: makingTypes.map((row) => row.value),
        }
      })(),
      query(
        `SELECT b.\`古籍编号\` AS id, b.\`正题名\` AS title FROM ancient_books b ORDER BY b.\`古籍编号\``,
      ),
    ])

    if (!browse) {
      res.json({
        q: '',
        type,
        page: 1,
        pageSize,
        total: 0,
        counts: { book: 0, edition: 0, person: 0, event: 0, record: 0 },
        items: [],
        books,
        facets,
        elapsedMs: Date.now() - startedAt,
      })
      return
    }

    // 未输入关键词时按“浏览”处理，用通配符取出候选集，再由筛选条件收敛
    const like = rawQ ? `%${likeEscape(rawQ)}%` : '%'

    const [bookRows, editionRows, personRows, eventRows, recordRows] = await Promise.all([
      query(
        `SELECT b.\`古籍编号\` AS id, b.\`正题名\` AS title, b.\`文献类型\` AS type,
                b.\`成书年代\` AS era, b.\`提要\` AS summary
           FROM ancient_books b
          WHERE b.\`正题名\` LIKE ? OR b.\`提要\` LIKE ?
             OR EXISTS (SELECT 1 FROM ancient_book_aliases a WHERE a.\`古籍编号\` = b.\`古籍编号\` AND a.\`别名\` LIKE ?)
          LIMIT 200`,
        [like, like, like],
      ),
      query(
        `SELECT e.\`古籍编号\` AS bookId, b.\`正题名\` AS bookTitle, e.\`版本名称\` AS editionName,
                e.\`制作方式\` AS makingType, e.\`刊刻年代\` AS blockYear, e.\`抄写年代\` AS copyYear
           FROM editions e
           JOIN ancient_books b ON b.\`古籍编号\` = e.\`古籍编号\`
          WHERE e.\`版本名称\` LIKE ?
          LIMIT 200`,
        [like],
      ),
      query(
        `SELECT 'historical' AS kind, p.\`人物著录号\` AS id, p.\`正名\` AS title, p.\`朝代\` AS dynasty,
                p.\`身份\` AS identity, p.\`籍贯\` AS hometown
           FROM historical_persons p
          WHERE p.\`正名\` LIKE ?
             OR EXISTS (SELECT 1 FROM historical_person_aliases a WHERE a.\`人物著录号\` = p.\`人物著录号\` AND a.\`名号\` LIKE ?)
          LIMIT 200`,
        [like, like],
      ).then(async (historical) => {
        const textual = await query(
          `SELECT 'textual' AS kind, t.\`文本人物著录号\` AS id, t.\`规范称谓\` AS title,
                  t.\`朝代描述\` AS dynasty, t.\`身份描述\` AS identity, '' AS hometown
             FROM textual_persons t
            WHERE t.\`规范称谓\` LIKE ?
            LIMIT 200`,
          [like],
        )
        return [...historical, ...textual]
      }),
      query(
        `SELECT 'historical' AS kind, e.\`事件名称\` AS title, e.\`发生时间\` AS time,
                e.\`事件类型\` AS eventType, e.\`事件内容\` AS content
           FROM historical_events e
          WHERE e.\`事件名称\` LIKE ? OR e.\`事件内容\` LIKE ?
          LIMIT 200`,
        [like, like],
      ).then(async (historical) => {
        const textual = await query(
          `SELECT 'textual' AS kind, t.\`文本事件名称\` AS title, NULL AS time,
                  t.\`事件类型\` AS eventType, NULL AS content
             FROM textual_events t
            WHERE t.\`文本事件名称\` LIKE ?
            LIMIT 200`,
          [like],
        )
        return [...historical, ...textual]
      }),
      query(
        `SELECT r.\`记载著录号\` AS id, r.\`记载类型\` AS recordType, r.\`原文内容\` AS content,
                r.\`文本校验状态\` AS verifyStatus
           FROM records r
          WHERE r.\`原文内容\` LIKE ? OR r.\`记载著录号\` LIKE ?
          LIMIT 200`,
        [like, like],
      ),
    ])

    const items = []

    const recordBookMap = new Map()
    if (recordRows.length) {
      const rows = await query(
        `SELECT DISTINCT \`记载著录号\` AS id, \`古籍编号\` AS bookId FROM record_edition_sources
         UNION
         SELECT DISTINCT \`记载著录号\` AS id, \`古籍编号\` AS bookId FROM record_volume_sources`,
      )
      for (const row of rows) {
        if (!recordBookMap.has(row.id)) recordBookMap.set(row.id, [])
        recordBookMap.get(row.id).push(row.bookId)
      }
    }

    for (const row of bookRows) {
      items.push({
        type: 'book',
        score: score(row.title, rawQ) + (score(row.summary, rawQ) ? 0.5 : 0),
        title: row.title,
        meta: [row.type, row.era].filter(Boolean).join(' · '),
        snippet: makeSnippet(row.summary, rawQ),
        link: { name: 'book-detail', params: { bookId: row.id } },
        bookIds: [row.id],
      })
    }

    for (const row of editionRows) {
      items.push({
        type: 'edition',
        score: score(row.editionName, rawQ),
        title: row.editionName,
        meta: [`《${row.bookTitle}》`, row.makingType].filter(Boolean).join(' · '),
        snippet: '',
        link: {
          name: 'edition-detail',
          params: { bookId: row.bookId, editionName: row.editionName },
        },
        bookIds: [row.bookId],
        makingType: row.makingType,
      })
    }

    for (const row of personRows) {
      items.push({
        type: 'person',
        score: score(row.title, rawQ),
        title: row.title,
        meta: [row.kind === 'historical' ? '历史人物' : '文本人物', row.dynasty, row.identity]
          .filter(Boolean)
          .join(' · '),
        snippet: '',
        link:
          row.kind === 'historical'
            ? { name: 'person-detail', params: { personId: row.id } }
            : { name: 'textual-person-detail', params: { textualPersonId: row.id } },
        bookIds: [],
        dynasty: row.dynasty,
      })
    }

    for (const row of eventRows) {
      const display = splitTextualEventName(row.title)
      items.push({
        type: 'event',
        score: score(display.name, rawQ) + (score(row.content, rawQ) ? 0.5 : 0),
        title: display.code ? `${display.name}（${display.code}）` : display.name,
        meta: [row.kind === 'historical' ? '历史事件' : '文本事件', row.time, row.eventType]
          .filter(Boolean)
          .join(' · '),
        snippet: makeSnippet(row.content, rawQ),
        link:
          row.kind === 'historical'
            ? { name: 'event-detail', params: { eventName: row.title } }
            : { name: 'textual-event-detail', params: { textualEventName: row.title } },
        bookIds: [],
        eventType: row.eventType,
      })
    }

    for (const row of recordRows) {
      items.push({
        type: 'record',
        score: score(row.content, rawQ) + (row.id.toLowerCase() === rawQ.toLowerCase() ? 4 : 0),
        title: row.id,
        meta: [row.recordType, row.verifyStatus].filter(Boolean).join(' · '),
        snippet: makeSnippet(row.content || '', rawQ) || '原文未转录（仅有影像 / 待补）',
        link: { name: 'record-detail', params: { recordId: row.id } },
        bookIds: recordBookMap.get(row.id) ?? [],
        verifyStatus: row.verifyStatus,
        hasContent: Boolean(row.content),
      })
    }

    // 筛选：所属古籍作用于全类型；朝代/事件类型/校验状态/制作方式按各自域收敛
    let base = items
    if (bookFilter) base = base.filter((item) => item.bookIds.includes(bookFilter))
    if (dynasty) base = base.filter((item) => item.type === 'person' && item.dynasty === dynasty)
    if (eventType) base = base.filter((item) => item.type === 'event' && item.eventType === eventType)
    if (recordStatus) base = base.filter((item) => item.type === 'record' && item.verifyStatus === recordStatus)
    if (makingType) base = base.filter((item) => item.type === 'edition' && item.makingType === makingType)
    if (onlyWithContent) base = base.filter((item) => item.type === 'record' && item.hasContent)

    const counts = {}
    for (const key of TYPE_ORDER) counts[key] = base.filter((item) => item.type === key).length

    let filtered = base
    if (type !== 'all' && TYPE_ORDER.includes(type)) {
      filtered = filtered.filter((item) => item.type === type)
    }

    filtered.sort((a, b) => {
      if (sort === 'relevance' && b.score !== a.score) return b.score - a.score
      const typeDiff = TYPE_ORDER.indexOf(a.type) - TYPE_ORDER.indexOf(b.type)
      if (typeDiff !== 0) return typeDiff
      return String(a.title).localeCompare(String(b.title), 'zh-Hans-CN')
    })

    const total = filtered.length
    const lastPage = Math.max(1, Math.ceil(total / pageSize))
    const currentPage = Math.min(page, lastPage)
    const pageItems = filtered.slice((currentPage - 1) * pageSize, currentPage * pageSize)

    res.json({
      q: rawQ,
      type,
      page: currentPage,
      pageSize,
      total,
      counts,
      items: pageItems.map(({ score: _score, bookIds: _bookIds, ...rest }) => rest),
      books,
      facets,
      elapsedMs: Date.now() - startedAt,
    })
  }),
)

export default router