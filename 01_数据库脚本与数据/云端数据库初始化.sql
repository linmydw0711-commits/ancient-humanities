-- 云端数据库初始化脚本（MySQL 8 / 云 MySQL 通用）
-- 不含 CREATE DATABASE 与 USE 语句：请先创建/选择目标库后再执行本文件。
-- 用法示例：mysql -h <HOST> -P <PORT> -u <USER> -p --ssl-mode=REQUIRED <库名> < 云端数据库初始化.sql
-- MySQL dump 10.13  Distrib 26.7.0, for macos15 (arm64)
--
-- Host: 127.0.0.1    Database: ancient_humanities_db
-- ------------------------------------------------------
-- Server version	26.7.0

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

--
-- Table structure for table `ancient_book_aliases`
--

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

--
-- Dumping data for table `ancient_book_aliases`
--

LOCK TABLES `ancient_book_aliases` WRITE;
/*!40000 ALTER TABLE `ancient_book_aliases` DISABLE KEYS */;
INSERT INTO `ancient_book_aliases` VALUES ('AB001','太史公书'),('AB001','太史公记'),('AB002','通鉴'),('AB003','纲目'),('AB005','梦溪'),('AB006','水经'),('AB007','世说'),('AB008','昭明文选'),('AB009','广记'),('AB010','鲁论');
/*!40000 ALTER TABLE `ancient_book_aliases` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ancient_books`
--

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

--
-- Dumping data for table `ancient_books`
--

LOCK TABLES `ancient_books` WRITE;
/*!40000 ALTER TABLE `ancient_books` DISABLE KEYS */;
INSERT INTO `ancient_books` VALUES ('AB001','史记','纪传体通史','西汉',130,'以本纪、表、书、世家、列传构成纪传体通史，记录上古至汉武帝时期的历史。'),('AB002','资治通鉴','编年体通史','北宋',294,'以编年体方式记述战国至五代的历史，兼具史事叙述与政治鉴戒意义。'),('AB003','本草纲目','药物学著作','明代',52,'系统整理药物知识，按纲目分类记述药物名称、释名、集解、气味与主治等内容。'),('AB004','天工开物','科技著作','明代',18,'记述农业、纺织、冶铸、陶瓷等生产技术，是研究中国古代科技史的重要文献。'),('AB005','梦溪笔谈','笔记著作','北宋',30,'汇集沈括对自然科学、工程技术、历史掌故与社会生活的观察和记录。'),('AB006','水经注','地理著作','北魏',40,'以水道为纲，补充河流水系、沿岸地理、历史遗迹与地方风物等信息。'),('AB007','世说新语','志人笔记','南朝宋',3,'记录汉末至东晋士族人物言行与轶事，反映魏晋社会风貌。'),('AB008','文选','文学总集','南朝梁',60,'由萧统主持编选，收录先秦至梁代多种文体作品，是重要的文学总集。'),('AB009','太平广记','类书／小说总集','北宋',500,'分类汇辑神仙、异人、报应、精怪、传奇等故事，保存大量古代小说资料。'),('AB010','论语','儒家经典','春秋战国至汉初',NULL,'记录孔子及其弟子的言行思想，文本经历长期传承与整理，篇章体例因版本而异。');
/*!40000 ALTER TABLE `ancient_books` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `authorship_responsibilities`
--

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

--
-- Dumping data for table `authorship_responsibilities`
--

LOCK TABLES `authorship_responsibilities` WRITE;
/*!40000 ALTER TABLE `authorship_responsibilities` DISABLE KEYS */;
INSERT INTO `authorship_responsibilities` VALUES ('HP001','AB001','作者','已确认','《史记·太史公自序》自述撰述始末，历代书目均题司马迁撰，可据以核定。'),('HP002','AB001','注释者','核验中','裴骃《集解》为《史记》三家注之一，注文随《史记》流传。'),('HP003','AB001','注释者','核验中','司马贞《索隐》为《史记》三家注之一，注文随《史记》流传。'),('HP004','AB001','注释者','核验中','张守节《正义》为《史记》三家注之一，注文随《史记》流传。'),('HP005','AB002','编者','已确认','《资治通鉴》卷首进书表及《宋史·司马光传》均记其主修之事。'),('HP006','AB002','注释者','已确认','胡三省《资治通鉴音注》附《通鉴》而行，元刊本即题“音注”。'),('HP007','AB003','作者','已确认','《本草纲目》卷首王世贞序及《明史·方伎传》可证李时珍撰述之责。'),('HP008','AB004','作者','已确认','《天工开物》自序自署“奉新宋应星”，崇祯初刊本卷端题名可据。'),('HP009','AB005','作者','已确认','《梦溪笔谈》自序及《宋史·沈括传》可据以核定著述之责。'),('HP010','AB006','作者','已确认','《水经注》卷首序例及历代书目题郦道元注，可据以核定。'),('HP011','AB007','编者','已确认','《宋书·宗室传》记刘义庆招聚文学之士纂辑，具体执笔者尚可考。'),('HP012','AB008','编者','已确认','《梁书·昭明太子传》记其主持选录诗文之事。'),('HP013','AB009','编者','已确认','《太平广记》卷首进书衔名题“李昉等”，可证其监修之责。'),('HP014','AB010','传统归属','存疑','《论语》为孔门弟子及再传弟子记录纂辑，孔子为言说主体而非唯一著者，传统归属存疑。'),('HP015','AB010','注释者','核验中','何晏《论语集解》为《论语》重要注本，清代阮元刻本收录。'),('HP020','AB006','笺注者','核验中','朱谋㙔《水经注笺》为明代重要注本。'),('HP040','AB009','编纂者','已确认','《太平广记》为北宋太平兴国年间李昉等奉敕编纂，扈蒙预修，见《宋史》本传及进书诸臣衔名。');
/*!40000 ALTER TABLE `authorship_responsibilities` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `collections`
--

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

--
-- Dumping data for table `collections`
--

LOCK TABLES `collections` WRITE;
/*!40000 ALTER TABLE `collections` DISABLE KEYS */;
INSERT INTO `collections` VALUES ('AB001','中华书局1959年点校本','南京图书馆',NULL,'完好','购入'),('AB001','南宋庆元间建安黄善夫家塾刻三家注本','国家图书馆','1931年','残缺，卷一百二十一至卷一百二十五为抄配','拨交'),('AB001','明嘉靖间王延喆覆宋刻本','上海图书馆','1956年','基本完好，间有虫蛀','购入'),('AB002','中华书局1956年点校本','浙江图书馆','1998年','完好','购入'),('AB002','元刊胡三省音注本','南京图书馆','1965年','基本完好，缺卷首序例及目录','购入'),('AB002','宋刊本','上海图书馆','1954年','残缺，缺卷一百七十六以下','拨交'),('AB003','人民卫生出版社整理本','北京大学图书馆','2005年','完好','购入'),('AB003','江西重刊本','浙江图书馆','1979年','残缺，缺卷四十七至卷四十九','购入'),('AB003','金陵初刻本','南京图书馆','1952年','基本完好，卷首有抄配叶','移交'),('AB004','上海古籍出版社整理本','国家图书馆',NULL,'完好','购入'),('AB004','崇祯十年初刊本','浙江图书馆','1958年','残缺，卷十三至卷十五配补','购入'),('AB004','日本江户时期翻刻本','北京大学图书馆','1936年','基本完好，间有日文训点','购入'),('AB005','中华书局校证本','上海图书馆',NULL,'完好','购入'),('AB005','元大德九年东山书院刻本','北京大学图书馆','1953年','基本完好，卷二十六末叶残','调拨'),('AB005','明正统《道藏》本','国家图书馆','1926年','完好','购入'),('AB006','中华书局《水经注校证》','南京图书馆','2001年','完好','购入'),('AB006','南宋初期残宋本','国家图书馆','1949年','残缺，存七册十二卷','移交'),('AB006','明万历四十三年朱谋㙔《水经注笺》','上海图书馆','1957年','残缺，缺卷三十四以下','购入'),('AB007','中华书局校笺本','浙江图书馆','1996年','完好','购入'),('AB007','南宋绍兴八年董弅刻本','上海图书馆','1951年','基本完好，卷下末三叶配补','移交'),('AB007','明嘉趣堂刻本','南京图书馆','1974年','基本完好，间有抄配','购入'),('AB008','上海古籍出版社《文选》标点本','北京大学图书馆','2003年','完好','购入'),('AB008','南宋淳熙八年尤袤刻本','南京图书馆','1955年','基本完好，卷五十九以后有补版','拨交'),('AB008','清嘉庆十四年胡克家覆刻宋尤袤本','浙江图书馆','1962年','基本完好，间有同治间修版叶','购入'),('AB009','中华书局1961年点校本','国家图书馆','1985年','完好','购入'),('AB009','明嘉靖四十五年谈恺刻本','浙江图书馆','1950年','残缺，卷二百四十六至卷二百五十配补','移交'),('AB009','清抄本','北京大学图书馆','1938年','残缺，缺卷四百八十一至卷五百','捐赠'),('AB010','中华书局整理本','上海图书馆',NULL,'完好','购入'),('AB010','宋蜀大字本','北京大学图书馆','1935年','残缺，存十卷','购入'),('AB010','清阮元刻十三经注疏本','国家图书馆','1929年','基本完好，间有道光间修版','购入');
/*!40000 ALTER TABLE `collections` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `digital_resources`
--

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

--
-- Dumping data for table `digital_resources`
--

LOCK TABLES `digital_resources` WRITE;
/*!40000 ALTER TABLE `digital_resources` DISABLE KEYS */;
INSERT INTO `digital_resources` VALUES ('《史记》中华书局点校本卷六校勘记','校勘文本','archive://demo/shiji-jiaokan-006','已校对','TXT'),('《本草纲目》金陵本卷首书影归档包','其他','archive://demo/bcgm-jinling-front.zip','未处理','ZIP'),('《论语》中华书局整理本全文录入','人工录入文本','archive://demo/lunyu-zhonghua-full','未提供','TXT'),('《资治通鉴》宋刊本卷六十五书影','影像','archive://demo/zztj-song-065','不适用','JPG'),('RES-AB001-IMG','影像','file:///data/digitlib/ancient/AB001/E01/images/AB001-E01.pdf','不适用','PDF'),('RES-AB001-TXT','校勘文本','file:///data/digitlib/ancient/AB001/E03/text/AB001-E03.txt','已校对','TXT'),('RES-AB002-IMG','影像','file:///data/digitlib/ancient/AB002/E01/images/AB002-E01.pdf','不适用','PDF'),('RES-AB002-TXT','OCR文本','file:///data/digitlib/ancient/AB002/E03/text/AB002-E03.xml','待校对','XML'),('RES-AB003-IMG','影像','file:///data/digitlib/ancient/AB003/E01/images/AB003-E01.pdf','不适用','PDF'),('RES-AB003-TXT','校勘文本','file:///data/digitlib/ancient/AB003/E03/text/AB003-E03.txt','已识别','TXT'),('RES-AB004-IMG','影像','file:///data/digitlib/ancient/AB004/E01/images/AB004-E01.pdf','不适用','PDF'),('RES-AB004-TXT','OCR文本','file:///data/digitlib/ancient/AB004/E03/text/AB004-E03.xml','已校对','XML'),('RES-AB005-IMG','影像','file:///data/digitlib/ancient/AB005/E01/images/AB005-E01.pdf','不适用','PDF'),('RES-AB005-TXT','校勘文本','file:///data/digitlib/ancient/AB005/E03/text/AB005-E03.txt','待校对','TXT'),('RES-AB006-IMG','影像','file:///data/digitlib/ancient/AB006/E01/images/AB006-E01.pdf','不适用','PDF'),('RES-AB006-TXT','OCR文本','file:///data/digitlib/ancient/AB006/E03/text/AB006-E03.xml','已识别','XML'),('RES-AB007-IMG','影像','file:///data/digitlib/ancient/AB007/E01/images/AB007-E01.pdf','不适用','PDF'),('RES-AB007-TXT','校勘文本','file:///data/digitlib/ancient/AB007/E03/text/AB007-E03.txt','已校对','TXT'),('RES-AB008-IMG','影像','file:///data/digitlib/ancient/AB008/E01/images/AB008-E01.pdf','不适用','PDF'),('RES-AB008-TXT','OCR文本','file:///data/digitlib/ancient/AB008/E03/text/AB008-E03.xml','待校对','XML'),('RES-AB009-IMG','影像','file:///data/digitlib/ancient/AB009/E01/images/AB009-E01.pdf','不适用','PDF'),('RES-AB009-TXT','校勘文本','file:///data/digitlib/ancient/AB009/E03/text/AB009-E03.txt','已识别','TXT'),('RES-AB010-IMG','影像','file:///data/digitlib/ancient/AB010/E01/images/AB010-E01.pdf','不适用','PDF'),('RES-AB010-TXT','OCR文本','file:///data/digitlib/ancient/AB010/E03/text/AB010-E03.xml','已校对','XML');
/*!40000 ALTER TABLE `digital_resources` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `edition_inheritances`
--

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

--
-- Dumping data for table `edition_inheritances`
--

LOCK TABLES `edition_inheritances` WRITE;
/*!40000 ALTER TABLE `edition_inheritances` DISABLE KEYS */;
INSERT INTO `edition_inheritances` VALUES ('AB001','南宋庆元间建安黄善夫家塾刻三家注本','AB001','明嘉靖间王延喆覆宋刻本','待考',NULL,'王延喆本行款与黄善夫本相近，然牌记、刻工名不同，是否径以黄善夫本为底本尚无确证，暂标待考。'),('AB001','明嘉靖间王延喆覆宋刻本','AB001','中华书局1959年点校本','参校','1959年','点校本校勘记多处引用王延喆本，属参校系统，非底本。'),('AB002','元刊胡三省音注本','AB002','中华书局1956年点校本','点校底本','1956年','点校本以胡三省音注本为工作底本，参校宋刊本。'),('AB003','金陵初刻本','AB003','江西重刊本','待考',NULL,'江西重刊本行款近金陵本而附图增刻，序跋未言所据底本，直接承袭关系尚未证实，暂标待考。'),('AB004','崇祯十年初刊本','AB004','日本江户时期翻刻本','翻刻','江户时期（具体刊年待考）','日本翻刻本行款、插图与崇祯本相符，可判为翻刻系统；具体底本与刊年据书末题识待定。'),('AB008','南宋淳熙八年尤袤刻本','AB008','清嘉庆十四年胡克家覆刻宋尤袤本','覆刻','清嘉庆十四年（1809）','胡克家延顾广圻以宋尤袤本覆刻，行款、篇第一仍其旧，别撰《考异》十卷；改字与避讳情况须据《考异》核对。');
/*!40000 ALTER TABLE `edition_inheritances` ENABLE KEYS */;
UNLOCK TABLES;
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

