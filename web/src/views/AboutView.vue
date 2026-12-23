<script setup>
import { onMounted, ref } from 'vue'
import { api } from '../api.js'
import StatusBadge from '../components/StatusBadge.vue'
import { COVERS } from '../utils/covers.js'

const loading = ref(true)
const error = ref('')
const stats = ref(null)
// 构建时由 Vite 注入，避免手写日期过期
const buildDate = __BUILD_DATE__

const coverList = Object.entries(COVERS).map(([id, item]) => ({ id, ...item }))

const anchors = [
  { id: 'data', label: '数据说明' },
  { id: 'help', label: '使用帮助' },
  { id: 'schema', label: '数据库结构' },
  { id: 'status', label: '状态词表' },
  { id: 'boundary', label: '使用边界' },
  { id: 'version', label: '版本信息' },
]

const tableGroups = [
  {
    name: '书目与版本',
    tables: [
      { name: 'ancient_books', cn: '古籍', use: '古籍书目信息：题名、文献类型、成书年代、总卷数与提要' },
      { name: 'ancient_book_aliases', cn: '古籍别名', use: '古籍的多值别名，用于题名检索与同名辨析' },
      { name: 'editions', cn: '版本', use: '同一古籍的不同版本：制作方式、刊刻或抄写年代、版式与完整性' },
      { name: 'volumes', cn: '卷册', use: '版本下的卷册清单与存佚状态，是版本对比的基本单位' },
    ],
  },
  {
    name: '记载与资源馆藏',
    tables: [
      { name: 'records', cn: '记载', use: '文献原文与记载类型、文本校验状态，是出处追溯的起点' },
      { name: 'record_interpretations', cn: '记载解读', use: '研究者对记载的解读，与原文分离存储并标注核验状态' },
      { name: 'digital_resources', cn: '数字资源', use: '书影、影像与全文等数字资源及其格式、存储位置与 OCR 状态' },
    ],
  },
  {
    name: '人物与事件对象',
    tables: [
      { name: 'historical_persons', cn: '历史人物', use: '经辨识的现实人物：正名、朝代、生卒、籍贯与身份' },
      { name: 'textual_persons', cn: '文本人物', use: '文献叙述中的人物对象：规范称谓、人物类别与身份描述' },
      { name: 'historical_events', cn: '历史事件', use: '经考证归纳的现实事件：时间、地点、背景与内容' },
      { name: 'textual_events', cn: '文本事件', use: '文献叙述中的事件对象，保留文本中的事件类型' },
    ],
  },
  {
    name: '多值属性',
    tables: [
      { name: 'historical_person_aliases', cn: '历史人物名号', use: '字、号、别名等多值名号，按类型分别保存' },
    ],
  },
  {
    name: '考证与联系',
    tables: [
      { name: 'person_correspondences', cn: '人物对应', use: '文本人物与历史人物的考证对应：同一 / 不同 / 待定及依据' },
      { name: 'event_correspondences', cn: '事件对应', use: '文本事件与历史事件的考证对应及核定状态' },
      { name: 'authorship_responsibilities', cn: '著述责任', use: '人物在古籍中的著述责任类型与核定依据' },
      { name: 'edition_responsibilities', cn: '版本责任', use: '人物在具体版本中的责任类型与核定依据' },
      { name: 'event_participations', cn: '参与', use: '历史人物在历史事件中的参与角色与参与方式' },
      { name: 'edition_inheritances', cn: '承袭', use: '版本之间的源流承袭关系与依据' },
    ],
  },
  {
    name: '文本细读关系',
    tables: [
      { name: 'person_occurrences', cn: '人物出现', use: '文本人物在具体记载中的出现序号、当次称谓、角色与位置' },
      { name: 'event_mentions', cn: '事件记述', use: '文本事件在具体记载中的记述序号与时间、地点、背景表达' },
      { name: 'event_related_persons', cn: '事件关涉人物', use: '文本事件关涉的文本人物及其角色，精确到出现序号' },
    ],
  },
  {
    name: '收藏与馆藏',
    tables: [
      { name: 'collections', cn: '收藏', use: '版本与藏所之间的收藏关系、入藏时间与保存状况' },
      { name: 'repositories', cn: '藏所', use: '收藏机构名称、类型与所在地' },
    ],
  },
  {
    name: '出处与覆盖',
    tables: [
      { name: 'record_edition_sources', cn: '记载版本出处', use: '记载在版本级的出处定位与页叶范围' },
      { name: 'record_volume_sources', cn: '记载卷册出处', use: '记载在卷册级的出处定位与页叶范围' },
      { name: 'resource_edition_coverage', cn: '资源版本覆盖', use: '数字资源对版本的覆盖范围' },
      { name: 'resource_volume_coverage', cn: '资源卷册覆盖', use: '数字资源对具体卷册的覆盖范围' },
    ],
  },
]

