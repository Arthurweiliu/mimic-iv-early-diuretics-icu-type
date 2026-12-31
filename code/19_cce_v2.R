# CCE v2: rewrite abstract (CCE 6-part, <=300 words), expand to 33 refs
p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_CCE_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
# 1) abstract
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("## Key Points", t, fixed=TRUE)
abs_new <- paste0("## Abstract\n\n",
"**IMPORTANCE:** A widely cited MIMIC-III study reported that early loop diuretic use was associated with lower in-hospital mortality in vasopressor-supported ICU patients, but only among patients with a positive fluid balance. Whether this association is reproducible in MIMIC-IV is unknown.\n\n",
"**OBJECTIVES:** To test whether the positive-fluid-balance–specific association of early loop diuretics with in-hospital mortality replicates in MIMIC-IV v3.1.\n\n",
"**DESIGN, SETTING AND PARTICIPANTS:** Retrospective cohort study using MIMIC-IV v3.1 (Beth Israel Deaconess Medical Center, 2008–2022). We included 11,495 adults with a first ICU stay of at least 48 h and at least one vasoactive agent within 48 h of ICU admission.\n\n",
"**MAIN OUTCOMES AND MEASURES:** Exposure was any loop diuretic (furosemide, torsemide, or bumetanide) within 48 h. The primary outcome was in-hospital mortality; 28-day mortality was secondary. Fluid balance over 48 h was calculated as intake minus output, including CRRT ultrafiltration, and normalised to body weight. We used multivariable logistic regression, propensity-score matching (PSM), inverse probability of treatment weighting (IPTW), doubly robust analysis, and multiplicative and additive interaction tests.\n\n",
"**RESULTS:** Early loop diuretics were used in 5,967 patients (51.9%). In-hospital mortality was 14.6% with diuretics versus 22.5% without. The adjusted OR was 0.762 (95% CI 0.681–0.852); PSM OR 0.820; IPTW OR 0.800; doubly robust OR 0.773. The diuretic × fluid-balance interaction was significant but opposite to the original report: negative fluid balance OR 0.586 (0.427–0.805) versus positive fluid balance OR 0.810 (0.717–0.917); interaction p=0.0033. The result persisted after excluding CRRT (p=0.0059). For 28-day mortality, the adjusted OR was 0.748 (0.672–0.833), but the interaction was not significant (p=0.25).\n\n",
"**CONCLUSIONS AND RELEVANCE:** The main association replicated, but the positive-fluid-balance–specific association did not. Positive fluid balance should not be used alone to select patients for early diuretic therapy.\n\n",
"**KEY WORDS:** Loop diuretics; Fluid balance; Vasopressors; Hospital mortality; Critical illness\n\n")
t <- paste0(substr(t,1,i-1), abs_new, substr(t,j,nchar(t)))
# 2) add ref 12 sentence
t <- sub("higher mortality with early versus very late diuretic administration (10).",
         "higher mortality with early versus very late diuretic administration (10). A recent cohort of patients with acute kidney injury reported no clear survival benefit of early diuretics (12).", t, fixed=TRUE)
