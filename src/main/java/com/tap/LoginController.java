package com.tap;

import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class LoginController {

    @Autowired
    private UserDao userDao;

    // Show Login Page
    @GetMapping("/login")
    public String loginPage(HttpSession session) {
        if (session.getAttribute("loggedUser") != null) {
            return "redirect:/";
        }
        return "login";
    }

    // Validate Login Form
    @PostMapping("/login")
    public String processLogin(@RequestParam("username") String username,
                               @RequestParam("password") String password,
                               HttpSession session,
                               Model model) {

        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
            model.addAttribute("error", "Username and password are required.");
            return "login";
        }

        User validUser = userDao.validateUser(username, password);
        if (validUser == null) {
            model.addAttribute("error", "Invalid username or password. Please try again.");
            model.addAttribute("enteredUsername", username);
            return "login";
        }

        // Store authenticated user in session
        session.setAttribute("loggedUser", validUser);
        return "redirect:/";
    }

    // Show Registration Page
    @GetMapping("/register")
    public String registerPage() {
        return "register";
    }

    // Validate & Save New User
    @PostMapping("/register")
    public String processRegister(@RequestParam("fullName") String fullName,
                                  @RequestParam("username") String username,
                                  @RequestParam("password") String password,
                                  @RequestParam("confirmPassword") String confirmPassword,
                                  Model model) {

        if (fullName == null || fullName.trim().length() < 2) {
            model.addAttribute("error", "Full name must be at least 2 characters.");
            return "register";
        }
        if (username == null || username.trim().length() < 3) {
            model.addAttribute("error", "Username must be at least 3 characters.");
            return "register";
        }
        if (password == null || password.length() < 4) {
            model.addAttribute("error", "Password must be at least 4 characters.");
            return "register";
        }
        if (!password.equals(confirmPassword)) {
            model.addAttribute("error", "Passwords do not match.");
            return "register";
        }
        if (userDao.usernameExists(username)) {
            model.addAttribute("error", "Username '" + username + "' is already taken.");
            return "register";
        }

        userDao.saveUser(new User(fullName.trim(), username.trim(), password));
        return "redirect:/login?registered=true";
    }

    // Logout & Destroy Session
    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login?logout=true";
    }
}