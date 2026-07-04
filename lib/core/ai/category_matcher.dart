/// Local keyword-based category matcher.
/// Suggests a category based on the user's remark text.
class CategoryMatcher {
  /// Keyword → category name mapping.
  static const _keywordMap = {
    '餐饮': [
      '麦当劳', '肯德基', '外卖', '午餐', '晚饭', '早餐', '火锅', '烧烤',
      '奶茶', '咖啡', '买菜', '食堂', '餐厅', '饭店', '小吃', '水果',
      '汉堡', '披萨', '寿司', '面条', '米饭', '面包', '蛋糕', '冰淇淋',
      '聚餐', '喝酒', '夜宵', '零食',
    ],
    '交通': [
      '地铁', '公交', '打车', '滴滴', '加油', '停车', '高铁', '机票',
      '火车', '共享单车', '骑行', '出租车', '油费', '过路费', '代驾',
    ],
    '购物': [
      '淘宝', '京东', '拼多多', '衣服', '鞋子', '数码', '手机', '电脑',
      '超市', '商场', '网购', '日用品', '电器', '化妆品', '护肤品',
      '包包', '首饰', '眼镜', '书', '文具',
    ],
    '娱乐': [
      '电影', '游戏', 'KTV', '旅游', '景点', '门票', '健身', '游泳',
      '音乐', '会员', '视频', '直播', '演出', '演唱会', '按摩', 'SPA',
    ],
    '住房': [
      '房租', '水电', '物业', '煤气', '网费', '维修', '房贷', '电费',
      '水费', '暖气', '宽带', '装修', '家具',
    ],
    '医疗': [
      '药', '医院', '挂号', '体检', '牙科', '诊所', '中药', '西药',
      '看病', '急诊', '住院', '手术', '疫苗',
    ],
    '工资': [
      '工资', '奖金', '报销', '补贴', '兼职', '副业', '提成', '分红',
    ],
    '理财': [
      '基金', '股票', '利息', '理财', '收益', '股息', '余额宝',
    ],
  };

  /// Match remark text against keyword map.
  /// Returns (categoryName, confidence) where confidence is 'high', 'medium', or 'low'.
  static ({String categoryName, String confidence})? match(String remark) {
    if (remark.trim().isEmpty) return null;

    // Exact match (contains keyword)
    for (final entry in _keywordMap.entries) {
      for (final keyword in entry.value) {
        if (remark.contains(keyword)) {
          return (categoryName: entry.key, confidence: 'high');
        }
      }
    }

    // Fuzzy match: check if any keyword shares common chars
    for (final entry in _keywordMap.entries) {
      for (final keyword in entry.value) {
        if (_fuzzyMatch(remark, keyword)) {
          return (categoryName: entry.key, confidence: 'medium');
        }
      }
    }

    return null;
  }

  /// Simple fuzzy match: at least 50% chars overlap or edit distance ≤ 1
  static bool _fuzzyMatch(String a, String b) {
    if (b.length < 2) return false;
    // Check if short keyword fully appears as substring of remark
    if (a.contains(b)) return true;
    // For 2-char keywords, just check substring
    if (b.length <= 2 && b.length >= 1) {
      return a.contains(b);
    }
    // Overlap ratio
    final aChars = a.split('').toSet();
    final bChars = b.split('').toSet();
    final overlap = aChars.intersection(bChars).length;
    final ratio = overlap / bChars.length;
    return ratio >= 0.5;
  }
}
