// 主题切换：三套传统色（青瓷 / 靛青 / 竹月），偏好存本地
export const THEMES = [
  { key: 'celadon', label: '青瓷', color: '#cfe0d4' },
  { key: 'indigo', label: '靛青', color: '#c8d1e4' },
  { key: 'bamboo', label: '竹月', color: '#d5e2c4' },
]

const STORAGE_KEY = 'theme'
const DEFAULT_THEME = 'celadon'

export function currentTheme() {
  const saved = localStorage.getItem(STORAGE_KEY)
  return THEMES.some((theme) => theme.key === saved) ? saved : DEFAULT_THEME
}

export function applyTheme(key) {
  document.documentElement.dataset.theme = key
  localStorage.setItem(STORAGE_KEY, key)
  const meta = document.querySelector('meta[name="theme-color"]')
  if (meta) {
    meta.setAttribute('content', getComputedStyle(document.documentElement).getPropertyValue('--paper').trim())
  }
}

/** 首屏渲染前调用，避免主题闪烁；支持 ?theme=indigo 直达某套配色 */
export function initTheme() {
  const fromUrl = new URLSearchParams(window.location.search).get('theme')
  const valid = THEMES.some((theme) => theme.key === fromUrl)
  applyTheme(valid ? fromUrl : currentTheme())
}