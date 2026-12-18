<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Pager from '../components/Pager.vue'
import { coverUrl } from '../utils/covers.js'
import { formatTotalVolumes } from '../utils/format.js'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const error = ref('')
const result = ref({ total: 0, items: [], filters: { types: [], eras: [] } })

const keyword = ref(String(route.query.q ?? ''))
const type = ref(String(route.query.type ?? ''))
const era = ref(String(route.query.era ?? ''))
const sort = ref(String(route.query.sort ?? 'id'))
const page = ref(Number(route.query.page ?? 1) || 1)

const sortOptions = [
  { value: 'id', label: '古籍编号 ↑' },
  { value: 'id_desc', label: '古籍编号 ↓' },
  { value: 'era', label: '成书年代' },
  { value: 'editions', label: '版本数' },
]

const activeFilters = computed(() => {
  const list = []
  if (type.value) list.push({ key: 'type', label: `文献类型：${type.value}` })
  if (era.value) list.push({ key: 'era', label: `成书年代：${era.value}` })
  return list
})

async function load() {
  loading.value = true
  error.value = ''
  try {
    result.value = await api.books({
      q: route.query.q,
      type: route.query.type,
      era: route.query.era,
      sort: route.query.sort,
      page: route.query.page,
    })
    page.value = result.value.page
  } catch (err) {
    error.value = err.message
  } finally {
    loading.value = false
  }
}

function pushQuery(patch) {
  const query = { ...route.query, ...patch }
  for (const [key, value] of Object.entries(query)) {
    if (value === '' || value === null || value === undefined) delete query[key]
  }
  router.push({ name: 'books', query })
}

function submitSearch() {
  pushQuery({ q: keyword.value.trim() || undefined, page: undefined })
}

function reset() {
  keyword.value = ''
  router.push({ name: 'books' })
}

function removeFilter(key) {
  if (key === 'type') type.value = ''
  if (key === 'era') era.value = ''
  pushQuery({ [key]: undefined, page: undefined })
}

watch(
  () => route.query,
  (query) => {
    keyword.value = String(query.q ?? '')
    type.value = String(query.type ?? '')
    era.value = String(query.era ?? '')
    sort.value = String(query.sort ?? 'id')
    load()
  },
  { immediate: true },
)

function responsibilityText(book) {
  if (!book.responsibilities?.length) return '未著录'
  const first = book.responsibilities[0]
  const names = book.responsibilities.length > 1 ? `${first.name} 等` : first.name
  return `${names}（${first.role} · ${first.status}）`
}

function aliasText(book) {
  if (!book.aliases?.length) return ''
  if (book.aliases.length <= 2) return book.aliases.join('、')
  return `${book.aliases.slice(0, 2).join('、')} +${book.aliases.length - 2}`
}
</script>

