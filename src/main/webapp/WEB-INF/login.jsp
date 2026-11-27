<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In | SmartMedicine IoT</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=4">
</head>
<body class="auth-body">

    <div class="auth-glow glow-1"></div>
    <div class="auth-glow glow-2"></div>

    <main class="auth-center">
        <div class="auth-card">
            <div class="auth-top-bar"></div>

            <div class="auth-brand">
                <div class="auth-logo">+</div>
                <div>
                    <strong>SmartMedicine IoT</strong>
                    <span>Smart Pill Dispenser Portal</span>
                </div>
            </div>

            <h2>Welcome back</h2>
            <p class="sub">Sign in to manage your medicine schedules</p>

            <c:if test="${not empty error}">
                <div class="alert alert-err">&#9888; ${error}</div>
            </c:if>
            <c:if test="${param.registered == 'true'}">
                <div class="alert alert-ok">&#10004; Account created! Sign in below.</div>
            </c:if>
            <c:if test="${param.logout == 'true'}">
                <div class="alert alert-ok">&#10004; Signed out safely.</div>
            </c:if>

            <form action="${pageContext.request.contextPath}/login" method="post">
                <div class="form-group">
                    <label>Username</label>
                    <input type="text" name="username" placeholder="Enter your username"
                           value="${enteredUsername}" minlength="3" required/>
                </div>

                <div class="form-group">
                    <label>Password</label>
                    <input type="password" name="password" placeholder="Enter your password"
                           minlength="4" required/>
                </div>

                <button type="submit" class="btn-vibrant">Sign In</button>
            </form>

            <div class="auth-link">
                Don't have an account? <a href="${pageContext.request.contextPath}/register">Create account</a>
            </div>
        </div>
    </main>

</body>
</html>