-- 历史事件增加“排序纪年”整数列，替代按文本解析时间的启发式做法
-- 排序纪年取事件起始公元纪年，公元前记为负数；无明确纪年者留空，排序时置后。
ALTER TABLE `historical_events`
  ADD COLUMN `排序纪年` INT NULL COMMENT '事件起始公元纪年（公元前记为负数），用于稳定地按时间排序' AFTER `发生时间`;

UPDATE `historical_events` SET `排序纪年` = CASE `事件名称`
  WHEN '《世说新语》历代刊刻' THEN 1130
  WHEN '《史记》三家注的汇编与合刻' THEN 440
  WHEN '《天工开物》刊行' THEN 1637
  WHEN '《文选》宋清两刻与覆刻' THEN 1181
  WHEN '《论语》文本传承与历代注释' THEN -475
  WHEN '刘义庆组织编撰《世说新语》' THEN 440
  WHEN '安史之乱' THEN 755
  WHEN '李时珍编纂《本草纲目》' THEN 1552
  WHEN '李昉等奉敕编纂《太平广记》' THEN 977
  WHEN '沈括撰述《梦溪笔谈》' THEN 1086
  WHEN '王安石变法' THEN 1069
  WHEN '秦始皇统一六国' THEN -230
  WHEN '萧统编纂《文选》' THEN 526
  WHEN '赤壁之战' THEN 208
  WHEN '郦道元撰注《水经注》' THEN 515
  ELSE `排序纪年`
END;