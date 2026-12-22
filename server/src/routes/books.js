import { Router } from 'express'
import { count, query, queryOne } from '../db.js'
import { badRequest, intParam, likeEscape, notFound, wrap } from '../http.js'
import { getSourcesByRecordIds } from '../services/sources.js'
import { compareVolume, volumeOrder } from '../utils/volume.js'

const router = Router()

const MAKING_ORDER = { 刊本: 1, 抄本: 2, 整理本: 3 }

/** 版本年代：刊本取刊刻年代，抄本取抄写年代，整理本与缺失均视为未著录 */
export function editionYear(edition) {
  if (!edition) return null
  if (edition.makingType === '刊本') return edition.blockYear ?? null
  if (edition.makingType === '抄本') return edition.copyYear ?? null
  return null
}

function sortEditions(list) {
  return [...list].sort((a, b) => {
    const orderDiff = (MAKING_ORDER[a.makingType] ?? 9) - (MAKING_ORDER[b.makingType] ?? 9)
    if (orderDiff !== 0) return orderDiff
    return String(a.editionName).localeCompare(String(b.editionName), 'zh-Hans-CN')
  })
}

async function loadAliases(bookId) {
  const rows = await query(
    'SELECT `别名` AS alias FROM ancient_book_aliases WHERE `古籍编号` = ? ORDER BY `别名`',
    [bookId],
  )
  return rows.map((row) => row.alias)
}

/** 取书籍列表的主要责任者：优先“作者/编者且已确认” */
function pickPrimaryResponsibilities(rows) {
  const primaryRoles = ['作者', '编者', '编纂者', '传统归属']
  const byRole = rows.filter((row) => primaryRoles.includes(row.role))
  const preferred = byRole.filter((row) => row.status === '已确认')
  if (preferred.length) return preferred
  // 撰述责任即使尚存疑，也比注释者更适合作“主要责任者”
  if (byRole.length) return byRole
  const confirmed = rows.filter((row) => row.status === '已确认')
  if (confirmed.length) return confirmed
  return rows
}