--
-- Table structure for table `edition_responsibilities`
--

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

--
-- Dumping data for table `edition_responsibilities`
--

LOCK TABLES `edition_responsibilities` WRITE;
/*!40000 ALTER TABLE `edition_responsibilities` DISABLE KEYS */;
INSERT INTO `edition_responsibilities` VALUES ('HP002','AB001','南宋庆元间建安黄善夫家塾刻三家注本','注释者','核验中','裴骃《集解》为《史记》注释之一家，黄善夫本三家注合刻收录其书；具体收录范围与删节情况待核。'),('HP003','AB001','南宋庆元间建安黄善夫家塾刻三家注本','注释者','核验中','司马贞《索隐》三十卷，黄善夫本并入正文之下，删略处须与原书对校。'),('HP004','AB001','南宋庆元间建安黄善夫家塾刻三家注本','注释者','核验中','张守节《正义》三十卷，黄善夫本合刻时多有节略，须核对单行本。'),('HP006','AB002','元刊胡三省音注本','注释者','已确认','版本直题“音注”，卷首胡三省自序述作注始末，可据以核定。'),('HP017','AB010','清阮元刻十三经注疏本','校刻者','已确认','阮元总领《十三经注疏》校刻，各经卷末附《校勘记》，责任明确。'),('HP018','AB001','南宋庆元间建安黄善夫家塾刻三家注本','刊刻者','已确认','黄善夫家塾刊刻三家注合刻本，刊记与藏印可证。'),('HP020','AB006','明万历四十三年朱谋㙔《水经注笺》','笺注者','核验中','《水经注笺》卷端题“朱谋㙔笺”，自序述笺注缘起；刊刻者与刊年待据牌记核。'),('HP021','AB007','南宋绍兴八年董弅刻本','刊刻者','待考','董弅刻本卷末有刻书跋，然董氏生平与刊刻始末记载稀少，责任关系暂标待考。'),('HP022','AB008','清嘉庆十四年胡克家覆刻宋尤袤本','重刻者','已确认','覆刻宋尤袤本卷末《考异》后序自述重刻经过，责任可据。'),('HP023','AB009','明嘉靖四十五年谈恺刻本','刊刻者','核验中','谈恺刻本卷首谈氏序述刊行之事，具体刊年与校补范围待核。'),('HP037','AB004','崇祯十年初刊本','刊行资助者','核验中','据初刻本序跋，涂绍煃助其刊行。'),('HP038','AB003','金陵初刻本','序作者','已确认','金陵初刻本卷首冠王世贞序，推重此书，序文署名可据。'),('HP039','AB003','金陵初刻本','刊刻者','核验中','金陵本刊行者，主持细节待考。'),('HP049','AB008','南宋淳熙八年尤袤刻本','刊刻者','已确认','《文选》淳熙八年刻本卷末载尤袤刻书跋，版本名称亦直署尤袤，责任可据。');
/*!40000 ALTER TABLE `edition_responsibilities` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `editions`
--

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

--
-- Dumping data for table `editions`
--

LOCK TABLES `editions` WRITE;
/*!40000 ALTER TABLE `editions` DISABLE KEYS */;
INSERT INTO `editions` VALUES ('AB001','中华书局1959年点校本','整理本',NULL,NULL,'全十册，正文一百三十卷完整，附录一卷。','铅字排印，繁体竖排，二十四厘米；每页分上下两栏，校勘记附于篇末。','以张文虎校本为底本，参校宋刻诸本，书末附《史记正义》佚文。'),('AB001','南宋庆元间建安黄善夫家塾刻三家注本','刊本','南宋庆元年间',NULL,'存一百三十卷，卷帙基本完整；卷一百二十一至卷一百二十五间有抄配叶。','半叶十行，行十八字，小字双行，白口，左右双边，版心镌“史记”及卷次、叶数与刻工名。','书前有清人题跋一则，钤“曾在顾氏艺海楼”等藏印；影印本据日本所藏本。'),('AB001','明嘉靖间王延喆覆宋刻本','刊本','明嘉靖年间',NULL,'存一百三十卷，间有明人递修叶，版片断烂处已补刻。','半叶十行，行二十字，白口，四周单边，版心上方镌“史记”三字。','卷首有“震泽王氏”牌记一行，为明覆宋本之标识。'),('AB002','中华书局1956年点校本','整理本',NULL,NULL,'全二十册，正文二百九十四卷完整。','铅字排印，繁体竖排，二十册；每卷后附校勘记。','以清胡克家翻刻元本为工作底本。'),('AB002','元刊胡三省音注本','刊本','元代',NULL,'存二百九十四卷，缺卷首序例及目录。','半叶十行，正文大字，胡注双行小字，黑口，四周双边。','书眉有朱笔批校，为清人读史所记。'),('AB002','宋刊本','刊本','宋代',NULL,'存一百七十六卷，缺卷一百七十六以下各卷。','半叶十一行，行二十字，白口，左右双边，版心镌刻工姓名。','多处有元代补版，书眉存元人批点。'),('AB003','人民卫生出版社整理本','整理本',NULL,NULL,'全二册，正文五十二卷完整。','铅字排印，横排简化字，十六开，上下两栏；插图按金陵本影摹。','以金陵初刻本为底本，附药名、方名索引。'),('AB003','江西重刊本','刊本','明末至清初（具体刊年待考）',NULL,'存五十二卷，缺卷四十七至卷四十九，余存。','半叶十二行，行二十六字，白口，左右双边。','据金陵本重刊，附图增刻数十幅，线条较粗。'),('AB003','金陵初刻本','刊本','明万历二十四年（1596）',NULL,'存五十二卷，卷一首叶及总目前二叶为后人抄配。','半叶十二行，行二十四字，白口，四周双边，版心镌“本草纲目”及部类名。','卷端题“蕲阳李时珍东璧辑”，书前有王世贞序。'),('AB004','上海古籍出版社整理本','整理本',NULL,NULL,'全二册，正文十八卷完整，附录资料三种。','铅字排印，横排简化字，三十二开；插图重新绘制。','以崇祯初刻本为底本，参校日本翻刻本。'),('AB004','崇祯十年初刊本','刊本','明崇祯十年（1637）',NULL,'存十八卷，卷十三至卷十五缺，以日本翻刻本配补。','半叶九行，行二十一字，白口，四周单边，插图双面连式。','卷首有宋应星自序，末镌“崇祯丁丑”牌记。'),('AB004','日本江户时期翻刻本','刊本','江户时期（具体刊年待考）',NULL,'存十八卷，卷帙完整，间有日文训点。','半叶九行，行二十一字，花口，四周双边；插图经覆刻，线条较原本为细。','书末附日人翻刻题识，翻刻底本为崇祯初刻本。'),('AB005','中华书局校证本','整理本',NULL,NULL,'全二册，正文二十六卷及补、续笔谈完整。','铅字排印，繁体竖排，上下两栏，校记随文。','以元大德本为底本，汇校诸本。'),('AB005','元大德九年东山书院刻本','刊本','元大德九年（1305）',NULL,'存二十六卷，卷二十六末叶残缺，余存。','半叶十行，行二十字，白口，左右双边，版心镌“梦溪笔谈”及卷次。','卷首有东山书院刊书识语，钤元人藏印一方。'),('AB005','明正统《道藏》本','刊本','明正统年间',NULL,'存二十六卷，另附《补笔谈》二卷、《续笔谈》一卷。','道藏本式，半叶十行，行十七字，上下双边，每卷首题“梦溪笔谈卷某”。','收入《正统道藏》“太玄部”，卷次与通行本略有参差。'),('AB006','中华书局《水经注校证》','整理本',NULL,NULL,'全一册，正文四十卷完整。','铅字排印，繁体竖排，大三十二开，校记附于卷末。','以王先谦合校本为底本整理。'),('AB006','南宋初期残宋本','刊本','南宋初期',NULL,'残本，存七册十二卷（卷一至卷十二），余佚。','半叶十一行，行二十字，白口，左右双边；宋讳缺笔可辨。','卷首藏书印已被剜去，存清人题签。'),('AB006','明万历四十三年朱谋㙔《水经注笺》','刊本','明万历四十三年（1615）',NULL,'存四十卷，卷三十四以下缺，余存。','半叶十行，行二十字，小字双行，白口，四周单边。','卷端题“朱谋㙔笺”，笺注以双行小字附正文之下。'),('AB007','中华书局校笺本','整理本',NULL,NULL,'全三册，正文三卷完整，附人名索引。','铅字排印，繁体竖排，三册；笺注附于条末。','以宋绍兴八年刻本为底本，参校明嘉趣堂本。'),('AB007','南宋绍兴八年董弅刻本','刊本','南宋绍兴八年（1138）',NULL,'存三卷，卷下末三叶残缺，以明刻本配补。','半叶十行，行二十字，白口，左右双边，版心镌“世说”及门类名。','卷末有董弅刻书跋，述刊刻始末。'),('AB007','明嘉趣堂刻本','刊本','明代（具体刊年待考）',NULL,'存三卷，卷帙完整，间有抄配叶。','半叶十行，行二十字，白口，四周单边；有插图数幅。','嘉趣堂为明中叶吴中刻书之家，此本据宋本重刻。'),('AB008','上海古籍出版社《文选》标点本','整理本',NULL,NULL,'全六册，正文六十卷完整。','铅字排印，繁体竖排，六册；标点分段，附篇目索引。','以胡克家刻本为底本标点。'),('AB008','南宋淳熙八年尤袤刻本','刊本','南宋淳熙八年（1181）',NULL,'存六十卷，卷五十九至卷六十有元人补版叶。','半叶十行，行二十字，白口，左右双边，版心镌字数及刻工名。','卷首有尤袤刻书序，为李善单注本之祖本。'),('AB008','清嘉庆十四年胡克家覆刻宋尤袤本','刊本','清嘉庆十四年（1809）',NULL,'存六十卷，卷帙完整，间有同治间修版叶。','半叶十行，行二十字，白口，左右双边；覆刻极精，世称“胡刻文选”。','胡克家延顾广圻校勘，附《考异》十卷。'),('AB009','中华书局1961年点校本','整理本',NULL,NULL,'全十册，正文五百卷完整。','铅字排印，繁体竖排，十册；每卷后附校记。','以谈恺刻本为底本，参校清抄本。'),('AB009','明嘉靖四十五年谈恺刻本','刊本','明嘉靖四十五年（1566）',NULL,'存五百卷，卷二百四十六至卷二百五十缺，以抄本配补。','半叶十二行，行二十四字，白口，四周双边。','谈恺据传录本刊行，书前有谈氏序。'),('AB009','清抄本','抄本','清代','清代','存四百八十卷，缺卷四百八十一至卷五百。','乌丝栏抄本，半叶十一行，行二十二字，蓝格，四周双边。','抄写字迹工整，卷首有“结一庐”朱文藏印。'),('AB010','中华书局整理本','整理本',NULL,NULL,'全一册，正文二十篇完整。','铅字排印，繁体竖排，一册；分章标点，注文随文。','以阮元刻本为底本，参校敦煌残卷。'),('AB010','宋蜀大字本','刊本','宋代（具体刊年待考）',NULL,'存十卷，卷十一至卷二十缺，余存。','大字本，半叶八行，行十六字，白口，四周双边，字画疏朗。','蜀刻大字本传世稀少，此本避宋讳至“惇”字止。'),('AB010','清阮元刻十三经注疏本','刊本','清嘉庆年间',NULL,'存二十卷，卷帙完整，间有道光间修版。','半叶十行，行二十字，注疏双行小字，白口，左右双边。','阮元撰《校勘记》，附于各经之后。');
/*!40000 ALTER TABLE `editions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `event_correspondences`
--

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

--
-- Dumping data for table `event_correspondences`
--

LOCK TABLES `event_correspondences` WRITE;
/*!40000 ALTER TABLE `event_correspondences` DISABLE KEYS */;
INSERT INTO `event_correspondences` VALUES ('《天工开物》刊行','TE006 《天工开物》自序论述万物事理','不同','已确认','R008引文出自《天工开物》自序，内容为天地万物与事理关系的论述；自序文字本身不证明刊行事实，故与历史事件《天工开物》刊行判为不同。'),('《论语》文本传承与历代注释','TE012 《论语》问答与传承','同一','核验中','文本事件为跨时代的传承与注释过程，不应误解为单一时间点发生的事件。'),('刘义庆组织编撰《世说新语》','TE009 魏晋人物言行记述','不同','已确认','文本事件记录的是魏晋人物言行这一文献内容；历史事件记录的是刘义庆组织编撰《世说新语》的编纂行为。两者相关，但不是同一事件。'),('安史之乱','TE003 安史起兵','同一','核验中','文本事件与唐代安史之乱可作为对应关系的核验线索。'),('李时珍编纂《本草纲目》','TE005 本草编纂','同一','核验中','文本所述编纂活动与李时珍编纂《本草纲目》的过程可作为对应关系的核验线索。'),('李昉等奉敕编纂《太平广记》','TE011 《太平广记》分类编纂','同一','核验中','文本事件与北宋奉敕编纂《太平广记》的历史过程可作为对应关系的核验线索。'),('沈括撰述《梦溪笔谈》','TE007 指南针观察','不同','已确认','文本事件记录的是《梦溪笔谈》中关于磁针指南现象的观察；历史事件记录的是沈括撰述《梦溪笔谈》的著述行为。两者相关，但不是同一事件。'),('王安石变法','TE004 新法推行','同一','核验中','文本所述新法活动与熙宁变法可作为对应关系的核验线索，具体政策和时间须逐条核对。'),('秦始皇统一六国','TE001 秦并天下','同一','已确认','《史记·秦始皇本纪》记载秦王政兼并六国的历史过程；本行仅确认事件对应关系。'),('萧统编纂《文选》','TE010 《文选》作品编次','同一','核验中','文本事件与萧统主持编选《文选》的传统著录可作为对应关系的核验线索。'),('赤壁之战','TE002 赤壁交兵','同一','已确认','《三国志·吴书·吴主传》及《资治通鉴》相关记载可作为赤壁之战对应关系的核验依据。'),('赤壁之战','TE004 新法推行','不同','已确认','《资治通鉴》与《宋史·王安石传》所涉新法活动属于北宋事件，与东汉末赤壁之战年代、内容均不同。'),('郦道元撰注《水经注》','TE008 水道与沿岸地理考述','不同','已确认','文本事件记录的是《水经注》中的水道与沿岸地理叙述；历史事件记录的是郦道元撰注《水经注》的著述行为。两者相关，但不是同一事件。');
/*!40000 ALTER TABLE `event_correspondences` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `event_mentions`
--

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

--
-- Dumping data for table `event_mentions`
--

LOCK TABLES `event_mentions` WRITE;
/*!40000 ALTER TABLE `event_mentions` DISABLE KEYS */;
INSERT INTO `event_mentions` VALUES ('TE001 秦并天下','R001',1,'核心事件','明确','秦王政二十六年（前221）','齐地及秦廷','兼并战争与统一进程的叙述摘要。'),('TE002 赤壁交兵','R003',1,'核心事件','明确','建安十三年（208）冬','赤壁（一说在今蒲圻，一说在汉阳一带）','《资治通鉴》记于赤壁；《三国志》诸传表述互有出入，地点与参与者数目历来有考辨。'),('TE003 安史起兵','R004',1,'核心事件','明确','天宝十四载（755）十一月','范阳及所过州县','记载叛乱起因、军事进程及唐廷应对。'),('TE004 新法推行','R005',1,'核心事件','明确','熙宁二年（1069）二月起','开封及诸路州县','记载新法推行及相关政治争论。'),('TE004 新法推行','R021',2,'背景','待考','熙宁年间','汴京','《论语》注疏之学在熙宁经义取士背景下受新法影响，具体关联待考。'),('TE005 本草编纂','R006',1,'编纂背景','明确','明嘉靖至万历年间','湖广蕲州等地','文本侧重著述过程与药物知识整理。'),('TE005 本草编纂','R007',2,'成书背景','存疑','万历年间','蕲州','甘草条或经《本草纲目》编纂时汇编旧本草而成，文本层次存疑。'),('TE006 《天工开物》自序论述万物事理','R008',1,'自序内容','明确','崇祯十年（1637）前后','序文未著','R008引文出自《天工开物》自序，表达天地万物与事理关系；该段不能单独证明《天工开物》刊行事实。'),('TE007 指南针观察','R010',1,'科学观察','明确','北宋元祐年间（约1088—1093）','润州梦溪园','保留文本对磁针指南现象的描述，不直接替代现代科学解释。'),('TE008 水道与沿岸地理考述','R012',1,'地理考述','明确','北魏正光年间（约520—525）','三峡至江陵一段','文本按水道组织地理与沿岸历史信息。'),('TE009 魏晋人物言行记述','R014',1,'人物轶事汇辑','明确','汉末至东晋（文本所涉时期）','建康及相关地区','此为文本汇辑行为，不等同于单一历史事件。'),('TE010 《文选》作品编次','R016',1,'文学编纂','明确','梁普通年间（约520—526）','建康东宫','记录文学作品选录与编次的文本活动。'),('TE011 《太平广记》分类编纂','R018',1,'文献编纂','明确','北宋太平兴国年间','开封','记录分类汇辑故事材料的编纂活动。'),('TE012 《论语》问答与传承','R020',1,'经典言行记述','明确','春秋晚期（文本语境）','鲁国','保留经典文本中的言说语境。'),('TE012 《论语》问答与传承','R021',2,'历代注释与整理','明确','汉魏至清代（长期传承）','多地','区分原始言说、后世注释与校刻整理。');
/*!40000 ALTER TABLE `event_mentions` ENABLE KEYS */;
UNLOCK TABLES;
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

