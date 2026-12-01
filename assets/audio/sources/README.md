# 声音素材

收录 11 段原始下载音频及美洲豹声音试样。Freesound 文件为原站公开的高质量 MP3 预览。可用音频编辑器打开这些文件，Godot 会跳过这一目录。

## 美洲豹近距离威胁声

三段均为 Sound Ideas 录音库在 SoundDogs 提供的原始 MP3 试听，完整解码已通过。正式游戏使用需对应授权。[SoundDogs 美洲豹目录](https://sounddogs.com/search?category=Animals&subcategory=Jaguars)

| 用途 | 本地试听 | 原厂标签 |
|---|---|---|
| 对峙时的低吼和嘶气 | [13.64 秒 MP3](reference/jaguar_threat_growl_hiss_soundideas_10287004_preview.mp3) | Growling, Hissing，ID 10287004，Series 6000 Extension 1。[原厂目录](https://portal.sound-ideas.com/Files/SpecificationFile/General_Series_6000_Extension_1.pdf#page=6) |
| 短促的龇牙低吼 | [4.43 秒 MP3](reference/jaguar_threat_short_snarl_soundideas_10465358_preview.mp3) | Black Jaguar: Snarl and Growl，ID 10465358。[原厂目录](https://portal.sound-ideas.com/Files/SpecificationFile/Just_Birds_and_Animals_I_Sound_Effects_Library.pdf#page=7) |
| 带咬合声的低吼 | [6.96 秒 MP3](reference/jaguar_threat_snap_growl_soundideas_10465880_preview.mp3) | Spotted Jaguar: Snap and Growl，ID 10465880。[原厂目录](https://portal.sound-ideas.com/Files/SpecificationFile/Just_Birds_and_Animals_I_Sound_Effects_Library.pdf#page=7) |

## 美洲豹远距离反复吼叫

[Nina 的连吼 · 13.93 秒 WAV](reference/jaguar_nina_distant_call.wav) 取自 Fábio Teixeira / Instituto Impacto 在巴西潘塔纳尔拍摄的野生母豹 Nina 发声画面。保留原片约 0.16–14.09 秒内的完整呼叫串和停顿，经降噪、低通和首尾淡化制成远声版。48 kHz / 24-bit 单声道，已通过完整解码。原片的收音距离和这一轮发声动机未记录，远距感来自处理，游戏听感和发布许可待确认。[原片与摄影署名](https://primeirapagina.com.br/animais/esturros-no-pantanal-mostram-como-a-onca-pintada-se-comunica/) · [测量数据](../../../logs/agent_workflow/jaguar_territorial_call/metrics.json)

## 早期美洲豹剪辑

以下三段经反馈与远距离反复吼叫的需求不符，仅留作素材追溯。

[连续叫声 · 13.98 秒 WAV](reference/jaguar_northern_jaguar_project_calls.wav) 来自北方美洲豹保护项目介绍美洲豹发声的原音频。保留整串叫声和原间隔，去掉直流偏移，轻度压低底噪，只有首尾裁切。48 kHz / 24-bit 单声道，已通过完整解码。实际听感及发布许可待确认。[保护项目原页面](https://www.northernjaguarproject.org/jaguar/) · [原始 MP3](https://www.northernjaguarproject.org/wp-content/uploads/2021/02/Jaguar-sound.mp3) · [测量数据](../../../logs/agent_workflow/jaguar_roar_source/metrics.json)

档案只标注雄豹的多种叫声或靠近雌豹时发声。下面两段为早期降噪试样，具体叫声类型未经听辨确认。

- [短叫 · 1.31 秒 WAV](jaguar_call_clean_short.wav) 取自 2002 年录音的 31.04–32.35 秒。原录音在这次发声周围的底噪最低。[TSA 档案](https://suche.tierstimmenarchiv.de/search/showdetails.html?from_search=true&language=deutsch&unique_identifier=TSA%3APanthera_onca_V_2096_25_2) · [CC BY-SA 3.0 德国版](https://creativecommons.org/licenses/by-sa/3.0/de/)
- [低沉连续叫 · 2.17 秒 WAV](jaguar_call_clean_low.wav) 取自 1967 年档案原始 WAV 的 11.79–13.96 秒，保留多次低频发声。[TSA 档案](https://suche.tierstimmenarchiv.de/search/showdetails.html?from_search=true&language=english&unique_identifier=TSA%3APanthera_onca_S_1167_3_1) · [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/)

原录音署名 Günter Tembrock / Tierstimmenarchiv。成品做了裁切、频谱降噪、淡入淡出和峰值调整，均为 48 kHz / 24-bit 单声道。等增益比较时，片段头尾所测背景段电平低了约 8–22 dB，主叫 RMS 变化均小于 0.2 dB。两段已通过完整解码，实际听感待确认。[测量数据](../../../logs/agent_workflow/jaguar_clean_audio/final-audio-metrics.json)

## 原始下载

| 用途 | 本地音频 | 来源与授权 |
|---|---|---|
| 黑凯门鳄幼体接触叫 | [S1 · MP3](reference/black_caiman_juvenile_contact_vergne_s1.mp3) | Vergne、Aubin、Taylor、Mathevon 在圭亚那录制。S1 与论文图 2 的较低基频接触叫相符，主要用于幼体群体维系。发布许可未确认。[论文](https://www.sciencedirect.com/science/article/pii/S094420061100078X) · [原始附件](https://ars.els-cdn.com/content/image/1-s2.0-S094420061100078X-mmc1.mp3) |
| 黑凯门鳄幼体求救叫 | [S2 · MP3](reference/black_caiman_juvenile_distress_vergne_s2.mp3) | 同一研究的求救样本，基频更高、下滑更明显。论文的回放实验记录到母鳄趋近。发布许可未确认。[论文](https://www.sciencedirect.com/science/article/pii/S094420061100078X) · [原始附件](https://ars.els-cdn.com/content/image/1-s2.0-S094420061100078X-mmc2.mp3) |
| 美洲豹单独发声 | [2002 · WAV](jaguar_single_male_tembrock_2002.wav) | Günter Tembrock / Tierstimmenarchiv。录于柏林动物公园（Tierpark Berlin），收录单独雄豹的多种叫声，约 33 秒，96 kHz/24-bit 单声道。[档案](https://suche.tierstimmenarchiv.de/search/showdetails.html?from_search=true&language=deutsch&unique_identifier=TSA%3APanthera_onca_V_2096_25_2) · [CC BY-SA 3.0 德国版](https://creativecommons.org/licenses/by-sa/3.0/de/) |
| 美洲豹靠近雌豹时发声 | [1967 · MP3](jaguar_male_near_female_1967.mp3) | Günter Tembrock / Tierstimmenarchiv。雄豹原档试听音频，约 60 秒。[档案](https://suche.tierstimmenarchiv.de/search/showdetails.html?from_search=true&language=english&unique_identifier=TSA%3APanthera_onca_S_1167_3_1) · [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) |
| 持续划水 | [湖中游泳 · MP3](swim_lake_dawidwmika_preview.mp3) | dawidwmika。湖中人类游泳实录，少数位置有远处人声和犬吠。[Freesound 372518 · CC0](https://freesound.org/people/dawidwmika/sounds/372518/) |
| 入水与近距离水花 | [入水 · MP3](water_dive_sara_lana_preview.mp3) | Sara Lana 实录，felix.blume 上传。[Freesound 434978 · CC0](https://freesound.org/people/felix.blume/sounds/434978/) |
| 擦过树枝 | [树枝摩擦 · MP3](branch_rustle_vortichez_preview.mp3) | Vortichez。小枝条摩擦和折裂的拟音。[Freesound 432693 · CC BY 4.0](https://freesound.org/people/Vortichez/sounds/432693/) |
| 撞断细树枝 | [断枝 · MP3](twig_snap_kyles_preview.mp3) | kyles。约半秒的断裂与脆响。[Freesound 452570 · CC0](https://freesound.org/people/kyles/sounds/452570/) |
| 阿根廷黑白泰加蜥观察录音 | [Guillermo · M4A](reference/tegu_salvator_merianae_guillermo_241289079.m4a) | 约 6 秒，记录达到 iNaturalist 研究级，录音中的发声动作待确认。[原观察 · CC BY-NC](https://www.inaturalist.org/observations/241289079) |
| 阿根廷黑白泰加蜥候选录音 | [Amanda Luísa · M4A](reference/tegu_salvator_merianae_amanda_310228470.m4a) | 约 60 秒，原观察的物种鉴定仍待确认，录音中的发声动作待确认。[原观察 · CC BY-NC](https://www.inaturalist.org/observations/310228470) |
| 泰加蜥防御嘶声占位 | [蛇嘶声 · MP3](tegu_proxy_snake_hiss_garuda1982_preview.mp3) | Garuda1982 的蛇嘶声音效，可作为泰加蜥动作试听的替代声。[Freesound 541656 · CC BY 4.0](https://freesound.org/people/Garuda1982/sounds/541656/) |

另找到母黑凯门鳄在幼体求救时发出两次低吼的记录。Wiley 的音频请求返回 HTTP 403，母鳄回应音频尚待取得。[论文的支持材料](https://onlinelibrary.wiley.com/doi/10.1111/j.1469-185X.2009.00079.x#support-information-section) · [Wiley Audio S6](https://onlinelibrary.wiley.com/action/downloadSupplement?doi=10.1111%2Fj.1469-185X.2009.00079.x&file=BRV_79_sm_AudioS6.wav)

11 段文件均通过流信息读取和完整解码。泰加蜥的发声归属、底噪与游戏混音试听仍待确认。[本地验证日志](../../../logs/agent_workflow/audio_source_collection/verification.txt)
