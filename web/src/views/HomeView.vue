<script setup>
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { api } from '../api.js'
import StatusBadge from '../components/StatusBadge.vue'
import { coverUrl } from '../utils/covers.js'
import { formatPages, formatTotalVolumes, truncate } from '../utils/format.js'
import { portraitUrl } from '../utils/portraits.js'

const router = useRouter()

const loading = ref(true)
const error = ref('')
const data = ref(null)

const tabs = [
  { key: 'all', label: '全部' },
  { key: 'book', label: '古籍' },
  { key: 'edition', label: '版本' },
  { key: 'person', label: '人物' },
  { key: 'event', label: '历史事件' },
  { key: 'record', label: '文献记载' },
]

const hotWords = ['史记', '资治通鉴', '赤壁之战', '王安石变法', '本草纲目', '司马迁']

const activeTab = ref(sessionStorage.getItem('home.tab') || 'all')
const keyword = ref(sessionStorage.getItem('home.q') || '')
const searchHint = ref('')

const stats = computed(() => data.value?.stats ?? {})
const books = computed(() => data.value?.books ?? [])
const latestRecords = computed(() => data.value?.latestRecords ?? [])

/* ---------------- 今日人物 ---------------- */
const persons = computed(() => data.value?.persons ?? [])
const dayOffset = ref(0)

// 以“一年中的第几天”为种子，同一天打开看到同一位人物
const todayIndex = computed(() => {
  if (!persons.value.length) return 0
  const now = new Date()
  const start = new Date(now.getFullYear(), 0, 0)
  const day = Math.floor((now.getTime() - start.getTime()) / 86400000)
  return day % persons.value.length
})

const featured = computed(() => {
  if (!persons.value.length) return null
  return persons.value[(todayIndex.value + dayOffset.value) % persons.value.length]
})

function nextPerson() {
  dayOffset.value += 1
}

/* ---------------- 检索横幅 ---------------- */
function selectTab(key) {
  activeTab.value = key
  sessionStorage.setItem('home.tab', key)
}

function submitSearch(value) {
  const q = String(value ?? keyword.value).trim()
  if (!q) {
    searchHint.value = '请输入关键词'
    return
  }
  searchHint.value = ''
  keyword.value = q
  sessionStorage.setItem('home.q', q)
  router.push({ name: 'search', query: { q, type: activeTab.value } })
}

function useHotWord(word) {
  keyword.value = word
  submitSearch(word)
}

function openAdvanced() {
  router.push({ name: 'search', query: { q: keyword.value.trim() || undefined, advanced: '1' } })
}

onMounted(async () => {
  try {
    data.value = await api.home()
  } catch (err) {
    error.value = err.message
  } finally {
    loading.value = false
  }
})

/* ---------------- 古籍轮播 ---------------- */
// 宽屏一页 5 部，窄屏一页 1 部，避免手机端把所有书卡竖排堆叠
const pageSize = ref(window.innerWidth <= 700 ? 1 : 5)
function syncPageSize() {
  pageSize.value = window.innerWidth <= 700 ? 1 : 5
}
onMounted(() => window.addEventListener('resize', syncPageSize))
onBeforeUnmount(() => window.removeEventListener('resize', syncPageSize))
const carouselPages = computed(() => {
  const list = books.value
  const result = []
  for (let i = 0; i < list.length; i += pageSize.value) result.push(list.slice(i, i + pageSize.value))
  return result
})
const pageIndex = ref(0)
const playing = ref(true)
let timer = null

const totalPages = computed(() => Math.max(1, carouselPages.value.length))
const visiblePage = computed(() => carouselPages.value[pageIndex.value] ?? [])
const rangeLabel = computed(() => {
  const total = books.value.length
  if (!total) return ''
  const start = pageIndex.value * pageSize.value + 1
  const end = Math.min((pageIndex.value + 1) * pageSize.value, total)
  return `第 ${start}–${end} 部，共 ${total} 部`
})

function stopTimer() {
  if (timer) {
    clearInterval(timer)
    timer = null
  }
}

