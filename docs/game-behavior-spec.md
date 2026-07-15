# SuperAttack 可观察行为规范

## 证据规则

“已确认”表示有 SWF 标签、经审查反编译动作或静态导出证据；“推测”表示只有命名或不完整控制流支持。本文不把推测作为生产规则。反编译代码仅用于行为参考，不作为新项目源码。

核心证据：

- `reference/manifests/swf-inventory.json`：容器、帧率、时间轴和标签事实。
- `reference/manifests/extraction-audit.json`：全部隔离导出文件及风险引用。
- `reference/manifests/decompiled-audit.json`：提升后的参考脚本审计。
- `reference/manifests/promotion-policy.json`：认证相关脚本排除记录。

## 启动与加载流程

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 主时间轴依次包含 `checker`、`loader`、`loadData`、`noSave`、`saveLoaded`、`mainMenu` | 已确认 | `swf-inventory.json` 的 `frame_labels` | 新版使用显式启动状态，不模拟 191 帧加载时间轴 |
| SWF 逻辑画布为 600×400，主帧率为 25 FPS | 已确认 | `swf-inventory.json` | 新版逻辑更新固定为 25 Hz |
| 启动时读取名为 `ATTAKsave` 的本地 SharedObject | 已确认 | `scripts/frame_108/DoAction.as:1` | 迁移为版本化 `localStorage`，不访问网络 |
| 无有效保存数据时初始化 `currentStage=1`、`unlockedLevel=0` 及胜负统计 | 已确认 | `scripts/frame_133/DoAction.as:1-21` | 损坏或未知版本存档回退默认值，但保留原始字符串供诊断 |

## 主菜单与模式选择

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 主菜单是主时间轴第 166 帧逻辑入口 | 已确认 | `swf-inventory.json` | 映射为 `MainMenuScene` |
| 游戏至少区分 `single` 和非 `single` 分支，并存在 `tournament` 标志 | 已确认 | `scripts/frame_187/DoAction.as:24-40` | 模式使用枚举，不使用根时间轴全局变量 |
| 某些返回按钮按 `tournament` 返回主菜单或锦标赛界面 | 已确认 | `scripts/DefineButton2_548/BUTTONCONDACTION on(release).as` | 返回目标由状态机验证 |
| 主菜单完整按钮文案、排列和焦点顺序 | 推测 | 当前脚本只确认部分按钮事件 | 后续断网视觉观察后确定 |

## 角色选择

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 选择流程依次写入 `p1dress`、`p2dress` 并递增 `currentPlayer` | 已确认 | `DefineButton2_151/152/153/154/158/159` 的 release 动作 | 新版用角色 ID，不沿用 `dress` 作为领域名称 |
| 已确认的角色 ID 包含 1、2、4、5、7、8 | 已确认 | 上述按钮脚本 | ID 3、6 是否可选仍需视觉验证 |
| 单人模式自动把玩家二角色设置为 `random(8)+1` | 已确认 | `scripts/frame_187/DoAction.as:24-35` | 新版随机源应可注入，以便测试 |
| 未设置角色时战斗默认使用玩家一 ID 6、玩家二 ID 4 | 已确认 | `DefineSprite_475/frame_1/DoAction_2.as:1323-1331` | 仅作为安全默认值 |
| 原版共有八个可玩角色 | 推测 | AI 随机范围为 1–8，但当前只确认六个选择按钮 ID | 不在 MVP 中宣称完整八人 roster |

## 关卡选择与锦标赛

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 普通关卡选择包含三个按钮，分别写入 `selectedLevel` 1、2、3 并进入 `vs` | 已确认 | `DefineButton2_186/187/188` release 动作 | 新版用三条 `LevelDefinition` 数据 |
| 三个关卡名称为 `METROPOLIS`、`CONSTRUCTION`、`DESERT` | 已确认 | `scripts/frame_186/DoAction.as:39-84` | 名称可直接作为显示文本，内部 ID 使用稳定英文键 |
| 锦标赛共有六场：阶段 1–2、3–4、5–6 分别使用三个场景 | 已确认 | `scripts/frame_186/DoAction.as:39-84` | 关卡循环与对手表数据化 |
| 锦标赛胜利后 `currentStage += 1`；达到 7 后显示 win，并增加 `unlockedLevel` | 已确认 | `scripts/frame_186/DoAction.as:35-92` | 防止重复进入结算导致重复解锁 |

