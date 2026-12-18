<script setup>
defineProps({
  title: { type: String, default: '未找到相应记录' },
  message: { type: String, default: '该记录可能已被移除，或访问地址有误。' },
  backLabel: { type: String, default: '返回列表' },
  backTo: { type: [String, Object], default: '/books' },
})
</script>

<template>
  <div class="card empty">
    <p class="empty__title">{{ title }}</p>
    <p>{{ message }}</p>
    <div class="actions">
      <router-link class="btn" :to="backTo">{{ backLabel }}</router-link>
      <router-link class="btn btn--ghost" to="/search">前往检索</router-link>
    </div>
  </div>
</template>

<style scoped>
.actions {
  display: flex;
  gap: 10px;
  justify-content: center;
  margin-top: 14px;
}
</style>