<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Breadcrumb from '../components/Breadcrumb.vue'
import CopyCitation from '../components/CopyCitation.vue'
import NotFoundPanel from '../components/NotFoundPanel.vue'
import StatusBadge from '../components/StatusBadge.vue'
import { editionCitation } from '../utils/citation.js'
import { formatPages, truncate } from '../utils/format.js'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const notFound = ref(false)
const error = ref('')
const data = ref(null)
const expanded = ref({})

const book = computed(() => data.value?.book ?? null)
const edition = computed(() => data.value?.edition ?? null)
const volumes = computed(() => data.value?.volumes ?? [])
const stats = computed(() => data.value?.volumeStats ?? { total: 0 })

const breadcrumb = computed(() => [
  { label: '首页', to: '/' },
  { label: '古籍库', to: '/books' },
  { label: book.value?.title || '古籍', to: `/books/${route.params.bookId}` },
  { label: '版本详情' },
])

const editionsOfBook = computed(() => data.value?.inheritances ?? [])

const citation = computed(() =>
  editionCitation(book.value, edition.value, data.value?.collections ?? [], data.value?.responsibilities ?? []),
)

function yearLabel() {
  if (!edition.value) return '未著录'
  if (edition.value.makingType === '刊本') return edition.value.blockYear || '未著录'
  if (edition.value.makingType === '抄本') return edition.value.copyYear || '未著录'
  return '未著录'
}

function coverageText(pageFrom, pageTo) {
  if (!pageFrom && !pageTo) return '未标明'
  if (pageFrom && pageTo && pageFrom !== pageTo) return `${pageFrom}–${pageTo}`
  return pageFrom || pageTo || '未标明'
}

function toggle(key) {
  expanded.value[key] = !expanded.value[key]
}

function goCompare() {
  router.push({
    name: 'edition-compare',
    params: { bookId: route.params.bookId },
    query: { v: [String(route.params.editionName)] },
  })
}

async function load() {
  loading.value = true
  notFound.value = false
  error.value = ''
  try {
    data.value = await api.edition(String(route.params.bookId), String(route.params.editionName))
  } catch (err) {
    if (err.status === 404) notFound.value = true
    else error.value = err.message
  } finally {
    loading.value = false
  }
}

watch(() => [route.params.bookId, route.params.editionName], load, { immediate: true })
</script>

