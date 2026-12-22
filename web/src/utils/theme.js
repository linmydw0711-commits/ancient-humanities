// 主题切换：三套传统色（青瓷 / 靛青 / 竹月），偏好存本地
export const THEMES = [
  { key: 'xuan', label: '宣纸', color: '#efe4cd' },
  { key: 'zhuqing', label: '竹青', color: '#cfe0c9' },
  { key: 'yuebai', label: '月白', color: '#d8e9ee' },
  { key: 'ouhe', label: '藕荷', color: '#e6d4e0' },
]

const STORAGE_KEY = 'theme'
const DEFAULT_THEME = 'xuan'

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