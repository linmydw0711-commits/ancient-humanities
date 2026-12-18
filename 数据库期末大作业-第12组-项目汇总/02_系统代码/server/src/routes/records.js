import { Router } from 'express'
import { count, query, queryOne } from '../db.js'
import { intParam, likeEscape, notFound, wrap } from '../http.js'
import { getSourcesByRecordIds } from '../services/sources.js'
import { compareVolume } from '../utils/volume.js'

const router = Router()

router.get(
  '/records',
  wrap(async (req, res) => {
    const q = String(req.query.q ?? '').trim()
    const type = String(req.query.type ?? '').trim()
    const status = String(req.query.status ?? '').trim()
    const bookId = String(req.query.book_id ?? '').trim()
    const sourceType = String(req.query.source_type ?? '').trim()
    const page = intParam(req.query.page, 1)
    const pageSize = 10

    const where = []
    const params = []

    if (q) {
      where.push('(r.`记载著录号` LIKE ? OR r.`原文内容` LIKE ?)')
      const like = `%${likeEscape(q)}%`
      params.push(like, like)
    }
    if (type) {
      where.push('r.`记载类型` = ?')
      params.push(type)
    }
    if (status) {
      where.push('r.`文本校验状态` = ?')
      params.push(status)
    }
    if (bookId) {
      where.push(`(EXISTS (SELECT 1 FROM record_edition_sources s WHERE s.\`记载著录号\` = r.\`记载著录号\` AND s.\`古籍编号\` = ?)
        OR EXISTS (SELECT 1 FROM record_volume_sources s WHERE s.\`记载著录号\` = r.\`记载著录号\` AND s.\`古籍编号\` = ?))`)
      params.push(bookId, bookId)
    }
    if (sourceType === 'edition') {
      where.push(
        'EXISTS (SELECT 1 FROM record_edition_sources s WHERE s.`记载著录号` = r.`记载著录号`)',
      )
    } else if (sourceType === 'volume') {
      where.push('EXISTS (SELECT 1 FROM record_volume_sources s WHERE s.`记载著录号` = r.`记载著录号`)')
    } else if (sourceType === 'none') {
      where.push(`NOT EXISTS (SELECT 1 FROM record_edition_sources s WHERE s.\`记载著录号\` = r.\`记载著录号\`)
        AND NOT EXISTS (SELECT 1 FROM record_volume_sources s WHERE s.\`记载著录号\` = r.\`记载著录号\`)`)
    }

    const whereSql = where.length ? `WHERE ${where.join(' AND ')}` : ''

    const [total, types, statuses, books] = await Promise.all([
      count(`SELECT COUNT(*) AS c FROM records r ${whereSql}`, params),
      query(
        "SELECT DISTINCT `记载类型` AS value FROM records WHERE `记载类型` IS NOT NULL AND `记载类型` <> '' ORDER BY `记载类型`",
      ),
      query(
        "SELECT DISTINCT `文本校验状态` AS value FROM records WHERE `文本校验状态` IS NOT NULL AND `文本校验状态` <> '' ORDER BY `文本校验状态`",
      ),
      query(
        `SELECT DISTINCT b.\`古籍编号\` AS id, b.\`正题名\` AS title
           FROM ancient_books b
          WHERE EXISTS (SELECT 1 FROM record_edition_sources s WHERE s.\`古籍编号\` = b.\`古籍编号\`)
             OR EXISTS (SELECT 1 FROM record_volume_sources s WHERE s.\`古籍编号\` = b.\`古籍编号\`)
          ORDER BY b.\`古籍编号\``,
      ),
    ])

    if (!total) {
      res.json({
        total: 0,
        page: 1,
        pageSize,
        items: [],
        filters: {
          types: types.map((row) => row.value),
          statuses: statuses.map((row) => row.value),
          books,
        },
      })
      return
    }

    const lastPage = Math.max(1, Math.ceil(total / pageSize))
    const currentPage = Math.min(page, lastPage)

    const rows = await query(
      `SELECT r.\`记载著录号\` AS id, r.\`记载类型\` AS type, r.\`原文内容\` AS content,
              r.\`文本校验状态\` AS verifyStatus,
              (SELECT COUNT(*) FROM record_interpretations i WHERE i.\`记载著录号\` = r.\`记载著录号\`) AS interpretationCount
         FROM records r ${whereSql}
        ORDER BY r.\`记载著录号\`
        LIMIT ? OFFSET ?`,
      [...params, pageSize, (currentPage - 1) * pageSize],
    )

    const sourceMap = await getSourcesByRecordIds(rows.map((row) => row.id))

    res.json({
      total,
      page: currentPage,
      pageSize,
      filters: {
        types: types.map((row) => row.value),
        statuses: statuses.map((row) => row.value),
        books,
      },
      items: rows.map((row) => {
        const source = sourceMap.get(row.id)
        const items = source?.items ?? []
        const books = [...new Map(items.map((item) => [item.bookId, item.bookTitle])).entries()].map(
          ([id, title]) => ({ id, title }),
        )
        return {
          ...row,
          books,
          sourceCount: source?.total ?? 0,
          source: items[0] ?? null,
        }
      }),
    })
  }),
)

