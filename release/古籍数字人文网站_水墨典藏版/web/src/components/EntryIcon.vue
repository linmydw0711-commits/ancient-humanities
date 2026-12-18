<script setup>
defineProps({ name: { type: String, default: 'book' } })
</script>

<template>
  <svg
    class="entry-icon"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    stroke-width="1.45"
    stroke-linecap="round"
    stroke-linejoin="round"
    aria-hidden="true"
  >
    <!-- 线装书 -->
    <template v-if="name === 'book'">
      <path d="M7 4h10.5A1.5 1.5 0 0 1 19 5.5v13a1.5 1.5 0 0 1-1.5 1.5H7z" />
      <path d="M7 4v16" />
      <path d="M4.8 7.6H7M4.8 12H7M4.8 16.4H7" />
      <path d="M10.4 8.2h4.6M10.4 11.2h4.6" />
    </template>

    <!-- 人物 -->
    <template v-else-if="name === 'person'">
      <circle cx="12" cy="8.2" r="2.7" />
      <path d="M5.6 19.4c0-3.6 2.9-5.7 6.4-5.7s6.4 2.1 6.4 5.7" />
      <path d="M9.3 5.6h5.4" />
    </template>

    <!-- 历史事件：旗 -->
    <template v-else-if="name === 'event'">
      <path d="M7 4v16" />
      <path d="M7 5.2h10.6l-2.4 3.3 2.4 3.3H7z" />
      <path d="M4.6 20h5" />
    </template>

    <!-- 文献记载：竹简 -->
    <template v-else>
      <path d="M7.2 4.6v14.8M12 4.6v14.8M16.8 4.6v14.8" />
      <path d="M4.8 8.4h14.4M4.8 15.6h14.4" />
    </template>
  </svg>
</template>

<style scoped>
.entry-icon {
  width: 22px;
  height: 22px;
  display: block;
}
</style>