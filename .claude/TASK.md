# Tasks — Money AI

## Sprint 1 — MVP（记账闭环 + 统计 + 智能分类）

### 1.1 项目初始化
- [x] 创建 Flutter 项目骨架（`lib/main.dart`, `lib/app.dart`）
- [x] 按 ARCHITECTURE.md 创建完整目录结构
- [x] 在 `pubspec.yaml` 确认所有依赖版本可用（新增 shared_preferences, path）

### 1.2 数据库层 — Drift
- [x] 定义 `Category` 表（id, name, icon, type, color, sortOrder）
- [x] 定义 `Transaction` 表（id, amount, categoryId, type, remark, date, createdAt）
- [x] 编写 DAO：增删改查交易、查询分类
- [x] 编写 `AppDatabase` 类，提供单例
- [x] 插入默认分类数据（10条分类记录）

### 1.3 状态管理 — Riverpod
- [x] 创建 `databaseProvider`（Drift 单例）
- [x] 创建 `categoryListProvider`（按类型筛选分类）
- [x] 创建 `selectedMonthProvider`（StateProvider，默认当月）
- [x] 创建 `monthlyTransactionsProvider`（按月查询所有交易）
- [x] 创建 `todayTransactionsProvider`（当日交易列表）
- [x] 创建 `monthlySummaryProvider`（月收入/支出/结余）
- [x] 创建 `monthlyStatsProvider`（月度分类统计）

### 1.4 路由 + 导航
- [x] 配置 GoRouter：`/`, `/add`, `/statistics`, `/settings`
- [x] 底部导航栏：Home | Statistics | Settings（3 个 tab）
- [x] Add 页面通过 FAB 进入（不在底部导航中）

### 1.5 主题
- [x] 创建 `AppTheme`：颜色、字体、间距、圆角、阴影
- [x] 定义 `AppTheme.light()` 和 `AppColors` ThemeExtension

### 1.6 首页 — 月度概览卡片
- [x] `SummaryCard` 组件：显示月支出 / 月收入 / 结余
- [x] 数字格式化（每3位加逗号）
- [x] 骨架屏加载态
- [x] 无数据态

### 1.7 首页 — 今日交易列表
- [x] `TransactionTile` 组件：分类图标 + 备注 + 金额
- [x] 支出红色金额、收入绿色金额
- [x] 按时间倒序排列、按日期分组
- [x] 空状态提示："📝 还没有记录，点击 + 记一笔吧"
- [x] 下拉刷新

### 1.8 首页 — 月份切换器
- [x] `MonthPicker` 组件：左箭头 ← 当前月份（yyyy年M月）→ 右箭头
- [x] 点击箭头更新 `selectedMonthProvider`
- [x] 不允许选择未来月份

### 1.9 记账页 — 类型切换 + 分类选择
- [x] `TypeToggle`：支出 / 收入切换按钮
- [x] `CategoryPicker`：根据当前类型显示对应分类网格
- [x] 点击分类高亮选中
- [x] 切换类型时重置已选分类

### 1.10 记账页 — 金额键盘
- [x] `AmountKeyboard` 计算器式自定义键盘
- [x] 支持数字、小数点、退格
- [x] 金额最多两位小数
- [x] 实时预览金额显示

### 1.11 记账页 — 保存交易
- [x] 备注输入框
- [x] 日期选择器（默认今天，不可选未来）
- [x] 校验：金额 > 0、必须选分类
- [x] 保存后弹出 SnackBar "记账成功"
- [x] 保存后返回首页并刷新数据

### 1.12 统计页 — 分类饼图
- [x] `CategoryPieChart`：fl_chart PieChart
- [x] 仅显示支出分类
- [x] 中心显示总支出金额
- [x] 点击扇区显示分类名+金额+百分比

### 1.13 统计页 — 分类排行
- [x] `CategoryRanking` 列表
- [x] 每行：图标 + 分类名 + 金额 + 占比进度条
- [x] 按金额降序

### 1.14 统计页 — 每日趋势图
- [x] `DailyTrendChart`：fl_chart BarChart
- [x] X轴：日期（1-31），Y轴：金额
- [x] 无数据日显示0
- [x] 触摸显示当日金额

### 1.15 设置页 — UI
- [x] 月度预算输入框
- [x] 货币符号选择（¥ / \$ / €）
- [x] AI 功能开关（智能分类 + 语音记账）
- [x] 导出 CSV 按钮（预留）
- [x] 清除数据按钮（红色 + 确认对话框）
- [x] 关于信息

### 1.16 设置页 — 数据持久化
- [x] 预算数据存储到本地（SharedPreferences）
- [x] AI 开关状态持久化
- [x] 货币符号持久化

### 1.17 AI — 智能分类
- [x] 创建 `CategoryMatcher` 类（关键词匹配）
- [x] 定义关键词映射表（覆盖7大支出分类+2大收入分类）
- [x] 在备注输入时实时调用匹配
- [x] 匹配结果高亮显示在分类网格中（边框+阴影+图标）
- [x] 保存时若未手动选分类，自动使用高置信度匹配结果

### 1.18 构建验证
- [ ] `flutter pub get` — 请在终端执行
- [ ] `flutter analyze` 零错误
- [ ] `flutter build apk --debug` 成功
- [ ] 安装到设备跑通完整流程

---

## Sprint 2（规划中）
- [ ] AI 语音记账：STT → 解析金额/分类/备注 → 预填表单
- [ ] AI 消费洞察：对比上月，生成消费提醒
- [ ] 暗色主题
- [ ] 交易编辑/删除
- [ ] 预算超支通知

## Sprint 3（规划中）
- [ ] 自然语言查账
- [ ] 账单拍照识别（OCR）
- [ ] 数据云备份
- [ ] 多币种支持
