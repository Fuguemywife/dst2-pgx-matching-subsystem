<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page isELIgnored="false" %>

<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Matching Results · Precision Medicine Matching System</title>

    <link href="<%=request.getContextPath()%>/static/bootstrap/css/bootstrap.css" rel="stylesheet">
    <script src="<%=request.getContextPath()%>/static/jquery/jquery-3.4.1.js"></script>
    <script src="<%=request.getContextPath()%>/static/bootstrap/js/bootstrap.bundle.min.js"></script>
    <link href="<%=request.getContextPath()%>/static/css/app.css" rel="stylesheet">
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
                <h2>Matching Results (Weighted Scoring)</h2>
                <div>
                    <a class="btn btn-outline-primary btn-sm" href="<%=request.getContextPath()%>/geneDrugHeatmap?sampleId=${sample.id}">Gene-Drug Heatmap</a>
                    <a class="btn btn-outline-secondary btn-sm" target="_blank" href="<%=request.getContextPath()%>/matchingReport?sampleId=${sample.id}">Export JSON Report</a>
                </div>
            </div>

            <div class="table-responsive">
                <div class="alert alert-info" role="alert">
                    <h4 class="alert-heading">Sample Information #${sample.id}</h4>
                    <div>Uploaded at: ${sample.createdAt}</div>
                    <div>Uploaded by: ${sample.uploadedBy}</div>
                </div>
            </div>

            <div class="row mb-4">
                <div class="col-md-12">
                    <h4>High-Priority Pharmacogenomic Gene Panel</h4>
                    <p class="text-muted small">
                        Genes are tiered using integrated evidence fields for review prioritization and report writing support.
                        This panel is intended for interpretation support rather than direct diagnosis.
                    </p>

                    <c:choose>
                        <c:when test="${empty genePriority}">
                            <p class="text-muted">No gene priority panel data are available.</p>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table table-sm table-bordered">
                                    <thead>
                                    <tr>
                                        <th>Gene</th>
                                        <th>Priority Tier</th>
                                        <th>Rationale</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach items="${genePriority}" var="g">
                                        <tr>
                                            <td><code>${g.geneSymbol}</code></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${g.tier == '高'}"><span class="badge badge-danger">High</span></c:when>
                                                    <c:when test="${g.tier == '中'}"><span class="badge badge-warning">Medium</span></c:when>
                                                    <c:otherwise><span class="badge badge-secondary">Low</span></c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>${g.rationale}</td>
                                        </tr>
                                    </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <div class="table-responsive">
                <h4>Matched Drug Labels (Ranked by Integrated PGx Score)</h4>

                <c:if test="${!insights.isEmpty()}">
                    <table class="table table-striped table-sm table-bordered">
                        <thead class="thead-light">
                        <tr>
                            <th>Rank</th>
                            <th>Score</th>
                            <th>Drug Name</th>
                            <th>Matched Genes</th>
                            <th>High-Impact Genes</th>
                            <th>Linked Dosing Guidelines</th>
                            <th>Source</th>
                            <th>Evidence Narrative</th>
                            <th>Summary</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${insights}" var="ins" varStatus="loop">
                            <tr>
                                <td>${loop.index + 1}</td>
                                <td><strong>${ins.score}</strong></td>
                                <td>${ins.drugLabel.name}</td>
                                <td>
                                    <c:forEach items="${ins.matchedGenes}" var="mg">
                                        <code class="mr-1">${mg}</code>
                                    </c:forEach>
                                </td>
                                <td>
                                    <c:forEach items="${ins.highImpactMatchedGenes}" var="hg">
                                        <span class="badge badge-info mr-1">${hg}</span>
                                    </c:forEach>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${empty ins.linkedDosingGuidelines}">
                                            <span class="text-muted">None</span>
                                        </c:when>
                                        <c:otherwise>
                                            <c:forEach items="${ins.linkedDosingGuidelines}" var="dg">
                                                <div><small>${dg.name} <span class="text-muted">(${dg.source})</span></small></div>
                                            </c:forEach>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>${ins.drugLabel.source}</td>
                                <td><small>${ins.evidenceNarrative}</small></td>
                                <td><small>${ins.drugLabel.summaryMarkdown}</small></td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </c:if>

                <c:if test="${insights.isEmpty()}">
                    <p class="text-muted">No matched drug labels were found for this sample.</p>
                </c:if>
            </div>
        </main>
    </div>
</div>
</body>
</html>