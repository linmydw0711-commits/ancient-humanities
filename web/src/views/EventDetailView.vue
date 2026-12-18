<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Breadcrumb from '../components/Breadcrumb.vue'
import NotFoundPanel from '../components/NotFoundPanel.vue'
import StatusBadge from '../components/StatusBadge.vue'
import { formatPages, formatSource, truncate } from '../utils/format.js'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const notFound = ref(false)
const error = ref('')
const data = ref(null)

const event = computed(() => data.value?.event ?? null)

/** 同一判断直接列出，不同判断收进“辨析记录”，避免与正例混读 */
const sameCorrespondences = computed(() =>
  (data.value?.correspondences ?? []).filter((item) => item.judgment === '同一'),
)
const diffCorrespondences = computed(() =>
  (data.value?.correspondences ?? []).filter((item) => item.judgment !== '同一'),
)
const breadcrumb = computed(() => [
  { label: '首页', to: '/' },
  { label: '事件库', to: '/events' },
  { label: event.value?.name || '历史事件' },
])

/** G 区：同一记载只列一行出处 */
const sourceRows = computed(() => {
  const map = new Map()
  for (const item of data.value?.mentions ?? []) {
    if (!map.has(item.recordId)) map.set(item.recordId, item)
  }
  return [...map.values()]
})

async function load() {
  loading.value = true
  notFound.value = false
  error.value = ''
  try {
    data.value = await api.event(String(route.params.eventName))
  } catch (err) {
    if (err.status === 404) notFound.value = true
    else error.value = err.message
  } finally {
    loading.value = false
  }
}

watch(() => route.params.eventName, load, { immediate: true })
</script>