<template>
  <div class="container page">
    <div class="list-head">
      <div class="list-head__title">
        <span class="zone-badge">B</span>
        <h1>古籍库</h1>
        <span class="muted">共 {{ result.total }} 部</span>
      </div>
      <form class="list-head__search" @submit.prevent="submitSearch">
        <input v-model="keyword" class="input" placeholder="按题名、别名或编号检索" />
        <button class="btn btn--primary" type="submit">检索</button>
      </form>
    </div>

    <div class="card filters">
      <span class="zone-badge">C</span>
      <label class="filters__field">
        文献类型
        <select v-model="type" class="input" @change="pushQuery({ type: type || undefined, page: undefined })">
          <option value="">全部</option>
          <option v-for="item in result.filters.types" :key="item" :value="item">{{ item }}</option>
        </select>
      </label>
      <label class="filters__field">
        成书年代
        <select v-model="era" class="input" @change="pushQuery({ era: era || undefined, page: undefined })">
          <option value="">全部</option>
          <option v-for="item in result.filters.eras" :key="item" :value="item">{{ item }}</option>
        </select>
      </label>
      <label class="filters__field">
        排序
        <select v-model="sort" class="input" @change="pushQuery({ sort, page: undefined })">
          <option v-for="item in sortOptions" :key="item.value" :value="item.value">{{ item.label }}</option>
        </select>
      </label>
      <div class="filters__tags">
        <span v-for="item in activeFilters" :key="item.key" class="filter-tag">
          {{ item.label }}
          <button type="button" aria-label="移除筛选" @click="removeFilter(item.key)">×</button>
        </span>
      </div>
      <button class="btn btn--ghost filters__reset" type="button" @click="reset">重置</button>
    </div>

    <div class="list-meta">
      <span class="zone-badge">D</span>
      <span>共 <strong>{{ result.total }}</strong> 部古籍</span>
    </div>

    <div v-if="loading" class="card empty">正在加载……</div>
    <div v-else-if="error" class="card empty">{{ error }}</div>
    <div v-else-if="!result.items.length" class="card empty">
      <p class="empty__title">未找到符合条件的古籍</p>
      <p>可尝试更换关键词，或清除筛选条件。</p>
      <button class="btn" type="button" @click="reset">清除筛选</button>
    </div>

    <template v-else>
      <div class="card table-wrap">
        <table class="table">
          <thead>
            <tr>
              <th style="width: 62px">书影</th>
              <th style="width: 92px">古籍编号</th>
              <th>正题名（别名）</th>
              <th style="width: 120px">文献类型</th>
              <th style="width: 90px">成书年代</th>
              <th style="width: 76px">总卷数</th>
              <th style="width: 70px">版本数</th>
              <th style="width: 180px">主要责任者</th>
              <th style="width: 64px">操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="book in result.items" :key="book.id">
              <td>
                <router-link :to="`/books/${book.id}`" class="cover-thumb">
                  <img v-if="coverUrl(book.id)" :src="coverUrl(book.id)" :alt="`《${book.title}》书影`" loading="lazy" />
                  <span v-else>书影</span>
                </router-link>
              </td>
              <td class="mono">{{ book.id }}</td>
              <td>
                <router-link class="title-link" :to="`/books/${book.id}`">{{ book.title }}</router-link>
                <div class="small muted">别名：{{ aliasText(book) || '暂无别名' }}</div>
              </td>
              <td>{{ book.type || '未详' }}</td>
              <td>{{ book.era || '未详' }}</td>
              <td>{{ book.totalVolumes ?? '未详' }}</td>
              <td>{{ book.editionCount }}</td>
              <td class="small">{{ responsibilityText(book) }}</td>
              <td><router-link class="more-link" :to="`/books/${book.id}`">查看</router-link></td>
            </tr>
          </tbody>
        </table>
      </div>

      <Pager :page="page" :page-size="result.pageSize" :total="result.total" @change="pushQuery({ page: $event })" />
    </template>
  </div>
</template>

<style scoped>
.list-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  margin-bottom: 14px;
  flex-wrap: wrap;
}

.list-head__title {
  display: flex;
  align-items: center;
  gap: 10px;
}

.list-head__title h1 {
  font-size: 19px;
}

.list-head__search {
  display: flex;
  gap: 8px;
  width: 380px;
  max-width: 100%;
}

.filters {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 12px 14px;
  margin-bottom: 14px;
  flex-wrap: wrap;
}

.filters__field {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  color: var(--text-muted);
  white-space: nowrap;
}

.filters__field .input {
  width: auto;
  min-width: 110px;
}

.filters__tags {
  display: flex;
  gap: 6px;
  flex-wrap: wrap;
}

.filter-tag {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 2px 8px;
  border-radius: 12px;
  background: var(--brand-50);
  color: var(--brand-600);
  font-size: 12px;
}

.filter-tag button {
  border: none;
  background: none;
  color: inherit;
  cursor: pointer;
  padding: 0;
  font-size: 13px;
  line-height: 1;
}

.filters__reset {
  margin-left: auto;
}

.list-meta {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 10px;
  font-size: 13px;
}

.table-wrap {
  overflow-x: auto;
}

.cover-thumb {
  display: block;
  width: 40px;
  height: 54px;
  overflow: hidden;
  border: 1px solid var(--line-strong);
  border-radius: 2px;
  background: var(--paper-3);
  color: var(--text-faint);
  font-size: 10px;
  line-height: 54px;
  text-align: center;
}

.cover-thumb img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.title-link {
  font-family: var(--font-brush);
  font-size: 17px;
  letter-spacing: 0.04em;
  color: var(--brand-700);
}

.title-link:hover {
  color: var(--brand-600);
}

.mono {
  font-variant-numeric: tabular-nums;
  color: var(--brand-700);
}
</style>