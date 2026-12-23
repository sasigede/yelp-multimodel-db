// Yelp 多模型数据管理实验 —— MongoDB 查询
// 集合：business / user / review；运行前先 use yelp。
// 注意：MapReduce 在较新 MongoDB 版本中已不推荐使用，仅作为课程实验内容保留。

// a) 条件查询与执行计划
// 1查询 review 集合的 5 条数据，跳过前 5 条
db.review.find().skip(5).limit(5).pretty()

//2查询 city 是 Las Vegas 且 BusinessAcceptsCreditCards 为 True 的 5 条商家
db.business.find(
  {
    city: "Las Vegas",
    "attributes.BusinessAcceptsCreditCards": "True"
  },
  { name: 1, city: 1, _id: 0 }
).limit(5).pretty()

//3 查询 fans > 1000 的用户（返回 user_id, name, fans）
db.user.find(
  { fans: { $gt: 1000 } },
  { _id: 0, user_id: 1, name: 1, fans: 1 }
).limit(10).pretty()

// 4 查询 stars ∈ [3,4,5] 的 review（返回 business_id, stars, useful, text）
db.review.find(
  { stars: { $in: [3, 4, 5] } },
  { _id: 0, business_id: 1, stars: 1, useful: 1, text: 1 }
).limit(10).pretty()

// 5 查询评价数 >1000 且 stars ≥4.5 的商家
db.business.find(
  { review_count: { $gt: 1000 }, stars: { $gte: 4.5 } },
  { _id: 0, name: 1, city: 1, address: 1, stars: 1 }
).limit(10).pretty()

// 6.统计总数db.user.count()
// 查看执行计划
db.user.find().explain("executionStats")

// ---------- 查询 7 ----------
db.user.find(
  {
    $or: [
      { fans: { $gt: 500 } },
      { review_count: { $gt: 1000 } }
    ]
  },
  { _id: 0, name: 1, fans: 1, review_count: 1 }
).limit(5).pretty()
// ---------- 查询 8 ----------
db.user.find(
  { friends: { $size: 50 } },
  { _id: 0, name: 1, elite: 1, fans: 1 }
).limit(5).pretty()

// ---------- 查询 9 ----------
// 原始执行计划
db.business.find({ business_id: "zSpQmEBvRe3IhTUlMSA6HQ" }).explain("executionStats")
// 添加索引优化
db.business.createIndex({ business_id: 1 })
// 对比优化后执行计划
db.business.find({ business_id: "zSpQmEBvRe3IhTUlMSA6HQ" }).explain("executionStats")

// ---------- 查询 10 ----------
db.business.aggregate([
  { $unwind: "$categories" },
  { $group: { _id: "$categories", count: { $sum: 1 } } },
  { $sort: { count: -1 } },
  { $limit: 10 }
])

// ---------- 查询 11 ----------
// 取前 50 万条数据作为子集合
db.review.aggregate([{ $limit: 500000 }, { $out: "Subreview" }])
// 建立全文索引和 useful 索引
db.Subreview.createIndex({ text: "text" })
db.Subreview.createIndex({ useful: 1 })
// 查询内容含 Chinese 且 cool>=10
db.Subreview.find(
  { $text: { $search: "Chinese" }, cool: { $gte: 10 } },
  { _id: 0, review_id: 1, text: 1 }
).sort({ review_id: 1 }).limit(5).pretty()

// ---------- 查询 12 ----------
// 为 cool 建立索引（提高筛选效率）
db.Subreview.createIndex({ cool: 1 })
聚合查询语句
db.Subreview.aggregate([
  // ① 筛选出 cool > 20 的评论
  { $match: { cool: { $gt: 30 } } },
  // ② 按 business_id 分组，统计平均评分与总 cool 值
  {
    $group: {
      _id: "$business_id",
      avg_stars: { $avg: "$stars" },
      total_cool: { $sum: "$cool" },
      review_count: { $sum: 1 }
    }
  },
  // ③ 按 business_id 升序排序
  { $sort: { _id: 1 } },
  // ④ 限制返回 10 条
  { $limit: 10 }
]).pretty();