router.get(
  '/books',
  wrap(async (req, res) => {
    const q = String(req.query.q ?? '').trim()
    const type = String(req.query.type ?? '').trim()
    const era = String(req.query.era ?? '').trim()
    const sort = String(req.query.sort ?? 'id').trim()
    const page = intParam(req.query.page, 1)
    const pageSize = 10

    const where = []
    const params = []

    if (q) {
      where.push(`(b.\`正题名\` LIKE ? OR b.\`古籍编号\` LIKE ?
        OR EXISTS (SELECT 1 FROM ancient_book_aliases a WHERE a.\`古籍编号\` = b.\`古籍编号\` AND a.\`别名\` LIKE ?))`)
      const like = `%${likeEscape(q)}%`
      params.push(like, like, like)
    }
    if (type) {
      where.push('b.`文献类型` = ?')
      params.push(type)
    }
    if (era) {
      where.push('b.`成书年代` = ?')
      params.push(era)
    }

    const whereSql = where.length ? `WHERE ${where.join(' AND ')}` : ''

    const orderMap = {
      id: 'b.`古籍编号` ASC',
      id_desc: 'b.`古籍编号` DESC',
      era: 'b.`成书年代` ASC, b.`古籍编号` ASC',
      editions: 'editionCount DESC, b.`古籍编号` ASC',
    }
    const orderSql = orderMap[sort] ?? orderMap.id

    const total = await count(
      `SELECT COUNT(DISTINCT b.\`古籍编号\`) AS total FROM ancient_books b ${whereSql}`,
      params,
    )

    const [types, eras] = await Promise.all([
      query(
        "SELECT DISTINCT `文献类型` AS value FROM ancient_books WHERE `文献类型` IS NOT NULL AND `文献类型` <> '' ORDER BY `文献类型`",
      ),
      query(
        "SELECT DISTINCT `成书年代` AS value FROM ancient_books WHERE `成书年代` IS NOT NULL AND `成书年代` <> '' ORDER BY `成书年代`",
      ),
    ])

    if (total === 0) {
      res.json({
        total: 0,
        page: 1,
        pageSize,
        items: [],
        filters: { types: types.map((r) => r.value), eras: eras.map((r) => r.value) },
      })
      return
    }

    const lastPage = Math.max(1, Math.ceil(total / pageSize))
    const currentPage = Math.min(page, lastPage)

    const books = await query(
      `SELECT b.\`古籍编号\` AS id, b.\`正题名\` AS title, b.\`文献类型\` AS type,
              b.\`成书年代\` AS era, b.\`总卷数\` AS totalVolumes,
              (SELECT COUNT(*) FROM editions e WHERE e.\`古籍编号\` = b.\`古籍编号\`) AS editionCount
         FROM ancient_books b
         ${whereSql}
         ORDER BY ${orderSql}
         LIMIT ? OFFSET ?`,
      [...params, pageSize, (currentPage - 1) * pageSize],
    )

    const ids = books.map((book) => book.id)
    const [aliasRows, responsibilityRows] = ids.length
      ? await Promise.all([
          query(
            `SELECT \`古籍编号\` AS bookId, \`别名\` AS alias FROM ancient_book_aliases
              WHERE \`古籍编号\` IN (${ids.map(() => '?').join(', ')}) ORDER BY \`别名\``,
            ids,
          ),
          query(
            `SELECT r.\`古籍编号\` AS bookId, p.\`正名\` AS name, r.\`责任类型\` AS role, r.\`核定状态\` AS status
               FROM authorship_responsibilities r
               JOIN historical_persons p ON p.\`人物著录号\` = r.\`人物著录号\`
              WHERE r.\`古籍编号\` IN (${ids.map(() => '?').join(', ')})
              ORDER BY r.\`古籍编号\`, CASE r.\`责任类型\`
                         WHEN '作者' THEN 1 WHEN '传统归属' THEN 2 WHEN '编者' THEN 3
                         WHEN '编纂者' THEN 4 WHEN '笺注者' THEN 5 WHEN '注释者' THEN 6
                         WHEN '序跋作者' THEN 7 ELSE 8 END`,
            ids,
          ),
        ])
      : [[], []]

    const aliasMap = new Map()
    for (const row of aliasRows) {
      const list = aliasMap.get(row.bookId) ?? []
      list.push(row.alias)
      aliasMap.set(row.bookId, list)
    }

    const responsibilityMap = new Map()
    for (const row of responsibilityRows) {
      const list = responsibilityMap.get(row.bookId) ?? []
      list.push({ name: row.name, role: row.role, status: row.status })
      responsibilityMap.set(row.bookId, list)
    }

    res.json({
      total,
      page: currentPage,
      pageSize,
      items: books.map((book) => ({
        ...book,
        aliases: aliasMap.get(book.id) ?? [],
        responsibilities: pickPrimaryResponsibilities(responsibilityMap.get(book.id) ?? []),
      })),
      filters: { types: types.map((r) => r.value), eras: eras.map((r) => r.value) },
    })
  }),
)

