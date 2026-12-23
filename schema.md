#                数据库结构说明

## yelp数据集结构说明

### MySQL数据说明
数据库由business，tip以及user三个表组成。
其中，business一共有两列，第一列是business_id，它是字符串类型；第二列是business_info，它是JSON类型。

首先执行以下SQL语句：
```sql
select business_id, JSON_PRETTY(business_info) as business_info from business limit 1;
```

它的格式如下所示：


```json
| ---kPU91CF4Lq2-WlRu9Lw |            //这是它的business_id

//下面是它的business_info
{
  "city": "New Port Richey",
  "name": "Frankie's Raw Bar",
  "hours": {
    "Friday": "11:0-22:0",
    "Monday": "0:0-0:0",
    "Tuesday": "11:0-21:0",
    "Saturday": "11:0-22:0",
    "Thursday": "11:0-21:0",
    "Wednesday": "11:0-21:0"
  },
  "stars": 4.5,
  "state": "FL",
  "address": "4903 State Rd 54",
  "is_open": 1,
  "latitude": 28.2172884,
  "longitude": -82.7333444,
  "attributes": {
    "BYOB": "True",
    "WiFi": "u'no'",
    "HasTV": "False",
    "Caters": "True",
    "Alcohol": "u'none'",
    "Corkage": "False",
    "Ambience": "{'touristy': False, 'hipster': False, 'romantic': False, 
    'divey': False, 'intimate': False, 'trendy': False, 'upscale': False,
    'classy': True, 'casual': False}",
    "BikeParking": "True",
    "DogsAllowed": "True",
    "OutdoorSeating": "True",
    "BusinessParking": "{'garage': False, 'street': False, 'validated': False, 
    'lot': True, 'valet': False}",
    "RestaurantsTakeOut": "True",
    "RestaurantsDelivery": "False",
    "WheelchairAccessible": "True",
    "BusinessAcceptsBitcoin": "False",
    "RestaurantsReservations": "False",
    "RestaurantsTableService": "True",
    "BusinessAcceptsCreditCards": "True"
  },
  "categories": "Seafood, Restaurants, Latin American, Food, Food Trucks",
  "postal_code": "34652",
  "review_count": 24
} 
|
```
可以看到在hours，attributes中又包含若干键值对，hours表示该商户的开店时间，attributes表示该商户的一些属性，hours以及attributes的内容以及键值对的数量不是固定的，比如，一个商户可能有属性BikeParking，另一个则没有；同理，一个商户可能会在周天歇业，因此它的hours里边不会有Sunday，但是可能另一个商户在周天营业，它的hours里就会有Sunday。


user与business类似，它由user_id与user_info两列组成，user_id是字符串类型,而user_info则是JSON类型，执行下面的语句：

```sql
select user_id, JSON_PRETTY(user_info) as user_info from user limit 1;
```

```json
| ---1lKK3aKOuomHnwAkAow |        //user_id 

//下面是user_info
{
  "cool": 206,
  "fans": 17,
  "name": "Monera",
  "elite": "2010,2011,2012",
  "funny": 181,
  "useful": 510,
  "friends":"这里面是该用户朋友的user_id",
  "review_count": 266,
  "average_stars": 3.93,
  "yelping_since": "2007-06-04 01:37:45",
  "compliment_hot": 2,
  "compliment_cool": 9,
  "compliment_cute": 1,
  "compliment_list": 0,
  "compliment_more": 3,
  "compliment_note": 5,
  "compliment_funny": 9,
  "compliment_plain": 9,
  "compliment_photos": 0,
  "compliment_writer": 9,
  "compliment_profile": 2
} 
|

```

对于tip表，执行如下语句：

```sql
select * from tip limit 1;
```

![查询结果](/home/anqian/Pictures/截图/5_1.png)

它存储了用户对商户的评论数据，它包含三个字段，user_id, business_id以及tip_info，tip_info是JSON类型，它包含三个键值对，分别是评论的日期date，评论的内容text，以及评论的点赞数compliment

