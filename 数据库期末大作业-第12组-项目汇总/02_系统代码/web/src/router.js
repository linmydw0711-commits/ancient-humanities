import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  { path: '/', name: 'home', component: () => import('./views/HomeView.vue'), meta: { title: '首页' } },
  {
    path: '/search',
    name: 'search',
    component: () => import('./views/SearchView.vue'),
    meta: { title: '综合检索' },
  },
  {
    path: '/books',
    name: 'books',
    component: () => import('./views/BooksView.vue'),
    meta: { title: '古籍库', nav: 'books' },
  },
  {
    path: '/books/:bookId',
    name: 'book-detail',
    component: () => import('./views/BookDetailView.vue'),
    meta: { title: '古籍详情', nav: 'books' },
  },
  {
    path: '/books/:bookId/editions/:editionName',
    name: 'edition-detail',
    component: () => import('./views/EditionDetailView.vue'),
    meta: { title: '版本详情', nav: 'books' },
  },
  {
    path: '/books/:bookId/compare',
    name: 'edition-compare',
    component: () => import('./views/CompareView.vue'),
    meta: { title: '版本对比', nav: 'books' },
  },
  {
    path: '/persons',
    name: 'persons',
    component: () => import('./views/PersonsView.vue'),
    meta: { title: '人物库', nav: 'persons' },
  },
  {
    path: '/persons/:personId',
    name: 'person-detail',
    component: () => import('./views/PersonDetailView.vue'),
    meta: { title: '历史人物详情', nav: 'persons' },
  },
  {
    path: '/textual-persons/:textualPersonId',
    name: 'textual-person-detail',
    component: () => import('./views/TextPersonView.vue'),
    meta: { title: '文本人物详情', nav: 'persons' },
  },
  {
    path: '/events',
    name: 'events',
    component: () => import('./views/EventsView.vue'),
    meta: { title: '事件库', nav: 'events' },
  },
  {
    path: '/events/:eventName',
    name: 'event-detail',
    component: () => import('./views/EventDetailView.vue'),
    meta: { title: '历史事件详情', nav: 'events' },
  },
  {
    path: '/textual-events/:textualEventName',
    name: 'textual-event-detail',
    component: () => import('./views/TextEventView.vue'),
    meta: { title: '文本事件详情', nav: 'events' },
  },
  {
    path: '/records',
    name: 'records',
    component: () => import('./views/RecordsView.vue'),
    meta: { title: '文献记载库', nav: 'records' },
  },
  {
    path: '/records/:recordId',
    name: 'record-detail',
    component: () => import('./views/RecordDetailView.vue'),
    meta: { title: '记载详情', nav: 'records' },
  },
  {
    path: '/verification',
    name: 'verification',
    component: () => import('./views/VerificationView.vue'),
    meta: { title: '知识关联核验', nav: 'verification' },
  },
  {
    path: '/about',
    name: 'about',
    component: () => import('./views/AboutView.vue'),
    meta: { title: '关于本站', nav: 'about' },
  },
  {
    path: '/:pathMatch(.*)*',
    name: 'not-found',
    component: () => import('./views/NotFoundView.vue'),
    meta: { title: '页面未找到' },
  },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior(to, from, savedPosition) {
    if (savedPosition) return savedPosition
    if (to.hash) return { el: to.hash, behavior: 'smooth' }
    return { top: 0 }
  },
})

router.afterEach((to) => {
  const title = to.meta?.title
  document.title = title ? `${title} · 古籍数字人文数据库` : '古籍数字人文数据库'
})

export default router