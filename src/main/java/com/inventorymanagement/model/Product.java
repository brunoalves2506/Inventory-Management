package com.inventorymanagement.model;

//Produto

public class Product {

    public enum InventoryStatus{
        AVALIABLE,
        ENDING,
        OUT_OF_STOCK
    }

    private int id;
    private String productName;
    private Type type;
    private String flavor;
    private int quantity = 0;
    private double buyPrice;
    private double cellPrice;
    private int limitInventoryQuantity = 2;
    private InventoryStatus status = InventoryStatus.OUT_OF_STOCK;

    //Construtor

    public Product(int id, String productName, Type type, String flavor, double buyPrice, double cellPrice) {
        this.id = id;
        this.productName = productName;
        this.type = type;
        this.flavor = flavor;
        this.buyPrice = buyPrice;
        this.cellPrice = cellPrice;
    }

    //Getters and setters

    public int getId() {
        return id;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public Type getType() {
        return type;
    }

    public String getFlavor() {
        return flavor;
    }

    public int getQuantity() {
        return quantity;
    }

    public double getBuyPrice() {
        return buyPrice;
    }

    public void setBuyPrice(double buyPrice) {
        this.buyPrice = buyPrice;
    }

    public double getCellPrice() {
        return cellPrice;
    }

    public void setCellPrice(double cellPrice) {
        this.cellPrice = cellPrice;
    }

    public int getLimitInventoryQuantity() {
        return limitInventoryQuantity;
    }

    public void setLimitInventoryQuantity(int limitInventoryQuantity) {
        this.limitInventoryQuantity = limitInventoryQuantity;
    }

    public InventoryStatus getStatus() {
        return status;
    }

    //Methods

    public double totalInventoryValue(){
        return quantity*buyPrice;
    }

    public void reduceInventory(int quantity){
        if (quantity == 0){
            throw new IllegalArgumentException("Quantity cannot be zero");
        }
        if (status == InventoryStatus.OUT_OF_STOCK){
            throw  new IllegalStateException("Quantity cannot be 0");
        }
        if (quantity > this.quantity){
            throw new IllegalArgumentException("Quantity cannot be greater than this quantity");
        }
        this.quantity -= quantity;
        System.out.println("retirado");
    }

    public void addToInventory(int quantity){
        if (quantity <= 0){
            throw new IllegalArgumentException("Quantity cannot be zero");
        }
        this.quantity += quantity;
        System.out.println("adicionado");
    }

}