router.get(
  '/books/:bookId',
  wrap(async (req, res) => {
    const bookId = String(req.params.bookId)
    const book = await queryOne(
      `SELECT \`古籍编号\` AS id, \`正题名\` AS title, \`文献类型\` AS type, \`成书年代\` AS era,
              \`总卷数\` AS totalVolumes, \`提要\` AS summary
         FROM ancient_books WHERE \`古籍编号\` = ?`,
      [bookId],
    )
    if (!book) throw notFound('未找到该古籍')

    const [aliases, editions, responsibilities, recordRows] = await Promise.all([
      loadAliases(bookId),
      query(
        `SELECT e.\`版本名称\` AS editionName, e.\`制作方式\` AS makingType, e.\`刊刻年代\` AS blockYear,
                e.\`抄写年代\` AS copyYear, e.\`完整性说明\` AS completeness, e.\`版式\` AS layout,
                e.\`著录备注\` AS remark,
                (SELECT COUNT(*) FROM volumes v WHERE v.\`古籍编号\` = e.\`古籍编号\` AND v.\`版本名称\` = e.\`版本名称\`) AS volumeCount
           FROM editions e WHERE e.\`古籍编号\` = ?`,
        [bookId],
      ),
      query(
        `SELECT p.\`人物著录号\` AS personId, p.\`正名\` AS name, r.\`责任类型\` AS role,
                r.\`核定状态\` AS status, r.\`依据说明\` AS basis
           FROM authorship_responsibilities r
           JOIN historical_persons p ON p.\`人物著录号\` = r.\`人物著录号\`
          WHERE r.\`古籍编号\` = ?
          ORDER BY CASE r.\`责任类型\`
                    WHEN '作者' THEN 1 WHEN '传统归属' THEN 2 WHEN '编者' THEN 3
                    WHEN '编纂者' THEN 4 WHEN '笺注者' THEN 5 WHEN '注释者' THEN 6
                    WHEN '序跋作者' THEN 7 ELSE 8 END, p.\`人物著录号\``,
        [bookId],
      ),
      query(
        `SELECT \`记载著录号\` AS id, \`记载类型\` AS type, \`原文内容\` AS content, \`文本校验状态\` AS verifyStatus
           FROM records
          WHERE \`记载著录号\` IN (
            SELECT \`记载著录号\` FROM record_edition_sources WHERE \`古籍编号\` = ?
            UNION SELECT \`记载著录号\` FROM record_volume_sources WHERE \`古籍编号\` = ?
          )
          ORDER BY \`记载著录号\``,
        [bookId, bookId],
      ),
    ])

    const editionNames = editions.map((item) => item.editionName)
    const [collections, volumeStatRows, editionResponsibilityRows] = editionNames.length
      ? await Promise.all([
          query(
            `SELECT c.\`版本名称\` AS editionName, c.\`藏所名称\` AS repositoryName,
                    c.\`保存状况\` AS conditionState, c.\`入藏时间\` AS accessionDate
               FROM collections c
              WHERE c.\`古籍编号\` = ? ORDER BY c.\`藏所名称\``,
            [bookId],
          ),
          query(
            `SELECT \`版本名称\` AS editionName, COUNT(*) AS total,
                    SUM(CASE WHEN \`存佚状态\` = '存' THEN 1 ELSE 0 END) AS cun,
                    SUM(CASE WHEN \`存佚状态\` = '佚' THEN 1 ELSE 0 END) AS yi,
                    SUM(CASE WHEN \`存佚状态\` = '残' THEN 1 ELSE 0 END) AS can,
                    SUM(CASE WHEN \`存佚状态\` = '待考' OR \`存佚状态\` IS NULL THEN 1 ELSE 0 END) AS daikao
               FROM volumes WHERE \`古籍编号\` = ? GROUP BY \`版本名称\``,
            [bookId],
          ),
          query(
            `SELECT r.\`版本名称\` AS editionName, p.\`正名\` AS name, r.\`责任类型\` AS role,
                    r.\`核定状态\` AS status
               FROM edition_responsibilities r
               JOIN historical_persons p ON p.\`人物著录号\` = r.\`人物著录号\`
              WHERE r.\`古籍编号\` = ?
              ORDER BY r.\`版本名称\`, r.\`责任类型\``,
            [bookId],
          ),
        ])
      : [[], [], []]

    const collectionMap = new Map()
    for (const row of collections) {
      const list = collectionMap.get(row.editionName) ?? []
      list.push({
        repositoryName: row.repositoryName,
        conditionState: row.conditionState,
        accessionDate: row.accessionDate,
      })
      collectionMap.set(row.editionName, list)
    }

    const volumeStatsMap = new Map(
      volumeStatRows.map((row) => [
        row.editionName,
        {
          total: Number(row.total),
          存: Number(row.cun),
          佚: Number(row.yi),
          残: Number(row.can),
          待考: Number(row.daikao),
        },
      ]),
    )

    const editionResponsibilityMap = new Map()
    for (const row of editionResponsibilityRows) {
      const list = editionResponsibilityMap.get(row.editionName) ?? []
      list.push({ name: row.name, role: row.role, status: row.status })
      editionResponsibilityMap.set(row.editionName, list)
    }

    const sourceMap = await getSourcesByRecordIds(recordRows.map((row) => row.id))

    res.json({
      book: { ...book, aliases },
      editions: sortEditions(
        editions.map((item) => {
          const editionCollections = collectionMap.get(item.editionName) ?? []
          return {
            ...item,
            year: editionYear(item),
            scrolls: item.volumeCount,
            repositories: editionCollections.map((collection) => collection.repositoryName),
            collections: editionCollections,
            volumeStats: volumeStatsMap.get(item.editionName) ?? { total: 0, 存: 0, 佚: 0, 残: 0, 待考: 0 },
            editionResponsibilities: editionResponsibilityMap.get(item.editionName) ?? [],
          }
        }),
      ),
      responsibilities,
      records: recordRows.map((row) => ({
        ...row,
        sources: sourceMap.get(row.id)?.items ?? [],
        sourceCount: sourceMap.get(row.id)?.total ?? 0,
      })),
    })
  }),
)