## VS 过渡

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| `vs` 状态把 `startTimer` 从 0 递增，到 40 时淡出进入 `game` | 已确认 | `scripts/frame_189/DoAction.as:16-24` | 25 FPS 下约 1.6 秒；新版用逻辑 tick 而非墙钟 |
| 锦标赛预览到第 80 tick 才进入战斗或主菜单 | 已确认 | `scripts/frame_186/DoAction.as:16-32` | 25 FPS 下约 3.2 秒 |

## 战斗主循环

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 战斗通过 MovieClip `onEnterFrame` 更新两个玩家、AI、移动、HUD 和提示 | 已确认 | `DefineSprite_475/frame_1/DoAction_2.as:1341-1393` | 拆成输入、战斗、碰撞、规则、表现系统 |
| `startGame()` 初始化两个玩家 | 已确认 | `DefineSprite_475/frame_1/DoAction_2.as:1305-1308`、`DefineSprite_502/frame_33/DoAction.as` | 场景加载与比赛初始化分离 |
| 暂停时停止双方角色动画 | 已确认 | `DefineSprite_475/frame_1/DoAction_2.as:1341-1382` | 新版状态机显式进入 `paused` |

## 玩家输入

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 每位玩家具有上、下、左、右、射击、拳击、投掷七个可保存键位 | 已确认 | `scripts/frame_133/DoAction.as:25-38`、`DefineSprite_77/frame_20/DoAction.as:2-15` | 输入映射为 `PlayerBindings`，两名玩家相互隔离 |
| 战斗用 `Key.isDown` 采样按住状态 | 已确认 | `DefineSprite_475/frame_1/DoAction_2.as:429-896` | 每 tick 生成 `InputSnapshot` |
| 默认键码 | 推测 | 默认值位于未提升的旧保存/认证混合脚本中，当前证据不足 | MVP 提供可配置安全默认值，并标记与原版待对照 |

## 玩家状态与动画

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 初始生命 100、能量 30、能量上限 30、dash 距离 50 | 已确认 | `DefineSprite_475/frame_1/DoAction_2.as:1-21` | 数值放入角色配置并写单元测试 |
| 动画标签包含 `idle`、`running`、`fall`、`hitFly`、`death` 等 | 已确认 | `DefineSprite_382` 帧脚本及 `DoAction_2.as:301-401` | 动画适配器消费领域状态 |
| `concious` 为 false 时进入受击/失控逻辑，并可能因撞击继续损失生命 | 已确认 | `DoAction_2.as:204-279,345-349` | 新版改名为明确的 `isConscious` 或受击状态枚举 |
| 重力常量为 0.6 | 已确认 | `DoAction_2.as:1311-1312` | 作为每个 25 Hz tick 的原版单位保存 |

## 攻击、投射物与伤害

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 普通能量射击要求至少 5 能量，消耗 5，冷却 5 tick | 已确认 | `DoAction_2.as:460-476` | 冷却和消耗用数据驱动招式定义 |
| 不同角色分支存在 10、15、30 能量消耗和 5/10 tick 冷却的特殊动作 | 已确认 | `DoAction_2.as:513-654` | 角色 ID 到招式表的完整映射仍需逐分支整理 |
| 拳击冷却通常为 10 tick，部分特殊分支为 30 tick | 已确认 | `DoAction_2.as:486-734` | 命中事件必须有一次性命中保护 |
| 一处分支对敌人造成 `1 + random(10)` 生命损失 | 已确认 | `DoAction_2.as:768-791` | 只绑定到证据对应招式，不能作为全局拳击伤害 |
| 完整伤害表和每个角色招式名称 | 推测 | 分支可见但尚未完成角色 ID/动画/命中框交叉映射 | 在 MVP 后续计划中逐项验证 |