function startTimer() {
  stopTimer()
  if (!playing.value) return
  timer = setInterval(() => {
    if (totalPages.value <= 1) return
    pageIndex.value = (pageIndex.value + 1) % totalPages.value
  }, 5000)
}

function goPage(index) {
  pageIndex.value = (index + totalPages.value) % totalPages.value
}

function togglePlaying() {
  playing.value = !playing.value
  if (playing.value) startTimer()
  else stopTimer()
}

function pause() {
  stopTimer()
}

function resume() {
  if (playing.value) startTimer()
}

watch(totalPages, () => {
  if (pageIndex.value >= totalPages.value) pageIndex.value = 0
  startTimer()
})

onMounted(startTimer)
onBeforeUnmount(stopTimer)

function responsibilityText(book) {
  if (!book.responsibilities?.length) return '责任者未详'
  return book.responsibilities.map((item) => `${item.name}（${item.role}）`).join('、')
}
</script>

<template>
  <div class="home">
    <!-- B 检索横幅 -->
    <section class="hero">
      <div class="hero__art" aria-hidden="true"></div>
      <div class="container hero__inner">
        <div class="hero__panel">
          <h1 class="sr-only">古籍数字人文数据库 · 版本—人物—事件关联检索</h1>
          <div class="hero__tabs" role="tablist" aria-label="检索分类">
            <button
              v-for="tab in tabs"
              :key="tab.key"
              class="hero__tab"
              :class="{ 'hero__tab--active': activeTab === tab.key }"
              type="button"
              role="tab"
              :aria-selected="activeTab === tab.key"
              @click="selectTab(tab.key)"
            >
              {{ tab.label }}
            </button>
          </div>

          <form class="hero__form" @submit.prevent="submitSearch()">
            <input
              v-model="keyword"
              class="hero__input"
              type="search"
              placeholder="输入书名、别名、人名、事件名或原文关键词，如：史记、赤壁之战"
              aria-label="检索关键词"
            />
            <button class="hero__btn" type="submit">检 索</button>
            <button class="hero__advanced" type="button" @click="openAdvanced">高级检索 ›</button>
          </form>
          <p v-if="searchHint" class="hero__hint">{{ searchHint }}</p>

          <div class="hero__hot">
            <span class="hero__hot-label">热门检索</span>
            <button
              v-for="word in hotWords"
              :key="word"
              class="hero__hot-word"
              type="button"
              @click="useHotWord(word)"
            >
              {{ word }}
            </button>
          </div>
        </div>
      </div>
    </section>

    <div class="container page">
      <div v-if="loading" class="card empty">正在加载数据……</div>
      <div v-else-if="error" class="card empty">
        <p class="empty__title">数据加载失败</p>
        <p>{{ error }}</p>
      </div>

      <template v-else>
        <!-- C 古籍推荐轮播 -->
        <section class="section carousel" @mouseenter="pause" @mouseleave="resume" @focusin="pause" @focusout="resume">
          <div class="section-head">
            <div class="section-title">
              <span class="zone-badge">典</span>
              <span>古籍推荐</span>
              <span class="count">{{ rangeLabel }}</span>
            </div>
            <router-link to="/books" class="more-link">查看全部 →</router-link>
          </div>

          <div class="carousel__viewport">
            <button
              class="carousel__arrow carousel__arrow--prev"
              type="button"
              aria-label="上一页"
              @click="goPage(pageIndex - 1)"
            >
              ‹
            </button>

            <div class="carousel__track">
              <router-link
                v-for="book in visiblePage"
                :key="book.id"
                :to="`/books/${book.id}`"
                class="book-card"
              >
                <div class="book-card__cover">
                  <img
                    v-if="coverUrl(book.id)"
                    :src="coverUrl(book.id)"
                    :alt="`《${book.title}》书影`"
                    loading="lazy"
                  />
                  <span v-else class="book-card__cover-empty">书影</span>
                </div>
                <div class="book-card__body">
                  <div class="book-card__title-row">
                    <span class="book-card__title">{{ book.title }}</span>
                    <span class="book-card__more">查看 →</span>
                  </div>
                  <p class="book-card__alias">{{ book.aliases?.join('、') || '暂无别名' }}</p>
                  <p class="book-card__meta">{{ book.type || '类型未详' }} · {{ book.era || '年代未详' }}</p>
                  <p class="book-card__meta">{{ formatTotalVolumes(book.totalVolumes) }} · {{ book.editionCount }} 个版本</p>
                  <p class="book-card__owner">{{ responsibilityText(book) }}</p>
                </div>
              </router-link>
            </div>

            <button
              class="carousel__arrow carousel__arrow--next"
              type="button"
              aria-label="下一页"
              @click="goPage(pageIndex + 1)"
            >
              ›
            </button>
          </div>

          <div class="carousel__foot">
            <div class="carousel__dots">
              <button
                v-for="index in totalPages"
                :key="index"
                class="carousel__dot"
                :class="{ 'carousel__dot--active': pageIndex === index - 1 }"
                type="button"
                :aria-label="`第 ${index} 页`"
                @click="goPage(index - 1)"
              />
            </div>
            <button class="carousel__play" type="button" @click="togglePlaying">
              {{ playing ? '❙❙ 暂停' : '▶ 播放' }}
            </button>
          </div>
        </section>

        <!-- D 今日人物 -->
        <section class="section">
          <div class="section-head">
            <div class="section-title">
              <span class="zone-badge">人</span>
              <span>今日人物</span>
            </div>
            <router-link to="/persons" class="more-link">人物库 →</router-link>
          </div>

          <article v-if="featured" class="card featured">
            <span class="featured__watermark" aria-hidden="true">{{ featured.name }}</span>
            <div class="featured__portrait">
              <img
                v-if="portraitUrl(featured.id)"
                :src="portraitUrl(featured.id)"
                :alt="`${featured.name} 画像`"
              />
              <span v-else class="featured__seal">{{ featured.name?.slice(0, 1) }}</span>
            </div>
            <div class="featured__body">
              <div class="featured__head">
                <h3>{{ featured.name }}</h3>
                <span class="badge">{{ featured.dynasty || '朝代未详' }}</span>
              </div>
              <p class="featured__meta">
                {{ featured.birthDeath || '生卒未详' }}
                <template v-if="featured.hometown"> · {{ featured.hometown }}</template>
              </p>
              <p class="featured__identity">{{ featured.identity || '身份未详' }}</p>
              <p v-if="featured.workCount || featured.eventCount" class="featured__stats">
                <span v-if="featured.workCount">著述 {{ featured.workCount }}</span>
                <span v-if="featured.eventCount">参与事件 {{ featured.eventCount }}</span>
              </p>
              <div class="featured__actions">
                <router-link class="btn" :to="`/persons/${featured.id}`">查看详情</router-link>
                <button class="btn btn--ghost" type="button" @click="nextPerson">换一位</button>
              </div>
            </div>
          </article>
        </section>

        <!-- E 最新文献记载 -->
        <section class="section">
          <div class="section-head">
            <div class="section-title">
              <span class="zone-badge">录</span>
              <span>最新文献记载</span>
            </div>
            <router-link to="/records" class="more-link">查看全部 →</router-link>
          </div>
          <div class="card table-wrap">
            <table class="table table--clickable">
              <thead>
                <tr>
                  <th style="width: 90px">著录号</th>
                  <th style="width: 70px">类型</th>
                  <th>原文摘要</th>
                  <th style="width: 96px">校验状态</th>
                  <th style="width: 300px">出处（古籍 · 版本 · 卷册 / 页叶）</th>
                </tr>
              </thead>
              <tbody>
                <tr
                  v-for="record in latestRecords"
                  :key="record.id"
                  @click="router.push(`/records/${record.id}`)"
                >
                  <td class="mono">{{ record.id }}</td>
                  <td>{{ record.type || '—' }}</td>
                  <td>
                    <span v-if="record.content" class="clamp-2">{{ truncate(record.content, 80) }}</span>
                    <span v-else class="faint">原文未转录</span>
                  </td>
                  <td><StatusBadge :status="record.verifyStatus" /></td>
                  <td class="small">
                    <template v-if="record.source">
                      {{ record.source.bookTitle }} · {{ record.source.editionName }}
                      <template v-if="record.source.volumeNo"> · {{ record.source.volumeNo }}</template>
                      · {{ formatPages(record.source.pageFrom, record.source.pageTo) }}
                      <span v-if="record.sourceCount > 1" class="faint">等 {{ record.sourceCount }} 处</span>
                    </template>
                    <span v-else class="faint">出处待补</span>
                  </td>
                </tr>
                <tr v-if="!latestRecords.length">
                  <td colspan="5" class="empty">暂无文献记载</td>
                </tr>
              </tbody>
            </table>
          </div>
        </section>
      </template>
    </div>
  </div>
