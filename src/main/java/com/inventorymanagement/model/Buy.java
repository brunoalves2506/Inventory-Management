package com.inventorymanagement.model;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

//Compra

public class Buy {

    private final int id;
    private List<BuyItem> buyItens = new ArrayList<>();
    private LocalDate date;

    //Constructor

    public Buy(int id) {
        this.id = id;
        this.date = LocalDate.now();
    }

    //Getters and setters

    public int getId() {
        return id;
    }

    public LocalDate getDate() {
        return date;
    }

    //Methods

    public double calculateTotal() {
        if (buyItens.isEmpty()) {
            throw new IllegalStateException("The list is empty");
        }
        double total = 0;
        for (BuyItem item : buyItens) {
            total = total + item.subtotal();
        }
        return total;
    }

}
