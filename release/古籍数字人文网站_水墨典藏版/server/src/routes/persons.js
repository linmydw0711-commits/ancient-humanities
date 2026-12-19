import { Router } from 'express'
import { count, query, queryOne } from '../db.js'
import { intParam, likeEscape, notFound, wrap } from '../http.js'
import { getSourcesByRecordIds } from '../services/sources.js'
import { byPinyin, comparePersonByDynasty, dynastyRank } from '../utils/sort.js'
import { compareVolume } from '../utils/volume.js'

const router = Router()

function groupAliases(rows) {
  const map = new Map()
  for (const row of rows) {
    const list = map.get(row.personId) ?? []
    list.push({ name: row.alias, type: row.aliasType })
    map.set(row.personId, list)
  }
  return map
}

router.get(
  '/persons',
  wrap(async (req, res) => {
    const tab = req.query.tab === 'textual' ? 'textual' : 'historical'
    const q = String(req.query.q ?? '').trim()
    const dynasty = String(req.query.dynasty ?? '').trim()
    const identity = String(req.query.identity ?? '').trim()
    const category = String(req.query.category ?? '').trim()
    const sort = String(req.query.sort ?? '').trim()
    const page = intParam(req.query.page, 1)
    const pageSize = 12

    const [historicalTotal, textualTotal] = await Promise.all([
      count('SELECT COUNT(*) AS c FROM historical_persons'),
      count('SELECT COUNT(*) AS c FROM textual_persons'),
    ])

    if (tab === 'historical') {
      const where = []
      const params = []
      if (q) {
        where.push(`(hp.\`正名\` LIKE ? OR EXISTS (
          SELECT 1 FROM historical_person_aliases a WHERE a.\`人物著录号\` = hp.\`人物著录号\` AND a.\`名号\` LIKE ?))`)
        const like = `%${likeEscape(q)}%`
        params.push(like, like)
      }
      if (dynasty) {
        where.push('hp.`朝代` = ?')
        params.push(dynasty)
      }
      if (identity) {
        where.push('hp.`身份` = ?')
        params.push(identity)
      }
      const whereSql = where.length ? `WHERE ${where.join(' AND ')}` : ''
      const offset = (page - 1) * pageSize
      const selectSql = `SELECT hp.\`人物著录号\` AS id, hp.\`正名\` AS name, hp.\`朝代\` AS dynasty,
                  hp.\`生卒年代\` AS birthDeath, hp.\`籍贯\` AS hometown, hp.\`身份\` AS identity
             FROM historical_persons hp ${whereSql}`

      /** 默认按著录号；朝代、拼音排序需先全量取出，再截取当前页 */
      const loadPeople = async () => {
        if (sort === 'dynasty' || sort === 'pinyin') {
          const rows = await query(selectSql)
          rows.sort(sort === 'dynasty' ? comparePersonByDynasty : (a, b) => byPinyin(a.name, b.name))
          return rows.slice(offset, offset + pageSize)
        }
        return query(`${selectSql} ORDER BY hp.\`人物著录号\` LIMIT ? OFFSET ?`, [...params, pageSize, offset])
      }

      const [total, options, people] = await Promise.all([
        count(`SELECT COUNT(*) AS c FROM historical_persons hp ${whereSql}`, params),
        Promise.all([
          query(
            "SELECT DISTINCT `朝代` AS value FROM historical_persons WHERE `朝代` IS NOT NULL AND `朝代` <> '' ORDER BY `朝代`",
          ),
          query(
            "SELECT DISTINCT `身份` AS value FROM historical_persons WHERE `身份` IS NOT NULL AND `身份` <> '' ORDER BY `身份`",
          ),
        ]),
        loadPeople(),
      ])

      const ids = people.map((item) => item.id)
      const aliasRows = ids.length
        ? await query(
            `SELECT \`人物著录号\` AS personId, \`名号\` AS alias, \`名号类型\` AS aliasType
               FROM historical_person_aliases
              WHERE \`人物著录号\` IN (${ids.map(() => '?').join(', ')})
              ORDER BY \`名号类型\`, \`名号\``,
            ids,
          )
        : []
      const aliasMap = groupAliases(aliasRows)

      const nameCounts = ids.length
        ? await query(
            `SELECT \`正名\` AS name, COUNT(*) AS c FROM historical_persons
              WHERE \`正名\` IN (${ids.map(() => '?').join(', ')}) GROUP BY \`正名\``,
            ids.map((id) => people.find((p) => p.id === id)?.name ?? ''),
          )
        : []
      const duplicateNames = new Set(nameCounts.filter((row) => Number(row.c) > 1).map((row) => row.name))

      res.json({
        tab,
        page: Math.min(page, Math.max(1, Math.ceil(total / pageSize))),
        pageSize,
        total,
        counts: { historical: historicalTotal, textual: textualTotal },
        filters: {
          dynasties: options[0].map((row) => row.value),
          identities: options[1].map((row) => row.value),
        },
        items: people.map((person) => ({
          ...person,
          aliases: aliasMap.get(person.id) ?? [],
          hasSameName: duplicateNames.has(person.name),
        })),
      })
      return
    }

    const where = []
    const params = []
    if (q) {
      where.push('tp.`规范称谓` LIKE ?')
      params.push(`%${likeEscape(q)}%`)
    }
    if (category) {
      where.push('tp.`人物类别` = ?')
      params.push(category)
    }
    const whereSql = where.length ? `WHERE ${where.join(' AND ')}` : ''
    const offset = (page - 1) * pageSize
    const selectSql = `SELECT tp.\`文本人物著录号\` AS id, tp.\`规范称谓\` AS name, tp.\`人物类别\` AS category,
                tp.\`身份描述\` AS identityDesc, tp.\`朝代描述\` AS dynastyDesc,
                (SELECT COUNT(*) FROM person_occurrences o WHERE o.\`文本人物著录号\` = tp.\`文本人物著录号\`) AS occurrenceCount,
                (SELECT LEFT(r.\`原文内容\`, 50)
                   FROM person_occurrences o
                   JOIN records r ON r.\`记载著录号\` = o.\`记载著录号\`
                  WHERE o.\`文本人物著录号\` = tp.\`文本人物著录号\`
                  ORDER BY o.\`记载著录号\`, o.\`出现序号\`
                  LIMIT 1) AS snippet
           FROM textual_persons tp ${whereSql}`

    const loadPeople = async () => {
      if (sort === 'dynasty' || sort === 'pinyin') {
        const rows = await query(selectSql)
        rows.sort((a, b) => {
          if (sort === 'dynasty') {
            const rankDiff = dynastyRank(a.dynastyDesc) - dynastyRank(b.dynastyDesc)
            if (rankDiff !== 0) return rankDiff
          }
          return byPinyin(a.name, b.name)
        })
        return rows.slice(offset, offset + pageSize)
      }
      return query(`${selectSql} ORDER BY tp.\`文本人物著录号\` LIMIT ? OFFSET ?`, [...params, pageSize, offset])
    }

    const [total, categories, people] = await Promise.all([
      count(`SELECT COUNT(*) AS c FROM textual_persons tp ${whereSql}`, params),
      query(
        "SELECT DISTINCT `人物类别` AS value FROM textual_persons WHERE `人物类别` IS NOT NULL AND `人物类别` <> '' ORDER BY `人物类别`",
      ),
      loadPeople(),
    ])

    const ids = people.map((item) => item.id)
    const correspondences = ids.length
      ? await query(
          `SELECT pc.\`文本人物著录号\` AS textualPersonId, pc.\`人物著录号\` AS personId,
                  hp.\`正名\` AS personName, pc.\`对应判断\` AS judgment, pc.\`核定状态\` AS status
             FROM person_correspondences pc
             JOIN historical_persons hp ON hp.\`人物著录号\` = pc.\`人物著录号\`
            WHERE pc.\`文本人物著录号\` IN (${ids.map(() => '?').join(', ')})
            ORDER BY pc.\`文本人物著录号\``,
          ids,
        )
      : []

    const correspondenceMap = new Map()
    for (const row of correspondences) {
      const list = correspondenceMap.get(row.textualPersonId) ?? []
      list.push(row)
      correspondenceMap.set(row.textualPersonId, list)
    }

    res.json({
      tab,
      page: Math.min(page, Math.max(1, Math.ceil(total / pageSize))),
      pageSize,
      total,
      counts: { historical: historicalTotal, textual: textualTotal },
      filters: { categories: categories.map((row) => row.value) },
      items: people.map((person) => {
        const list = correspondenceMap.get(person.id) ?? []
        const confirmed = list.find((item) => item.judgment === '同一' && item.status === '已确认')
        const fallback = list.find((item) => item.judgment === '同一') ?? list[0] ?? null
        return { ...person, correspondence: confirmed ?? fallback, correspondenceCount: list.length }
      }),
    })
  }),
)

