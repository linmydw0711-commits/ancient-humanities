const DIGITS = {
  零: 0,
  〇: 0,
  一: 1,
  二: 2,
  两: 2,
  三: 3,
  四: 4,
  五: 5,
  六: 6,
  七: 7,
  八: 8,
  九: 9,
}

const UNITS = { 十: 10, 百: 100, 千: 1000 }

/**
 * 把“卷一”“卷一百三十”“篇一”“卷上”等卷次文本换算为可排序的数值。
 * 无法识别时返回 Number.MAX_SAFE_INTEGER，保证排在已识别项之后。
 */
export function volumeOrder(text) {
  const raw = String(text ?? '').trim()
  if (!raw) return Number.MAX_SAFE_INTEGER

  const ordinal = { 上: 1, 中: 2, 下: 3 }
  const symbol = Object.keys(ordinal).find((key) => raw.includes(key))
  if (symbol && !/[一二三四五六七八九十百千]/.test(raw)) return ordinal[symbol]

  const digitsPart = raw.replace(/^[^一二三四五六七八九十百千零两〇]*/, '')
  if (!digitsPart) return Number.MAX_SAFE_INTEGER

  let total = 0
  let section = 0
  let current = 0

  for (const ch of digitsPart) {
    if (ch in DIGITS) {
      current = DIGITS[ch]
      continue
    }
    if (ch in UNITS) {
      const unit = UNITS[ch]
      if (current === 0) current = 1
      section += current * unit
      current = 0
      continue
    }
    break
  }

  total = section + current
  return total || Number.MAX_SAFE_INTEGER
}

export function compareVolume(a, b) {
  const diff = volumeOrder(a) - volumeOrder(b)
  if (diff !== 0) return diff
  return String(a).localeCompare(String(b), 'zh-Hans-CN')
}