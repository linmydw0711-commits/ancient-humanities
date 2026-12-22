<script setup>
import { computed } from 'vue'

const props = defineProps({
  page: { type: Number, required: true },
  pageSize: { type: Number, default: 10 },
  total: { type: Number, required: true },
})

const emit = defineEmits(['change'])

const totalPages = computed(() => Math.max(1, Math.ceil(props.total / props.pageSize)))

const pages = computed(() => {
  const last = totalPages.value
  const current = props.page
  const result = []
  const push = (value) => {
    if (!result.includes(value)) result.push(value)
  }
  push(1)
  for (let i = current - 1; i <= current + 1; i += 1) {
    if (i > 1 && i < last) push(i)
  }
  if (last > 1) push(last)
  return result.sort((a, b) => a - b)
})

function go(target) {
  if (target < 1 || target > totalPages.value || target === props.page) return
  emit('change', target)
}
</script>

<template>
  <div v-if="totalPages > 1" class="pager">
    <span class="pager__meta">共 {{ total }} 条 · 每页 {{ pageSize }} 条</span>
    <div class="pager__controls">
      <button class="pager__btn" type="button" :disabled="page <= 1" @click="go(page - 1)">上一页</button>
      <template v-for="(item, index) in pages" :key="item">
        <span v-if="index > 0 && item - pages[index - 1] > 1" class="pager__gap">…</span>
        <button
          class="pager__btn"
          :class="{ 'pager__btn--active': item === page }"
          type="button"
          @click="go(item)"
        >
          {{ item }}
        </button>
      </template>
      <button class="pager__btn" type="button" :disabled="page >= totalPages" @click="go(page + 1)">
        下一页
      </button>
    </div>
  </div>
</template>

<style scoped>
.pager {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding: 14px 4px 0;
  flex-wrap: wrap;
}

.pager__meta {
  font-size: 12px;
  color: var(--text-muted);
}

.pager__controls {
  display: flex;
  align-items: center;
  gap: 6px;
  flex-wrap: wrap;
}

.pager__btn {
  min-width: 32px;
  height: 30px;
  padding: 0 10px;
  border: 1px solid var(--line-strong);
  border-radius: 4px;
  background: var(--card);
  font-size: 12px;
  color: var(--text);
  cursor: pointer;
}

.pager__btn:hover:not([disabled]) {
  border-color: var(--brand-600);
  color: var(--brand-600);
}

.pager__btn[disabled] {
  opacity: 0.45;
  cursor: not-allowed;
}

.pager__btn--active {
  background: var(--brand-700);
  border-color: var(--brand-700);
  color: var(--on-cinnabar);
}

.pager__btn--active:hover {
  color: var(--on-cinnabar);
}

.pager__gap {
  color: var(--text-faint);
  font-size: 12px;
  padding: 0 2px;
}
</style>