const statusGroups = [
  {
    title: '文本校验状态',
    desc: '记载原文的转录与核对进度',
    values: [
      { value: '已校验', note: '原文经核对，可直接引用' },
      { value: '校验中', note: '正在核对，结论未定' },
      { value: '存在疑误', note: '已发现疑点，待复核' },
      { value: '未校验', note: '尚未开始核对' },
    ],
  },
  {
    title: '核定状态',
    desc: '人物对应、事件对应与责任的考证结论状态',
    values: [
      { value: '已确认', note: '有依据支撑的结论' },
      { value: '核验中', note: '正在核验' },
      { value: '待考', note: '证据不足，暂不作判定' },
      { value: '存疑', note: '存在矛盾或疑问' },
    ],
  },
  {
    title: '核验状态',
    desc: '研究者解读的核验进度',
    values: [
      { value: '已核验', note: '解读已经核验' },
      { value: '核验中', note: '正在核验' },
      { value: '未核验', note: '尚未核验' },
      { value: '存疑', note: '解读存在疑问' },
    ],
  },
  {
    title: '对应判断',
    desc: '文本对象与历史对象的考证判断',
    values: [
      { value: '同一', note: '判定为同一对象' },
      { value: '不同', note: '判定为不同对象' },
      { value: '待定', note: '暂不判定' },
    ],
  },
  {
    title: '记述状态',
    desc: '文本事件在记载中的呈现方式',
    values: [
      { value: '明确', note: '原文明确记述' },
      { value: '隐含', note: '需据上下文推知' },
      { value: '待考', note: '是否成事尚待考证' },
      { value: '存疑', note: '记述本身存疑' },
    ],
  },
  {
    title: '存佚状态',
    desc: '卷册的实际存留情况',
    values: [
      { value: '存', note: '卷册完整存世' },
      { value: '残', note: '卷册残缺' },
      { value: '佚', note: '卷册已佚' },
      { value: '待考', note: '存佚待考，不推断为佚' },
    ],
  },
  {
    title: 'OCR 状态',
    desc: '数字资源的文字识别情况',
    values: [
      { value: '已校对', note: '识别结果已校对' },
      { value: '已识别', note: '已完成识别，未校对' },
      { value: '待校对', note: '待人工校对' },
      { value: '未处理', note: '资源尚未处理' },
      { value: '未提供', note: '暂未提供可检索文本' },
      { value: '不适用', note: '影像资源，无文字识别' },
    ],
  },
  {
    title: '制作方式',
    desc: '版本的制作类型',
    values: [
      { value: '刊本', note: '雕版刊刻' },
      { value: '抄本', note: '手工抄写' },
      { value: '整理本', note: '今人整理' },
    ],
  },
  {
    title: '位置类型',
    desc: '出处页叶所在的文献部位',
    values: [
      { value: '正文', note: '正文部分' },
      { value: '序跋', note: '序、跋等附文' },
      { value: '目录', note: '目录部分' },
      { value: '其他', note: '其他部位' },
    ],
  },
  {
    title: '名号类型',
    desc: '历史人物名号的类型',
    values: [
      { value: '字', note: '表字' },
      { value: '号', note: '自号、别号' },
      { value: '别名', note: '其他称名' },
      { value: '异体字', note: '名字的异体写法' },
      { value: '室名', note: '斋室之名' },
      { value: '谥号', note: '身后谥称' },
      { value: '其他', note: '其他类型' },
    ],
  },
]

