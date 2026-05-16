<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page isELIgnored="false" %>

<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Matching Upload · Precision Medicine Matching System</title>

    <link href="<%=request.getContextPath()%>/static/bootstrap/css/bootstrap.css" rel="stylesheet">
    <script src="<%=request.getContextPath()%>/static/jquery/jquery-3.4.1.js"></script>
    <script src="<%=request.getContextPath()%>/static/bootstrap/js/bootstrap.bundle.min.js"></script>
    <link href="<%=request.getContextPath()%>/static/css/app.css" rel="stylesheet">

    <style>
        .panel-box {
            background: #fff;
            border: 1px solid #e9ecef;
            border-radius: 10px;
            padding: 1.25rem;
        }
        .hint-box {
            background: #f8f9fa;
            border: 1px solid #e9ecef;
            border-radius: 10px;
            padding: 1rem;
            margin-top: 1rem;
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
            <jsp:param name="active" value="matching_index"/>
        </jsp:include>

        <main role="main" class="col-md-9 ml-sm-auto col-lg-10 px-4">
            <div class="pt-3 pb-2 mb-3 border-bottom">
                <h2>Matching Upload</h2>
                <p class="text-muted mb-0">Upload an Annovar output file and start PGx matching analysis.</p>
            </div>

            <div class="panel-box">
                <form method="post" action="upload" enctype="multipart/form-data">
                    <div class="form-group">
                        <label for="annovarFile">Annovar Output File</label>
                        <input type="file" class="form-control-file" id="annovarFile" name="annovar" required>
                    </div>

                    <div class="form-group">
                        <label for="uploaded_by">Uploaded By</label>
                        <input type="text" class="form-control" id="uploaded_by" name="uploaded_by" placeholder="Enter uploader name" required>
                    </div>

                    <button type="submit" class="btn btn-primary">Upload and Match</button>
                </form>
            </div>

            <div class="hint-box">
                <h5>Notes</h5>
                <ul class="mb-0">
                    <li>Make sure the uploaded file is a valid Annovar output file.</li>
                    <li>After upload, the system will create a sample record and compute PGx matching results.</li>
                    <li>You can later review the sample in the <strong>Samples</strong> page.</li>
                </ul>
            </div>
        </main>
    </div>
</div>
</body>
</html>