--
-- Table structure for table `event_participations`
--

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

--
-- Dumping data for table `event_participations`
--

LOCK TABLES `event_participations` WRITE;
/*!40000 ALTER TABLE `event_participations` DISABLE KEYS */;
INSERT INTO `event_participations` VALUES ('HP002','《史记》三家注的汇编与合刻','集解撰者','汇集旧注并增补己说，撰《史记集解》'),('HP003','《史记》三家注的汇编与合刻','索隐撰者','考辨史事与音义，撰《史记索隐》'),('HP004','《史记》三家注的汇编与合刻','正义撰者','疏解史文与地理名物，撰《史记正义》'),('HP005','王安石变法','政见参与者','参与新法相关政治讨论'),('HP007','李时珍编纂《本草纲目》','编纂者','搜集、整理药物知识'),('HP008','《天工开物》刊行','著述者','整理并刊行科技著作'),('HP009','沈括撰述《梦溪笔谈》','著述者','记录科学观察与社会见闻'),('HP010','郦道元撰注《水经注》','注释者','整理水道及沿岸地理资料'),('HP011','刘义庆组织编撰《世说新语》','编纂主持者','组织整理人物言行故事'),('HP012','萧统编纂《文选》','编选主持者','主持文学作品选录与编次'),('HP013','李昉等奉敕编纂《太平广记》','编纂者','参与奉敕分类编纂'),('HP014','《论语》文本传承与历代注释','传统言说主体','孔子言说构成经典文本的重要内容'),('HP015','《论语》文本传承与历代注释','注家','参与《论语集解》注释传统'),('HP016','《论语》文本传承与历代注释','注家','形成《论语集注》解释传统'),('HP017','《论语》文本传承与历代注释','校刻者','参与十三经注疏校刻整理'),('HP018','《史记》三家注的汇编与合刻','合刻主持者','家塾合刻三家注，促成三家注本定型'),('HP019','《世说新语》历代刊刻','刊刻者','汲古阁刊刻《世说新语》，推动流传'),('HP021','《世说新语》历代刊刻','刊刻者','绍兴八年主持刊刻《世说新语》'),('HP022','《文选》宋清两刻与覆刻','覆刻主持者','覆刻宋尤袤本并附《考异》'),('HP024','秦始皇统一六国','君主／决策者','主持兼并战争与统一进程'),('HP025','秦始皇统一六国','秦廷臣僚','参与秦统一前后的政务活动'),('HP026','赤壁之战','曹操军统帅','率军南下'),('HP027','赤壁之战','孙吴方面统帅','参与孙吴方面军事指挥'),('HP028','赤壁之战','蜀汉方面谋臣','参与孙刘联盟相关谋划'),('HP029','安史之乱','唐朝皇帝','叛乱期间的最高统治者'),('HP030','安史之乱','叛乱发动者','发动叛乱'),('HP031','王安石变法','新法推行者','主持推行新法'),('HP034','赤壁之战','东吴将领、周瑜部将','提出火攻方案并参与赤壁之战'),('HP037','《天工开物》刊行','刊行资助者','资助初刻刊行，促成崇祯十年本流传'),('HP038','李时珍编纂《本草纲目》','序作者','为《本草纲目》撰序，推重其书'),('HP039','李时珍编纂《本草纲目》','刊刻者','主持金陵初刻，参与该书早期刊行'),('HP040','李昉等奉敕编纂《太平广记》','同修者','参与奉敕分类编纂'),('HP041','安史之乱','叛乱首领','继安禄山统军，延续叛乱局面'),('HP042','安史之乱','平叛统帅','率军收复两京，主持平叛'),('HP043','王安石变法','支持者','以皇帝身份支持新法推行'),('HP044','秦始皇统一六国','秦军统帅','率军灭赵、燕、楚等国'),('HP045','秦始皇统一六国','秦将','率军灭魏、燕、齐等国'),('HP046','赤壁之战','孙刘联军一方','与孙权联合抗曹，参与赤壁战事'),('HP047','赤壁之战','江东之主','决策联刘抗曹，支持周瑜统军'),('HP048','萧统编纂《文选》','编选参与者','参与《文选》编选与去取'),('HP049','《文选》宋清两刻与覆刻','刊刻者','淳熙八年主持刊刻《文选》');
/*!40000 ALTER TABLE `event_participations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `event_related_persons`
--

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

--
-- Dumping data for table `event_related_persons`
--

LOCK TABLES `event_related_persons` WRITE;
/*!40000 ALTER TABLE `event_related_persons` DISABLE KEYS */;
INSERT INTO `event_related_persons` VALUES ('TE001 秦并天下','R001','TP001',1,'统一战争决策者'),('TE001 秦并天下','R001','TP002',1,'秦廷臣僚'),('TE002 赤壁交兵','R003','TP004',1,'曹操军统帅'),('TE002 赤壁交兵','R003','TP005',1,'孙吴方面统帅'),('TE002 赤壁交兵','R003','TP024',1,'提出并参与火攻方案'),('TE003 安史起兵','R004','TP007',1,'唐廷君主'),('TE003 安史起兵','R004','TP008',1,'叛乱发动者'),('TE004 新法推行','R005','TP009',1,'新法推行者'),('TE004 新法推行','R005','TP010',1,'政见讨论者'),('TE005 本草编纂','R006','TP011',1,'著述与编纂者'),('TE009 魏晋人物言行记述','R014','TP015',1,'编纂者'),('TE011 《太平广记》分类编纂','R018','TP018',1,'奉敕编纂者'),('TE012 《论语》问答与传承','R020','TP020',1,'传统言说主体'),('TE012 《论语》问答与传承','R021','TP021',1,'后世注家'),('TE012 《论语》问答与传承','R021','TP022',1,'后世注家'),('TE012 《论语》问答与传承','R021','TP023',1,NULL);
/*!40000 ALTER TABLE `event_related_persons` ENABLE KEYS */;
UNLOCK TABLES;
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

