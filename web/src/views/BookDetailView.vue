<script setup>
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Breadcrumb from '../components/Breadcrumb.vue'
import CopyCitation from '../components/CopyCitation.vue'
import NotFoundPanel from '../components/NotFoundPanel.vue'
import StatusBadge from '../components/StatusBadge.vue'
import { bookCitation } from '../utils/citation.js'
import { coverInfo, coverUrl } from '../utils/covers.js'
import { formatPages, formatTotalVolumes, truncate } from '../utils/format.js'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const notFound = ref(false)
const error = ref('')
const data = ref(null)
const selected = ref([])
const selectHint = ref('')
const summaryExpanded = ref(false)
const coverOpen = ref(false)

function onKeydown(event) {
  if (event.key === 'Escape') coverOpen.value = false
}

onMounted(() => window.addEventListener('keydown', onKeydown))
onBeforeUnmount(() => window.removeEventListener('keydown', onKeydown))

const book = computed(() => data.value?.book ?? null)
const editions = computed(() => data.value?.editions ?? [])
const responsibilities = computed(() => data.value?.responsibilities ?? [])
const records = computed(() => data.value?.records ?? [])
const citation = computed(() => bookCitation(book.value, responsibilities.value))

const breadcrumb = computed(() => [
  { label: '首页', to: '/' },
  { label: '古籍库', to: '/books' },
  { label: book.value?.title || '古籍详情' },
])

function makingYearLabel(edition) {
  if (edition.makingType === '刊本') return edition.blockYear || '未著录'
  if (edition.makingType === '抄本') return edition.copyYear || '未著录'
  return '未著录'
}

/** 卷册统计：只展示存在的状态，避免一串 0 */
function volumeSummary(edition) {
  const stats = edition.volumeStats
  if (!stats?.total) return ''
  const parts = []
  for (const key of ['存', '佚', '残', '待考']) {
    if (stats[key] > 0) parts.push(`${key} ${stats[key]}`)
  }
  return `共 ${stats.total} 卷 · ${parts.join(' / ')}`
}

/** 责任者：版本责任在前，著述责任补充在后 */
function responsibilityText(edition) {
  const list = [
    ...(edition.editionResponsibilities ?? []),
    ...responsibilities.value.map((item) => ({ ...item, role: `${item.role}·著述` })),
  ]
  if (!list.length) return ''
  return list
    .slice(0, 2)
    .map((item) => `${item.name}（${item.role}）`)
    .join('、') + (list.length > 2 ? ` 等 ${list.length} 人` : '')
}

/** 收藏：藏所 + 保存状况，多处置显示数量 */
function collectionText(edition) {
  const list = edition.collections ?? []
  if (!list.length) return ''
  const first = list[0]
  const base = [first.repositoryName, first.conditionState].filter(Boolean).join(' · ')
  return list.length > 1 ? `${base} 等 ${list.length} 处` : base
}

function toggleSelect(name) {
  const index = selected.value.indexOf(name)
  if (index >= 0) {
    selected.value.splice(index, 1)
    selectHint.value = ''
    return
  }
  if (selected.value.length >= 3) {
    selectHint.value = '最多只能选择 3 个版本'
    return
  }
  selected.value.push(name)
  selectHint.value = ''
}

function startCompare() {
  if (selected.value.length < 2) {
    selectHint.value = '请勾选 2—3 个版本'
    return
  }
  router.push({
    name: 'edition-compare',
    params: { bookId: route.params.bookId },
    query: { v: selected.value },
  })
}

function sourceText(record) {
  if (!record.sources?.length) return '暂无出处'
  const text = record.sources
    .map((source) =>
      [source.editionName, source.volumeNo, formatPages(source.pageFrom, source.pageTo)].filter(Boolean).join(' · '),
    )
    .join('；')
  return record.sourceCount > 1 ? `${text}（共 ${record.sourceCount} 处）` : text
}

