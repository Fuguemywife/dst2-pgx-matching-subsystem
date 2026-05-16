<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page isELIgnored="false" %>

<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Drug Labels · Precision Medicine Matching System</title>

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
        .summary-cell {
            max-width: 420px;
        }
        .muted-empty {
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
            <jsp:param name="active" value="drug_labels"/>
        </jsp:include>

        <main role="main" class="col-md-9 ml-sm-auto col-lg-10 px-4">
            <div class="pt-3 pb-2 mb-3 border-bottom">
                <h2>Drug Labels</h2>
                <p class="text-muted mb-0">Filter label records by source.</p>
            </div>

            <div class="toolbar-box">
                <form method="get" action="<%=request.getContextPath()%>/drugLabels">
                    <div class="form-row align-items-end">
                        <div class="col-md-4 mb-2">
                            <label for="sourceKeyword">Source keyword</label>
                            <input type="text" class="form-control" id="sourceKeyword" name="sourceKeyword"
                                   value="${sourceKeyword}" placeholder="Enter source keyword">
                        </div>
                        <div class="col-md-3 mb-2">
                            <div class="form-check" style="padding-top: 2rem;">
                                <input class="form-check-input" type="checkbox" id="dosingOnly" name="dosingOnly" value="true"
                                       ${dosingOnly ? "checked" : ""}>
                                <label class="form-check-label" for="dosingOnly">
                                    Dosing-only filter reserved
                                </label>
                            </div>
                        </div>
                        <div class="col-md-5 mb-2">
                            <button type="submit" class="btn btn-primary mr-2">Apply Filters</button>
                            <a href="<%=request.getContextPath()%>/drugLabels" class="btn btn-outline-secondary">Reset</a>
                        </div>
                    </div>
                </form>
            </div>

            <div class="table-responsive">
                <c:choose>
                    <c:when test="${empty drugLabels}">
                        <div class="alert alert-warning">No drug label records match the current filter.</div>
                    </c:when>
                    <c:otherwise>
                        <table class="table table-striped table-sm table-bordered">
                            <thead class="thead-light">
                            <tr>
                                <th>ID</th>
                                <th>Source</th>
                                <th>Dosing Information</th>
                                <th>Summary</th>
                            </tr>
                            </thead>
                            <tbody>
                            <c:forEach items="${drugLabels}" var="item">
                                <tr>
                                    <td>${item.id}</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${empty item.source}">
                                                <span class="muted-empty">N/A</span>
                                            </c:when>
                                            <c:otherwise>${item.source}</c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${item.dosingInformation}">
                                                <span class="badge badge-success">Yes</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-secondary">No</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="summary-cell" title="${item.summaryMarkdown}">
                                        <c:choose>
                                            <c:when test="${empty item.summaryMarkdown}">
                                                <span class="muted-empty">N/A</span>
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