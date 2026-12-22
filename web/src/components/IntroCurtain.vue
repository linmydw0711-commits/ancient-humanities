<script setup>
import { onBeforeUnmount, onMounted, ref } from 'vue'

const SESSION_KEY = 'intro.seen.v3'
const TOTAL = 4600

const visible = ref(false)
const playKey = ref(0)

let hideTimer = null

function finish() {
  if (!visible.value) return
  visible.value = false
  clearTimeout(hideTimer)
  document.body.classList.remove('intro-lock')
  sessionStorage.setItem(SESSION_KEY, '1')
}

function start() {
  if (visible.value) return
  visible.value = true
  playKey.value += 1
  document.body.classList.add('intro-lock')
  hideTimer = setTimeout(finish, TOTAL)
}

function onReplay() {
  sessionStorage.removeItem(SESSION_KEY)
  start()
}

onMounted(() => {
  window.addEventListener('intro:replay', onReplay)
  const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches
  const isHome = window.location.pathname === '/' || window.location.pathname === ''
  if (reduced || sessionStorage.getItem(SESSION_KEY) || !isHome) return
  start()
})

onBeforeUnmount(() => {
  clearTimeout(hideTimer)
  window.removeEventListener('intro:replay', onReplay)
  document.body.classList.remove('intro-lock')
})
</script>

<template>
  <div v-if="visible" :key="playKey" class="intro" role="dialog" aria-label="网站开场动画">
    <div class="intro__ground" aria-hidden="true"></div>

    <div class="intro__stage">
      <div class="handscroll">
        <span class="scroll-end scroll-end--left" aria-hidden="true"></span>

        <div class="scroll">
          <div class="scroll-art" aria-hidden="true"></div>

          <div class="scroll-body">
            <p class="scroll-lead">开卷有益　观往知来</p>
            <p class="scroll-sub">版本 · 人物 · 事件 · 文献记载</p>

            <p class="scroll-quote">观乎人文　以化成天下</p>

            <div class="scroll-title">
              <span class="scroll-title__text">古籍数字人文</span>
              <span class="scroll-seal">古</span>
            </div>

            <p class="scroll-foot">古籍数字人文数据库 · 卷首</p>
          </div>

          <span class="scroll-crease" aria-hidden="true"></span>
          <span class="scroll-edge" aria-hidden="true"></span>
        </div>

        <span class="scroll-end scroll-end--right" aria-hidden="true"></span>
      </div>
    </div>

    <button class="intro__skip" type="button" @click="finish">跳过 ›</button>
  </div>
</template>

<style scoped>
.intro {
  position: fixed;
  inset: 0;
  z-index: 200;
  display: flex;
  align-items: center;
  justify-content: center;
  overflow: hidden;
  background: var(--paper-3);
  animation: introExit 0.6s ease 4s forwards;
}

/* 背景：宣纸底 + 淡墨晕染 */
.intro__ground {
  position: absolute;
  inset: 0;
  background:
    radial-gradient(ellipse 60% 45% at 24% 28%, rgba(96, 92, 74, 0.2), transparent 70%),
    radial-gradient(ellipse 52% 40% at 78% 74%, rgba(120, 96, 58, 0.18), transparent 72%),
    radial-gradient(ellipse at 50% 50%, rgba(255, 253, 246, 0.4), transparent 78%),
    linear-gradient(160deg, var(--paper-2) 0%, var(--paper-3) 52%, var(--paper-3) 100%);
}

.intro__ground::after {
  content: "";
  position: absolute;
  inset: 0;
  background: url("/ink-banner.svg") center 60% / cover no-repeat;
  opacity: 0.22;
  filter: saturate(0.75);
}

.intro__stage {
  position: relative;
  z-index: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  animation: stageIn 1s ease both;
}

/* 手卷：整体不加投影，靠纸色与淡墨区分 */
.handscroll {
  position: relative;
  width: clamp(560px, 76vw, 1020px);
  height: clamp(300px, 50vh, 430px);
}

.scroll {
  position: absolute;
  inset: 0;
  overflow: hidden;
  background:
    repeating-linear-gradient(90deg, rgba(120, 98, 62, 0.03) 0 1px, transparent 1px 7px),
    repeating-linear-gradient(0deg, rgba(120, 98, 62, 0.024) 0 1px, transparent 1px 6px),
    linear-gradient(135deg, var(--paper-2) 0%, var(--paper) 58%, var(--paper-3) 100%);
  box-shadow:
    inset 0 0 0 1px rgba(120, 98, 62, 0.2),
    0 16px 38px rgba(74, 58, 32, 0.18),
    0 2px 6px rgba(74, 58, 32, 0.12);
}

.scroll-art {
  position: absolute;
  inset: 0;
  background: url("/ink-banner.svg") center 58% / cover no-repeat;
  opacity: 0.3;
  filter: saturate(0.7);
}

.scroll-body {
  position: absolute;
  inset: 0;
  padding: 34px 44px;
  opacity: 0;
  animation: inkIn 1.1s ease 2.55s forwards;
}

