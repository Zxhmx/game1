# SuperAttack SWF 静态分析报告

分析日期：2026-07-15  
分析对象：`E:\山门未开_游戏前期规划整理_render\SuperAttack(超能力战士) right.swf`  
SHA-256：`E1FD511CB525D499143B407A700C3D8CB4D768CA1CA50F1557F44B0AF2AB1934`

## 1. 分析边界与安全措施

- 仅进行二进制容器、标签表和 ActionScript 字符串的静态读取。
- 未运行 SWF，未执行其中的 ActionScript，未连接任何远程服务。
- 未尝试绕过密码、授权、服务器认证、奖章密钥或其他保护机制。
- 原始 SWF 保留在 E 盘原位置，没有复制、覆盖或修改。
- 后续导出内容必须先进入 `reference/quarantine/`，完成类型、路径、哈希和外部引用检查后，才能进入参考资源目录。

## 2. 当前项目状态

分析开始时，工作目录仅包含 Codex 生成的 `work/` 和 `outputs/` 目录，没有已有源代码、素材、配置或 Git 历史。本仓库因此属于独立的新建重构工程。

## 3. SWF 容器信息

| 属性 | 结果 | 可靠性 |
|---|---:|---|
| 签名 | `CWS`（Zlib 压缩） | 已确认 |
| SWF 文件版本 | 9 | 已确认 |
| 声明解压长度 | 1,730,190 字节 | 已确认 |
| 文件实际大小 | 1,340,221 字节 | 已确认 |
| 舞台尺寸 | 600 × 400 像素 | 已确认 |
| 帧率 | 25 FPS | 已确认 |
| 主时间轴长度 | 191 帧 | 已确认 |
| 背景色 | RGB(255, 255, 255) | 已确认 |
| ActionScript 代际 | ActionScript 2 | 已确认 |
| AS3 主类 | 不适用 | 已确认 |
| `UseNetwork` 标志 | false | 已确认 |

ActionScript 2 的判断依据为：`FileAttributes` 未设置 AS3 位，文件包含 `DoAction`，没有 `DoABC` 或 `SymbolClass`。

## 4. 主时间轴与逻辑状态

文件没有 `DefineSceneAndFrameLabelData` 标签，因此不能可靠报告 Flash IDE 中的正式场景数量。以下是主时间轴帧标签，它们可作为逻辑状态入口，但不应直接称为 Flash Scene。

| 帧 | 标签 | 初步解释 |
|---:|---|---|
| 1 | `checker` | 本地协议或安全模式检查 |
| 3 | `loader` | 加载进度 |
| 109 | `loadData` | 存档加载 |
| 123 | `noSave` | 无存档分支 |
| 138 | `saveLoaded` | 存档加载完成分支 |
| 166 | `Frame 1`、`mainMenu` | 主菜单初始化 |
| 175 | `players` | 玩家/模式入口 |
| 186 | `tournamentScreen` | 锦标赛界面 |
| 187 | `charSelect` | 角色选择 |
| 188 | `levelSelect` | 关卡选择 |
| 189 | `vs` | 对战过渡 |
| 190 | `game` | 战斗主状态 |
| 191 | `progress` | 结算/进度状态 |

“初步解释”来自标签和静态字符串，属于推测，后续必须结合反编译结果和断网行为观察验证。

## 5. 资源标签统计

| 类型 | 数量 | 备注 |
|---|---:|---|
| MovieClip / `DefineSprite` | 146 | 内部共计约 1,623 个时间轴帧 |
| ActionScript `DoAction` | 125 | 含嵌套 MovieClip 内脚本 |
| 位图标签 | 34 | JPEG、带 Alpha JPEG、Lossless 等 |
| 声音 | 12 | 另有流式声音头标签 |
| 视频流 | 1 | 发现 35 个 VideoFrame 标签 |
| 嵌入字体 | 6 | `DefineFont3` |
| 按钮 | 13 | `DefineButton2` |
| 可编辑文本 | 24 | `DefineEditText` |
| Morph Shape | 4 | 形变动画 |

另有大量矢量 Shape、静态文本、遮罩、PlaceObject 和时间轴控制标签。

## 6. ActionScript 2 结构初步结论

### 6.1 事件模型

已发现的主要模式：