router.get(
  '/persons/:personId',
  wrap(async (req, res) => {
    const personId = String(req.params.personId)
    const person = await queryOne(
      `SELECT \`人物著录号\` AS id, \`正名\` AS name, \`朝代\` AS dynasty, \`生卒年代\` AS birthDeath,
              \`籍贯\` AS hometown, \`身份\` AS identity
         FROM historical_persons WHERE \`人物著录号\` = ?`,
      [personId],
    )
    if (!person) throw notFound('未找到该人物')

    const [aliases, authorship, editionResponsibilities, events, correspondences] = await Promise.all([
      query(
        `SELECT \`名号\` AS name, \`名号类型\` AS type FROM historical_person_aliases
          WHERE \`人物著录号\` = ? ORDER BY \`名号类型\`, \`名号\``,
        [personId],
      ),
      query(
        `SELECT r.\`古籍编号\` AS bookId, b.\`正题名\` AS bookTitle, r.\`责任类型\` AS role,
                r.\`核定状态\` AS status, r.\`依据说明\` AS basis
           FROM authorship_responsibilities r
           JOIN ancient_books b ON b.\`古籍编号\` = r.\`古籍编号\`
          WHERE r.\`人物著录号\` = ?
          ORDER BY r.\`古籍编号\`, r.\`责任类型\``,
        [personId],
      ),
      query(
        `SELECT r.\`古籍编号\` AS bookId, b.\`正题名\` AS bookTitle, r.\`版本名称\` AS editionName,
                r.\`责任类型\` AS role, r.\`核定状态\` AS status, r.\`依据说明\` AS basis
           FROM edition_responsibilities r
           JOIN ancient_books b ON b.\`古籍编号\` = r.\`古籍编号\`
          WHERE r.\`人物著录号\` = ?
          ORDER BY r.\`古籍编号\`, r.\`版本名称\``,
        [personId],
      ),
      query(
        `SELECT p.\`事件名称\` AS eventName, p.\`参与角色\` AS role, p.\`参与方式\` AS manner,
                e.\`事件类型\` AS eventType
           FROM event_participations p
           JOIN historical_events e ON e.\`事件名称\` = p.\`事件名称\`
          WHERE p.\`人物著录号\` = ?
          ORDER BY p.\`事件名称\``,
        [personId],
      ),
      query(
        `SELECT c.\`文本人物著录号\` AS textualPersonId, t.\`规范称谓\` AS textualPersonName,
                t.\`人物类别\` AS category, c.\`对应判断\` AS judgment, c.\`核定状态\` AS status,
                c.\`依据摘要\` AS basis
           FROM person_correspondences c
           JOIN textual_persons t ON t.\`文本人物著录号\` = c.\`文本人物著录号\`
          WHERE c.\`人物著录号\` = ?
          ORDER BY c.\`文本人物著录号\``,
        [personId],
      ),
    ])

    const confirmedTexualIds = correspondences
      .filter((item) => item.judgment === '同一' && item.status === '已确认')
      .map((item) => item.textualPersonId)
    const pendingTexualIds = correspondences
      .filter((item) => item.judgment === '同一' && item.status !== '已确认')
      .map((item) => item.textualPersonId)

    async function loadOccurrences(ids) {
      if (!ids.length) return []
      const rows = await query(
        `SELECT o.\`记载著录号\` AS recordId, o.\`文本人物著录号\` AS textualPersonId,
                o.\`出现序号\` AS occurrenceNo, o.\`当次称谓\` AS appellation, o.\`当次角色\` AS role,
                o.\`文本位置说明\` AS positionNote, r.\`原文内容\` AS content, r.\`文本校验状态\` AS verifyStatus,
                t.\`规范称谓\` AS textualPersonName
           FROM person_occurrences o
           JOIN records r ON r.\`记载著录号\` = o.\`记载著录号\`
           JOIN textual_persons t ON t.\`文本人物著录号\` = o.\`文本人物著录号\`
          WHERE o.\`文本人物著录号\` IN (${ids.map(() => '?').join(', ')})
          ORDER BY o.\`记载著录号\`, o.\`出现序号\``,
        ids,
      )
      const sourceMap = await getSourcesByRecordIds([...new Set(rows.map((row) => row.recordId))])
      return rows.map((row) => ({
        ...row,
        source: sourceMap.get(row.recordId)?.items?.[0] ?? null,
        sourceCount: sourceMap.get(row.recordId)?.total ?? 0,
      }))
    }

    const [occurrences, pendingOccurrences] = await Promise.all([
      loadOccurrences(confirmedTexualIds),
      loadOccurrences(pendingTexualIds),
    ])

    res.json({
      person,
      aliases,
      authorship,
      editionResponsibilities,
      events,
      correspondences,
      occurrences,
      pendingOccurrences,
    })
  }),
)

