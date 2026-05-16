package cn.edu.zju.controller;

import cn.edu.zju.bean.GenePriorityItem;
import cn.edu.zju.bean.PgxMatchInsight;
import cn.edu.zju.bean.Sample;
import cn.edu.zju.dao.AnnovarDao;
import cn.edu.zju.dao.SampleDao;
import cn.edu.zju.service.PgxMatchingService;
import cn.edu.zju.servlet.DispatchServlet;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class MatchingController {

    private final SampleDao sampleDao = new SampleDao();
    private final AnnovarDao annovarDao = new AnnovarDao();
    private final PgxMatchingService pgxMatchingService = new PgxMatchingService();
    private final Gson gson = new GsonBuilder().setPrettyPrinting().create();

    public void register(DispatchServlet.Dispatcher dispatcher) {
        dispatcher.registerPostMapping("/upload", this::uploadAnnovarOutput);
        dispatcher.registerGetMapping("/matchingIndex", this::matchingIndex);
        dispatcher.registerGetMapping("/matching", this::matching);
        dispatcher.registerGetMapping("/samples", this::samples);
        dispatcher.registerGetMapping("/geneDrugHeatmap", this::geneDrugHeatmap);
        dispatcher.registerGetMapping("/matchingReport", this::matchingReport);
    }

    public void matchingIndex(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        request.getRequestDispatcher("/views/matching_index.jsp").forward(request, response);
    }

    public void samples(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        List<Sample> samples = sampleDao.findAll();
        request.setAttribute("samples", samples);
        request.getRequestDispatcher("/views/samples.jsp").forward(request, response);
    }

    public void matching(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        String sampleIdParameter = request.getParameter("sampleId");
        if (sampleIdParameter == null) {
            request.getRequestDispatcher("/views/samples.jsp").forward(request, response);
            return;
        }

        Integer sampleId;
        try {
            sampleId = Integer.valueOf(sampleIdParameter);
        } catch (NumberFormatException e) {
            response.sendRedirect("samples");
            return;
        }

        List<String> refGenes = annovarDao.getRefGenes(sampleId);
        if (refGenes.isEmpty()) {
            response.sendRedirect("samples");
            return;
        }

        List<PgxMatchInsight> insights = pgxMatchingService.computeInsights(sampleId);
        List<GenePriorityItem> genePriority = pgxMatchingService.buildGenePriorityPanel(sampleId);

        request.setAttribute("insights", insights);
        request.setAttribute("genePriority", genePriority);
        request.setAttribute("sample", sampleDao.findById(sampleId));
        request.getRequestDispatcher("/views/matching_index_search.jsp").forward(request, response);
    }

    public void geneDrugHeatmap(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        String sampleIdParameter = request.getParameter("sampleId");
        if (sampleIdParameter == null) {
            response.sendRedirect("samples");
            return;
        }

        int sampleId;
        try {
            sampleId = Integer.parseInt(sampleIdParameter);
        } catch (NumberFormatException e) {
            response.sendRedirect("samples");
            return;
        }

        if (annovarDao.getRefGenes(sampleId).isEmpty()) {
            response.sendRedirect("samples");
            return;
        }

        List<PgxMatchInsight> insights = pgxMatchingService.computeInsights(sampleId);
        PgxMatchingService.HeatmapModel heatmap = pgxMatchingService.buildHeatmap(sampleId, insights);

        request.setAttribute("heatmap", heatmap);
        request.setAttribute("insights", insights);
        request.setAttribute("sample", sampleDao.findById(sampleId));
        request.getRequestDispatcher("/views/gene_drug_heatmap.jsp").forward(request, response);
    }

    public void matchingReport(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String sampleIdParameter = request.getParameter("sampleId");
        if (sampleIdParameter == null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"error\":\"sampleId required\"}");
            return;
        }

        int sampleId;
        try {
            sampleId = Integer.parseInt(sampleIdParameter);
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"error\":\"invalid sampleId\"}");
            return;
        }

        if (annovarDao.getRefGenes(sampleId).isEmpty()) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            response.getWriter().write("{\"error\":\"sample not found or no variants\"}");
            return;
        }

        Sample sample = sampleDao.findById(sampleId);
        List<PgxMatchInsight> insights = pgxMatchingService.computeInsights(sampleId);
        List<GenePriorityItem> genePriority = pgxMatchingService.buildGenePriorityPanel(sampleId);

        Map<String, Object> root = new LinkedHashMap<>();
        root.put("schema", "pgx.matching.v1");
        root.put("sampleId", sampleId);
        root.put("uploadedBy", sample.getUploadedBy());
        root.put("createdAt", sample.getCreatedAt() != null ? sample.getCreatedAt().toString() : null);
        root.put("genePriorityPanel", genePriority);

        List<Map<String, Object>> rows = new ArrayList<>();
        for (PgxMatchInsight in : insights) {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("drugLabelId", in.getDrugLabel().getId());
            row.put("drugName", in.getDrugLabel().getName());
            row.put("drugId", in.getDrugLabel().getDrugId());
            row.put("score", in.getScore());
            row.put("matchedGenes", in.getMatchedGenes());
            row.put("highImpactMatchedGenes", in.getHighImpactMatchedGenes());
            row.put("evidenceNarrative", in.getEvidenceNarrative());

            List<String> dgIds = new ArrayList<>();
            in.getLinkedDosingGuidelines().forEach(d -> dgIds.add(String.valueOf(d.getId())));
            row.put("linkedDosingGuidelineIds", dgIds);

            rows.add(row);
        }

        root.put("rankedMatches", rows);

        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write(gson.toJson(root));
    }

    public void uploadAnnovarOutput(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        String uploadedBy = request.getParameter("uploaded_by");
        if (uploadedBy == null || uploadedBy.isBlank()) {
            request.setAttribute("validateError", "Uploaded by cannot be blank.");
            request.getRequestDispatcher("/views/matching_index_error.jsp").forward(request, response);
            return;
        }

        Part requestPart = request.getPart("annovar");
        if (requestPart == null) {
            request.setAttribute("validateError", "The Annovar output file cannot be blank.");
            request.getRequestDispatcher("/views/matching_index_error.jsp").forward(request, response);
            return;
        }

        InputStream inputStream = requestPart.getInputStream();
        byte[] bytes = inputStream.readAllBytes();
        String content = new String(bytes);

        int sampleId = sampleDao.save(uploadedBy);
        try {
            annovarDao.save(sampleId, content);
        } catch (ArrayIndexOutOfBoundsException e) {
            request.setAttribute("validateError", "The Annovar output file is invalid.");
            request.getRequestDispatcher("/views/matching_index_error.jsp").forward(request, response);
            return;
        }

        response.sendRedirect("matching?sampleId=" + sampleId);
    }
}