<template>
  <div class="container page">
    <Breadcrumb :items="breadcrumb" />

    <div v-if="loading" class="card empty">正在加载……</div>
    <NotFoundPanel
      v-else-if="notFound"
      title="未找到该历史事件"
      message="事件名称不存在或已调整，可返回事件库重新选择。"
      back-label="返回事件库"
      back-to="/events"
    />
    <div v-else-if="error" class="card empty">{{ error }}</div>

    <template v-else-if="event">
      <!-- B 事件信息 -->
      <section class="card detail-head">
        <div class="detail-head__title-row">
          <h1>{{ event.name }}</h1>
          <span v-if="event.eventType" class="badge badge--info">{{ event.eventType }}</span>
        </div>
        <div class="detail-head__meta">
          <span>发生时间：{{ event.time || '未详' }}</span>
          <span>发生地点：{{ event.place || '未详' }}</span>
        </div>
        <div class="field">
          <p class="field__label">事件背景</p>
          <p class="field__text">{{ event.background || '未详' }}</p>
        </div>
        <div class="field">
          <p class="field__label">事件内容</p>
          <p class="field__text">{{ event.content || '未详' }}</p>
        </div>
      </section>

      <!-- C 参与人物 -->
      <section class="card block">
        <h2 class="block__title">参与人物（历史人物 · {{ data.participants.length }}）</h2>
        <div v-if="!data.participants.length" class="block__empty">暂无参与人物记录</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th style="width: 100px">人物著录号</th>
                <th>人物</th>
                <th style="width: 100px">朝代</th>
                <th style="width: 120px">参与角色</th>
                <th>参与方式</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.participants" :key="item.personId">
                <td class="mono">{{ item.personId }}</td>
                <td>
                  <router-link class="title-link" :to="`/persons/${item.personId}`">
                    {{ item.personName || '正名未著录' }}
                  </router-link>
                </td>
                <td>{{ item.dynasty || '未详' }}</td>
                <td>{{ item.role || '—' }}</td>
                <td class="small">{{ item.manner || '—' }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <!-- D 事件对应 -->
      <section class="card block">
        <h2 class="block__title">事件对应（文本事件）</h2>
        <div v-if="!data.correspondences.length" class="block__empty">暂无文本事件对应</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th>文本事件</th>
                <th style="width: 110px">对应判断</th>
                <th style="width: 110px">核定状态</th>
                <th>依据摘要</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in sameCorrespondences" :key="item.textualEventName">
                <td>
                  <router-link
                    class="title-link"
                    :to="`/textual-events/${encodeURIComponent(item.textualEventName)}`"
                  >
                    {{ item.display.name }}
                  </router-link>
                  <span v-if="item.display.code" class="badge badge--info code">{{ item.display.code }}</span>
                </td>
                <td><StatusBadge :status="item.judgment" :label="item.judgment" /></td>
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
        <details v-if="diffCorrespondences.length" class="diff-note">
          <summary>辨析记录（{{ diffCorrespondences.length }} 条不同判断）</summary>
          <ul class="diff-note__list">
            <li v-for="item in diffCorrespondences" :key="item.textualEventName">
              <router-link
                class="more-link"
                :to="`/textual-events/${encodeURIComponent(item.textualEventName)}`"
              >
                {{ item.display.name }}
              </router-link>
              <StatusBadge :status="item.judgment" :label="item.judgment" />
              <span v-if="item.basis" class="small faint">{{ truncate(item.basis, 60) }}</span>
            </li>
          </ul>
        </details>
      </section>

      <!-- E 文本事件记述 -->
      <section class="card block">
        <h2 class="block__title">文本事件记述</h2>
        <div v-if="!data.mentions.length" class="block__empty">暂无文本事件记述</div>
        <div v-else class="table-wrap">
          <table class="table table--clickable">
            <thead>
              <tr>
                <th style="width: 90px">著录号</th>
                <th style="width: 120px">文本事件</th>
                <th style="width: 70px">序号</th>
                <th style="width: 90px">记述状态</th>
                <th style="width: 110px">当次事件角色</th>
                <th>时间表达</th>
                <th>地点表达</th>
                <th>背景表达</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.mentions" :key="`${item.recordId}-${item.mentionNo}`" @click="router.push(`/records/${item.recordId}`)">
                <td class="mono">{{ item.recordId }}</td>
                <td class="small">{{ item.display.name }}</td>
                <td>{{ item.mentionNo }}</td>
                <td><StatusBadge :status="item.mentionStatus" /></td>
                <td>{{ item.role || '—' }}</td>
                <td class="small">{{ item.timeExpression || '—' }}</td>
                <td class="small">{{ item.placeExpression || '—' }}</td>
                <td class="small">{{ item.backgroundExpression || '—' }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <!-- F 关涉人物 -->
      <section class="card block">
        <h2 class="block__title">关涉人物（文本人物 · {{ data.relatedPersons.length }}）</h2>
        <div v-if="!data.relatedPersons.length" class="block__empty">暂无人物关涉记录</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th style="width: 90px">著录号</th>
                <th>文本人物</th>
                <th style="width: 150px">对应历史人物</th>
                <th style="width: 120px">人物角色</th>
                <th style="width: 110px">出现序号</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.relatedPersons" :key="`${item.recordId}-${item.occurrenceNo}-${item.textualPersonId}`">
                <td>
                  <router-link class="mono" :to="`/records/${item.recordId}`">{{ item.recordId }}</router-link>
                </td>
                <td>
                  <router-link class="title-link" :to="`/textual-persons/${item.textualPersonId}`">
                    {{ item.textualPersonName || item.textualPersonId }}
                  </router-link>
                </td>
                <td class="small">
                  <router-link
                    v-if="item.historicalPersonId"
                    class="title-link"
                    :to="`/persons/${item.historicalPersonId}`"
                  >
                    {{ item.historicalPersonName }}
                  </router-link>
                  <span v-else class="faint">未建立对应</span>
                </td>
                <td>{{ item.role || '角色未定' }}</td>
                <td>{{ item.occurrenceNo }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <!-- G 相关文献出处 -->
      <section class="card block">
        <h2 class="block__title">相关文献出处</h2>
        <div v-if="!sourceRows.length" class="block__empty">暂未建立出处定位</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th style="width: 90px">记载号</th>
                <th>出处（古籍 · 版本 · 卷次 / 页叶）</th>
                <th style="width: 100px">位置类型</th>
                <th style="width: 90px">操作</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in sourceRows" :key="item.recordId">
                <td class="mono">{{ item.recordId }}</td>
                <td class="small">
                  <template v-if="item.source">{{ formatSource(item.source) }}</template>
                  <span v-else class="faint">暂未建立出处定位</span>
                </td>
                <td>{{ item.source?.positionType || '—' }}</td>
                <td>
                  <router-link
                    v-if="item.source"
                    class="more-link"
                    :to="`/books/${item.source.bookId}/editions/${encodeURIComponent(item.source.editionName)}`"
                  >
                    查看版本
                  </router-link>
                  <span v-else class="faint">—</span>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>
    </template>
  </div>
</template>

<style scoped>
.diff-note {
  margin-top: 12px;
  padding-top: 10px;
  border-top: 1px dashed var(--line);
}

.diff-note summary {
  cursor: pointer;
  color: var(--ink-faint);
  font-size: 13px;
}

.diff-note__list {
  margin: 8px 0 0;
  padding-left: 18px;
  display: grid;
  gap: 6px;
}

.diff-note__list li {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}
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

.detail-head__title-row h1 {
  font-size: 22px;
}

.detail-head__meta {
  display: flex;
  gap: 20px;
  margin-top: 8px;
  font-size: 13px;
  color: var(--text-muted);
  flex-wrap: wrap;
}

.note {
  margin: 8px 0 0;
}

.field {
  margin-top: 14px;
}

.field__label {
  font-size: 12px;
  color: var(--text-muted);
  margin-bottom: 4px;
}

.field__text {
  margin: 0;
  white-space: pre-wrap;
  line-height: 1.85;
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

.mono {
  font-variant-numeric: tabular-nums;
  color: var(--brand-700);
}

.code {
  margin-left: 6px;
}

.danger-text {
  color: var(--danger);
}

.hint {
  margin: -4px 0 8px;
}
</style>