router.get(
  '/textual-persons/:textualPersonId',
  wrap(async (req, res) => {
    const textualPersonId = String(req.params.textualPersonId)
    const person = await queryOne(
      `SELECT \`文本人物著录号\` AS id, \`规范称谓\` AS name, \`人物类别\` AS category,
              \`身份描述\` AS identityDesc, \`朝代描述\` AS dynastyDesc
         FROM textual_persons WHERE \`文本人物著录号\` = ?`,
      [textualPersonId],
    )
    if (!person) throw notFound('未找到该文本人物')

    const [correspondences, occurrences, relatedEvents] = await Promise.all([
      query(
        `SELECT c.\`人物著录号\` AS personId, p.\`正名\` AS personName, p.\`朝代\` AS dynasty,
                c.\`对应判断\` AS judgment, c.\`核定状态\` AS status, c.\`依据摘要\` AS basis
           FROM person_correspondences c
           JOIN historical_persons p ON p.\`人物著录号\` = c.\`人物著录号\`
          WHERE c.\`文本人物著录号\` = ?
          ORDER BY c.\`人物著录号\``,
        [textualPersonId],
      ),
      query(
        `SELECT o.\`记载著录号\` AS recordId, o.\`出现序号\` AS occurrenceNo, o.\`当次称谓\` AS appellation,
                o.\`当次角色\` AS role, o.\`文本位置说明\` AS positionNote,
                r.\`原文内容\` AS content, r.\`文本校验状态\` AS verifyStatus
           FROM person_occurrences o
           JOIN records r ON r.\`记载著录号\` = o.\`记载著录号\`
          WHERE o.\`文本人物著录号\` = ?
          ORDER BY o.\`记载著录号\`, o.\`出现序号\``,
        [textualPersonId],
      ),
      query(
        `SELECT e.\`文本事件名称\` AS textualEventName, e.\`人物角色\` AS role,
                e.\`记载著录号\` AS recordId, e.\`出现序号\` AS occurrenceNo, t.\`事件类型\` AS eventType
           FROM event_related_persons e
           LEFT JOIN textual_events t ON t.\`文本事件名称\` = e.\`文本事件名称\`
          WHERE e.\`文本人物著录号\` = ?
          ORDER BY e.\`记载著录号\`, e.\`出现序号\``,
        [textualPersonId],
      ),
    ])

    const sourceMap = await getSourcesByRecordIds([...new Set(occurrences.map((row) => row.recordId))])

    res.json({
      person,
      correspondences,
      occurrences: occurrences.map((row) => ({
        ...row,
        source: sourceMap.get(row.recordId)?.items?.[0] ?? null,
        sourceCount: sourceMap.get(row.recordId)?.total ?? 0,
      })),
      relatedEvents,
    })
  }),
)

export default router