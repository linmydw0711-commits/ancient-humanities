<script setup>
import { ref } from 'vue'
import { THEMES, applyTheme, currentTheme } from '../utils/theme.js'

const active = ref(currentTheme())

function select(key) {
  active.value = key
  applyTheme(key)
}
</script>

<template>
  <div class="theme-switch" role="group" aria-label="切换底色">
    <button
      v-for="theme in THEMES"
      :key="theme.key"
      class="theme-switch__dot"
      :class="{ 'theme-switch__dot--active': active === theme.key }"
      :style="{ '--dot-color': theme.color }"
      type="button"
      :aria-label="`底色：${theme.label}`"
      :aria-pressed="active === theme.key"
      :title="theme.label"
      @click="select(theme.key)"
    >
      <span class="theme-switch__dot-inner"></span>
    </button>
  </div>
</template>

<style scoped>
.theme-switch {
  display: flex;
  align-items: center;
  gap: 7px;
  padding-right: 4px;
}

.theme-switch__dot {
  width: 16px;
  height: 16px;
  padding: 0;
  border: 1px solid var(--line-strong);
  border-radius: 50%;
  background: var(--dot-color);
  cursor: pointer;
  transition: box-shadow 0.18s ease, transform 0.18s ease;
}

.theme-switch__dot:hover {
  transform: scale(1.12);
}

.theme-switch__dot--active {
  border-color: var(--cinnabar);
  box-shadow: 0 0 0 2px var(--paper-2), 0 0 0 3px var(--cinnabar);
}

@media (max-width: 900px) {
  .theme-switch {
    display: none;
  }
}
</style>