package com.tap;

import jakarta.servlet.http.HttpSession;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

@Controller
public class ReminderController {

    @Autowired
    private ReminderDao dao;

    private boolean isNotLoggedIn(HttpSession session) {
        return session.getAttribute("loggedUser") == null;
    }

    @GetMapping("/")
    public String home(HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/login";
        model.addAttribute("reminders", dao.findAll());
        return "home";
    }

    @PostMapping("/add")
    public String add(@RequestParam("medicine") String medicine,
                      @RequestParam("box") int box,
                      @RequestParam("remindTime") String remindTime,
                      HttpSession session) {
        if (isNotLoggedIn(session)) return "redirect:/login";
        dao.save(new Reminder(medicine, box, remindTime));
        return "redirect:/";
    }

    @GetMapping("/edit")
    public String editForm(@RequestParam("id") int id, HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/login";
        model.addAttribute("editItem", dao.findById(id));
        model.addAttribute("reminders", dao.findAll());
        return "home";
    }

    @PostMapping("/update")
    public String update(@RequestParam("id") int id,
                         @RequestParam("medicine") String medicine,
                         @RequestParam("box") int box,
                         @RequestParam("remindTime") String remindTime,
                         @RequestParam("status") String status,
                         HttpSession session) {
        if (isNotLoggedIn(session)) return "redirect:/login";
        Reminder r = new Reminder(medicine, box, remindTime);
        r.setId(id);
        r.setStatus(status);
        dao.update(r);
        return "redirect:/";
    }

    // Reset dose to PENDING when refilling the pill box
    @PostMapping("/not-taken")
    public String markNotTaken(@RequestParam("id") int id, HttpSession session) {
        if (isNotLoggedIn(session)) return "redirect:/login";
        dao.updateStatus(id, "PENDING");
        return "redirect:/";
    }

    @PostMapping("/delete")
    public String delete(@RequestParam("id") int id, HttpSession session) {
        if (isNotLoggedIn(session)) return "redirect:/login";
        dao.delete(id);
        return "redirect:/";
    }

    // =========================================================
    // IoT Sensor Endpoints (Called automatically by ESP32)
    // =========================================================

    // 1. Sensor triggers by Compartment Number: /api/sensor/taken?box=2
    @GetMapping("/api/sensor/taken")
    @ResponseBody
    public String sensorBoxTaken(@RequestParam("box") int box) {
        int updated = dao.markTakenByBox(box);
        if (updated > 0) {
            return "TAKEN: Slot " + box + " updated (" + updated + " schedule)";
        }
        return "NO_PENDING: Slot " + box + " has no pending dose";
    }

    // 2. Optional trigger by Schedule ID: /api/taken?id=1
    @GetMapping("/api/taken")
    @ResponseBody
    public String deviceTaken(@RequestParam("id") int id) {
        dao.updateStatus(id, "TAKEN");
        return "TAKEN";
    }

    // 3. Live state fingerprint polled every 2 seconds by home.jsp
    @GetMapping("/api/live-state")
    @ResponseBody
    public String liveState() {
        List<Reminder> list = dao.findAll();
        StringBuilder sb = new StringBuilder();
        for (Reminder r : list) {
            sb.append(r.getId()).append(":")
              .append(r.getStatus()).append(":")
              .append(r.getBox()).append("|");
        }
        return sb.toString();
    }
}