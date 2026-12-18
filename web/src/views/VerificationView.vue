<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Pager from '../components/Pager.vue'
import StatusBadge from '../components/StatusBadge.vue'
import { formatSource, truncate } from '../utils/format.js'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const error = ref('')
const result = ref({
  total: 0,
  items: [],
  counts: { person: 0, event: 0, record: 0, interpretation: 0 },
  filters: { statuses: [], judgments: [] },
})

const tabKeys = ['person', 'event', 'record', 'interpretation']
const tab = computed(() => (tabKeys.includes(String(route.query.tab)) ? String(route.query.tab) : 'person'))
const keyword = ref(String(route.query.q ?? ''))
const judgment = ref(String(route.query.judgment ?? ''))

const statusFilter = computed(() => {
  const raw = route.query.status
  if (Array.isArray(raw)) return raw.map(String)
  return raw ? [String(raw)] : []
})

const tabItems = computed(() => [
  { key: 'person', label: `人物对应（待核验 ${result.value.counts.person}）` },
  { key: 'event', label: `事件对应（核验中 ${result.value.counts.event}）` },
  { key: 'record', label: `记载疑误与缺失（${result.value.counts.record}）` },
  { key: 'interpretation', label: `解读待核验（${result.value.counts.interpretation}）` },
])

async function load() {
  loading.value = true
  error.value = ''
  try {
    result.value = await api.verification({
      tab: route.query.tab,
      status: statusFilter.value,
      judgment: route.query.judgment,
      q: route.query.q,
      page: route.query.page,
    })
  } catch (err) {
    error.value = err.message
  } finally {
    loading.value = false
  }
}

function pushQuery(patch) {
  const query = { ...route.query, ...patch }
  for (const [key, value] of Object.entries(query)) {
    if (value === '' || value === null || value === undefined || (Array.isArray(value) && !value.length)) {
      delete query[key]
    }
  }
  router.push({ name: 'verification', query })
}

function switchTab(key) {
  keyword.value = ''
  judgment.value = ''
  router.push({ name: 'verification', query: { tab: key } })
}

function toggleStatus(value) {
  const set = new Set(statusFilter.value)
  if (set.has(value)) set.delete(value)
  else set.add(value)
  const next = [...set]
  pushQuery({ status: next.length ? next : undefined, page: undefined })
}

function submitSearch() {
  pushQuery({ q: keyword.value.trim() || undefined, page: undefined })
}

function reset() {
  keyword.value = ''
  judgment.value = ''
  router.push({ name: 'verification', query: { tab: tab.value } })
}

