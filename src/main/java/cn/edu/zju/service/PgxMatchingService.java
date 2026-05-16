package cn.edu.zju.service;

import cn.edu.zju.bean.DosingGuideline;
import cn.edu.zju.bean.DrugLabel;
import cn.edu.zju.bean.GenePriorityItem;
import cn.edu.zju.bean.PgxMatchInsight;
import cn.edu.zju.dao.AnnovarDao;
import cn.edu.zju.dao.DosingGuidelineDao;
import cn.edu.zju.dao.DrugLabelDao;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * 多源临床证据加权、可解释叙述与剂量指南联动的 PGx 匹配引擎。
 */
public class PgxMatchingService {

    private static final Pattern GENE_SPLIT = Pattern.compile("[;,\\s]+");

    private final AnnovarDao annovarDao = new AnnovarDao();
    private final DrugLabelDao drugLabelDao = new DrugLabelDao();
    private final DosingGuidelineDao dosingGuidelineDao = new DosingGuidelineDao();

    public List<PgxMatchInsight> computeInsights(int sampleId) {
        Set<String> geneSymbols = annovarDao.getDistinctGeneSymbols(sampleId);
        Map<String, Double> clinicalBoost = annovarDao.getGeneClinicalBoostBySymbol(sampleId);
        Map<String, List<DosingGuideline>> dosingByDrugId = dosingGuidelineDao.findAllGroupedByDrugId();

        List<DrugLabel> drugLabels = drugLabelDao.findAll();
        List<PgxMatchInsight> insights = new ArrayList<>();

        for (DrugLabel label : drugLabels) {
            PgxMatchInsight insight = buildInsight(label, geneSymbols, clinicalBoost, dosingByDrugId);
            if (insight != null) {
                insights.add(insight);
            }
        }
        insights.sort(Comparator.comparingDouble(PgxMatchInsight::getScore).reversed());
        return insights;
    }

    public List<GenePriorityItem> buildGenePriorityPanel(int sampleId) {
        Set<String> geneSymbols = annovarDao.getDistinctGeneSymbols(sampleId);
        Map<String, Double> clinicalBoost = annovarDao.getGeneClinicalBoostBySymbol(sampleId);
        List<GenePriorityItem> items = new ArrayList<>();
        for (String gene : geneSymbols) {
            double boost = clinicalBoost.getOrDefault(gene, 0.5);
            String tier;
            String rationale;
            if (boost >= 2.0) {
                tier = "高";
                rationale = "ClinVar/InterVar 等提示致病性或药物反应相关强证据，优先纳入用药解读。";
            } else if (boost >= 1.2) {
                tier = "中";
                rationale = "存在临床意义不确定或药物基因组相关注释，建议结合表型与文献复核。";
            } else {
                tier = "基线";
                rationale = "外显子非沉默变异携带基因，作为 PGx 候选监测位点。";
            }
            items.add(new GenePriorityItem(gene, tier, rationale));
        }
        items.sort(Comparator.comparingDouble((GenePriorityItem g) -> clinicalBoost.getOrDefault(g.getGeneSymbol(), 0.5)).reversed());
        return items;
    }

