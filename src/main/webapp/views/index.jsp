<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page isELIgnored="false" %>

<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Dashboard · Precision Medicine Matching System</title>

    <link href="<%=request.getContextPath()%>/static/bootstrap/css/bootstrap.css" rel="stylesheet">
    <script src="<%=request.getContextPath()%>/static/jquery/jquery-3.4.1.js"></script>
    <script src="<%=request.getContextPath()%>/static/bootstrap/js/bootstrap.bundle.min.js"></script>
    <link href="<%=request.getContextPath()%>/static/css/app.css" rel="stylesheet">

    <style>
        .feature-card {
            border: 1px solid #e9ecef;
            border-radius: 10px;
            padding: 1.25rem;
            margin-bottom: 1rem;
            background: #fff;
            height: 100%;
        }
        .feature-card h5 {
            margin-bottom: 0.75rem;
        }
        .hero-box {
            background: #f8f9fa;
            border: 1px solid #e9ecef;
            border-radius: 12px;
            padding: 1.5rem;
            margin-bottom: 1.5rem;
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
            <jsp:param name="active" value="dashboard"/>
        </jsp:include>

        <main role="main" class="col-md-9 ml-sm-auto col-lg-10 px-4">
            <div class="pt-3 pb-2 mb-3 border-bottom">
                <h2>Dashboard</h2>
            </div>

            <div class="hero-box">
                <h4>System Overview</h4>
                <p class="mb-2">
                    This platform supports pharmacogenomic knowledge browsing, sample management,
                    matching analysis, and result interpretation.
                </p>
                <p class="mb-0 text-muted">
                    Use the navigation panel to explore the matching workflow and the precision medicine knowledge base.
                </p>
            </div>

            <div class="row">
                <div class="col-md-6 col-xl-3">
                    <div class="feature-card">
                        <h5>Matching</h5>
                        <p>Upload Annovar output files and start PGx matching analysis.</p>
                        <a class="btn btn-primary btn-sm" href="<%=request.getContextPath()%>/matchingIndex">Open Matching</a>
                    </div>
                </div>

                <div class="col-md-6 col-xl-3">
                    <div class="feature-card">
                        <h5>Samples</h5>
                        <p>Review uploaded samples and open the matching results of each record.</p>
                        <a class="btn btn-outline-primary btn-sm" href="<%=request.getContextPath()%>/samples">View Samples</a>
                    </div>
                </div>

                <div class="col-md-6 col-xl-3">
                    <div class="feature-card">
                        <h5>Drug Knowledge Base</h5>
                        <p>Browse drugs, biomarkers, and external reference links.</p>
                        <a class="btn btn-outline-primary btn-sm" href="<%=request.getContextPath()%>/drugs">Browse Drugs</a>
                    </div>
                </div>

                <div class="col-md-6 col-xl-3">
                    <div class="feature-card">
                        <h5>Dosing Guidance</h5>
                        <p>Review dosing guidance records and related recommendation summaries.</p>
                        <a class="btn btn-outline-primary btn-sm" href="<%=request.getContextPath()%>/dosingGuideline">View Guidelines</a>
                    </div>
                </div>
            </div>
        </main>
    </div>
</div>
</body>
</html>