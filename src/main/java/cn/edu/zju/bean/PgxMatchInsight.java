package cn.edu.zju.bean;

import java.util.ArrayList;
import java.util.List;

/**
 * 单次样本与药物标签匹配的可解释结果（评分、命中基因、关联剂量指南）。
 */
public class PgxMatchInsight {

    private DrugLabel drugLabel;
    private double score;
    private List<String> matchedGenes = new ArrayList<>();
    private List<String> highImpactMatchedGenes = new ArrayList<>();
    private List<DosingGuideline> linkedDosingGuidelines = new ArrayList<>();
    private String evidenceNarrative;

    public PgxMatchInsight() {
    }

    public DrugLabel getDrugLabel() {
        return drugLabel;
    }

    public void setDrugLabel(DrugLabel drugLabel) {
        this.drugLabel = drugLabel;
    }

    public double getScore() {
        return score;
    }

    public void setScore(double score) {
        this.score = score;
    }

    public List<String> getMatchedGenes() {
        return matchedGenes;
    }

    public void setMatchedGenes(List<String> matchedGenes) {
        this.matchedGenes = matchedGenes != null ? matchedGenes : new ArrayList<>();
    }

    public List<String> getHighImpactMatchedGenes() {
        return highImpactMatchedGenes;
    }

    public void setHighImpactMatchedGenes(List<String> highImpactMatchedGenes) {
        this.highImpactMatchedGenes = highImpactMatchedGenes != null ? highImpactMatchedGenes : new ArrayList<>();
    }

    public List<DosingGuideline> getLinkedDosingGuidelines() {
        return linkedDosingGuidelines;
    }

    public void setLinkedDosingGuidelines(List<DosingGuideline> linkedDosingGuidelines) {
        this.linkedDosingGuidelines = linkedDosingGuidelines != null ? linkedDosingGuidelines : new ArrayList<>();
    }

    public String getEvidenceNarrative() {
        return evidenceNarrative;
    }

    public void setEvidenceNarrative(String evidenceNarrative) {
        this.evidenceNarrative = evidenceNarrative;
    }
}
