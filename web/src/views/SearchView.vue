<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Pager from '../components/Pager.vue'

const route = useRoute()
const router = useRouter()

const TYPES = [
  { key: 'all', label: '全部' },
  { key: 'book', label: '古籍' },
  { key: 'edition', label: '版本' },
  { key: 'person', label: '人物' },
  { key: 'event', label: '事件' },
  { key: 'record', label: '文献记载' },
]

const TYPE_LABEL = {
  book: '古籍',
  edition: '版本',
  person: '人物',
  event: '事件',
  record: '文献记载',
}

const SUGGESTIONS = ['史记', '资治通鉴', '赤壁之战', '王安石变法', '本草纲目', '司马迁']

const loading = ref(false)
const error = ref('')
const result = ref({
  q: '',
  type: 'all',
  page: 1,
  pageSize: 10,
  total: 0,
  counts: { book: 0, edition: 0, person: 0, event: 0, record: 0 },
  items: [],
  books: [],
  facets: { dynasties: [], eventTypes: [], recordStatuses: [], makingTypes: [] },
  elapsedMs: 0,
})

const keyword = ref(String(route.query.q ?? ''))
const advanced = ref(route.query.advanced === '1')
const bookFilter = ref(String(route.query.book ?? ''))
const sort = ref(route.query.sort === 'relevance' ? 'relevance' : 'group')
const dynasty = ref(String(route.query.dynasty ?? ''))
const eventType = ref(String(route.query.eventType ?? ''))
const recordStatus = ref(String(route.query.status ?? ''))
const makingType = ref(String(route.query.makingType ?? ''))
const onlyWithContent = ref(route.query.hasContent === '1')

const currentType = computed(() => (TYPES.some((item) => item.key === route.query.type) ? String(route.query.type) : 'all'))
const hasFilters = computed(() =>
  Boolean(bookFilter.value || dynasty.value || eventType.value || recordStatus.value || makingType.value || onlyWithContent.value),
)
const submitted = computed(() => Boolean(result.value.q) || hasFilters.value)
const totalCount = computed(() =>
  Object.values(result.value.counts).reduce((sum, value) => sum + value, 0),
)

function toggleAdvanced() {
  advanced.value = !advanced.value
  pushQuery({ advanced: advanced.value ? '1' : undefined })
}

function clearFilters() {
  bookFilter.value = ''
  dynasty.value = ''
  eventType.value = ''
  recordStatus.value = ''
  makingType.value = ''
  onlyWithContent.value = false
  sort.value = 'group'
  pushQuery({
    book: undefined,
    dynasty: undefined,
    eventType: undefined,
    status: undefined,
    makingType: undefined,
    hasContent: undefined,
    sort: undefined,
    page: undefined,
  })
}

function tabCount(key) {
  return key === 'all' ? totalCount.value : result.value.counts[key] ?? 0
}

function pushQuery(patch) {
  const query = { ...route.query, ...patch }
  for (const [key, value] of Object.entries(query)) {
    if (value === '' || value === null || value === undefined) delete query[key]
  }
  router.push({ name: 'search', query })
}

function submitSearch() {
  const q = keyword.value.trim()
  if (!q && !hasFilters.value) {
    error.value = '请输入关键词，或在高级检索中选择筛选条件'
    return
  }
  error.value = ''
  pushQuery({ q: q || undefined, type: currentType.value === 'all' ? undefined : currentType.value, page: undefined })
}

function switchType(key) {
  pushQuery({ type: key === 'all' ? undefined : key, page: undefined })
}

function useSuggestion(word) {
  keyword.value = word
  submitSearch()
}

function resetFilters() {
  clearFilters()
}

async function load() {
  const q = String(route.query.q ?? '').trim()
  const filtered = Boolean(
    route.query.book ||
      route.query.dynasty ||
      route.query.eventType ||
      route.query.status ||
      route.query.makingType ||
      route.query.hasContent === '1',
  )
  if (!q && !filtered) {
    result.value = {
      q: '',
      type: 'all',
      page: 1,
      pageSize: 10,
      total: 0,
      counts: { book: 0, edition: 0, person: 0, event: 0, record: 0 },
      items: [],
      books: [],
      facets: { dynasties: [], eventTypes: [], recordStatuses: [], makingTypes: [] },
      elapsedMs: 0,
    }
    return
  }
  loading.value = true
  error.value = ''
  try {
    result.value = await api.search({
      q,
      type: route.query.type,
      book: route.query.book,
      dynasty: route.query.dynasty,
      eventType: route.query.eventType,
      status: route.query.status,
      makingType: route.query.makingType,
      hasContent: route.query.hasContent,
      sort: route.query.sort,
      page: route.query.page,
    })
  } catch (err) {
    error.value = err.message
  } finally {
    loading.value = false
  }
}