## 碰撞、重力与可破坏地形

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 地形采用点式 `hitTest(..., true)` 检测角色/物体的上下左右采样点 | 已确认 | `DefineSprite_475/.../CLIPACTIONRECORD onClipEvent(enterFrame).as:6-82` | 新版先建立显式采样碰撞接口，再以行为测试校准 |
| 物体每 tick 应用重力、0.97 阻尼和位置积分 | 已确认 | 同类脚本 `:75-80` | 数值保持原版 tick 单位 |
| 高速物体碰撞时会反弹，速度乘以 -0.5 | 已确认 | 同类脚本 `:10-71` | 仅适用于可投掷/碎石对象，不自动套用角色 |
| 存在 `makeHole`、`checkPenDynamic`、`makeRocks` 等可破坏地形流程 | 已确认 | `DoAction_2.as:33-199` | MVP 可先用不可破坏占位地形，迁移报告标注部分恢复 |

## 摄像机与画面效果

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 摄像机焦点为两名玩家中点并居中到 300×200 | 已确认 | `scripts/frame_190/DoAction.as:31-42` | 对应 600×400 逻辑画布 |
| 玩家距离超过 350 时降低战斗场景缩放 | 已确认 | `scripts/frame_190/DoAction.as:43-59` | 公式先按原逻辑实现，再做视觉对照 |
| 高画质模式按角色与摄像机速度差应用 BlurFilter | 已确认 | `scripts/frame_190/DoAction.as:1-29` | 作为可关闭表现层，不影响玩法 |

## HUD、计分与战斗统计

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 结算统计包含拳击次数、拳击命中、拳击命中率、能量射击、能量命中、特殊技和剩余生命 | 已确认 | `scripts/frame_191/DoAction.as:43-88` | 分母为零时命中率归零 |
| 单人比赛分数公式为 `(p1Life - p2Life) * 1600 - (p1Punch + p1Ki) * 500` | 已确认 | `scripts/frame_191/DoAction.as:89` | 用纯函数和精确单元测试实现 |
| 单人非 demo 才显示/累计比赛分数和胜负统计 | 已确认 | `scripts/frame_191/DoAction.as:90-130` | demo 不写入正式统计 |

## 胜利、失败与重新开始

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 玩家二生命不大于 0 时玩家一获胜；否则玩家一生命不大于 0 时玩家二获胜 | 已确认 | `scripts/frame_190/DoAction.as:65-78` | 同 tick 双方归零的优先级按原分支保留 |
| 有胜者后 HUD fader 播放 | 已确认 | `scripts/frame_190/DoAction.as:79-82` | 淡出完成后进入结算 |
| 某个 75 帧过渡片段停止声音并跳到 `progress` | 已确认 | `DefineSprite_511/frame_75/DoAction.as` | 25 FPS 下约 3 秒 |
| 结算计时器从 100 递减至 0 后返回主菜单 | 推测 | `frame_191` 只看到条件，递减可能位于嵌套实例脚本 | 必须在断网行为观察或完整事件流中确认 |
| 原版是否提供结算页直接重开按钮 | 推测 | 当前参考脚本未确认 | MVP 必须提供明确“重新开始”入口，但记录为新版可用性增强 |

## 音频

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| SWF 包含 12 个 DefineSound 和 1 个流式声音头，共导出 13 项 | 已确认 | `swf-inventory.json`、`extraction-audit.json` | 审查后转换为浏览器支持格式 |
| 静音通过把 Sound 音量在 0 与 100 间切换 | 已确认 | `scripts/frame_186/187/188/189/DoAction.as:1-14` | 新版保存 master mute，不重复创建音频对象 |
| 每个音效与事件的完整映射 | 推测 | 资源有字符 ID，但尚未完成 StartSound/事件交叉表 | 在子项目 C 恢复 |

