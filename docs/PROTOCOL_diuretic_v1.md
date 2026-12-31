# PROTOCOL — Reassessing the positive-fluid-balance–specific benefit of early loop diuretics (MIMIC-IV v3.1)

**Version:** 2026-12-15 (v1, pre-analysis refinement)
**Title (selected):** *Reassessing the positive-fluid-balance–specific benefit of early loop diuretics: a cohort study from MIMIC-IV*

---

## 1. 研究问题（单一主线）

**在血管活性药支持的 ICU 成人中，早期袢利尿剂与住院死亡的关联，是否像 Shen 2019（MIMIC-III）报告的那样，仅在正液体平衡患者中存在？**

Primary question:
> In vasopressor-supported ICU adults, is the association between early loop diuretic use and hospital mortality modified by fluid balance status, and does the previously reported "positive-fluid-balance–specific benefit" replicate in MIMIC-IV?

**定位：** replication and reappraisal of a previously reported subgroup finding（不是首次发现新药效）。

---

## 2. 数据与队列

- 数据：MIMIC-IV v3.1（本地 PostgreSQL `mimiciv_v3`）。
- 人群：
  - 成人（≥18 岁）
  - 首次 ICU 住院（每个 subject 首次 ICU stay）
  - ICU LOS ≥ 48 h
  - ICU 入科 48 h 内接受至少一种血管活性药（多巴酚丁胺、多巴胺、肾上腺素、去甲肾上腺素、去氧肾上腺素、血管加压素；不含米力农）
- 当前计数：**N = 11,495**。
- 排除：年龄 <18、非首次 ICU、LOS <48 h、48 h 内无血管活性药。

---

## 3. 暴露与主要变量

### 3.1 早期袢利尿剂暴露
- **主定义：** 入科 48 h 内使用任意袢利尿剂（furosemide、torsemide、bumetanide），来自：
  - `mimiciv_hosp.prescriptions`（处方与 48 h 窗口重叠），或
  - `mimiciv_icu.inputevents` 的 furosemide/bumetanide itemid（221794、228340、229639）。
- 当前计数：any 5,967（51.9%）；prescriptions 5,820；IV 5,279。
- 预设敏感性定义：IV-only；prescription-only。
- 不把利尿剂剂量作为主暴露（后续可做剂量反应探索）。

### 3.2 48 h 液体平衡（核心效应修饰变量）
- 时间窗：ICU intime 小时截断起 48 h。
- 入量：`inputevents` 中 amountuom = mL/L 的容量（L→mL）。
- 出量：`outputevents.value`。
- **CRRT 超滤（脱水量）：** `mimiciv_derived.crrt.ultrafiltrate_output` 在 48 h 内求和；`ultrafiltrate_output` 是实际净超滤量（不是总废液量；后者还要加 replacement/dialysate）。
- 公式：
  - `fb48_uf = input_48 − (output_48 + uf48)`
  - `fb48_uf_mlkg = fb48_uf / weight(kg)`（weight 用 `first_day_weight.weight_admit`，缺失时用 `first_day_weight.weight`）
- **正液体平衡：** `fb48_uf_mlkg ≥ 0`；负：`<0`。
- 敏感性：不加超滤的 `fb48`；连续 FB / 四分位。

### 3.3 结局
- **主要结局：** 住院死亡（hospital mortality；与 Shen 2019 一致）。
- **次要结局：** 28 天全因死亡；AKI（如可计算）。
- 所有结局均在 48 h 暴露窗之后评估（landmark 设计）。

### 3.4 协变量（预设）
年龄、性别、体重、Charlson 合并症指数、SOFA（首日）、APS-III、SAPS-II、WBC、Sepsis-3、48 h 液体入量、血管活性药种类（6 类二分类）。如可得，加入慢性心衰/糖尿病/高血压等单项合并症；AKI 作为严重度协变量（可选）。

---

## 4. 统计分析（逐步）

1. **描述性：** 按利尿剂组比较基线；标准化差异（SMD）。
2. **多因素 logistic：**
   - Model 1：未校正
   - Model 2： demographics + comorbidity
   - Model 3： + severity/labs
   - Model 4： + fluid intake
   - Model 5： + vasopressor type
3. **倾向性评分：**
   - 1:1 nearest-neighbor matching（caliper 0.05）基于预设协变量；
   - 报告匹配前后 SMD；匹配后 logistic 或条件 logistic；
   - 敏感性：IPTW / overlap weighting。
4. **效应修饰（核心）：**
   - `hospital_expire_flag ~ diuretic_any * fb_positive_uf + covariates`
   - 报告两个亚组的 OR、交互项 OR、Wald p 与似然比检验 p。
5. **敏感性分析：**
   - IV-only / prescription-only 暴露
   - FB 不加 UF；FB 连续/四分位
   - 排除 CRRT/RRT 患者
   - 28 天死亡
   - 原始模型 vs PSM 样本的交互
   - E-value（未测混杂）
6. **报告：** STROBE；数据与代码公开（GitHub）；预注册/分析计划留档。

---

## 5. 当前结果（预备，待复核）

- 队列 N=11,495；利尿剂 any 5,967；住院死亡 2,115（18.4%）
- 粗死亡 14.6%（利尿剂） vs 22.5%（无）
- Model 5 OR **0.762（0.681–0.852）**；PSM OR **0.820（0.732–0.917）**
- 48 h FB（加 UF）交互：
  - FB<0（n=1,731；死亡 292）：OR **0.586（0.427–0.805）**
  - FB≥0（n=9,609；死亡 1,785）：OR **0.810（0.717–0.917）**
  - 交互 OR ~1.60，p=0.0033（似然比 p=0.0035）
- **结论：主关联复现；Shen 的“仅正 FB 获益”未复现，方向相反。**

---

## 6. 目标期刊（优先顺序待定）

BMC Anesthesiology / Journal of Critical Care / Critical Care Explorations / BMC Nephrology / Renal Failure。
