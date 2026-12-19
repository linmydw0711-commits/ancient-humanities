/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `ancient_humanities_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `ancient_humanities_db`;
DROP TABLE IF EXISTS `ancient_book_aliases`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ancient_book_aliases` (
  `古籍编号` varchar(40) NOT NULL COMMENT '关联所属古籍的稳定编号；同一古籍有多条别名记录。',
  `别名` varchar(160) NOT NULL COMMENT '同一古籍的一个别题或异称；同一古籍内不得重复。',
  PRIMARY KEY (`古籍编号`,`别名`),
  CONSTRAINT `fk_ancient_book_aliases_古籍` FOREIGN KEY (`古籍编号`) REFERENCES `ancient_books` (`古籍编号`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='古籍别名';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ancient_books`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ancient_books` (
  `古籍编号` varchar(40) NOT NULL COMMENT '全库唯一、稳定的古籍著录标识；不以可能重复的书名识别作品。',
  `正题名` varchar(160) DEFAULT NULL COMMENT '该部古籍的规范书名；不同作品可以存在近似或相同题名，非唯一键。',
  `文献类型` varchar(40) DEFAULT NULL COMMENT '书目分类；允许暂未分类。',
  `成书年代` varchar(80) DEFAULT NULL COMMENT '古籍整体成书的历史年代表达，可写“约明末”“清乾隆年间”；不确定时留空。',
  `总卷数` int DEFAULT NULL COMMENT '书目著录层面的总卷数（非某版本实存卷数）；必须为正整数；未详留空。',
  `提要` text COMMENT '作品层面内容简介；不得放入某个版本独有的页叶信息。',
  PRIMARY KEY (`古籍编号`),
  CONSTRAINT `chk_ancient_books_总卷数` CHECK (((`总卷数` is null) or (`总卷数` > 0)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='古籍';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `authorship_responsibilities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `authorship_responsibilities` (
  `人物著录号` varchar(40) NOT NULL COMMENT '稳定人物著录标识，允许不同历史人物同名。',
  `古籍编号` varchar(40) NOT NULL COMMENT '全库唯一、稳定的古籍著录标识；不以可能重复的书名识别作品。',
  `责任类型` varchar(40) NOT NULL COMMENT '古籍层如作者、编者、注释者；版本层如刊刻者、抄写者、校勘者。',
  `核定状态` varchar(16) NOT NULL COMMENT '关系的考证状态；取值：待考、核验中、已确认、存疑、已否定。',
  `依据说明` text COMMENT '著述或版本责任认定的证据说明；未有依据可空，未核实勿写已确认。',
  PRIMARY KEY (`人物著录号`,`古籍编号`,`责任类型`),
  KEY `fk_authorship_responsibilities_古籍` (`古籍编号`),
  CONSTRAINT `fk_authorship_responsibilities_历史人物` FOREIGN KEY (`人物著录号`) REFERENCES `historical_persons` (`人物著录号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_authorship_responsibilities_古籍` FOREIGN KEY (`古籍编号`) REFERENCES `ancient_books` (`古籍编号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_authorship_responsibilities_依据` CHECK (((`核定状态` <> _utf8mb4'已确认') or ((`依据说明` is not null) and (char_length(trim(`依据说明`)) > 0)))),
  CONSTRAINT `chk_authorship_responsibilities_核定状态` CHECK ((`核定状态` in (_utf8mb4'待考',_utf8mb4'核验中',_utf8mb4'已确认',_utf8mb4'存疑',_utf8mb4'已否定')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='著述责任';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `collections`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `collections` (
  `古籍编号` varchar(40) NOT NULL COMMENT '被收藏版本的古籍标识，与版本名称构成复合外键。',
  `版本名称` varchar(160) NOT NULL COMMENT '被收藏的具体版本名称，仅在该古籍范围内唯一。',
  `藏所名称` varchar(160) NOT NULL COMMENT '收藏该版本的藏所；同名藏所需先解决唯一性。',
  `入藏时间` varchar(80) DEFAULT NULL COMMENT '记录该版本在本藏所的入藏年代，使用 VARCHAR 保留原始著录文字；年代不详时允许 NULL。不参与主键或唯一性判断。',
  `保存状况` varchar(80) DEFAULT NULL COMMENT '如完好、残缺、待检查等保存现状；可以暂空。',
  `得书方式` varchar(80) DEFAULT NULL COMMENT '购入、捐赠、转藏、拨交等途径；未知留空。',
  PRIMARY KEY (`古籍编号`,`版本名称`,`藏所名称`),
  KEY `fk_collections_藏所` (`藏所名称`),
  CONSTRAINT `fk_collections_版本` FOREIGN KEY (`古籍编号`, `版本名称`) REFERENCES `editions` (`古籍编号`, `版本名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_collections_藏所` FOREIGN KEY (`藏所名称`) REFERENCES `repositories` (`藏所名称`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='收藏';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `digital_resources`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `digital_resources` (
  `资源名称` varchar(180) NOT NULL COMMENT '数字资源全库唯一、稳定且非空的规范名称；不允许以重复文件名登记不同资源。',
  `资源类型` varchar(24) NOT NULL COMMENT '取值：影像、OCR文本、人工录入文本、校勘文本、其他。',
  `存储位置` varchar(1000) NOT NULL COMMENT '文件路径、对象存储地址或 URI；应为可追溯的稳定位置。',
  `OCR状态` varchar(16) NOT NULL COMMENT '取值：未提供、未处理、已识别、待校对、已校对、不适用；影像可标记“不适用”。',
  `文件格式` varchar(20) DEFAULT NULL COMMENT '如 PDF、JPG、PNG、TXT、XML；按实际文件格式填写。',
  PRIMARY KEY (`资源名称`),
  CONSTRAINT `chk_digital_resources_OCR状态` CHECK ((`OCR状态` in (_utf8mb4'未提供',_utf8mb4'未处理',_utf8mb4'已识别',_utf8mb4'待校对',_utf8mb4'已校对',_utf8mb4'不适用'))),
  CONSTRAINT `chk_digital_resources_资源类型` CHECK ((`资源类型` in (_utf8mb4'影像',_utf8mb4'OCR文本',_utf8mb4'人工录入文本',_utf8mb4'校勘文本',_utf8mb4'其他')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='数字资源';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `edition_inheritances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `edition_inheritances` (
  `源古籍编号` varchar(40) NOT NULL COMMENT '承袭关系中作为来源版本的古籍编号。',
  `源版本名称` varchar(160) NOT NULL COMMENT '承袭关系中的来源版本名称，配合源古籍编号定位来源版本。',
  `承袭古籍编号` varchar(40) NOT NULL COMMENT '承袭关系中作为后继/承袭方的古籍编号。',
  `承袭版本名称` varchar(160) NOT NULL COMMENT '承袭关系中承袭方版本名称。',
  `承袭类型` varchar(32) DEFAULT NULL COMMENT '如刊刻承袭、抄写承袭、翻刻、改编、待考等；按项目统一。',
  `承袭年代` varchar(80) DEFAULT NULL COMMENT '版本承袭的年代文本；约略或尚未证实可空。',
  `承袭依据` text COMMENT '支持承袭判断的校勘、序跋或研究依据；存疑时注明。',
  PRIMARY KEY (`源古籍编号`,`源版本名称`,`承袭古籍编号`,`承袭版本名称`),
  KEY `fk_edition_inheritances_承袭版本` (`承袭古籍编号`,`承袭版本名称`),
  CONSTRAINT `fk_edition_inheritances_承袭版本` FOREIGN KEY (`承袭古籍编号`, `承袭版本名称`) REFERENCES `editions` (`古籍编号`, `版本名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_edition_inheritances_源版本` FOREIGN KEY (`源古籍编号`, `源版本名称`) REFERENCES `editions` (`古籍编号`, `版本名称`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='承袭';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_edition_inheritances_bi` BEFORE INSERT ON `edition_inheritances` FOR EACH ROW BEGIN
    IF NEW.`源古籍编号` = NEW.`承袭古籍编号`
       AND NEW.`源版本名称` = NEW.`承袭版本名称` THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '承袭关系不能指向自身版本';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_edition_inheritances_bu` BEFORE UPDATE ON `edition_inheritances` FOR EACH ROW BEGIN
    IF NEW.`源古籍编号` = NEW.`承袭古籍编号`
       AND NEW.`源版本名称` = NEW.`承袭版本名称` THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '承袭关系不能指向自身版本';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `edition_responsibilities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `edition_responsibilities` (
  `人物著录号` varchar(40) NOT NULL COMMENT '稳定人物著录标识，允许不同历史人物同名。',
  `古籍编号` varchar(40) NOT NULL COMMENT '全库唯一、稳定的古籍著录标识；不以可能重复的书名识别作品。',
  `版本名称` varchar(160) NOT NULL COMMENT '只要求在所属古籍中唯一，和古籍编号一起确定具体版本。',
  `责任类型` varchar(40) NOT NULL COMMENT '古籍层如作者、编者、注释者；版本层如刊刻者、抄写者、校勘者。',
  `核定状态` varchar(16) NOT NULL COMMENT '关系的考证状态；取值：待考、核验中、已确认、存疑、已否定。',
  `依据说明` text COMMENT '著述或版本责任认定的证据说明；未有依据可空，未核实勿写已确认。',
  PRIMARY KEY (`人物著录号`,`古籍编号`,`版本名称`,`责任类型`),
  KEY `fk_edition_responsibilities_版本` (`古籍编号`,`版本名称`),
  CONSTRAINT `fk_edition_responsibilities_历史人物` FOREIGN KEY (`人物著录号`) REFERENCES `historical_persons` (`人物著录号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_edition_responsibilities_版本` FOREIGN KEY (`古籍编号`, `版本名称`) REFERENCES `editions` (`古籍编号`, `版本名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_edition_responsibilities_依据` CHECK (((`核定状态` <> _utf8mb4'已确认') or ((`依据说明` is not null) and (char_length(trim(`依据说明`)) > 0)))),
  CONSTRAINT `chk_edition_responsibilities_核定状态` CHECK ((`核定状态` in (_utf8mb4'待考',_utf8mb4'核验中',_utf8mb4'已确认',_utf8mb4'存疑',_utf8mb4'已否定')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='版本责任';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `editions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `editions` (
  `古籍编号` varchar(40) NOT NULL COMMENT '该版本唯一所属古籍；古籍—版本为1:N。',
  `版本名称` varchar(160) NOT NULL COMMENT '只要求在所属古籍中唯一，和古籍编号一起确定具体版本。',
  `制作方式` varchar(24) NOT NULL COMMENT '说明版本形成方式；取值：刊本、抄本、稿本、整理本、其他。',
  `刊刻年代` varchar(80) DEFAULT NULL COMMENT '刊刻类版本的原始年代文字，允许约略或待考；非刊本可留空。',
  `抄写年代` varchar(80) DEFAULT NULL COMMENT '抄写类版本的原始年代文字，允许约略或待考；非抄本可留空。',
  `完整性说明` text COMMENT '该版本存缺、残佚、配补等说明；不假定卷册齐全。',
  `版式` varchar(200) DEFAULT NULL COMMENT '行款、版框或其他版本形式特点；以实际著录为准。',
  `著录备注` text COMMENT '版本级未能归入标准字段的简短著录说明。',
  PRIMARY KEY (`古籍编号`,`版本名称`),
  CONSTRAINT `fk_editions_古籍` FOREIGN KEY (`古籍编号`) REFERENCES `ancient_books` (`古籍编号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_editions_制作方式` CHECK ((`制作方式` in (_utf8mb4'刊本',_utf8mb4'抄本',_utf8mb4'稿本',_utf8mb4'整理本',_utf8mb4'其他')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='版本';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `event_correspondences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `event_correspondences` (
  `事件名称` varchar(200) NOT NULL COMMENT '历史事件的规范名称，全库唯一且非空，不以不同记载的异文分别命名同一历史事件。',
  `文本事件名称` varchar(200) NOT NULL COMMENT '文本事件的规范著录名称，全库唯一且非空；名称相同的原始事件描述仍须按文献语境核辨。',
  `对应判断` varchar(16) NOT NULL COMMENT '取值：同一、不同、待定；仅表示对应研究判断，不按姓名自动确认。',
  `核定状态` varchar(16) NOT NULL COMMENT '关系的考证状态；取值：待考、核验中、已确认、存疑、已否定。',
  `依据摘要` text COMMENT '判断人物/事件对应关系的证据摘要，尽量指向可核查的文献。',
  PRIMARY KEY (`事件名称`,`文本事件名称`),
  KEY `fk_event_correspondences_文本事件` (`文本事件名称`),
  CONSTRAINT `fk_event_correspondences_历史事件` FOREIGN KEY (`事件名称`) REFERENCES `historical_events` (`事件名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_event_correspondences_文本事件` FOREIGN KEY (`文本事件名称`) REFERENCES `textual_events` (`文本事件名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_event_correspondences_依据` CHECK (((`核定状态` <> _utf8mb4'已确认') or ((`依据摘要` is not null) and (char_length(trim(`依据摘要`)) > 0)))),
  CONSTRAINT `chk_event_correspondences_对应判断` CHECK ((`对应判断` in (_utf8mb4'同一',_utf8mb4'不同',_utf8mb4'待定'))),
  CONSTRAINT `chk_event_correspondences_核定状态` CHECK ((`核定状态` in (_utf8mb4'待考',_utf8mb4'核验中',_utf8mb4'已确认',_utf8mb4'存疑',_utf8mb4'已否定')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='事件对应';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `event_mentions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `event_mentions` (
  `文本事件名称` varchar(200) NOT NULL COMMENT '文本事件的规范著录名称，全库唯一且非空；名称相同的原始事件描述仍须按文献语境核辨。',
  `记载著录号` varchar(40) NOT NULL COMMENT '保留事件在这一条原始记载中的独立表述。',
  `记述序号` int NOT NULL COMMENT '同一文本事件在同一记载中的记述次序，正整数。',
  `当次事件角色` varchar(80) DEFAULT NULL COMMENT '该事件在文献中的主要叙述、背景事件等作用。',
  `记述状态` varchar(16) NOT NULL COMMENT '取值：明确、存疑、待考；反映具体记载的识读及判断状态。',
  `时间表达` varchar(160) DEFAULT NULL COMMENT '该条记载中对事件发生时间的原文或整理表达，不覆盖历史事件时间。',
  `地点表达` varchar(180) DEFAULT NULL COMMENT '该条记载中对地点的表达，不覆盖历史事件的核验地点。',
  `背景表达` text COMMENT '该条记载中表达的历史背景，可与其他文献不同。',
  PRIMARY KEY (`文本事件名称`,`记载著录号`,`记述序号`),
  KEY `fk_event_mentions_记载` (`记载著录号`),
  CONSTRAINT `fk_event_mentions_文本事件` FOREIGN KEY (`文本事件名称`) REFERENCES `textual_events` (`文本事件名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_event_mentions_记载` FOREIGN KEY (`记载著录号`) REFERENCES `records` (`记载著录号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_event_mentions_记述序号` CHECK ((`记述序号` > 0)),
  CONSTRAINT `chk_event_mentions_记述状态` CHECK ((`记述状态` in (_utf8mb4'明确',_utf8mb4'存疑',_utf8mb4'待考')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='事件记述';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_event_mentions_bu` BEFORE UPDATE ON `event_mentions` FOR EACH ROW BEGIN
    IF (
        OLD.`文本事件名称` <> NEW.`文本事件名称`
        OR OLD.`记载著录号` <> NEW.`记载著录号`
    )
    AND EXISTS (
        SELECT 1
        FROM `event_related_persons` AS p
        WHERE p.`文本事件名称` = OLD.`文本事件名称`
          AND p.`记载著录号` = OLD.`记载著录号`
    )
    AND NOT EXISTS (
        SELECT 1
        FROM `event_mentions` AS e
        WHERE e.`文本事件名称` = OLD.`文本事件名称`
          AND e.`记载著录号` = OLD.`记载著录号`
          AND e.`记述序号` <> OLD.`记述序号`
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'C05违约：修改事件记述会导致已有事件关涉人物失去对应记述';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_event_mentions_bd` BEFORE DELETE ON `event_mentions` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM `event_related_persons` AS p
        WHERE p.`文本事件名称` = OLD.`文本事件名称`
          AND p.`记载著录号` = OLD.`记载著录号`
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'C05违约：该事件记述仍被事件关涉人物引用，不能删除';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `event_participations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `event_participations` (
  `人物著录号` varchar(40) NOT NULL COMMENT '稳定人物著录标识，允许不同历史人物同名。',
  `事件名称` varchar(200) NOT NULL COMMENT '历史事件的规范名称，全库唯一且非空，不以不同记载的异文分别命名同一历史事件。',
  `参与角色` varchar(80) DEFAULT NULL COMMENT '人物参与现实事件的具体角色或身份。',
  `参与方式` varchar(200) DEFAULT NULL COMMENT '参与事件的具体方式说明。',
  PRIMARY KEY (`人物著录号`,`事件名称`),
  KEY `fk_event_participations_历史事件` (`事件名称`),
  CONSTRAINT `fk_event_participations_历史事件` FOREIGN KEY (`事件名称`) REFERENCES `historical_events` (`事件名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_event_participations_历史人物` FOREIGN KEY (`人物著录号`) REFERENCES `historical_persons` (`人物著录号`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='参与';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `event_related_persons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `event_related_persons` (
  `文本事件名称` varchar(200) NOT NULL COMMENT '文本事件的规范著录名称，全库唯一且非空；名称相同的原始事件描述仍须按文献语境核辨。',
  `记载著录号` varchar(40) NOT NULL COMMENT '人物出现及文本事件的共同记载语境；需额外核验事件确在此记载中被记述。',
  `文本人物著录号` varchar(40) NOT NULL COMMENT '文本人物对象的稳定著录号，不强行以原文称谓唯一标识。',
  `出现序号` int NOT NULL COMMENT '精确关联人物出现，避免把同一人物多次出现混为一条。',
  `人物角色` varchar(80) DEFAULT NULL COMMENT '该文本人物在此记载所述事件中的角色；文献依据不足、角色暂无法判定时允许 NULL，不强行推定。',
  PRIMARY KEY (`文本事件名称`,`记载著录号`,`文本人物著录号`,`出现序号`),
  KEY `fk_event_related_persons_记载` (`记载著录号`),
  KEY `fk_event_related_persons_人物出现` (`文本人物著录号`,`记载著录号`,`出现序号`),
  CONSTRAINT `fk_event_related_persons_人物出现` FOREIGN KEY (`文本人物著录号`, `记载著录号`, `出现序号`) REFERENCES `person_occurrences` (`文本人物著录号`, `记载著录号`, `出现序号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_event_related_persons_文本事件` FOREIGN KEY (`文本事件名称`) REFERENCES `textual_events` (`文本事件名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_event_related_persons_记载` FOREIGN KEY (`记载著录号`) REFERENCES `records` (`记载著录号`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='事件关涉人物';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_event_related_persons_bi` BEFORE INSERT ON `event_related_persons` FOR EACH ROW BEGIN
    -- 检查出现序号必须为正整数
    IF NEW.`出现序号` <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '出现序号必须大于0';
    END IF;

    -- C05：检查同一文本事件在同一记载中是否存在事件记述
    IF NOT EXISTS (
        SELECT 1
        FROM `event_mentions` AS e
        WHERE e.`文本事件名称` = NEW.`文本事件名称`
          AND e.`记载著录号` = NEW.`记载著录号`
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'C05 违约：该文本事件尚未在指定记载中建立事件记述';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_event_related_persons_bu` BEFORE UPDATE ON `event_related_persons` FOR EACH ROW BEGIN
    -- 检查出现序号必须为正整数
    IF NEW.`出现序号` <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '出现序号必须大于0';
    END IF;

    -- C05：检查同一文本事件在同一记载中是否存在事件记述
    IF NOT EXISTS (
        SELECT 1
        FROM `event_mentions` AS e
        WHERE e.`文本事件名称` = NEW.`文本事件名称`
          AND e.`记载著录号` = NEW.`记载著录号`
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'C05 违约：该文本事件尚未在指定记载中建立事件记述';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `historical_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `historical_events` (
  `事件名称` varchar(200) NOT NULL COMMENT '历史事件的规范名称，全库唯一且非空，不以不同记载的异文分别命名同一历史事件。',
  `发生时间` varchar(120) DEFAULT NULL COMMENT '核验后的历史事件时间，可为年号或约略表达；未知时空。',
  `排序纪年` int DEFAULT NULL COMMENT '事件起始公元纪年，公元前记为负数；供按时间排序使用，无明确纪年者留空。',
  `发生地点` varchar(180) DEFAULT NULL COMMENT '核验后的现实发生地点；不同记载的地点差异仍保留在事件记述。',
  `事件背景` text COMMENT '整理后的事件背景说明，不能替代原始文献证据。',
  `事件类型` varchar(50) DEFAULT NULL COMMENT '历史事件类别；可根据需求细化，不能据此确定事件唯一性。',
  `事件内容` text COMMENT '经考证归纳的现实事件内容，与“记载·原文内容”区分。',
  PRIMARY KEY (`事件名称`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='历史事件';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `historical_person_aliases`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `historical_person_aliases` (
  `人物著录号` varchar(40) NOT NULL COMMENT '稳定人物著录标识，允许不同历史人物同名。',
  `名号` varchar(100) NOT NULL COMMENT '一个具体的字、号、别名、异体字、室名或谥号；同一人可多条。',
  `名号类型` varchar(20) NOT NULL COMMENT '取值：字、号、别名、异体字、室名、谥号、其他；为复合主键组成字段，不得为空。',
  PRIMARY KEY (`人物著录号`,`名号`,`名号类型`),
  CONSTRAINT `fk_historical_person_aliases_历史人物` FOREIGN KEY (`人物著录号`) REFERENCES `historical_persons` (`人物著录号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_historical_person_aliases_名号类型` CHECK ((`名号类型` in (_utf8mb4'字',_utf8mb4'号',_utf8mb4'别名',_utf8mb4'异体字',_utf8mb4'室名',_utf8mb4'谥号',_utf8mb4'其他')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='历史人物名号';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `historical_persons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `historical_persons` (
  `人物著录号` varchar(40) NOT NULL COMMENT '稳定人物著录标识，允许不同历史人物同名。',
  `正名` varchar(100) DEFAULT NULL COMMENT '历史人物的规范名称，不能设 UNIQUE；来源不确切时可空。',
  `朝代` varchar(40) DEFAULT NULL COMMENT '人物所属朝代或主要活动时期，可为约略文字。',
  `生卒年代` varchar(80) DEFAULT NULL COMMENT '出生与卒年的文本范围，如“约1560—1620”“生卒未详”；未知时优先留空。',
  `籍贯` varchar(150) DEFAULT NULL COMMENT '古地名原文或规范地名，来源待核实可空。',
  `身份` varchar(100) DEFAULT NULL COMMENT '职业、官职或其他身份概述，允许缺失。',
  PRIMARY KEY (`人物著录号`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='历史人物';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `person_correspondences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `person_correspondences` (
  `人物著录号` varchar(40) NOT NULL COMMENT '稳定人物著录标识，允许不同历史人物同名。',
  `文本人物著录号` varchar(40) NOT NULL COMMENT '文本人物对象的稳定著录号，不强行以原文称谓唯一标识。',
  `对应判断` varchar(16) NOT NULL COMMENT '取值：同一、不同、待定；仅表示对应研究判断，不按姓名自动确认。',
  `核定状态` varchar(16) NOT NULL COMMENT '关系的考证状态；取值：待考、核验中、已确认、存疑、已否定。',
  `依据摘要` text COMMENT '判断人物/事件对应关系的证据摘要，尽量指向可核查的文献。',
  PRIMARY KEY (`人物著录号`,`文本人物著录号`),
  KEY `fk_person_correspondences_文本人物` (`文本人物著录号`),
  CONSTRAINT `fk_person_correspondences_历史人物` FOREIGN KEY (`人物著录号`) REFERENCES `historical_persons` (`人物著录号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_person_correspondences_文本人物` FOREIGN KEY (`文本人物著录号`) REFERENCES `textual_persons` (`文本人物著录号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_person_correspondences_依据` CHECK (((`核定状态` <> _utf8mb4'已确认') or ((`依据摘要` is not null) and (char_length(trim(`依据摘要`)) > 0)))),
  CONSTRAINT `chk_person_correspondences_对应判断` CHECK ((`对应判断` in (_utf8mb4'同一',_utf8mb4'不同',_utf8mb4'待定'))),
  CONSTRAINT `chk_person_correspondences_核定状态` CHECK ((`核定状态` in (_utf8mb4'待考',_utf8mb4'核验中',_utf8mb4'已确认',_utf8mb4'存疑',_utf8mb4'已否定')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人物对应';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `person_occurrences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `person_occurrences` (
  `文本人物著录号` varchar(40) NOT NULL COMMENT '文本人物对象的稳定著录号，不强行以原文称谓唯一标识。',
  `记载著录号` varchar(40) NOT NULL COMMENT '标识文本人物的本次出现位于哪一条记载。',
  `出现序号` int NOT NULL COMMENT '同一文本人物、同一条记载中的出现序号，正整数。',
  `当次称谓` varchar(160) DEFAULT NULL COMMENT '该次原文出现的称呼，不与文本人物规范称谓强行一致。',
  `当次角色` varchar(80) DEFAULT NULL COMMENT '文本人物在该次记载中的叙述角色。',
  `文本位置说明` varchar(180) DEFAULT NULL COMMENT '原文中段落或语句的位置描述，可与页叶出处结合。',
  PRIMARY KEY (`文本人物著录号`,`记载著录号`,`出现序号`),
  KEY `fk_person_occurrences_记载` (`记载著录号`),
  CONSTRAINT `fk_person_occurrences_文本人物` FOREIGN KEY (`文本人物著录号`) REFERENCES `textual_persons` (`文本人物著录号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_person_occurrences_记载` FOREIGN KEY (`记载著录号`) REFERENCES `records` (`记载著录号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_person_occurrences_出现序号` CHECK ((`出现序号` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人物出现';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `record_edition_sources`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `record_edition_sources` (
  `记载著录号` varchar(40) NOT NULL COMMENT '需要定位具体出处的原始记载。',
  `古籍编号` varchar(40) NOT NULL COMMENT '全库唯一、稳定的古籍著录标识；不以可能重复的书名识别作品。',
  `版本名称` varchar(160) NOT NULL COMMENT '只要求在所属古籍中唯一，和古籍编号一起确定具体版本。',
  `定位序号` int NOT NULL COMMENT '相同记载与同一版本/卷册组合内的定位序号，正整数。',
  `起始页叶` varchar(40) DEFAULT NULL COMMENT '页码或叶码起点，可写“卷上十叶a”“第12页”等，不限整数；未知可空。',
  `结束页叶` varchar(40) DEFAULT NULL COMMENT '页码或叶码终点，可不填；填写时与起点采用一致的编号体例。',
  `位置类型` varchar(30) DEFAULT NULL COMMENT '取值：正文、序跋、目录、注文、附录、其他，标明出处所属的文献位置。',
  PRIMARY KEY (`记载著录号`,`古籍编号`,`版本名称`,`定位序号`),
  KEY `fk_record_edition_sources_版本` (`古籍编号`,`版本名称`),
  CONSTRAINT `fk_record_edition_sources_版本` FOREIGN KEY (`古籍编号`, `版本名称`) REFERENCES `editions` (`古籍编号`, `版本名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_record_edition_sources_记载` FOREIGN KEY (`记载著录号`) REFERENCES `records` (`记载著录号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_record_edition_sources_位置类型` CHECK (((`位置类型` is null) or (`位置类型` in (_utf8mb4'正文',_utf8mb4'序跋',_utf8mb4'目录',_utf8mb4'注文',_utf8mb4'附录',_utf8mb4'其他')))),
  CONSTRAINT `chk_record_edition_sources_定位序号` CHECK ((`定位序号` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='记载版本出处';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_record_edition_sources_bi` BEFORE INSERT ON `record_edition_sources` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM `record_volume_sources` AS r
        WHERE r.`记载著录号` = NEW.`记载著录号`
          AND r.`古籍编号` = NEW.`古籍编号`
          AND r.`版本名称` = NEW.`版本名称`
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'C04违约：该记载在此版本已有卷册级出处，不应重复登记版本级出处';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_record_edition_sources_bu` BEFORE UPDATE ON `record_edition_sources` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM `record_volume_sources` AS r
        WHERE r.`记载著录号` = NEW.`记载著录号`
          AND r.`古籍编号` = NEW.`古籍编号`
          AND r.`版本名称` = NEW.`版本名称`
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'C04违约：该记载在此版本已有卷册级出处，不应重复登记版本级出处';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `record_interpretations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `record_interpretations` (
  `记载著录号` varchar(40) NOT NULL COMMENT '对应被研究解读的原始记载。',
  `解读序号` int NOT NULL COMMENT '同一条记载内从1开始的正整数；用于允许多位研究者或多条不同解释。',
  `研究者署名` varchar(120) DEFAULT NULL COMMENT '发表解读的研究者或署名；未署名可空。',
  `发表出处` varchar(300) DEFAULT NULL COMMENT '文献、论文或其他可追踪的解释来源；未知时空。',
  `发表年份` varchar(40) DEFAULT NULL COMMENT '研究解释的发表年原样表达；约略可用文本，未知为空。',
  `解读内容` text NOT NULL COMMENT '研究者对原文记载的分析、释义或学术观点，属于必填内容，不能为空或仅有空白字符；不得写作已核实的历史事实。',
  `核验状态` varchar(16) NOT NULL COMMENT '研究解读的核验流程；取值：未核验、核验中、已核验、存疑。',
  PRIMARY KEY (`记载著录号`,`解读序号`),
  CONSTRAINT `fk_record_interpretations_记载` FOREIGN KEY (`记载著录号`) REFERENCES `records` (`记载著录号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_record_interpretations_核验状态` CHECK ((`核验状态` in (_utf8mb4'未核验',_utf8mb4'核验中',_utf8mb4'已核验',_utf8mb4'存疑'))),
  CONSTRAINT `chk_record_interpretations_解读内容` CHECK (regexp_like(`解读内容`,_utf8mb4'[^[:space:]]')),
  CONSTRAINT `chk_record_interpretations_解读序号` CHECK ((`解读序号` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='记载解读';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `record_volume_sources`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `record_volume_sources` (
  `记载著录号` varchar(40) NOT NULL COMMENT '需要定位具体卷册出处的原始记载。',
  `古籍编号` varchar(40) NOT NULL COMMENT '全库唯一、稳定的古籍著录标识；不以可能重复的书名识别作品。',
  `版本名称` varchar(160) NOT NULL COMMENT '只要求在所属古籍中唯一，和古籍编号一起确定具体版本。',
  `卷次` varchar(40) NOT NULL COMMENT '卷次或卷册标识，如“卷一”“卷末”；仅在同一版本内唯一，不应机械转成整数。',
  `定位序号` int NOT NULL COMMENT '相同记载与同一版本/卷册组合内的定位序号，正整数。',
  `起始页叶` varchar(40) DEFAULT NULL COMMENT '页码或叶码起点，可写“卷上十叶a”“第12页”等，不限整数；未知可空。',
  `结束页叶` varchar(40) DEFAULT NULL COMMENT '页码或叶码终点，可不填；填写时与起点采用一致的编号体例。',
  `位置类型` varchar(30) DEFAULT NULL COMMENT '取值：正文、序跋、目录、注文、附录、其他，标明出处所属的文献位置。',
  PRIMARY KEY (`记载著录号`,`古籍编号`,`版本名称`,`卷次`,`定位序号`),
  KEY `fk_record_volume_sources_卷册` (`古籍编号`,`版本名称`,`卷次`),
  CONSTRAINT `fk_record_volume_sources_卷册` FOREIGN KEY (`古籍编号`, `版本名称`, `卷次`) REFERENCES `volumes` (`古籍编号`, `版本名称`, `卷次`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_record_volume_sources_记载` FOREIGN KEY (`记载著录号`) REFERENCES `records` (`记载著录号`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_record_volume_sources_位置类型` CHECK (((`位置类型` is null) or (`位置类型` in (_utf8mb4'正文',_utf8mb4'序跋',_utf8mb4'目录',_utf8mb4'注文',_utf8mb4'附录',_utf8mb4'其他')))),
  CONSTRAINT `chk_record_volume_sources_定位序号` CHECK ((`定位序号` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='记载卷册出处';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_record_volume_sources_bi` BEFORE INSERT ON `record_volume_sources` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM `record_edition_sources` AS r
        WHERE r.`记载著录号` = NEW.`记载著录号`
          AND r.`古籍编号` = NEW.`古籍编号`
          AND r.`版本名称` = NEW.`版本名称`
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'C04违约：该记载在此版本已有版本级出处，不应重复登记卷册级出处';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_record_volume_sources_bu` BEFORE UPDATE ON `record_volume_sources` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM `record_edition_sources` AS r
        WHERE r.`记载著录号` = NEW.`记载著录号`
          AND r.`古籍编号` = NEW.`古籍编号`
          AND r.`版本名称` = NEW.`版本名称`
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'C04违约：该记载在此版本已有版本级出处，不应重复登记卷册级出处';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `records` (
  `记载著录号` varchar(40) NOT NULL COMMENT '用于独立标识一条记载；即使原文相同或异文并存，也不能合并。',
  `记载类型` varchar(32) DEFAULT NULL COMMENT '记载所属类别；取值：人物、事件、其他。',
  `原文内容` text COMMENT '原文记载内容；仅有影像、尚未转写时可以为空，不用研究解释填充。',
  `文本校验状态` varchar(16) NOT NULL DEFAULT '未校验' COMMENT '取值：未校验、校验中、已校验、存在疑误；默认“未校验”。',
  PRIMARY KEY (`记载著录号`),
  CONSTRAINT `chk_records_文本校验状态` CHECK ((`文本校验状态` in (_utf8mb4'未校验',_utf8mb4'校验中',_utf8mb4'已校验',_utf8mb4'存在疑误'))),
  CONSTRAINT `chk_records_记载类型` CHECK (((`记载类型` is null) or (`记载类型` in (_utf8mb4'人物',_utf8mb4'事件',_utf8mb4'其他'))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='记载';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `repositories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `repositories` (
  `藏所名称` varchar(160) NOT NULL COMMENT '藏所的规范名称，全库唯一且非空；不同机构应采用可区分的正式著录名称。',
  `藏所类型` varchar(40) DEFAULT NULL COMMENT '如图书馆、档案馆、私人收藏、其他；允许待考不填。',
  `所在地` varchar(200) DEFAULT NULL COMMENT '藏所所在地域文字，未详留空。',
  PRIMARY KEY (`藏所名称`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='藏所';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resource_edition_coverage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resource_edition_coverage` (
  `资源名称` varchar(180) NOT NULL COMMENT '有覆盖范围的数字资源标识。',
  `古籍编号` varchar(40) NOT NULL COMMENT '资源对应版本所属的古籍编号。',
  `版本名称` varchar(160) NOT NULL COMMENT '只要求在所属古籍中唯一，和古籍编号一起确定具体版本。',
  `覆盖序号` int NOT NULL COMMENT '资源与具体版本/卷册组合内的覆盖序号，正整数。',
  `起始页叶` varchar(40) DEFAULT NULL COMMENT '页码或叶码起点，可写“卷上十叶a”“第12页”等，不限整数；未知可空。',
  `结束页叶` varchar(40) DEFAULT NULL COMMENT '页码或叶码终点，可不填；填写时与起点采用一致的编号体例。',
  `覆盖说明` text COMMENT '数字资源只覆盖部分范围、缺页或识别质量等说明。',
  PRIMARY KEY (`资源名称`,`古籍编号`,`版本名称`,`覆盖序号`),
  KEY `fk_resource_edition_coverage_版本` (`古籍编号`,`版本名称`),
  CONSTRAINT `fk_resource_edition_coverage_数字资源` FOREIGN KEY (`资源名称`) REFERENCES `digital_resources` (`资源名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_resource_edition_coverage_版本` FOREIGN KEY (`古籍编号`, `版本名称`) REFERENCES `editions` (`古籍编号`, `版本名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_resource_edition_coverage_覆盖序号` CHECK ((`覆盖序号` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='资源版本覆盖';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resource_volume_coverage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resource_volume_coverage` (
  `资源名称` varchar(180) NOT NULL COMMENT '与指定卷册发生覆盖关系的数字资源。',
  `古籍编号` varchar(40) NOT NULL COMMENT '全库唯一、稳定的古籍著录标识；不以可能重复的书名识别作品。',
  `版本名称` varchar(160) NOT NULL COMMENT '只要求在所属古籍中唯一，和古籍编号一起确定具体版本。',
  `卷次` varchar(40) NOT NULL COMMENT '资源所覆盖的指定版本内的卷次。',
  `覆盖序号` int NOT NULL COMMENT '资源与具体版本/卷册组合内的覆盖序号，正整数。',
  `起始页叶` varchar(40) DEFAULT NULL COMMENT '页码或叶码起点，可写“卷上十叶a”“第12页”等，不限整数；未知可空。',
  `结束页叶` varchar(40) DEFAULT NULL COMMENT '页码或叶码终点，可不填；填写时与起点采用一致的编号体例。',
  `覆盖说明` text COMMENT '数字资源只覆盖部分范围、缺页或识别质量等说明。',
  PRIMARY KEY (`资源名称`,`古籍编号`,`版本名称`,`卷次`,`覆盖序号`),
  KEY `fk_resource_volume_coverage_卷册` (`古籍编号`,`版本名称`,`卷次`),
  CONSTRAINT `fk_resource_volume_coverage_卷册` FOREIGN KEY (`古籍编号`, `版本名称`, `卷次`) REFERENCES `volumes` (`古籍编号`, `版本名称`, `卷次`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_resource_volume_coverage_数字资源` FOREIGN KEY (`资源名称`) REFERENCES `digital_resources` (`资源名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_resource_volume_coverage_覆盖序号` CHECK ((`覆盖序号` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='资源卷册覆盖';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `textual_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `textual_events` (
  `文本事件名称` varchar(200) NOT NULL COMMENT '文本事件的规范著录名称，全库唯一且非空；名称相同的原始事件描述仍须按文献语境核辨。',
  `事件类型` varchar(50) DEFAULT NULL COMMENT '历史事件类别；可根据需求细化，不能据此确定事件唯一性。',
  PRIMARY KEY (`文本事件名称`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='文本事件';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `textual_persons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `textual_persons` (
  `文本人物著录号` varchar(40) NOT NULL COMMENT '文本人物对象的稳定著录号，不强行以原文称谓唯一标识。',
  `规范称谓` varchar(160) DEFAULT NULL COMMENT '归并后的文献人物称谓；同名不自动认定为同一历史人物。',
  `人物类别` varchar(40) DEFAULT NULL COMMENT '如真实人物称谓、泛称、存疑对象等，按项目口径统一。',
  `身份描述` varchar(255) DEFAULT NULL COMMENT '文献对该人物身份的概述，未经核验不等同真实身份。',
  `朝代描述` varchar(80) DEFAULT NULL COMMENT '文本所声称人物时代的表达，未确定可空。',
  PRIMARY KEY (`文本人物著录号`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='文本人物';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `volumes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `volumes` (
  `古籍编号` varchar(40) NOT NULL COMMENT '该卷册所属版本的古籍部分主键。',
  `版本名称` varchar(160) NOT NULL COMMENT '与古籍编号一起标识所属版本。',
  `卷次` varchar(40) NOT NULL COMMENT '卷次或卷册标识，如“卷一”“卷末”；仅在同一版本内唯一，不应机械转成整数。',
  `卷名` varchar(120) DEFAULT NULL COMMENT '该版本内此卷的卷名，允许没有独立卷名。',
  `存佚状态` varchar(16) DEFAULT NULL COMMENT '取值：存、佚、残、待考；无法判断时填“待考”。',
  `缺失说明` text COMMENT '缺页、缺卷或残损的具体范围；完整卷可空。',
  PRIMARY KEY (`古籍编号`,`版本名称`,`卷次`),
  CONSTRAINT `fk_volumes_版本` FOREIGN KEY (`古籍编号`, `版本名称`) REFERENCES `editions` (`古籍编号`, `版本名称`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_volumes_存佚状态` CHECK (((`存佚状态` is null) or (`存佚状态` in (_utf8mb4'存',_utf8mb4'佚',_utf8mb4'残',_utf8mb4'待考'))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='卷册';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

