<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Breadcrumb from '../components/Breadcrumb.vue'
import CopyCitation from '../components/CopyCitation.vue'
import NotFoundPanel from '../components/NotFoundPanel.vue'
import StatusBadge from '../components/StatusBadge.vue'
import { recordCitation } from '../utils/citation.js'
import { formatPages } from '../utils/format.js'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const notFound = ref(false)
const error = ref('')
const data = ref(null)

const record = computed(() => data.value?.record ?? null)
const citation = computed(() =>
  recordCitation(record.value, data.value?.editionSources ?? [], data.value?.volumeSources ?? []),
)
const breadcrumb = computed(() => [
  { label: '首页', to: '/' },
  { label: '文献记载库', to: '/records' },
  { label: record.value?.id || '记载详情' },
])

/** 文本事件主键含 TE001 前缀，展示时拆成编号徽标 + 名称 */
function splitTextualEventName(raw) {
  const text = String(raw ?? '')
  const match = text.match(/^(TE\d+)[\s:：·-]*(.*)$/)
  if (!match) return { code: '', name: text }
  return { code: match[1], name: match[2] || text }
}

function pageRange(item) {
  const pages = formatPages(item.pageFrom, item.pageTo)
  return pages === '页叶未著录' ? '未标明' : pages
}

async function load() {
  loading.value = true
  notFound.value = false
  error.value = ''
  try {
    data.value = await api.record(String(route.params.recordId))
  } catch (err) {
    if (err.status === 404) notFound.value = true
    else error.value = err.message
  } finally {
    loading.value = false
  }
}

watch(() => route.params.recordId, load, { immediate: true })
</script>

