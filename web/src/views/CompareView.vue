<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Breadcrumb from '../components/Breadcrumb.vue'
import NotFoundPanel from '../components/NotFoundPanel.vue'
import StatusBadge from '../components/StatusBadge.vue'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const notFound = ref(false)
const error = ref('')
const data = ref(null)

const book = computed(() => data.value?.book ?? null)
const selected = computed(() => data.value?.selected ?? [])
const selectedNames = computed(() => selected.value.map((item) => item.editionName))

const breadcrumb = computed(() => [
  { label: '首页', to: '/' },
  { label: '古籍库', to: '/books' },
  { label: book.value?.title || '古籍', to: `/books/${route.params.bookId}` },
  { label: '版本对比' },
])

const fields = [
  { key: 'makingType', label: '制作方式' },
  { key: 'blockYear', label: '刊刻年代' },
  { key: 'copyYear', label: '抄写年代' },
  { key: 'completeness', label: '完整性说明' },
  { key: 'layout', label: '版式' },
  { key: 'remark', label: '著录备注' },
]

const columns = computed(() => {
  // 只选 2 个版本时不再补占位列，第三列等选中后再出现
  const list = [...selected.value]
  return list.slice(0, 3)
})

const differences = computed(() => {
  if (!data.value || selected.value.length < 2) return []
  const result = []

  for (const field of fields) {
    const values = selected.value.map((item) => item[field.key] || '未著录')
    const unique = new Set(values)
    if (unique.size > 1) {
      result.push({
        label: field.label,
        detail: selected.value.map((item, index) => `${item.editionName}：${values[index]}`).join(' / '),
      })
    }
  }

  for (const row of data.value.matrix) {
    const cells = row.cells.map((cell, index) => ({
      name: selected.value[index]?.editionName ?? '',
      status: cell ? cell.status : '未著录',
    }))
    const unique = new Set(cells.map((cell) => cell.status))
    if (unique.size > 1) {
      result.push({
        label: `${row.volumeNo} 存佚差异`,
        detail: cells.map((cell) => `${cell.name}：${cell.status === '未著录' ? '未著录（不推断为佚）' : cell.status}`).join(' / '),
      })
    }
  }

  return result
})

function toggle(name) {
  const current = [...selectedNames.value]
  const index = current.indexOf(name)
  if (index >= 0) current.splice(index, 1)
  else if (current.length >= 3) return
  else current.push(name)

  router.replace({
    name: 'edition-compare',
    params: { bookId: route.params.bookId },
    query: current.length ? { v: current } : {},
  })
}

function isSelected(name) {
  return selectedNames.value.includes(name)
}

function displayValue(value) {
  return value === null || value === undefined || value === '' ? '未著录' : value
}

async function load() {
  loading.value = true
  notFound.value = false
  error.value = ''
  try {
    data.value = await api.compare(String(route.params.bookId), route.query.v)
  } catch (err) {
    if (err.status === 404) notFound.value = true
    else error.value = err.message
  } finally {
    loading.value = false
  }
}

watch(() => [route.params.bookId, route.query.v], load, { immediate: true })
</script>