--
-- Table structure for table `historical_events`
--

DROP TABLE IF EXISTS `historical_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `historical_events` (
  `事件名称` varchar(200) NOT NULL COMMENT '历史事件的规范名称，全库唯一且非空，不以不同记载的异文分别命名同一历史事件。',
  `发生时间` varchar(120) DEFAULT NULL COMMENT '核验后的历史事件时间，可为年号或约略表达；未知时空。',
  `排序纪年` int DEFAULT NULL COMMENT '事件起始公元纪年（公元前记为负数），用于稳定地按时间排序',
  `发生地点` varchar(180) DEFAULT NULL COMMENT '核验后的现实发生地点；不同记载的地点差异仍保留在事件记述。',
  `事件背景` text COMMENT '整理后的事件背景说明，不能替代原始文献证据。',
  `事件类型` varchar(50) DEFAULT NULL COMMENT '历史事件类别；可根据需求细化，不能据此确定事件唯一性。',
  `事件内容` text COMMENT '经考证归纳的现实事件内容，与“记载·原文内容”区分。',
  PRIMARY KEY (`事件名称`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='历史事件';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `historical_events`
--

LOCK TABLES `historical_events` WRITE;
/*!40000 ALTER TABLE `historical_events` DISABLE KEYS */;
INSERT INTO `historical_events` VALUES ('《世说新语》历代刊刻','南宋至明末清初',1130,'严州、常熟','《世说新语》自成书后长期以抄本流传，宋代始有刻本，明清书坊续有刊刻。','版本刊刻','南宋绍兴八年董弅主持刊刻《世说新语》，为现存重要早期刻本；明末毛晋汲古阁续加刊刻，推动该书在士人间的流通。'),('《史记》三家注的汇编与合刻','南朝宋至南宋庆元间',440,'建安（今福建建瓯）','《史记》成书后，历代学者先后为之作注，形成集解、索隐、正义三种注释系统，长期以单注本分别流传。','学术注释','裴骃撰《集解》，司马贞撰《索隐》，张守节撰《正义》；南宋庆元间黄善夫家塾将三家注合刻于一书，三家注本由此定型并广泛流传。'),('《天工开物》刊行','明崇祯十年（1637）',1637,'江西奉新、南昌等地','宋应星整理农业与手工业生产技术并刊行著作。','科技出版','《天工开物》成为研究明代生产技术的重要文献。'),('《文选》宋清两刻与覆刻','南宋淳熙八年至清嘉庆十四年',1181,'池州、江宁','《文选》成书后注本众多，宋代尤袤刻本以精善著称，清代学者多重其版本价值。','版本刊刻','南宋淳熙八年尤袤刻《文选》于池州；清嘉庆十四年胡克家覆刻尤袤本，并附《考异》，成为通行善本。'),('《论语》文本传承与历代注释','战国至清代（长期传承）',-475,'多地','孔门言说经弟子记录整理，后世注家不断解释、校勘与刊刻。','经典传承','文本形成与注释具有长期、多阶段特征，不应归为单一作者的一次性创作。'),('刘义庆组织编撰《世说新语》','南朝宋时期',440,'建康（今江苏南京）','刘义庆及其文学团队整理汉末至东晋人物言行故事。','文学编纂','形成志人笔记的重要文本。'),('安史之乱','755—763年',755,'范阳、洛阳、长安及中原地区','安禄山、史思明发动叛乱，唐廷长期应对，社会与经济遭受重大影响。','叛乱','唐朝由盛转衰的重要历史事件。'),('李时珍编纂《本草纲目》','明嘉靖至万历年间',1552,'湖广蕲州（今湖北蕲春）','李时珍长期搜集本草资料、实地考察并整理药物知识。','学术编纂','形成系统性药物学著作。'),('李昉等奉敕编纂《太平广记》','北宋太平兴国年间',977,'北宋都城开封（今河南开封）','李昉等奉敕组织编纂分类故事总集。','文献编纂','保存大量古代小说与传说材料。'),('沈括撰述《梦溪笔谈》','北宋晚年',1086,'润州梦溪园（今江苏镇江）','沈括将科学观察、工程经验、历史掌故等内容整理为笔记。','学术著述','形成多门类知识汇编。'),('王安石变法','熙宁二年起（1069年起）',1069,'北宋都城开封及诸路州县','北宋政府围绕财政、军政与社会治理推行一系列新法。','政治改革','新法推行引发朝廷内外持续争论。'),('秦始皇统一六国','前230—前221年',-230,'秦地及六国疆域','秦王政先后发动兼并战争，结束战国诸侯长期分立局面。','统一战争','秦完成对六国的兼并，建立统一的中央集权国家。'),('萧统编纂《文选》','南朝梁时期',526,'建康（今江苏南京）','萧统主持选录前代诗赋、诏册、书论等作品。','文学编纂','形成中国古代重要文学总集。'),('赤壁之战','建安十三年（208）',208,'长江赤壁一带（今湖北赤壁市西北）','曹操南下与孙权、刘备方面的军事力量发生冲突。','战争','赤壁之战改变了三国鼎立格局的形成进程。'),('郦道元撰注《水经注》','北魏时期',515,'北方诸水系及沿岸地区','郦道元以水道为纲，对河流源流、地理沿革与沿岸遗迹作系统注释。','地理著述','形成重要的历史地理文献。');
/*!40000 ALTER TABLE `historical_events` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `historical_person_aliases`
--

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

--
-- Dumping data for table `historical_person_aliases`
--

LOCK TABLES `historical_person_aliases` WRITE;
/*!40000 ALTER TABLE `historical_person_aliases` DISABLE KEYS */;
INSERT INTO `historical_person_aliases` VALUES ('HP001','太史公','其他'),('HP001','太史公','别名'),('HP001','子长','字'),('HP002','龙驹','字'),('HP003','子正','字'),('HP005','君实','字'),('HP005','文正','谥号'),('HP005','迂叟','号'),('HP006','梅涧','号'),('HP006','身之','字'),('HP007','东璧','字'),('HP007','李時珍','异体字'),('HP007','濒湖','号'),('HP008','长庚','字'),('HP009','存中','字'),('HP010','善长','字'),('HP011','季伯','字'),('HP012','德施','字'),('HP012','昭明','谥号'),('HP013','明远','字'),('HP014','仲尼','字'),('HP014','孔丘','别名'),('HP015','平叔','字'),('HP016','元晦','字'),('HP016','文','谥号'),('HP016','晦庵','号'),('HP017','伯元','字'),('HP017','揅经室','室名'),('HP017','芸台','号'),('HP019','子晋','字'),('HP019','汲古阁','室名'),('HP019','潜在','号'),('HP020','郁仪','字'),('HP021','令升','字'),('HP022','占蒙','字'),('HP022','果泉','号'),('HP023','十山','号'),('HP023','守教','字'),('HP024','秦始皇','别名'),('HP025','通古','字'),('HP026','孟德','字'),('HP027','公瑾','字'),('HP028','卧龙','号'),('HP028','孔明','字'),('HP029','李隆基','别名'),('HP030','轧荦山','别名'),('HP031','介甫','字'),('HP031','半山','号'),('HP031','文','谥号'),('HP032','仲举','字'),('HP033','张果老','别名'),('HP034','公覆','字'),('HP035','令伯','字'),('HP035','李虔','别名'),('HP036','玄邃','字'),('HP037','伯聚','字'),('HP038','元美','字'),('HP038','凤洲','号'),('HP040','日用','字'),('HP041','史窣干','别名'),('HP042','子仪','字'),('HP042','忠武','谥号'),('HP042','汾阳郡王','别名'),('HP042','郭汾阳','别名'),('HP043','宋神宗','别名'),('HP043','英文烈武圣孝皇帝','谥号'),('HP044','武成侯','别名'),('HP045','通武侯','别名'),('HP046','昭烈皇帝','谥号'),('HP046','玄德','字'),('HP047','仲谋','字'),('HP047','大皇帝','谥号'),('HP048','刘冉','别名'),('HP049','延之','字'),('HP049','文简','谥号'),('HP049','遂初居士','号');
/*!40000 ALTER TABLE `historical_person_aliases` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `historical_persons`
--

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

--
-- Dumping data for table `historical_persons`
--

LOCK TABLES `historical_persons` WRITE;
/*!40000 ALTER TABLE `historical_persons` DISABLE KEYS */;
INSERT INTO `historical_persons` VALUES ('HP001','司马迁','西汉','约前145—前90','左冯翊夏阳（今陕西韩城一带）','史学家、文学家'),('HP002','裴骃','南朝宋','生卒年未详','河东闻喜（今山西闻喜）','史学家、注家'),('HP003','司马贞','唐','约679—732','河内（今河南沁阳一带）','史学家、注家'),('HP004','张守节','唐','生卒年未详',NULL,'史学家、《史记正义》撰者'),('HP005','司马光','北宋','1019—1086','陕州夏县（今山西夏县）','史学家、政治家'),('HP006','胡三省','南宋末至元初','1230—1302','台州天台（今浙江天台）','史学家、注家，《通鉴音注》撰者'),('HP007','李时珍','明','1518—1593','湖广蕲州（今湖北蕲春）','医药学家'),('HP008','宋应星','明','1587—约1666','江西奉新','科学家、著述者'),('HP009','沈括','北宋','1031—1095','钱塘（今浙江杭州）','科学家、政治家'),('HP010','郦道元','北魏','约470—527','范阳涿县（今河北涿州一带）','地理学家'),('HP011','刘义庆','南朝宋','403—444','彭城（今江苏徐州）','文学家、宗室'),('HP012','萧统','南朝梁','501—531','南兰陵（今江苏常州一带）','文学家、文选编者'),('HP013','李昉','北宋','925—996','深州饶阳（今河北饶阳）','文学家、文臣'),('HP014','孔子','春秋','前551—前479','鲁国陬邑（今山东曲阜）','思想家、教育家'),('HP015','何晏','曹魏','约193—249','南阳（传统著录）','玄学家、注家'),('HP016','朱熹','南宋','1130—1200','徽州婺源（今江西婺源）','理学家、注家'),('HP017','阮元','清','1764—1849','仪征（今江苏仪征）','学者、校勘家'),('HP018','黄善夫','南宋','生卒年未详','建安（今福建建瓯）','刻书家，建安书坊主'),('HP019','毛晋','明末清初','1599—1659','常熟（今江苏常熟）','藏书家、刻书家'),('HP020','朱谋㙔','明','约1564—1624','濠州（今安徽凤阳）','学者、笺注者，明宗室'),('HP021','董弅','南宋','生卒年待考','东平（今山东东平）','官员、刻书者'),('HP022','胡克家','清','1757—1816','常州（今江苏常州）','学者、刻书者，官至江苏巡抚'),('HP023','谈恺','明','约1509—1568','无锡（今江苏无锡）','官员、刻书者'),('HP024','嬴政','秦','前259—前210','赵国邯郸出生，秦王室','秦始皇'),('HP025','李斯','秦','约前280—前208','楚上蔡（今河南上蔡）','政治家'),('HP026','曹操','东汉末','155—220','沛国谯县（今安徽亳州）','政治家、军事家'),('HP027','周瑜','东汉末','175—210','庐江舒县（今安徽舒城一带）','军事家'),('HP028','诸葛亮','三国蜀汉','181—234','琅琊阳都（今山东沂南）','政治家、军事家'),('HP029','唐玄宗','唐','685—762','洛阳','唐代皇帝'),('HP030','安禄山','唐','703—757','营州柳城（今辽宁朝阳一带）','唐代将领'),('HP031','王安石','北宋','1021—1086','临川（今江西抚州）','政治家、文学家'),('HP032','陈蕃','东汉','约90—168','汝南平舆（今河南平舆）','东汉太傅，党人领袖'),('HP033','张果','唐代传说人物','生平及史实身份待考','籍贯待考','传说人物，史实身份待考'),('HP034','黄盖','东汉末','生卒年未详','零陵泉陵（今湖南永州）','东吴将领，周瑜部将'),('HP035','李密','西晋','224—287','犍为武阳（今四川彭山）','西晋文学家、官员'),('HP036','李密','隋末','?—619','辽东襄平（今辽宁辽阳）','瓦岗军首领'),('HP037','涂绍煃','明','1580—1646','江西新建（今江西南昌）','官员、刊书资助者'),('HP038','王世贞','明','1526—1590','南直隶太仓（今江苏太仓）','文学家、官员'),('HP039','胡承龙','明','生卒年未详','金陵（今江苏南京）','刻书家'),('HP040','扈蒙','北宋','915—986','幽州安次（今河北廊坊）','文臣、编纂者'),('HP041','史思明','唐','703—761','营州柳城（今辽宁朝阳一带）','叛军首领'),('HP042','郭子仪','唐','697—781','华州郑县（今陕西华州）','将领、平叛统帅'),('HP043','赵顼','北宋','1048—1085','开封（今河南开封）','宋神宗，北宋皇帝'),('HP044','王翦','秦','生卒年未详','频阳（今陕西富平一带）','秦将'),('HP045','王贲','秦','生卒年未详','频阳（今陕西富平一带）','秦将，王翦之子'),('HP046','刘备','东汉末','161—223','涿郡涿县（今河北涿州）','蜀汉开国君主'),('HP047','孙权','东汉末','182—252','吴郡富春（今浙江富阳）','东吴君主'),('HP048','刘孝绰','南朝梁','481—539','彭城（今江苏徐州）','文学家'),('HP049','尤袤','南宋','1127—1194','无锡（今江苏无锡）','诗人、藏书家、刻书家');
/*!40000 ALTER TABLE `historical_persons` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `person_correspondences`
--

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

--
-- Dumping data for table `person_correspondences`
--

LOCK TABLES `person_correspondences` WRITE;
/*!40000 ALTER TABLE `person_correspondences` DISABLE KEYS */;
INSERT INTO `person_correspondences` VALUES ('HP001','TP003','同一','已确认','《史记·太史公自序》及《史记》传统著录可核对司马迁与“太史公”身份。'),('HP005','TP010','同一','已确认','《资治通鉴进书表》与《宋史·司马光传》可作为人物身份核验线索。'),('HP007','TP011','同一','已确认','《本草纲目》书前序文及明代相关书目可作为李时珍著述身份核验线索。'),('HP008','TP012','同一','核验中','《天工开物》自序自署“奉新宋应星”，与本段称谓相符。'),('HP009','TP013','同一','核验中','《梦溪笔谈》自序署名沈括，与本段文字相符。'),('HP010','TP014','同一','核验中','《水经注》序例自述作注之意，与本段文字相符。'),('HP011','TP015','同一','核验中','《宋书·宗室传》记刘义庆纂辑《世说》，与本段文字相符。'),('HP012','TP017','同一','核验中','《梁书·昭明太子传》记其编选诗文，与本段“萧统”称谓相符。'),('HP013','TP018','同一','核验中','《太平广记》卷首衔名题“李昉等”，与本段文字相符。'),('HP014','TP020','同一','核验中','《论语·学而》为孔门记录，本段“子”指孔子，属传统对应，非文本直署其名。'),('HP014','TP021','不同','已确认','《三国志·魏书·何晏传》所见何晏为曹魏人物，与春秋时期孔子时代不同，二者不是同一人物。'),('HP015','TP021','同一','核验中','《论语集解》题何晏撰，与本段注家身份相符。'),('HP016','TP022','同一','核验中','《论语集注》题朱熹撰，与本段注家身份相符。'),('HP017','TP023','同一','核验中','阮元校刻《十三经注疏》本《论语》，与本段校刻者身份相符。'),('HP024','TP001','同一','已确认','《史记·秦始皇本纪》以秦王政叙述统一进程；此处只确认秦王政与秦始皇为同一人物。'),('HP025','TP002','同一','核验中','《史记·李斯列传》载其由楚入秦、官至廷尉，与本段“廷尉斯”之称相符。'),('HP026','TP004','同一','已确认','《三国志·魏书·武帝纪》可核对曹操的身份、年代与主要事迹。'),('HP027','TP005','同一','核验中','《三国志·吴书·周瑜传》记其以中护军与程普共破曹公于赤壁。'),('HP029','TP007','同一','核验中','《旧唐书·玄宗本纪》所载在位年岁与本段“唐玄宗”称谓相符。'),('HP030','TP008','同一','核验中','《旧唐书·安禄山传》记其范阳起兵事，与本段文字相符。'),('HP031','TP009','同一','核验中','《宋史·王安石传》记熙宁新法始末，与本段文字相符。'),('HP032','TP016','同一','核验中','《后汉书·陈蕃传》记其“登车揽辔，有澄清天下之志”，与本段文字逐字相合。'),('HP033','TP019','待定','待考','故事中的张果形象与历史人物张果是否同一，尚缺乏足够证据，不作同一认定。'),('HP034','TP024','同一','核验中','《三国志·吴书·黄盖传》记其为周瑜部将，与本段文字相符。'),('HP035','TP025','同一','存疑','《陈情表》自称“臣密”，与《晋书·李密传》字令伯者相合；然文本未标时代，仍待复核。'),('HP036','TP025','不同','已确认','隋末李密字玄邃，卒于唐武德元年，时代与《陈情表》所叙不合，非同一人。');
/*!40000 ALTER TABLE `person_correspondences` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `person_occurrences`
--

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

--
-- Dumping data for table `person_occurrences`
--

LOCK TABLES `person_occurrences` WRITE;
/*!40000 ALTER TABLE `person_occurrences` DISABLE KEYS */;
INSERT INTO `person_occurrences` VALUES ('TP001','R001',1,'秦王','统一战争的决策者','卷六《秦始皇本纪》第三叶a第七行'),('TP002','R001',1,'廷尉斯','秦廷臣僚','卷六《秦始皇本纪》第三叶a第十行'),('TP003','R002',1,'太史公','作者自述者','卷一百三十《太史公自序》第一叶a'),('TP004','R003',1,'操','交战一方统帅','卷六十五《汉纪五十七》第一叶a'),('TP005','R003',1,'瑜','孙吴方面军事统帅','卷六十五《汉纪五十七》第一叶b'),('TP007','R004',1,'唐玄宗','唐廷君主','卷二百一十七《唐纪三十三》第一叶a'),('TP008','R004',1,'安禄山','叛乱发动者','卷二百一十七《唐纪三十三》第一叶b'),('TP009','R005',1,'王安石','新法推行者','卷二百一十七《唐纪三十三》第八叶b'),('TP010','R005',1,'司马光','政见讨论者','卷二百一十七《唐纪三十三》第九叶a'),('TP011','R006',1,'李时珍','编纂者','卷一《序例》第一叶a'),('TP011','R007',1,'李时珍','药物知识整理者','卷三《百病主治》第二叶b'),('TP012','R009',1,'宋应星','工艺观察与记录者','卷一《乃粒》第三叶a'),('TP013','R011',1,'沈括','笔记作者','卷二十四《杂志一》第一叶b'),('TP014','R013',1,'郦道元','地理注释者','卷三十四《江水》第一叶a'),('TP015','R014',1,'刘义庆','编纂者','卷首编纂说明第二叶a'),('TP016','R015',1,'陈仲举','故事人物','卷上《德行》第一叶a'),('TP017','R017',1,'萧统','编选者','卷首目录第一叶a'),('TP018','R018',1,'李昉','奉敕编纂者','卷首进书衔名第一叶a'),('TP019','R019',1,'张果','传说故事人物','卷八《张果》第一叶a'),('TP020','R020',1,'子','言说者','卷一《学而》第一叶a'),('TP020','R021',1,'孔子','传统言说主体','卷首序说第一叶b'),('TP021','R021',1,'何晏','后世注家','卷首序说第二叶a'),('TP022','R021',1,'朱熹','后世注家','卷首序说第三叶a'),('TP023','R021',1,'阮元','校刻者','卷末校勘记第一叶a'),('TP024','R003',1,'黄盖','提出火攻方案者','卷六十五《汉纪五十七》第三叶b'),('TP025','R023',1,'密','叙述者','《陈情表》开篇“臣密言”');
/*!40000 ALTER TABLE `person_occurrences` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `record_edition_sources`
--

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

--
-- Dumping data for table `record_edition_sources`
--

LOCK TABLES `record_edition_sources` WRITE;
/*!40000 ALTER TABLE `record_edition_sources` DISABLE KEYS */;
INSERT INTO `record_edition_sources` VALUES ('R002','AB001','中华书局1959年点校本',1,'第1页','第2页','序跋'),('R005','AB002','中华书局1956年点校本',1,'第5160页','第5163页','其他'),('R007','AB003','人民卫生出版社整理本',1,'第186页','第188页','正文'),('R008','AB004','崇祯十年初刊本',1,'序第一叶a','序第二叶b','序跋'),('R009','AB004','上海古籍出版社整理本',1,'第32页','第35页','正文'),('R011','AB005','中华书局校证本',1,'第468页','第470页','正文'),('R013','AB006','中华书局《水经注校证》',1,'第798页','第801页','正文'),('R014','AB007','南宋绍兴八年董弅刻本',1,'卷下第三十叶a','卷下第三十一叶b','其他'),('R016','AB008','上海古籍出版社《文选》标点本',1,'第1页','第3页','序跋'),('R017','AB008','上海古籍出版社《文选》标点本',1,'第1页','第6页','目录'),('R018','AB009','明嘉靖四十五年谈恺刻本',1,'序第一叶a','序第二叶b','其他'),('R019','AB009','清抄本',1,NULL,NULL,'正文'),('R021','AB010','清阮元刻十三经注疏本',1,'第2457页','第2460页','其他'),('R022','AB009','清抄本',1,NULL,NULL,'其他');
/*!40000 ALTER TABLE `record_edition_sources` ENABLE KEYS */;
UNLOCK TABLES;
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

--
-- Table structure for table `record_interpretations`
--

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

--
-- Dumping data for table `record_interpretations`
--

LOCK TABLES `record_interpretations` WRITE;
/*!40000 ALTER TABLE `record_interpretations` DISABLE KEYS */;
INSERT INTO `record_interpretations` VALUES ('R001',1,'沈书禾','《古籍数字人文研究集刊》第1辑','2025','本条取《史记·秦始皇本纪》卷六文字。文中“秦王”“廷尉斯”等称谓分别指向秦始皇与李斯，著录时应保留原文称谓，规范人名另列于人物对应关系，不以规范名替换原文。','核验中'),('R002',1,'沈书禾','《古籍数字人文研究集刊》第2辑','2024','“五百岁”之说为司马迁自序中的著述缘起与自我定位，意在承续《春秋》，属观念表达，不可径作纪年史实。','已核验'),('R003',1,'顾廷章','《古籍数字人文研究集刊》第1辑','2025','本条取《资治通鉴》卷六十五文字，记赤壁战前曹军疾疫、初战不利及黄盖献火攻之策。此段实际出现曹操、周瑜、黄盖三人，故人物出现关系只系此三位文本人物；诸葛亮虽与赤壁战事相关，不在本段文字之内，不应误系。','核验中'),('R004',1,'陆知微','《古籍数字人文研究集刊》第1辑','2025','本条为安史之乱初期记载，重点在范阳起兵与州县瓦解。叛乱绵延八年，单条记载不足以覆盖全程，宜按年份、地点与战事分别立条，并与两《唐书》相关纪传互证。','未核验'),('R005',1,'周砚秋','《古籍数字人文研究集刊》第1辑','2025','本条记熙宁二年置三司条例司及青苗、免役诸法之议。王安石与司马光在此作为对立政见的代表，具体条目、年代与言论须回到所据底本逐条核对，不宜以本条概括全部新法。','未核验'),('R006',1,'许仲文','《古籍数字人文研究集刊》第1辑','2025','本条述《本草纲目》部类体例，属序例性质。数据库须区分撰者序例、药物条目与后世研究解释；本条为体例概述，非逐字引文，不得标为已校验原文。','未核验'),('R007',1,'顾廷章','《古籍数字人文研究集刊》第2辑','2024','甘草条记性味主治与产地，可见《本草纲目》折衷旧本草的编纂方式；“久服轻身延年”反映养生话语，须与医方实践区分。','核验中'),('R008',1,'林望川','《古籍数字人文研究集刊》第1辑','2025','此句出《天工开物》自序，以天地万物与人力关系立论，说明著述动机。属序文内容，故出处定位取版本级“序跋”，不当作卷一正文。','核验中'),('R009',1,'陆知微','《古籍数字人文研究集刊》第3辑','2025','棉布条述种植、纺织与衣被之用，可与明代棉业扩张互证；“古书名枲麻”提示名物异称，校读时不宜据今名回改。','已核验'),('R010',1,'程守拙','《古籍数字人文研究集刊》第1辑','2025','此段记磁针磨制、指南略偏东、水浮易摇及缕悬较稳诸观察。著录保留沈括原文表述，不改写为现代磁偏角结论；卷次依卷二十四，页叶待底本核对。','核验中'),('R011',1,'周砚秋','《古籍数字人文研究集刊》第2辑','2024','“石油”一名及采集、燃烧之性见于本条，是石油早期明确记载之一；“旧说高奴县出脂水”系引述旧闻，应分层理解。','核验中'),('R012',1,'江砚生','《古籍数字人文研究集刊》第1辑','2025','此段以三峡江水为线索，写两岸山势、峡谷与水文，见《水经注》卷三十四“江水”篇。校勘时应保留各本字形、异文与断句差异，不以现代标点本替代底本原貌。','核验中'),('R013',1,'许仲文','《古籍数字人文研究集刊》第1辑','2023','记黄河砥柱段水道与大禹凿山传说，地理叙述与传说层累交织，需结合水文与考古材料对读，不宜尽作实景。','未核验'),('R014',1,'叶承古','《古籍数字人文研究集刊》第1辑','2025','本条述《世说新语》分门隶事之体例。书中所记人物言行属文献叙述，非编者亲历，故只作编纂特点概述，不作原文引用。','未核验'),('R015',1,'林望川','《古籍数字人文研究集刊》第2辑','2024','陈蕃“澄清天下之志”及先访徐孺子，属《世说》人物品题，可补《后汉书》本传细节，但带有清议褒贬色彩。','核验中'),('R016',1,'郑观澜','《古籍数字人文研究集刊》第1辑','2025','此句出《文选序》，说明选文标准。属序文，故按版本级“序跋”定位；引用时须核对所用版本文字、标点及异文，序中所称卷数与今本分卷亦有出入。','核验中'),('R017',1,'程守拙','《古籍数字人文研究集刊》第1辑','2023','概述《文选》编者、选录时限与文体分类，是“文选学”体例研究的基本材料，可与萧统序及唐代注本互证。','已核验'),('R018',1,'何篁村','《古籍数字人文研究集刊》第1辑','2025','本条述《太平广记》分类编纂之法。神仙、异人等门类人物首先作为文献叙述对象著录，不能仅凭称谓径定为可考的历史人物，须经人物对应关系核定。','未核验'),('R019',1,'江砚生','《古籍数字人文研究集刊》第3辑','2025','张果“年数百岁”属神仙传记叙事，《太平广记》采摭旧说而成，可作传说流变材料，不宜当作传记事实。','存疑'),('R020',1,'苏怀瑾','《古籍数字人文研究集刊》第1辑','2025','此章为《论语·学而》首章通行文字，涉学习、交友与自省。“说”字有版本作“悦”，属通假处理问题，正式著录须说明所据底本与校勘口径。','核验中'),('R021',1,'叶承古','《古籍数字人文研究集刊》第2辑','2024','罗列何晏集解、皇侃义疏、朱熹集注与阮元校刻本，呈现《论语》注释谱系；“二十卷”指阮元本卷次，非经文原卷。','未核验'),('R022',1,'郑观澜','《古籍数字人文研究集刊》第3辑','2025','本条仅有书影而原文尚未转录，暂据版式与藏书印判断为晚清抄本；具体文字与内容须待校录后复核。','存疑'),('R023',1,'苏怀瑾','《古籍数字人文研究集刊》第3辑','2025','《陈情表》以“臣密”自陈身世，是研究西晋士人伦理与文体的一手材料；本条暂未系出处，引用时须补校版本。','已核验');
/*!40000 ALTER TABLE `record_interpretations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `record_volume_sources`
--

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

