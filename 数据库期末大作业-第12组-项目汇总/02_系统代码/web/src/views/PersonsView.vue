<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Pager from '../components/Pager.vue'
import StatusBadge from '../components/StatusBadge.vue'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const error = ref('')
const result = ref({ total: 0, items: [], counts: { historical: 0, textual: 0 }, filters: {} })

const tab = computed(() => (route.query.tab === 'textual' ? 'textual' : 'historical'))
const keyword = ref(String(route.query.q ?? ''))
const dynasty = ref(String(route.query.dynasty ?? ''))
const identity = ref(String(route.query.identity ?? ''))
const category = ref(String(route.query.category ?? ''))
const sort = ref(String(route.query.sort ?? ''))
const page = ref(Number(route.query.page ?? 1) || 1)

async function load() {
  loading.value = true
  error.value = ''
  try {
    result.value = await api.persons({
      tab: route.query.tab,
      q: route.query.q,
      dynasty: route.query.dynasty,
      identity: route.query.identity,
      category: route.query.category,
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
  router.push({ name: 'persons', query })
}

function switchTab(next) {
  keyword.value = ''
  router.push({ name: 'persons', query: { tab: next } })
}

function submitSearch() {
  pushQuery({ q: keyword.value.trim() || undefined, page: undefined })
}

function reset() {
  keyword.value = ''
  router.push({ name: 'persons', query: { tab: tab.value } })
}

function aliasText(person) {
  if (!person.aliases?.length) return '—'
  const text = person.aliases
    .slice(0, 2)
    .map((item) => `${item.type}·${item.name}`)
    .join('、')
  return person.aliases.length > 2 ? `${text} +${person.aliases.length - 2}` : text
}

function correspondenceText(person) {
  if (!person.correspondence) return '暂无对应'
  const item = person.correspondence
  return `${item.personName ?? item.textualPersonName} · ${item.judgment} · ${item.status}`
}

watch(
  () => route.query,
  (query) => {
    keyword.value = String(query.q ?? '')
    dynasty.value = String(query.dynasty ?? '')
    identity.value = String(query.identity ?? '')
    category.value = String(query.category ?? '')
    sort.value = String(query.sort ?? '')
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
        <h1>人物库</h1>
      </div>
      <form class="list-head__search" @submit.prevent="submitSearch">
        <input
          v-model="keyword"
          class="input"
          :placeholder="tab === 'historical' ? '按正名或名号检索' : '按规范称谓检索'"
        />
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
        历史人物（{{ result.counts.historical }}）
      </button>
      <button
        class="tabs__item"
        :class="{ 'tabs__item--active': tab === 'textual' }"
        type="button"
        @click="switchTab('textual')"
      >
        文本人物（{{ result.counts.textual }}）
      </button>
    </div>

    <div class="card filters">
      <span class="zone-badge">B</span>
      <template v-if="tab === 'historical'">
        <label class="filters__field">
          朝代
          <select v-model="dynasty" class="input" @change="pushQuery({ dynasty: dynasty || undefined, page: undefined })">
            <option value="">全部</option>
            <option v-for="item in result.filters.dynasties ?? []" :key="item" :value="item">{{ item }}</option>
          </select>
        </label>
        <label class="filters__field">
          身份
          <select v-model="identity" class="input" @change="pushQuery({ identity: identity || undefined, page: undefined })">
            <option value="">全部</option>
            <option v-for="item in result.filters.identities ?? []" :key="item" :value="item">{{ item }}</option>
          </select>
        </label>
      </template>
      <label v-else class="filters__field">
        人物类别
        <select v-model="category" class="input" @change="pushQuery({ category: category || undefined, page: undefined })">
          <option value="">全部</option>
          <option v-for="item in result.filters.categories ?? []" :key="item" :value="item">{{ item }}</option>
        </select>
      </label>
      <label class="filters__field">
        排序
        <select v-model="sort" class="input" @change="pushQuery({ sort: sort || undefined, page: undefined })">
          <option value="">按著录号</option>
          <option value="dynasty">按朝代</option>
          <option value="pinyin">按拼音</option>
        </select>
      </label>
      <button class="btn btn--ghost filters__reset" type="button" @click="reset">重置</button>
    </div>

    <div v-if="loading" class="card empty">正在加载……</div>
    <div v-else-if="error" class="card empty">{{ error }}</div>
    <div v-else-if="!result.items.length" class="card empty">
      <p class="empty__title">未找到符合条件的人物</p>
      <button class="btn" type="button" @click="reset">清除筛选</button>
    </div>

    <template v-else>
      <div class="card table-wrap">
        <table v-if="tab === 'historical'" class="table">
          <thead>
            <tr>
              <th style="width: 92px">人物著录号</th>
              <th style="width: 130px">正名</th>
              <th style="width: 90px">朝代</th>
              <th style="width: 130px">生卒年代</th>
              <th>籍贯</th>
              <th style="width: 110px">身份</th>
              <th style="width: 170px">名号</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="person in result.items" :key="person.id">
              <td class="mono">{{ person.id }}</td>
              <td>
                <router-link class="title-link" :to="`/persons/${person.id}`">{{ person.name || '正名未著录' }}</router-link>
                <div v-if="person.hasSameName" class="small faint">同名人物，按朝代 / 籍贯区分</div>
              </td>
              <td>{{ person.dynasty || '未详' }}</td>
              <td>{{ person.birthDeath || '未详' }}</td>
              <td class="small">{{ person.hometown || '未详' }}</td>
              <td>{{ person.identity || '未详' }}</td>
              <td class="small">{{ aliasText(person) }}</td>
            </tr>
          </tbody>
        </table>

        <table v-else class="table">
          <thead>
            <tr>
              <th style="width: 110px">文本人物著录号</th>
              <th style="width: 120px">规范称谓</th>
              <th style="width: 110px">人物类别</th>
              <th style="width: 170px">身份描述</th>
              <th style="width: 100px">朝代描述</th>
              <th>原文摘要</th>
              <th style="width: 200px">对应历史人物</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="person in result.items" :key="person.id">
              <td class="mono">{{ person.id }}</td>
              <td>
                <router-link class="title-link" :to="`/textual-persons/${person.id}`">{{ person.name }}</router-link>
              </td>
              <td>{{ person.category || '未详' }}</td>
              <td class="small">{{ person.identityDesc || '未详' }}</td>
              <td>{{ person.dynastyDesc || '未详' }}</td>
              <td class="small">
                <span v-if="person.snippet" class="clamp-2">{{ person.snippet }}</span>
                <span v-else class="faint">暂无对应文本</span>
                <div v-if="person.occurrenceCount" class="faint small">出现 {{ person.occurrenceCount }} 次</div>
              </td>
              <td class="small">
                <template v-if="person.correspondence">
                  <router-link class="more-link" :to="`/persons/${person.correspondence.personId}`">
                    {{ person.correspondence.personName }}
                  </router-link>
                  <StatusBadge :status="person.correspondence.status" :label="person.correspondence.status" />
                </template>
                <span v-else class="faint">暂无对应</span>
              </td>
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

.mono {
  font-variant-numeric: tabular-nums;
  color: var(--brand-700);
}
</style>