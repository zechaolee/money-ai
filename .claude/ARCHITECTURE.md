# Architecture — Money AI

## 技术栈

| 层 | 选型 | 理由 |
|----|------|------|
| 框架 | Flutter 3.8+ | 跨平台，单代码库出 Android/iOS |
| 状态管理 | Riverpod | 编译安全，无 context 依赖，可测试 |
| 路由 | go_router | 官方推荐，声明式，支持深层链接 |
| 数据库 | Drift (SQLite) | 类型安全 ORM，流式查询，迁移方便 |
| 图表 | fl_chart | 纯 Dart 实现，高性能，可定制 |
| 国际化 | intl | 货币/日期格式化 |

---

## 路由设计

```
/ (ShellRoute)
├── /              → HomePage          (index: 0)
├── /statistics    → StatisticsPage    (index: 1)
├── /settings      → SettingsPage      (index: 2)
/add               → AddTransactionPage (FAB 进入，无底部导航)
```

**导航流程:**
```
首页 ──[FAB]──→ 记账页 ──[保存/返回]──→ 首页
  │                                       │
  ├──[底部 Tab]──→ 统计页                │
  └──[底部 Tab]──→ 设置页                │
```

---

## 状态管理 (Riverpod)

```
databaseProvider (Provider)
  └── AppDatabase 单例
       ├── categoryDao
       └── transactionDao

selectedMonthProvider (StateProvider<DateTime>)
  └── 当前选中月份，默认 DateTime.now()

categoryListProvider (FutureProvider)
  └── 依赖 databaseProvider
  └── 返回所有分类（按支出/收入筛选）

monthlyTransactionsProvider (FutureProvider)
  └── 依赖 databaseProvider + selectedMonthProvider
  └── 返回当月所有交易，按日期倒序

todayTransactionsProvider (FutureProvider)
  └── 依赖 databaseProvider
  └── 返回当日交易列表

monthlySummaryProvider (FutureProvider)
  └── 依赖 monthlyTransactionsProvider
  └── 计算 月收入 / 月支出 / 结余

monthlyStatsProvider (FutureProvider)
  └── 依赖 monthlyTransactionsProvider + categoryListProvider
  └── 返回 Map<Category, double> 分类→金额

settingsProvider (StateNotifierProvider)
  └── 管理预算、AI开关、货币符号等
  └── 持久化到 SharedPreferences
```

**数据流向:**
```
用户操作 → Widget → Provider (读) → Database (SQLite)
                      ↓
                 数据变化 → Provider (通知) → Widget (重建)
```

---

## 目录结构

```
lib/
├── main.dart                          # 入口：runApp + ProviderScope
├── app.dart                           # MaterialApp.router + 主题
│
├── core/
│   ├── database/
│   │   ├── database.dart              # AppDatabase (Drift)
│   │   ├── tables.dart                # CategoryTable, TransactionTable
│   │   └── daos.dart                  # CategoryDao, TransactionDao
│   ├── theme/
│   │   └── app_theme.dart             # light / dark ThemeData
│   └── router/
│       └── app_router.dart            # GoRouter 配置 + ShellRoute
│
├── feature/
│   ├── home/
│   │   ├── home_page.dart             # 首页
│   │   └── widgets/
│   │       ├── month_picker.dart      # 月份切换
│   │       ├── summary_card.dart      # 月度概览卡片
│   │       └── transaction_tile.dart  # 单条交易条目
│   │
│   ├── add/
│   │   ├── add_transaction_page.dart  # 记账页
│   │   └── widgets/
│   │       ├── amount_keyboard.dart   # 计算器键盘
│   │       ├── category_picker.dart   # 分类选择网格
│   │       └── type_toggle.dart       # 支出/收入切换
│   │
│   ├── statistics/
│   │   ├── statistics_page.dart       # 统计页
│   │   └── widgets/
│   │       ├── category_pie_chart.dart   # 分类饼图
│   │       ├── category_ranking.dart     # 分类排行
│   │       └── daily_trend_chart.dart    # 每日趋势
│   │
│   └── settings/
│       └── settings_page.dart         # 设置页
│
└── shared/
    ├── models/
    │   └── transaction_type.dart      # enum TransactionType { expense, income }
    └── widgets/
        └── empty_state.dart           # 通用空状态组件
```

**代码约束:**
- 每个文件 ≤ 300 行
- Feature 之间不直接引用，通过 shared 共享
- 页面只负责组装 Widget，业务逻辑在 Provider 中
- Widget 不直接访问 Drift DAO，通过 Provider

---

## 数据库设计

```
Category
  id         INTEGER PRIMARY KEY AUTOINCREMENT
  name       TEXT NOT NULL              -- 餐饮、交通...
  icon       TEXT NOT NULL              -- emoji: 🍔
  type       TEXT NOT NULL              -- 'expense' | 'income'
  color      TEXT NOT NULL              -- #FF7043
  sortOrder  INTEGER DEFAULT 0

Transaction
  id          INTEGER PRIMARY KEY AUTOINCREMENT
  amount      REAL NOT NULL             -- 金额（正数）
  categoryId  INTEGER NOT NULL          -- FK → Category.id
  type        TEXT NOT NULL             -- 'expense' | 'income'
  remark      TEXT DEFAULT ''           -- 备注
  date        TEXT NOT NULL             -- 交易日期 YYYY-MM-DD
  createdAt   TEXT NOT NULL             -- 创建时间 ISO8601
```

**索引:**
- `Transaction(date)` — 按日期查询最频繁
- `Transaction(categoryId)` — 分类统计

---

## 分层原则

```
┌─────────────────────┐
│   UI Layer (pages)  │  ← 只负责展示 + 事件分发
├─────────────────────┤
│   State (providers) │  ← 业务逻辑 + 数据聚合
├─────────────────────┤
│   Data (Drift DAO)  │  ← 数据库 CRUD
├─────────────────────┤
│   SQLite            │  ← 本地存储
└─────────────────────┘

依赖方向: UI → State → Data → SQLite
（上层依赖下层，下层不感知上层）
```
