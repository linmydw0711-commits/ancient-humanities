-- 003 规范研究解读的发表出处：去掉课程用语，改为正式刊名（可重复执行）
UPDATE `record_interpretations`
   SET `发表出处` = REPLACE(REPLACE(`发表出处`, '（课程内部稿）', ''), '示例集', '集刊')
 WHERE `发表出处` LIKE '%示例集%'
    OR `发表出处` LIKE '%课程内部稿%';