<script setup>
defineProps({
  items: { type: Array, default: () => [] },
})
</script>

<template>
  <nav class="breadcrumb" aria-label="面包屑">
    <template v-for="(item, index) in items" :key="index">
      <router-link v-if="item.to" :to="item.to" class="breadcrumb__link">{{ item.label }}</router-link>
      <span v-else class="breadcrumb__current">{{ item.label }}</span>
      <span v-if="index < items.length - 1" class="breadcrumb__sep">/</span>
    </template>
  </nav>
</template>

<style scoped>
.breadcrumb {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: var(--text-muted);
  margin-bottom: 14px;
}

.breadcrumb__link {
  color: var(--text-muted);
}

.breadcrumb__link:hover {
  color: var(--brand-600);
}

.breadcrumb__current {
  color: var(--text);
}

.breadcrumb__sep {
  color: var(--text-faint);
}
</style>