</template>

<style scoped>
.hero {
  position: relative;
  overflow: hidden;
  border-bottom: 1px solid var(--line);
  background: var(--paper-2);
}

.hero__art {
  position: absolute;
  inset: 0;
  background: url("/ink-banner.svg") center 68% / cover no-repeat;
  opacity: 1;
}

.hero::after {
  content: "";
  position: absolute;
  inset: 0;
  background: linear-gradient(
    180deg,
    color-mix(in srgb, var(--paper) 5%, transparent) 0%,
    color-mix(in srgb, var(--paper) 16%, transparent) 55%,
    color-mix(in srgb, var(--paper) 72%, transparent) 100%
  );
  pointer-events: none;
}

.hero__inner {
  position: relative;
  z-index: 1;
  padding-top: 52px;
  padding-bottom: 56px;
}

.hero__panel {
  max-width: 880px;
  margin: 0 auto;
  padding: 18px 26px 20px;
  background: rgba(255, 253, 248, 0.86);
  border: 1px solid rgba(205, 191, 163, 0.95);
  border-radius: 3px;
  box-shadow: 0 12px 34px rgba(74, 58, 32, 0.14);
  backdrop-filter: blur(3px);
}

.hero__panel::before {
  content: "";
  display: block;
  height: 1px;
  margin: -6px 0 12px;
  background: linear-gradient(90deg, transparent, var(--line-strong), transparent);
}

