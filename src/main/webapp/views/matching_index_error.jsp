<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page isELIgnored="false" %>

<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Upload Error · Precision Medicine Matching System</title>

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
            <div class="pt-3 pb-2 mb-3 border-bottom">
                <h2>Upload Error</h2>
            </div>

            <div class="alert alert-danger" role="alert">
                <h4 class="alert-heading">The uploaded file could not be processed.</h4>
                <p class="mb-0"><c:out value="${validateError}"/></p>
            </div>

            <c:if test="${fn:contains(validateError, 'invalid')}">
                <div class="card mb-3">
                    <div class="card-header">Suggested Annovar Command</div>
                    <div class="card-body">
                        <p class="text-muted">If the file format is invalid, check whether the Annovar output was generated correctly.</p>
                        <pre class="mb-3"><code>table_annovar.pl %s /data/ma/humandb -buildver hg19 -out %s -remove -protocol refGene,cytoBand,1000g2015aug_all,1000g2015aug_afr,1000g2015aug_amr,1000g2015aug_eas,1000g2015aug_eur,1000g2015aug_sas,exac03,avsnp150,esp6500siv2_all,esp6500siv2_ea,esp6500siv2_aa,gnomad_exome,dbnsfp35a,gnomad_genome,clinvar_20180603,cosmic70,icgc21,intervar_20180118 -operation g,r,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f -arg '-hgvs',,,,,,,,,,,,,,,,,,, -nastring . -polish --vcfinput</code></pre>
                        <a class="btn btn-outline-primary btn-sm" href="<%=request.getContextPath()%>/static/Precision Medicine Matching System.pptx">Open Project Slides</a>
                    </div>
                </div>
            </c:if>

            <a class="btn btn-primary" href="<%=request.getContextPath()%>/matchingIndex">Back to Upload Page</a>
        </main>
    </div>
</div>
</body>
</html>