### MonGoDB数据说明

数据库由business，user以及review表组成，分别执行查询命令来查看它们的结构：

查看business结构

```sql
db.business.find().limit(1)
```

查询结果如下，它的结构与MySQL相差不大

```json
[
  {
    _id: ObjectId('6016c6b4af81085b0f2183c1'),
    business_id: '1SWheh84yJXfytovILXOAQ',
    name: 'Arizona Biltmore Golf Club',
    address: '2818 E Camino Acequia Drive',
    city: 'Phoenix',
    state: 'AZ',
    postal_code: '85016',
    latitude: 33.5221425,
    longitude: -112.0184807,
    stars: 3,
    review_count: 5,
    is_open: 0,
    attributes: { GoodForKids: 'False' },
    categories: [ 'Golf', 'Active Life' ],
    hours: null,
    loc: { type: 'Point', coordinates: [ -112.0184807, 33.5221425 ] }
  }
]
```

查看user结构

```sql
db.user.find().limit(1)
```

```json
[
  {
    _id: ObjectId('600d35c72cb85d6290190e31'),
    user_id: 'l6BmjZMeQD3rDxWUbiAiow',
    name: 'Rashmi',
    review_count: 95,
    yelping_since: '2013-10-08 23:11:33',
    useful: 84,
    funny: 17,
    cool: 25,
    elite: '2015,2016,2017',
    friends: [
      'c78V-rj8NQcQjOI8KP3UEA',
      'alRMgPcngYSCJ5naFRBz5g',
      'ajcnq75Z5xxkvUSmmJ1bCg',
      'BSMAmp2-wMzCkhTfq9ToNg',
      'jka10dk9ygX76hJG0gfPZQ',
      'dut0e4xvme7QSlesOycHQA',
      'l4l5lBnK356zBua7B-UJ6Q',
      '0HicMOOs-M_gl2eO-zES4Q',
      '_uI57wL2fLyftrcSFpfSGQ',
      'T4_Qd0YWbC3co6WSMw4vxg',
      'iBRoLWPtWmsI1kdbE9ORSA',
      'xjrUcid6Ymq0DoTJELkYyw',
      'GqadWVzJ6At-vgLzK_SKgA',
      'DvB13VJBmSnbFXBVBsKmDA',
      'vRP9nQkYTeNioDjtxZlVhg',
      'gT0A1iN3eeQ8EMAjJhwQtw',
      '6yCWjFPtp_AD4x93WAwmnw',
      '1dKzpNnib-JlViKv8_Gt5g',
      '3Bv4_JxHXq-gVLOxYMQX0Q',
      'ikQyfu1iViYh8T0us7wiFQ',
      'f1GGltNaB7K5DR1jf3dOmg',
      'tgeFUChlh7v8bZFVl2-hjQ',
      '-9-9oyXlqsMG2he5xIWdLQ',
      'Adj9fBPVJad8vSs-mIP7gw',
      'Ce49RY8CKXVsTifxRYFTsw',
      'M1_7TLi8CbdA89nFLlH4iw',
      'wFsNv-hqbW_F5-IRqfBN6g',
      '0Q1L7zXHocaUZ2gsG2XJeg',
      'cBFgmOCBdhYa0xoFEAzp_g',
      'VrD_AgiFvzqtlR15vir3SQ',
      'cpE-7HK514Sr5vpSen9CEQ',
      'F1UYelhPFB-zIKlt0ygIZg',
      'CQAL1hvsLMCzuJf9AglsXw',
      '1KnY1wr15WfEWIRLB9IS6g',
      'QWFQ-kXBiLbid-lm5Jr3dQ',
      'nymT8liFugCrM16lTy0ZfQ',
      'qj69bdd885heDvUPCyHd2Q',
      'DySCZZcgbdrlHgEovk5y9w',
      'lZMJIDuvhT9Dy4KyquLXyA',
      'b_9Gn7wS93AoPZPR0dIJqQ',
      'N07g1IaLh0_6sUjtiSRe4w',
      'YdfPX_7DxSnKvvdCJ57iOw',
      '8GYryZPD22W7WgQ8kvMkEQ',
      'cpQmAgOWatghp14h1pn1dQ',
      'EnchhymLYMqftCRjqvVWmw',
      '-JdfKhFktE7Zs9BMDFcPeQ',
      'uWhC9eof98zPkvsalgaqJw',
      'eyTlNDDaiPatfe6mheIZ0g',
      'VfHq0o73aKsODvfAhwAQtg',
      'kvD5tICngLAaQDujSFWupA',
      'dXacwEhqi9-3_XT6JeH0Og',
      'NfU0zDaTMEQ4-X9dbQWd9A',
      'cTHWBdjSKbctSUIvWsgFxw',
      '3IEtCbSDF5t7RkZ20T6s9A',
      'HJJXTrp6UybYyPdQ9DA0JA',
      'JaXogQFVjzGRAeBvzamBHg',
      'NUonfKkjS1iVqnNITtgXZg',
      'D5vaJAYp0sOrGfsj9qvsMA',
      'H27Ecbwwu4FGAlLgICourw',
      'S8HrLmMiE4u8FWYWkNEoTw',
      'Io36Y3xWQcIX9rYvPcYfXQ',
      'J5mcqh8KxYpqjaLBNlwcig',
      '-nTB3_08g06fD0GT8AtDBQ',
      'wMpFA46lihK8oFns_5p65A',
      'RZGFJHeomGJCWp3xcL3ejA',
      'ZoQSzzXoSP1RxOD4Amv9Bg',
      'qzM0EB0SkuuGIFv0adjQAQ',
      'HuM6vvuveken-fPZ7d4olA',
      'H3oukHpGpn9n_mJwSDSQyQ',
      'PkmsJsQ8FIZe8eh8c_u96g',
      'wSByVbwME4MzgkJaFyfvNg',
      'YEVqknoDmrHAoUbHX0nPnA',
      'li3vsK1XAPmeJYAUTYflHQ',
      'MKc8yXi0glbPYt0Qb4PECw',
      'fQPH6W9fksi27gkuUPnFaA',
      'amrCMrDsoRetYFg2kwwdFA',
      '84dVQ6n6r2ezNaTuc7RkKA',
      'yW9QjWY0olv5-uRKv3t_Kw',
      '5XJDj7c3eoidfQ3jW18Zgw',
      'txSc6a6pIDctvwyBeu7Aqg',
      'HFbbDCyyqP9xPkUlcxeIdg',
      'hTUv5oh2do6Z3OppPuuiJA',
      'gSqonG9J4fNM-fl_fE71AA',
      'pd9mgTFpBTg5F9x-MsczNg',
      'j3VE22V2GcHiH8UZxfFLfw',
      'NYXlMW-T-3V4Jqr4r-i0Wg',
      'btxgAZedxX8IWhMifA7Xkg',
      '-Hp5mPLiRJNFnyeX5Ygzag',
      'P6-DwVg6-t2JuQwIUEk0iQ',
      'OI2TvxYvZrAodBG_RF53Xw',
      'bHxf_VPKmZur1Bier-6A2A',
      'Et_Sb39cVm81_Xe9HDM8ZQ',
      '5HwGl2UyYbaRq8aD6YC-fA',
      'ZK228WMcCKLo5thcjD7rdw',
      'iTf8wojwfm0NOi7dOiz3Nw',
      'btYRxQYNJjpecflNHtFH0A',
      'Kgo42FzpW_dXFgDKoewbtg',
      'MNk_1Q_dqOY3xxHZKeO8VQ',
      'AlwD504T9k0m5lkg3k5g6Q'
    ],
    fans: 5,
    average_stars: 4.03,
    compliment_hot: 2,
    compliment_more: 0,
    compliment_profile: 0,
    compliment_cute: 0,
    compliment_list: 0,
    compliment_note: 1,
    compliment_plain: 1,
    compliment_cool: 1,
    compliment_funny: 1,
    compliment_writer: 2,
    compliment_photos: 0
  }
]

```