## 本地存档

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 存档名为 `ATTAKsave` | 已确认 | `frame_108`、`frame_133`、`frame_191` | 新版键名使用带版本前缀的新命名，提供一次性迁移器 |
| 保存键位、当前锦标赛阶段、解锁等级、连胜、胜场、负场 | 已确认 | `frame_133:25-43`、`DefineSprite_77/frame_20`、`frame_191:131-137` | 采用显式 schema 和范围校验 |
| 锦标赛完成时持久化阶段重置为 1 | 已确认 | `frame_186/DoAction.as:94-100` | 内存显示状态与下次启动状态分开 |

## 禁用的旧在线功能

| 行为 | 状态 | 证据 | 迁移约束 |
|---|---|---|---|
| 文件含旧保存、用户、奖章服务相对路径 | 已确认 | `extraction-audit.json` 的 `external_references` | 新版不得请求这些路径 |
| 两份脚本含认证、密钥或加密辅助逻辑，未提升 | 已确认 | `promotion-policy.json` | 不破解、不复现、不进入生产源码 |
| 新版远程成就/存档 | 已确认禁用 | 批准的设计规范 | 只提供返回“离线不可用”的空实现 |

## 未确认项目

| 项目 | 状态 | 所需证据 |
|---|---|---|
| 默认键码与原版键位文案 | 推测 | 断网设置界面观察或经安全拆分的本地默认值证据 |
| 角色 ID 3、6 的选择方式及完整八角色 roster | 推测 | 角色选择帧与按钮显示树对照 |
| 每个角色的招式名称、完整伤害、命中框和无敌帧 | 推测 | 逐角色控制流、动画帧和碰撞事件表 |
| 三个关卡的精确出生点、边界和可破坏区域 | 推测 | MovieClip 实例坐标清单与行为观察 |
| 结算计时器递减位置和直接重开行为 | 推测 | 嵌套实例事件流或断网观察 |
| 视频流在游戏中的用途 | 推测 | DefineVideoStream 放置路径和时间轴对照 |

## ActionScript 2 伪代码

```text
主时间轴标签进入状态
  -> 帧脚本初始化根变量、MovieClip 和 onEnterFrame
  -> 每个 25 Hz tick 采样两名玩家 Key 状态或 AI 意图
  -> playerControls 处理蓄力、射击、拳击、投掷、移动和跳跃
  -> moveObj 应用重力、速度、地面/屋顶/侧壁碰撞与动画状态
  -> 投射物和可投掷物执行 hitTest、反弹、伤害及地形破坏
  -> 根 game 帧更新生命、能量、统计、摄像机、缩放和 HUD
  -> 任一生命归零后设置 winner 并启动淡出
  -> 过渡 MovieClip 到第 75 帧后进入 progress
  -> progress 计算统计、单人得分、胜负记录和本地存档
  -> 返回主菜单或锦标赛下一阶段
```

## 证据索引

| 领域 | 主要参考 |
|---|---|
| 容器与时间轴 | `reference/manifests/swf-inventory.json` |
| 启动与存档 | `scripts/frame_108/DoAction.as`、`frame_133/DoAction.as` |
| 锦标赛 | `scripts/frame_186/DoAction.as` |
| 角色选择 | `scripts/frame_187/DoAction.as`、`DefineButton2_151-159` |
| 关卡选择 | `DefineButton2_186-188` |
| VS | `scripts/frame_189/DoAction.as` |
| 摄像机与胜负 | `scripts/frame_190/DoAction.as` |
| 统计与得分 | `scripts/frame_191/DoAction.as` |
| 战斗核心 | `scripts/DefineSprite_475/frame_1/DoAction_2.as` |
| 安全排除 | `reference/manifests/promotion-policy.json` |

