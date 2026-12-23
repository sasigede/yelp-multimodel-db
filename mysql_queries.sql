-- Yelp 多模型数据管理实验 —— MySQL 查询
-- 数据表：business / user / tip（JSON 字段：business_info / user_info）
-- 环境：MySQL 8.x；请先导入 Yelp 数据。
-- 默认数据库 test，如不同请修改下一行。
USE test;

-- ---------- 查询 1 ----------
SELECT
  business_id,
  JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.name')) AS name,
  JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.city')) AS city,
  JSON_EXTRACT(business_info, '$.stars') AS stars,
  JSON_PRETTY(business_info) AS full_info
FROM business
WHERE JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.city')) = 'Nashville'
ORDER BY JSON_EXTRACT(business_info, '$.stars') DESC
LIMIT 5;

-- ---------- 查询 2 ----------
SELECT
  business_id,
  JSON_KEYS(JSON_EXTRACT(business_info, '$.attributes')) AS attr_keys,
  JSON_LENGTH(JSON_KEYS(JSON_EXTRACT(business_info, '$.attributes'))) AS key_count
FROM business
WHERE JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.state')) = 'NJ'
ORDER BY key_count DESC
LIMIT 5;

-- ---------- 查询 3 ----------
SELECT
  JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.name')) AS name,
  JSON_EXTRACT(business_info, '$.stars') AS stars,
  JSON_EXTRACT(business_info, '$.hours') AS hours,
  JSON_EXTRACT(business_info, '$.latitude') AS latitude,
  JSON_TYPE(JSON_EXTRACT(business_info, '$.hours')) AS hours_type,
  JSON_TYPE(JSON_EXTRACT(business_info, '$.latitude')) AS lat_type
FROM business
ORDER BY name
LIMIT 5;


-- ---------- 查询 4 ----------
SELECT
  JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.name')) AS name,
  JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.city')) AS city,
  JSON_EXTRACT(business_info, '$.stars') AS stars
FROM business
WHERE JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.state')) = 'CA'
  AND JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.attributes.BusinessAcceptsBitcoin')) = 'True'
ORDER BY stars DESC, name ASC
LIMIT 20;

-- ---------- 查询 5 ----------
-- 第一步：查看执行计划
EXPLAIN
SELECT
  JSON_UNQUOTE(JSON_EXTRACT(user_info, '$.user_id')) AS user_id,
  JSON_UNQUOTE(JSON_EXTRACT(user_info, '$.name')) AS name,
  JSON_EXTRACT(user_info, '$.fans') AS fans
FROM user
WHERE JSON_EXTRACT(user_info, '$.fans') > 500
ORDER BY JSON_EXTRACT(user_info, '$.fans') DESC
LIMIT 10;

第二步：创建虚拟列 + 索引后重新执行
ALTER TABLE user
ADD COLUMN fans_virtual INT
GENERATED ALWAYS AS (JSON_EXTRACT(user_info, '$.fans')) STORED,
--值在插入/更新时自动计算并存储
ADD INDEX idx_fans_virtual (fans_virtual);

EXPLAIN
SELECT
  JSON_UNQUOTE(JSON_EXTRACT(user_info, '$.user_id')) AS user_id,
  JSON_UNQUOTE(JSON_EXTRACT(user_info, '$.name')) AS name,
  fans_virtual
FROM user
WHERE fans_virtual > 500
ORDER BY fans_virtual DESC
LIMIT 10;

-- ---------- 查询 6 ----------
-- 修改前查看
SELECT JSON_PRETTY(business_info) AS before_pretty
FROM business
WHERE business_id = '0i1BtBKOqL50E80CxuuFzA';

-- 修改
UPDATE business
SET business_info = JSON_SET(
      JSON_SET(
        JSON_SET(business_info, '$.attributes.CarParking', 'True'),
        '$.hours.Sunday', '12:0-22:0'
      ),
      '$.stars', 4.5
    )
WHERE business_id = '0i1BtBKOqL50E80CxuuFzA';