.scroll-lead {
  margin: 0;
  font-family: var(--font-brush);
  font-size: clamp(22px, 2.2vw, 30px);
  letter-spacing: 0.18em;
  color: var(--ink);
}

.scroll-sub {
  margin: 10px 0 0;
  font-size: 12px;
  letter-spacing: 0.32em;
  color: var(--text-muted);
}

.scroll-quote {
  position: absolute;
  top: 92px;
  left: 48%;
  margin: 0;
  writing-mode: vertical-rl;
  font-family: var(--font-brush);
  font-size: 15px;
  letter-spacing: 0.3em;
  color: rgba(60, 52, 40, 0.34);
}

.scroll-title {
  position: absolute;
  top: 32px;
  right: 86px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 14px;
}

.scroll-title__text {
  font-family: var(--font-brush);
  font-size: clamp(24px, 2.4vw, 34px);
  letter-spacing: 0.2em;
  text-indent: 0.2em;
  writing-mode: vertical-rl;
  color: var(--ink);
  line-height: 1.3;
}

.scroll-seal {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 34px;
  height: 34px;
  background: var(--cinnabar);
  color: var(--on-cinnabar);
  font-family: var(--font-brush);
  font-size: 21px;
  box-shadow: inset 0 0 0 1px rgba(255, 246, 233, 0.45);
  opacity: 0;
  animation: sealIn 0.7s ease 3.15s forwards;
}

.scroll-foot {
  position: absolute;
  left: 44px;
  bottom: 26px;
  margin: 0;
  font-size: 11px;
  letter-spacing: 0.22em;
  color: var(--text-faint);
}

/* 纸上折痕，弱化“平面贴图”感 */
.scroll-crease {
  position: absolute;
  inset: 0;
  pointer-events: none;
  background:
    linear-gradient(90deg, transparent 0 32%, rgba(120, 98, 62, 0.05) 32.2%, transparent 32.6%),
    linear-gradient(90deg, transparent 0 67%, rgba(120, 98, 62, 0.045) 67.2%, transparent 67.6%);
}

/* 展开时的“纸边”：左缘羽化，像水墨洇开的湿边 */
.scroll-edge {
  position: absolute;
  inset: 0;
  pointer-events: none;
  background:
    linear-gradient(90deg, color-mix(in srgb, var(--ink) 7%, transparent) 0, color-mix(in srgb, var(--paper-2) 92%, transparent) 10px, var(--paper-2) 60px);
  -webkit-mask-image: linear-gradient(90deg, transparent 0, #000 52px, #000 100%);
  mask-image: linear-gradient(90deg, transparent 0, #000 52px, #000 100%);
  animation: unroll 3.2s cubic-bezier(0.5, 0.05, 0.22, 1) 0.3s forwards;
}

/* 未展开一侧的纸卷投影，让展开边界可辨 */
.scroll-edge::before {
  content: "";
  position: absolute;
  top: 0;
  bottom: 0;
  left: 48px;
  width: 34px;
  background: linear-gradient(90deg, rgba(86, 72, 50, 0.12), transparent);
}

/* 卷轴两端：窄木轴，不做高光 */
.scroll-end {
  position: absolute;
  top: -8px;
  bottom: -8px;
  width: 9px;
  border-radius: 4px;
  background: linear-gradient(90deg, #69503a 0%, #86674a 45%, #5a4531 100%);
  box-shadow: 0 2px 8px rgba(60, 42, 22, 0.18);
  z-index: 3;
}

.scroll-end--left {
  left: -6px;
}

.scroll-end--right {
  left: 0;
  animation: rollRight 3.2s cubic-bezier(0.5, 0.05, 0.22, 1) 0.3s forwards;
}

.intro__skip {
  position: absolute;
  right: 30px;
  bottom: 26px;
  z-index: 2;
  padding: 6px 14px;
  border: 1px solid var(--line-strong);
  border-radius: 2px;
  background: rgba(255, 253, 248, 0.55);
  color: var(--text-muted);
  font-family: var(--font-serif);
  font-size: 12px;
  letter-spacing: 0.1em;
  cursor: pointer;
  opacity: 0;
  animation: tipIn 0.6s ease 1.2s forwards;
}

.intro__skip:hover {
  border-color: var(--cinnabar);
  color: var(--cinnabar);
}

@keyframes stageIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

@keyframes unroll {
  from { transform: translateX(0); }
  to { transform: translateX(101%); }
}

@keyframes rollRight {
  from { left: 0; }
  to { left: calc(100% - 9px); }
}

@keyframes inkIn {
  from { opacity: 0; filter: blur(1.5px); }
  to { opacity: 1; filter: blur(0); }
}

@keyframes sealIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

@keyframes tipIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

@keyframes introExit {
  0% { opacity: 1; }
  100% { opacity: 0; visibility: hidden; }
}

@media (max-width: 700px) {
  .handscroll {
    width: 88vw;
    height: 340px;
  }

  .scroll-body {
    padding: 24px 26px;
  }

  .scroll-lead {
    font-size: 20px;
  }

  .scroll-title {
    right: 42px;
    top: 24px;
  }

  .scroll-title__text {
    font-size: 22px;
  }

  .scroll-foot {
    left: 26px;
  }
}
</style>