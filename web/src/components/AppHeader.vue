<script setup>
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'

const route = useRoute()
const router = useRouter()

const navs = [
  { key: 'home', label: '首页', to: '/' },
  { key: 'books', label: '古籍', to: '/books' },
  { key: 'persons', label: '人物', to: '/persons' },
  { key: 'events', label: '事件', to: '/events' },
  { key: 'records', label: '文献记载', to: '/records' },
  { key: 'verification', label: '知识核验', to: '/verification' },
  { key: 'about', label: '关于', to: '/about' },
]

const menuOpen = ref(false)
const keyword = ref('')
const hint = ref('')

const isHome = computed(() => route.name === 'home')
const activeKey = computed(() => route.meta?.nav ?? (route.name === 'home' ? 'home' : ''))

watch(
  () => route.query.q,
  (q) => {
    if (route.name === 'search') keyword.value = typeof q === 'string' ? q : ''
  },
  { immediate: true },
)

function submitSearch() {
  const q = keyword.value.trim()
  if (!q) {
    hint.value = '请输入关键词'
    return
  }
  hint.value = ''
  router.push({ name: 'search', query: { q } })
}

function closeMenu() {
  menuOpen.value = false
}

function onResize() {
  if (window.innerWidth > 900) menuOpen.value = false
}

onMounted(() => window.addEventListener('resize', onResize))
onBeforeUnmount(() => window.removeEventListener('resize', onResize))
</script>

<template>
  <header class="header">
    <div class="header__rule"></div>
    <div class="container header__inner">
      <router-link to="/" class="brand" @click="closeMenu">
        <img class="brand__logo" src="/logo.svg" alt="古籍数字人文数据库标志" />
        <span class="brand__text">
          <span class="brand__name">古籍数字人文</span>
          <span class="brand__sub">版本 · 人物 · 事件关联数据库</span>
        </span>
      </router-link>

      <nav class="nav" :class="{ 'nav--open': menuOpen }">
        <router-link
          v-for="item in navs"
          :key="item.key"
          :to="item.to"
          class="nav__item"
          :class="{ 'nav__item--active': activeKey === item.key }"
          @click="closeMenu"
        >
          {{ item.label }}
        </router-link>
      </nav>

      <div class="header__right">
        <form v-if="!isHome" class="header__search" @submit.prevent="submitSearch">
          <input
            v-model="keyword"
            class="header__search-input"
            type="search"
            placeholder="检索古籍、人物、事件或记载"
            aria-label="全站检索"
          />
          <button class="header__search-btn" type="submit" aria-label="检索">检索</button>
          <span v-if="hint" class="header__hint">{{ hint }}</span>
        </form>

        <button
          class="header__toggle"
          type="button"
          :aria-expanded="menuOpen"
          aria-label="展开导航"
          @click="menuOpen = !menuOpen"
        >
          <span></span><span></span><span></span>
        </button>
      </div>
    </div>
  </header>
</template>

<style scoped>
.header {
  position: sticky;
  top: 0;
  z-index: 30;
  background: var(--paper-2);
  backdrop-filter: blur(6px);
  border-bottom: 1px solid var(--line);
}

.header__rule {
  height: 3px;
  background: linear-gradient(90deg, var(--cinnabar-deep), var(--cinnabar) 30%, var(--gold) 62%, var(--cinnabar) 88%, var(--cinnabar-deep));
  opacity: 0.85;
}

.header__inner {
  display: flex;
  align-items: center;
  gap: 24px;
  height: 66px;
}

.brand {
  display: flex;
  align-items: center;
  gap: 10px;
  flex: 0 0 auto;
  color: var(--ink);
}

.brand:hover {
  color: var(--ink);
}

.brand__logo {
  width: 46px;
  height: 46px;
  flex: 0 0 auto;
}

.brand__text {
  display: flex;
  flex-direction: column;
  line-height: 1.25;
}

.brand__name {
  font-family: var(--font-brush);
  font-size: 24px;
  font-weight: 400;
  letter-spacing: 0.12em;
  color: var(--ink);
}

.brand__sub {
  font-size: 10.5px;
  letter-spacing: 0.1em;
  color: var(--text-faint);
}

.nav {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 22px;
  flex: 1 1 auto;
}