const toneMap = {
  已校对: 'ok',
  已识别: 'ok',
  待校对: 'warn',
}

function scrollTo(id) {
  document.getElementById(id)?.scrollIntoView({ behavior: 'smooth', block: 'start' })
}

onMounted(async () => {
  try {
    const data = await api.about()
    stats.value = data.stats
  } catch (err) {
    error.value = err.message
  } finally {
    loading.value = false
  }
})
</script>

<template>
  <div class="container page">
    <section class="card about-head">
      <h1>关于本站</h1>
      <p class="muted">
        面向古籍版本、人物与事件关联检索与考证的研究平台。
      </p>
    </section>

    <nav class="card anchor-nav">
      <button v-for="item in anchors" :key="item.id" type="button" @click="scrollTo(item.id)">
        {{ item.label }}
      </button>
    </nav>

    <!-- B 数据说明 -->
    <section id="data" class="card block">
      <h2 class="block__title">数据说明</h2>
      <p class="block__text">
        本站以“书目—版本—记载—人物—事件—解读”为主线组织数据：古籍与版本回答“有哪些本子”，
        文献记载与出处定位回答“依据在哪里”，人物与事件的考证对应回答“文本如何指向现实”。
        目标用户为古代文学、历史与文献学方向的研究者与学习者。
      </p>
      <p v-if="loading" class="faint small">正在统计收录规模……</p>
      <p v-else-if="error" class="faint small">{{ error }}</p>
      <div v-else-if="stats" class="stats">
        <div class="stat"><span class="stat__num">{{ stats.books }}</span><span class="stat__label">部古籍</span></div>
        <div class="stat"><span class="stat__num">{{ stats.editions }}</span><span class="stat__label">个版本</span></div>
        <div class="stat"><span class="stat__num">{{ stats.volumes }}</span><span class="stat__label">条卷册</span></div>
        <div class="stat"><span class="stat__num">{{ stats.records }}</span><span class="stat__label">条记载</span></div>
        <div class="stat"><span class="stat__num">{{ stats.historicalPersons }}</span><span class="stat__label">位历史人物</span></div>
        <div class="stat"><span class="stat__num">{{ stats.textualPersons }}</span><span class="stat__label">位文本人物</span></div>
        <div class="stat"><span class="stat__num">{{ stats.historicalEvents }}</span><span class="stat__label">项历史事件</span></div>
        <div class="stat"><span class="stat__num">{{ stats.textualEvents }}</span><span class="stat__label">个文本事件</span></div>
        <div class="stat"><span class="stat__num">{{ stats.interpretations }}</span><span class="stat__label">条研究解读</span></div>
        <div class="stat"><span class="stat__num">{{ stats.repositories }}</span><span class="stat__label">家藏所</span></div>
        <div class="stat"><span class="stat__num">{{ stats.digitalResources }}</span><span class="stat__label">项数字资源</span></div>
      </div>
    </section>

    <!-- C 使用帮助 -->
    <section id="help" class="card block">
      <h2 class="block__title">使用帮助</h2>
      <ul class="help-list">
        <li>
          <span class="help-tag">检索</span>
          在顶部搜索框或首页检索横幅输入关键词，进入
          <router-link class="more-link" to="/search">综合检索</router-link>
          后按古籍 / 版本 / 人物 / 事件 / 文献记载分类收敛。
        </li>
        <li>
          <span class="help-tag">追溯出处</span>
          从
          <router-link class="more-link" to="/records">文献记载库</router-link>
          打开任一条记载，在“出处定位”中查看卷册、页叶与位置类型，并跳转到对应版本。
        </li>
        <li>
          <span class="help-tag">版本对比</span>
          在
          <router-link class="more-link" to="/books">古籍库</router-link>
          进入某部古籍，勾选 2—3 个版本后开始对比，查看基本信息与卷册存佚矩阵。
        </li>
        <li>
          <span class="help-tag">知识核验</span>
          在
          <router-link class="more-link" to="/verification">知识关联核验</router-link>
          中按人物对应、事件对应、记载疑误与解读待核验分类复核。
        </li>
        <li>
          <span class="help-tag">空值占位</span>
          数据缺失统一显示“未详”“未著录”“待考”等占位，不显示 0、NULL 或空白。
        </li>
      </ul>
    </section>

    <!-- D 数据库结构 -->
    <section id="schema" class="card block">
      <h2 class="block__title">数据库结构<span class="count">8 组 · 27 张表</span></h2>
      <div class="schema">
        <details v-for="group in tableGroups" :key="group.name" class="schema__group">
          <summary class="schema__summary">
            <span class="schema__name">{{ group.name }}</span>
            <span class="badge">{{ group.tables.length }} 表</span>
          </summary>
          <ul class="schema__tables">
            <li v-for="table in group.tables" :key="table.name">
              <span class="schema__table-cn">{{ table.cn }}</span>
              <code class="schema__table-name">{{ table.name }}</code>
              <span class="small muted">{{ table.use }}</span>
            </li>
          </ul>
        </details>
      </div>
    </section>

    <!-- E 状态词表 -->
    <section id="status" class="card block">
      <h2 class="block__title">状态词表</h2>
      <div class="status-groups">
        <div v-for="group in statusGroups" :key="group.title" class="status-group">
          <p class="status-group__title">{{ group.title }}<span class="small faint"> · {{ group.desc }}</span></p>
          <ul class="status-group__values">
            <li v-for="item in group.values" :key="item.value">
              <StatusBadge :status="item.value" :tone="toneMap[item.value] || ''" />
              <span class="small muted">{{ item.note }}</span>
            </li>
          </ul>
        </div>
      </div>
    </section>

    <!-- F 使用边界 -->
    <section id="boundary" class="card block">
      <h2 class="block__title">使用边界</h2>
      <ul class="boundary">
        <li>现实与文本分离：历史事件、历史人物与文本事件、文本人物分别存储，文本表达不替换考证结论。</li>
        <li>缺失不虚构：未著录的卷次、页叶与生卒信息保留为空并显示占位，不据总卷数补全。</li>
        <li>研究解读不等同史实：解读单独成区并标注核验状态，原文缺失时不以解读替代。</li>
        <li>待考与存疑保留：证据不足时保留“待考 / 存疑”，不强行给出确定结论。</li>
      </ul>
    </section>

    <!-- G 版本信息 -->
    <section id="version" class="card block">
      <h2 class="block__title">版本信息</h2>
      <dl class="version">
        <div><dt>数据版本</dt><dd>V1.2</dd></div>
        <div><dt>文档更新时间</dt><dd>{{ buildDate }}</dd></div>
        <div><dt>编制单位</dt><dd>古籍数字人文研究组</dd></div>
        <div><dt>数据来源</dt><dd>传世古籍整理本、公开书目数据与本站考订</dd></div>
      </dl>

      <div class="credits">
        <p class="credits__title">书影来源</p>
        <ul class="credits__list">
          <li v-for="item in coverList" :key="item.id">
            <span class="credits__book">《{{ item.title }}》</span>
            {{ item.edition }} · {{ item.source }}
          </li>
        </ul>
      </div>
    </section>
  </div>
