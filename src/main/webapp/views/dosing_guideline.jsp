<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page isELIgnored="false" %>

<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Dosing Guidelines · Precision Medicine Matching System</title>

    <link href="<%=request.getContextPath()%>/static/bootstrap/css/bootstrap.css" rel="stylesheet">
    <script src="<%=request.getContextPath()%>/static/jquery/jquery-3.4.1.js"></script>
    <script src="<%=request.getContextPath()%>/static/bootstrap/js/bootstrap.bundle.min.js"></script>
    <link href="<%=request.getContextPath()%>/static/css/app.css" rel="stylesheet">

    <style>
        .toolbar-box {
            background: #f8f9fa;
            border: 1px solid #e9ecef;
            border-radius: 10px;
            padding: 1rem;
            margin-bottom: 1rem;
        }
        .text-cell {
            max-width: 320px;
        }
        .empty-value {
            color: #6c757d;
            font-style: italic;
        }
    </style>
</head>
<body>
<nav class="navbar navbar-dark fixed-top bg-dark flex-md-nowrap p-0 shadow">
    <a class="navbar-brand col-sm-3 col-md-2 mr-0" href="#">Precision Medicine Matching System</a>
</nav>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="nav.jsp">
            <jsp:param name="active" value="dosing_guideline"/>
        </jsp:include>

        <main role="main" class="col-md-9 ml-sm-auto col-lg-10 px-4">
            <div class="pt-3 pb-2 mb-3 border-bottom">
                <h2>Dosing Guidelines</h2>
                <p class="text-muted mb-0">Search by guideline name, recommendation, source, or drug ID.</p>
            </div>

            <div class="toolbar-box">
                <form method="get" action="<%=request.getContextPath()%>/dosingGuideline" class="form-inline">
                    <input
                            type="text"
                            class="form-control mr-2 mb-2"
                            name="keyword"
                            placeholder="Enter keyword"
                            value="${keyword}"
                            style="min-width: 280px;"
                    >
                    <button type="submit" class="btn btn-primary mr-2 mb-2">Search</button>
                    <a href="<%=request.getContextPath()%>/dosingGuideline" class="btn btn-outline-secondary mb-2">Reset</a>
                </form>
            </div>

            <div class="table-responsive">
                <c:choose>
                    <c:when test="${empty dosingGuidelines}">
                        <div class="alert alert-warning">No dosing guideline records were found for the current query.</div>
                    </c:when>
                    <c:otherwise>
                        <table class="table table-striped table-sm table-bordered">
                            <thead class="thead-light">
                            <tr>
                                <th>ID</th>
                                <th>Name</th>
                                <th>Recommendation</th>
                                <th>Drug ID</th>
                                <th>Source</th>
                                <th>Summary</th>
                            </tr>
                            </thead>
                            <tbody>
                            <c:forEach items="${dosingGuidelines}" var="item">
                                <tr>
                                    <td>${item.id}</td>
                                    <td>${item.name}</td>
                                    <td class="text-cell" title="${item.recommendation}">
                                        <c:choose>
                                            <c:when test="${empty item.recommendation}">
                                                <span class="empty-value">N/A</span>
                                            </c:when>
                                            <c:when test="${fn:length(item.recommendation) > 120}">
                                                ${fn:substring(item.recommendation, 0, 120)}...
                                            </c:when>
                                            <c:otherwise>
                                                ${item.recommendation}
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>${item.drugId}</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${empty item.source}">
                                                <span class="empty-value">N/A</span>
                                            </c:when>
                                            <c:otherwise>${item.source}</c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-cell" title="${item.summaryMarkdown}">
                                        <c:choose>
                                            <c:when test="${empty item.summaryMarkdown}">
                                                <span class="empty-value">N/A</span>
                                            </c:when>
                                            <c:when test="${fn:length(item.summaryMarkdown) > 140}">
                                                ${fn:substring(item.summaryMarkdown, 0, 140)}...
                                            </c:when>
                                            <c:otherwise>
                                                ${item.summaryMarkdown}
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </c:otherwise>
                </c:choose>
            </div>
        </main>
    </div>
</div>
</body>
</html>