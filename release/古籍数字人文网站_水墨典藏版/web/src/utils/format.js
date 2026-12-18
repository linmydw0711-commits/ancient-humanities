/** 总卷数：缺失显示“未详” */
export function formatTotalVolumes(value) {
  return value === null || value === undefined || value === '' ? '未详' : `${value} 卷`
}

/** 古籍卡片的“总卷数 · 版本数” */
export function formatVolumeSummary(totalVolumes, editionCount) {
  return `${formatTotalVolumes(totalVolumes)} · ${editionCount} 个版本`
}

/** 截断长文本，保留可读标点 */
export function truncate(text, max = 60) {
  if (!text) return ''
  const chars = Array.from(text)
  if (chars.length <= max) return text
  return `${chars.slice(0, max).join('')}……`
}

/** 页叶区间；缺失时按线框图显示“页叶未著录” */
export function formatPages(pageFrom, pageTo) {
  if (!pageFrom && !pageTo) return '页叶未著录'
  if (pageFrom && pageTo && pageFrom !== pageTo) return `${pageFrom}–${pageTo}`
  return pageFrom || pageTo
}

/** 出处：古籍 · 版本 · 卷次 · 页叶 */
export function formatSource(source) {
  if (!source) return '出处待补'
  return [source.bookTitle, source.editionName, source.volumeNo, formatPages(source.pageFrom, source.pageTo)]
    .filter(Boolean)
    .join(' · ')
}

/** 出处细节（不含古籍题名，列表已单列“所属古籍”） */
export function formatSourceDetail(source) {
  if (!source) return '出处待补'
  return [source.editionName, source.volumeNo, formatPages(source.pageFrom, source.pageTo)]
    .filter(Boolean)
    .join(' · ')
}

/** 状态徽标样式 */
export function statusTone(status) {
  if (!status) return ''
  if (['已校验', '已确认', '同一', '已核验', '已关联', '存'].includes(status)) return 'ok'
  if (['校验中', '核验中', '待考', '待定', '待核', '待考订'].includes(status)) return 'warn'
  if (['存在疑误', '不同', '存疑', '矛盾'].includes(status)) return 'danger'
  return ''
}