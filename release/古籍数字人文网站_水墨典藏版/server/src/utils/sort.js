/** 朝代先后顺序：用于人物、事件的“按朝代”排序 */
const DYNASTY_RANKS = [
  ['春秋', 1],
  ['战国', 2],
  ['秦', 3],
  ['西汉', 4],
  ['东汉', 5],
  ['三国', 6],
  ['曹魏', 6],
  ['蜀汉', 6],
  ['西晋', 7],
  ['东晋', 7],
  ['南朝宋', 8],
  ['南朝梁', 8],
  ['北魏', 8],
  ['南北朝', 8],
  ['隋', 9],
  ['唐', 10],
  ['五代', 11],
  ['北宋', 12],
  ['南宋', 12],
  ['辽', 12],
  ['金', 12],
  ['元', 13],
  ['明', 14],
  ['清', 15],
  ['近现代', 16],
]

/** 朝代缺失时，用于给只有朝代描述的记述估一个纪年 */
const DYNASTY_YEARS = {
  春秋: -500,
  战国: -300,
  秦: -220,
  西汉: -100,
  东汉: 100,
  三国: 220,
  曹魏: 220,
  蜀汉: 220,
  西晋: 280,
  东晋: 350,
  南朝宋: 430,
  南朝梁: 520,
  北魏: 480,
  南北朝: 500,
  隋: 600,
  唐: 750,
  五代: 900,
  北宋: 1000,
  南宋: 1150,
  辽: 1050,
  金: 1120,
  元: 1280,
  明: 1500,
  清: 1750,
}

/** 取朝代序号，未详与无法识别者排在最后 */
export function dynastyRank(text) {
  const value = String(text ?? '').trim()
  if (!value) return 99
  for (const [key, rank] of DYNASTY_RANKS) {
    if (value.includes(key)) return rank
  }
  return 99
}

/**
 * 从“约前145—前90”“建安十三年（208）”“南宋至明末清初”一类文字中取出纪年。
 * 优先取阿拉伯数字（“前”记作负数），没有数字时按朝代给出近似年份；完全无法识别返回 null。
 */
export function yearValue(text) {
  const value = String(text ?? '')
  const match = value.match(/(前)?\s*(\d{1,4})/)
  if (match) return match[1] ? -Number(match[2]) : Number(match[2])
  for (const [key, year] of Object.entries(DYNASTY_YEARS)) {
    if (value.includes(key)) return year
  }
  return null
}

const PINYIN_COLLATOR = new Intl.Collator('zh-Hans-CN')

/** 书名号、间隔号等标点不参与拼音比较，否则《史记》会挤到所有中文之前 */
function pinyinKey(text) {
  return String(text ?? '').replace(/[^\u4e00-\u9fffA-Za-z0-9]+/g, '')
}

/** 中文按拼音字母序比较 */
export function byPinyin(a, b) {
  return PINYIN_COLLATOR.compare(pinyinKey(a), pinyinKey(b))
}

/** 人物按朝代排序：同代内按生卒年，仍相同再按拼音 */
export function comparePersonByDynasty(a, b) {
  const rankDiff = dynastyRank(a.dynasty) - dynastyRank(b.dynasty)
  if (rankDiff !== 0) return rankDiff
  const yearDiff = (yearValue(a.birthDeath) ?? 1e9) - (yearValue(b.birthDeath) ?? 1e9)
  if (yearDiff !== 0) return yearDiff
  return byPinyin(a.name, b.name)
}

/** 事件按时间排序：优先用“排序纪年”整数列，缺失时退回文本解析；无法识别者置后 */
export function compareEventByTime(a, b) {
  const diff = eventYear(a) - eventYear(b)
  if (diff !== 0) return diff
  return byPinyin(a.name, b.name)
}

function eventYear(row) {
  const value = row?.sortYear
  if (value !== null && value !== undefined && value !== '') return Number(value)
  return yearValue(row?.time) ?? 1e9
}