.hero__tabs {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 20px;
  margin-bottom: 16px;
  flex-wrap: wrap;
}

.hero__tab {
  position: relative;
  padding: 3px 1px 6px;
  border: none;
  background: transparent;
  font-family: var(--font-serif);
  font-size: 14px;
  letter-spacing: 0.14em;
  color: var(--ink-soft);
  cursor: pointer;
  border-bottom: 2px solid transparent;
}

.hero__tab:hover {
  color: var(--cinnabar);
}

.hero__tab--active {
  color: var(--cinnabar-deep);
  font-weight: 600;
  border-bottom-color: var(--cinnabar);
}

.hero__form {
  display: flex;
  align-items: center;
  gap: 0;
  flex-wrap: wrap;
}

.hero__input {
  flex: 1 1 420px;
  min-width: 220px;
  height: 46px;
  padding: 0 15px;
  border: 1px solid var(--line-strong);
  border-right: none;
  border-radius: 3px 0 0 3px;
  background: var(--card);
  font-family: var(--font-serif);
  font-size: 14.5px;
  color: var(--ink);
  outline: none;
}

.hero__input:focus {
  border-color: var(--brand-500);
  box-shadow: inset 0 0 0 1px color-mix(in srgb, var(--cinnabar) 18%, transparent);
}

.hero__btn {
  height: 46px;
  padding: 0 32px;
  border: 1px solid var(--cinnabar);
  border-radius: 0 3px 3px 0;
  background: var(--cinnabar);
  color: var(--on-cinnabar);
  font-family: var(--font-serif);
  font-size: 15px;
  letter-spacing: 0.24em;
  text-indent: 0.24em;
  cursor: pointer;
}

.hero__btn:hover {
  background: var(--cinnabar-deep);
}

.hero__advanced {
  margin-left: 12px;
  border: none;
  background: none;
  padding: 0;
  font-family: var(--font-serif);
  font-size: 13px;
  color: var(--brand-700);
  cursor: pointer;
  white-space: nowrap;
}

.hero__hint {
  margin: 6px 0 0;
  font-size: 12px;
  color: var(--danger);
}

.hero__hot {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  margin-top: 14px;
  flex-wrap: wrap;
}