- 主时间轴帧脚本通过 `gotoAndPlay`、`gotoAndStop` 切换状态。
- 多个 MovieClip 使用 `onEnterFrame` 充当更新循环。
- 键盘通过 `Key.isDown`、`Key.addListener`、`onKeyDown` 处理。
- MovieClip 动画状态包含 `idle`、`walking`、`running`、`fall`、`hitFly` 等标签。
- 碰撞使用 `hitTest`，并存在穿透修正、重力、屋顶和地板逻辑。
- 声音使用 AS2 `Sound` 对象和全局静音状态。
- 存档使用 `SharedObject.getLocal`。

### 6.2 可观察玩法线索

以下内容有直接静态字符串证据，但精确数值和完整规则仍待验证：

- 单人、本地双人和锦标赛流程。
- 玩家移动、跳跃、拳击、投掷、能量射击和蓄力。
- 生命值、能量值、击飞、倒地或死亡状态。
- 摄像机跟随、缩放和动态模糊。
- 可破坏地形或洞穴效果。
- 至少三个关卡名称：`METROPOLIS`、`CONSTRUCTION`、`DESERT`。
- 结算统计包括拳击次数、命中率、能量射击、特殊技和剩余生命。

角色数量、招式伤害、移动速度、碰撞尺寸、胜利阈值和精确计分公式目前均为未知，不得凭字符串自行补造。

## 7. 外部服务与安全风险

静态脚本中发现下列相对接口路径或相关标识：

- `./save/retrieve/4.htm`
- `./save/request_key.htm`
- `./user/request_key`
- `./medals/request_key`
- `./medals/win/request_key`
- `transaction_key`
- `medal_key`
- `md5`
- `encrypt`

这些内容表明原游戏可能曾与远程存档、账户或奖章服务交互。重构工程不会连接这些服务，也不会分析或复现认证密钥流程。仅将 `SharedObject` 中可确认的本地设置和进度映射为浏览器本地存储；远程功能使用明确的离线占位接口。

## 8. 可可靠提取与需推断内容

### 可可靠提取

- 位图、矢量形状、声音、视频帧、嵌入字体轮廓。
- MovieClip 时间轴、帧标签、实例名和放置顺序。
- AS2 帧脚本和按钮/剪辑事件的参考反编译文本。
- 键位默认值、关卡常量、数值公式和状态切换（若字节码中存在）。

### 只能通过行为或交叉验证恢复

- 原 Flash Player 的边缘碰撞行为和帧间执行顺序。
- 视觉滤镜、文本渲染和声音混音的像素级/采样级一致性。
- 已失效服务器返回值、账户状态和在线奖章行为。
- 原开发工程中的图层名称、库目录组织和注释。

## 9. 下一步分析

1. 在断网环境使用 JPEXS/FFDec 导出脚本清单和资源清单。
2. 对导出文件进行哈希、文件类型、路径穿越、可执行文件和外部 URL 检查。
3. 整理 MovieClip 层级、实例名、按钮事件和键位常量。
4. 在断网 Ruffle 中记录菜单、选择、战斗和结算的可观察行为。
5. 将确认结果写入 `docs/game-behavior-spec.md`，所有未确认结论继续标记为“推测”。

## 10. 已生成的证据与行为规范

安全导出已使用 JPEXS FFDec 26.2.1 完成。FFDec 更新检查被显式关闭，SWF 未被执行；569 个隔离文件通过自动审计，没有可执行文件或阻止项。

- `reference/manifests/swf-inventory.json`：可重复生成的 SWF 容器和标签清单。
- `reference/manifests/extraction-audit.json`：完整隔离导出审计及旧服务路径记录。
- `reference/manifests/decompiled-audit.json`：提升后参考目录审计。
- `reference/manifests/promotion-policy.json`：两份认证/密钥相关脚本的排除理由。
- `reference/decompiled/export-metadata.json`：工具版本、分发来源及 SHA-256。
- `docs/game-behavior-spec.md`：已确认行为、推测项、迁移约束和 AS2 伪代码。

提升目录保存 323 份经审查的 AS2 参考脚本。主时间轴第 109、166 帧中涉及旧远程存档、账户、奖章认证和加密辅助逻辑的两份脚本没有提升；只记录其存在，不分析或复现其实现。