<template>
  <div class="container page">
    <Breadcrumb :items="breadcrumb" />

    <div v-if="loading" class="card empty">正在加载……</div>
    <NotFoundPanel
      v-else-if="notFound"
      title="未找到该记载"
      message="记载著录号不存在或已调整，可返回文献记载库重新选择。"
      back-label="返回文献记载库"
      back-to="/records"
    />
    <div v-else-if="error" class="card empty">{{ error }}</div>

    <template v-else-if="record">
      <!-- B 头部与原文 -->
      <section class="card detail-head">
        <div class="detail-head__title-row">
          <h1 class="mono-title">{{ record.id }}</h1>
          <span v-if="record.type" class="badge">{{ record.type }}</span>
          <StatusBadge :status="record.verifyStatus" />
          <span v-if="record.verifyStatus === '存在疑误'" class="verify-note">与通行本对校存疑，待复核</span>
          <CopyCitation :text="citation" />
        </div>
        <div class="detail-head__books">
          <span class="label">涉及古籍</span>
          <template v-if="data.booksInvolved.length">
            <router-link
              v-for="book in data.booksInvolved"
              :key="book.bookId"
              class="badge badge--info"
              :to="`/books/${book.bookId}`"
            >
              《{{ book.bookTitle }}》
            </router-link>
          </template>
          <span v-else class="faint">暂未关联古籍</span>
        </div>
        <div class="original">
          <p class="label">原文内容</p>
          <p v-if="record.content" class="original__text">{{ record.content }}</p>
          <p v-else class="faint">
            原文尚未转录。
          </p>
        </div>
      </section>

      <!-- 异常数据警示 -->
      <div v-if="data.warnings.length" class="card alert">
        <p v-for="warning in data.warnings" :key="warning">{{ warning }}</p>
      </div>

      <!-- C 出处定位 -->
      <section class="card block">
        <h2 class="block__title">出处定位</h2>
        <div v-if="!data.editionSources.length && !data.volumeSources.length" class="block__empty">
          暂未建立出处定位
        </div>
        <template v-else>
          <div class="table-wrap">
            <table class="table">
              <thead>
                <tr>
                  <th style="width: 80px">层级</th>
                  <th>古籍 · 版本</th>
                  <th style="width: 110px">卷次</th>
                  <th style="width: 130px">起止页叶</th>
                  <th style="width: 100px">位置类型</th>
                  <th style="width: 90px">操作</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="item in data.volumeSources" :key="`v-${item.bookId}-${item.editionName}-${item.volumeNo}`">
                  <td><span class="badge badge--info">卷册级</span></td>
                  <td class="small">
                    <router-link class="title-link" :to="`/books/${item.bookId}`">《{{ item.bookTitle }}》</router-link>
                    <span> {{ item.editionName }}</span>
                  </td>
                  <td class="small">{{ item.volumeNo }}<span v-if="item.volumeName" class="faint">（{{ item.volumeName }}）</span></td>
                  <td class="small">{{ pageRange(item) }}</td>
                  <td>{{ item.positionType || '—' }}</td>
                  <td>
                    <router-link
                      class="more-link"
                      :to="`/books/${item.bookId}/editions/${encodeURIComponent(item.editionName)}`"
                    >
                      查看版本
                    </router-link>
                  </td>
                </tr>
                <tr v-for="item in data.editionSources" :key="`e-${item.bookId}-${item.editionName}`">
                  <td><span class="badge">版本级</span></td>
                  <td class="small">
                    <router-link class="title-link" :to="`/books/${item.bookId}`">《{{ item.bookTitle }}》</router-link>
                    <span> {{ item.editionName }}</span>
                  </td>
                  <td class="faint">—</td>
                  <td class="small">{{ pageRange(item) }}</td>
                  <td>{{ item.positionType || '—' }}</td>
                  <td>
                    <router-link
                      class="more-link"
                      :to="`/books/${item.bookId}/editions/${encodeURIComponent(item.editionName)}`"
                    >
                      查看版本
                    </router-link>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
          <p v-if="!data.editionSources.length" class="small faint hint">暂无版本级出处</p>
        </template>
      </section>

      <!-- D 文本人物出现 -->
      <section class="card block">
        <h2 class="block__title">文本人物出现</h2>
        <div v-if="!data.occurrences.length" class="block__empty">本记载未登记人物出现</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th style="width: 80px">出现序号</th>
                <th>文本人物</th>
                <th style="width: 90px">当次称谓</th>
                <th style="width: 110px">当次角色</th>
                <th>文本位置说明</th>
                <th style="width: 220px">对应历史人物</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.occurrences" :key="`${item.occurrenceNo}-${item.textualPersonId}`">
                <td>{{ item.occurrenceNo }}</td>
                <td>
                  <router-link class="title-link" :to="`/textual-persons/${item.textualPersonId}`">
                    {{ item.textualPersonName }}
                  </router-link>
                  <div class="small faint">{{ item.textualPersonId }} · {{ item.category || '未分类' }}</div>
                </td>
                <td>{{ item.appellation || '—' }}</td>
                <td>{{ item.role || '—' }}</td>
                <td class="small">{{ item.positionNote || '—' }}</td>
                <td class="small">
                  <template v-if="item.correspondences.length">
                    <div v-for="corr in item.correspondences" :key="corr.personId" class="corr-line">
                      <router-link class="more-link" :to="`/persons/${corr.personId}`">
                        {{ corr.personName }}
                      </router-link>
                      <StatusBadge :status="corr.judgment" :label="corr.judgment" />
                      <StatusBadge :status="corr.status" />
                    </div>
                  </template>
                  <span v-else class="faint">暂无对应</span>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <!-- E 事件记述与关涉人物 -->
      <section class="card block">
        <h2 class="block__title">事件记述与关涉人物</h2>
        <div v-if="!data.mentions.length" class="block__empty">本记载未登记事件记述</div>
        <div v-else class="mention-list">
          <article v-for="item in data.mentions" :key="`${item.textualEventName}-${item.mentionNo}`" class="mention">
            <header class="mention__head">
              <span class="mention__title">
                <span v-if="splitTextualEventName(item.textualEventName).code" class="badge badge--info">
                  {{ splitTextualEventName(item.textualEventName).code }}
                </span>
                <router-link
                  class="title-link"
                  :to="`/textual-events/${encodeURIComponent(item.textualEventName)}`"
                >
                  {{ splitTextualEventName(item.textualEventName).name }}
                </router-link>
              </span>
              <span class="faint small">记述序号 {{ item.mentionNo }}</span>
              <StatusBadge :status="item.mentionStatus" />
              <span v-if="item.eventType" class="badge">{{ item.eventType }}</span>
            </header>

            <dl class="mention__expressions">
              <div><dt>当次事件角色</dt><dd>{{ item.role || '—' }}</dd></div>
              <div><dt>时间表达</dt><dd>{{ item.timeExpression || '—' }}</dd></div>
              <div><dt>地点表达</dt><dd>{{ item.placeExpression || '—' }}</dd></div>
              <div><dt>背景表达</dt><dd>{{ item.backgroundExpression || '—' }}</dd></div>
            </dl>

            <div class="mention__persons">
              <span class="label">关涉人物</span>
              <template v-if="item.relatedPersons.length">
                <span v-for="person in item.relatedPersons" :key="`${person.occurrenceNo}-${person.textualPersonId}`" class="person-chip">
                  <router-link :to="`/textual-persons/${person.textualPersonId}`">
                    {{ person.textualPersonName || person.textualPersonId }}
                  </router-link>
                  <span class="faint small">（出现 {{ person.occurrenceNo }} · {{ person.role || '角色未定' }}）</span>
                </span>
              </template>
              <span v-else class="faint">暂无</span>
            </div>
          </article>
        </div>
      </section>

      <!-- F 研究者解读 -->
      <section id="interpretations" class="card block">
        <h2 class="block__title">研究者解读</h2>
        <div v-if="!data.interpretations.length" class="block__empty">暂无研究解读</div>
        <div v-else class="interpretation-list">
          <article v-for="item in data.interpretations" :key="item.interpretationNo" class="interpretation">
            <header class="interpretation__head">
              <span class="badge">解读 {{ item.interpretationNo }}</span>
              <span class="interpretation__researcher">{{ item.researcher || '研究者未著录' }}</span>
              <span class="interpretation__source">
                <template v-if="item.publication">
                出处：{{ item.publication }}
                <template v-if="item.publishYear">，{{ item.publishYear }}</template>
              </template>
              <template v-else>本站考订</template>
              </span>
              <StatusBadge :status="item.verifyStatus" />
            </header>
            <p class="interpretation__text">{{ item.content }}</p>
          </article>
        </div>
      </section>

      <!-- G 关联跳转 -->
      <nav class="card jump">
        <span class="label">关联跳转</span>
        <router-link
          v-for="book in data.booksInvolved"
          :key="`jump-${book.bookId}`"
          class="btn btn--ghost"
          :to="`/books/${book.bookId}`"
        >
          查看《{{ book.bookTitle }}》
        </router-link>
        <router-link class="btn btn--ghost" to="/records">返回文献记载库</router-link>
      </nav>
    </template>
  </div>