--
-- Dumping data for table `record_volume_sources`
--

LOCK TABLES `record_volume_sources` WRITE;
/*!40000 ALTER TABLE `record_volume_sources` DISABLE KEYS */;
INSERT INTO `record_volume_sources` VALUES ('R001','AB001','南宋庆元间建安黄善夫家塾刻三家注本','卷六',1,'第一叶a','第三叶b','正文'),('R003','AB002','元刊胡三省音注本','卷六十五',1,'第一叶a','第四叶a','正文'),('R003','AB002','宋刊本','卷六十五',2,'第三叶a','第四叶b','正文'),('R004','AB002','元刊胡三省音注本','卷二百一十七',1,'第一叶a','第三叶b','正文'),('R006','AB003','金陵初刻本','卷一',1,'第一叶a','第五叶b','正文'),('R010','AB005','明正统《道藏》本','卷二十四',1,NULL,NULL,'正文'),('R012','AB006','中华书局《水经注校证》','卷三十四',1,NULL,NULL,'正文'),('R015','AB007','中华书局校笺本','卷上',1,'第12页','第15页','正文'),('R020','AB010','宋蜀大字本','篇一',1,'第一叶a','第二叶b','正文');
/*!40000 ALTER TABLE `record_volume_sources` ENABLE KEYS */;
UNLOCK TABLES;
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

