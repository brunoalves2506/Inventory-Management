package com.inventorymanagement.model;

public class User {

    private int id;
    private String username;
    private String password;

    public User(int id, String username, String password) {
        this.id = id;
        this.username = username;
        this.password = password;
    }

    public int getId() {
        return id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    //Methods

    public boolean authenticate(String username, String password) {
        if (username == null || password == null || username.isBlank() || password.isBlank()) {
            return false;
        }
        return this.username.equals(username) && this.password.equals(password);
    }

    public void alterPassword(String oldPassword, String newPassword) {
        if (oldPassword == null || newPassword == null || oldPassword.isBlank() || newPassword.isBlank()) {
            throw new IllegalArgumentException("Passwords cannot be null or empty");
        }
        if (!oldPassword.equals(this.password)) {
            throw new IllegalArgumentException("Passwords do not match");
        }
        this.password = newPassword;
    }

}