.nav__item {
  position: relative;
  padding: 22px 0 20px;
  font-size: 14.5px;
  letter-spacing: 0.12em;
  color: var(--ink-soft);
  white-space: nowrap;
}

.nav__item:hover {
  color: var(--cinnabar);
}

.nav__item--active {
  color: var(--cinnabar-deep);
  font-weight: 600;
}

.nav__item--active::after {
  content: "";
  position: absolute;
  left: 50%;
  transform: translateX(-50%);
  bottom: 12px;
  width: 18px;
  height: 2px;
  background: var(--cinnabar);
}

.header__right {
  display: flex;
  align-items: center;
  gap: 12px;
  flex: 0 0 auto;
}

.header__search {
  position: relative;
  display: flex;
  align-items: center;
  flex-wrap: nowrap;
  min-width: 0;
}

.header__search-input {
  flex: 1 1 auto;
  width: 224px;
  min-width: 90px;
  height: 32px;
  padding: 0 10px;
  border: 1px solid var(--line-strong);
  border-right: none;
  border-radius: 3px 0 0 3px;
  background: var(--card);
  color: var(--ink);
  font-size: 12px;
  font-family: var(--font-serif);
  outline: none;
}

.header__search-input::placeholder {
  color: var(--text-faint);
}

.header__search-input:focus {
  border-color: var(--brand-500);
}

.header__search-btn {
  flex: 0 0 auto;
  height: 32px;
  padding: 0 13px;
  border: 1px solid var(--cinnabar);
  border-radius: 0 3px 3px 0;
  background: var(--cinnabar);
  color: var(--on-cinnabar);
  font-size: 12px;
  font-family: var(--font-serif);
  letter-spacing: 0.1em;
  cursor: pointer;
}

.header__search-btn:hover {
  background: var(--cinnabar-deep);
}

.header__hint {
  position: absolute;
  top: 38px;
  left: 0;
  font-size: 12px;
  color: var(--danger);
  white-space: nowrap;
}

.header__toggle {
  display: none;
  flex-direction: column;
  justify-content: center;
  gap: 4px;
  width: 32px;
  height: 30px;
  padding: 0 6px;
  border: 1px solid var(--line-strong);
  border-radius: 3px;
  background: transparent;
  cursor: pointer;
}

.header__toggle span {
  display: block;
  height: 1.5px;
  background: var(--ink);
}

@media (max-width: 1080px) {
  .header__inner {
    gap: 14px;
  }
  .header__search-input {
    width: 150px;
    flex: 0 1 150px;
  }
  .nav {
    gap: 10px;
  }
  .nav__item {
    font-size: 13.5px;
    letter-spacing: 0.04em;
  }
}

@media (max-width: 900px) {
  .header__inner {
    height: 58px;
    gap: 10px;
  }
  .brand__name {
    font-size: 17px;
  }
  .brand__sub {
    display: none;
  }
  .header__toggle {
    display: flex;
    flex: 0 0 auto;
  }
  /* 让右侧检索区可收缩，避免把菜单按钮挤出屏幕 */
  .header__right {
    flex: 1 1 auto;
    min-width: 0;
    justify-content: flex-end;
  }
  .header__search {
    flex: 1 1 auto;
    min-width: 0;
  }
  .header__search-input {
    width: auto;
    flex: 1 1 auto;
    min-width: 0;
  }
  .nav {
    display: none;
    position: absolute;
    top: 100%;
    left: 0;
    right: 0;
    flex-direction: column;
    align-items: stretch;
    gap: 0;
    padding: 6px 16px 12px;
    background: var(--paper-2);
    border-top: 1px solid var(--line);
    border-bottom: 1px solid var(--line);
    box-shadow: 0 8px 18px rgba(74, 58, 32, 0.1);
  }
  .nav--open {
    display: flex;
  }
  .nav__item {
    padding: 11px 0;
    border-bottom: 1px dashed var(--line);
  }
  .nav__item--active::after {
    display: none;
  }
}

@media (max-width: 640px) {
  .brand {
    gap: 8px;
  }
  .brand__logo {
    width: 34px;
    height: 34px;
  }
  .brand__name {
    font-size: 15px;
    letter-spacing: 0.06em;
  }
  .header__search-input {
    font-size: 11.5px;
    padding: 0 8px;
  }
  .header__search-btn {
    padding: 0 10px;
    letter-spacing: 0.04em;
  }
}
</style>