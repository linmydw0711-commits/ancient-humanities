<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Pager from '../components/Pager.vue'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const error = ref('')
const result = ref({
  total: 0,
  items: [],
  counts: { historical: 0, textual: 0 },
  filters: { types: [] },
})

const tab = computed(() => (route.query.tab === 'textual' ? 'textual' : 'historical'))
const keyword = ref(String(route.query.q ?? ''))
const eventType = ref(String(route.query.type ?? ''))
const sort = ref(String(route.query.sort ?? ''))
const page = ref(Number(route.query.page ?? 1) || 1)

const sortOptions = computed(() =>
  tab.value === 'historical'
    ? [
        { value: '', label: '按名称' },
        { value: 'time', label: '按时间' },
        { value: 'pinyin', label: '按拼音' },
      ]
    : [
        { value: '', label: '按编号' },
        { value: 'pinyin', label: '按拼音' },
      ],
)

async function load() {
  loading.value = true
  error.value = ''
  try {
    result.value = await api.events({
      tab: route.query.tab,
      q: route.query.q,
      type: route.query.type,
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
  router.push({ name: 'events', query })
}

function switchTab(next) {
  keyword.value = ''
  router.push({ name: 'events', query: { tab: next } })
}

function submitSearch() {
  pushQuery({ q: keyword.value.trim() || undefined, page: undefined })
}

function reset() {
  keyword.value = ''
  router.push({ name: 'events', query: { tab: tab.value } })
}

watch(
  () => route.query,
  (query) => {
    keyword.value = String(query.q ?? '')
    eventType.value = String(query.type ?? '')
    sort.value = String(query.sort ?? '')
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
        <span class="zone-badge">A</span>
        <h1>事件库</h1>
      </div>
      <form class="list-head__search" @submit.prevent="submitSearch">
        <input v-model="keyword" class="input" placeholder="按事件名称检索" />
        <button class="btn btn--primary" type="submit">检索</button>
      </form>
    </div>

    <div class="tabs">
      <button
        class="tabs__item"
        :class="{ 'tabs__item--active': tab === 'historical' }"
        type="button"
        @click="switchTab('historical')"
      >
        历史事件（{{ result.counts.historical }}）
      </button>
      <button
        class="tabs__item"
        :class="{ 'tabs__item--active': tab === 'textual' }"
        type="button"
        @click="switchTab('textual')"
      >
        文本事件（{{ result.counts.textual }}）
      </button>
    </div>

    <div class="card filters">
      <span class="zone-badge">B</span>
      <label class="filters__field">
        事件类型
        <select
          v-model="eventType"
          class="input"
          @change="pushQuery({ type: eventType || undefined, page: undefined })"
        >
          <option value="">全部</option>
          <option v-for="item in result.filters.types" :key="item" :value="item">{{ item }}</option>
        </select>
      </label>
      <label class="filters__field">
        排序
        <select v-model="sort" class="input" @change="pushQuery({ sort: sort || undefined, page: undefined })">
          <option v-for="option in sortOptions" :key="option.value" :value="option.value">{{ option.label }}</option>
        </select>
      </label>
      <button class="btn btn--ghost filters__reset" type="button" @click="reset">重置</button>
    </div>

    <div v-if="loading" class="card empty">正在加载……</div>
    <div v-else-if="error" class="card empty">{{ error }}</div>
    <div v-else-if="!result.items.length" class="card empty">
      <p class="empty__title">未找到符合条件的事件</p>
      <button class="btn" type="button" @click="reset">清除筛选</button>
    </div>

    <template v-else>
      <div class="card table-wrap">
        <table v-if="tab === 'historical'" class="table">
          <thead>
            <tr>
              <th>事件名称</th>
              <th style="width: 150px">发生时间</th>
              <th style="width: 150px">发生地点</th>
              <th style="width: 110px">事件类型</th>
              <th style="width: 110px">参与人物</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in result.items" :key="item.name">
              <td>
                <router-link class="title-link" :to="`/events/${encodeURIComponent(item.name)}`">
                  {{ item.name }}
                </router-link>
              </td>
              <td>{{ item.time || '未详' }}</td>
              <td>{{ item.place || '未详' }}</td>
              <td><span v-if="item.eventType" class="badge">{{ item.eventType }}</span><span v-else class="faint">未详</span></td>
              <td>{{ item.participantCount ? `${item.participantCount} 人` : '0 人' }}</td>
            </tr>
          </tbody>
        </table>

        <table v-else class="table">
          <thead>
            <tr>
              <th style="width: 100px">编号</th>
              <th style="width: 200px">文本事件名称</th>
              <th style="width: 110px">事件类型</th>
              <th>原文摘要</th>
              <th style="width: 90px">记述数</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in result.items" :key="item.name">
              <td><span v-if="item.display.code" class="badge badge--info">{{ item.display.code }}</span><span v-else class="faint">—</span></td>
              <td>
                <router-link class="title-link" :to="`/textual-events/${encodeURIComponent(item.name)}`">
                  {{ item.display.name }}
                </router-link>
              </td>
              <td><span v-if="item.eventType" class="badge">{{ item.eventType }}</span><span v-else class="faint">未分类</span></td>
              <td class="small">
                <span v-if="item.snippet" class="clamp-2">{{ item.snippet }}</span>
                <span v-else class="faint">原文未转录</span>
              </td>
              <td>{{ item.mentionCount ? `${item.mentionCount} 条` : '0 条' }}</td>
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
  width: 340px;
  max-width: 100%;
}

.tabs {
  display: flex;
  gap: 4px;
  margin-bottom: 12px;
  border-bottom: 1px solid var(--line);
}

.tabs__item {
  border: none;
  background: none;
  padding: 8px 14px;
  font-size: 14px;
  color: var(--text-muted);
  cursor: pointer;
  border-bottom: 2px solid transparent;
  margin-bottom: -1px;
}

.tabs__item--active {
  color: var(--brand-700);
  font-weight: 600;
  border-bottom-color: var(--brand-700);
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
}

.filters__reset {
  margin-left: auto;
}

.table-wrap {
  overflow-x: auto;
}

.title-link {
  font-weight: 600;
  color: var(--brand-700);
}

.title-link:hover {
  color: var(--brand-600);
}

.footnote {
  margin-top: 14px;
}
</style>