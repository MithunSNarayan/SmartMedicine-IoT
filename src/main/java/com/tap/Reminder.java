package com.tap;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDate;

@Entity
@Table(name = "reminder")
public class Reminder {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;

    private String medicine;
    private int box;
    private String remindTime;
    private String status = "PENDING";
    private String lastResetDate = LocalDate.now().toString();

    public Reminder() {
    }

    public Reminder(String medicine, int box, String remindTime) {
        this.medicine = medicine;
        this.box = box;
        this.remindTime = remindTime;
        this.status = "PENDING";
        this.lastResetDate = LocalDate.now().toString();
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getMedicine() { return medicine; }
    public void setMedicine(String medicine) { this.medicine = medicine; }

    public int getBox() { return box; }
    public void setBox(int box) { this.box = box; }

    public String getRemindTime() { return remindTime; }
    public void setRemindTime(String remindTime) { this.remindTime = remindTime; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getLastResetDate() { return lastResetDate; }
    public void setLastResetDate(String lastResetDate) { this.lastResetDate = lastResetDate; }
}