# 3) insert new paragraph before To our knowledge
anchor <- "To our knowledge, no published study has re-tested the positive-fluid-balance–specific association of early loop diuretics in MIMIC-IV."
newpar <- paste0(
"Additional studies have examined loop diuretic strategies and outcomes in related ICU populations. ",
"Côté et al. analysed diuretic strategies in loop-diuretic resistance using MIMIC-III (13); Zhu et al. reported an association between loop diuretics and mortality in cardiac surgery-associated acute kidney injury (14); Wu et al. identified diuretic-resistance trajectories in MIMIC-IV (15); Shen et al. examined pre-CRRT furosemide in sepsis-associated acute kidney injury (16); Li et al. studied furosemide in sepsis-associated acute kidney injury receiving renal replacement therapy (17); and Mrayyan and Salaho examined early loop-diuretic administration in heart failure (18). ",
"Albumin–loop diuretic co-administration has been examined in septic shock (19), hypoalbuminaemic sepsis (20), and continuous-infusion strategies (21). ",
"Systematic reviews and meta-analyses have found uncertain effects of loop diuretics in fluid-overloaded ICU patients (22) and limited comparative evidence across diuretic strategies (23). ",
"Positive fluid balance has been consistently associated with mortality in sepsis (24) and in critical care generally (25,26), and its association may be modified by haemoglobin (27). ",
"Intake and urine output contribute independently to mortality (28), and positive fluid balance develops in diverse AKI populations (29). ",
"Trials of fluid-balance control (30) and CRRT fluid neutralization (31) have been conducted, while positive fluid balance after sepsis has been linked to readmission (32). ",
"Divergence between weight-based and charted cumulative fluid balance has also been reported in critically ill children (33).\n\n")
t <- sub(anchor, paste0(newpar, anchor), t, fixed=TRUE)
# 4) append refs 13-33
refs <- paste0(
"\n13. Côté JM, Bouchard J, Murray PT, et al. Diuretic strategies in patients with resistance to loop-diuretics in the intensive care unit: a retrospective study from the MIMIC-III database. J Crit Care. 2021;65:282-291. doi:10.1016/j.jcrc.2021.06.009. PMID: 34298494.\n",
"14. Zhu S, Zheng Z, Wang L, et al. Association between loop diuretics and mortality in patients with cardiac surgery-associated acute kidney injury: a retrospective propensity score-weighted analysis. Anesth Analg. 2024;139(1):124-134. doi:10.1213/ANE.0000000000006748. PMID: 38009938.\n",
"15. Wu W, Xu S, Wu Y, et al. Clinical characteristics and outcomes of diuretic resistance identified by diuretic effect trajectory: a retrospective cohort study using the MIMIC IV database. J Cardiovasc Pharmacol. 2026 Jun 23. doi:10.1097/FJC.0000000000001848. PMID: 42328865.\n",
"16. Shen SY, Fu L, Liang DY, et al. Pre-CRRT furosemide and mortality in sepsis-associated AKI: a retrospective cohort study. PLoS One. 2026;21(4):e0347094. doi:10.1371/journal.pone.0347094. PMID: 42008485.\n",
"17. Li C, Ren Q, Li X, et al. Association between furosemide administration and clinical outcomes in patients with sepsis-associated acute kidney injury receiving renal replacement therapy: a retrospective observational cohort study based on MIMIC-IV database. BMJ Open. 2023;13(7):e074046. doi:10.1136/bmjopen-2023-074046. PMID: 37518073.\n",
"18. Mrayyan B, Salaho M. Early loop-diuretic administration and subsequent kidney deterioration in hospitalized patients with heart failure: a MIMIC-IV landmark study. J Cardiovasc Pharmacol. 2026 Nov 17. doi:10.1097/FJC.0000000000001902. PMID: 43044035.\n",
"19. Gui SQ, He XS, Zou ZY, et al. Co-administration of albumin and loop diuretic may be associated with reduced mortality in septic shock patients: a retrospective study with PSM analysis. Am J Med Sci. 2025;369(4):443-450. doi:10.1016/j.amjms.2024.11.010. PMID: 39608642.\n",
"20. Wang B, Sha W, Gui S, et al. Efficacy of albumin and loop diuretic co-administration in reducing mortality among septic patients with hypoalbuminemia. Eur J Pharmacol. 2025;999:177692. doi:10.1016/j.ejphar.2025.177692. PMID: 40311834.\n",
"21. Hussein S, Halawi H, Sabawi M, et al. Efficacy of continuous infusions of furosemide-albumin compared with bumetanide in critically ill patients: a retrospective cohort study. Ann Pharmacother. 2026;60(12):1189-1195. doi:10.1177/10600280261425654. PMID: 41913565.\n",
"22. Wichmann S, Barbateskovic M, Liang N, et al. Loop diuretics in adult intensive care patients with fluid overload: a systematic review of randomised clinical trials with meta-analysis and trial sequential analysis. Ann Intensive Care. 2022;12(1):52. doi:10.1186/s13613-022-01024-6. PMID: 35696008.\n",
"23. Kuriyama A, Polok K, Malhotra N, et al. Diuretic therapy for critically ill patients: a systematic review and network meta-analysis. Ann Intensive Care. 2026;16:100120. doi:10.1016/j.aicoj.2026.100120. PMID: 42604106.\n",
"24. Fonda F, Orso D, Comisso I, et al. Fluid balance and mortality in adult ICU patients with sepsis or septic shock: a systematic review and meta-analysis of observational studies. BMC Anesthesiol. 2025;26(1):16. doi:10.1186/s12871-025-03518-9. PMID: 41299283.\n",
"25. Messmer AS, Zingg C, Müller M, et al. Fluid overload and mortality in adult critical care patients—a systematic review and meta-analysis of observational studies. Crit Care Med. 2020;48(12):1862-1870. doi:10.1097/CCM.0000000000004617. PMID: 33009098.\n",
"26. Neyra JA, Li X, Canepa-Escaro F, et al. Cumulative fluid balance and mortality in septic patients with or without acute kidney injury and chronic kidney disease. Crit Care Med. 2016;44(10):1891-1900. doi:10.1097/CCM.0000000000001835. PMID: 27352125.\n",
"27. Tan SMY, Zhang Y, Chen Y, et al. Association of fluid balance with mortality in sepsis is modified by admission hemoglobin levels: a large database study. PLoS One. 2021;16(6):e0252629. doi:10.1371/journal.pone.0252629. PMID: 34125858.\n",
"28. Teixeira C, Garzotto F, Piccinni P, et al. Fluid balance and urine volume are independent predictors of mortality in acute kidney injury. Crit Care. 2013;17(1):R14. doi:10.1186/cc12484. PMID: 23347825.\n",
"29. White KC, Serpa-Neto A, Hurford R, et al. How a positive fluid balance develops in acute kidney injury: a binational, observational study. J Crit Care. 2024;82:154809. doi:10.1016/j.jcrc.2024.154809. PMID: 38609773.\n",
"30. Bollaert PE, Monnier A, Schneider F, et al. Fluid balance control in critically ill patients: results from POINCARE-2 stepped wedge cluster-randomized trial. Crit Care. 2023;27(1):66. doi:10.1186/s13054-023-04357-1. PMID: 36810101.\n",
"31. Bitker L, Dupuis C, Pradat P, et al. Fluid balance neutralization secured by hemodynamic monitoring versus protocolized standard of care in patients with acute circulatory failure requiring continuous renal replacement therapy: results of the GO NEUTRAL randomized controlled trial. Intensive Care Med. 2024;50(12):2061-2072. doi:10.1007/s00134-024-07676-1. PMID: 39417870.\n",
"32. Yoo MS, Zhu S, Lu Y, et al. Association of positive fluid balance at discharge after sepsis management with 30-day readmission. JAMA Netw Open. 2021;4(6):e216105. doi:10.1001/jamanetworkopen.2021.6105. PMID: 34086036.\n",
"33. Shinnick FJ, Hasson DC, Kothari U, et al. Divergence between net fluid and weight-based evaluation in calculating cumulative fluid balance. Crit Care Explor. 2026;8(6):e1411. doi:10.1097/CCE.0000000000001411. PMID: 42267872.\n")
t <- paste0(t, refs)
writeLines(t, p, useBytes=TRUE)
# count abstract
a <- sub(".*## Abstract", "## Abstract", t); a <- sub("## Key Points.*", "", a)
cat("abstract words:", length(strsplit(gsub("\\s+"," ",a), " ")[[1]]), " total words:", length(strsplit(gsub("\\s+"," ",t), " ")[[1]]), " refs lines:", length(grep("^[0-9]+\\. ", strsplit(t,"\n")[[1]])), "\n")
