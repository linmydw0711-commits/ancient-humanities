<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from '../api.js'
import Breadcrumb from '../components/Breadcrumb.vue'
import CopyCitation from '../components/CopyCitation.vue'
import NotFoundPanel from '../components/NotFoundPanel.vue'
import StatusBadge from '../components/StatusBadge.vue'
import { personCitation } from '../utils/citation.js'
import { formatSource, truncate } from '../utils/format.js'
import { portraitUrl } from '../utils/portraits.js'

const route = useRoute()
const router = useRouter()

const loading = ref(true)
const notFound = ref(false)
const error = ref('')
const data = ref(null)
const showPending = ref(false)

const person = computed(() => data.value?.person ?? null)
const citation = computed(() => personCitation(person.value))
const breadcrumb = computed(() => [
  { label: '首页', to: '/' },
  { label: '人物库', to: '/persons' },
  { label: person.value?.name || person.value?.id || '历史人物' },
])

const aliasGroups = computed(() => {
  const groups = [
    { type: '字', items: [] },
    { type: '号', items: [] },
    { type: '别名', items: [] },
    { type: '异体字', items: [] },
    { type: '室名', items: [] },
    { type: '谥号', items: [] },
    { type: '其他', items: [] },
  ]
  // 同一名号可能被登记为多个类型，只保留首次出现的分组，避免重复展示
  const seen = new Set()
  for (const alias of data.value?.aliases ?? []) {
    const name = alias.name
    if (!name || seen.has(name)) continue
    seen.add(name)
    const group = groups.find((item) => item.type === alias.type) ?? groups[groups.length - 1]
    group.items.push(name)
  }
  return groups.filter((group) => group.items.length)
})

const confirmedOccurrences = computed(() => data.value?.occurrences ?? [])
const pendingOccurrences = computed(() => data.value?.pendingOccurrences ?? [])

/** 有任一区块有内容时，空区块整块隐藏 */
const hasDetail = computed(() => {
  const current = data.value
  if (!current) return false
  return Boolean(
    aliasGroups.value.length ||
      current.authorship?.length ||
      current.editionResponsibilities?.length ||
      current.events?.length ||
      current.correspondences?.length ||
      confirmedOccurrences.value.length ||
      pendingOccurrences.value.length,
  )
})

async function load() {
  loading.value = true
  notFound.value = false
  error.value = ''
  try {
    data.value = await api.person(String(route.params.personId))
  } catch (err) {
    if (err.status === 404) notFound.value = true
    else error.value = err.message
  } finally {
    loading.value = false
  }
}

watch(() => route.params.personId, load, { immediate: true })
</script>