router.get(
  '/books/:bookId/editions/:editionName',
  wrap(async (req, res) => {
    const bookId = String(req.params.bookId)
    const editionName = String(req.params.editionName)

    const book = await queryOne('SELECT `古籍编号` AS id, `正题名` AS title FROM ancient_books WHERE `古籍编号` = ?', [
      bookId,
    ])
    const edition = await queryOne(
      `SELECT e.\`古籍编号\` AS bookId, e.\`版本名称\` AS editionName, e.\`制作方式\` AS makingType,
              e.\`刊刻年代\` AS blockYear, e.\`抄写年代\` AS copyYear, e.\`完整性说明\` AS completeness,
              e.\`版式\` AS layout, e.\`著录备注\` AS remark
         FROM editions e WHERE e.\`古籍编号\` = ? AND e.\`版本名称\` = ?`,
      [bookId, editionName],
    )
    if (!book || !edition) throw notFound('未找到该版本')

    const [collections, inheritances, volumes, responsibilities, resources] = await Promise.all([
      query(
        `SELECT c.\`藏所名称\` AS repositoryName, r.\`藏所类型\` AS repositoryType, r.\`所在地\` AS location,
                c.\`入藏时间\` AS accessionDate, c.\`保存状况\` AS conditionState, c.\`得书方式\` AS acquisition
           FROM collections c
           LEFT JOIN repositories r ON r.\`藏所名称\` = c.\`藏所名称\`
          WHERE c.\`古籍编号\` = ? AND c.\`版本名称\` = ?
          ORDER BY c.\`藏所名称\``,
        [bookId, editionName],
      ),
      query(
        `SELECT i.\`源古籍编号\` AS sourceBookId, i.\`源版本名称\` AS sourceEdition, b1.\`正题名\` AS sourceBookTitle,
                i.\`承袭古籍编号\` AS derivedBookId, i.\`承袭版本名称\` AS derivedEdition, b2.\`正题名\` AS derivedBookTitle,
                i.\`承袭类型\` AS inheritanceType, i.\`承袭年代\` AS inheritanceYear, i.\`承袭依据\` AS basis
           FROM edition_inheritances i
           LEFT JOIN ancient_books b1 ON b1.\`古籍编号\` = i.\`源古籍编号\`
           LEFT JOIN ancient_books b2 ON b2.\`古籍编号\` = i.\`承袭古籍编号\`
          WHERE (i.\`源古籍编号\` = ? AND i.\`源版本名称\` = ?)
             OR (i.\`承袭古籍编号\` = ? AND i.\`承袭版本名称\` = ?)`,
        [bookId, editionName, bookId, editionName],
      ),
      query(
        `SELECT \`卷次\` AS volumeNo, \`卷名\` AS volumeName, \`存佚状态\` AS status, \`缺失说明\` AS missingNote
           FROM volumes WHERE \`古籍编号\` = ? AND \`版本名称\` = ?`,
        [bookId, editionName],
      ),
      query(
        `SELECT p.\`人物著录号\` AS personId, p.\`正名\` AS name, r.\`责任类型\` AS role,
                r.\`核定状态\` AS status, r.\`依据说明\` AS basis
           FROM edition_responsibilities r
           JOIN historical_persons p ON p.\`人物著录号\` = r.\`人物著录号\`
          WHERE r.\`古籍编号\` = ? AND r.\`版本名称\` = ?
          ORDER BY r.\`责任类型\`, p.\`人物著录号\``,
        [bookId, editionName],
      ),
      query(
        `SELECT d.\`资源名称\` AS name, d.\`资源类型\` AS type, d.\`文件格式\` AS format,
                d.\`OCR状态\` AS ocrStatus, d.\`存储位置\` AS location,
                ec.\`起始页叶\` AS editionPageFrom, ec.\`结束页叶\` AS editionPageTo, ec.\`覆盖说明\` AS editionNote,
                vc.\`卷次\` AS volumeNo, vc.\`起始页叶\` AS volumePageFrom, vc.\`结束页叶\` AS volumePageTo,
                vc.\`覆盖说明\` AS volumeNote
           FROM digital_resources d
           LEFT JOIN resource_edition_coverage ec
                  ON ec.\`资源名称\` = d.\`资源名称\` AND ec.\`古籍编号\` = ? AND ec.\`版本名称\` = ?
           LEFT JOIN resource_volume_coverage vc
                  ON vc.\`资源名称\` = d.\`资源名称\` AND vc.\`古籍编号\` = ? AND vc.\`版本名称\` = ?
          WHERE ec.\`资源名称\` IS NOT NULL OR vc.\`资源名称\` IS NOT NULL
          ORDER BY d.\`资源名称\`, vc.\`卷次\``,
        [bookId, editionName, bookId, editionName],
      ),
    ])

    const resourceMap = new Map()
    for (const row of resources) {
      const entry = resourceMap.get(row.name) ?? {
        name: row.name,
        type: row.type,
        format: row.format,
        ocrStatus: row.ocrStatus,
        location: row.location,
        editionCoverage: null,
        volumeCoverage: [],
      }
      if (row.editionPageFrom || row.editionPageTo || row.editionNote) {
        entry.editionCoverage = {
          pageFrom: row.editionPageFrom,
          pageTo: row.editionPageTo,
          note: row.editionNote,
        }
      }
      if (row.volumeNo) {
        entry.volumeCoverage.push({
          volumeNo: row.volumeNo,
          pageFrom: row.volumePageFrom,
          pageTo: row.volumePageTo,
          note: row.volumeNote,
        })
      }
      resourceMap.set(row.name, entry)
    }

    const volumeStats = { total: volumes.length, 存: 0, 残: 0, 佚: 0, 待考: 0 }
    for (const item of volumes) {
      const key = item.status || '待考'
      if (key in volumeStats) volumeStats[key] += 1
    }

    res.json({
      book,
      edition: { ...edition, year: editionYear(edition) },
      collections,
      inheritances: inheritances.map((item) => ({
        ...item,
        direction: item.sourceEdition === editionName && item.sourceBookId === bookId ? 'outgoing' : 'incoming',
      })),
      volumes: [...volumes].sort((a, b) => compareVolume(a.volumeNo, b.volumeNo)),
      volumeStats,
      responsibilities,
      resources: [...resourceMap.values()],
    })
  }),
)

