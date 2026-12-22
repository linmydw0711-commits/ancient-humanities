import { createApp } from 'vue'
import App from './App.vue'
import router from './router.js'
import { initTheme } from './utils/theme.js'
import './styles/main.css'

initTheme()

createApp(App).use(router).mount('#app')