查看review结构

```sql
db.review.find().limit(1)
```

```json
[
  {
    _id: ObjectId('600d7ea4f5e9bd91d7c30018'),
    review_id: 'Q1sbwvVQXV2734tPgoKj4Q',
    user_id: 'hG7b0MtEbXx5QzbzE6C_VA',
    business_id: 'ujmEBvifdJM6h6RLv4wQIg',
    stars: 1,
    useful: 6,
    funny: 1,
    cool: 0,
    text: 'Total bill for this horrible service? Over $8Gs. These crooks 
    actually had the nerve to charge us $69 for 3 pills. I checked 
    online the pills can be had for 19 cents EACH! Avoid Hospital ERs 
    at all costs.',
    date: '2013-05-07 04:34:36'
  }
]

```

与MySQL中的tip相比多出了一些信息，比如useful，funny，cool等


### Neo4j数据说明

由于Neo4j具有图形化的界面，可以点击左侧的节点，然后就会在右侧展示出它的数据结构，比较方便查看。

这里需要说明一下各个节点之间的关系：

```sql
(BusinessNode)-[IN_CITY]->(CityNode)
(UserNode)-[Review]->(ReviewNode)
(BusinessNode)<-[Reviewed]-(ReviewNode)
(UserNode)-[HasFreind]-(UserNode)
(BusinessNode)-[IN_CATEGORY]->(CategoryNode)
```

