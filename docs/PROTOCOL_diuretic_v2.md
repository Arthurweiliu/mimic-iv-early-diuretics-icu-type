# PROTOCOL v2 — Reassessing the positive-fluid-balance–specific benefit of early loop diuretics (MIMIC-IV v3.1)

**Version:** 2026-12-15 (v2, refined after broad literature search)
**Title:** *Reassessing the positive-fluid-balance–specific benefit of early loop diuretics: a cohort study from MIMIC-IV*

---

## 0. 检索与定位（新增）

- 2026-12-15 第二轮系统检索：PubMed 119 条检索式，未去重命中 33,735，去重 7,579 个唯一 PMID；Europe PMC 8 条预印本检索；结构化提取 55 篇（`lit_search_diuretic/`）。
- **没有发现与本文同题的已发表文章**；“MIMIC-IV + positive fluid balance + diuretic” 0 命中；“fluid balance + effect modification + diuretic” 0 命中。
- 但有两篇 2026 年 MIMIC-IV 研究必须正面区分：
  - **42816804** (J Intensive Care Med 2026)：MIMIC-IV v3.1，Sepsis-3+AKI+48h 阳性 FB，48h landmark，early ≤24h vs late >24h–7d；n=3,343；IPTW OR 0.731；eICU 验证。**把阳性 FB 作为入选条件，没做 FB<0 vs FB≥0 的交互**。
  - **40226056** (Transl Androl Urol 2025)：MIMIC-IV 脓毒症，early ≤48h vs late >96h；n=8,518；early 组死亡更高（HR 2.59）。比较对象/无 landmark/人群不同。
- 其他关键对照：**31903562**（MIMIC-III 阳性 FB，MSM 完全时间依赖校正 HR 1.07，无死亡关联）；**34256925**（BJA 2021，血管活性药 + >5 L 阳性 FB，停利尿剂 24h 使 30 天死亡 +2.2%）；**42374647**（丹麦 AKI，early diuretic HR 1.11，时间依赖 HR 1.27）；**31440746**（early diuretic RR 1.01）；**28494815**（MIMIC-III 负 FB，利尿剂与更高死亡相关）；**30630521**（Shen 2019，原始阳性 FB 特异性获益）。
- 定位：**replication + prespecified interaction re-test**；不是首次研究；主效应 OR~0.76 已被多篇覆盖，唯一新意是**交互方向反转/不复现**。
- 禁止表述：“first MIMIC-IV diuretic study”“diuretics reduce mortality”“positive FB identifies responders”。

---

## 1. 研究问题

> 在血管活性药支持的 ICU 成人中，早期袢利尿剂与住院死亡的关联是否被 48 h 液体平衡修饰？Shen 2019 报告的“仅在正液体平衡患者获益”能否在 MIMIC-IV v3.1 中复现？

---

## 2. 队列（当前 N=11,495）

- 成人（≥18 岁），首次 ICU 住院，ICU LOS ≥48 h，入科 48 h 内使用血管活性药（多巴胺、多巴酚丁胺、肾上腺素、去甲肾上腺素、去氧肾上腺素、血管加压素；不含米力农）。
- 48 h landmark：纳入存活至 48 h 且仍在 ICU；结局从 48 h 后起算。
- 现有队列 N=11,495（住院死亡 2,115；28 天死亡 2,366）。

---

## 3. 暴露定义

- **Primary (replication of Shen 2019):** 入科 48 h 内任何袢利尿剂（furosemide/torsemide/bumetanide），来自 `prescriptions`（与 48h 窗口重叠）或 `inputevents` IV itemids（221794、228340、229639）。
  - 现有：any 5,967（51.9%）；prescriptions 5,820；IV 5,279；overlap 5,132。
- **Sensitivity:** IV-only；prescription-only；`emar`-confirmed oral (如可得)；time-to-first-dose; cumulative furosemide-equivalent dose (探索性)。
- **额外设计（待补数据）：** 0–24h vs 24–48h diuretic initiation；24–48h 新使用者（0–24h 未用）。

---

## 4. 液体平衡（48 h）

- `fb48_uf = input_48 − (output_48 + uf48)`；`fb48_uf_mlkg = fb48_uf / weight(kg)`。
- 入量：inputevents 容量单位 mL/L；出量：outputevents 全部；CRRT UF：`mimiciv_derived.crrt.ultrafiltrate_output`（实际净超滤）48 h 求和。
- 正 FB：`fb48_uf_mlkg ≥ 0`；负：`<0`。
- 现有：FB positive 9,646（85.1%）/negative 1,740（15.3%）/missing 109。
- 敏感性：不加 UF；FB 连续/四分位/样条；拆分为 intake 与 urine output；排除 CRRT/CRRT 分层。
- **时间重叠的修正（关键设计改进）：**
  - 现主分析（Shen 原始定义）暴露与 FB 都在 0–48 h → FB 可能是 post-exposure/mediator；在文中称为 **"association within FB strata"**，不称 causal effect modification。
  - 计划补充：
    1. **time-ordered split-window**：暴露 0–24h，FB 24–48h，outcome after 48h（时间顺序清楚，但仍为后续 FB）。
    2. **baseline-FB 分析**：FB 0–24h 作为 modifier，暴露 24–48h 新使用利尿剂（0–24h 未用），outcome after 48h（真正的基线效应修饰；样本可能较小）。
  - 若 split-window 结果与主分析一致，则“positive-FB-specific benefit 不复现”的结论更稳；若不一致，需重新定位。

