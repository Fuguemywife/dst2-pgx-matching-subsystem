package cn.edu.zju.bean;

/**
 * 样本内按临床与 PGx 相关度排序的基因面板项。
 */
public class GenePriorityItem {

    private String geneSymbol;
    private String tier;
    private String rationale;

    public GenePriorityItem() {
    }

    public GenePriorityItem(String geneSymbol, String tier, String rationale) {
        this.geneSymbol = geneSymbol;
        this.tier = tier;
        this.rationale = rationale;
    }

    public String getGeneSymbol() {
        return geneSymbol;
    }

    public void setGeneSymbol(String geneSymbol) {
        this.geneSymbol = geneSymbol;
    }

    public String getTier() {
        return tier;
    }

    public void setTier(String tier) {
        this.tier = tier;
    }

    public String getRationale() {
        return rationale;
    }

    public void setRationale(String rationale) {
        this.rationale = rationale;
    }
}