<template>
  <div class="container page">
    <Breadcrumb :items="breadcrumb" />

    <div v-if="loading" class="card empty">正在加载……</div>
    <NotFoundPanel
      v-else-if="notFound"
      title="未找到该古籍"
      message="无法加载版本对比数据，请返回古籍库重新选择。"
      back-label="返回古籍库"
      back-to="/books"
    />
    <div v-else-if="error" class="card empty">{{ error }}</div>

    <template v-else-if="book">
      <div class="page-head">
        <h1>版本对比：{{ book.title }}</h1>
        <span class="muted small">仅限同一古籍的 2—3 个版本</span>
      </div>

      <p v-if="data.ignoredCount" class="warn-tip">已忽略 {{ data.ignoredCount }} 个无效版本（不属于当前古籍）。</p>

      <!-- B 版本选择 -->
      <section class="card block">
        <div class="block__head">
          <h2 class="block__title">选择版本</h2>
          <span class="small muted">已选 {{ selected.length }} 个，最多 3 个</span>
        </div>
        <div class="picker">
          <button
            v-for="item in data.editions"
            :key="item.editionName"
            class="picker__item"
            :class="{ 'picker__item--active': isSelected(item.editionName) }"
            type="button"
            @click="toggle(item.editionName)"
          >
            <span class="picker__name">{{ item.editionName }}</span>
            <span class="small muted">{{ item.makingType }} · {{ item.year || '未著录' }}</span>
          </button>
        </div>
      </section>

      <div v-if="selected.length < 2" class="card empty">
        请再选择 {{ 2 - selected.length }} 个版本后查看对比结果
      </div>

      <template v-else>
        <!-- C 基本信息对比 -->
        <section class="card block">
          <h2 class="block__title">基本信息对比</h2>
          <div class="table-wrap">
            <table class="table compare-table">
              <thead>
                <tr>
                  <th style="width: 110px">对比项</th>
                  <th v-for="(item, index) in columns" :key="index" :class="{ 'col--placeholder': !item }">
                    <template v-if="item">
                      <router-link
                        class="title-link"
                        :to="`/books/${book.id}/editions/${encodeURIComponent(item.editionName)}`"
                      >
                        {{ item.editionName }}
                      </router-link>
                    </template>
                    <span v-else class="faint">—（可再选 1 版）</span>
                  </th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="field in fields" :key="field.key">
                  <td class="muted">{{ field.label }}</td>
                  <td
                    v-for="(item, index) in columns"
                    :key="index"
                    class="small"
                    :class="{
                      'cell--diff': item && new Set(selected.map((s) => s[field.key] || '未著录')).size > 1,
                      'col--placeholder': !item,
                    }"
                  >
                    <span v-if="item">{{ displayValue(item[field.key]) }}</span>
                    <span v-else class="faint">—</span>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </section>

        <!-- D 卷册结构对比 -->
        <section class="card block">
          <h2 class="block__title">卷册结构对比</h2>
          <div class="stats-row">
            <div v-for="item in selected" :key="item.editionName" class="stats-row__item">
              <strong>{{ item.editionName }}</strong>
              <span class="small muted">
                著录 {{ data.stats[item.editionName]?.total ?? 0 }} 卷（存
                {{ data.stats[item.editionName]?.['存'] ?? 0 }} / 残
                {{ data.stats[item.editionName]?.['残'] ?? 0 }} / 佚
                {{ data.stats[item.editionName]?.['佚'] ?? 0 }} / 待考
                {{ data.stats[item.editionName]?.['待考'] ?? 0 }}）
              </span>
            </div>
          </div>

          <div v-if="!data.matrix.length" class="block__empty">所选版本暂无卷册著录</div>
          <div v-else class="table-wrap">
            <table class="table">
              <thead>
                <tr>
                  <th style="width: 110px">卷次</th>
                  <th v-for="item in selected" :key="item.editionName">{{ item.editionName }}</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="row in data.matrix" :key="row.volumeNo">
                  <td>{{ row.volumeNo }}</td>
                  <td v-for="(cell, index) in row.cells" :key="index">
                    <StatusBadge v-if="cell" :status="cell.status" />
                    <span v-else class="faint">—</span>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </section>

        <!-- E 差异汇总 -->
        <section class="card block">
          <h2 class="block__title">差异汇总</h2>
          <div v-if="!differences.length" class="block__empty">未发现差异</div>
          <ul v-else class="diff-list">
            <li v-for="(item, index) in differences" :key="index">
              <span class="diff-list__label">{{ item.label }}</span>
              <span class="small">{{ item.detail }}</span>
            </li>
          </ul>
        </section>

        <!-- F 承袭关系提示 -->
        <section class="card block">
          <h2 class="block__title">承袭关系提示</h2>
          <div v-if="!data.inheritances.length" class="block__empty">所选版本间暂无承袭关系记录</div>
          <ul v-else class="diff-list">
            <li v-for="(item, index) in data.inheritances" :key="index">
              <span>{{ item.sourceEdition }} → {{ item.derivedEdition }} · {{ item.inheritanceType }} · {{ item.inheritanceYear || '年代未著录' }}</span>
              <span class="small muted">依据：{{ item.basis || '未著录' }}</span>
            </li>
          </ul>
        </section>
      </template>
    </template>
  </div>
</template>

<style scoped>
.page-head {
  display: flex;
  align-items: baseline;
  gap: 12px;
  margin-bottom: 12px;
  flex-wrap: wrap;
}

.page-head h1 {
  font-size: 19px;
}

.warn-tip {
  margin: 0 0 12px;
  padding: 8px 12px;
  border-radius: 4px;
  background: var(--warn-bg);
  color: var(--warn);
  font-size: 12px;
}

.block {
  padding: 16px 18px;
  margin-bottom: 16px;
}

.block__title {
  font-size: 16px;
  margin-bottom: 10px;
}

.block__head {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
}

.block__empty {
  padding: 14px 0;
  color: var(--text-muted);
  font-size: 13px;
}

.picker {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(230px, 1fr));
  gap: 10px;
}

.picker__item {
  display: flex;
  flex-direction: column;
  gap: 3px;
  padding: 10px 12px;
  border: 1px solid var(--line-strong);
  border-radius: 4px;
  background: var(--card);
  text-align: left;
  cursor: pointer;
}

.picker__item:hover {
  border-color: var(--brand-500);
}

.picker__item--active {
  border-color: var(--brand-700);
  background: var(--brand-50);
}

.picker__name {
  font-size: 13px;
  font-weight: 600;
  color: var(--brand-800);
}

.table-wrap {
  overflow-x: auto;
}

.compare-table th {
  white-space: normal;
}

.compare-table .col--placeholder {
  width: 150px;
}

.title-link {
  font-weight: 600;
  color: var(--brand-700);
}

.cell--diff {
  background: var(--warn-bg);
}

.stats-row {
  display: flex;
  gap: 18px;
  flex-wrap: wrap;
  margin-bottom: 10px;
}

.stats-row__item {
  display: flex;
  flex-direction: column;
  gap: 2px;
  padding: 8px 12px;
  border: 1px solid var(--line);
  border-radius: 4px;
  min-width: 220px;
}

.note {
  margin: 10px 0 0;
  font-size: 12px;
  color: var(--text-muted);
}

.diff-list {
  margin: 0;
  padding-left: 18px;
  display: grid;
  gap: 6px;
  font-size: 13px;
}

.diff-list__label {
  font-weight: 600;
  margin-right: 8px;
}
</style>