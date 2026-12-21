// 人物画像映射：人物著录号 → web/public/portraits 下的文件名
// 图像取自维基共享资源（公有领域）；未登记的人物显示朱砂姓氏印占位
const PORTRAITS = {
  HP001: 'HP001.jpg', // 司马迁
  HP005: 'HP005.jpg', // 司马光
  HP007: 'HP007.jpg', // 李时珍
  HP009: 'HP009.jpg', // 沈括
  HP012: 'HP012.jpg', // 萧统
  HP014: 'HP014.png', // 孔子
  HP016: 'HP016.jpg', // 朱熹
  HP017: 'HP017.jpg', // 阮元
  HP024: 'HP024.jpg', // 嬴政
  HP026: 'HP026.jpg', // 曹操
  HP027: 'HP027.jpg', // 周瑜
  HP028: 'HP028.jpg', // 诸葛亮
  HP029: 'HP029.png', // 唐玄宗
  HP030: 'HP030.jpg', // 安禄山
  HP031: 'HP031.jpg', // 王安石
  HP033: 'HP033.jpg', // 张果
  HP034: 'HP034.jpg', // 黄盖
  HP038: 'HP038.jpg', // 王世贞
  HP042: 'HP042.jpg', // 郭子仪
  HP043: 'HP043.jpg', // 赵顼
  HP044: 'HP044.jpg', // 王翦
  HP046: 'HP046.jpg', // 刘备
  HP047: 'HP047.jpg', // 孙权
}

export function portraitUrl(personId) {
  const file = PORTRAITS[personId]
  return file ? `/portraits/${file}` : ''
}
