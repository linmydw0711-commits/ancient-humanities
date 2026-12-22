<script setup>
import { useRouter } from 'vue-router'

const router = useRouter()

function backToTop() {
  window.scrollTo({ top: 0, behavior: 'smooth' })
}

function goAnchor(hash) {
  router.push({ name: 'about', hash })
  requestAnimationFrame(() => {
    setTimeout(() => document.querySelector(hash)?.scrollIntoView({ behavior: 'smooth' }), 60)
  })
}

function replayIntro() {
  sessionStorage.removeItem('intro.seen.v2')
  if (router.currentRoute.value.name === 'home') {
    window.dispatchEvent(new Event('intro:replay'))
  } else {
    router.push('/').then(() => {
      setTimeout(() => window.dispatchEvent(new Event('intro:replay')), 160)
    })
  }
}
</script>

<template>
  <footer class="footer">
    <div class="footer__ink"></div>
    <div class="container footer__main">
      <div class="footer__brand">
        <img class="footer__logo" src="/logo.svg" alt="古籍数字人文数据库标志" />
        <div>
          <p class="footer__name">古籍数字人文数据库</p>
          <p class="footer__desc">以版本、人物、事件与文献记载相互关联，支撑古籍数字人文研究。</p>
        </div>
      </div>

      <nav class="footer__col">
        <p class="footer__title">资源导航</p>
        <router-link to="/books">古籍库</router-link>
        <router-link to="/persons">人物库</router-link>
        <router-link to="/events">事件库</router-link>
        <router-link to="/records">文献记载库</router-link>
      </nav>

      <nav class="footer__col">
        <p class="footer__title">数据与帮助</p>
        <button type="button" @click="goAnchor('#data')">数据说明</button>
        <button type="button" @click="goAnchor('#help')">使用帮助</button>
        <button type="button" @click="goAnchor('#schema')">数据库结构</button>
        <button type="button" @click="goAnchor('#status')">状态词表</button>
      </nav>

      <nav class="footer__col">
        <p class="footer__title">关于</p>
        <router-link to="/search">综合检索</router-link>
        <router-link to="/verification">知识关联核验</router-link>
        <router-link to="/about">关于本站</router-link>
        <button type="button" @click="replayIntro">重播开场</button>
        <button type="button" @click="backToTop">返回顶部 ↑</button>
      </nav>
    </div>
    <div class="footer__bar">
      <div class="container footer__bar-inner">
        <span>© {{ new Date().getFullYear() }} 古籍数字人文 · 数据版本 V1.2</span>
        <span class="footer__bar-links">
          <router-link to="/about">关于本站</router-link>
          <a href="mailto:feedback@guji-humanities.org">反馈邮箱</a>
        </span>
      </div>
    </div>
  </footer>
</template>

<style scoped>
.footer {
  background: var(--footer-bg);
  color: var(--footer-text);
}

.footer__ink {
  height: 4px;
  background: linear-gradient(90deg, var(--cinnabar-deep), var(--cinnabar) 35%, var(--gold) 60%, var(--footer-muted) 100%);
  opacity: 0.9;
}

.footer__main {
  display: grid;
  grid-template-columns: 1.6fr 1fr 1fr 1fr;
  gap: 28px;
  padding-top: 30px;
  padding-bottom: 26px;
}

.footer__brand {
  display: flex;
  gap: 12px;
  align-items: flex-start;
}

.footer__logo {
  width: 44px;
  height: 44px;
  flex: 0 0 auto;
  filter: brightness(0) invert(0.92) sepia(0.15);
  opacity: 0.92;
}

.footer__name {
  margin: 0;
  font-family: var(--font-brush);
  font-size: 20px;
  letter-spacing: 0.14em;
  color: var(--footer-strong);
}

.footer__desc {
  margin: 6px 0 0;
  font-size: 12px;
  line-height: 1.8;
  color: var(--footer-muted);
  max-width: 300px;
}

.footer__col {
  display: flex;
  flex-direction: column;
  gap: 7px;
}

.footer__title {
  margin: 0 0 4px;
  font-size: 13px;
  letter-spacing: 0.16em;
  color: var(--footer-muted);
}

.footer__col a,
.footer__col button {
  border: none;
  background: none;
  padding: 0;
  text-align: left;
  font-size: 12.5px;
  color: var(--footer-muted);
  cursor: pointer;
  font-family: var(--font-serif);
}

.footer__col a:hover,
.footer__col button:hover {
  color: var(--footer-strong);
}

@media (max-width: 900px) {
  .footer__main {
    grid-template-columns: 1fr 1fr;
    gap: 22px;
  }
}

.footer__bar {
  border-top: 1px solid var(--footer-line);
}

.footer__bar-inner {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 16px;
  padding: 12px 0;
  font-size: 12px;
  color: var(--footer-muted);
}

.footer__bar-links {
  display: flex;
  gap: 18px;
}

.footer__bar-links a {
  color: var(--footer-muted);
}

.footer__bar-links a:hover {
  color: var(--footer-strong);
}

@media (max-width: 600px) {
  .footer__bar-inner {
    flex-direction: column;
    align-items: flex-start;
    gap: 6px;
  }
}

@media (max-width: 600px) {
  .footer__main {
    grid-template-columns: 1fr;
  }
}
</style>