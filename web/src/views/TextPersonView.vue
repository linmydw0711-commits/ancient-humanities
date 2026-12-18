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

const person = computed(() => data.value?.person ?? null)
const breadcrumb = computed(() => [
  { label: '首页', to: '/' },
  { label: '人物库', to: '/persons?tab=textual' },
  { label: `${person.value?.name || ''}${person.value?.id ? `（${person.value.id}）` : ''}` },
])

async function load() {
  loading.value = true
  notFound.value = false
  error.value = ''
  try {
    data.value = await api.textualPerson(String(route.params.textualPersonId))
  } catch (err) {
    if (err.status === 404) notFound.value = true
    else error.value = err.message
  } finally {
    loading.value = false
  }
}

watch(() => route.params.textualPersonId, load, { immediate: true })
</script>

<template>
  <div class="container page">
    <Breadcrumb :items="breadcrumb" />

    <div v-if="loading" class="card empty">正在加载……</div>
    <NotFoundPanel
      v-else-if="notFound"
      title="未找到该文本人物"
      message="文本人物著录号不存在，可返回人物库重新检索。"
      back-label="返回人物库"
      back-to="/persons?tab=textual"
    />
    <div v-else-if="error" class="card empty">{{ error }}</div>

    <template v-else-if="person">
      <!-- B 头部 -->
      <section class="card detail-head">
        <div class="detail-head__title-row">
          <span class="badge badge--info">{{ person.id }}</span>
          <h1>{{ person.name }}</h1>
          <span v-if="person.category" class="badge">{{ person.category }}</span>
        </div>
        <div class="detail-head__meta">
          <span>身份描述：{{ person.identityDesc || '未著录' }}</span>
          <span>朝代描述：{{ person.dynastyDesc || '未著录' }}</span>
        </div>
      </section>

      <!-- C 对应历史人物 -->
      <section class="card block">
        <h2 class="block__title">对应历史人物</h2>
        <div v-if="!data.correspondences.length" class="block__empty">暂无对应关系</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th style="width: 180px">历史人物</th>
                <th style="width: 110px">对应判断</th>
                <th style="width: 110px">核定状态</th>
                <th>依据摘要</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.correspondences" :key="item.personId">
                <td>
                  <router-link class="title-link" :to="`/persons/${item.personId}`">
                    {{ item.personName }}
                  </router-link>
                  <span class="small faint">{{ item.personId }}</span>
                </td>
                <td><StatusBadge :status="item.judgment" :label="item.judgment" /></td>
                <td><StatusBadge :status="item.status" /></td>
                <td class="small">
                  <template v-if="item.basis">{{ truncate(item.basis, 80) }}</template>
                  <span v-else-if="item.status === '已确认'" class="danger-text">依据缺失（待补）</span>
                  <span v-else class="faint">—</span>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <!-- D 人物出现 -->
      <section class="card block">
        <h2 class="block__title">人物出现</h2>
        <div v-if="!data.occurrences.length" class="block__empty">暂无人物出现记录</div>
        <div v-else class="table-wrap">
          <table class="table table--clickable">
            <thead>
              <tr>
                <th style="width: 84px">记载号</th>
                <th style="width: 76px">出现序号</th>
                <th style="width: 100px">当次称谓</th>
                <th style="width: 96px">当次角色</th>
                <th>原文（节录）</th>
                <th style="width: 140px">文本位置</th>
                <th style="width: 92px">校验状态</th>
                <th style="width: 210px">出处摘要</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.occurrences" :key="`${item.recordId}-${item.occurrenceNo}`" @click="router.push(`/records/${item.recordId}`)">
                <td class="mono">{{ item.recordId }}</td>
                <td>{{ item.occurrenceNo }}</td>
                <td>{{ item.appellation || '—' }}</td>
                <td>{{ item.role || '—' }}</td>
                <td class="small">
                  <span v-if="item.content" class="clamp-2">{{ truncate(item.content, 90) }}</span>
                  <span v-else class="faint">原文未转录</span>
                </td>
                <td class="small">{{ item.positionNote || '—' }}</td>
                <td><StatusBadge :status="item.verifyStatus" /></td>
                <td class="small">
                  <template v-if="item.source">{{ formatSource(item.source) }}</template>
                  <span v-else class="faint">暂未建立出处定位</span>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <!-- E 关涉事件 -->
      <section class="card block">
        <h2 class="block__title">关涉事件</h2>
        <div v-if="!data.relatedEvents.length" class="block__empty">暂无事件关涉记录</div>
        <div v-else class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th>文本事件</th>
                <th style="width: 110px">人物角色</th>
                <th style="width: 96px">记载号</th>
                <th style="width: 84px">出现序号</th>
                <th style="width: 70px">操作</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="item in data.relatedEvents" :key="`${item.textualEventName}-${item.recordId}-${item.occurrenceNo}`">
                <td>
                  <router-link
                    class="title-link"
                    :to="`/textual-events/${encodeURIComponent(item.textualEventName)}`"
                  >
                    {{ item.textualEventName }}
                  </router-link>
                </td>
                <td>{{ item.role || '角色未定' }}</td>
                <td><router-link class="more-link" :to="`/records/${item.recordId}`">{{ item.recordId }}</router-link></td>
                <td>{{ item.occurrenceNo }}</td>
                <td>
                  <router-link class="more-link" :to="`/records/${item.recordId}`">查看</router-link>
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
  margin: 8px 0 4px;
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
</style>