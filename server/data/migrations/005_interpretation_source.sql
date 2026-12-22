-- 005 研究解读改为本站考订：清空虚构刊名与年份（幂等）
UPDATE `record_interpretations`
   SET `发表出处` = NULL, `发表年份` = NULL
 WHERE `发表出处` LIKE '%古籍数字人文研究集刊%';