.hero__hot-label {
  font-size: 12px;
  letter-spacing: 0.1em;
  color: var(--text-faint);
}

.hero__hot-label::after {
  content: "／";
  margin-left: 6px;
  color: var(--line-strong);
}

.hero__hot-word {
  padding: 2px 10px;
  border: 1px solid transparent;
  border-radius: 2px;
  background: transparent;
  font-family: var(--font-serif);
  font-size: 12.5px;
  color: var(--ink-soft);
  cursor: pointer;
}

.hero__hot-word:hover {
  border-color: var(--line-strong);
  background: rgba(255, 253, 248, 0.8);
  color: var(--cinnabar);
}

/* 轮播 */
.carousel {
  position: relative;
}

.carousel__viewport {
  position: relative;
  padding: 0 30px;
}

.carousel__track {
  display: grid;
  grid-template-columns: repeat(5, minmax(0, 1fr));
  gap: 14px;
}

.carousel__arrow {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  width: 26px;
  height: 26px;
  border: 1px solid var(--line-strong);
  border-radius: 50%;
  background: var(--card);
  color: var(--brand-700);
  font-size: 16px;
  line-height: 1;
  cursor: pointer;
  z-index: 2;
}

.carousel__arrow:hover {
  border-color: var(--brand-600);
}

.carousel__arrow--prev {
  left: 0;
}

.carousel__arrow--next {
  right: 0;
}

.carousel__foot {
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
  margin-top: 12px;
}

.carousel__dots {
  display: flex;
  gap: 6px;
}

.carousel__dot {
  width: 16px;
  height: 4px;
  border: none;
  border-radius: 2px;
  background: var(--line-strong);
  cursor: pointer;
  padding: 0;
}

.carousel__dot--active {
  background: var(--brand-700);
}

.carousel__play {
  position: absolute;
  right: 0;
  border: none;
  background: none;
  font-size: 12px;
  color: var(--text-muted);
  cursor: pointer;
}

.carousel__play:hover {
  color: var(--brand-600);
}

.book-card {
  display: flex;
  flex-direction: column;
  overflow: hidden;
  background: var(--card);
  border: 1px solid var(--line);
  border-radius: 3px;
  color: inherit;
  transition: transform 0.2s ease, border-color 0.2s ease, box-shadow 0.2s ease;
}

.book-card:hover {
  border-color: var(--line-strong);
  box-shadow: 0 10px 24px rgba(74, 58, 32, 0.14);
  transform: translateY(-3px);
  color: inherit;
}

.book-card__cover {
  position: relative;
  aspect-ratio: 3 / 4;
  max-height: 264px;
  overflow: hidden;
  background: var(--paper-3);
  border-bottom: 1px solid var(--line);
}

.book-card__cover::after {
  content: "";
  position: absolute;
  inset: 0;
  box-shadow: inset 0 0 0 1px rgba(255, 253, 246, 0.2);
  pointer-events: none;
}

.book-card__cover img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.45s ease;
}

.book-card:hover .book-card__cover img {
  transform: scale(1.04);
}

.book-card__cover-empty {
  display: flex;
  align-items: center;
  justify-content: center;
  height: 100%;
  color: var(--text-faint);
  font-family: var(--font-kai);
  font-size: 15px;
  letter-spacing: 0.3em;
  writing-mode: vertical-rl;
}

.book-card__body {
  min-width: 0;
  padding: 10px 12px 12px;
}

.book-card__title-row {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 6px;
}

