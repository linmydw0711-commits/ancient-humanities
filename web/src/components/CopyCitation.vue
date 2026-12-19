<script setup>
import { onBeforeUnmount, ref } from 'vue'
import { copyText } from '../utils/citation.js'

const props = defineProps({
  text: { type: String, default: '' },
})

const state = ref('idle') // idle | done | fail
let timer = null

async function copy() {
  if (!props.text) return
  const ok = await copyText(props.text)
  state.value = ok ? 'done' : 'fail'
  clearTimeout(timer)
  timer = setTimeout(() => {
    state.value = 'idle'
  }, 2000)
}

onBeforeUnmount(() => clearTimeout(timer))
</script>

<template>
  <button
    class="btn btn--ghost copy-citation"
    type="button"
    :disabled="!text"
    :aria-label="state === 'done' ? '引用已复制' : '复制 GB/T 7714 格式引用'"
    @click="copy"
  >
    {{ state === 'done' ? '已复制' : state === 'fail' ? '复制失败' : '复制引用' }}
  </button>
</template>

<style scoped>
.copy-citation {
  padding: 4px 10px;
  font-size: 12px;
  letter-spacing: 0.04em;
  color: var(--text-muted);
  border-color: var(--line);
}

.copy-citation:hover:not([disabled]) {
  color: var(--brand-700);
  border-color: var(--brand-500);
}
</style>