## m2bench数据说明
该数据集包含三部分数据，主要包括：
### MySQL
Customer表包括消费者id，个人id，性别，生日，邮编，住址等信息
```json
+------------------+-----------+--------+---------------+---------+-----------------+-------------------+-------+
| customer_id      | person_id | gender | date_of_birth | zipcode | city            | county            | state |
+------------------+-----------+--------+---------------+---------+-----------------+-------------------+-------+
| AAAAAAAAAAABAAAA |      3626 | F      | 1962-06-25    | 70150   | Bunker Hill     | Washington Parish | LA    |
| AAAAAAAAAAACAAAA |      7236 | F      | 1973-05-05    | 54466   | Mountain View   | Swift County      | MN    |
| AAAAAAAAAABAAAAA |       224 | F      | 1941-06-05    | 76938   | Cordova         | Union Parish      | LA    |
| AAAAAAAAAABBAAAA |      3848 | F      | 1955-09-30    | 52477   | Pleasant Valley | Beltrami County   | MN    |
| AAAAAAAAAABCAAAA |      7458 | F      | 1975-05-03    | 38054   | Mount Zion      | Paulding County   | GA    |
| AAAAAAAAAACAAAAA |       452 | F      | 1957-05-09    | 74136   | Pleasant Grove  | Hamilton County   | TX    |
| AAAAAAAAAACBAAAA |      4077 | F      | 1953-07-07    | 39003   | Riverview       | Long County       | GA    |
| AAAAAAAAAACCAAAA |      7679 | F      | 1935-12-21    | 20534   | Crossroads      | Hoke County       | NC    |
| AAAAAAAAAADAAAAA |       681 | F      | 1925-06-22    | 64289   | Woodville       | Camden County     | MO    |
| AAAAAAAAAADBAAAA |      4300 | F      | 1973-04-04    | 88048   | Salem           | Douglas County    | NV    |
+------------------+-----------+--------+---------------+---------+-----------------+-------------------+-------+

```
Brand表包括品牌id，名字，所在国家，产业等信息
```json
+----------+-------------------------------+-----------+----------------+
| brand_id | name                          | country   | industry       |
+----------+-------------------------------+-----------+----------------+
|        0 | Signia_(sportswear)           | Argentina | Amateur Sports |
|        1 | Elfin_Sports_Cars             | Australia | Amateur Sports |
|        2 | International_Sports_Clothing | Australia | Amateur Sports |
|        3 | Alpha_Sports                  | Australia | Amateur Sports |
|        4 | Nomis                         | Australia | Amateur Sports |
|        5 | Fischer_(company)             | Austria   | Amateur Sports |
|        6 | Donnay_(sports)               | Belgium   | Amateur Sports |
|        7 | Topper_(sports)               | Brazil    | Amateur Sports |
|        8 | Penalty_(sports_manufacturer) | Brazil    | Amateur Sports |
|        9 | Olympikus                     | Brazil    | Amateur Sports |
+----------+-------------------------------+-----------+----------------+

```
Product表中包含产品id，名字，价格和所属品牌id等信息
```json+------------+-----------------------------------------------------------------------------------------+-------+----------+
| product_id | title                                                                                   | price | brand_id |
+------------+-----------------------------------------------------------------------------------------+-------+----------+
| 2094869245 | 5 LED Bicycle Rear Tail Red Bike Torch Laser Beam Lamp Light                            |  8.26 |       16 |
| 7245456259 | Black Mountain Products Single Resistance Band - Door Anchor and Starter Guide Included | 10.49 |       12 |
| B000002NUS | Outers Universal 32-Piece Blow Molded Gun Cleaning Kit                                  | 21.99 |       36 |
| B00000IURU | Pacific Play Tents Playchute 10' Parachute (Colors and Designs May Vary)                | 34.99 |       54 |
| B00000IUX5 | Find Me 6ft Tunnel                                                                      |  32.4 |       30 |
| B0000224UE | Victorinox Swiss Army SwissTool with Pouch                                              | 89.95 |       33 |
| B00002ND6V | Rubbermaid 20 qt. Water Cooler                                                          | 36.06 |        5 |
| B000030056 | Intex Recreation Tote-N-Float Wave Mat 58807E Inflatable Toys (Colors May Vary)         | 12.58 |       23 |
| B00004NKIQ | Franklin Sports Adjustable Soccer Rebounder (6-Feet by 4-Feet)                          | 38.89 |       34 |
| B00004T1JH | Franklin Sports MLB 5 Piece Rubber Base Set                                             | 10.88 |        5 |
+------------+-----------------------------------------------------------------------------------------+-------+----------+
```