-- 修改后查看
SELECT JSON_PRETTY(business_info) AS after_pretty
FROM business
WHERE business_id = '0i1BtBKOqL50E80CxuuFzA';

-- ---------- 查询 7 ----------
-- 复制一条
INSERT INTO user (user_id, user_info)
SELECT 'test', user_info
FROM user
WHERE JSON_UNQUOTE(JSON_EXTRACT(user_info, '$.name')) = 'Monera';

-- 删除键
UPDATE user
SET user_info = JSON_REMOVE(user_info, '$.cool', '$.funny')
WHERE user_id = 'test';

-- 查看结果
SELECT JSON_PRETTY(user_info)
FROM user
WHERE user_id = 'test';

-- ---------- 查询 8 ----------
SELECT
  state,
  JSON_OBJECTAGG(city, city_count) AS city_count_json
FROM (
  SELECT 
    JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.state')) AS state,
    JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.city')) AS city,
    COUNT(*) AS city_count
  FROM business
  GROUP BY state, city
) AS city_stats
GROUP BY state
ORDER BY state ASC
LIMIT 5;



-- ---------- 查询 9 ----------
SELECT
  JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.city')) AS city,
  JSON_ARRAYAGG(
    JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.categories'))
  ) AS category_array
FROM business
GROUP BY JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.city'))
LIMIT 5;


-- ---------- 查询 10 ----------
SELECT
  business_id,
  JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.name')) AS name,
  JSON_UNQUOTE(JSON_EXTRACT(business_info, '$.address')) AS address,
  JSON_EXTRACT(business_info, '$.stars') AS stars,
  JSON_EXTRACT(business_info, '$.review_count') AS review_count
FROM business
WHERE JSON_OVERLAPS(
        JSON_EXTRACT(business_info, '$.attributes'),
        JSON_OBJECT(
          'RestaurantsTakeOut', 'True',
          'RestaurantsDelivery', 'True',
          'RestaurantsReservations', 'True'
        )
      )
ORDER BY stars DESC, review_count DESC
LIMIT 10;


-- ---------- 查询 11 ----------
SELECT
  JSON_UNQUOTE(JSON_EXTRACT(user_info, '$.name')) AS name,
  JSON_EXTRACT(user_info, '$.funny') AS funny,
  JSON_EXTRACT(user_info, '$.cool') AS cool,
  JSON_EXTRACT(user_info, '$.useful') AS useful,
  JSON_ARRAY(
    JSON_EXTRACT(user_info, '$.funny'),
    JSON_EXTRACT(user_info, '$.useful'),
    JSON_EXTRACT(user_info, '$.cool'),
    JSON_EXTRACT(user_info, '$.funny') + JSON_EXTRACT(user_info, '$.useful') + JSON_EXTRACT(user_info, '$.cool')
  ) AS score_array
FROM user
WHERE JSON_EXTRACT(user_info, '$.fans') > 1000
LIMIT 10;


-- ---------- 查询 12 ----------
SELECT
  b.business_id,
  JSON_MERGE_PRESERVE(
    b.business_info,
    JSON_ARRAYAGG(t.tip_info)
  ) AS merged_json
FROM business b
JOIN tip t
  ON b.business_id = t.business_id
WHERE b.business_id = '-hWqt93mXwiPUmS12suf6w'
GROUP BY b.business_id;


-- ---------- 查询 13 ----------
SELECT
  jt.business_id,
  jt.name,
  jt.city,
  jt.state,
  jt.stars,
  jt.address
FROM business AS b
JOIN JSON_TABLE(
  b.business_info,
  '$'
  COLUMNS (
    business_id VARCHAR(25) PATH '$.business_id',
    name VARCHAR(100) PATH '$.name',
    stars DECIMAL(2,1) PATH '$.stars',
    state VARCHAR(5) PATH '$.state',
    city VARCHAR(50) PATH '$.city',
    address VARCHAR(255) PATH '$.address'
  )
) AS jt
ORDER BY jt.business_id
LIMIT 10;






