.book-card__title {
  font-family: var(--font-brush);
  font-size: 19px;
  letter-spacing: 0.04em;
  color: var(--ink);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.book-card__more {
  font-size: 11px;
  color: var(--brand-700);
  white-space: nowrap;
}

.book-card__alias {
  margin: 1px 0 5px;
  font-size: 12px;
  color: var(--text-muted);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.book-card__meta {
  margin: 0;
  font-size: 12px;
  color: var(--text-muted);
}

.book-card__owner {
  margin: 4px 0 0;
  font-size: 12px;
  color: var(--ink-soft);
}

/* 今日人物 */
.featured {
  position: relative;
  display: grid;
  grid-template-columns: 176px minmax(0, 1fr);
  gap: 24px;
  align-items: stretch;
  padding: 22px 26px;
  overflow: hidden;
}

.featured__watermark {
  position: absolute;
  right: 14px;
  bottom: -10px;
  font-family: var(--font-kai);
  font-size: 132px;
  line-height: 1;
  letter-spacing: 0.08em;
  color: var(--brand-700);
  opacity: 0.07;
  pointer-events: none;
  user-select: none;
}

.featured__portrait {
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 206px;
  padding: 8px;
  background: linear-gradient(180deg, rgba(255, 253, 248, 0.92), rgba(244, 238, 227, 0.92));
  border: 1px solid var(--line);
}

.featured__portrait img {
  display: block;
  width: 100%;
  height: 100%;
  max-height: 236px;
  object-fit: contain;
}

.featured__seal {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 104px;
  height: 104px;
  font-family: var(--font-kai);
  font-size: 50px;
  color: var(--on-cinnabar);
  background: var(--cinnabar);
  border-radius: 3px;
  box-shadow: inset 0 0 0 3px rgba(255, 248, 238, 0.35);
}

.featured__body {
  display: flex;
  flex-direction: column;
  justify-content: center;
  min-width: 0;
}

.featured__head {
  display: flex;
  align-items: baseline;
  gap: 12px;
}

.featured__head h3 {
  margin: 0;
  font-family: var(--font-kai);
  font-size: 30px;
  letter-spacing: 0.16em;
  color: var(--brand-700);
}

.featured__meta {
  margin: 8px 0 0;
  font-size: 13px;
  color: var(--text-muted);
  font-variant-numeric: tabular-nums;
}

.featured__identity {
  margin: 6px 0 0;
  font-size: 14px;
  color: var(--text);
}

.featured__stats {
  display: flex;
  gap: 22px;
  margin: 14px 0 0;
  padding-top: 12px;
  border-top: 1px dashed var(--line);
  font-size: 12.5px;
  color: var(--text-muted);
  font-variant-numeric: tabular-nums;
}

.featured__actions {
  display: flex;
  gap: 10px;
  margin-top: 16px;
}

@media (max-width: 720px) {
  .featured {
    grid-template-columns: 1fr;
    gap: 16px;
    padding: 18px;
  }

  .featured__portrait {
    min-height: 150px;
  }

  .featured__head h3 {
    font-size: 24px;
  }
}

.table-wrap {
  overflow-x: auto;
  -webkit-overflow-scrolling: touch;
}

.mono {
  font-variant-numeric: tabular-nums;
  color: var(--brand-700);
}

@media (max-width: 1100px) {
  .carousel__track {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
}

@media (max-width: 700px) {
  .carousel__track {
    grid-template-columns: repeat(1, minmax(0, 1fr));
  }
  .carousel__viewport {
    padding: 0 24px;
  }
}

@media (max-width: 640px) {
  .hero__panel {
    padding: 14px 14px 16px;
  }
  .hero__tabs {
    flex-wrap: nowrap;
    justify-content: flex-start;
    gap: 14px;
    overflow-x: auto;
    scrollbar-width: none;
  }
  .hero__tabs::-webkit-scrollbar {
    display: none;
  }
  .hero__tab {
    flex: 0 0 auto;
    white-space: nowrap;
    font-size: 13px;
    letter-spacing: 0.08em;
  }
  .hero__form {
    flex-wrap: wrap;
  }
  .hero__input {
    flex: 1 1 100%;
    min-width: 0;
    height: 42px;
    font-size: 13px;
    padding: 0 12px;
    border-right: 1px solid var(--line-strong);
    border-radius: 3px;
  }
  .hero__btn {
    flex: 1 1 100%;
    margin-top: 8px;
    height: 40px;
    padding: 0 16px;
    font-size: 14px;
    letter-spacing: 0.12em;
    text-indent: 0.12em;
    border-radius: 3px;
  }
  .hero__advanced {
    display: none;
  }
  .hero__hot {
    gap: 8px 12px;
  }
  .hero__hot-word {
    font-size: 12px;
  }
}
</style>