---

## 5. 结局

- **Primary:** 住院死亡（与 Shen 2019 一致）。
- **Key secondary / co-primary:** 28 天全因死亡（landmark 48h 后）。
- 其他（探索）：AKI progression、RRT initiation、ICU mortality、90 天死亡。
- 注意：28 天死亡的交互目前不显著（p=0.25，方向同院死），论文需透明报告；主结论不能只依赖一个结局。

---

## 6. 协变量（pre-exposure）

年龄、性别、体重、Charlson 合并症指数（及组分：CHF、MI、糖尿病、肾病等）、SOFA 首日、APS-III、SAPS-II、WBC、Sepsis-3、48 h 液体入量、血管活性药种类（6 类）。补：admission type、mechanical ventilation、baseline creatinine/urine output 等（如可得）。

---

## 7. 统计分析

1. 多因素 logistic（逐步 5 个模型）；PSM（1:1 nearest neighbor，caliper 0.05）与 IPTW/overlap weighting（待补）；报告 SMD/ESS。
2. 交互：
   - 乘法：`diuretic_any * fb_positive_uf`，报告交互 OR、Wald p、似然比 p。
   - 加法：RERI（delta method）与 attributable proportion（待补）。
3. 已完成的稳健性：
   - **排除 CRRT UF>0**：n=10,764；FB<0 OR 0.542（0.383–0.767），FB≥0 OR 0.813（0.714–0.924），交互 p=0.0059 → 不是 CRRT 驱动。
   - 不含 UF 的 FB：交互 p=0.0047；IV-only：交互 p=0.044。
   - FB>5% 体重亚组：OR 0.810（0.690–0.953）。
   - PSM 平衡：所有 SMD<0.04。
4. 待补：
   - split-window（上述）；baseline-FB 设计；
   - IPTW/overlap weighting；
   - E-value；negative control outcome；剂量-反应；
   - 多重插补（目前 complete-case n=11,412）。
5. 报告：STROBE + RECORD；代码/数据字典公开；预注册 protocol 版本。

---

## 8. 当前主结果

| 分析 | OR (95% CI) |
|---|---:|
| Hospital death, Model 5 | 0.762 (0.681–0.852) |
| Hospital death, PSM (3,811 对) | 0.820 (0.732–0.917) |
| 28-day death, Model 5 | 0.748 (0.672–0.833) |
| 28-day interaction | p=0.25 (ns; same direction) |
| Hospital death interaction (UF) | FB<0 0.586 (0.427–0.805) vs FB≥0 0.810 (0.717–0.917); p=0.0033 |
| Same, excluding CRRT UF>0 | FB<0 0.542 (0.383–0.767) vs FB≥0 0.813 (0.714–0.924); p=0.0059 |

---

## 9. 论文叙事（定稿方向）

1. Introduction：Shen 2019 报告“正 FB 特异性获益”；但 MIMIC-IV 时代/CRRT/时间重叠等问题未解决；相关研究结果冲突（31903562 完全校正后无关联；40226056 early harm；42816804 only positive FB; 28494815 negative FB harm）。
2. 目的：在 MIMIC-IV v3.1 中复现/再检验 Shen 的 FB 交互，并处理 CRRT 超滤与时间顺序。
3. 结果：主关联复现（OR 0.76，PSM 0.82）；交互显著但方向相反；排除 CRRT 后仍成立；28 天交互不显著（透明报告）。
4. 讨论：解释差异（年代、实践、UF 记账、暴露定义、无 landmark 等）；不宣称因果；positive FB 不应作为唯一用药选择标准；需要 target trial/前瞻研究。
5. 局限：同一中心/同一数据库谱系；观察性残余混杂；亚组；时间重叠（主分析）；28 天交互不一致；暴露来源表混合（prescriptions+inputevents，不含 emar 口服）。

---

## 10. 目标期刊（更新）

1. Critical Care（Shen 2019 原刊；发表复现/阴性结果）
2. Annals of Intensive Care
3. Critical Care Medicine（若补强 target-trial/E-value）
4. Journal of Intensive Care / Critical Care Explorations（快速备选）
