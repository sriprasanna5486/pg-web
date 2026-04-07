package com.pgmanagement.model;

public class Room {

    private int id;
    private String roomNumber;
    private String roomType;
    private int capacity;
    private int occupied;
    private double rent;
    private boolean isAc;

    // Constructor
    public Room() {}

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getRoomNumber() { return roomNumber; }
    public void setRoomNumber(String roomNumber) { this.roomNumber = roomNumber; }

    public String getRoomType() { return roomType; }
    public void setRoomType(String roomType) { this.roomType = roomType; }

    public int getCapacity() { return capacity; }
    public void setCapacity(int capacity) { this.capacity = capacity; }

    public int getOccupied() { return occupied; }
    public void setOccupied(int occupied) { this.occupied = occupied; }

    public double getRent() { return rent; }
    public void setRent(double rent) { this.rent = rent; }

    public boolean isAc() { return isAc; }
    public void setAc(boolean ac) { isAc = ac; }

    // Check if room has space
    public boolean isAvailable() { return occupied < capacity; }

    @Override
    public String toString() {
        return "Room " + roomNumber + " (" + roomType + ") - ₹" + rent;
    }
}