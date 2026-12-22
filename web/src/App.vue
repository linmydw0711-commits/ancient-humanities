<script setup>
import { onBeforeUnmount, onMounted, ref } from 'vue'
import AppHeader from './components/AppHeader.vue'
import AppFooter from './components/AppFooter.vue'
import IntroCurtain from './components/IntroCurtain.vue'

const showTop = ref(false)

function onScroll() {
  showTop.value = window.scrollY > 480
}

function backToTop() {
  window.scrollTo({ top: 0, behavior: 'smooth' })
}

onMounted(() => {
  window.addEventListener('scroll', onScroll, { passive: true })
  onScroll()
})

onBeforeUnmount(() => window.removeEventListener('scroll', onScroll))
</script>

<template>
  <div id="top" class="app">
    <AppHeader />
    <main class="app__main">
      <router-view v-slot="{ Component }">
        <transition name="page" mode="out-in">
          <component :is="Component" />
        </transition>
      </router-view>
    </main>
    <AppFooter />
    <IntroCurtain />

    <transition name="fade">
      <button v-if="showTop" class="back-top" type="button" aria-label="返回顶部" @click="backToTop">
        顶部
      </button>
    </transition>
  </div>
</template>

<style scoped>
.app {
  display: flex;
  flex-direction: column;
  min-height: 100vh;
}

.app__main {
  flex: 1 1 auto;
}

.back-top {
  position: fixed;
  right: 26px;
  bottom: 30px;
  z-index: 40;
  width: 46px;
  height: 46px;
  border: 1px solid var(--line-strong);
  border-radius: 2px;
  background: var(--card);
  color: var(--cinnabar);
  font-family: var(--font-kai);
  font-size: 13px;
  letter-spacing: 0.08em;
  cursor: pointer;
  box-shadow: 0 4px 14px rgba(74, 58, 32, 0.16);
}

.back-top:hover {
  background: var(--cinnabar);
  color: var(--on-cinnabar);
  border-color: var(--cinnabar);
}

.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.2s ease, transform 0.2s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
  transform: translateY(6px);
}

.page-enter-active,
.page-leave-active {
  transition: opacity 0.18s ease;
}

.page-enter-from,
.page-leave-to {
  opacity: 0;
}

@media (max-width: 600px) {
  .back-top {
    right: 14px;
    bottom: 18px;
    width: 40px;
    height: 40px;
  }
}
</style>