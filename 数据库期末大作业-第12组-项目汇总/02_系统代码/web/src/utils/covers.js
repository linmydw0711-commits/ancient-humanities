/**
 * 书影资源：图片已下载至 public/covers，均为公共领域古籍扫描件。
 * source 用于“关于本站—图片来源”标注，避免把示意书影当作原件影印。
 */
export const COVERS = {
  AB001: { file: 'ab001.jpg', title: '史记', edition: '宋刻本', source: '书格（shuge.org）' },
  AB002: { file: 'ab002.jpg', title: '资治通鉴', edition: '刻本', source: '书格（shuge.org）' },
  AB003: { file: 'ab003.jpg', title: '本草纲目', edition: '刻本书页', source: 'Wellcome Collection' },
  AB004: { file: 'ab004.jpg', title: '天工开物', edition: '刻本插图', source: '书格（shuge.org）' },
  AB005: { file: 'ab005.jpg', title: '梦溪笔谈', edition: '中国国家图书馆藏本', source: '中国国家图书馆' },
  AB006: { file: 'ab006.jpg', title: '水经注', edition: '刻本', source: '书格（shuge.org）' },
  AB007: { file: 'ab007.jpg', title: '世说新语', edition: '刻本', source: '书格（shuge.org）' },
  AB008: { file: 'ab008.jpg', title: '文选', edition: '六臣注本', source: '书格（shuge.org）' },
  AB009: { file: 'ab009.jpg', title: '太平广记', edition: '内阁文库藏本', source: '内阁文库' },
  AB010: { file: 'ab010.jpg', title: '论语', edition: '注疏本', source: '书格（shuge.org）' },
}

export function coverUrl(bookId) {
  const item = COVERS[String(bookId ?? '').toUpperCase()]
  return item ? `/covers/${item.file}` : ''
}

export function coverInfo(bookId) {
  return COVERS[String(bookId ?? '').toUpperCase()] ?? null
}