</template>

<style scoped>
.about-head {
  padding: 20px 22px;
  margin-bottom: 14px;
}

.about-head h1 {
  font-size: 22px;
  margin-bottom: 6px;
}

.about-head p {
  margin: 0;
}

.anchor-nav {
  display: flex;
  gap: 4px;
  padding: 8px 12px;
  margin-bottom: 16px;
  flex-wrap: wrap;
}

.anchor-nav button {
  border: none;
  background: none;
  font-size: 13px;
  color: var(--text-muted);
  padding: 4px 8px;
  cursor: pointer;
  border-radius: 4px;
}

.anchor-nav button:hover {
  color: var(--brand-600);
  background: var(--brand-50);
}

.block {
  padding: 18px 20px;
  margin-bottom: 16px;
}

.block__title {
  font-size: 16px;
  margin-bottom: 10px;
  display: flex;
  align-items: center;
  gap: 8px;
}

.block__title .count {
  font-size: 12px;
  font-weight: 400;
  color: var(--text-muted);
}

.block__text {
  margin: 0 0 12px;
  line-height: 1.85;
  color: var(--text);
}

.stats {
  display: grid;
  grid-template-columns: repeat(5, minmax(0, 1fr));
  gap: 10px;
}

.stat {
  padding: 10px 12px;
  background: var(--paper-2);
  border: 1px solid var(--line);
  border-radius: var(--radius);
  display: flex;
  align-items: baseline;
  gap: 6px;
}