// ---------- 查询 13 ----------
// MongoDB 的地理查询要求字段为 GeoJSON 格式。
// 因此需将原有的 longitude、latitude 转换成 geo_point：
db.business.updateMany(
  {},
  [
    {
      $set: {
        geo_point: {
          type: "Point",
          coordinates: ["$longitude", "$latitude"]
        }
      }
    }
  ]
)
// 第二步：建立地理空间索引
db.business.createIndex({ geo_point: "2dsphere" })
// 前置：拿到两个点的经纬度
var d1 = db.business.findOne({ business_id: "giC3pVVFxCRR89rApqklyw" }, { geo_point: 1, _id: 0 });
var d2 = db.business.findOne({ business_id: "42FdT6aerDE0EMReyr5jug" }, { geo_point: 1, _id: 0 });
var p1 = d1.geo_point.coordinates; // [lon, lat]
var p2 = d2.geo_point.coordinates; // [lon, lat]
var R  = 6378137;
var rad = 2000 / R; // 2km -> 弧度
// 13-1）同时在两家 2km 内（交集）
db.business.find(
  {
    $and: [
      { geo_point: { $geoWithin: { $centerSphere: [ p1, rad ] } } },
      { geo_point: { $geoWithin: { $centerSphere: [ p2, rad ] } } }
    ]
  },
  { _id: 0, name: 1, address: 1, stars: 1 }
).sort({ stars: -1 }).limit(20).pretty();
// 13-2）至少在一家 2km 内（并集）
db.business.find(
  {
    $or: [
      { geo_point: { $geoWithin: { $centerSphere: [ p1, rad ] } } },
      { geo_point: { $geoWithin: { $centerSphere: [ p2, rad ] } } }
    ]
  },
  { _id: 0, name: 1, address: 1, stars: 1 }
).sort({ stars: -1 }).limit(20).pretty();
// 在建好 2dsphere 索引后，我们选择了以 b1 为中心的 2 km 范围查询作为对比对象。
// 测试指令使用：
db.business.find({
  geo_point: { $geoWithin: { $centerSphere: [ p1, rad ] } }
}).explain("executionStats")
// 二、优化前（无索引）
// 执行前先删除索引：
db.business.dropIndexes()
// 再运行同样的 explain：
db.business.find({
  geo_point: { $geoWithin: { $centerSphere: [ p1, rad ] } }
}).explain("executionStats")
// 三、优化后（建立 2dsphere 索引）
// 重新创建索引：
db.business.createIndex({ geo_point: "2dsphere" })
// 再次运行同样的查询：
db.business.find({
  geo_point: { $geoWithin: { $centerSphere: [ p1, rad ] } }
}).explain("executionStats")


// 14.建立索引（提高筛选性能）
db.Subreview.createIndex({ date: 1, useful: 1, user_id: 1 })
// 聚合查询语句
db.Subreview.aggregate([
  // ① 过滤：字符串日期 >= "2010-01-01" 且 useful > 10
  {
    $match: {
      date: { $gte: "2010-01-01" },
      useful: { $gt: 10 }
    }
  },
  // ② 按用户分组
  {
    $group: {
      _id: "$user_id",
      total_useful: { $sum: "$useful" },
      avg_stars: { $avg: "$stars" },
      review_count: { $sum: 1 }
    }
  },
  // ③ 按 total_useful 降序
  { $sort: { total_useful: -1 } },
  // ④ 只显示前 10 条
  { $limit: 10 }
]).pretty();

// ---------- 查询 15 ----------
// Map 阶段：发出 (city, {count: 1, sum_stars: stars})
var mapFunction = function() {
  if (this.city && this.stars) {
    emit(this.city, { count: 1, sum_stars: this.stars });
  }
};
// Reduce 阶段：聚合所有商家的数量与得分总和
var reduceFunction = function(key, values) {
  var result = { count: 0, sum_stars: 0 };
  values.forEach(function(v) {
    result.count += v.count;
    result.sum_stars += v.sum_stars;
  });
  return result;
};
// Finalize 阶段：计算平均得分
var finalizeFunction = function(key, reducedValue) {
  reducedValue.avg_stars = reducedValue.sum_stars / reducedValue.count;
  return reducedValue;
};
// 执行 MapReduce
db.business.mapReduce(
  mapFunction,
  reduceFunction,
  {
    out: "Map_Reduce",
    finalize: finalizeFunction
  }
);
db.Map_Reduce.find().limit(10).pretty();