router.get(
  '/records/:recordId',
  wrap(async (req, res) => {
    const recordId = String(req.params.recordId)
    const record = await queryOne(
      `SELECT \`记载著录号\` AS id, \`记载类型\` AS type, \`原文内容\` AS content,
              \`文本校验状态\` AS verifyStatus
         FROM records WHERE \`记载著录号\` = ?`,
      [recordId],
    )
    if (!record) throw notFound('未找到该记载')

    const [editionSources, volumeSources, occurrences, mentions, interpretations] = await Promise.all([
      query(
        `SELECT s.\`古籍编号\` AS bookId, b.\`正题名\` AS bookTitle, s.\`版本名称\` AS editionName,
                s.\`起始页叶\` AS pageFrom, s.\`结束页叶\` AS pageTo, s.\`位置类型\` AS positionType
           FROM record_edition_sources s
           JOIN ancient_books b ON b.\`古籍编号\` = s.\`古籍编号\`
          WHERE s.\`记载著录号\` = ?
          ORDER BY s.\`古籍编号\`, s.\`版本名称\`, s.\`定位序号\``,
        [recordId],
      ),
      query(
        `SELECT s.\`古籍编号\` AS bookId, b.\`正题名\` AS bookTitle, s.\`版本名称\` AS editionName,
                s.\`卷次\` AS volumeNo, v.\`卷名\` AS volumeName,
                s.\`起始页叶\` AS pageFrom, s.\`结束页叶\` AS pageTo, s.\`位置类型\` AS positionType
           FROM record_volume_sources s
           JOIN ancient_books b ON b.\`古籍编号\` = s.\`古籍编号\`
           LEFT JOIN volumes v ON v.\`古籍编号\` = s.\`古籍编号\` AND v.\`版本名称\` = s.\`版本名称\` AND v.\`卷次\` = s.\`卷次\`
          WHERE s.\`记载著录号\` = ?
          ORDER BY s.\`古籍编号\`, s.\`版本名称\`, s.\`定位序号\``,
        [recordId],
      ),
      query(
        `SELECT o.\`出现序号\` AS occurrenceNo, o.\`文本人物著录号\` AS textualPersonId,
                t.\`规范称谓\` AS textualPersonName, t.\`人物类别\` AS category,
                o.\`当次称谓\` AS appellation, o.\`当次角色\` AS role, o.\`文本位置说明\` AS positionNote
           FROM person_occurrences o
           JOIN textual_persons t ON t.\`文本人物著录号\` = o.\`文本人物著录号\`
          WHERE o.\`记载著录号\` = ?
          ORDER BY o.\`出现序号\`, o.\`文本人物著录号\``,
        [recordId],
      ),
      query(
        `SELECT m.\`文本事件名称\` AS textualEventName, m.\`记述序号\` AS mentionNo,
                m.\`当次事件角色\` AS role, m.\`记述状态\` AS mentionStatus,
                m.\`时间表达\` AS timeExpression, m.\`地点表达\` AS placeExpression,
                m.\`背景表达\` AS backgroundExpression, t.\`事件类型\` AS eventType
           FROM event_mentions m
           LEFT JOIN textual_events t ON t.\`文本事件名称\` = m.\`文本事件名称\`
          WHERE m.\`记载著录号\` = ?
          ORDER BY m.\`文本事件名称\`, m.\`记述序号\``,
        [recordId],
      ),
      query(
        `SELECT \`解读序号\` AS interpretationNo, \`研究者署名\` AS researcher,
                \`发表出处\` AS publication, \`发表年份\` AS publishYear,
                \`解读内容\` AS content, \`核验状态\` AS verifyStatus
           FROM record_interpretations
          WHERE \`记载著录号\` = ?
          ORDER BY \`解读序号\``,
        [recordId],
      ),
    ])

    const personCorrespondenceRows = occurrences.length
      ? await query(
          `SELECT c.\`文本人物著录号\` AS textualPersonId, c.\`人物著录号\` AS personId,
                  h.\`正名\` AS personName, c.\`对应判断\` AS judgment, c.\`核定状态\` AS status
             FROM person_correspondences c
             JOIN historical_persons h ON h.\`人物著录号\` = c.\`人物著录号\`
            WHERE c.\`文本人物著录号\` IN (${[...new Set(occurrences.map((row) => row.textualPersonId))]
              .map(() => '?')
              .join(', ')})`,
          [...new Set(occurrences.map((row) => row.textualPersonId))],
        )
      : []

    const correspondenceMap = new Map()
    for (const row of personCorrespondenceRows) {
      const list = correspondenceMap.get(row.textualPersonId) ?? []
      list.push(row)
      correspondenceMap.set(row.textualPersonId, list)
    }

    const relatedPersons = mentions.length
      ? await query(
          `SELECT e.\`文本事件名称\` AS textualEventName, e.\`出现序号\` AS occurrenceNo,
                  e.\`文本人物著录号\` AS textualPersonId, t.\`规范称谓\` AS textualPersonName,
                  e.\`人物角色\` AS role
             FROM event_related_persons e
             LEFT JOIN textual_persons t ON t.\`文本人物著录号\` = e.\`文本人物著录号\`
            WHERE e.\`记载著录号\` = ?
            ORDER BY e.\`文本事件名称\`, e.\`出现序号\``,
          [recordId],
        )
      : []

    const booksInvolved = [...new Map([...editionSources, ...volumeSources].map((row) => [row.bookId, row])).values()]

    const warnings = []
    for (const edition of editionSources) {
      const conflict = volumeSources.find(
        (row) => row.bookId === edition.bookId && row.editionName === edition.editionName,
      )
      if (conflict) {
        warnings.push(
          `该记录在《${edition.bookTitle}》${edition.editionName} 同一版本同时存在版本级与卷册级出处，请核对`,
        )
      }
    }

    res.json({
      record,
      booksInvolved,
      editionSources,
      volumeSources,
      occurrences: occurrences.map((row) => ({
        ...row,
        correspondences: correspondenceMap.get(row.textualPersonId) ?? [],
      })),
      mentions: mentions.map((row) => ({
        ...row,
        relatedPersons: relatedPersons.filter(
          (item) => item.textualEventName === row.textualEventName && item.occurrenceNo === row.mentionNo,
        ),
      })),
      interpretations,
      warnings,
      volumeOrder: volumeSources.map((row) => row.volumeNo).sort(compareVolume),
    })
  }),
)

export default router