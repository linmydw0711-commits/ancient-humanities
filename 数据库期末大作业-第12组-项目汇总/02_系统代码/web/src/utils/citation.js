/**
 * 引用文案：按 GB/T 7714—2015 电子资源著录格式生成
 * 结构：主要责任者. 题名: 其他题名信息[文献类型标志/载体标志]. 出版项[引用日期]. 获取和访问路径.
 */

const SITE_NAME = '古籍数字人文研究平台'

/** 引用日期：YYYY-MM-DD */
export function citationDate(date = new Date()) {
  const pad = (value) => String(value).padStart(2, '0')
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`
}

function absoluteUrl(path) {
  if (typeof window === 'undefined') return path
  return `${window.location.origin}${path}`
}

/** 责任者：三人以内全列，超过三人取前三加“等” */
function authorText(list, fallback = '佚名') {
  const names = (list ?? []).map((item) => (typeof item === 'string' ? item : item?.name)).filter(Boolean)
  if (!names.length) return fallback
  if (names.length > 3) return `${names.slice(0, 3).join(', ')}, 等`
  return names.join(', ')
}

/** 古籍条目 */
export function bookCitation(book, responsibilities = []) {
  if (!book) return ''
  const author = authorText(responsibilities)
  const title = book.title || '题名未著录'
  return `${author}. ${title}[M/OL]. ${SITE_NAME}[${citationDate()}]. ${absoluteUrl(`/books/${book.id}`)}.`
}

/** 版本条目 */
export function editionCitation(book, edition, collections = [], responsibilities = []) {
  if (!book || !edition) return ''
  const author = authorText(responsibilities)
  const title = `${book.title || '题名未著录'}: ${edition.editionName}`
  const year = edition.makingType === '抄本' ? edition.copyYear : edition.blockYear
  const holder = (collections ?? []).map((item) => item.repositoryName).filter(Boolean)[0]
  const publish = [holder, year].filter(Boolean).join(', ') || SITE_NAME
  const path = `/books/${book.id}/editions/${encodeURIComponent(edition.editionName)}`
  return `${author}. ${title}[M/OL]. ${publish}[${citationDate()}]. ${absoluteUrl(path)}.`
}

/** 文献记载条目：出处取卷册级优先，其次版本级 */
export function recordCitation(record, editionSources = [], volumeSources = []) {
  if (!record) return ''
  const source = (volumeSources ?? [])[0] ?? (editionSources ?? [])[0]
  const parts = source
    ? [
        source.bookTitle ? `《${source.bookTitle}》` : '',
        source.editionName,
        source.volumeNo,
        source.pageFrom ? `${source.pageFrom}${source.pageTo && source.pageTo !== source.pageFrom ? `–${source.pageTo}` : ''}叶` : '',
      ]
    : []
  const head = parts.filter(Boolean).join('')
  const more = editionSources.length + volumeSources.length > 1 ? ' 等' : ''
  const body = `${head ? `${head}. ` : ''}文献记载 ${record.id}${more}[EB/OL]. ${SITE_NAME}[${citationDate()}]. ${absoluteUrl(`/records/${record.id}`)}.`
  return body
}

/** 历史人物条目 */
export function personCitation(person) {
  if (!person) return ''
  const name = person.name || person.id
  const life = [person.dynasty, person.birthDeath].filter(Boolean).join('，')
  const head = life ? `${name}（${life}）` : name
  return `${head}[EB/OL]. ${SITE_NAME}, 人物库[${citationDate()}]. ${absoluteUrl(`/persons/${person.id}`)}.`
}

/** 复制到剪贴板：优先 Clipboard API，失败时退回 execCommand */
export async function copyText(text) {
  if (!text) return false
  try {
    if (navigator.clipboard?.writeText) {
      await navigator.clipboard.writeText(text)
      return true
    }
  } catch {
    // 权限或非安全上下文，继续走降级方案
  }
  const area = document.createElement('textarea')
  area.value = text
  area.setAttribute('readonly', '')
  area.style.position = 'fixed'
  area.style.top = '-1000px'
  area.style.opacity = '0'
  document.body.appendChild(area)
  area.select()
  let ok = false
  try {
    ok = document.execCommand('copy')
  } catch {
    ok = false
  }
  document.body.removeChild(area)
  return ok
}