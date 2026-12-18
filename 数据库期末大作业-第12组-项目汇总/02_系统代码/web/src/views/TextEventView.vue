<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Breadcrumb from '../components/Breadcrumb.vue'
import NotFoundPanel from '../components/NotFoundPanel.vue'
import StatusBadge from '../components/StatusBadge.vue'
import { formatSource, truncate } from '../utils/format.js'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const notFound = ref(false)
const error = ref('')
const data = ref(null)

const event = computed(() => data.value?.event ?? null)
const breadcrumb = computed(() => [
  { label: '首页', to: '/' },
  { label: '事件库', to: '/events' },
  { label: event.value?.display?.name || '文本事件' },
])

async function load() {
  loading.value = true
  notFound.value = false
  error.value = ''
  try {
    data.value = await api.textualEvent(String(route.params.textualEventName))
  } catch (err) {
    if (err.status === 404) notFound.value = true
    else error.value = err.message
  } finally {
    loading.value = false
  }
}

watch(() => route.params.textualEventName, load, { immediate: true })
</script>

<template>
  <div class="container page">
    <Breadcrumb :items="breadcrumb" />

    <div v-if="loading" class="card empty">正在加载……</div>
    <NotFoundPanel
      v-else-if="notFound"
      title="未找到该文本事件"
      message="文本事件名称不存在或已调整，可返回事件库重新选择。"
      back-label="返回事件库"
      back-to="/events"
    />
    <div v-else-if="error" class="card empty">{{ error }}</div>

    <template v-else-if="event">
      <!-- B 头部 -->
      <section class="card detail-head">
        <div class="detail-head__title-row">
          <span v-if="event.display.code" class="badge badge--info">{{ event.display.code }}</span>
          <h1>{{ event.display.name }}</h1>
          <span v-if="event.eventType" class="badge">{{ event.eventType }}</span>
          <span v-else class="badge">未分类</span>
        </div>
      </section>

      <!-- C 事件记述 -->
      <section class="section">
        <div class="section-head">
          <h2 class="section-title">事件记述<span class="count">{{ data.mentions.length }} 条</span></h2>
        </div>
        <div v-if="!data.mentions.length" class="card empty">暂无事件记述</div>
        <div v-else class="mention-list">
          <article v-for="item in data.mentions" :key="`${item.recordId}-${item.mentionNo}`" class="card mention">
            <header class="mention__head">
              <router-link class="mono" :to="`/records/${item.recordId}`">{{ item.recordId }}</router-link>
              <span class="faint small">记述序号 {{ item.mentionNo }}</span>
              <StatusBadge :status="item.mentionStatus" />
              <span class="faint small">当次事件角色：{{ item.role || '—' }}</span>
            </header>

            <div class="mention__expressions">
              <div>
                <span class="label">时间表达</span>
                <p>{{ item.timeExpression || '—' }}</p>
              </div>
              <div>
                <span class="label">地点表达</span>
                <p>{{ item.placeExpression || '—' }}</p>
              </div>
              <div>
                <span class="label">背景表达</span>
                <p>{{ item.backgroundExpression || '—' }}</p>
              </div>
            </div>

            <div class="mention__body">
              <p class="label">原文摘要</p>
              <p v-if="item.content" class="clamp-3">{{ truncate(item.content, 180) }}</p>
              <p v-else class="faint">原文尚未转录</p>
            </div>

            <footer class="mention__foot">
              <span class="small muted">
                出处：{{ item.source ? formatSource(item.source) : '暂未建立出处定位' }}
                <template v-if="item.source?.positionType"> · {{ item.source.positionType }}</template>
                <template v-if="item.sourceCount > 1">（等 {{ item.sourceCount }} 处）</template>
              </span>
              <span class="mention__actions">
                <router-link class="more-link" :to="`/records/${item.recordId}`">查看记载</router-link>
                <router-link
                  v-if="item.source"
                  class="more-link"
                  :to="`/books/${item.source.bookId}/editions/${encodeURIComponent(item.source.editionName)}`"
                >
                  查看版本
                </router-link>
              </span>
            </footer>
          </article>
        </div>
      </section>

      <!-- D 对应历史事件 -->
      <section class="card block">
        <h2 class="block__title">对应历史事件</h2>
        <div v-if="!data.correspondences.length" class="block__empty">暂无历史事件对应</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th>历史事件</th>
                <th style="width: 110px">对应判断</th>
                <th style="width: 110px">核定状态</th>
                <th>依据摘要</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.correspondences" :key="item.eventName">
                <td>
                  <router-link class="title-link" :to="`/events/${encodeURIComponent(item.eventName)}`">
                    {{ item.eventName }}
                  </router-link>
                  <span v-if="item.eventType" class="badge code">{{ item.eventType }}</span>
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
      </section>

      <!-- E 关涉人物 -->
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

.detail-head__title-row h1 {
  font-size: 22px;
}

.note {
  margin: 8px 0 0;
}

.mention-list {
  display: grid;
  gap: 12px;
}

.mention {
  padding: 16px 18px;
}

.mention__head {
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
  padding-bottom: 10px;
  border-bottom: 1px dashed var(--line);
}

.mention__expressions {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 12px;
  margin-top: 12px;
}

.mention__expressions p {
  margin: 2px 0 0;
  font-size: 13px;
}

.mention__body {
  margin-top: 12px;
}

.mention__body p {
  margin: 2px 0 0;
}

.mention__foot {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
  margin-top: 12px;
  padding-top: 10px;
  border-top: 1px dashed var(--line);
}

.mention__actions {
  display: flex;
  gap: 12px;
}

.label {
  font-size: 12px;
  color: var(--text-muted);
}

.clamp-3 {
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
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
  font-weight: 600;
}

.code {
  margin-left: 6px;
}

.danger-text {
  color: var(--danger);
}

@media (max-width: 760px) {
  .mention__expressions {
    grid-template-columns: minmax(0, 1fr);
  }
}
</style>