async function load() {
  loading.value = true
  error.value = ''
  notFound.value = false
  selected.value = []
  try {
    data.value = await api.book(String(route.params.bookId))
  } catch (err) {
    if (err.status === 404) notFound.value = true
    else error.value = err.message
  } finally {
    loading.value = false
  }
}

watch(() => route.params.bookId, load, { immediate: true })

function scrollTo(id) {
  document.getElementById(id)?.scrollIntoView({ behavior: 'smooth', block: 'start' })
}
</script>

<template>
  <div class="container page">
    <Breadcrumb :items="breadcrumb" />

    <div v-if="loading" class="card empty">正在加载……</div>
    <NotFoundPanel
      v-else-if="notFound"
      title="未找到该古籍"
      message="古籍编号不存在或已调整，可返回古籍库重新选择。"
      back-label="返回古籍库"
      back-to="/books"
    />
    <div v-else-if="error" class="card empty">{{ error }}</div>

    <template v-else-if="book">
      <!-- B 书目信息 -->
      <section class="card detail-head">
        <div class="detail-head__cover">
          <div
            class="cover-frame detail-cover"
            :class="{ 'detail-cover--clickable': coverUrl(book.id) }"
            role="button"
            tabindex="0"
            :aria-label="`查看《${book.title}》书影大图`"
            @click="coverUrl(book.id) && (coverOpen = true)"
            @keydown.enter="coverUrl(book.id) && (coverOpen = true)"
          >
            <img
              v-if="coverUrl(book.id)"
              :src="coverUrl(book.id)"
              :alt="`《${book.title}》书影`"
            />
            <span v-else class="detail-cover__empty">书影待补</span>
          </div>
          <p class="cover-caption">
            <template v-if="coverInfo(book.id)">
              {{ coverInfo(book.id).edition }} · {{ coverInfo(book.id).source }}
            </template>
            <template v-else>书影暂未收录</template>
          </p>
        </div>

        <div class="detail-head__content">
          <div class="detail-head__main">
          <div class="detail-head__title-row">
            <h1>{{ book.title || '题名未著录' }}</h1>
            <span class="badge badge--info">{{ book.id }}</span>
            <CopyCitation :text="citation" />
          </div>
          <div class="detail-head__meta">
            <span>文献类型：{{ book.type || '未详' }}</span>
            <span>成书年代：{{ book.era || '未详' }}</span>
            <span>总卷数：{{ formatTotalVolumes(book.totalVolumes) }}</span>
          </div>
          <div class="detail-head__aliases">
            <span class="label">别名</span>
            <template v-if="book.aliases.length">
              <span v-for="alias in book.aliases" :key="alias" class="badge">{{ alias }}</span>
            </template>
            <span v-else class="faint">暂无别名</span>
          </div>
        </div>
        <div class="detail-head__summary">
          <p class="label">提要</p>
          <p class="summary" :class="{ 'summary--clamp': !summaryExpanded }">{{ book.summary || '提要未著录' }}</p>
          <button
            v-if="book.summary && book.summary.length > 110"
            class="btn btn--ghost summary__toggle"
            type="button"
            @click="summaryExpanded = !summaryExpanded"
          >
            {{ summaryExpanded ? '收起' : '展开' }}
          </button>
        </div>
        </div>
      </section>

      <!-- C 页内导航 -->
      <nav class="anchor-nav card">
        <button type="button" @click="scrollTo('editions')">版本（{{ editions.length }}）</button>
        <button type="button" @click="scrollTo('responsibilities')">著述责任（{{ responsibilities.length }}）</button>
        <button type="button" @click="scrollTo('records')">相关记载（{{ records.length }}）</button>
      </nav>

      <!-- D 版本列表 -->
      <section id="editions" class="section">
        <div class="section-head">
          <h2 class="section-title">版本</h2>
        </div>
        <div v-if="!editions.length" class="card empty">暂无版本记录</div>
        <div v-else class="card table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th style="width: 44px">选择</th>
                <th style="width: 210px">版本名称</th>
                <th style="width: 120px">制作 / 年代</th>
                <th style="width: 180px">卷册</th>
                <th>责任者</th>
                <th style="width: 180px">收藏</th>
                <th style="width: 76px">操作</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="edition in editions" :key="edition.editionName">
                <td>
                  <input
                    type="checkbox"
                    :checked="selected.includes(edition.editionName)"
                    :aria-label="`选择版本 ${edition.editionName}`"
                    @change="toggleSelect(edition.editionName)"
                  />
                </td>
                <td>
                  <router-link
                    class="title-link"
                    :to="`/books/${book.id}/editions/${encodeURIComponent(edition.editionName)}`"
                  >
                    {{ edition.editionName }}
                  </router-link>
                  <p class="small faint clamp-2 version-note">{{ edition.completeness || '完整性未著录' }}</p>
                </td>
                <td class="small">
                  <div>{{ edition.makingType }}</div>
                  <div class="faint">{{ makingYearLabel(edition) }}</div>
                </td>
                <td class="small">
                  <template v-if="volumeSummary(edition)">{{ volumeSummary(edition) }}</template>
                  <span v-else class="faint">卷册未著录</span>
                </td>
                <td class="small">
                  <template v-if="responsibilityText(edition)">{{ responsibilityText(edition) }}</template>
                  <span v-else class="faint">未著录</span>
                </td>
                <td class="small">
                  <template v-if="collectionText(edition)">{{ collectionText(edition) }}</template>
                  <span v-else class="faint">暂无收藏</span>
                </td>
                <td>
                  <router-link
                    class="more-link"
                    :to="`/books/${book.id}/editions/${encodeURIComponent(edition.editionName)}`"
                  >
                    查看详情
                  </router-link>
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        <div class="compare-bar card">
          <span class="zone-badge">E</span>
          <span>已选 {{ selected.length }} 个版本</span>
          <span v-if="selectHint" class="compare-bar__hint">{{ selectHint }}</span>
          <span v-else class="faint small">勾选 2—3 个版本后开始对比</span>
          <button class="btn btn--primary compare-bar__btn" type="button" :disabled="selected.length < 2" @click="startCompare">
            开始对比
          </button>
        </div>
      </section>

      <!-- F 著述责任 -->
      <section id="responsibilities" class="section">
        <div class="section-head">
          <h2 class="section-title">著述责任</h2>
        </div>
        <div v-if="!responsibilities.length" class="card empty">暂未著录著述责任</div>
        <div v-else class="card table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th style="width: 150px">人物</th>
                <th style="width: 100px">责任类型</th>
                <th style="width: 100px">核定状态</th>
                <th>依据说明</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in responsibilities" :key="`${item.personId}-${item.role}`">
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

      <!-- G 相关记载 -->
      <section id="records" class="section">
        <div class="section-head">
          <h2 class="section-title">相关记载</h2>
        </div>
        <div v-if="!records.length" class="card empty">暂无相关记载</div>
        <div v-else class="card table-wrap">
          <table class="table table--clickable">
            <thead>
              <tr>
                <th style="width: 84px">著录号</th>
                <th style="width: 70px">类型</th>
                <th>原文摘要</th>
                <th style="width: 92px">校验状态</th>
                <th style="width: 260px">出处（版本 · 卷次 · 页叶）</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="record in records" :key="record.id" @click="router.push(`/records/${record.id}`)">
                <td class="mono">{{ record.id }}</td>
                <td>{{ record.type || '—' }}</td>
                <td>
                  <span v-if="record.content" class="clamp-2">{{ truncate(record.content, 70) }}</span>
                  <span v-else class="faint">原文未转录</span>
                </td>
                <td><StatusBadge :status="record.verifyStatus" /></td>
                <td class="small">{{ sourceText(record) }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>
    </template>

    <teleport to="body">
      <div v-if="coverOpen" class="cover-viewer" @click="coverOpen = false">
        <img :src="coverUrl(book.id)" :alt="`《${book.title}》书影`" />
        <p class="cover-viewer__caption">
          {{ coverInfo(book.id)?.edition }} · {{ coverInfo(book.id)?.source }}
          <span class="cover-viewer__hint">点击任意处或按 Esc 关闭</span>
        </p>
      </div>
    </teleport>
  </div>
</template>

<style scoped>
.detail-head {
  display: grid;
  grid-template-columns: 152px minmax(0, 1fr);
  gap: 22px;
  padding: 20px;
  margin-bottom: 14px;
}

.detail-head__cover {
  min-width: 0;
}

.detail-cover {
  width: 152px;
  aspect-ratio: 3 / 4;
}

.detail-cover img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.detail-cover__empty {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 100%;
  height: 100%;
  color: var(--text-faint);
  font-family: var(--font-kai);
  font-size: 14px;
  letter-spacing: 0.3em;
  writing-mode: vertical-rl;
}

.detail-cover--clickable {
  cursor: zoom-in;
}

.cover-viewer {
  position: fixed;
  inset: 0;
  z-index: 120;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 14px;
  padding: 32px;
  background: rgba(28, 25, 20, 0.88);
  cursor: zoom-out;
  animation: viewerIn 0.2s ease both;
}

.cover-viewer img {
  max-width: min(92vw, 680px);
  max-height: 80vh;
  border: 6px solid var(--card);
  box-shadow: 0 18px 50px rgba(0, 0, 0, 0.42);
  object-fit: contain;
}

.cover-viewer__caption {
  margin: 0;
  font-size: 12px;
  color: var(--footer-text);
  text-align: center;
}

.cover-viewer__hint {
  margin-left: 12px;
  color: var(--footer-muted);
}

@keyframes viewerIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

.detail-head__content {
  min-width: 0;
}

.detail-head__title-row {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.detail-head__title-row h1 {
  font-family: var(--font-brush);
  font-size: 30px;
  letter-spacing: 0.06em;
}

.detail-head__meta {
  display: flex;
  gap: 20px;
  margin-top: 8px;
  font-size: 13px;
  color: var(--text-muted);
  flex-wrap: wrap;
}

.detail-head__aliases {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-top: 8px;
  flex-wrap: wrap;
}

.label {
  font-size: 12px;
  color: var(--text-faint);
  margin-right: 4px;
}

.detail-head__summary {
  margin-top: 14px;
  padding-top: 12px;
  border-top: 1px dashed var(--line);
}

.summary {
  margin: 4px 0 0;
  font-size: 13px;
  line-height: 1.8;
  color: var(--text);
  white-space: pre-wrap;
}

.summary--clamp {
  display: -webkit-box;
  -webkit-line-clamp: 4;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.summary__toggle {
  height: 24px;
  padding: 0;
  margin-top: 4px;
  font-size: 12px;
}

.anchor-nav {
  display: flex;
  gap: 6px;
  padding: 8px 12px;
  margin-bottom: 22px;
  flex-wrap: wrap;
}

.anchor-nav button {
  border: none;
  background: none;
  padding: 4px 10px;
  border-radius: 3px;
  font-size: 13px;
  color: var(--brand-700);
  cursor: pointer;
}

.anchor-nav button:hover {
  background: var(--brand-50);
}

.section {
  scroll-margin-top: 16px;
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

.compare-bar {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-top: 12px;
  padding: 10px 14px;
  font-size: 13px;
  flex-wrap: wrap;
}

.compare-bar__hint {
  color: var(--danger);
  font-size: 12px;
}

.compare-bar__btn {
  margin-left: auto;
}

#editions .table {
  min-width: 1000px;
}

.version-note {
  margin: 4px 0 0;
  line-height: 1.5;
}

.danger-text {
  color: var(--danger);
}

@media (max-width: 720px) {
  .detail-head {
    grid-template-columns: 96px minmax(0, 1fr);
    gap: 14px;
    padding: 16px;
  }

  .detail-cover {
    width: 96px;
  }

  .detail-head__title-row h1 {
    font-size: 21px;
  }
}
</style>