    private PgxMatchInsight buildInsight(DrugLabel label,
                                         Set<String> geneSymbols,
                                         Map<String, Double> clinicalBoost,
                                         Map<String, List<DosingGuideline>> dosingByDrugId) {
        String haystack = (safe(label.getSummaryMarkdown()) + "\n"
                + safe(label.getTextMarkdown()) + "\n"
                + safe(label.getName())).toUpperCase(Locale.ROOT);

        List<String> matched = new ArrayList<>();
        List<String> highImpact = new ArrayList<>();
        for (String gene : geneSymbols) {
            if (gene == null || gene.length() < 2) {
                continue;
            }
            if (mentionsGene(haystack, gene)) {
                matched.add(gene);
                if (clinicalBoost.getOrDefault(gene, 0.5) >= 1.5) {
                    highImpact.add(gene);
                }
            }
        }
        if (matched.isEmpty()) {
            return null;
        }

        double score = 0;
        for (String g : matched) {
            score += 10.0 + clinicalBoost.getOrDefault(g, 0.5) * 8.0;
        }
        if (label.isDosingInformation()) {
            score += 5.0;
        }
        if (label.isAlternateDrugAvailable()) {
            score += 3.0;
        }

        PgxMatchInsight insight = new PgxMatchInsight();
        insight.setDrugLabel(label);
        insight.setScore(Math.round(score * 10.0) / 10.0);
        insight.setMatchedGenes(matched);
        insight.setHighImpactMatchedGenes(highImpact);
        String drugId = label.getDrugId();
        if (drugId != null && dosingByDrugId.containsKey(drugId)) {
            insight.setLinkedDosingGuidelines(new ArrayList<>(dosingByDrugId.get(drugId)));
        }
        insight.setEvidenceNarrative(buildNarrative(matched, highImpact, label));
        return insight;
    }

    private static String buildNarrative(List<String> matched, List<String> highImpact, DrugLabel label) {
        StringBuilder sb = new StringBuilder();
        sb.append("标签文本与样本非沉默变异基因集合命中：").append(String.join("、", matched)).append("。");
        if (!highImpact.isEmpty()) {
            sb.append("其中 ").append(String.join("、", highImpact)).append(" 具较强临床/药物基因组注释权重。");
        }
        if (label.isDosingInformation()) {
            sb.append(" 该标签含剂量调整信息，建议联动查看关联指南。");
        }
        return sb.toString();
    }

    private static boolean mentionsGene(String haystackUpper, String gene) {
        String g = gene.toUpperCase(Locale.ROOT);
        int idx = haystackUpper.indexOf(g);
        while (idx >= 0) {
            boolean leftOk = idx == 0 || !Character.isLetterOrDigit(haystackUpper.charAt(idx - 1));
            int end = idx + g.length();
            boolean rightOk = end >= haystackUpper.length() || !Character.isLetterOrDigit(haystackUpper.charAt(end));
            if (leftOk && rightOk) {
                return true;
            }
            idx = haystackUpper.indexOf(g, idx + 1);
        }
        return false;
    }

    private static String safe(String s) {
        return s == null ? "" : s;
    }

    /**
     * 用于热图：基因顺序与每条洞察的 0/1 命中向量（与 {@link #computeInsights(int)} 顺序一致）。
     */
    public HeatmapModel buildHeatmap(int sampleId, List<PgxMatchInsight> insights) {
        List<String> genes = new ArrayList<>(annovarDao.getDistinctGeneSymbols(sampleId));
        genes.sort(String.CASE_INSENSITIVE_ORDER);
        List<String> drugNames = new ArrayList<>();
        List<Set<String>> hitsPerDrug = new ArrayList<>();
        for (PgxMatchInsight in : insights) {
            drugNames.add(in.getDrugLabel().getName());
            hitsPerDrug.add(new HashSet<>(in.getMatchedGenes()));
        }
        return new HeatmapModel(genes, drugNames, hitsPerDrug);
    }

    public static final class HeatmapModel {
        private final List<String> geneSymbols;
        private final List<String> drugNames;
        private final List<List<Boolean>> matrix;

        public HeatmapModel(List<String> geneSymbols, List<String> drugNames, List<Set<String>> hitsPerDrug) {
            this.geneSymbols = geneSymbols;
            this.drugNames = drugNames;
            List<List<Boolean>> m = new ArrayList<>();
            for (int d = 0; d < drugNames.size(); d++) {
                List<Boolean> row = new ArrayList<>();
                Set<String> hits = hitsPerDrug.get(d);
                for (String gene : geneSymbols) {
                    row.add(hits.contains(gene));
                }
                m.add(row);
            }
            this.matrix = m;
        }

        public List<String> getGeneSymbols() {
            return geneSymbols;
        }

        public List<String> getDrugNames() {
            return drugNames;
        }

        public List<List<Boolean>> getMatrix() {
            return matrix;
        }
    }
}
