import { Router } from 'express'
import { query, queryOne } from '../db.js'
import { wrap } from '../http.js'
import { dynastyRank } from '../utils/sort.js'
import { getSourcesByRecordIds } from '../services/sources.js'

const router = Router()

const LATEST_RECORD_LIMIT = 6

router.get(
  '/home',
  wrap(async (_req, res) => {
    const [stats, books, responsibilities, latestRecords, persons, textualPersons] = await Promise.all([
      queryOne(
        `SELECT (SELECT COUNT(*) FROM ancient_books)       AS books,
                (SELECT COUNT(*) FROM editions)           AS editions,
                (SELECT COUNT(*) FROM historical_persons) AS historicalPersons,
                (SELECT COUNT(*) FROM textual_persons)    AS textualPersons,
                (SELECT COUNT(*) FROM historical_events)  AS historicalEvents,
                (SELECT COUNT(*) FROM textual_events)     AS textualEvents,
                (SELECT COUNT(*) FROM records)            AS records`,
      ),
      query(
        `SELECT b.\`古籍编号\` AS id, b.\`正题名\` AS title, b.\`文献类型\` AS type,
                b.\`成书年代\` AS era, b.\`总卷数\` AS totalVolumes,
                (SELECT COUNT(*) FROM editions e WHERE e.\`古籍编号\` = b.\`古籍编号\`) AS editionCount
           FROM ancient_books b
          ORDER BY b.\`古籍编号\`
          LIMIT 10`,
      ),
      query(
        `SELECT r.\`古籍编号\` AS bookId, p.\`正名\` AS personName, r.\`责任类型\` AS role
           FROM authorship_responsibilities r
           JOIN historical_persons p ON p.\`人物著录号\` = r.\`人物著录号\`
          ORDER BY r.\`古籍编号\`, r.\`责任类型\``,
      ),
      query(
        `SELECT \`记载著录号\` AS id, \`记载类型\` AS type, \`原文内容\` AS content,
                \`文本校验状态\` AS verifyStatus
           FROM records
          ORDER BY \`记载著录号\` DESC
          LIMIT ${LATEST_RECORD_LIMIT}`,
      ),
      query(
        `SELECT hp.\`人物著录号\` AS id, hp.\`正名\` AS name, hp.\`朝代\` AS dynasty,
                hp.\`生卒年代\` AS birthDeath, hp.\`身份\` AS identity,
                (SELECT COUNT(*) FROM authorship_responsibilities r
                  WHERE r.\`人物著录号\` = hp.\`人物著录号\`) AS workCount,
                (SELECT COUNT(*) FROM event_participations p
                  WHERE p.\`人物著录号\` = hp.\`人物著录号\`) AS eventCount
           FROM historical_persons hp`,
      ),
      query(
        `SELECT tp.\`文本人物著录号\` AS id, tp.\`规范称谓\` AS name, tp.\`人物类别\` AS category,
                tp.\`朝代描述\` AS dynastyDesc,
                (SELECT COUNT(*) FROM person_occurrences o
                  WHERE o.\`文本人物著录号\` = tp.\`文本人物著录号\`) AS occurrenceCount
           FROM textual_persons tp
          ORDER BY tp.\`文本人物著录号\``,
      ),
    ])

    // 首页人物长卷：按朝代排序后等距抽取，保证从春秋到近现代都有代表
    const personFlow = persons
      .sort(
        (a, b) =>
          dynastyRank(a.dynasty) - dynastyRank(b.dynasty) ||
          String(a.name ?? '').localeCompare(String(b.name ?? ''), 'zh-Hans-CN'),
      )
      .filter((_, index) => index % 2 === 0)
      .slice(0, 24)

    const aliases = await query(
      `SELECT \`古籍编号\` AS bookId, \`别名\` AS alias
         FROM ancient_book_aliases
        ORDER BY \`古籍编号\`, \`别名\``,
    )

    const aliasMap = new Map()
    for (const row of aliases) {
      const list = aliasMap.get(row.bookId) ?? []
      list.push(row.alias)
      aliasMap.set(row.bookId, list)
    }

    const responsibilityMap = new Map()
    for (const row of responsibilities) {
      const list = responsibilityMap.get(row.bookId) ?? []
      list.push({ name: row.personName, role: row.role })
      responsibilityMap.set(row.bookId, list)
    }

    const sourceMap = await getSourcesByRecordIds(latestRecords.map((item) => item.id))

    res.json({
      stats,
      books: books.map((book) => ({
        ...book,
        aliases: aliasMap.get(book.id) ?? [],
        responsibilities: responsibilityMap.get(book.id) ?? [],
      })),
      persons: personFlow,
      textualPersons,
      latestRecords: latestRecords.map((record) => {
        const source = sourceMap.get(record.id)
        return {
          ...record,
          sourceCount: source?.total ?? 0,
          source: source?.items?.[0] ?? null,
        }
      }),
    })
  }),
)

router.get(
  '/about',
  wrap(async (_req, res) => {
    const stats = await queryOne(
      `SELECT (SELECT COUNT(*) FROM ancient_books)        AS books,
              (SELECT COUNT(*) FROM editions)            AS editions,
              (SELECT COUNT(*) FROM volumes)             AS volumes,
              (SELECT COUNT(*) FROM records)             AS records,
              (SELECT COUNT(*) FROM historical_persons)  AS historicalPersons,
              (SELECT COUNT(*) FROM textual_persons)     AS textualPersons,
              (SELECT COUNT(*) FROM historical_events)   AS historicalEvents,
              (SELECT COUNT(*) FROM textual_events)      AS textualEvents,
              (SELECT COUNT(*) FROM record_interpretations) AS interpretations,
              (SELECT COUNT(*) FROM repositories)        AS repositories,
              (SELECT COUNT(*) FROM digital_resources)   AS digitalResources`,
    )
    res.json({ stats })
  }),
)

export default router