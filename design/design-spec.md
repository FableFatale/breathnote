# 初鸣 (Breathnote) × Swiss Master v3.0 品牌与前端设计规范

> **品牌设计参考源**：对齐 `trade-new` Swiss Master Specification v12.0（Scheme B 机构冷灰/黑曜石双模基底 + Geist Cardless 去卡片化架构 + STAGE 11 品牌 11 项核心原则），结合「初鸣 · 见音口琴陪练」精密声学仪器与渐进式学习场景完成 Flutter 全端落地。
> **Flutter Token 核心实现**：[lib/src/theme/palermo_tokens.dart](file:///Users/smartisan/qinyin/lib/src/theme/palermo_tokens.dart) · [lib/src/theme/app_theme.dart](file:///Users/smartisan/qinyin/lib/src/theme/app_theme.dart) · [lib/src/theme/app_motion.dart](file:///Users/smartisan/qinyin/lib/src/theme/app_motion.dart)
> **共享组件与导航原语**：[lib/src/widgets/shared_widgets.dart](file:///Users/smartisan/qinyin/lib/src/widgets/shared_widgets.dart) · [lib/src/widgets/liquid_glass_tab_bar.dart](file:///Users/smartisan/qinyin/lib/src/widgets/liquid_glass_tab_bar.dart)

---

## 1. 升级动因：从 Palermo 2.0 到 Swiss Master v3.0 (Scheme B)

| 维度 | Palermo 2.0（旧版） | Swiss Master v3.0 · Scheme B（新版标准） |
| :--- | :--- | :--- |
| **双模基底** | 浅色 `#FAFAFA` / 深色 `#18181A`，次级字色 `#787878` 对比度偏弱 | **机构冷灰 / 黑曜石双模**：浅色 `#F7F8FA` 骨架 + `#FFFFFF` 内容面 + `#EEF0F4` 二级面；深色 `#090A0F` 黑曜石基底 + `#161922` 面板 + `#1C202B` 悬浮层 |
| **系统强调色** | 蓝 `#376CFF` 与橙 `#FE6E00` 双主色并列，深色模式成功色误用蓝色、危险色为粉红 | **单一机构钴蓝强调色（One Accent Colour）**：浅色 `#2563EB` / 深色 `#3B82F6` 独占系统激活与焦点态；音准锁定绿 `#16A34A`/`#22C55E`、吸气橙 `#EA580C`/`#FB923C`、偏差告警红 `#B91C1C`/`#DC2626` 彻底解耦 |
| **边框对比度** | 单一 `#EBEBEB` / `12%` 白边，交互控件边界存在幽灵边框（< 3:1） | **双层边框分层**：结构分割发丝线（`hairline`）保持克制轻量；可交互控件边界（`controlBorder`）对齐 WCAG 1.4.11 `≥ 3.0:1` |
| **圆角与去卡片化** | 全站 `20px` 便当盒大圆角卡片 + 28px 抽屉，存在卡片嵌套膨胀 | **Cardless by Default + 圆角收敛**：页面本体零阴影、去便当盒嵌套，改用 1px Hairline 分区与连续 KPI 走廊；业务圆角收敛至 `0px`（网格）/ `10px`（控件）/ `12px`（面板与弹窗） |
| **排版与数字** | 部分小屏标签跌破 `10px`（如 `9.5px`），数值缺少等宽约束 | **11 级字号阶梯 + 中文 ≥ 10px 下限**：所有频率 Hz、音分 `±¢`、BPM、得分、连胜与进度数字强制 `tabular-nums` 等宽对齐；微标签统一 `/ 分类名` 出版级标尺 |
| **动效阻尼** | `160ms / 240ms / 420ms` + `easeOutCubic` | **瑞士精密三档微动效**：新增 `micro 110ms` / `comp 180ms` / `layout 280ms` + `Cubic(0.16, 1.0, 0.3, 1.0)` 可打断缓动，异常/静音态立即止动 |

---

## 2. 品牌 11 项核心原则（Flutter 前端落地映射）

### A. 视觉秩序与克制基底（7 项）

1. **视觉层级 (Visual Hierarchy)**：单页仅设 1 个主视觉焦点（如「学习」的推荐主课、「调音」的音分仪表、「曲谱」的曲目检索与主曲库），按「页头 -> 连续 KPI 走廊 / 状态栏 -> 核心交互区 -> 列表明细」自上而下递降。
2. **留白与空间呼吸 (Whitespace)**：以负空间与 1px Hairline 替代便当盒嵌套，遵循格式塔接近律：`区块间距 (24px) > 组内间距 (12–16px) > 原子元素间距 (4–8px)`。
3. **8px 空间基准网格 (8-Point Grid)**：宏观间距与行高落于 `8 / 16 / 24 / 32 / 48px`，高密度声学控件内部允许 `2 / 4 / 6 / 10 / 12px` 半步微调。
4. **字号阶梯 (Type Scale)**：严格收口至 `10 / 11 / 12 / 13 / 14 / 15 / 16 / 20 / 24 / 28 / 32px`（调音核心音名特许大字号，且强制 `tabular-nums`），中文绝对下限 `≥ 10px`。
5. **单一系统强调色 (One Accent Colour)**：全站交互强调色锁定机构钴蓝（`#2563EB` / `#3B82F6`），95% 界面保持中性冷灰/黑曜石秩序；音准绿、吸气橙、偏音红严格作为稀缺声学信号。
6. **对比度门禁 (Contrast Ratio)**：正文主字 `#111318` / `#F4F5F7` 对齐 WCAG AAA；次级说明 `#525866` / `#8B93A7` 满足 WCAG AA `≥ 4.5:1`；交互控件边界满足 WCAG 1.4.11 `≥ 3.0:1`。
7. **极端克制 (Restraint)**：页面本体零浮空阴影（阴影仅限 Dialog / BottomSheet / 悬浮导航胶囊等真正的 Above-the-page 浮层），零冗余装饰与零 Emoji 泥淖。

### B. 交互打磨与体验细节（4 项）

8. **光学对齐 (Optical Alignment)**：图文按钮图标侧水平内边距较纯文字侧缩减 `2px`；数字与单位（`Hz`、`¢`、`BPM`、`天`）共享基线与 `tabular-nums`；页头标题与正文左缘垂直贯通。
9. **严谨空状态 (Empty State)**：支持四类语义场景（冷启动、筛选无匹配、未授权/未配置、异常降级），采用「清晰图元 + 事实标题 + 因果说明（≤ 2 行）+ 至多 1 个主行动按钮」骨架，严禁伪造数据。
10. **克制微交互 (Micro-interaction)**：优先可打断隐式动画与 `Cubic(0.16, 1.0, 0.3, 1.0)`；严格遵守 `AppMotion.isReduced(context)`，异常或停止监听时立即归零止动。
11. **清晰可供性 (Affordance)**：静态徽标（`Pill` / `100-400-900`）与可点击胶囊（`HarmonicaKeyPill` / `FilterChip`）通过边界对比度与按压态明确区分；不可逆危险操作独立隔离并二次确认。

---

## 3. Foundations：Scheme B Token 体系

### 3.1 Surface & Neutral 层级

| Token | Light Mode (Institutional Cool Gray) | Dark Mode (Institutional Obsidian) | 用途 |
| :--- | :--- | :--- | :--- |
| `background` (Canvas) | `#F7F8FA` | `#090A0F` | 页面骨架基底、AppBar 背景 |
| `surface` (Content) | `#FFFFFF` | `#161922` | 内容画布、面板、对话框、底部抽屉 |
| `surfaceHigh` (Muted) | `#EEF0F4` | `#1C202B` | 二级底槽、进度轨道、静态徽标中性底 |
| `text` (Primary) | `#111318` | `#F4F5F7` | 标题、正文、核心数值 |
| `muted` (Secondary) | `#525866` | `#8B93A7` | 副标题、说明文案、次级指标标签 |
| `outline` (Hairline) | `#E2E5EC` | `#262B38` | 1px 结构发丝分割线、列表分隔线 |
| `controlBorder` (WCAG ≥ 3:1) | `#8C94A6` | `#525B70` | 输入框、次级按钮、交互筛选胶囊外框 |

### 3.2 Geist `100-400-900` 语义色阶（4-Tier）

| 语义角色 | 用途映射 | `base` (Light / Dark) | `border` (Light / Dark) | `mutedFill` (Light / Dark) | `emphasis` (Light / Dark) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Cobalt Blue (`blue`)** | 系统强调 / 吹气 `↑` / 激活态 | `#2563EB` / `#3B82F6` | `#BFDBFE` / `#1E3A5F` | `#EFF6FF` / `#101D35` | `#1D4ED8` / `#93C5FD` |
| **Emerald (`green`)** | 音准锁定 (`±10¢`) / 已完成 | `#16A34A` / `#22C55E` | `#BBF7D0` / `#14532D` | `#F0FDF4` / `#092117` | `#15803D` / `#86EFAC` |
| **Orange (`orange`)** | 吸气 `↓` / 连胜徽章 | `#EA580C` / `#FB923C` | `#FED7AA` / `#5C2D12` | `#FFF7ED` / `#2A1508` | `#C2410C` / `#FDBA74` |
| **Amber (`amber`)** | 临近音准 (`10¢~25¢`) / 延迟提示 | `#B45309` / `#F59E0B` | `#FDE68A` / `#5E450B` | `#FEF8EC` / `#281800` | `#92400E` / `#FCD34D` |
| **Crimson (`red`)** | 音高偏差 (`>25¢`) / 系统危险操作 | `#B91C1C` / `#DC2626` | `#FECACA` / `#5C1D20` | `#FEF2F2` / `#2A0E11` | `#991B1B` / `#FCA5A5` |

### 3.3 圆角收敛阶梯（Radius Discipline）

- `radiusCardless = 0.0`：稠密数据行、发丝线分隔列表
- `radiusControl = 10.0`：按钮、输入框、筛选胶囊、Switch/Segment 控件
- `radiusPanel = 12.0`：面板容器、对话框、连续 KPI 走廊、底部抽屉顶部圆角（`16.0` 上限）
- 彻底废除业务表面的 `20px` 便当盒大圆角。

---

## 4. 核心组件与页面升级规划

1. **主题与动效基础层 (`palermo_tokens.dart` / `app_theme.dart` / `app_motion.dart`)**：
   - 落地 Scheme B 双模色板、WCAG 1.4.11 `controlBorder`、Geist 4-Tier 语义家族、收敛圆角（`10px / 12px`）与零阴影 `CardThemeData`；
   - 输入框聚焦遵循中性灰阶秩序（`textPrimary` 1.5px 细框，杜绝彩色污染）；
   - `AppMotion` 新增 `micro (110ms)`、`comp (180ms)`、`layout (280ms)` 与 `swissCurve = Cubic(0.16, 1.0, 0.3, 1.0)`，同时保留既有 `fast/base/slow/breathing/sheetCurve` 常量兼容。
2. **共享组件原语 (`shared_widgets.dart` / `liquid_glass_tab_bar.dart`)**：
   - `SectionLabel` 升级为 `/ SECTION` 出版级微标尺样式（`10px–11px`、高对比次级墨水 + 底部可选发丝线）；
   - `Pill` 升级为 Geist `100-400-900` 静态微标（`1px` 发丝边 + 光学对齐内边距），与可点击 `HarmonicaKeyPill`（`10px` 圆角 + `controlBorder`）清晰分离；
   - `HairlineDivider` 与 `KpiCorridor` 原语：为学习进度、曲库统计、调音指标提供去卡片化连续指标走廊；
   - `EmptyState` 支持四类场景语义与紧凑四段式骨架；
   - `LiquidGlassTabBar` 升级为机构冷灰 / 黑曜石通透玻璃胶囊 + 机构钴蓝激活指示，横屏标签字号提升至 `10.0px` 满足中文下限，且严格保持原有 5 档响应式高度与底部安全净距。
3. **四大主标签页前端演进 (`learn_screen.dart` / `songs_screen.dart` / `tuner_screen.dart` / `profile_screen.dart`)**：
   - **学习页**：顶部引入去卡片化「学习进度连续走廊」与发丝线章节切分，课程列表收口至 `12px` 面板圆角与零投影，主推课保留清晰单焦点；
   - **曲谱页**：搜索栏与筛选胶囊采用中性灰阶秩序与 `10px` 控件圆角，曲目列表行采用清晰发丝线层级与等宽成绩微标；
   - **调音页**：核心音分与频率读数强制 `tabular-nums`，状态指示严格遵循钴蓝监听 / 翡翠锁定 / 琥珀微偏 / 赤红偏离四档语义；
   - **我的页**：个人档案与设置分组去便当盒化，改用统一发丝线分组面板与清晰的交互边界。
