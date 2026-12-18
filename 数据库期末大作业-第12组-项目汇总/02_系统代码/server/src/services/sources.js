import { query } from '../db.js'

/**
 * 批量读取记载的出处。
 * 卷级出处优先于版本级出处；同一记载可能有多处，按定位序号排序。
 * 返回 Map<记载著录号, { total, items: [...] }>
 */
export async function getSourcesByRecordIds(ids) {
  const map = new Map()
  if (!ids.length) return map

  const placeholders = ids.map(() => '?').join(', ')

  const [volumeRows, editionRows] = await Promise.all([
    query(
      `SELECT s.\`记载著录号\` AS recordId, s.\`古籍编号\` AS bookId, b.\`正题名\` AS bookTitle,
              s.\`版本名称\` AS editionName, e.\`制作方式\` AS makingType,
              s.\`卷次\` AS volumeNo, v.\`卷名\` AS volumeName,
              s.\`起始页叶\` AS pageFrom, s.\`结束页叶\` AS pageTo,
              s.\`位置类型\` AS positionType, s.\`定位序号\` AS orderNo
         FROM record_volume_sources s
         JOIN ancient_books b ON b.\`古籍编号\` = s.\`古籍编号\`
         LEFT JOIN editions e ON e.\`古籍编号\` = s.\`古籍编号\` AND e.\`版本名称\` = s.\`版本名称\`
         LEFT JOIN volumes v ON v.\`古籍编号\` = s.\`古籍编号\` AND v.\`版本名称\` = s.\`版本名称\` AND v.\`卷次\` = s.\`卷次\`
        WHERE s.\`记载著录号\` IN (${placeholders})
        ORDER BY s.\`记载著录号\`, s.\`定位序号\``,
      ids,
    ),
    query(
      `SELECT s.\`记载著录号\` AS recordId, s.\`古籍编号\` AS bookId, b.\`正题名\` AS bookTitle,
              s.\`版本名称\` AS editionName, e.\`制作方式\` AS makingType,
              NULL AS volumeNo, NULL AS volumeName,
              s.\`起始页叶\` AS pageFrom, s.\`结束页叶\` AS pageTo,
              s.\`位置类型\` AS positionType, s.\`定位序号\` AS orderNo
         FROM record_edition_sources s
         JOIN ancient_books b ON b.\`古籍编号\` = s.\`古籍编号\`
         LEFT JOIN editions e ON e.\`古籍编号\` = s.\`古籍编号\` AND e.\`版本名称\` = s.\`版本名称\`
        WHERE s.\`记载著录号\` IN (${placeholders})
        ORDER BY s.\`记载著录号\`, s.\`定位序号\``,
      ids,
    ),
  ])

  for (const row of [...volumeRows, ...editionRows]) {
    const entry = map.get(row.recordId) ?? { total: 0, items: [] }
    entry.total += 1
    entry.items.push({
      bookId: row.bookId,
      bookTitle: row.bookTitle,
      editionName: row.editionName,
      makingType: row.makingType,
      volumeNo: row.volumeNo,
      volumeName: row.volumeName,
      pageFrom: row.pageFrom,
      pageTo: row.pageTo,
      positionType: row.positionType,
      precision: row.volumeNo ? 'volume' : 'edition',
    })
    map.set(row.recordId, entry)
  }

  // 卷级出处排在前面，保证“首条出处”是最精确的
  for (const entry of map.values()) {
    entry.items.sort((a, b) => {
      if (a.precision !== b.precision) return a.precision === 'volume' ? -1 : 1
      return 0
    })
  }

  return map
}