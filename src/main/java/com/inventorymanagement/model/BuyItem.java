package com.inventorymanagement.model;

public class BuyItem {

    private final int id;
    private Product product;
    private int quantity;

    public BuyItem(int id, Product product, int quantity) {
        this.id = id;
        if (product == null) {
            throw new IllegalArgumentException("product cannot be null");
        }
        if (quantity <= 0) {
            throw new IllegalArgumentException("quantity cannot be zero or negative");
        }
        this.product = product;
        this.quantity = quantity;
    }

    public int getId() {
        return id;
    }

    public Product getProduct() {
        return product;
    }

    public int getQuantity() {
        return quantity;
    }

    public double subtotal() {
        return product.getBuyPrice() * quantity;
    }

}