<template>
  <div class="container page">
    <Breadcrumb :items="breadcrumb" />

    <div v-if="loading" class="card empty">正在加载……</div>
    <NotFoundPanel
      v-else-if="notFound"
      title="未找到版本"
      message="古籍编号与版本名称不匹配，或该版本已被调整。"
      back-label="返回古籍详情"
      :back-to="`/books/${route.params.bookId}`"
    />
    <div v-else-if="error" class="card empty">{{ error }}</div>

    <template v-else-if="edition">
      <!-- B 版本头部 -->
      <section class="card edition-head">
        <div>
          <h1>{{ edition.editionName }}</h1>
          <p class="edition-head__meta">
            所属古籍：<router-link class="more-link" :to="`/books/${book.id}`">{{ book.title }}</router-link>
            <span class="sep">|</span>制作方式：{{ edition.makingType }}
            <span class="sep">|</span>{{ edition.makingType === '抄本' ? '抄写年代' : '刊刻年代' }}：{{ yearLabel() }}
          </p>
        </div>
        <div class="edition-head__actions">
          <CopyCitation :text="citation" />
          <button class="btn" type="button" @click="goCompare">加入版本对比</button>
        </div>
      </section>

      <!-- C 版本特征 -->
      <section class="section card block">
        <h2 class="block__title">版本特征</h2>
        <dl class="feature">
          <div class="feature__row">
            <dt>完整性说明</dt>
            <dd>
              <span :class="{ clamp: !expanded.completeness }">{{ edition.completeness || '未著录' }}</span>
              <button
                v-if="edition.completeness && edition.completeness.length > 60"
                class="btn btn--ghost feature__toggle"
                type="button"
                @click="toggle('completeness')"
              >
                {{ expanded.completeness ? '收起' : '展开' }}
              </button>
            </dd>
          </div>
          <div class="feature__row">
            <dt>版式</dt>
            <dd>{{ edition.layout || '未著录' }}</dd>
          </div>
          <div class="feature__row">
            <dt>著录备注</dt>
            <dd>{{ edition.remark || '未著录' }}</dd>
          </div>
        </dl>
      </section>

      <!-- D 收藏信息 -->
      <section class="section card block">
        <h2 class="block__title">收藏信息</h2>
        <div v-if="!data.collections.length" class="block__empty">暂无收藏记录</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th>藏所名称</th>
                <th style="width: 110px">藏所类型</th>
                <th>所在地</th>
                <th style="width: 100px">入藏时间</th>
                <th style="width: 130px">保存状况</th>
                <th style="width: 96px">得书方式</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.collections" :key="item.repositoryName">
                <td>{{ item.repositoryName }}</td>
                <td>{{ item.repositoryType || '未详' }}</td>
                <td class="small">{{ item.location || '未详' }}</td>
                <td>{{ item.accessionDate || '未详' }}</td>
                <td class="small">{{ item.conditionState || '未详' }}</td>
                <td>{{ item.acquisition || '未详' }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <!-- D2 承袭关系 -->
      <section class="section card block">
        <h2 class="block__title">承袭关系</h2>
        <div v-if="!editionsOfBook.length" class="block__empty">暂无承袭关系记录</div>
        <div v-else class="inherit">
          <template v-for="item in editionsOfBook" :key="`${item.sourceEdition}-${item.derivedEdition}`">
            <div class="inherit__card">
              <span class="inherit__tag">{{ item.direction === 'incoming' ? '源版本（本版本所承袭）' : '本版本' }}</span>
              <router-link
                v-if="item.direction === 'incoming'"
                class="title-link"
                :to="`/books/${item.sourceBookId}/editions/${encodeURIComponent(item.sourceEdition)}`"
              >
                {{ item.sourceBookTitle }} · {{ item.sourceEdition }}
              </router-link>
              <span v-else>{{ item.sourceBookTitle }} · {{ item.sourceEdition }}</span>
            </div>
            <div class="inherit__arrow">→</div>
            <div class="inherit__card">
              <span class="inherit__tag">{{ item.direction === 'outgoing' ? '承袭版本（由本版本派生）' : '本版本' }}</span>
              <router-link
                v-if="item.direction === 'outgoing'"
                class="title-link"
                :to="`/books/${item.derivedBookId}/editions/${encodeURIComponent(item.derivedEdition)}`"
              >
                {{ item.derivedBookTitle }} · {{ item.derivedEdition }}
              </router-link>
              <span v-else>{{ item.derivedBookTitle }} · {{ item.derivedEdition }}</span>
            </div>
            <div class="inherit__meta">
              <StatusBadge :status="item.inheritanceType" :label="item.inheritanceType" />
              <span class="small muted">年代：{{ item.inheritanceYear || '未著录' }}</span>
              <span class="small muted">依据：{{ item.basis || '未著录' }}</span>
            </div>
          </template>
        </div>
      </section>

      <!-- E 卷册清单 -->
      <section class="section card block">
        <div class="block__head">
          <h2 class="block__title">卷册清单</h2>
          <span class="small muted">
            著录 {{ stats.total }} 卷 · 存 {{ stats['存'] ?? 0 }} / 残 {{ stats['残'] ?? 0 }} / 佚
            {{ stats['佚'] ?? 0 }} / 待考 {{ stats['待考'] ?? 0 }}
          </span>
        </div>
        <div v-if="!volumes.length" class="block__empty">暂无卷册著录</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th style="width: 120px">卷次</th>
                <th>卷名</th>
                <th style="width: 90px">存佚状态</th>
                <th>缺失说明</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="volume in volumes" :key="volume.volumeNo">
                <td>{{ volume.volumeNo }}</td>
                <td>{{ volume.volumeName || '—' }}</td>
                <td><StatusBadge :status="volume.status || '待考'" /></td>
                <td class="small">{{ volume.missingNote || '—' }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <!-- F 版本责任 -->
      <section class="section card block">
        <h2 class="block__title">版本责任</h2>
        <div v-if="!data.responsibilities.length" class="block__empty">暂无版本责任记录</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th style="width: 160px">人物</th>
                <th style="width: 100px">责任类型</th>
                <th style="width: 100px">核定状态</th>
                <th>依据说明</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.responsibilities" :key="`${item.personId}-${item.role}`">
                <td>
                  <router-link class="title-link" :to="`/persons/${item.personId}`">{{ item.name }}</router-link>
                </td>
                <td>{{ item.role }}</td>
                <td><StatusBadge :status="item.status" /></td>
                <td class="small">
                  <template v-if="item.basis">{{ truncate(item.basis, 70) }}</template>
                  <span v-else-if="item.status === '已确认'" class="danger-text">依据缺失（待补）</span>
                  <span v-else class="faint">—</span>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <!-- G 数字资源与覆盖 -->
      <section class="section card block">
        <h2 class="block__title">数字资源与覆盖</h2>
        <div v-if="!data.resources.length" class="block__empty">暂无数字资源记录</div>
        <div v-else class="resource">
          <article v-for="item in data.resources" :key="item.name" class="resource__card">
            <header class="resource__head">
              <strong>{{ item.name }}</strong>
              <span class="badge">{{ item.type }}</span>
              <span class="badge">{{ item.format }}</span>
              <StatusBadge :status="item.ocrStatus" :label="`OCR：${item.ocrStatus}`" />
              <span v-if="item.ocrStatus === '不适用'" class="faint small">影像资源</span>
            </header>
            <p class="small muted resource__location">存储位置：{{ item.location }}</p>
            <div class="resource__coverage small">
              <div v-if="item.editionCoverage">
                版本级覆盖：{{ coverageText(item.editionCoverage.pageFrom, item.editionCoverage.pageTo) }}
                <span v-if="item.editionCoverage.note" class="faint">（{{ item.editionCoverage.note }}）</span>
              </div>
              <div v-for="(row, index) in item.volumeCoverage" :key="index">
                卷册级覆盖：{{ row.volumeNo }} · {{ coverageText(row.pageFrom, row.pageTo) }}
                <span v-if="row.note" class="faint">（{{ row.note }}）</span>
              </div>
            </div>
          </article>
        </div>
      </section>
    </template>
  </div>
</template>

<style scoped>
.edition-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 16px;
  padding: 18px 20px;
  margin-bottom: 18px;
  flex-wrap: wrap;
}

.edition-head h1 {
  font-size: 21px;
  line-height: 1.45;
}

.edition-head__actions {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.edition-head__meta {
  margin: 8px 0 0;
  font-size: 13px;
  color: var(--text-muted);
}

.sep {
  margin: 0 8px;
  color: var(--line-strong);
}

.block {
  padding: 16px 18px;
}

.block__head {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
}

.block__title {
  font-size: 16px;
  margin-bottom: 10px;
}

.block__empty {
  padding: 18px 0;
  color: var(--text-muted);
  font-size: 13px;
}

.feature__row {
  display: grid;
  grid-template-columns: 96px minmax(0, 1fr);
  gap: 12px;
  padding: 9px 0;
  border-bottom: 1px dashed var(--line);
  font-size: 13px;
}

.feature__row:last-child {
  border-bottom: none;
}

.feature__row dt {
  color: var(--text-muted);
}

.feature__row dd {
  margin: 0;
  white-space: pre-wrap;
  line-height: 1.8;
}

.feature__row .clamp {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.feature__toggle {
  height: 22px;
  padding: 0;
  font-size: 12px;
  margin-left: 4px;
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

.danger-text {
  color: var(--danger);
}

.inherit {
  display: grid;
  gap: 10px;
}

.inherit__card {
  border: 1px solid var(--line);
  border-radius: 4px;
  padding: 10px 12px;
  font-size: 13px;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.inherit__tag {
  font-size: 12px;
  color: var(--text-muted);
}

.inherit__arrow {
  text-align: center;
  color: var(--text-faint);
}

.inherit__meta {
  display: flex;
  gap: 14px;
  flex-wrap: wrap;
  align-items: center;
}

.note {
  margin: 10px 0 0;
  font-size: 12px;
  color: var(--text-muted);
}

.resource {
  display: grid;
  gap: 12px;
}

.resource__card {
  border: 1px solid var(--line);
  border-radius: 4px;
  padding: 12px 14px;
}

.resource__head {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}

.resource__location {
  margin: 8px 0 6px;
  word-break: break-all;
}

.resource__coverage {
  display: grid;
  gap: 3px;
  color: var(--text-muted);
}
</style>