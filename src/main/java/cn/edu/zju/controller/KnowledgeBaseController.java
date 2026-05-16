package cn.edu.zju.controller;

import cn.edu.zju.bean.DosingGuideline;
import cn.edu.zju.bean.Drug;
import cn.edu.zju.bean.DrugLabel;
import cn.edu.zju.dao.DosingGuidelineDao;
import cn.edu.zju.dao.DrugDao;
import cn.edu.zju.dao.DrugLabelDao;
import cn.edu.zju.servlet.DispatchServlet;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

public class KnowledgeBaseController {

    private final DrugDao drugDao = new DrugDao();
    private final DrugLabelDao drugLabelDao = new DrugLabelDao();
    private final DosingGuidelineDao dosingGuidelineDao = new DosingGuidelineDao();

    public void register(DispatchServlet.Dispatcher dispatcher) {
        dispatcher.registerGetMapping("/drugs", this::drugs);
        dispatcher.registerGetMapping("/drugLabels", this::drugLabels);
        dispatcher.registerGetMapping("/dosingGuideline", this::dosingGuideline);
    }

    public void drugs(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String keyword = trim(request.getParameter("keyword"));
        List<Drug> drugs = drugDao.findAll();

        if (!keyword.isEmpty()) {
            List<Drug> filtered = new ArrayList<>();
            for (Drug drug : drugs) {
                if (containsIgnoreCase(drug.getName(), keyword)) {
                    filtered.add(drug);
                }
            }
            drugs = filtered;
        }

        request.setAttribute("drugs", drugs);
        request.setAttribute("keyword", keyword);
        request.getRequestDispatcher("/views/drugs.jsp").forward(request, response);
    }

    public void drugLabels(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String sourceKeyword = trim(request.getParameter("sourceKeyword"));
        boolean dosingOnly = "true".equalsIgnoreCase(request.getParameter("dosingOnly"));

        List<DrugLabel> labels = drugLabelDao.findAll();
        List<DrugLabel> filtered = new ArrayList<>();

        for (DrugLabel label : labels) {
            boolean matchesSource = sourceKeyword.isEmpty() || containsIgnoreCase(label.getSource(), sourceKeyword);

            if (matchesSource) {
                filtered.add(label);
            }
        }

        request.setAttribute("drugLabels", filtered);
        request.setAttribute("sourceKeyword", sourceKeyword);
        request.setAttribute("dosingOnly", dosingOnly);
        request.getRequestDispatcher("/views/drug_labels.jsp").forward(request, response);
    }

    public void dosingGuideline(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String keyword = trim(request.getParameter("keyword"));
        List<DosingGuideline> dosingGuidelines = dosingGuidelineDao.findAll();

        if (!keyword.isEmpty()) {
            List<DosingGuideline> filtered = new ArrayList<>();
            for (DosingGuideline item : dosingGuidelines) {
                if (containsIgnoreCase(item.getName(), keyword)
                        || containsIgnoreCase(item.getSource(), keyword)
                        || containsIgnoreCase(String.valueOf(item.getDrugId()), keyword)) {
                    filtered.add(item);
                }
            }
            dosingGuidelines = filtered;
        }

        request.setAttribute("dosingGuidelines", dosingGuidelines);
        request.setAttribute("keyword", keyword);
        request.getRequestDispatcher("/views/dosing_guideline.jsp").forward(request, response);
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private boolean containsIgnoreCase(String source, String keyword) {
        if (source == null || keyword == null) {
            return false;
        }
        return source.toLowerCase().contains(keyword.toLowerCase());
    }
}