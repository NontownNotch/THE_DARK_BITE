$ErrorActionPreference = 'Stop'
$root = 'C:/KAIXIN/the-dark-bite'
$kb = Join-Path $root 'PROJECT_KNOWLEDGE'
$docs = Get-Content (Join-Path $kb 'evidence/document_evidence.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$inv = Get-Content (Join-Path $kb 'evidence/file_inventory.json') -Raw -Encoding UTF8 | ConvertFrom-Json
function WriteUtf8($path,$body) { [IO.File]::WriteAllText((Join-Path $kb $path),$body,[Text.UTF8Encoding]::new($false)) }
function Metadata($id,$title,$design,$impl,$authority,$sources,$modules) {
    return "# $title`n`n- Document ID: $id`n- 标题：$title`n- 文档版本：1.0`n- 设计状态：$design`n- 实现状态：$impl`n- 权威状态：$authority`n- 证据来源：$sources`n- 最后验证的 Git commit：296df9b2b67526bdf9a038cf0c8d9099790445b5`n- 最后验证日期：2026-11-15（Asia/Hong_Kong）`n- 相关模块：$modules`n`n"
}
$body = @'
## 判定方法

逐一读取120份Markdown的正文、标题层级、声明与引用；结合源码、提交和调查Agent报告。逐份原始目录/全部修订提交/头10条确认或未完成声明/路径引用见 `evidence/document_evidence.json`。本报告记录主题与判断，不把关键词提取当作设计批准。

CURRENT仅表示本次用户明确重申的规则仍有权威。HISTORICAL表示可解释某一阶段，不代表当前实现全部符合。SUPERSEDED表示有明确后继实现/记录覆盖关键说明；CONFLICT表示内部或与其他证据矛盾；UNVERIFIED表示规划/来源确认不足；REFERENCE表示操作、验收或报告模板。状态可在正文按段拆分，不能因整份文档含一句正确话就全部CURRENT。

创建时间只能用Git最早增加记录推测；不等于真实创作时间。最近提交不是批准时间。Git作者、提交标题、tracker PASS、handoff“用户要求”均不能替代原始负责人确认。仅当前会话重申的AGENTS产品/协作边界可标确认。

重复分为内容完全重复（哈希比较）与职责重叠（下表）。没有自动合并/删除。代码对应是实现证据，不能自动升格为正式设计。

## 逐份审查

| 路径／主题 | 系统 | 推测Git首次／最近修订 | 分类及依据 | 重复、冲突、过时情况 | 对应实现 | 负责人确认 |
|---|---|---|---|---|---|---|
'@
$rows = @()
foreach($d in $docs) {
    $path=$d.path
    $text=[IO.File]::ReadAllText((Join-Path $root $path))
    $systems=@()
    if($text -match '母体|Mother|autonom'){$systems+='母体/守护'}
    if($text -match 'InputGateway|MediaPipe|UDP|校准|手柄'){$systems+='输入/硬件'}
    if($text -match 'Jaguar|美洲豹|Tegu|泰加蜥|Perception'){$systems+='敌人/感知'}
    if($text -match '水道|地形|waypoint|区域|terrain'){$systems+='空间/导航'}
    if($text -match 'LevelDirector|结算|检查点|阶段'){$systems+='流程/UI'}
    if(!$systems.Count){$systems+='协作/资料'}
    $status='REFERENCE';$reason='操作/测试/协作说明，不作为已批准玩法';$overlap='与其他层级工作流/验收模板职责重叠；保留来源';$implementation='不适用，或仅是检查目标'
    if($path -eq 'AGENTS.md'){$status='CURRENT';$reason='本次用户完整重申的产品和协作约束';$overlap='本任务明确覆盖常规只读范围和旧交接写入要求';$implementation='约束母体/网关/反馈/Python边界；守护闭环仍有缺口'}
    elseif($path -eq 'README.md'){$status='SUPERSEDED';$reason='正文仍称不能移动的静态起点';$overlap='起步说明与实际可运行行为、后续输入文档冲突';$implementation='Main已有母体/敌人/导演/相机/反馈'}
    elseif($path -in @('docs/PROJECT_BRIEF.md','docs/ARCHITECTURE.md','docs/CONTROL_SPEC.md','docs/HARDWARE_MATRIX.md')){$status='CONFLICT';$reason='部分原则保留，具体范围/操作/API与实现或同文其他段落冲突';$overlap='见DESIGN_IMPLEMENTATION_GAPS D01–D10；不得整份CURRENT';$implementation='现有Main、InputGateway、PoseReceiver、Adapter、桥接；字段/默认值需以源码核对'}
    elseif($path -match 'HANDOFF|PROJECT_MAPPING|DECISION|TASK_TRACKER|docs/AI_HANDOFF'){$status='HISTORICAL';$reason='增量交接/决策/看板，混有不同时期状态';$overlap='与根/Level01/Jaguar交接重复；较新表格不抹除旧段落';$implementation='有明确源码/任务对应；PASS只记二手验收，非本次复测'}
    elseif($path -eq 'docs/HAPTIC_LAB.md'){$status='HISTORICAL';$reason='PCM实验及主体验环境触觉实施记录';$overlap='后继于HARDWARE_MATRIX候选阶段；实体输出仍未验证';$implementation='scenes/HapticLab.tscn、feedback、dualsense_pcm、haptic_bridge等'}
    elseif($path -eq 'bridge/README.md'){$status='HISTORICAL';$reason='明确混有当前v3说明与v1历史操作';$overlap='与CONTROL_SPEC重叠；旧camera_samples预览工具已失效';$implementation='pose_bridge/head_pose/tracking_geometry/face_recovery/PoseReceiver'}
    elseif($path -match 'DAY_PLAN|docs/TASKS'){$status='HISTORICAL';$reason='起步阶段任务计划，非当前完成表';$overlap='被Level01及Jaguar增量任务细分；旧MVP范围不能代表当前全体';$implementation='部分已实现；守护/导出仍不能据文档标完成'}
    elseif($path -match '^docs/level01/(01_|02_|03_|03A_|04_|05_|06_|07_|08_|09_|10_|11_)'){$status='UNVERIFIED';$reason='设计包/建议接口；无原始负责人批准记录';$overlap='旧MVP与Level01范围扩展有张力；守护/结算、导航建议与现状不同';$implementation='空间/感知/遭遇部分实现；08守护、09完整结算/检查点未接通'}
    elseif($path -match '^docs/level01/jaguar_ai/(00_|01_|02_|03_|04_|05_|06_|07_|08_|09_)'){$status='UNVERIFIED';$reason='新增领地AI规格/原PDF转述；来源确认不足';$overlap='与旧Jaguar职责重叠；Q水花与当前输入冲突；G列低兴趣需保留差异';$implementation='仅J01数据/导航隔离测试；旧Jaguar不是该完整状态机'}
    elseif($path -match '^prompts/(01_|02_|03_|04_|05_|06_|07_)'){$status='HISTORICAL';$reason='已发生阶段的任务指令证据，提示词本身不等于已执行';$overlap='核心/输入规则有后继变更；07返回被临时关闭';$implementation='代码和Git可找到对应阶段，当前验收不因此通过'}
    elseif($path -match '^prompts/08_'){$status='UNVERIFIED';$reason='导出/冻结任务未找到产物或配置';$overlap='不把“最终任务”当正式完成';$implementation='无export_presets.cfg/发布包证据'}
    elseif($path -match '^prompts/level01/jaguar_ai/J0[01]_'){$status='HISTORICAL';$reason='J00/J01对应当前提交增量';$overlap='与tracker/handoff映射重叠；J01仍待人工验收';$implementation='296df9b；领地map/zone/debug/test和两场景'}
    elseif($path -match '^prompts/level01/jaguar_ai/J'){$status='UNVERIFIED';$reason='J02–J12为待实施任务，未获独立确认';$overlap='不得把旧Jaguar同名行为当新任务已完成';$implementation='tracker TODO；没有完整新领地决策/记忆/水花链路'}
    elseif($path -match '^prompts/level01/(G0|I01|Q0)'){$status='UNVERIFIED';$reason='守护/结算/最终验收任务仍TODO';$overlap='当前会话确认核心意图，但不确认这些新增数值/具体机制';$implementation='有部分旧返回/反馈基础；无完整Guardianship/Outcome系统'}
    elseif($path -match '^prompts/level01/(T00|S0|E0|F0|I02)'){$status='HISTORICAL';$reason='可对应已实施任务；I02仅平衡现有遭遇';$overlap='与设计规格/任务看板重复；状态按tracker具体段落看';$implementation='见Git历史和模块清单；不代表全关卡完成'}
    # Content-specific corrections from the second read of the complete documents.
    switch($path){
        'docs/level01/03_SPACE_BLUEPRINT.md' {$status='SUPERSEDED';$reason='190×150/椭圆等旧尺寸布局已被后续95×75场景实现替代';$overlap='仅旧尺寸/布局过时，A–G语义及潜行意图仍可参考；批准来源仍二手';$implementation='当前terrain/cover/zones为后继实现，不可按旧蓝图重建'}
        'docs/level01/03A_TERRAIN_BUILD.md' {$status='SUPERSEDED';$reason='旧地形尺寸/布局被紧凑返工方案覆盖';$overlap='与tracker新要求及95×75当前场景不一致；其余建造原则保留参考';$implementation='当前terrain.tscn、cover_dressing.tscn，非全文逐项落地'}
        'docs/MANUAL_EDITING.md' {$overlap='MainCamera运行时由CameraRig接管；mother.gd.return_distance和scenes/enemy.tscn为不存在的旧示例';$implementation='Inspector操作参考可用，真实参数/节点应先查MODULE_CATALOG和当前场景'}
        'docs/SETUP_WINDOWS.md' {$overlap='只指导Pose模型，未覆盖当前Face模型；pip未锁定；导出说明不代表已导出';$implementation='现有venv失效；当前需头/肩两模型，未发现export_presets.cfg'}
        'docs/TEST_PLAN.md' {$overlap='P1旧手柄俯仰与350ms合同已被头Pitch/300ms总年龄改动；旧验收须按段迁移';$implementation='测试目标不等于通过；当前tests范围和本轮命令见SOURCE_CATALOG/VALIDATION'}
        'prompts/level01/jaguar_ai/J00_AUDIT.md' {$implementation='只做13/16交接映射及tracker文档；无玩法代码，四脚本两场景属于J01';$reason='J00只读审计/映射要求已发生；不是J01实现指令'}
        'docs/AI_HANDOFF.md' {$reason='当前J01执行快照和二手验收记录，非批准设计';$overlap='此文件当前11行，不混有多轮历史段落；与Jaguar交接重复';$implementation='J01四专属脚本/两场景；J02未开始'}
        'bridge/README.md' {$overlap='开头v3与后文明确标记v1历史操作并存；logs临时脚本非版本控制依赖，现行可复现性UNVERIFIED';$implementation='现行pose_bridge/head_pose/tracking_geometry/face_recovery/PoseReceiver；历史日志不能验证v3'}
        'docs/Umbrella_MediaPipe肩部识别与移动_移植指南.md' {$overlap='外部Umbrella的Python3.13/JSONL/绝对位置/750ms held/Swift不可直接套当前项目';$implementation='b94bb5e起部分移植肩宽归一化/最新帧与边缘思路，未原样移植外部架构';$reason='外部迁移参考，原项目用户确认不等于Dark Bite批准'}
        'docs/BUG_REPORT.md' {$overlap='pose_only/controller_only是模板选项；真实网关仅keyboard_demo/live_hardware';$implementation='报告模板，不对应已实现的四种运行模式'}
        'docs/level01/21_GAMEPLAY_DEBUG_SPEC.md' {$implementation='debug_overlay/objective_ui/区域调试部分存在；Offspring/Threat/Outcome全字段和ESC暂停菜单未证明实现';$overlap='推荐面板字段不是现有UI清单'}
        'docs/level01/20_TECH_REFERENCES.md' {$implementation='外部官方API/设计参考；实际母体为MeshInstance3D形状扫掠，不是CharacterBody3D';$overlap='本轮未联网核验外部页面，引用不证明当前采用该API'}
        'docs/level01/01_SOURCE_AND_SCOPE.md' {$implementation='PDF原件不可达；新增假设与后续空间/双遭遇部分对应，不证明原PDF逐页内容';$overlap='源边界说明与其他设计包重复；新增假设不是已确认规则'}
        'docs/level01/02_LEVEL_GDD.md' {$implementation='GameLoop/Director/空间/敌人/战斗部分；完整成功失败尚无'}
        'docs/level01/04_LEVEL_FLOW.md' {$implementation='level_director/game_loop实际停THREAT_FADING；RETURN/COMPLETE/FAILED未完整接通'}
        'docs/level01/05_PERCEPTION.md' {$implementation='perception_component/noise_emitter/gameplay_zones；无完整声遮挡/事件置信度模型'}
        'docs/level01/06_ENEMY_DESIGN.md' {$implementation='enemy/tegu_approach/jaguar/jaguar_motion；弱敌看见就逃已被后续A/B/C任务细化'}
        'docs/level01/07_ATTACK_AND_STEALTH.md' {$implementation='combat_resolver及receive_attack；扇形/遮挡/去重有实现，完整伏击未做'}
        'docs/level01/08_GUARDIANSHIP.md' {$implementation='无独立Offspring/Threat/Guardianship；GameLoop旧返回/反馈只属局部基础'}
        'docs/level01/09_DIRECTOR_AND_OUTCOMES.md' {$implementation='Director阶段/目标/早期Dictionary快照；无完整Outcome/Checkpoint/磁盘存档'}
        'docs/level01/10_TECH_ARCHITECTURE.md' {$implementation='推荐类名/CharacterBody节点树不等于实际Main；以GODOT_ARCHITECTURE恢复真实结构'}
        'docs/level01/11_BALANCE_PARAMETERS.md' {$implementation='全表明说建议初值；当前默认值须查脚本@export与场景覆盖，不能照表当实测'}
        'docs/level01/jaguar_ai/02_TERRITORY_MAP_SPEC.md' {$implementation='J01七区Resource/map及17锚点已做；独立夹具通过、人工待验，未挂Main'}
        'docs/level01/jaguar_ai/05_PERCEPTION_AND_EVENTS.md' {$implementation='旧Perception/Noise可复用；新event_id/confidence/声遮挡及水花事件未补'}
        'docs/level01/jaguar_ai/07_INTEGRATION_CONTRACTS.md' {$implementation='未来整合契约；Q映射冲突、killed/bypassed和Guardianship接口缺口，非现有接线'}
        'docs/level01/jaguar_ai/09_DEBUG_SPEC.md' {$implementation='J01只有F4领地数据叠层；完整F1/F3评分/记忆/水花/伏击面板未做'}
        'prompts/07_autonomy.md' {$implementation='早期返回能力存在，未找到Task07专属完成凭证；当前默认关闭';$overlap='不能从相似代码推断Task07已验收'}
        'prompts/level01/Q01_TEST_AUTOMATION.md' {$implementation='已有大量针对性tests和smoke；tracker仍TODO，守护/检查点相关条件未具备'}
        'prompts/level01/I02_BALANCE.md' {$implementation='36416f9只平衡现有遭遇一组恢复空间参数；原提示完整局/过追杀/结算验收未满足'}
    }
    # Primary topic, after reading the actual target scope; exclusion lists do not
    # make hardware/mother a subject of every prompt.
    $systems = switch -Regex ($path){
        'jaguar_ai' {@('新领地AI/接口与验收');break}
        'Umbrella|bridge/README|CONTROL_SPEC|04_pose|05_input' {@('输入/校准与反馈合同');break}
        'HAPTIC|HARDWARE|02_dualsense|06_haptic' {@('硬件/反馈');break}
        '03_SPACE|03A_TERRAIN|prompts/level01/S0' {@('空间/遮蔽/导航');break}
        '05_PERCEPTION|E01_PERCEPTION' {@('感知/噪声');break}
        '06_ENEMY|E02_TEGU|E04_JAGUAR' {@('敌人/遭遇');break}
        '07_ATTACK|E03_ATTACK' {@('战斗/潜行');break}
        '08_GUARDIANSHIP|prompts/level01/G0|07_autonomy' {@('守护/自主返回');break}
        '04_LEVEL_FLOW|09_DIRECTOR|prompts/level01/F0' {@('阶段/事件/目标UI');break}
        '11_BALANCE|I02_BALANCE' {@('遭遇数值平衡');break}
        '21_GAMEPLAY_DEBUG' {@('玩法调试UI');break}
        '10_TECH_ARCHITECTURE|ARCHITECTURE' {@('架构/模块接口');break}
        'SOURCE_AND_SCOPE|PROJECT_BRIEF|LEVEL_GDD|03_core_loop' {@('产品/玩法范围');break}
        'TEST|REGRESSION|ACCEPTANCE|PLAYTEST|Q0|I01_CHECKPOINT|08_export' {@('测试/整合/交付');break}
        default {@('项目协作/历史记录/操作参考')}
    }
    $first=if(@($d.first_git_add).Count){(@($d.first_git_add)[-1] -split '\|')[0,1] -join ' @ '}else{'UNKNOWN'}
    $last=if(@($d.last_git_change).Count){(@($d.last_git_change)[0] -split '\|')[0,1] -join ' @ '}else{'UNKNOWN'}
    $shortFirst= $first -replace '([a-f0-9]{8})[a-f0-9]{32}','$1'
    $shortLast= $last -replace '([a-f0-9]{8})[a-f0-9]{32}','$1'
    $confirm=if($path -eq 'AGENTS.md'){'本次用户原文确认（仅明确约束）'}else{'UNKNOWN；旧文若自述确认，仅二手证据'}
    $rows += [pscustomobject]@{path=$path;title=$d.title;systems=$systems;classification=$status;reason=$reason;overlap=$overlap;implementation=$implementation;confirmation=$confirm;first=$first;last=$last}
    $body += "`n| $path<br>$($d.title) | $($systems -join '、') | $shortFirst<br>$shortLast | **$status**：$reason | $overlap | $implementation | $confirm |"
}
$exact=@($docs | Group-Object sha256 | Where-Object Count -gt 1)
$body += "`n`n## 完全重复与审查限制`n`n当前120份文档SHA256完全相同组数：$($exact.Count)。主题/模板重叠不等于完全重复；如根、Level01、Jaguar三层BUGFIX/CHANGE_REQUEST/REGRESSION/HANDOFF均服务不同阶段。未删除任何原件。`n`n审查未取得原PDF、项目负责人原始对话、其他机器Agent历史、远端实时分支或实际硬件验收记录。未据文件mtime推断设计批准。SUPERSEDED只指列出的旧说明；不能推论整份历史资料失去研究价值。`n"
WriteUtf8 'DOCUMENT_AUDIT.md' ((Metadata 'PK-DOC-AUDIT' '历史文档逐份审查' 'UNKNOWN' 'IMPLEMENTED' '证据审计；不批准旧设计' '120份原文、Git历史、源码交叉验证；evidence/document_evidence.json' '全模块')+$body)
WriteUtf8 'evidence/document_classification.json' (ConvertTo-Json -InputObject @($rows) -Depth 8)
$structures=Get-Content (Join-Path $kb 'evidence/scene_structure.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$sceneBody="## 全部文本场景`n`n原始节点声明、行号、外部资源、序列化连接见 evidence/scene_structure.json。所有9个文本场景均已解析。GLB场景节点只能由导入后的运行树补充，不把二进制名当骨架或动画证据。`n`n"
foreach($s in $structures){
    $sceneBody += "### $($s.path)`n`n节点声明$($s.nodes.Count)；外部引用$($s.external_resources.Count)；序列化signal连接$($s.connections.Count)；文本Animation资源$($s.animations.Count)。`n`n"
    $sceneBody += "外部引用：`n`n"
    foreach($r in $s.external_resources){$sceneBody += "- L$($r.line) ``$($r.declaration)```n"}
    $sceneBody += "`n节点$(if($s.nodes.Count -gt 40){'（前40；全部节点见JSON，避免数千行地形淹没职责）'})：`n`n"
    foreach($n in ($s.nodes | Select-Object -First 40)){$sceneBody += "- L$($n.line) ``$($n.declaration)```n"}
    $sceneBody += "`n"
}
WriteUtf8 'SCENE_CATALOG.md' ((Metadata 'PK-SCENES' '完整场景与资源引用目录' 'UNKNOWN' 'IMPLEMENTED' '静态实现事实，非设计批准' '9份tscn原文；evidence/scene_structure.json' '世界/表现/测试')+$sceneBody)
Write-Output "AUDITED=$($rows.Count) SCENES=$($structures.Count) EXACT_DUPLICATE_GROUPS=$($exact.Count)"
