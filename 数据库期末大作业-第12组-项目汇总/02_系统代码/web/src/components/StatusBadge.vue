<script setup>
import { computed } from 'vue'
import { statusTone } from '../utils/format.js'

const props = defineProps({
  status: { type: String, default: '' },
  label: { type: String, default: '' },
  tone: { type: String, default: '' },
})

const resolvedTone = computed(() => props.tone || statusTone(props.status))
</script>

<template>
  <span class="badge" :class="resolvedTone ? `badge--${resolvedTone}` : ''">
    {{ label || status || '—' }}
  </span>
</template>