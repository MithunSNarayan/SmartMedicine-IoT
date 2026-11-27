package com.tap;

import java.time.LocalDate;
import java.util.List;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.Transaction;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

@Repository
public class ReminderDao {

    @Autowired
    private SessionFactory factory;

    // Automatically resets all schedules to PENDING when a new day starts
    private void resetIfNewDay(Session session) {
        String today = LocalDate.now().toString();
        List<Reminder> all = session.createQuery("from Reminder", Reminder.class).list();
        for (Reminder r : all) {
            if (r.getLastResetDate() == null || !today.equals(r.getLastResetDate())) {
                r.setStatus("PENDING");
                r.setLastResetDate(today);
            }
        }
    }

    public void save(Reminder reminder) {
        try (Session session = factory.openSession()) {
            Transaction tx = session.beginTransaction();
            reminder.setLastResetDate(LocalDate.now().toString());
            session.persist(reminder);
            tx.commit();
        }
    }

    public List<Reminder> findAll() {
        try (Session session = factory.openSession()) {
            Transaction tx = session.beginTransaction();
            resetIfNewDay(session);
            tx.commit();
            return session.createQuery("from Reminder order by remindTime", Reminder.class).list();
        }
    }

    public Reminder findById(int id) {
        try (Session session = factory.openSession()) {
            return session.get(Reminder.class, id);
        }
    }

    public void update(Reminder reminder) {
        try (Session session = factory.openSession()) {
            Transaction tx = session.beginTransaction();
            reminder.setLastResetDate(LocalDate.now().toString());
            session.merge(reminder);
            tx.commit();
        }
    }

    public void updateStatus(int id, String status) {
        try (Session session = factory.openSession()) {
            Transaction tx = session.beginTransaction();
            resetIfNewDay(session);
            Reminder reminder = session.get(Reminder.class, id);
            if (reminder != null) {
                reminder.setStatus(status);
                reminder.setLastResetDate(LocalDate.now().toString());
            }
            tx.commit();
        }
    }

    // Triggered automatically by physical compartment sensor (Slot 1 - 4)
    public int markTakenByBox(int box) {
        try (Session session = factory.openSession()) {
            Transaction tx = session.beginTransaction();
            resetIfNewDay(session);

            String today = LocalDate.now().toString();
            List<Reminder> list = session.createQuery(
                    "from Reminder where box = :box and status != 'TAKEN'", Reminder.class)
                    .setParameter("box", box)
                    .list();

            for (Reminder r : list) {
                r.setStatus("TAKEN");
                r.setLastResetDate(today);
            }
            tx.commit();
            return list.size();
        }
    }

    public void delete(int id) {
        try (Session session = factory.openSession()) {
            Transaction tx = session.beginTransaction();
            Reminder reminder = session.get(Reminder.class, id);
            if (reminder != null) {
                session.remove(reminder);
            }
            tx.commit();
        }
    }
}