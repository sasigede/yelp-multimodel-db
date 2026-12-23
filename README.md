# Yelp 多模型数据管理实验

大数据管理课程实验：使用 Yelp 数据集，分别用 **MySQL、MongoDB、Neo4j** 完成建模、查询与优化，比较关系型、文档型和图数据库的适用场景。

> 说明：本仓库是课程实验的整理版本。原始实验记录中的数据库账号密码、本机路径等已删除，只保留查询代码和数据结构说明。

## 实验目标

使用同一份 Yelp 数据（business、user、review、tip 等），完成：

- **MySQL**：JSON 字段查询、生成列与索引、EXPLAIN 执行计划分析；
- **MongoDB**：条件查询、聚合、MapReduce、全文索引、2dsphere 地理查询；
- **Neo4j**：节点/关系建模、Cypher 多跳查询、好友最短路径；
- 对比三种数据库在数据模型、查询方式和适用场景上的差异。

## 目录结构

```
yelp-multimodel-db/
├── README.md
├── mysql_queries.sql       # MySQL 查询（JSON、索引、EXPLAIN 等）
├── mongodb_queries.js      # MongoDB 查询、聚合、MapReduce、地理查询
├── neo4j_queries.cypher    # Neo4j Cypher 查询
├── schema.md               # Yelp 数据集表/集合/字段说明
└── .gitignore
```

> 为了便于在 GitHub 网页直接上传，查询文件统一放在仓库根目录。

## 实验内容

### 1. MySQL（关系型数据库 + JSON）

数据表：`business`、`user`、`tip`；其中 `business_info`、`user_info` 为 JSON 字段。

主要操作：

- 使用 `JSON_EXTRACT`、`JSON_UNQUOTE` 从 JSON 中提取 name、city、stars、state 等字段；
- 使用 `JSON_KEYS`、`JSON_LENGTH`、`JSON_TYPE` 观察 JSON 结构；
- 使用 `JSON_SET`、`JSON_REMOVE` 修改商家营业时间、评分、用户字段；
- 使用 `JSON_OBJECTAGG`、`JSON_ARRAYAGG`、`JSON_TABLE`、`JSON_MERGE_PRESERVE` 完成 JSON 聚合与关系化转换；
- 通过 `EXPLAIN` 对比查询计划；新增由 JSON 字段计算出的生成列 `fans_virtual` 并在其上建索引，再对比执行计划；
- 使用 `JSON_OVERLAPS` 查询支持的餐饮服务属性等。

查询文件：[mysql_queries.sql](mysql_queries.sql)

### 2. MongoDB（文档型数据库）

集合：`business`、`user`、`review`；实验中还创建了 `Subreview`（前 50 万条 review）和 `Map_Reduce` 集合。

主要操作：

- 条件查询、字段投影、`$gt`、`$in`、`$or`、`$size`、`skip`/`limit`；
- 使用 `explain("executionStats")` 查看执行计划，并给 `business_id` 等字段建索引；
- 聚合管道：`$unwind`、`$group`、`$match`、`$sort`、`$avg`、`$sum`；
- 创建 `Subreview` 子集合，对 `text` 建全文索引，查询包含关键词的评论；
- 将经纬度转换为 GeoJSON 点，建 `2dsphere` 索引，查询某点 2 公里范围内的商家；
- 使用 MapReduce 统计每个城市的商家数量、总评分和平均评分；
- 使用 `$text` 与全文索引完成文本检索。

查询文件：[mongodb_queries.js](mongodb_queries.js)

> 注意：`mapReduce` 是 MongoDB 较旧的接口，在较新版本中已不推荐使用。本仓库为课程实验保留，学习时建议同时了解聚合管道写法。

### 3. Neo4j（图数据库）

节点：

- `BusinessNode`：商家
- `UserNode`：用户
- `ReviewNode`：评论
- `CategoryNode`：类别

关系：

- `UserNode -[:Review]-> ReviewNode`
- `ReviewNode -[:Reviewed]-> BusinessNode`
- `BusinessNode -[:IN_CATEGORY]-> CategoryNode`
- `UserNode -[:HasFriend]-> UserNode`

主要操作：

- 按类别查询商家、按用户查询评论过的商家；
- 用户 → 评论 → 商家的多跳查询；
- 统计商家数量最多的城市、评论数超过 20 的用户；
- 使用 `shortestPath` 查询两个用户之间的好友最短路径（最多 6 跳）；
- 使用 `WITH` 做中间聚合、平均评分与权重计算。

查询文件：[neo4j_queries.cypher](neo4j_queries.cypher)

## 数据准备

Yelp 原始数据体积较大且受 Yelp 数据许可约束，**不包含在本仓库中**；请从 Yelp 官方数据集页面获取数据后，按课程实验环境导入。表/集合与字段说明见 [schema.md](schema.md)。

- MySQL：导入 `business`、`user`、`tip` 表；
- MongoDB：导入 `business`、`user`、`review` 集合；
- Neo4j：导入 `BusinessNode`、`UserNode`、`ReviewNode`、`CategoryNode` 节点及相关关系；
- 部分 MongoDB 查询依赖 `Subreview` 集合，需先执行创建 `Subreview` 的语句。

## 运行方式

以下为示例，账号、数据库名和数据路径请按自己的环境修改：

```bash
# MySQL：先导入数据，再执行
mysql -u root -p < mysql_queries.sql

# MongoDB：先切到 yelp 库，再执行
mongosh yelp mongodb_queries.js

# Neo4j：先导入图数据，再执行
cypher-shell -u neo4j -p <your-password> -f neo4j_queries.cypher
```

## 说明

- 本项目为课程实验，不是生产环境代码；查询主要用于学习三种数据库的建模与操作。
- 仓库中不包含任何数据库密码、个人账号或本机路径；如要重新运行，请自行创建实验账号。
- Yelp 数据集及其内容受 Yelp 官方许可约束，本仓库只包含查询代码和结构说明。