watch(
  () => route.query,
  (query) => {
    keyword.value = String(query.q ?? '')
    judgment.value = String(query.judgment ?? '')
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
        <h1>知识关联核验</h1>
      </div>
      <form class="list-head__search" @submit.prevent="submitSearch">
        <input v-model="keyword" class="input" placeholder="按名称 / 著录号 / 研究者检索" />
        <button class="btn btn--primary" type="submit">检索</button>
      </form>
    </div>

    <div class="tabs">
      <button
        v-for="item in tabItems"
        :key="item.key"
        class="tabs__item"
        :class="{ 'tabs__item--active': tab === item.key }"
        type="button"
        @click="switchTab(item.key)"
      >
        {{ item.label }}
      </button>
    </div>

    <div class="card filters">
      <span class="zone-badge">C</span>
      <template v-if="tab === 'person' || tab === 'event'">
        <span class="filters__field filters__field--wrap">
          核定状态
          <label v-for="item in result.filters.statuses" :key="item" class="check">
            <input
              type="checkbox"
              :checked="statusFilter.includes(item)"
              @change="toggleStatus(item)"
            />
            <span>{{ item }}</span>
          </label>
        </span>
        <label class="filters__field">
          对应判断
          <select v-model="judgment" class="input" @change="pushQuery({ judgment: judgment || undefined, page: undefined })">
            <option value="">全部</option>
            <option v-for="item in result.filters.judgments" :key="item" :value="item">{{ item }}</option>
          </select>
        </label>
      </template>
      <button class="btn btn--ghost filters__reset" type="button" @click="reset">重置</button>
    </div>

    <div v-if="loading" class="card empty">正在加载……</div>
    <div v-else-if="error" class="card empty">{{ error }}</div>
    <div v-else-if="!result.items.length" class="card empty">
      <p class="empty__title">当前筛选下无待核验记录</p>
      <button class="btn" type="button" @click="reset">清除筛选</button>
    </div>

    <template v-else>
      <div class="card table-wrap">
        <!-- 人物对应 -->
        <table v-if="tab === 'person'" class="table">
          <thead>
            <tr>
              <th style="width: 92px">人物著录号</th>
              <th>历史人物</th>
              <th>文本人物</th>
              <th style="width: 100px">对应判断</th>
              <th style="width: 100px">核定状态</th>
              <th>依据摘要</th>
              <th style="width: 140px">操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in result.items" :key="`${item.personId}-${item.textualPersonId}`">
              <td class="mono">{{ item.personId }}</td>
              <td>
                <router-link class="title-link" :to="`/persons/${item.personId}`">{{ item.personName }}</router-link>
                <div class="small faint">{{ item.dynasty || '未详' }}</div>
              </td>
              <td>
                <router-link class="title-link" :to="`/textual-persons/${item.textualPersonId}`">
                  {{ item.textualPersonName }}
                </router-link>
                <div class="small faint">{{ item.textualPersonId }}</div>
              </td>
              <td><StatusBadge :status="item.judgment" :label="item.judgment" /></td>
              <td><StatusBadge :status="item.status" /></td>
              <td class="small">
                <template v-if="item.basis">{{ truncate(item.basis, 60) }}</template>
                <span v-else-if="item.status === '已确认'" class="danger-text">依据缺失（待补）</span>
                <span v-else class="faint">—</span>
              </td>
              <td class="small">
                <router-link class="more-link" :to="`/persons/${item.personId}`">查看人物</router-link>
                <span class="faint"> / </span>
                <router-link class="more-link" :to="`/textual-persons/${item.textualPersonId}`">文本人物</router-link>
              </td>
            </tr>
          </tbody>
        </table>

        <!-- 事件对应 -->
        <table v-else-if="tab === 'event'" class="table">
          <thead>
            <tr>
              <th>历史事件</th>
              <th>文本事件</th>
              <th style="width: 100px">对应判断</th>
              <th style="width: 100px">核定状态</th>
              <th>依据摘要</th>
              <th style="width: 130px">操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in result.items" :key="`${item.eventName}-${item.textualEventName}`">
              <td>
                <router-link class="title-link" :to="`/events/${encodeURIComponent(item.eventName)}`">
                  {{ item.eventName }}
                </router-link>
                <div class="small faint">{{ item.eventType || '未分类' }}</div>
              </td>
              <td>
                <router-link
                  class="title-link"
                  :to="`/textual-events/${encodeURIComponent(item.textualEventName)}`"
                >
                  {{ item.display.name }}
                </router-link>
                <div class="small faint">{{ item.display.code || item.textualEventType || '文本事件' }}</div>
              </td>
              <td><StatusBadge :status="item.judgment" :label="item.judgment" /></td>
              <td><StatusBadge :status="item.status" /></td>
              <td class="small">
                <template v-if="item.basis">{{ truncate(item.basis, 60) }}</template>
                <span v-else-if="item.status === '已确认'" class="danger-text">依据缺失（待补）</span>
                <span v-else class="faint">—</span>
              </td>
              <td class="small">
                <router-link class="more-link" :to="`/events/${encodeURIComponent(item.eventName)}`">查看事件</router-link>
                <span class="faint"> / </span>
                <router-link
                  class="more-link"
                  :to="`/textual-events/${encodeURIComponent(item.textualEventName)}`"
                >
                  文本事件
                </router-link>
              </td>
            </tr>
          </tbody>
        </table>

        <!-- 记载疑误与缺失 -->
        <table v-else-if="tab === 'record'" class="table">
          <thead>
            <tr>
              <th style="width: 84px">记载号</th>
              <th style="width: 84px">类型</th>
              <th style="width: 92px">校验状态</th>
              <th>原文 / 占位</th>
              <th style="width: 70px">出处数</th>
              <th style="width: 70px">解读数</th>
              <th style="width: 190px">问题标签</th>
              <th style="width: 90px">操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in result.items" :key="item.id">
              <td class="mono">{{ item.id }}</td>
              <td>{{ item.type || '—' }}</td>
              <td><StatusBadge :status="item.verifyStatus" /></td>
              <td class="small">
                <span v-if="item.content">{{ truncate(item.content, 50) }}</span>
                <span v-else class="faint">原文未转录</span>
              </td>
              <td>{{ item.sourceCount }}</td>
              <td>{{ item.interpretationCount }}</td>
              <td>
                <span v-for="issue in item.issues" :key="issue" class="badge badge--warn issue">{{ issue }}</span>
              </td>
              <td>
                <router-link class="more-link" :to="`/records/${item.id}`">查看记载</router-link>
              </td>
            </tr>
          </tbody>
        </table>

        <!-- 解读待核验 -->
        <table v-else class="table">
          <thead>
            <tr>
              <th style="width: 84px">记载号</th>
              <th style="width: 90px">解读序号</th>
              <th style="width: 130px">研究者</th>
              <th style="width: 100px">核验状态</th>
              <th>解读内容摘要</th>
              <th style="width: 90px">操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in result.items" :key="`${item.recordId}-${item.interpretationNo}`">
              <td class="mono">{{ item.recordId }}</td>
              <td>{{ item.interpretationNo }}</td>
              <td>{{ item.researcher || '未著录' }}</td>
              <td><StatusBadge :status="item.verifyStatus" /></td>
              <td class="small">{{ truncate(item.content, 60) }}</td>
              <td>
                <router-link class="more-link" :to="`/records/${item.recordId}#interpretations`">查看解读</router-link>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <Pager :page="result.page" :page-size="result.pageSize" :total="result.total" @change="pushQuery({ page: $event })" />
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
  flex-wrap: wrap;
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
  gap: 8px;
  font-size: 13px;
  color: var(--text-muted);
  white-space: nowrap;
}

.filters__field--wrap {
  flex-wrap: wrap;
  white-space: normal;
}

.filters__field .input {
  width: auto;
  min-width: 110px;
}

.check {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  font-size: 13px;
  color: var(--text);
  cursor: pointer;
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

.mono {
  font-variant-numeric: tabular-nums;
  color: var(--brand-700);
}

.danger-text {
  color: var(--danger);
}

.issue + .issue {
  margin-left: 4px;
}
</style>