/** 将文本按关键词切成普通段与高亮段，避免直接输出 HTML */
function segments(text) {
  const raw = String(text ?? '')
  const key = String(result.value.q || '').trim()
  if (!key) return [{ text: raw, mark: false }]
  const lower = raw.toLowerCase()
  const needle = key.toLowerCase()
  const parts = []
  let index = 0
  while (index < raw.length) {
    const found = lower.indexOf(needle, index)
    if (found < 0) {
      parts.push({ text: raw.slice(index), mark: false })
      break
    }
    if (found > index) parts.push({ text: raw.slice(index, found), mark: false })
    parts.push({ text: raw.slice(found, found + key.length), mark: true })
    index = found + key.length
  }
  return parts
}

watch(
  () => route.query,
  (query) => {
    keyword.value = String(query.q ?? '')
    advanced.value = query.advanced === '1'
    bookFilter.value = String(query.book ?? '')
    sort.value = query.sort === 'relevance' ? 'relevance' : 'group'
    dynasty.value = String(query.dynasty ?? '')
    eventType.value = String(query.eventType ?? '')
    recordStatus.value = String(query.status ?? '')
    makingType.value = String(query.makingType ?? '')
    onlyWithContent.value = query.hasContent === '1'
    load()
  },
  { immediate: true },
)
</script>

<template>
  <div class="container page">
    <section class="card search-head">
      <span class="zone-badge">B</span>
      <form class="search-head__form" @submit.prevent="submitSearch">
        <input v-model="keyword" class="input search-head__input" placeholder="输入关键词，检索古籍、版本、人物、事件与文献记载" />
        <button class="btn btn--primary" type="submit">检索</button>
        <button class="btn btn--ghost" type="button" @click="toggleAdvanced">
          {{ advanced ? '收起筛选' : '高级检索 ›' }}
        </button>
      </form>
      <p v-if="submitted" class="search-head__meta small muted">
        <template v-if="result.q">
          命中 <strong>{{ result.total }}</strong> 条 · 各类型合计 {{ totalCount }} 条 · 耗时 {{ result.elapsedMs }} ms
        </template>
        <template v-else>按条件浏览 {{ result.total }} 条 · 耗时 {{ result.elapsedMs }} ms</template>
      </p>
    </section>

    <div v-if="submitted" class="tabs">
      <button
        v-for="item in TYPES"
        :key="item.key"
        class="tabs__item"
        :class="{ 'tabs__item--active': currentType === item.key, 'tabs__item--empty': tabCount(item.key) === 0 }"
        type="button"
        @click="switchType(item.key)"
      >
        {{ item.label }}（{{ tabCount(item.key) }}）
      </button>
    </div>

    <div class="layout" :class="{ 'layout--with-side': advanced }">
      <aside v-if="advanced" class="card side">
        <div class="side__block">
          <p class="side__title">检索范围</p>
          <select class="input" :value="currentType" @change="switchType($event.target.value)">
            <option v-for="item in TYPES" :key="item.key" :value="item.key">{{ item.label }}</option>
          </select>
        </div>
        <div class="side__block">
          <p class="side__title">所属古籍</p>
          <select v-model="bookFilter" class="input" @change="pushQuery({ book: bookFilter || undefined, page: undefined })">
            <option value="">全部古籍</option>
            <option v-for="book in result.books" :key="book.id" :value="book.id">{{ book.title }}</option>
          </select>
        </div>
        <div class="side__block">
          <p class="side__title">人物朝代</p>
          <select v-model="dynasty" class="input" @change="pushQuery({ dynasty: dynasty || undefined, page: undefined })">
            <option value="">全部朝代</option>
            <option v-for="value in result.facets.dynasties" :key="value" :value="value">{{ value }}</option>
          </select>
        </div>
        <div class="side__block">
          <p class="side__title">事件类型</p>
          <select v-model="eventType" class="input" @change="pushQuery({ eventType: eventType || undefined, page: undefined })">
            <option value="">全部类型</option>
            <option v-for="value in result.facets.eventTypes" :key="value" :value="value">{{ value }}</option>
          </select>
        </div>
        <div class="side__block">
          <p class="side__title">记载校验状态</p>
          <select v-model="recordStatus" class="input" @change="pushQuery({ status: recordStatus || undefined, page: undefined })">
            <option value="">全部状态</option>
            <option v-for="value in result.facets.recordStatuses" :key="value" :value="value">{{ value }}</option>
          </select>
        </div>
        <div class="side__block">
          <p class="side__title">版本制作方式</p>
          <select v-model="makingType" class="input" @change="pushQuery({ makingType: makingType || undefined, page: undefined })">
            <option value="">全部方式</option>
            <option v-for="value in result.facets.makingTypes" :key="value" :value="value">{{ value }}</option>
          </select>
        </div>
        <label class="side__check">
          <input
            v-model="onlyWithContent"
            type="checkbox"
            @change="pushQuery({ hasContent: onlyWithContent ? '1' : undefined, page: undefined })"
          />
          仅看有原文的记载
        </label>
        <div class="side__block">
          <p class="side__title">排序</p>
          <select v-model="sort" class="input" @change="pushQuery({ sort: sort === 'group' ? undefined : sort, page: undefined })">
            <option value="group">按类型分组</option>
            <option value="relevance">按相关度</option>
          </select>
        </div>
        <button class="btn btn--ghost side__reset" type="button" @click="resetFilters">清除筛选</button>
      </aside>

      <div class="results">
        <div v-if="loading" class="card empty">正在检索……</div>
        <div v-else-if="error" class="card empty">{{ error }}</div>

        <div v-else-if="!submitted" class="card empty">
          <p class="empty__title">输入关键词，或使用高级检索筛选条件</p>
          <div class="suggest">
            <button v-for="word in SUGGESTIONS" :key="word" class="badge suggest__item" type="button" @click="useSuggestion(word)">
              {{ word }}
            </button>
          </div>
        </div>

        <div v-else-if="!result.items.length" class="card empty">
          <p class="empty__title">
            <template v-if="result.q">未找到与“{{ result.q }}”相关的结果</template>
            <template v-else>未找到符合筛选条件的结果</template>
          </p>
          <p class="small">可尝试更短的关键词，或参考以下建议词。</p>
          <div class="suggest">
            <button v-for="word in SUGGESTIONS" :key="word" class="badge suggest__item" type="button" @click="useSuggestion(word)">
              {{ word }}
            </button>
          </div>
          <button class="btn" type="button" @click="resetFilters">清除筛选</button>
        </div>

        <template v-else>
          <ul class="result-list">
            <li v-for="(item, index) in result.items" :key="`${item.type}-${item.title}-${index}`" class="card result">
              <div class="result__head">
                <span class="badge" :class="item.type === 'record' ? 'badge--info' : ''">{{ TYPE_LABEL[item.type] }}</span>
                <router-link class="result__title" :to="item.link">
                  <template v-for="(part, partIndex) in segments(item.title)" :key="partIndex">
                    <mark v-if="part.mark">{{ part.text }}</mark>
                    <span v-else>{{ part.text }}</span>
                  </template>
                </router-link>
              </div>
              <p v-if="item.meta" class="result__meta small muted">{{ item.meta }}</p>
              <p v-if="item.snippet" class="result__snippet">
                <template v-for="(part, partIndex) in segments(item.snippet)" :key="partIndex">
                  <mark v-if="part.mark">{{ part.text }}</mark>
                  <span v-else>{{ part.text }}</span>
                </template>
              </p>
              <router-link class="more-link" :to="item.link">查看详情 →</router-link>
            </li>
          </ul>

          <Pager
            :page="result.page"
            :page-size="result.pageSize"
            :total="result.total"
            @change="pushQuery({ page: $event })"
          />
        </template>
      </div>
    </div>
  </div>
