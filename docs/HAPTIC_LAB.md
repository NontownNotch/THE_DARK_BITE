# H01 — 独立 PCM 触觉实验（2026-11-05）

## 结果与待验收项

Godot **4.7.2 Standard**、项目 Python **3.11.5** 已核实。实验台现默认使用录音/音效转换的四种纹理，并保留程序纹理对比、独立水花与双纹理混合。**真实 USB 四声道 PCM 传输已打通，新素材主观触觉仍待人工验收**。

上轮 WinMM 报双声道且四声道查询返回11；本轮直接查询系统 WASAPI，确认端点 `扬声器 (DualSense Wireless Controller)` 的真实混音格式为 **4声道 / 48kHz / float32**，共享流成功初始化，设备缓冲1920帧。无需调整Windows设置或安装驱动。静默探测退出0。

实机低强度检查已分别向左右通道提交 **28,800帧 / 0.6秒**，每侧均观察到缓冲排空，Stop/Reset成功；内部PCM16左右峰值分别884/867，声道1/2及另一触觉通道始终为0。真实子进程的stop、quit、EOF、700ms心跳租约超时清理均退出0。测试还发现并修复共用读取器在stdin缓冲锁上阻塞解释器退出的问题：后台读取改用无缓冲raw管道，保留长度/队列上限。

这些证据验证的是API提交、消费与清理；**物理握柄左右对应、实际触觉细节、舒适度、拔线后停止时延、Windows设备容器关联均UNVERIFIED**。独占模式后备路径未实机验证；本机使用共享模式。不得将API成功标为HD手感已验证。

## 输出路径与研究依据

`HapticLab → FeedbackManager.play_haptic → DualSenseAdapter.request_haptic → dualsense_pcm → 自有 Python 子进程 → Windows 自带 WASAPI → 指定控制器 USB 音频端点`。

合成器内部为 **48,000 Hz、PCM16、四声道**：1/2永远静音，3=左执行器，4=右执行器。WASAPI依真实混音格式逐样本转换为float32（本机）或保持PCM16，不改变采样率/声道顺序。只打开唯一名称匹配的控制器端点；共享格式必须恰为四声道48kHz，否则只查询/尝试精确四声道PCM16独占模式，不接受stereo降混或默认设备。名称+唯一 USB HID 筛选尚非设备容器关联证明；多手柄/多个匹配音频端点拒绝输出。标准DualSense以外的Edge/蓝牙不宣称兼容。

