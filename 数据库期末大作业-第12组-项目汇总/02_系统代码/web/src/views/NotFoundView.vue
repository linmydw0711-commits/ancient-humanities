<script setup>
import { useRoute } from 'vue-router'
import NotFoundPanel from '../components/NotFoundPanel.vue'

const route = useRoute()
</script>

<template>
  <div class="container page">
    <NotFoundPanel
      title="页面未找到"
      :message="`访问地址 ${route.fullPath} 不存在或已被调整，可通过检索或顶部导航继续浏览。`"
      back-label="返回首页"
      back-to="/"
    />
  </div>
</template>