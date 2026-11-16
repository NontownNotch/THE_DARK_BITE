param([string[]]$Systems = @())
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path;$out="$root/PROJECT_KNOWLEDGE/parameters";$utf8=[Text.UTF8Encoding]::new($false)
$data=ConvertFrom-Json -InputObject ([IO.File]::ReadAllText("$out/PARAMETERS.json"))
$forms=ConvertFrom-Json -InputObject ([IO.File]::ReadAllText("$out/FORMULAS.json"))
function Cell($value,$limit=200){
 if($null -eq $value){return 'UNKNOWN'}
 $s=if($value -is [string]){$value}else{ConvertTo-Json -InputObject $value -Compress -Depth 5}
 $s=$s.Replace('|','&#124;').Replace("`r",'').Replace("`n",' ')
 if($s.Length -gt $limit){return $s.Substring(0,$limit)+'…（完整值见注册表）'}
 return $s
}
$summaries=@{
input='输入数字决定何时把身体/手柄动作认作意向。门槛更低通常更易触发，但不同轴、校准和失效门槛不能混用；历史手柄进退/甩动参数仍在代码中，当前网关不转发那些动作。'
mother='母体运动同时受速度、向前倍率、转弯折扣、碰撞与状态约束。基础速度不是最终速度；返回开关关闭不等于返回速度失效或实现被删除。'
world='坐标、形状和层位标主要描述空间与技术边界；它们可间接改变难度，但不能把坐标更大理解为敌人更强。大量地形摆放记录保存在场景证据，未制造数千个平衡旋钮。'
encounters='当前生产Jaguar已组合J01–J10；J10复用原D/E/F→A/G体积和max(追击距离,豹攻击半径)作安全脱离判定，存活绕过与两次伏击死亡分别推进THREAT_FADING，五项人工WAITING_TEST。搜索失败不等于遭遇完成，豹可继续自然搜索/领地行为。J11最小守护/反馈/自主回归已接入，六项人工WAITING_TEST，母体无HP系统。下方旧Jaguar及早期Main采样为历史；母体CombatResolver与JaguarAttack的实例覆盖须分别查看，新增公式PROPOSED不代替正式批准。'
flow='J11复用既有门槛接通Jaguar守护/自主回归；旧弱敌返航开关仍关闭。无幼体血量/正式胜败；搜索不伪造强敌结果，回归只调用原Mother能力。新增公式PROPOSED不代表平衡批准。'
feedback='反馈数值必须经过事件优先级、幅度倍率、量化或PCM限幅。普通rumble、扳机协议、PCM采样率是不同东西；源录音时长不等于实体手柄振感。'
presentation='镜头距离/响应、模型缩放、UI尺寸和导入编码各有用途。展示模型的缩放不改变Placeholder碰撞；相机可用观察角还受实际投影和基础俯角裁剪。'
territory='J01地图、J02记忆/Utility与J03活动执行层已通过JaguarActor接入真实Main，并与J04–J07衔接。目标选择仍使用适宜度、观察价值、巢穴规避、访问记忆和真实路径成本，不使用固定巡逻表。许可空间索引及一次同步重选内的导航批次仅减少重复检查，不改巢穴/碰撞/水道许可，也不跨帧缓存。候选数值的PROPOSED状态不因接入或性能修复升级为正式批准；后续未实现能力及人工验收另列。'
}
$index=@('# Parameter ID 索引','','本表只有定位，不独立维护数值；数值唯一注册表为PARAMETERS.json，系统DESIGN由它生成。','','| Parameter ID | 中文名称 | 系统/类别 | 正式设计状态 | 定位 |','|---|---|---|---|---|')
$rendered=0
foreach($system in $summaries.Keys|Sort-Object){
 if($Systems.Count -gt 0 -and $system -notin $Systems){
  foreach($p in @($data|Where-Object system -eq $system|Sort-Object category,parameter_id)){
   $index+='| '+$p.parameter_id+' | '+(Cell $p.chinese_name)+' | '+$system+'/'+$p.category+' | '+$p.design_status+' | [Design](../systems/'+$system+'/DESIGN.md#'+$p.parameter_id.ToLowerInvariant()+') |'
  }
  continue
 }
 $rendered++
 $path="$root/PROJECT_KNOWLEDGE/systems/$system/DESIGN.md";$old=[IO.File]::ReadAllText($path)
 $marker='<!-- PARAMETER_REGISTRY_GENERATED_BEGIN -->'
 $suffix=''
 if($old.Contains($marker)){
  $endMarker='<!-- PARAMETER_REGISTRY_GENERATED_END -->'
  $end=$old.IndexOf($endMarker,$old.IndexOf($marker))
  if($end -lt 0){throw "Missing generated end marker: $path"}
  $suffix=$old.Substring($end+$endMarker.Length).TrimStart("`r","`n")
  $old=$old.Substring(0,$old.IndexOf($marker)).TrimEnd()
 }
 $body="`n`n$marker`n## 数值档案（单一注册表生成）`n`n整理日期：2026-11-16；历史调查基线296df9b（采样2026-11-15）。后续增量的实际commit、源码哈希、采样日期与验证范围以注册表及COVERAGE_AND_VALIDATION为准，不把调查基线当作所有条目的当前版本。`n`n$($summaries[$system])`n`n本节仅由[PARAMETERS.json](../../parameters/PARAMETERS.json)生成，禁止在这里另改一份数值。完整27项以上字段（类型、最小/最大、步长、场景节点、行号、依赖、历史、来源、备注）均按Parameter ID查注册表。正式设计值UNKNOWN表示没有独立批准证据；实现值不能自行升级为正式值。`n`n实现状态VERIFIED仅覆盖条目明确记录的验证范围。运行时列汇集不同日期、对象和范围的证据，既有历史隔离INTRO/J01数据，也有后续Jaguar实验台及真实Main组合的隔离检查；必须结合每条runtime_effective_value的context、node、source与scope读取，不能混成单一当前值，也不代表整局动态流程、视觉或硬件通过。OVERRIDDEN表示某些实例有覆盖，须按上下文读，不能全局替换。`n`n### 怎样读表`n`n类别：A玩法，C战斗，E敌人与AI，G移动物理，H场景碰撞动画，I界面/视觉与感官表现，J技术配置，K调试。位置、索引、协议号与文件统计不是通用平衡旋钮。范围如来自export_range只约束Inspector编辑提示，代码另有clamp时才是运行限制。`n`n"
 $own=@($data|Where-Object system -eq $system|Sort-Object category,parameter_id)
 foreach($category in @('A','C','E','G','H','I','J','K')){
  $rows=@($own|Where-Object category -eq $category);if(!$rows.Count){continue}
  $body+="### 类别 $category`n`n| ID／名称／用途 | 默认 → 当前实现 | 运行时有效值 | 单位／范围 | 增大／减小 | 设计／实现状态 |`n|---|---|---|---|---|---|`n"
  foreach($p in $rows){
   $runtime=if($p.runtime_effective_value -is [array]){($p.runtime_effective_value|ForEach-Object {($_.context -replace 'MAIN_INTRO_KEYBOARD_ISOLATED:/root/','' -replace 'J01_DATA_ONLY_NOT_MAIN:/root/','J01:')+'='+[string]$_.value}) -join '; '}else{$p.runtime_effective_value}
   $range=if($p.minimum -eq 'UNKNOWN' -and $p.maximum -eq 'UNKNOWN'){'UNKNOWN'}else{[string]$p.minimum+'…'+[string]$p.maximum}
   $design=if($p.official_design_value -eq 'UNKNOWN'){$p.design_status}else{$p.design_status+'：'+$p.official_design_value}
   $body+='| <a id="'+$p.parameter_id.ToLowerInvariant()+'"></a>**'+$p.parameter_id+'**<br>'+ (Cell $p.chinese_name 100)+'<br>'+(Cell $p.purpose 140)+' | '+(Cell $p.default_value 140)+' → '+(Cell $p.current_implementation_value 180)+' | '+(Cell $runtime 360)+' | '+(Cell $p.unit 90)+'<br>'+ (Cell $range 80)+' | ↑'+(Cell $p.increase_effect 120)+'<br>↓'+(Cell $p.decrease_effect 120)+' | '+(Cell $design 100)+' / '+$p.implementation_status+" |`n"
   $index+='| '+$p.parameter_id+' | '+(Cell $p.chinese_name)+' | '+$system+'/'+$category+' | '+$p.design_status+' | [Design](../systems/'+$system+'/DESIGN.md#'+$p.parameter_id.ToLowerInvariant()+') |'
  }
  $body+="`n"
 }
 $body+="### 本系统公式与计算案例`n`n下列例子是说明运算步骤，不是新批准的设计值。每个公式的参数依赖由FORMULAS.json中的Parameter ID关联；同一参数修改后必须复核所有引用它的公式。`n`n"
 foreach($f in $forms|Where-Object system -eq $system){
  $body+="#### $($f.formula_id) — $($f.title)`n`n$($f.explanation)`n`n计算顺序：$($f.expression)`n`n取整：$($f.rounding)。限制：$($f.limits)。条件：$($f.use_conditions)。`n`n例子：$($f.example)`n`n输入参数ID：$($f.parameter_ids -join '、')。输出是上述表达式的结果；不是另一个独立维护的配置值。`n`n代码来源：$($f.sources)。公式状态：$($f.design_status)；$($f.runtime_status)。历史公式若不同，见[历史与覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)，不自动合并。`n`n"
 }
 $body+="### 改数值之前`n`n先从Parameter ID查询注册表的calculation_dependencies、formula_ids、scene_overrides、use_sites和runtime_assignments。后两项含词法候选，必须核对对象身份；确认覆盖链见注册表notes和[覆盖报告](../../parameters/HISTORY_AND_OVERRIDES.md)。当前所属系统改变不重建Parameter ID；重命名要保留迁移别名。`n`n未确认：绝大多数正式设计值、未采样状态的动态最终值、真实摄像头/USB/音频体感。纯配置直接赋值的公式为N/A；未知上下限或历史为UNKNOWN，不能猜测。`n<!-- PARAMETER_REGISTRY_GENERATED_END -->`n"
 $updated=$old+$body+$suffix
 if([IO.File]::ReadAllText($path) -cne $updated){[IO.File]::WriteAllText($path,$updated,$utf8)}
}
$indexPath="$out/INDEX.md";$indexText=$index -join "`n"
if(!(Test-Path -LiteralPath $indexPath) -or [IO.File]::ReadAllText($indexPath) -cne $indexText){[IO.File]::WriteAllText($indexPath,$indexText,$utf8)}
Write-Output "RENDERED_SYSTEM_DESIGNS=$rendered PARAMETER_LINKS=$($data.Count) FORMULAS=$($forms.Count)"
