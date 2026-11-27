package com.tap;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.Transaction;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

@Repository
public class UserDao {

    @Autowired
    private SessionFactory factory;

    // Check if username already exists
    public boolean usernameExists(String username) {
        try (Session session = factory.openSession()) {
            Long count = session.createQuery(
                    "select count(u) from User u where lower(u.username) = :uname", Long.class)
                    .setParameter("uname", username.trim().toLowerCase())
                    .uniqueResult();
            return count != null && count > 0;
        }
    }

    // Register new user
    public void saveUser(User user) {
        try (Session session = factory.openSession()) {
            Transaction tx = session.beginTransaction();
            session.persist(user);
            tx.commit();
        }
    }

    // Validate login credentials (returns User if valid, null if invalid)
    public User validateUser(String username, String password) {
        try (Session session = factory.openSession()) {
            return session.createQuery(
                    "from User u where u.username = :uname and u.password = :pass", User.class)
                    .setParameter("uname", username.trim())
                    .setParameter("pass", password)
                    .uniqueResult();
        }
    }
}