</template>

<style scoped>
.search-head {
  padding: 16px 18px;
  margin-bottom: 14px;
}

.search-head__form {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 8px;
  flex-wrap: wrap;
}

.search-head__input {
  flex: 1 1 320px;
  height: 38px;
}

.search-head__meta {
  margin: 8px 0 0;
}

.tabs {
  display: flex;
  gap: 4px;
  margin-bottom: 12px;
  border-bottom: 1px solid var(--line);
  overflow-x: auto;
}

.tabs__item {
  border: none;
  background: none;
  padding: 8px 12px;
  font-size: 14px;
  color: var(--text-muted);
  cursor: pointer;
  border-bottom: 2px solid transparent;
  margin-bottom: -1px;
  white-space: nowrap;
}

.tabs__item--active {
  color: var(--brand-700);
  font-weight: 600;
  border-bottom-color: var(--brand-700);
}

.tabs__item--empty {
  opacity: 0.55;
}

.layout {
  display: block;
}

.layout--with-side {
  display: grid;
  grid-template-columns: 240px minmax(0, 1fr);
  gap: 16px;
  align-items: start;
}

.side {
  padding: 14px;
  position: sticky;
  top: 12px;
}

.side__block + .side__block {
  margin-top: 14px;
}

.side__title {
  font-size: 12px;
  color: var(--text-muted);
  margin: 0 0 6px;
}

.side__check {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-top: 14px;
  font-size: 12px;
  color: var(--text-muted);
  cursor: pointer;
}

.side__check + .side__block {
  margin-top: 14px;
}

.side__reset {
  margin-top: 10px;
  padding-left: 0;
}

.result-list {
  list-style: none;
  margin: 0;
  padding: 0;
  display: grid;
  gap: 10px;
}

.result {
  padding: 14px 16px;
}

.result__head {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}

.result__title {
  font-size: 15px;
  font-weight: 600;
  color: var(--brand-700);
}

.result__title:hover {
  color: var(--brand-600);
}

.result__meta {
  margin: 4px 0 0;
}

.result__snippet {
  margin: 6px 0 6px;
  font-size: 13px;
  line-height: 1.75;
  color: var(--text);
}

mark {
  background: var(--warn-bg);
  color: inherit;
  padding: 0 1px;
}

.suggest {
  display: flex;
  gap: 8px;
  justify-content: center;
  flex-wrap: wrap;
  margin: 10px 0 14px;
}

.suggest__item {
  border: 1px solid var(--line);
  cursor: pointer;
}

.suggest__item:hover {
  border-color: var(--brand-600);
  color: var(--brand-600);
}

@media (max-width: 900px) {
  .layout--with-side {
    grid-template-columns: minmax(0, 1fr);
  }

  .side {
    position: static;
  }
}
</style>