router.get(
  '/books/:bookId/compare',
  wrap(async (req, res) => {
    const bookId = String(req.params.bookId)
    const book = await queryOne(
      'SELECT `古籍编号` AS id, `正题名` AS title, `总卷数` AS totalVolumes FROM ancient_books WHERE `古籍编号` = ?',
      [bookId],
    )
    if (!book) throw notFound('未找到该古籍')

    const rawVersions = req.query.v
    const requested = (Array.isArray(rawVersions) ? rawVersions : rawVersions ? [rawVersions] : [])
      .map((item) => String(item))
      .filter(Boolean)

    if (requested.length > 3) throw badRequest('最多只能对比 3 个版本')

    const editions = await query(
      `SELECT \`版本名称\` AS editionName, \`制作方式\` AS makingType, \`刊刻年代\` AS blockYear,
              \`抄写年代\` AS copyYear, \`完整性说明\` AS completeness, \`版式\` AS layout, \`著录备注\` AS remark
         FROM editions WHERE \`古籍编号\` = ?`,
      [bookId],
    )

    const validNames = new Set(editions.map((item) => item.editionName))
    const selectedNames = requested.filter((name) => validNames.has(name))
    const ignoredCount = requested.length - selectedNames.length

    const selected = sortEditions(
      editions
        .filter((item) => selectedNames.includes(item.editionName))
        .map((item) => ({ ...item, year: editionYear(item) })),
    )

    const volumeRows = selectedNames.length
      ? await query(
          `SELECT \`版本名称\` AS editionName, \`卷次\` AS volumeNo, \`卷名\` AS volumeName, \`存佚状态\` AS status
             FROM volumes WHERE \`古籍编号\` = ? AND \`版本名称\` IN (${selectedNames.map(() => '?').join(', ')})`,
          [bookId, ...selectedNames],
        )
      : []

    const volumeNos = [...new Set(volumeRows.map((row) => row.volumeNo))].sort(compareVolume)
    const stats = {}
    for (const name of selectedNames) stats[name] = { total: 0, 存: 0, 残: 0, 佚: 0, 待考: 0 }

    for (const row of volumeRows) {
      const entry = stats[row.editionName]
      entry.total += 1
      const key = row.status || '待考'
      if (key in entry) entry[key] += 1
    }

    const matrix = volumeNos.map((volumeNo) => ({
      volumeNo,
      cells: selectedNames.map((name) => {
        const row = volumeRows.find((item) => item.editionName === name && item.volumeNo === volumeNo)
        return row ? { status: row.status || '待考', volumeName: row.volumeName } : null
      }),
    }))

    const inheritances = selectedNames.length > 1
      ? await query(
          `SELECT \`源版本名称\` AS sourceEdition, \`承袭版本名称\` AS derivedEdition,
                  \`承袭类型\` AS inheritanceType, \`承袭年代\` AS inheritanceYear, \`承袭依据\` AS basis
             FROM edition_inheritances
            WHERE \`源古籍编号\` = ? AND \`承袭古籍编号\` = ?
              AND \`源版本名称\` IN (${selectedNames.map(() => '?').join(', ')})
              AND \`承袭版本名称\` IN (${selectedNames.map(() => '?').join(', ')})`,
          [bookId, bookId, ...selectedNames, ...selectedNames],
        )
      : []

    res.json({
      book,
      editions: sortEditions(editions.map((item) => ({ ...item, year: editionYear(item) }))),
      selected,
      ignoredCount,
      volumeNoOrder: volumeNos.map((no) => ({ volumeNo: no, order: volumeOrder(no) })),
      matrix,
      stats,
      inheritances,
    })
  }),
)

export default router