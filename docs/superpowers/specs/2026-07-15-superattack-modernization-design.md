# SuperAttack 现代化重建设计

状态：已批准设计基线，等待书面设计复核  
日期：2026-07-15

## 1. 目标与边界

在不依赖 Flash Player 的前提下，以合法拥有的原始 SWF 为行为和资源参考，构建可维护、可测试、可在现代浏览器运行的 2D 游戏。重构追求玩法、视觉节奏和操作手感的行为等价，不追求逐字复制反编译代码。

明确不在范围内：

- 连接、破解或仿造旧存档、账户、奖章服务器。
- 还原无法从 SWF 可靠证明存在的源类名、注释或工程结构。
- 将未审查的反编译代码直接放入生产源码。
- 将整个游戏逻辑集中到单个文件。

## 2. 技术方案

采用 Phaser 3、TypeScript、Vite、Vitest 和 Playwright。

- Phaser 负责场景生命周期、显示树、输入、摄像机、音频与资源加载。
- 自有纯 TypeScript 领域模块负责战斗状态、输入意图、碰撞规则、计分和关卡完成条件。
- 游戏逻辑以固定 25 Hz 更新，渲染可运行在显示器刷新率，以接近原 SWF 的帧驱动手感。
- 逻辑画布保持 600×400，采用保持宽高比的整数优先缩放，并提供 letterbox。
- 原资源先作为参考导出；适合直接使用的位图和音频经审查后复制到生产资源，矢量时间轴按需要转换为图集或重绘资产。

## 3. 目录与模块边界

计划目录：

```text
docs/
  swf-analysis.md
  game-behavior-spec.md
  migration-report.md
reference/
  decompiled/
  manifests/
  quarantine/              # Git 忽略
  assets-raw/              # Git 忽略
src/
  app/
  scenes/
  game-state/
  input/
  combat/
  collision/
  animation/
  camera/
  audio/
  levels/
  persistence/
  ui/
  assets/
tests/
  unit/
  integration/
  e2e/
tools/
```

核心边界：

- `app`：启动、配置和依赖装配，不包含玩法规则。
- `scenes`：菜单、选择、VS、战斗、结算等界面生命周期。
- `game-state`：显式有限状态机，禁止依赖隐式帧跳转作为生产架构。
- `input`：把键盘事件转换为与设备无关的玩家意图。
- `combat`：角色状态、招式、伤害、能量、胜负规则。
- `collision`：碰撞体、地面、边界、穿透修正与可破坏区域。
- `animation`：领域状态到动画剪辑的映射。
- `camera`：双目标跟随、缩放、震动和可选动态模糊。
- `audio`：音乐、音效、音量和静音设置。
- `levels`：数据驱动的关卡定义及完成条件。
- `persistence`：版本化本地存档；远程接口只提供离线空实现。
- `ui`：菜单、HUD、提示和结算统计。

## 4. ActionScript 到现代模块的迁移

| 原 SWF 结构 | 新模块 |
|---|---|
| 主时间轴帧标签和 `gotoAndPlay` | `GameStateMachine` 与 Phaser Scene |
| MovieClip `onEnterFrame` | 固定步长系统更新 |
| `Key.isDown` / Key listener | `InputManager`、键位配置、输入快照 |
| 角色 MovieClip 帧标签 | `FighterState` 与 `AnimationAdapter` |
| `hitTest` 和穿透修正 | `CollisionWorld` 与显式碰撞体 |
| 根时间轴全局变量 | 类型化 `GameSession` / `MatchState` |
| `Sound` 和 `muted` | `AudioManager` |
| `SharedObject` | 版本化 `LocalStorageSaveRepository` |
| 远程存档/奖章脚本 | `OfflineAchievementStub`，不联网 |
| 关卡帧和实例 | 数据驱动 `LevelDefinition` |

## 5. 数据流

每个固定逻辑步执行：

1. `InputManager` 采样设备状态并产生玩家意图。
2. `FighterController` 根据当前状态接受或拒绝意图。
3. `CombatSystem` 生成移动、攻击和投射物结果。
4. `CollisionWorld` 解析地形、角色、投射物和边界碰撞。
5. `MatchRules` 更新生命、能量、统计、胜负和关卡状态。
6. `AnimationAdapter`、`CameraController`、HUD 和音频消费确定后的事件。

领域逻辑不读取 Phaser 键盘对象或显示对象，以保证可通过 Vitest 独立验证。

## 6. 资源迁移流程

所有导出资源先进入隔离目录，检查：

- 文件真实类型与扩展名是否一致。
- 是否包含可执行文件、脚本、路径穿越或绝对路径。
- 是否含未知 URL、网络加载指令或授权材料。
- 资源哈希、SWF 字符 ID、来源标签和目标用途。

通过检查的资源才进入 `src/assets`。无法可靠识别的资源使用带来源说明的占位图、静音音效或数据占位项，不伪造名称和用途。

## 7. 错误与降级策略

- 资源缺失：显示明确占位资产并记录资源 ID，不阻止核心逻辑测试。
- 存档损坏或版本未知：保留原字符串备查，启动默认配置，不静默覆盖。
- 音频自动播放受阻：等待首次用户输入后恢复音频上下文。
- 浏览器性能不足：关闭模糊、粒子等表现层效果，不改变固定步长玩法。
- 旧在线功能：返回“离线不可用”结果，不发送网络请求。

## 8. 测试策略

Vitest 单元测试至少覆盖：

- 合法和非法状态切换。
- 按下、保持、释放和双玩家键位隔离。
- 地面、屋顶、边界、角色和投射物碰撞。
- 攻击命中、计分、统计与重复命中抑制。
- 生命归零、比赛胜利、失败和关卡完成条件。
- 存档版本迁移、损坏数据和默认值。

集成测试覆盖菜单到战斗再到结算的完整状态流。Playwright 验证 600×400 逻辑画布、键盘输入、重开和缩放。每个实现阶段必须通过构建和对应测试后再进入下一阶段。

## 9. 验收标准

- 浏览器中无需 Flash Player 即可启动。
- 主流程至少包含主菜单、模式/角色或占位选择、战斗、胜负和重新开始。
- 固定 25 Hz 逻辑更新在不同渲染刷新率下给出一致结果。
- 原版与新版逐项记录分辨率、动画节奏、输入、碰撞、速度、计分、完成条件和状态切换差异。
- 所有推测项在文档中显式标注，确认后才升级为规范。
- `docs/migration-report.md` 明确列出完整、部分、无法恢复、占位和差异内容。

## 10. 分阶段交付

1. 已完成受控静态提取、安全清单和行为规范（证据提交 `3504ef3`；FFDec 更新检查关闭，SWF 未执行）。
2. 建立测试、状态机、输入和碰撞的纯逻辑最小核心。
3. 接入 Phaser 场景与最小占位视觉，完成可玩闭环。
4. 分批恢复角色动画、关卡、UI、音频和本地存档。
5. 断网对照原版，调整数值和时间节奏并完成迁移报告。

