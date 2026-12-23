// Yelp 多模型数据管理实验 —— Neo4j Cypher 查询
// 节点：BusinessNode / UserNode / ReviewNode / CategoryNode
// 关系：Review / Reviewed / IN_CATEGORY / HasFriend

// ---------- 查询 1 ----------
MATCH (b:BusinessNode)
RETURN 
  b.name AS 商家名称,
  b.address AS 地址
LIMIT 10;

// ---------- 查询 2 ----------
MATCH (u:UserNode)
WHERE u.name = "John"
RETURN 
  u.userid AS 用户ID,
  u.fans AS 粉丝数
LIMIT 10;

// ---------- 查询 3 ----------
MATCH (c:CategoryNode {category: "Zoos"})<-[:IN_CATEGORY]-(b:BusinessNode)
RETURN 
  b.name AS 商家名称,
  b.address AS 地址
LIMIT 20;

// ---------- 查询 4 ----------
MATCH (u:UserNode)
RETURN 
  u.name AS 用户姓名,
  toInteger(u.fans) AS 粉丝数
ORDER BY 粉丝数 DESC
LIMIT 10;

// ---------- 查询 5 ----------
MATCH (u:UserNode)-[:Review]->(:ReviewNode)-[:Reviewed]->(b:BusinessNode)
WHERE b.name = "Smashburger"
RETURN 
  u.name AS 用户姓名,
  u.userid AS 用户ID
ORDER BY 用户ID
LIMIT 10;

// ---------- 查询 6 ----------
MATCH (b:BusinessNode)
WHERE toInteger(b.reviewcount) > 200
  AND toFloat(b.stars) >= 4.5
RETURN 
  b.name AS 商家名称,
  toFloat(b.stars) AS 评分,
  toInteger(b.reviewcount) AS 评论数量
ORDER BY 评分 DESC, 评论数量 DESC
LIMIT 10;

// ---------- 查询 7 ----------
MATCH (b:BusinessNode)
WHERE b.city IS NOT NULL
RETURN 
  b.city AS 城市,
  COUNT(*) AS 商家数量
ORDER BY 商家数量 DESC
LIMIT 10;

// ---------- 查询 8 ----------
MATCH (u:UserNode)-[:Review]->(r:ReviewNode)
WITH u, COUNT(r) AS 评论数量
WHERE 评论数量 > 20
RETURN 
  u.name AS 用户姓名,
  评论数量
ORDER BY 评论数量 DESC
LIMIT 10;

// ---------- 查询 9 ----------
MATCH (u:UserNode { userid: "e5ox2WnVBMXS33oH8Q45og" })
MATCH (u)-[:Review]->(:ReviewNode)-[:Reviewed]->(b:BusinessNode)
MATCH (b)-[:IN_CATEGORY]->(c:CategoryNode)
RETURN 
  u.name AS 用户姓名,
  COLLECT(DISTINCT c.category) AS 评价过的类别列表;

// ---------- 查询 10 ----------
MATCH (b:BusinessNode)<-[:Reviewed]-(rev:ReviewNode)
WITH 
  b, 
  count(rev) AS 评论数,
  avg(toFloat(rev.stars)) AS 原始平均评分
ORDER BY 评论数 DESC
LIMIT 10
RETURN 
  b.name AS 商家名称, 
  评论数, 
   (floor(原始平均评分 * 100 + 0.5)) / 100 AS 平均评分
//实现四舍五入到两位小数的手动方法
ORDER BY 平均评分 DESC;

// ---------- 查询 11 ----------
MATCH 
  (u1:UserNode {userid: 'AzhP6wwftNzFqVOc2uD6IQ'})
MATCH 
  (u2:UserNode {userid: '3TJcP0stfxjWGsLuGQgQdg'}),
  p = shortestPath((u1)-[:HasFriend*1..6]-(u2))
RETURN 
  u1.name AS 用户A, 
  u2.name AS 用户B, 
  CASE WHEN p IS NOT NULL THEN length(p) ELSE '无连接' END AS 关系度数,
  p AS 最短关系路径
LIMIT 1;

// ---------- 查询 12 ----------
MATCH (r:ReviewNode {reviewid: "fdiNeiN_hoCxCMy2wTRW9g"})-[:Reviewed]->(b:BusinessNode)
RETURN 
  r.reviewid AS 评论ID,
  b.businessid AS 商家ID,
  b.name AS 商家名称,
  b.address AS 地址,
  b.city AS 城市,
  b.stars AS 评分;

// ---------- 查询 13 ----------
MATCH (u:UserNode)-[:Review]->(rev:ReviewNode)-[:Reviewed]->(b:BusinessNode)
MATCH (b)-[:IN_CATEGORY]->(c:CategoryNode {category: "Food"})
WHERE b.city = "Phoenix"
WITH 
  b,
  COUNT(rev) AS 评论数,
  SUM(
    toFloat(u.fans) * 0.9 +
    toFloat(u.useful) * 0.2 +
    toFloat(u.funny) * 0.2 +
    toFloat(u.cool) * 0.2
  ) AS 总权重
WHERE 评论数 >= 100
RETURN
  b.name AS 商家名称,
  评论数 AS 评价数量,
  (floor((总权重 / 评论数) * 100 + 0.5)) / 100 AS 加权评分
ORDER BY 加权评分 DESC
LIMIT 10;

// ---------- 查询 14 ----------



















你在 XShell 或 mysql 命令行中看到的结果像这样：

+----------------------+-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------中间那一大串 ---------------------------------------------------------------------
是 MySQL 命令行自动绘制的表格边框。

✅ 原因分析
MySQL CLI 默认使用 “表格模式” (\G 为竖排模式，默认为横表模式)。
当单元格内容（比如 JSON）太长时：
它仍然要保持表格对齐；
所以会用很多 - 来画边框，保证视觉对齐。
也就是说：
这些横线只是表格边框，不是错误，不是多余数据。
如何让结果更美观
✅ 方法一：使用 \G 纵向显示
在你的 SQL 末尾加上 \G，会把结果变成纵向展示格式，更易读：
SELECT * FROM business LIMIT 1\G
输出示例：
*************************** 1. row ***************************
business_id: 0i1BtBKOqL50E80CxuuFzA
business_info: {
  "name": "Mahogany & More",
  "city": "Wilmington",
  "state": "DE",
  "stars": 4.5,
  ...
}
✅ 优点：
JSON 不会被压成一行；
没有横线；
可清楚看到每个字段内容。

✅ 方法二：只显示 JSON 美化结果
如果你只想看 JSON 内容，不想看表格结构，可以用：
SELECT JSON_PRETTY(business_info)
FROM business
LIMIT 1\G

结果：

*************************** 1. row ***************************
JSON_PRETTY(business_info): {
  "city": "Wilmington",
  "state": "DE",
  "stars": 4.5,
  ...
}

✅ 方法三：导出到文件查看
如果 JSON 太长、命令行看不清楚，也可以直接导出：
mysql -u root -p testdb -e "SELECT JSON_PRETTY(business_info) FROM business LIMIT 3;" > output.txt
然后在文本编辑器（如 VS Code）中打开 output.txt，查看排版清晰的 JSON。

✅ 总结
原因	说明
-------------------	是 MySQL 表格的边框线
长度特别长的列	表格被自动拉宽导致边框非常长
如何解决	使用 \G 纵向模式 或 JSON_PRETTY() 格式化查看
是否影响数据	❌ 完全不会影响查询结果

建议：
运行以下命令看看区别：
SELECT business_id, JSON_PRETTY(business_info) FROM business LIMIT 1\G


你会发现结果整洁、美观，再也没有那些超长横线。