.stat__num {
  font-size: 20px;
  font-weight: 600;
  color: var(--brand-700);
  font-variant-numeric: tabular-nums;
}

.stat__label {
  font-size: 12px;
  color: var(--text-muted);
}

.note {
  margin: 12px 0 0;
}

.help-list {
  margin: 0;
  padding-left: 0;
  list-style: none;
  display: grid;
  gap: 10px;
  line-height: 1.8;
}

.help-tag {
  display: inline-block;
  min-width: 62px;
  margin-right: 8px;
  padding: 0 8px;
  border-radius: 10px;
  background: var(--brand-50);
  color: var(--brand-600);
  font-size: 12px;
  text-align: center;
}

.schema {
  display: grid;
  gap: 8px;
}

.schema__group {
  border: 1px solid var(--line);
  border-radius: var(--radius);
  background: var(--paper-2);
}

.schema__summary {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  padding: 10px 14px;
  cursor: pointer;
  font-size: 14px;
}

.schema__name {
  font-weight: 600;
}

.schema__tables {
  margin: 0;
  padding: 4px 14px 12px;
  list-style: none;
  display: grid;
  gap: 8px;
}

.schema__tables li {
  display: grid;
  grid-template-columns: 120px 240px minmax(0, 1fr);
  gap: 8px;
  align-items: baseline;
  font-size: 13px;
  padding-top: 8px;
  border-top: 1px dashed var(--line);
}

.schema__table-cn {
  color: var(--text);
}

.schema__table-name {
  font-family: "SFMono-Regular", Consolas, monospace;
  font-size: 12px;
  color: var(--brand-600);
}

.status-groups {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 14px;
}

.status-group {
  border: 1px solid var(--line);
  border-radius: var(--radius);
  padding: 12px 14px;
  background: var(--paper-2);
}

.status-group__title {
  margin: 0 0 8px;
  font-weight: 600;
  font-size: 13px;
}

.status-group__values {
  margin: 0;
  padding: 0;
  list-style: none;
  display: grid;
  gap: 6px;
}

.status-group__values li {
  display: flex;
  align-items: baseline;
  gap: 8px;
}

.boundary {
  margin: 0;
  padding-left: 18px;
  display: grid;
  gap: 8px;
  line-height: 1.8;
}

.version {
  margin: 0;
  display: grid;
  gap: 8px;
}

.version div {
  display: grid;
  grid-template-columns: 110px minmax(0, 1fr);
  gap: 8px;
  font-size: 13px;
}

.version dt {
  color: var(--text-muted);
}

.version dd {
  margin: 0;
}

.credits {
  margin-top: 18px;
  padding-top: 14px;
  border-top: 1px dashed var(--line);
}

.credits__title {
  margin: 0 0 8px;
  font-size: 13px;
  font-weight: 600;
  letter-spacing: 0.1em;
}

.credits__list {
  margin: 0 0 8px;
  padding-left: 0;
  list-style: none;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 4px 16px;
  font-size: 12.5px;
  color: var(--text-muted);
}

.credits__book {
  color: var(--ink);
}

code {
  font-family: "SFMono-Regular", Consolas, monospace;
  font-size: 11.5px;
  color: var(--brand-700);
  background: var(--brand-50);
  padding: 0 3px;
}

@media (max-width: 900px) {
  .stats {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }

  .status-groups {
    grid-template-columns: minmax(0, 1fr);
  }

  .schema__tables li {
    grid-template-columns: minmax(0, 1fr);
  }
}

@media (max-width: 600px) {
  .stats {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
</style>