--
-- Table structure for table `records`
--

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

--
-- Dumping data for table `records`
--

LOCK TABLES `records` WRITE;
/*!40000 ALTER TABLE `records` DISABLE KEYS */;
INSERT INTO `records` VALUES ('R001','事件','二十六年，齐王建与其相后胜发兵守其西界，不通秦。秦使将军王贲从燕南攻齐，得齐王建。秦王初并天下，令丞相、御史曰：“异日韩王纳地效玺，请为藩臣，已而倍约，与赵、魏合从畔秦，故兴兵诛之，虏其王。”丞相绾、御史大夫劫、廷尉斯等曰：“昔者五帝地方千里，其外侯服夷服诸侯或朝或否，天子不能制。”','已校验'),('R002','人物','太史公曰：“先人有言：‘自周公卒五百岁而有孔子。孔子卒后至于今五百岁，有能绍明世，正《易传》，继《春秋》，本《诗》《书》《礼》《乐》之际，意在斯乎！意在斯乎！小子何敢让焉。’”','校验中'),('R003','事件','时操军众已有疾疫，初一交战，操军不利，引次江北。瑜等在南岸。瑜部将黄盖曰：“今寇众我寡，难与持久，操军方连船舰，首尾相接，可烧而走也。”乃取蒙冲斗舰十艘，载燥荻枯柴，灌油其中，裹以帷幕，上建牙旗，先书报曹公，诈云欲降。','已校验'),('R004','事件','天宝十四载十一月，安禄山反于范阳，以讨杨国忠为名，引兵南下，步骑精锐，烟尘千里。所过州县，望风瓦解，守令或开门出迎，或弃城窜匿。','校验中'),('R005','事件','熙宁二年二月，以王安石参知政事，创制置三司条例司，议行新法。于是青苗、免役、均输、市易诸法相继而兴，朝廷论议纷然，司马光、范纯仁等屡疏争之。','校验中'),('R006','其他','《本草纲目》凡五十二卷，蕲州李时珍撰。其书以部为纲，以类为目；每药标正名为纲，附释名为目，次以集解、辨疑、正误，详其气味、主治、附方。','校验中'),('R007','其他','甘草，甘，平，无毒。主治五脏六腑寒热邪气，坚筋骨，长肌肉，倍气力，解毒。久服轻身延年。生河西川谷积沙山及上郡。','已校验'),('R008','其他','天覆地载，物数号万，而事亦因之曲成而不遗。岂人力也哉？','已校验'),('R009','其他','凡棉布御寒，贵贱同之。棉花古书名枲麻，种遍天下。种有木棉、草棉两者，花有白、紫二色。凡棉春种秋花，花先绽者逐日摘取，取不盈时则坠地。','校验中'),('R010','其他','方家以磁石磨针锋，则能指南，然常微偏东，不全南也。水浮多荡摇，指爪及盌唇上皆可为之，运转尤速，但坚滑易坠，不若缕悬为最善。','已校验'),('R011','其他','鄜、延境内有石油，旧说高奴县出脂水，即此也。生于水际，沙石与泉水相杂，惘惘而出。土人以雉尾裛之，乃采入缶中，颇似淳漆，燃之如麻，但烟甚浓，所沾幄幕皆黑。','校验中'),('R012','其他','自三峡七百里中，两岸连山，略无阙处。重岩叠嶂，隐天蔽日，自非亭午夜分，不见曦月。至于夏水襄陵，沿溯阻绝，或王命急宣，有时朝发白帝，暮到江陵。','已校验'),('R013','其他','河水又东，径陕县故城南，又西径陕县故城北，又东过砥柱间。砥柱，山名也。昔禹治洪水，山陵当水者凿之，故破山以通河，河水分流，包山而过。','存在疑误'),('R014','其他','《世说新语》分门隶事，自德行、言语、政事、文学，以迄仇隙，凡三十六门；所记多汉末至东晋士大夫言行，间及名物制度。','校验中'),('R015','人物','陈仲举言为士则，行为世范，登车揽辔，有澄清天下之志。为豫章太守，至，便问徐孺子所在，欲先看之。','已校验'),('R016','其他','事出于沉思，义归乎翰藻，故与夫篇什，杂而集之。远自周室，迄于圣代，都为三十卷，名曰《文选》云尔。','已校验'),('R017','其他','《文选》六十卷，梁昭明太子萧统撰。所录自屈平以下迄于齐梁，分赋、诗、骚、七、诏、册、令、教、表、上书、启、弹事、笺、奏记、书、檄、对问、设论、辞、序、颂、赞、符命、史论、连珠、箴、铭、诔、哀、碑文、墓志、行状、吊文、祭文，凡三十九类。','存在疑误'),('R018','其他','《太平广记》五百卷，宋李昉等奉敕撰。凡分九十二类，首曰神仙、女仙、道术、方士、异人，次及报应、征应、定数、感应、谶应，以至精怪、妖怪、鬼、神魂、草木、畜兽之属。','校验中'),('R019','人物','张果者，隐于恒州条山，常往来汾晋间。时人传其有长年秘术，自云年数百岁矣。尝著《阴符经玄解》，尽其玄理。','校验中'),('R020','人物','子曰：“学而时习之，不亦说乎？有朋自远方来，不亦乐乎？人不知而不愠，不亦君子乎？”','已校验'),('R021','其他','《论语》注家，何晏集解十卷，皇侃义疏十卷，朱熹集注十卷，清阮元校刻《十三经注疏》本二十卷，为一书注释源流之大略。','未校验'),('R022','其他',NULL,'未校验'),('R023','人物','臣密言：臣以险衅，夙遭闵凶。生孩六月，慈父见背；行年四岁，舅夺母志。祖母刘愍臣孤弱，躬亲抚养。','已校验');
/*!40000 ALTER TABLE `records` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `repositories`
--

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

--
-- Dumping data for table `repositories`
--

LOCK TABLES `repositories` WRITE;
/*!40000 ALTER TABLE `repositories` DISABLE KEYS */;
INSERT INTO `repositories` VALUES ('上海图书馆','图书馆','上海市徐汇区淮海中路1555号'),('北京大学图书馆','高校图书馆','北京市海淀区颐和园路5号'),('南京图书馆','图书馆','江苏省南京市玄武区中山东路189号'),('国家图书馆','图书馆','北京市海淀区中关村南大街33号'),('浙江图书馆','图书馆','浙江省杭州市西湖区曙光路73号');
/*!40000 ALTER TABLE `repositories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resource_edition_coverage`
--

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

--
-- Dumping data for table `resource_edition_coverage`
--

LOCK TABLES `resource_edition_coverage` WRITE;
/*!40000 ALTER TABLE `resource_edition_coverage` DISABLE KEYS */;
INSERT INTO `resource_edition_coverage` VALUES ('《史记》中华书局点校本卷六校勘记','AB001','中华书局1959年点校本',1,'第1页','第12页','仅覆盖卷六校勘记。'),('《本草纲目》金陵本卷首书影归档包','AB003','金陵初刻本',1,'卷首','卷一','仅含卷首书影与题跋，尚未整理。'),('《论语》中华书局整理本全文录入','AB010','中华书局整理本',1,NULL,NULL,'二十篇全文录入，未经二校。'),('《资治通鉴》宋刊本卷六十五书影','AB002','宋刊本',1,'第一叶a','第八叶b','卷六十五书影，首叶缺失。'),('RES-AB001-IMG','AB001','南宋庆元间建安黄善夫家塾刻三家注本',1,'第一册第一叶','第一册末叶','据馆藏胶卷数字化，卷端缺叶已另行补拍；末册末叶残损。'),('RES-AB001-TXT','AB001','中华书局1959年点校本',1,'第1页','第2384页','据排印本转录，校记与注释一并录入。'),('RES-AB002-IMG','AB002','宋刊本',1,'第一册第一叶','第一册末叶','据馆藏胶卷数字化，卷端缺叶已另行补拍；末册末叶残损。'),('RES-AB002-TXT','AB002','中华书局1956年点校本',1,'第1页','第8956页','据排印本转录，校记与注释一并录入。'),('RES-AB003-IMG','AB003','金陵初刻本',1,'第一册第一叶','第一册末叶','据馆藏胶卷数字化，卷端缺叶已另行补拍；末册末叶残损。'),('RES-AB003-TXT','AB003','人民卫生出版社整理本',1,'第1页','第1764页','据排印本转录，校记与注释一并录入。'),('RES-AB004-IMG','AB004','崇祯十年初刊本',1,'第一册第一叶','第一册末叶','据馆藏胶卷数字化，卷端缺叶已另行补拍；末册末叶残损。'),('RES-AB004-TXT','AB004','上海古籍出版社整理本',1,'第1页','第612页','据排印本转录，校记与注释一并录入。'),('RES-AB005-IMG','AB005','元大德九年东山书院刻本',1,'第一册第一叶','第一册末叶','据馆藏胶卷数字化，卷端缺叶已另行补拍；末册末叶残损。'),('RES-AB005-TXT','AB005','中华书局校证本',1,'第1页','第1218页','据排印本转录，校记与注释一并录入。'),('RES-AB006-IMG','AB006','南宋初期残宋本',1,'第一册第一叶','第一册末叶','据馆藏胶卷数字化，卷端缺叶已另行补拍；末册末叶残损。'),('RES-AB006-TXT','AB006','中华书局《水经注校证》',1,'第1页','第986页','据排印本转录，校记与注释一并录入。'),('RES-AB007-IMG','AB007','南宋绍兴八年董弅刻本',1,'第一册第一叶','第一册末叶','据馆藏胶卷数字化，卷端缺叶已另行补拍；末册末叶残损。'),('RES-AB007-TXT','AB007','中华书局校笺本',1,'第1页','第1242页','据排印本转录，校记与注释一并录入。'),('RES-AB008-IMG','AB008','南宋淳熙八年尤袤刻本',1,'第一册第一叶','第一册末叶','据馆藏胶卷数字化，卷端缺叶已另行补拍；末册末叶残损。'),('RES-AB008-TXT','AB008','上海古籍出版社《文选》标点本',1,'第1页','第3028页','据排印本转录，校记与注释一并录入。'),('RES-AB009-IMG','AB009','明嘉靖四十五年谈恺刻本',1,'第一册第一叶','第一册末叶','据馆藏胶卷数字化，卷端缺叶已另行补拍；末册末叶残损。'),('RES-AB009-TXT','AB009','中华书局1961年点校本',1,'第1页','第4128页','据排印本转录，校记与注释一并录入。'),('RES-AB010-IMG','AB010','宋蜀大字本',1,'第一册第一叶','第一册末叶','据馆藏胶卷数字化，卷端缺叶已另行补拍；末册末叶残损。'),('RES-AB010-TXT','AB010','中华书局整理本',1,'第1页','第268页','据排印本转录，校记与注释一并录入。');
/*!40000 ALTER TABLE `resource_edition_coverage` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resource_volume_coverage`
--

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

--
-- Dumping data for table `resource_volume_coverage`
--

LOCK TABLES `resource_volume_coverage` WRITE;
/*!40000 ALTER TABLE `resource_volume_coverage` DISABLE KEYS */;
INSERT INTO `resource_volume_coverage` VALUES ('RES-AB001-IMG','AB001','南宋庆元间建安黄善夫家塾刻三家注本','卷一',1,'第一叶a','第二十四叶b','影像自卷端摄起，卷末有衬纸。'),('RES-AB001-IMG','AB001','南宋庆元间建安黄善夫家塾刻三家注本','卷六',2,'第一叶a','第三十二叶b','卷内个别叶有折痕，已平压后摄影。'),('RES-AB001-TXT','AB001','中华书局1959年点校本','卷一百三十',2,'第41页','第85页','续前卷转录，页码接排。'),('RES-AB001-TXT','AB001','中华书局1959年点校本','卷六',1,'第1页','第39页','据整理本正文转录，含校记；索引未录。'),('RES-AB002-IMG','AB002','宋刊本','卷一',1,'第一叶a','第二十八叶b','影像自卷端摄起，卷末有衬纸。'),('RES-AB002-IMG','AB002','宋刊本','卷六十五',2,'第一叶a','第二十四叶b','卷内个别叶有折痕，已平压后摄影。'),('RES-AB002-TXT','AB002','中华书局1956年点校本','卷二百一十七',2,'第41页','第85页','续前卷转录，页码接排。'),('RES-AB002-TXT','AB002','中华书局1956年点校本','卷六十五',1,'第1页','第39页','据整理本正文转录，含校记；索引未录。'),('RES-AB003-IMG','AB003','金陵初刻本','卷一',1,'第一叶a','第四十叶b','影像自卷端摄起，卷末有衬纸。'),('RES-AB003-IMG','AB003','金陵初刻本','卷三',2,'第一叶a','第二十八叶b','卷内个别叶有折痕，已平压后摄影。'),('RES-AB003-TXT','AB003','人民卫生出版社整理本','卷三',1,'第1页','第39页','据整理本正文转录，含校记；索引未录。'),('RES-AB003-TXT','AB003','人民卫生出版社整理本','卷五十二',2,'第41页','第85页','续前卷转录，页码接排。'),('RES-AB004-IMG','AB004','崇祯十年初刊本','卷一',1,'第一叶a','第十八叶b','影像自卷端摄起，卷末有衬纸。'),('RES-AB004-IMG','AB004','崇祯十年初刊本','卷七',2,'第一叶a','第二十六叶b','卷内个别叶有折痕，已平压后摄影。'),('RES-AB004-TXT','AB004','上海古籍出版社整理本','卷七',1,'第1页','第39页','据整理本正文转录，含校记；索引未录。'),('RES-AB004-TXT','AB004','上海古籍出版社整理本','卷十八',2,'第41页','第85页','续前卷转录，页码接排。'),('RES-AB005-IMG','AB005','元大德九年东山书院刻本','卷一',1,'第一叶a','第二十叶b','影像自卷端摄起，卷末有衬纸。'),('RES-AB005-IMG','AB005','元大德九年东山书院刻本','卷十七',2,'第一叶a','第三十二叶b','卷内个别叶有折痕，已平压后摄影。'),('RES-AB005-TXT','AB005','中华书局校证本','卷二十六',2,'第41页','第85页','续前卷转录，页码接排。'),('RES-AB005-TXT','AB005','中华书局校证本','卷十七',1,'第1页','第39页','据整理本正文转录，含校记；索引未录。'),('RES-AB006-IMG','AB006','南宋初期残宋本','卷一',1,'第一叶a','第二十二叶b','影像自卷端摄起，卷末有衬纸。'),('RES-AB006-IMG','AB006','南宋初期残宋本','卷二',2,'第一叶a','第三十四叶b','卷内个别叶有折痕，已平压后摄影。'),('RES-AB006-TXT','AB006','中华书局《水经注校证》','卷三',2,'第41页','第85页','续前卷转录，页码接排。'),('RES-AB006-TXT','AB006','中华书局《水经注校证》','卷二',1,'第1页','第39页','据整理本正文转录，含校记；索引未录。'),('RES-AB007-IMG','AB007','南宋绍兴八年董弅刻本','卷上',1,'第一叶a','第三十叶b','影像自卷端摄起，卷末有衬纸。'),('RES-AB007-IMG','AB007','南宋绍兴八年董弅刻本','卷中',2,'第一叶a','第三十六叶b','卷内个别叶有折痕，已平压后摄影。'),('RES-AB007-TXT','AB007','中华书局校笺本','卷下',2,'第41页','第85页','续前卷转录，页码接排。'),('RES-AB007-TXT','AB007','中华书局校笺本','卷中',1,'第1页','第39页','据整理本正文转录，含校记；索引未录。'),('RES-AB008-IMG','AB008','南宋淳熙八年尤袤刻本','卷一',1,'第一叶a','第四十六叶b','影像自卷端摄起，卷末有衬纸。'),('RES-AB008-IMG','AB008','南宋淳熙八年尤袤刻本','卷三十',2,'第一叶a','第三十八叶b','卷内个别叶有折痕，已平压后摄影。'),('RES-AB008-TXT','AB008','上海古籍出版社《文选》标点本','卷三十',1,'第1页','第39页','据整理本正文转录，含校记；索引未录。'),('RES-AB008-TXT','AB008','上海古籍出版社《文选》标点本','卷六十',2,'第41页','第85页','续前卷转录，页码接排。'),('RES-AB009-IMG','AB009','明嘉靖四十五年谈恺刻本','卷一',1,'第一叶a','第三十四叶b','影像自卷端摄起，卷末有衬纸。'),('RES-AB009-IMG','AB009','明嘉靖四十五年谈恺刻本','卷二百五十',2,'第一叶a','第二十叶b','卷内个别叶有折痕，已平压后摄影。'),('RES-AB009-TXT','AB009','中华书局1961年点校本','卷二百五十',1,'第1页','第39页','据整理本正文转录，含校记；索引未录。'),('RES-AB009-TXT','AB009','中华书局1961年点校本','卷五百',2,'第41页','第85页','续前卷转录，页码接排。'),('RES-AB010-IMG','AB010','宋蜀大字本','篇一',1,'第一叶a','第十四叶b','影像自卷端摄起，卷末有衬纸。'),('RES-AB010-IMG','AB010','宋蜀大字本','篇二',2,'第一叶a','第十二叶b','卷内个别叶有折痕，已平压后摄影。'),('RES-AB010-TXT','AB010','中华书局整理本','篇二',1,'第1页','第39页','据整理本正文转录，含校记；索引未录。'),('RES-AB010-TXT','AB010','中华书局整理本','篇二十',2,'第41页','第85页','续前卷转录，页码接排。');
/*!40000 ALTER TABLE `resource_volume_coverage` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `textual_events`
--

DROP TABLE IF EXISTS `textual_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `textual_events` (
  `文本事件名称` varchar(200) NOT NULL COMMENT '文本事件的规范著录名称，全库唯一且非空；名称相同的原始事件描述仍须按文献语境核辨。',
  `事件类型` varchar(50) DEFAULT NULL COMMENT '历史事件类别；可根据需求细化，不能据此确定事件唯一性。',
  PRIMARY KEY (`文本事件名称`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='文本事件';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `textual_events`
--

LOCK TABLES `textual_events` WRITE;
/*!40000 ALTER TABLE `textual_events` DISABLE KEYS */;
INSERT INTO `textual_events` VALUES ('TE001 秦并天下','统一战争记述'),('TE002 赤壁交兵','战争记述'),('TE003 安史起兵','叛乱记述'),('TE004 新法推行','政治改革记述'),('TE005 本草编纂','学术著述活动'),('TE006 《天工开物》自序论述万物事理','自序内容记述'),('TE007 指南针观察','科学观察记述'),('TE008 水道与沿岸地理考述','地理记述'),('TE009 魏晋人物言行记述','人物轶事记述'),('TE010 《文选》作品编次','文学编纂活动'),('TE011 《太平广记》分类编纂','文献编纂活动'),('TE012 《论语》问答与传承','经典言行及注释记述');
/*!40000 ALTER TABLE `textual_events` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `textual_persons`
--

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

--
-- Dumping data for table `textual_persons`
--

LOCK TABLES `textual_persons` WRITE;
/*!40000 ALTER TABLE `textual_persons` DISABLE KEYS */;
INSERT INTO `textual_persons` VALUES ('TP001','秦始皇','历史人物称谓','秦王政／秦始皇','秦'),('TP002','李斯','历史人物称谓','秦代政治人物','秦'),('TP003','司马迁','历史人物称谓','史家、著述者','西汉'),('TP004','曹操','历史人物称谓','东汉末年政治与军事人物','东汉末'),('TP005','周瑜','历史人物称谓','东吴军事人物','东汉末'),('TP007','唐玄宗','历史人物称谓','唐代皇帝','唐'),('TP008','安禄山','历史人物称谓','唐代将领','唐'),('TP009','王安石','历史人物称谓','北宋政治人物','北宋'),('TP010','司马光','历史人物称谓','北宋史家、政治人物','北宋'),('TP011','李时珍','历史人物称谓','明代医药学家','明'),('TP012','宋应星','历史人物称谓','明代科技著述者','明'),('TP013','沈括','历史人物称谓','北宋科学家','北宋'),('TP014','郦道元','历史人物称谓','北魏地理学家','北魏'),('TP015','刘义庆','历史人物称谓','南朝宋宗室、文学家','南朝宋'),('TP016','陈蕃','历史人物称谓','东汉官员','东汉'),('TP017','萧统','历史人物称谓','南朝梁文选编者','南朝梁'),('TP018','李昉','历史人物称谓','北宋文臣、编纂者','北宋'),('TP019','张果','传说人物称谓','故事中的张果形象；与历史人物是否同一待考','时代待考'),('TP020','孔子','历史人物称谓','儒家思想传统中的孔子','春秋'),('TP021','何晏','历史人物称谓','《论语集解》相关注家','曹魏'),('TP022','朱熹','历史人物称谓','《论语集注》相关注家','南宋'),('TP023','阮元','历史人物称谓','十三经注疏校刻相关人物','清'),('TP024','黄盖','历史人物称谓','东吴将领，周瑜部将','东汉末'),('TP025','李密','历史人物称谓','《陈情表》作者，文中自称“臣密”','西晋');
/*!40000 ALTER TABLE `textual_persons` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `volumes`
--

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

--
-- Dumping data for table `volumes`
--

LOCK TABLES `volumes` WRITE;
/*!40000 ALTER TABLE `volumes` DISABLE KEYS */;
INSERT INTO `volumes` VALUES ('AB001','中华书局1959年点校本','卷一','五帝本纪','存',NULL),('AB001','中华书局1959年点校本','卷一百三十','太史公自序','存',NULL),('AB001','中华书局1959年点校本','卷六','秦始皇本纪','存',NULL),('AB001','南宋庆元间建安黄善夫家塾刻三家注本','卷一','五帝本纪','待考',NULL),('AB001','南宋庆元间建安黄善夫家塾刻三家注本','卷一百三十','太史公自序','存',NULL),('AB001','南宋庆元间建安黄善夫家塾刻三家注本','卷六','秦始皇本纪','存',NULL),('AB001','明嘉靖间王延喆覆宋刻本','卷一','五帝本纪','存',NULL),('AB001','明嘉靖间王延喆覆宋刻本','卷一百三十','太史公自序','存',NULL),('AB001','明嘉靖间王延喆覆宋刻本','卷六','秦始皇本纪','存',NULL),('AB002','中华书局1956年点校本','卷一','周纪一','存',NULL),('AB002','中华书局1956年点校本','卷二百一十七','唐纪','存',NULL),('AB002','中华书局1956年点校本','卷六十五','汉纪五十七','存',NULL),('AB002','元刊胡三省音注本','卷一','周纪一','存',NULL),('AB002','元刊胡三省音注本','卷二百一十七','唐纪','存',NULL),('AB002','元刊胡三省音注本','卷六十五','汉纪五十七','存',NULL),('AB002','宋刊本','卷一','周纪一','存',NULL),('AB002','宋刊本','卷二百一十七','唐纪','存',NULL),('AB002','宋刊本','卷六十五','汉纪五十七','存',NULL),('AB003','人民卫生出版社整理本','卷一','序例','存',NULL),('AB003','人民卫生出版社整理本','卷三','百病主治','存',NULL),('AB003','人民卫生出版社整理本','卷五十二','人部','存',NULL),('AB003','江西重刊本','卷一','序例','存',NULL),('AB003','江西重刊本','卷三','百病主治','存',NULL),('AB003','江西重刊本','卷五十二','人部','存',NULL),('AB003','金陵初刻本','卷一','序例','存',NULL),('AB003','金陵初刻本','卷三','百病主治','存',NULL),('AB003','金陵初刻本','卷五十二','人部','存',NULL),('AB004','上海古籍出版社整理本','卷一','乃粒','存',NULL),('AB004','上海古籍出版社整理本','卷七','乃服','存',NULL),('AB004','上海古籍出版社整理本','卷十八','珠玉','存',NULL),('AB004','崇祯十年初刊本','卷一','乃粒','存',NULL),('AB004','崇祯十年初刊本','卷七','乃服','存',NULL),('AB004','崇祯十年初刊本','卷十八','珠玉','存',NULL),('AB004','日本江户时期翻刻本','卷一','乃粒','存',NULL),('AB004','日本江户时期翻刻本','卷七','乃服','存',NULL),('AB004','日本江户时期翻刻本','卷十八','珠玉','存',NULL),('AB005','中华书局校证本','卷一','故事一','存',NULL),('AB005','中华书局校证本','卷二十六','药议','存',NULL),('AB005','中华书局校证本','卷十七','书画','存',NULL),('AB005','元大德九年东山书院刻本','卷一','故事一','存',NULL),('AB005','元大德九年东山书院刻本','卷二十六','药议','存',NULL),('AB005','元大德九年东山书院刻本','卷十七','书画','存',NULL),('AB005','明正统《道藏》本','卷一','故事一','存',NULL),('AB005','明正统《道藏》本','卷二十六','药议','存',NULL),('AB005','明正统《道藏》本','卷二十四','杂志一','待考','据公开电子文本卷次建立教学定位；具体《道藏》底本卷叶及存佚状态待馆藏本核验。'),('AB005','明正统《道藏》本','卷十七','书画','存',NULL),('AB006','中华书局《水经注校证》','卷一','河水','存',NULL),('AB006','中华书局《水经注校证》','卷三','河水','存',NULL),('AB006','中华书局《水经注校证》','卷三十四','江水','存','据《水经注》卷三十四的通行卷次建立教学定位；具体印本页叶待核。'),('AB006','中华书局《水经注校证》','卷二','河水','存',NULL),('AB006','南宋初期残宋本','卷一','河水','存',NULL),('AB006','南宋初期残宋本','卷三','河水','存',NULL),('AB006','南宋初期残宋本','卷二','河水','存',NULL),('AB006','明万历四十三年朱谋㙔《水经注笺》','卷一','河水','存',NULL),('AB006','明万历四十三年朱谋㙔《水经注笺》','卷三','河水','存',NULL),('AB006','明万历四十三年朱谋㙔《水经注笺》','卷二','河水','存',NULL),('AB007','中华书局校笺本','卷上','德行、言语','存',NULL),('AB007','中华书局校笺本','卷下','任诞、简傲等','存',NULL),('AB007','中华书局校笺本','卷中','政事、文学','存',NULL),('AB007','南宋绍兴八年董弅刻本','卷上','德行、言语','存',NULL),('AB007','南宋绍兴八年董弅刻本','卷下','任诞、简傲等','存',NULL),('AB007','南宋绍兴八年董弅刻本','卷中','政事、文学','存',NULL),('AB007','明嘉趣堂刻本','卷上','德行、言语','存',NULL),('AB007','明嘉趣堂刻本','卷下','任诞、简傲等','存',NULL),('AB007','明嘉趣堂刻本','卷中','政事、文学','存',NULL),('AB008','上海古籍出版社《文选》标点本','卷一','赋甲','存',NULL),('AB008','上海古籍出版社《文选》标点本','卷三十','诗乙','残','缺卷末三叶，末叶残损近半，其余完整。'),('AB008','上海古籍出版社《文选》标点本','卷六十','表上','存',NULL),('AB008','南宋淳熙八年尤袤刻本','卷一','赋甲','存',NULL),('AB008','南宋淳熙八年尤袤刻本','卷三十','诗乙','存',NULL),('AB008','南宋淳熙八年尤袤刻本','卷六十','表上','存',NULL),('AB008','清嘉庆十四年胡克家覆刻宋尤袤本','卷一','赋甲','存',NULL),('AB008','清嘉庆十四年胡克家覆刻宋尤袤本','卷三十','诗乙','存',NULL),('AB008','清嘉庆十四年胡克家覆刻宋尤袤本','卷六十','表上','残','缺卷末三叶，末叶残损近半，其余完整。'),('AB009','中华书局1961年点校本','卷一','神仙类','存',NULL),('AB009','中华书局1961年点校本','卷二百五十','异人类','存',NULL),('AB009','中华书局1961年点校本','卷五百','杂传类','存',NULL),('AB009','明嘉靖四十五年谈恺刻本','卷一','神仙类','存',NULL),('AB009','明嘉靖四十五年谈恺刻本','卷二百五十','异人类','残','卷端缺前二叶，末叶有虫蛀，余存。'),('AB009','明嘉靖四十五年谈恺刻本','卷五百','杂传类','存',NULL),('AB009','清抄本','卷一','神仙类','残','卷端缺前二叶，末叶有虫蛀，余存。'),('AB009','清抄本','卷二百五十','异人类','存',NULL),('AB009','清抄本','卷五百','杂传类','存',NULL),('AB010','中华书局整理本','篇一','学而','存',NULL),('AB010','中华书局整理本','篇二','为政','存',NULL),('AB010','中华书局整理本','篇二十','尧曰','存',NULL),('AB010','宋蜀大字本','卷十一','先进篇','佚','原缺，仅存目录，正文未见。'),('AB010','宋蜀大字本','卷十二','颜渊篇','佚','原缺，仅存目录，正文未见。'),('AB010','宋蜀大字本','篇一','学而','存',NULL),('AB010','宋蜀大字本','篇二','为政','存',NULL),('AB010','宋蜀大字本','篇二十','尧曰','存',NULL),('AB010','清阮元刻十三经注疏本','篇一','学而','存',NULL),('AB010','清阮元刻十三经注疏本','篇二','为政','存',NULL),('AB010','清阮元刻十三经注疏本','篇二十','尧曰','存',NULL);
/*!40000 ALTER TABLE `volumes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'ancient_humanities_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-19 18:28:30

-- 关键人物著述责任补充（与 server/data/migrations/004_data_extras.sql 保持一致）
INSERT IGNORE INTO `authorship_responsibilities`
  (`人物著录号`, `古籍编号`, `责任类型`, `核定状态`, `依据说明`)
VALUES
  ('HP016', 'AB010', '注释者', '已确认', '朱熹撰《论语集注》，为《四书章句集注》之一，元代以后成为科举通行注本；本库记载 R021 已将朱熹集注列入《论语》注释谱系。'),
  ('HP038', 'AB003', '序跋作者', '已确认', '王世贞为《本草纲目》撰序，推重此书体例与实用价值，序文冠于明万历间金陵胡承龙刻本卷首。');
