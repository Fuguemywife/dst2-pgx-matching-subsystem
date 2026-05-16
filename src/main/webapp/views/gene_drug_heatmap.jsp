<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page isELIgnored="false" %>

<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Gene-Drug Heatmap · Precision Medicine Matching System</title>

    <link href="<%=request.getContextPath()%>/static/bootstrap/css/bootstrap.css" rel="stylesheet">
    <script src="<%=request.getContextPath()%>/static/jquery/jquery-3.4.1.js"></script>
    <script src="<%=request.getContextPath()%>/static/bootstrap/js/bootstrap.bundle.min.js"></script>
    <link href="<%=request.getContextPath()%>/static/css/app.css" rel="stylesheet">

    <style>
        .cell-hit { background: #1b6ec2; color: #fff; font-weight: 600; }
        .cell-miss { background: #f1f3f5; color: #adb5bd; }
        .heatmap-wrap { overflow-x: auto; }
        table.heatmap th, table.heatmap td { white-space: nowrap; font-size: 0.85rem; }
    </style>
</head>
<body>
<nav class="navbar navbar-dark fixed-top bg-dark flex-md-nowrap p-0 shadow">
    <a class="navbar-brand col-sm-3 col-md-2 mr-0" href="#">Precision Medicine Matching System</a>
</nav>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="nav.jsp">
            <jsp:param name="active" value="matching_index"/>
        </jsp:include>

        <main role="main" class="col-md-9 ml-sm-auto col-lg-10 px-4">
            <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-3 border-bottom">
                <h2>Gene-Drug Hit Heatmap</h2>
                <div>
                    <a class="btn btn-outline-secondary btn-sm" href="<%=request.getContextPath()%>/matching?sampleId=${sample.id}">Back to Matching Details</a>
                    <a class="btn btn-outline-primary btn-sm" target="_blank" href="<%=request.getContextPath()%>/matchingReport?sampleId=${sample.id}">JSON Report</a>
                </div>
            </div>

            <div class="alert alert-secondary" role="alert">
                Sample #${sample.id} · Rows represent matched drugs ranked by score.
                Columns represent non-silent variant-related genes in the sample.
                A blue cell indicates that the drug label text matches the gene symbol at the boundary level.
            </div>

            <c:choose>
                <c:when test="${empty insights}">
                    <p class="text-muted">No matched drug labels are available for the current sample.</p>
                </c:when>
                <c:otherwise>
                    <div class="heatmap-wrap">
                        <table class="table table-bordered table-sm heatmap">
                            <thead>
                            <tr>
                                <th>Drug</th>
                                <c:forEach items="${heatmap.geneSymbols}" var="g">
                                    <th title="${g}">${g}</th>
                                </c:forEach>
                            </tr>
                            </thead>
                            <tbody>
                            <c:forEach items="${heatmap.matrix}" var="row" varStatus="ri">
                                <tr>
                                    <td><strong>${heatmap.drugNames[ri.index]}</strong></td>
                                    <c:forEach items="${row}" var="cell">
                                        <td class="${cell ? 'cell-hit' : 'cell-miss'} text-center">${cell ? '1' : '·'}</td>
                                    </c:forEach>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </main>
    </div>
</div>
</body>
</html>