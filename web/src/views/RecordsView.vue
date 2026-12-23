<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Pager from '../components/Pager.vue'
import StatusBadge from '../components/StatusBadge.vue'
import { formatSourceDetail, truncate } from '../utils/format.js'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const error = ref('')
const result = ref({
  total: 0,
  items: [],
  filters: { types: [], statuses: [], books: [] },
})

const keyword = ref(String(route.query.q ?? ''))
const recordType = ref(String(route.query.type ?? ''))
const status = ref(String(route.query.status ?? ''))
const bookId = ref(String(route.query.book_id ?? ''))
const sourceType = ref(String(route.query.source_type ?? ''))
const page = ref(Number(route.query.page ?? 1) || 1)

const hasFilter = computed(
  () =>
    Boolean(route.query.q) ||
    Boolean(route.query.type) ||
    Boolean(route.query.status) ||
    Boolean(route.query.book_id) ||
    Boolean(route.query.source_type),
)

async function load() {
  loading.value = true
  error.value = ''
  try {
    result.value = await api.records({
      q: route.query.q,
      type: route.query.type,
      status: route.query.status,
      book_id: route.query.book_id,
      source_type: route.query.source_type,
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
  router.push({ name: 'records', query })
}

function submitSearch() {
  pushQuery({ q: keyword.value.trim() || undefined, page: undefined })
}

function reset() {
  keyword.value = ''
  recordType.value = ''
  status.value = ''
  bookId.value = ''
  sourceType.value = ''
  router.push({ name: 'records' })
}

watch(
  () => route.query,
  (query) => {
    keyword.value = String(query.q ?? '')
    recordType.value = String(query.type ?? '')
    status.value = String(query.status ?? '')
    bookId.value = String(query.book_id ?? '')
    sourceType.value = String(query.source_type ?? '')
    page.value = Number(query.page ?? 1) || 1
    load()
  },
  { immediate: true },
)
</script>

<template>
  <div class="container page">
    <div class="list-head">
      <div class="list-head__title">
        <span class="zone-badge">录</span>
        <h1>文献记载库</h1>
        <span class="faint small">共 {{ result.total }} 条记载</span>
      </div>
      <form class="list-head__search" @submit.prevent="submitSearch">
        <input v-model="keyword" class="input" placeholder="原文关键词或著录号" />
        <button class="btn btn--primary" type="submit">检索</button>
      </form>
    </div>

    <div class="card filters">
      <label class="filters__field">
        记载类型
        <select v-model="recordType" class="input" @change="pushQuery({ type: recordType || undefined, page: undefined })">
          <option value="">全部</option>
          <option v-for="item in result.filters.types" :key="item" :value="item">{{ item }}</option>
        </select>
      </label>
      <label class="filters__field">
        校验状态
        <select v-model="status" class="input" @change="pushQuery({ status: status || undefined, page: undefined })">
          <option value="">全部</option>
          <option v-for="item in result.filters.statuses" :key="item" :value="item">{{ item }}</option>
        </select>
      </label>
      <label class="filters__field">
        所属古籍
        <select v-model="bookId" class="input" @change="pushQuery({ book_id: bookId || undefined, page: undefined })">
          <option value="">全部</option>
          <option v-for="item in result.filters.books" :key="item.id" :value="item.id">{{ item.title }}</option>
        </select>
      </label>
      <label class="filters__field">
        出处类型
        <select
          v-model="sourceType"
          class="input"
          @change="pushQuery({ source_type: sourceType || undefined, page: undefined })"
        >
          <option value="">全部</option>
          <option value="edition">版本级</option>
          <option value="volume">卷册级</option>
          <option value="none">无出处</option>
        </select>
      </label>
      <button class="btn btn--ghost filters__reset" type="button" @click="reset">重置</button>
    </div>

    <div v-if="loading" class="card empty">正在加载……</div>
    <div v-else-if="error" class="card empty">{{ error }}</div>
    <div v-else-if="!result.items.length" class="card empty">
      <p class="empty__title">{{ hasFilter ? '当前筛选下没有记载' : '暂无文献记载' }}</p>
      <p class="small">可更换关键词，或清除筛选条件后重新浏览。</p>
      <button v-if="hasFilter" class="btn" type="button" @click="reset">清除筛选</button>
    </div>

    <template v-else>
      <div class="card table-wrap">
        <table class="table table--clickable">
          <thead>
            <tr>
              <th style="width: 84px">著录号</th>
              <th style="width: 84px">记载类型</th>
              <th style="width: 130px">所属古籍</th>
              <th>原文摘要</th>
              <th style="width: 92px">校验状态</th>
              <th style="width: 250px">出处摘要</th>
              <th style="width: 70px">解读数</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in result.items" :key="item.id" @click="router.push(`/records/${item.id}`)">
              <td class="mono">{{ item.id }}</td>
              <td>{{ item.type || '—' }}</td>
              <td class="small">
                <template v-if="item.books?.length">
                  <div v-for="book in item.books" :key="book.id">
                    <router-link class="book-link" :to="`/books/${book.id}`">《{{ book.title }}》</router-link>
                  </div>
                </template>
                <span v-else class="faint">暂无出处</span>
              </td>
              <td>
                <span v-if="item.content">{{ truncate(item.content, 60) }}</span>
                <span v-else class="faint">原文未转录</span>
              </td>
              <td>
                <StatusBadge :status="item.verifyStatus" />
                <span v-if="item.verifyStatus === '存在疑误'" class="verify-note">与通行本对校存疑，待复核</span>
              </td>
              <td class="small">
                <template v-if="item.source">
                  {{ formatSourceDetail(item.source) }}
                  <span v-if="item.sourceCount > 1" class="faint">等 {{ item.sourceCount }} 处</span>
                </template>
                <span v-else class="faint">暂无出处</span>
              </td>
              <td>{{ item.interpretationCount }}</td>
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
  width: 360px;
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
  min-width: 120px;
  max-width: 200px;
}

.filters__reset {
  margin-left: auto;
}

.table-wrap {
  overflow-x: auto;
}

.mono {
  font-variant-numeric: tabular-nums;
  color: var(--brand-700);
}

.book-link {
  color: var(--brand-700);
  white-space: nowrap;
}

.book-link:hover {
  color: var(--brand-600);
  text-decoration: underline;
}
</style>