</template>

<style scoped>
.detail-head {
  padding: 18px 20px;
  margin-bottom: 16px;
}

.detail-head__title-row {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.mono-title {
  font-size: 22px;
  font-variant-numeric: tabular-nums;
  color: var(--brand-900);
}

.detail-head__books {
  display: flex;
  align-items: center;
  gap: 6px;
  flex-wrap: wrap;
  margin-top: 10px;
}

.original {
  margin-top: 14px;
  padding: 14px 16px;
  background: var(--paper-2);
  border: 1px solid var(--line);
  border-radius: var(--radius);
}

.original__text {
  margin: 6px 0 0;
  white-space: pre-wrap;
  line-height: 1.9;
  font-size: 14px;
}

.alert {
  padding: 12px 16px;
  margin-bottom: 16px;
  background: var(--warn-bg);
  border-color: var(--warn);
  color: var(--warn);
  font-size: 13px;
}

.alert p {
  margin: 0;
}

.block {
  padding: 16px 18px;
  margin-bottom: 16px;
}

.block__title {
  font-size: 16px;
  margin-bottom: 10px;
}

.block__empty {
  padding: 14px 0;
  color: var(--text-muted);
  font-size: 13px;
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

.corr-line {
  display: flex;
  align-items: center;
  gap: 6px;
  flex-wrap: wrap;
}

.corr-line + .corr-line {
  margin-top: 4px;
}

.mention-list {
  display: grid;
  gap: 12px;
}

.mention {
  padding: 12px 14px;
  border: 1px solid var(--line);
  border-radius: var(--radius);
  background: var(--paper-2);
}

.mention__head {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.mention__title {
  display: inline-flex;
  align-items: center;
  gap: 6px;
}

.mention__expressions {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 8px 16px;
  margin: 10px 0 0;
}

.mention__expressions dt {
  font-size: 12px;
  color: var(--text-muted);
}

.mention__expressions dd {
  margin: 2px 0 0;
  font-size: 13px;
}

.mention__persons {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
  margin-top: 10px;
  padding-top: 10px;
  border-top: 1px dashed var(--line);
}

.person-chip {
  display: inline-flex;
  align-items: center;
  gap: 4px;
}

.person-chip a {
  color: var(--brand-600);
}

.interpretation-list {
  display: grid;
  gap: 12px;
}

.interpretation {
  padding: 12px 14px;
  border: 1px solid var(--line);
  border-radius: var(--radius);
  background: var(--paper-2);
}

.interpretation__head {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.interpretation__researcher {
  font-weight: 600;
}

.interpretation__source {
  font-size: 12px;
  color: var(--text-muted);
}

.interpretation__text {
  margin: 8px 0 0;
  white-space: pre-wrap;
  line-height: 1.8;
}

.label {
  font-size: 12px;
  color: var(--text-muted);
}

.hint {
  margin: -4px 0 8px;
}

.jump {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 12px 16px;
  flex-wrap: wrap;
}

@media (max-width: 760px) {
  .mention__expressions {
    grid-template-columns: minmax(0, 1fr);
  }
}
</style>