<template>
  <div class="container page">
    <Breadcrumb :items="breadcrumb" />

    <div v-if="loading" class="card empty">正在加载……</div>
    <NotFoundPanel
      v-else-if="notFound"
      title="未找到该人物"
      message="人物著录号不存在，可返回人物库重新检索。"
      back-label="返回人物库"
      back-to="/persons"
    />
    <div v-else-if="error" class="card empty">{{ error }}</div>

    <template v-else-if="person">
      <!-- B 人物信息 -->
      <section class="card detail-head person-head">
        <div v-if="portraitUrl(person.id)" class="person-head__portrait">
          <img :src="portraitUrl(person.id)" :alt="`${person.name} 画像`" />
          <span class="person-head__credit">图像：维基共享资源</span>
        </div>
        <div class="person-head__main">
          <div class="detail-head__title-row">
            <h1>{{ person.name || person.id }}</h1>
            <span class="badge badge--info">{{ person.id }}</span>
            <span v-if="person.identity" class="badge">{{ person.identity }}</span>
            <CopyCitation :text="citation" />
          </div>
          <div class="detail-head__meta">
            <span>朝代：{{ person.dynasty || '未详' }}</span>
            <span>生卒年代：{{ person.birthDeath || '未详' }}</span>
            <span>籍贯：{{ person.hometown || '未详' }}</span>
          </div>
          <div class="detail-head__meta">
            <span>名号 {{ aliasGroups.length }}</span>
            <span>著述责任 {{ data.authorship.length }}</span>
            <span>版本责任 {{ data.editionResponsibilities.length }}</span>
            <span>参与事件 {{ data.events.length }}</span>
            <span>人物对应 {{ data.correspondences.length }}</span>
            <span>文献记载 {{ confirmedOccurrences.length + pendingOccurrences.length }}</span>
          </div>
        </div>
      </section>

      <div v-if="!hasDetail" class="card empty">该人物暂无更多著录信息</div>

      <!-- C 名号 -->
      <section v-if="aliasGroups.length" class="card block">
        <h2 class="block__title">名号</h2>
        <div v-if="!aliasGroups.length" class="block__empty">暂无名号记录</div>
        <div v-else class="alias-groups">
          <div v-for="group in aliasGroups" :key="group.type" class="alias-group">
            <span class="alias-group__type">{{ group.type }}</span>
            <span v-for="name in group.items" :key="name" class="badge badge--info">{{ name }}</span>
          </div>
        </div>
      </section>

      <!-- D 著述责任 -->
      <section v-if="data.authorship.length" class="card block">
        <h2 class="block__title">著述责任</h2>
        <div v-if="!data.authorship.length" class="block__empty">暂未著录著述责任</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th>古籍</th>
                <th style="width: 100px">责任类型</th>
                <th style="width: 100px">核定状态</th>
                <th>依据说明</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.authorship" :key="`${item.bookId}-${item.role}`">
                <td>
                  <router-link class="title-link" :to="`/books/${item.bookId}`">《{{ item.bookTitle }}》</router-link>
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

      <!-- E 版本责任 -->
      <section v-if="data.editionResponsibilities.length" class="card block">
        <h2 class="block__title">版本责任</h2>
        <div v-if="!data.editionResponsibilities.length" class="block__empty">暂无版本责任记录</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th>古籍 · 版本</th>
                <th style="width: 100px">责任类型</th>
                <th style="width: 100px">核定状态</th>
                <th>依据说明</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.editionResponsibilities" :key="`${item.bookId}-${item.editionName}-${item.role}`">
                <td>
                  <router-link
                    class="title-link"
                    :to="`/books/${item.bookId}/editions/${encodeURIComponent(item.editionName)}`"
                  >
                    《{{ item.bookTitle }}》{{ item.editionName }}
                  </router-link>
                </td>
                <td>{{ item.role }}</td>
                <td><StatusBadge :status="item.status" /></td>
                <td class="small">{{ item.basis ? truncate(item.basis, 70) : '—' }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <!-- F 参与历史事件 -->
      <section v-if="data.events.length" class="card block">
        <h2 class="block__title">参与历史事件</h2>
        <div v-if="!data.events.length" class="block__empty">暂无参与事件</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th>事件名称</th>
                <th style="width: 110px">事件类型</th>
                <th style="width: 110px">参与角色</th>
                <th>参与方式</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.events" :key="item.eventName">
                <td>
                  <router-link class="title-link" :to="`/events/${encodeURIComponent(item.eventName)}`">
                    {{ item.eventName }}
                  </router-link>
                </td>
                <td>{{ item.eventType || '未详' }}</td>
                <td>{{ item.role || '—' }}</td>
                <td class="small">{{ item.manner || '—' }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <!-- G 人物对应 -->
      <section v-if="data.correspondences.length" class="card block">
        <h2 class="block__title">人物对应（与文本人物）</h2>
        <div v-if="!data.correspondences.length" class="block__empty">暂无考证对应关系</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th>文本人物</th>
                <th style="width: 110px">对应判断</th>
                <th style="width: 110px">核定状态</th>
                <th>依据摘要</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.correspondences" :key="item.textualPersonId">
                <td>
                  <router-link class="title-link" :to="`/textual-persons/${item.textualPersonId}`">
                    {{ item.textualPersonName }}
                  </router-link>
                  <span class="small faint">{{ item.textualPersonId }}</span>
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

      <!-- H 相关文献记载 -->
      <section v-if="confirmedOccurrences.length || pendingOccurrences.length" class="card block">
        <h2 class="block__title">相关文献记载</h2>
        <div v-if="!confirmedOccurrences.length" class="block__empty">暂无已确认的文献记载</div>
        <div v-else class="table-wrap">
          <table class="table table--clickable">
            <thead>
              <tr>
                <th style="width: 84px">著录号</th>
                <th style="width: 110px">当次称谓</th>
                <th style="width: 90px">当次角色</th>
                <th>原文摘要</th>
                <th style="width: 240px">出处</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in confirmedOccurrences" :key="`${item.recordId}-${item.occurrenceNo}`" @click="router.push(`/records/${item.recordId}`)">
                <td class="mono">{{ item.recordId }}</td>
                <td>{{ item.appellation || '—' }}</td>
                <td>{{ item.role || '—' }}</td>
                <td>
                  <span v-if="item.content" class="clamp-2">{{ truncate(item.content, 60) }}</span>
                  <span v-else class="faint">原文未转录</span>
                </td>
                <td class="small">
                  {{ formatSource(item.source) }}
                  <span v-if="item.sourceCount > 1" class="faint">等 {{ item.sourceCount }} 处</span>
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        <div v-if="pendingOccurrences.length" class="pending">
          <button class="btn btn--ghost" type="button" @click="showPending = !showPending">
            {{ showPending ? '收起' : '展开' }}待核验关联（{{ pendingOccurrences.length }} 条）
          </button>
          <div v-if="showPending" class="pending__body">
            <ul>
              <li v-for="item in pendingOccurrences" :key="`${item.recordId}-${item.occurrenceNo}`">
                <router-link class="more-link" :to="`/records/${item.recordId}`">{{ item.recordId }}</router-link>
                · {{ item.textualPersonName }} · {{ item.appellation || '称谓未载' }} · {{ formatSource(item.source) }}
              </li>
            </ul>
          </div>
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

.detail-head__meta {
  display: flex;
  gap: 20px;
  margin-top: 8px;
  font-size: 13px;
  color: var(--text-muted);
  flex-wrap: wrap;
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

.alias-groups {
  display: grid;
  gap: 8px;
}

.alias-group {
  display: flex;
  align-items: center;
  gap: 6px;
  flex-wrap: wrap;
}

.alias-group__type {
  min-width: 40px;
  font-size: 12px;
  color: var(--text-muted);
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

.hint {
  margin: -4px 0 8px;
}

.pending {
  margin-top: 12px;
  padding-top: 12px;
  border-top: 1px dashed var(--line);
}

.pending__body ul {
  margin: 8px 0 0;
  padding-left: 18px;
  font-size: 13px;
  display: grid;
  gap: 4px;
}

/* 人物头像 */
.person-head {
  display: flex;
  gap: 22px;
  align-items: flex-start;
}

.person-head__portrait {
  flex: 0 0 148px;
  text-align: center;
}

.person-head__portrait img {
  width: 148px;
  max-height: 196px;
  object-fit: contain;
  padding: 6px;
  background: var(--card);
  border: 1px solid var(--line);
}

.person-head__credit {
  display: block;
  margin-top: 6px;
  font-size: 10.5px;
  color: var(--text-faint);
}

.person-head__main {
  flex: 1 1 auto;
  min-width: 0;
}

@media (max-width: 640px) {
  .person-head {
    flex-direction: column;
  }

  .person-head__portrait {
    flex: 0 0 auto;
  }
}
</style>