### MongoDB
包含两个表，订单信息和评价信息
```json
[
  {
    _id: ObjectId('68e8e175c26ecf76a980a8a8'),
    order_id: 'c3e15faf-e338-4ed5-9bbb-bbcd15295fd7',
    customer_id: 'AAAAAAAABONAAAAA',
    order_date: '2018-09-22',
    total_price: 1933.53,
    order_line: [
      {
        product_id: 'B005G2G2SQ',
        title: 'ESEE-6 Plain Black Blade With Grey Removable Lined Micarta Handles 1095 Carbon Steel 57-Rc',
        price: 140.05
      },
      {
        product_id: 'B001CJ2LQ4',
        title: 'Aimpoint M4s 2 Minute of Angle QRP2 CompM4 Sight with Mount',
        price: 804.95
      },
      {
        product_id: 'B003DO5L3G',
        title: 'Lee Precision Load Master 223 Remington Reloading Rifle Kit (Red)',
        price: 249.26
      },
      {
        product_id: 'B0017U1MJU',
        title: "Casio Men's PAW1500-1V Pathfinder Multi-Band Solar Atomic Ultimate Watch",
        price: 190.27
      },
      {
        product_id: 'B007SYGLZO',
        title: 'Armasight Spark CORE Multi-Purpose Night Vision Monocular',
        price: 549
      }
    ]
  }
]
```

```json
[
  {
    _id: ObjectId('68e8e17b0a7d8e96edcb690f'),
    order_id: 'c3e15faf-e338-4ed5-9bbb-bbcd15295fd7',
    product_id: 'B007SYGLZO',
    rating: 4,
    feedback: 'I like it. My friend bought it, too.'
  }
]
```

### neo4j
其中包含两类节点，用户节点Person,购物标签Shopping_Hashtag
还有两类关系，关系如下
```json
(Person)-[follows]->(Person)
(Person)-[Intersted_in]->(Shopping_Hashtag)
```