<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account | SmartMedicine IoT</title>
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

            <h2>Create an account</h2>
            <p class="sub">Register to set up your 4-bay pill box schedule</p>

            <c:if test="${not empty error}">
                <div class="alert alert-err">&#9888; ${error}</div>
            </c:if>

            <form action="${pageContext.request.contextPath}/register" method="post">
                <div class="form-group">
                    <label>Full Name</label>
                    <input type="text" name="fullName" placeholder="e.g., Mithun Narayan"
                           minlength="2" required/>
                </div>

                <div class="form-group">
                    <label>Username</label>
                    <input type="text" name="username" placeholder="Choose a username (min 3 chars)"
                           minlength="3" required/>
                </div>

                <div class="form-group">
                    <label>Password</label>
                    <input type="password" name="password" placeholder="Create password (min 4 chars)"
                           minlength="4" required/>
                </div>

                <div class="form-group">
                    <label>Confirm Password</label>
                    <input type="password" name="confirmPassword" placeholder="Re-enter password"
                           minlength="4" required/>
                </div>

                <button type="submit" class="btn-vibrant">Create Account</button>
            </form>

            <div class="auth-link">
                Already registered? <a href="${pageContext.request.contextPath}/login">Sign in</a>
            </div>
        </div>
    </main>

</body>
</html>