- [godot-dualsense-native 源接口](https://github.com/Lelisvaldo/godot-dualsense-native/blob/main/native/src/dualsense.h)：`haptics_play()` 输入是 `PackedVector2Array` 的 **3 kHz** 左右浮点帧。
- [其 USB 后端](https://github.com/Lelisvaldo/godot-dualsense-native/blob/main/native/src/usb_haptics.cpp) 使用 WASAPI；[音频循环](https://github.com/Lelisvaldo/godot-dualsense-native/blob/main/native/src/dualsense.cpp) 将 3 kHz 环形缓冲重采样到 USB 设备速率并路由到第 3/4 声道。本任务未安装/调用该扩展，也未复制其代码。
- [DualSense Haptic Designer](https://github.com/Jellybit/DualSense-Haptic-Designer#export-formats-and-using-them-in-a-game) 的导出包含 48 kHz PCM16 stereo haptics-only 或 quad WAV（1/2静音）。它适合外部素材设计，不作为运行时依赖。
- [Microsoft GetMixFormat](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient-getmixformat) 用于读取真实共享混音格式；[IsFormatSupported](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient-isformatsupported) 与[Initialize](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient-initialize)用于精确格式协商与建流。WinMM已从运行路径移除。

两项目代码均标示 MIT；Designer 附带模型另为 CC-BY-4.0，本项目没有导入模型、源码或二进制。若后续换用原生扩展，须另行核定版本/来源/第三方许可，并按 AGENTS 获许可后才添加；当前无新依赖/驱动。

## 主体验水流/根系集成（2026-11-05）

已接入main体验，无需先运行HapticLab。母体移动时经 `GameLoop → FeedbackManager → DualSenseAdapter → Python/WASAPI` 请求连续PCM，素材沿用已制作的water_flow.wav和root_friction.wav。未修改main.tscn或母体脚本，保留用户未提交的forward_speed_multiplier=1.5改动。

**判定只按区域性质：**SemanticZone新增Inspector枚举 `haptic_environment`：`OpenWater`只输出水流，`RootWater`在同一水流上叠加根系摩擦。现有RootChannelZone(B)设RootWater，其余区域默认OpenWater；用get_exposure_at的点查询与原区域优先级，避免Area重叠列表延迟。CoverZone本身不会推断为根系水域；水道宽度、导航与障碍距离完全不参与判定。可在 `scenes/level01/gameplay_zones.tscn` 选中区域直接改此属性，不需要改变体积/transform。重叠时优先级较高区域的性质生效。

GameLoop Inspector的 `water_haptics` 资源可调：enabled、water/root纹理、water_strength=0.65、root_strength=0.45、output_gain=3、minimum_speed=0.08、context_interval=0.1s。参考速度自动用Mother.move_speed×forward_speed_multiplier（目前4.5），由真实水平位移/时间归一化到0–1；倒退、返回、转弯减速与碰撞停步都按实际运动响应，突进超过参考值时强度封顶。开阔水域water=0.65×速度比例、roots=0；根系区域water保持同值、roots额外=0.45×速度比例。无实际位移不会凭输入意向继续震动；将两层强度都设0可静音。

Python缓存两份PCM，只更新权重，不每100ms重读或重启WAV。文件接缝用120ms等功率交叠循环，参数最大150ms平滑；最终维持0.85软限幅及声道1/2静音。连续环境控制必须在350ms内更新，普通进程心跳不会续环境租约；失去新控制后淡出，不会靠心跳无限延长。停下发零权重并淡出；失焦、校准、暂停、重置走现有stop立即清缓存输出，恢复时必须获得新运动上下文。

有USB DualSense且开始移动后才尝试连接，触觉输出与键盘/体感输入选择独立；不要求先F2启动摄像头。一次连接失败不会每帧重启进程，重插或F2重新选择后可再探测。headless自动禁用真实硬件启动。无设备/PCM失败保留原基础反馈及完整键盘体验；F1可见water状态，但“PCM requested”不代表实体触觉已经验收。

警报/攻击/其他高优先语义反馈继续优先，可打断环境PCM；结束后只依当前新速度恢复。游戏PCM以 `--keep-triggers` 运行：只做只读USB连接检测，不发送扳机off；旧扳机桥继续独占扳机写入，统一失焦/退出清理由Adapter负责。HapticLab默认隔离模式仍清除扳机，不改变实验台行为。PCM与现有扳机同时运行的实际兼容性仍 **UNVERIFIED**。

人工验收：USB连接，F5/主场景启动并Enter进入LEARN/体验；先键盘W/S试游，再按原方式F2使用体感。C开阔水域应只有水流，B根系区域应平滑叠加摩擦；保持相近速度比较，随后慢游/快游、松手、碰墙、区域往返、警报/攻击、T、F2、Alt-Tab、R、拔线和退出。检查F1的区域类别/速度/flow+roots状态。可把B区域的haptic_environment改OpenWater再试，确认几何体积相同也不再叠加；需要其他区域产生根系时明确改RootWater。实际强度、循环接缝、空间过渡、扳机共存和停止时延均需人确认，**UNVERIFIED**。

关键交付（最多5项）：`scripts/feedback/water_feedback.gd`（区域/速度配置）、`scripts/core/game_loop.gd`（接主体验）、`scripts/feedback/feedback_manager.gd`（优先级）、`bridge/haptic_environment.py`（持续混合/租约）、`scenes/level01/gameplay_zones.tscn`（RootWater区域）。相关区域查询、适配器/PCM桥、USB只读检测、循环采样与定向测试、DECISIONS/ARCHITECTURE/AI_HANDOFF同步；素材/依赖/主场景未改，无提交。

本轮检查（现有Godot4.7.2/Python3.11，沙箱外；自动测试均使用假输出）：

| 准确命令 | 退出码/结果 |
|---|---|
| `& ./.venv/Scripts/python.exe -m py_compile bridge/haptic_environment.py bridge/haptic_pcm.py bridge/haptic_bridge.py bridge/dualsense_usb.py tests/haptic_environment_test.py` | 0 |
| `& ./.venv/Scripts/python.exe tests/haptic_environment_test.py` | 0，6项，缓存不重置/独立租约/循环连续/限幅/共享模式不写扳机/非法控制 |
| `& ./.venv/Scripts/python.exe tests/haptic_pcm_test.py` | 0，10项 |
| `& ./.venv/Scripts/python.exe tests/trigger_bridge_test.py` | 0，10项 |
| `& ./.venv/Scripts/python.exe tests/haptic_samples_test.py` | 0，11项 |
| `& $G --headless --path . --editor --import` | 0，无脚本ERROR |
| `& $G --headless --path . --script tests/environment_feedback_test.gd --quit-after 180` | 0，15项，区域性质/速度/叠加/暂停/优先级/主场景接线 |
| `& $G --headless --path . --script tests/feedback_test.gd --quit-after 600` | 0，51项；退出有既有28个ObjectDB泄漏警告，未扩大调试 |
| `& $G --headless --path . --script tests/haptic_lab_test.gd --quit-after 120` | 0，13项 |
| `& $G --headless --path . res://scenes/main.tscn --quit-after 12` | 0，无脚本ERROR |
| `git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check` | 0 |

`$G='C:/Godot/Godot_v4.7.2-stable_win64_console.exe'`。共116项定向检查通过；未做完整关卡或新实体输出验收。

## 在 Godot 运行独立实验台

1. USB 接入单只 DualSense，关闭会争用输出的 Steam Input/其他手柄工具。打开 `scenes/HapticLab.tscn`，用 **F6** 只运行此场景，勿改主场景。
2. **C / Connect USB** 发起探测。只有状态包含 `ready` 才能发送 PCM；`physical=UNVERIFIED` 始终保留。Rumble 状态只表示原生请求接口，不能据此确认实体震动。
3. **1–4** 默认播放录音衍生的 Water Flow、Root Friction、Water Turbulence、Predator Disturbance；**B / Use recordings** 切换录音/程序版，下一次1–4/Play生效；**6** 单独测试录音水花（始终为素材版）。选择次纹理并设blend，按 **5** 自动设0.5混合。播放中切换仍按crossfade交叉淡化；淡化期间再次切换会被拒绝，最多1秒后可重试。
4. Left only / Right only / Both 分别测试路由；**R** 为原有标准 Rumble 的 0.3 秒对照。PCM 与 Rumble 互斥。手柄输入仍由原适配器独立读取，PCM 工作进程不读输入。
5. **Space / STOP** 急停，**Esc** 退出。Space 在 GUI 前处理，数字框/按钮焦点不会吞掉急停。失焦自动停止，恢复焦点不自动重播。

**当前可直接测试：**重新F6启动HapticLab，C连接后状态应含 `ready`、`WASAPI`、`shared`、`channels:4`。无需调整Windows音频设置。若环境变化导致探测失败，记录完整状态，禁止通过Rumble增强冒充HD。

## 水类贴近原声调校（2026-11-05，当前）

针对水流、瀑布湍流和独立水花，取消原高频下移与二次RMS包络，改用原声 **14–600Hz（溪流）/18–600Hz（湍流、水花）** 的直接波形。保持原速、原事件时长与左右比例；仅用共享固定增益归一化，以0.72峰值约束增益，避免在素材烘焙阶段用tanh压平峰值。首尾渐变缩短为5ms，保留水花瞬态。溪流/湍流运行时取消重复低通，只保留去DC、边界包络及统一输出限幅；普通WAV水花仍通过原有约480Hz运行时低通。

output_gain=3、strength范围、0.85输出软上限及停止机制不变。木面摩擦和捕食者扰动的WAV/元数据逐项保持不变。旧三段水类WAV及旧BAKE记录已保存在 `assets/haptics/water_before_fidelity/`，可用现有Import按钮做素材级对比；它不代表完整旧运行时。

数字对照参考为“原声经过上述目标频带滤波、48kHz重采样的波形”，排除首尾30ms后计算相关系数：

| 素材 | 旧版相关系数 | 新版 | 新版RMS / 峰值 |
|---|---|---|---|
| Water Flow | 0.5114 | >0.999 | 0.1226 / 0.72 |
| Water Turbulence | 0.7871 | >0.999 | 0.1435 / 0.72 |
| Water Splash | 0.7861 | >0.999 | 0.0636 / 0.72 |

这不是原声全频相似度或真人触觉评分。超过600–700Hz的原声音色不可能由这份受限频带文件完整保留；保留原始峰谷后平均电平会低于旧的压缩/包络版，尤其水花能量更集中，不能只按持续强度评价。真实手感仍 **UNVERIFIED**，本轮未自动播放硬件。

人工：重新F6→C，勾选Use recordings，分别按1/3/6；output_gain保持3、blend=0，可先strength=.25→.5。为比较原声瞬态，fade_in设.02、fade_out设.05；seconds=5.5，避免混合其他纹理。原声可分别对照 `sources/stream1.ogg` 从2秒、`waterfall1.ogg` 从0.5秒及`splash_07.ogg`从头；比较起伏和水花时间结构，再测左右、Space/失焦停止。未自动覆盖Inspector中的包络/强度设置。

精确重建命令（只重建三段水类，保留其他WAV及BAKE条目）：

```powershell
& ./.venv/Scripts/python.exe tools/bake_haptic_samples.py --godot C:/Godot/Godot_v4.7.2-stable_win64_console.exe --replace --only water_flow water_turbulence water_splash
```

执行退出0。Python素材11项、PCM10项、Godot接线13项共34项通过，导入/12帧启动与语法检查均退出0；未扩大到全关卡回归。

关键5文件：`tools/bake_haptic_samples.py`、`bridge/haptic_pcm.py`、`tests/haptic_samples_test.py`、`assets/haptics/BAKE.json`、`docs/AI_HANDOFF.md`。三段WAV/旧版备份及本报告同步；主场景、素材原件、摩擦/捕食者、输出增益/硬件后端、依赖及Git分支未改，无提交。

## 上一轮输出增强（仍生效）

用户反馈strength=1仍很轻。反馈合成层原末端为 `0.35*tanh(signal)`，在纹理gain、速度增益及滤波之后，对小信号又施加约0.35倍衰减。现改为独立总增益加软限幅：`0.85*tanh(output_gain*signal/0.85)`，output_gain默认3，范围0–4；strength仍为0–1，保留原纹理增益和原始WAV。未改Windows音量、硬件后端或扳机。

根节点composer资源Inspector和实验台数值框均可调整output_gain，下次Play生效；旧调用省略该字段时也默认3。总增益属于各自的交叉淡化声部，切换增益时旧声部平滑退出；Space急停仍立即清空。有限时长、左右独立、声道1/2静音、无全幅数字削波等约束保留。0.85是数字信号峰值上限，不代表经测量的执行器功率。

五个WAV在同一测试条件（纹理gain=0.5、strength=1、前0.5秒、20ms淡入淡出）下，新输出RMS均超过旧公式5倍，并验证不越过0.85。此为数字电平对照，不承诺主观震感按倍数增长；增强后的实体舒适度/手感 **UNVERIFIED**，本轮未自动播放硬件。

人工：停止旧实例，重新F6→C；output_gain=3，先strength=0.25播放1–4/6，再比较0.5和1。需要更大电平可将output_gain从3调到4；要回到较轻的输出可降低总增益。检查Space、失焦、左右和切换仍按预期。早期表格的起测强度建议以本段为准。

本轮关键5文件：`bridge/haptic_pcm.py`、`scripts/feedback/haptic_composer.gd`、`scripts/ui/haptic_lab.gd`、`tests/haptic_samples_test.py`、`docs/AI_HANDOFF.md`；本报告同步。主场景、素材及其哈希、依赖、输出传输和Git分支未改，无提交。

## 录音素材版（2026-11-05，当前默认）

优先检查了godot-dualsense-native及DualSense-Haptic-Designer仓库中的素材与示例：前者为数学合成示例，后者不附此任务所需的可复用水流/摩擦录音库。本次有限检索没有选出许可明确、可直接使用的DualSense水/根系成品触觉波形，因此按用户授权采用声音转换。未使用游戏提取素材或许可不明的录音。

素材原件、作者、许可、下载URL及SHA-256在 `assets/haptics/SOURCES.json`；每个衍生WAV的处理配方、实际RMS/峰值、解码速率及SHA-256在 `assets/haptics/BAKE.json`。分发这些衍生素材时保留来源和许可信息，特别是kurt的署名。HapticLab也显示作者简短署名。

| 文件/用途 | 声音来源与许可 | 处理频带 / 时长 / 实际RMS |
|---|---|---|
| water_flow.wav / 1 | [Stream Sounds — kurt](https://opengameart.org/content/stream-sounds)，CC BY 3.0；露营时录制的溪流，stream1.ogg从2秒截取 | 当前14–600Hz / 5.5s / 0.1226 |
| root_friction.wav / 2 | [Wood Surface Rubbing 1_2 — Joao_Janz](https://freesound.org/people/Joao_Janz/sounds/485320/)，CC0；使用公开HQ MP3预览，不冒充原PCM24文件 | 28–420Hz / 3.350s / 0.1193 |
| water_turbulence.wav / 3 | 同一[kurt实录合集](https://opengameart.org/content/stream-sounds)的waterfall1.ogg，CC BY 3.0，从0.5秒截取 | 当前18–600Hz / 5.5s / 0.1435 |
| predator_disturbance.wav / 4 | [40 CC0 water / splash / slime SFX — rubberduck](https://opengameart.org/content/40-cc0-water-splash-slime-sfx)的splash_07.ogg，CC0；做1.6倍时间拉长的厚重水体冲击代理 | 18–160Hz / 2.016s / 0.1412 |
| water_splash.wav / 6 | 同一[rubberduck水花音效](https://opengameart.org/content/40-cc0-water-splash-slime-sfx)，保持源事件时长 | 当前18–600Hz / 1.260s / 0.0636 |

木面摩擦是根系接触的声音代理，不是树根加速度测量；捕食者扰动是水花创作衍生，不是动物实测信号；水花合集没有逐条证明每个文件均为实录，不做该承诺。声学录音中的空间/频谱与握柄接触振动不同，真实感依然需要人工调音与对比。

处理流程（全部离线）：

1. 用现有Godot `AudioStreamPlayback.mix_audio` 解码OGG/MP3并截取；没有AudioStreamPlayer或声音/触觉播放。实际解码44100Hz，临时PCM文件不留在仓库。
2. 去DC、分材质带通。当前水类直接保留目标频带波形；摩擦/捕食者仍保留原频移方案，将源声音高频细节映入触觉频带。
3. 当前水类不加二次包络；摩擦/捕食者仍从原声提取1ms粒度RMS并使用共享左右包络。
4. FFT带限后重采样为48000Hz；水类保持原速与单次带通，使用兼顾目标RMS与峰值的共享固定增益；捕食者仍创作性减速，非水素材保持原二次带通/RMS处理。均最多64倍增益，不做实时AGC。
5. 水类以线性增益保持峰值≤0.72、首尾5ms渐变；摩擦/捕食者仍为0.72软限幅与30ms渐变；量化PCM16 stereo。当前DC绝对均值<0.002，1kHz以上能量比例<1%；运行时有独立0.85软限幅，输出声道1/2恒静音。

离线工具只复用项目已安装的NumPy与可信Godot；无新库/解码器/扩展/驱动。运行时仍为标准库Python，素材文件在启动播放请求时读取，游戏主线程不做素材转换。

可重建命令（`--replace`只重建这5个已知衍生WAV，不改原件；源SHA不匹配会拒绝）：

```powershell
& ./.venv/Scripts/python.exe tools/bake_haptic_samples.py --godot C:/Godot/Godot_v4.7.2-stable_win64_console.exe --replace
```

本次执行退出0。未添加可执行下载；只保存了四个明确媒体文件，来源ZIP在内存选择媒体而未解包程序。

**Inspector/实验台：**现有四个HapticTexture的wav_path绑定衍生文件；保留场景手调值。录音模式下frequency由离线配方决定，speed改变播放强度（Root=0时静止、Turbulence随速度加强）；当前录音溪流/湍流不再以roughness重复低通，以保留源细节，其他素材仍有低通调整；不实时变速录音。若要让刮擦节奏随移动速度缩放，可另做速度分档素材，当前未实现。程序版仍按随机接触模型随speed改变事件密度。

**人工比较：**F6→C，先strength=0.30、seconds=5、blend=0，依次1/2/3/4/6；B切换后重新选择同一编号进行对比。素材不会为了凑5秒而无限循环：木摩擦约3.35秒、水花约1.26秒、厚重冲击约2.02秒后自然静音。再做左右单独测试、Flow/Root混合0.25/0.5、Space/失焦停止。实际手感/舒适度/视觉布局仍 **UNVERIFIED**，本轮没有自动给手柄播放新素材。

本轮关键交付（最多5项）：`assets/haptics/SOURCES.json`（素材/许可清单及同目录WAV）、`tools/bake_haptic_samples.py`（DSP配方）、`tools/decode_haptic_source.gd`（离线解码）、`bridge/haptic_pcm.py`（命名纹理素材播放）、`scripts/ui/haptic_lab.gd`（B/6对比入口）。HapticLab资源绑定、两项定向测试与交接同步；主场景/AI/MediaPipe/硬件后端/依赖保持不变，未提交。

## 上一轮程序材质升级（B可对比）

上一轮将固定正弦、规则起伏包络替换为以下原创随机模型，现作为B切换的程序对比版。这些不是水流/树根的实测振动录音，也不宣称物理拟真已验收。

| 材质 | 新的波形结构 | 重点感受 |
|---|---|---|
| Water Flow | 连续宽带细流、缓慢随机压力场、稀疏细涡；大尺度压力在左右间延迟约26ms | 连绵、柔和、流动，不应是恒定音高的嗡鸣 |
| Root Friction | 随移动距离积累的弹性蓄力、随机阈值黏滑释放、负载相关细刮擦、偶发粗根接触；左右约12ms差异 | “挂住—拖过—松开”中夹着细碎摩擦；speed=0时静止 |
| Water Turbulence | 宽带涡团、随机聚簇冲击、随speed增加的事件密度与能量；左右约19ms差异 | 高速更密更乱，保留短暂起伏，不形成规律拍点 |
| Predator Disturbance | 低频阻尼压力前沿、较慢的起势与衰减、较弱细尾流；左右传播延迟约45ms | 厚重、远处压力侵入感，不是固定心跳或连续低音 |

`frequency`现在是各材质频带的参考尺度，不是单一正弦的音高。粗糙度主要改变颗粒与黏滑细节；strength仍为整体增益，不能当作测量的法向力。每次播放使用新的随机纹理实现，避免从头播放永远相同的颗粒序列。大尺度压力部分相关、细刮擦部分独立，既有左右增益仍可单独调整。

模型在Python中以3kHz计算状态，再显式16倍插值到48kHz，经过既有高通/低通、动态包络和当前0.85软限幅；USB提交速率仍为48kHz，没有把48kHz数据误送3kHz接口。3kHz状态计算与WAV文件格式转换相互独立，WAV读取/滤波路径保持原有行为。

设计方向参考[宾大Haptic Texture Toolkit论文](https://repository.upenn.edu/bitstreams/960863b6-df14-4770-9068-b1b2bf6a50f1/download)中按速度/载荷变化建模纹理的思路；此处使用自制随机压力与黏滑模型，没有下载其素材或拟合其AR数据。

程序版上一轮验收：Python材质/安全测试10项、Godot接线9项通过，导入/启动无ERROR。四种双纹理交叉淡化的10ms块P95分别3.670/3.575/3.994/3.844ms，观测最慢5.130ms；这不是极端系统负载保证。自动检查不替代手感验收。

程序版文件：`bridge/haptic_materials.py`（模型）、`bridge/haptic_pcm.py`（接入）、`tests/haptic_pcm_test.py`（材质回归）及文档；本轮没有继续改随机模型。

## Inspector 与参数组

根节点 `textures` 中四个 **HapticTexture** 子资源可编辑 kind、frequency、gain、roughness、wav_path，并可另存 `.tres` 复用；`composer` 是 **HapticComposer**，保存 primary/secondary 及表中参数。窗口中的数值只应用于下一次 Play，不自动永久写回资源。输入适配器运行时的 `haptic_output.python_executable` 默认现有 `.venv/Scripts/python.exe`；导出游戏尚未打包 Python，**UNVERIFIED**。

| 参数 | 默认/范围 | 调整位置/用途 |
|---|---|---|
| strength | 0.25 / 0–1 | Inspector/实验台，全局感知强度；不是电机硬件满功率 |
| output_gain | 3 / 0–4 | Inspector/实验台，总输出增益；交叉淡化前生效，之后统一0.85软限幅 |
| speed | 0.50 / 0–1 | Inspector/实验台，改变根系滑移距离/接触密度、涡团密度及频带尺度；不变速重采样WAV |
| roughness | 0.50 / 0–1 | Inspector/实验台，乘各资源粗糙度，控制细流颗粒/黏滑刮擦/细尾流；不重做WAV EQ |
| blend | 0 / 0–1 | Inspector/实验台，主/次纹理凸组合；0.5 为等权混合 |
| left / right | 1 / 0–1 | Inspector/实验台，独立声道增益，可置零单边验证 |
| seconds | 3 / 0.2–6 | Inspector/实验台，绝不循环无限播放 |
| fade_in / fade_out | 0.15 / 0.30秒，各0.02–1 | Inspector/实验台，动态启动与结束包络 |
| crossfade | 0.20秒 / 0.02–1 | Inspector/实验台，模式/参数切换的平滑过渡 |

所有包络时长实际最多取 seconds/2，保证短样本也能在有限窗口内完成交接。程序纹理由随机压力/接触状态驱动多频带阻尼滤波，再经约10Hz高通、480Hz低通；总增益后以 `0.85*tanh(signal/0.85)` 软限幅，1/2声道恒零，不能从上游增加输出上限。Python浮点合成后量化PCM16，本机WASAPI提交时再规范化为float32。增强后的实体舒适度仍待人工验证。

| 纹理 | frequency / gain / 资源roughness | 建议起测 strength / speed / 全局roughness / fade in,out |
|---|---|---|
| Water Flow | 90Hz / 0.45 / 0.15 | 0.30 / 0.35 / 0.40 / 0.35,0.50秒 |
| Root Friction | 170Hz / 0.65 / 0.85 | 0.30 / 0.25→0.65 / 0.80 / 0.12,0.30秒 |
| Water Turbulence | 130Hz / 0.65 / 0.70 | 0.25 / 0.20→0.80 / 0.70 / 0.20,0.40秒 |
| Predator Disturbance | 55Hz / 0.70 / 0.30 | 0.20→0.35 / 0.35 / 0.45 / 0.25,0.60秒 |

这些是新模型的起测建议，未覆盖你的现有场景数值。保持双侧增益1、seconds=5、crossfade=0.35、blend=0开始对比。先使用相同strength=0.30区分四种结构，再按表微调。Root务必比较speed=0/0.25/0.65，Turbulence比较0.2/0.8；最后Flow与Friction混合0.25/0.5对比水下擦根。优先判断流动、黏滑、粒度、冲击间隔，避免只比较谁更强。纹理按钮选择主纹理并将blend归零，不覆盖其他数值。主观真实性仍 **UNVERIFIED**。

**外部编辑器负责：**真实水流/摩擦录音的挑选、EQ/频谱雕刻、颗粒节奏、左右内容差异、精细事件时间线与素材电平；Designer 的 haptics-only stereo 或 silent-1/2 quad 导出可作为来源。Godot Inspector 负责运行时权重、强度、方向、有限时长与包络，避免把复杂音频制作搬到游戏每帧。

## WAV 转换与导入

运行时严格接受 **PCM16、48kHz、stereo/quad、0–6秒且≤2.4MB**。stereo 的1/2被明确解释为左右触觉；quad只取3/4，并拒绝1/2含声音的文件。拒绝浮点、压缩、单声道、截断、不符采样率和过长资源，失败关闭整个输出会话，须修复资源后重新 Connect。Python3.11标准 wave 不支持的WAV封装需先由编辑器导出普通PCM WAV。Godot的WAV压缩/导入设置不参与这条路径。

从项目目录运行（新目标文件，禁止源目标同名）：

```powershell
& ./.venv/Scripts/python.exe bridge/haptic_bridge.py --convert 'input.wav' 'haptic_48k.wav' --rate 48000
```

转换器执行离线加窗 sinc 带限重采样（触觉带宽≤600Hz），保持左右比例，降低超过0.8的峰值，不放大小电平；输出PCM16 stereo。运行时额外施加每个WAV首尾10ms去点击包络、滤波与全局包络。通过 Import PCM48k WAV 按钮选择目标文件。素材只在新播放请求时读取；Godot主线程不做波形解析/重采样，Python按10ms小块合成，音频排队目标20ms、上限30ms。

未来**仅在明确使用3kHz原生接口时**可离线执行 `--rate 3000`；该文件将被本任务48kHz播放校验拒绝。绝不把48kHz采样直接塞进3kHz帧接口。转换器的48→3kHz抗混叠和声道映射已做数值测试；转换素材的实际手感未测。

## 停止与人工对比验收

停止/失焦/场景退出经现有 FeedbackManager→Adapter 发送 stop/quit，由WASAPI `Stop/Reset` 清缓冲，释放COM接口，USB扳机写off。正常退出还关闭管道；父进程EOF或700ms心跳租约失效则工作进程自行清理。真实控制器上的stop/quit/EOF/租约退出已验证；USB每200ms重发off检测拔线，写失败退出并清音频。已拔掉的设备无法确认off，重新插入不会自动重播。实际拔线、硬件停止时延、强杀/驱动异常行为 **UNVERIFIED**，不保证操作系统强杀进程时能执行finally。

四声道传输已通过；仍须由人进行并记录以下触觉实验，当前不得勾选为通过：

1. 先Rumble，再以相近主观强度比较四种PCM纹理，判断是否有连续波形细节及不同频谱感，不能仅以“更强”认定HD。
2. 左侧=1/右侧=0及反向，摸两握柄核对物理左右，确认控制器扬声器/耳机通道没有播放触觉音频。
3. Flow→Friction播放中切换；blend=0、0.5、1对比；crossfade=0.1/0.5秒比较过渡。调整strength、speed、roughness并重播，检查没有削顶硬跳、意外声音或无限输出。
4. Designer导出stereo和1/2静音quad，分别转换/导入并比对左右内容；尝试3kHz文件确认被拒绝，重新Connect恢复。
5. 播放中Space、Alt-Tab、关闭场景/程序、拔线及断开父进程，确认音频与扳机停止；重新插线须显式连接/播放。既有手柄输入与键盘核心路径保留，实体回归由人完成。

## 检查记录（自动测试预算5分钟内）

以下在项目根目录、使用现有安装，沙箱外执行；`$G='C:/Godot/Godot_v4.7.2-stable_win64_console.exe'`。无下载/安装/提交。现有反馈测试退出有10个 ObjectDB instances leaked 警告；未扩大调试。

| 准确命令 | 退出码/结果 |
|---|---|
| `& $G --version` | 0，4.7.2.stable.official.ed1daf0bf |
| `& ./.venv/Scripts/python.exe --version` | 0，3.11.5 |
| `& $G --headless --path . --editor --import` | 0，无ERROR |
| `& $G --headless --path . res://scenes/HapticLab.tscn --quit-after 12` | 0，无ERROR |
| `& $G --headless --path . --script tests/haptic_lab_test.gd --quit-after 120` | 本轮0，13检查0失败；新增素材默认/B切换/文件路径转发，含完整路由、混合、右侧独立、失焦与Space停止 |
| `& $G --headless --path . --script tests/feedback_test.gd --quit-after 600` | 上轮0，51检查0失败；本轮未改GDScript反馈，不重跑 |
| `& ./.venv/Scripts/python.exe -m py_compile bridge/haptic_wasapi.py bridge/haptic_audio.py bridge/haptic_bridge.py bridge/trigger_bridge.py tests/haptic_audio_test.py tests/haptic_usb_smoke.py` | 0 |
| `& ./.venv/Scripts/python.exe -m py_compile bridge/haptic_materials.py bridge/haptic_pcm.py tests/haptic_pcm_test.py` | 本轮0 |
| `& ./.venv/Scripts/python.exe -m py_compile bridge/haptic_pcm.py tools/bake_haptic_samples.py tests/haptic_samples_test.py` | 素材版0 |
| `& ./.venv/Scripts/python.exe -m py_compile bridge/haptic_pcm.py tests/haptic_samples_test.py` | 增强版0 |
| `& ./.venv/Scripts/python.exe -m py_compile tools/bake_haptic_samples.py bridge/haptic_pcm.py tests/haptic_samples_test.py` | 本轮水类0 |
| `& ./.venv/Scripts/python.exe tests/haptic_samples_test.py` | 本轮0，11项；新增水类相位/节奏/左右比例、取消二次包络、非水素材不变，含既有增益/安全回归 |
| `& ./.venv/Scripts/python.exe tests/haptic_audio_test.py` | 0，3项；PCM16/float32映射、先提交后启动、停止/重播、失败释放 |
| `& ./.venv/Scripts/python.exe tests/haptic_pcm_test.py` | 本轮0，10项通过；新增非固定周期材质、运动相关黏滑、跨块插值连续性；含原有PCM安全/转换/混合/清理回归 |
| `& ./.venv/Scripts/python.exe tests/trigger_bridge_test.py` | 0，10项通过 |
| `& ./.venv/Scripts/python.exe bridge/haptic_bridge.py --probe` | **0**：USB/WASAPI共享4ch48k float32；静默，无PCM播放 |
| `& ./.venv/Scripts/python.exe tests/haptic_usb_smoke.py --play` | **0**：真实左右各28,800帧，缓冲排空及停止成功，其他通道为零；触感UNVERIFIED |
| `& ./.venv/Scripts/python.exe tests/haptic_usb_smoke.py --ipc` | 初次1，发现stdin锁退出卡住；修复后0，真实stop/quit/EOF/watchdog退出均0，未播放PCM |
| `git -c safe.directory=C:/KAIXIN/the-dark-bite diff --check` | 0 |

## 文件与下一阶段

本轮关键文件（最多列5个）：`bridge/haptic_audio.py`（换WASAPI）、`bridge/haptic_wasapi.py`（系统COM封装）、`bridge/trigger_bridge.py`（修stdin退出锁）、`tests/haptic_audio_test.py`（假COM回归）、`tests/haptic_usb_smoke.py`（显式实机检查）。工作进程报告新增transport详情，DECISIONS/AI_HANDOFF及本报告同步。保留全部上轮未提交交付，不覆盖主场景、project.godot、关卡/AI/MediaPipe、依赖或Git分支，无提交。

下一阶段由人完成主体验的区域/速度/循环接缝、左右与拔线停止验收。目前仅水流和根系环境材质接入，既有警报/攻击反馈优先级保留；其余语义事件的HD纹理映射未扩展。未改敌人AI或MediaPipe逻辑，键盘与基础反馈回退保留。
