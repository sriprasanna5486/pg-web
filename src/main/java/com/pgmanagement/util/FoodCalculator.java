package com.pgmanagement.util;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.temporal.ChronoUnit;

public class FoodCalculator {

    // Food prices per meal
    public static final double BREAKFAST = 40.0;  // Morning
    public static final double LUNCH     = 60.0;  // Afternoon
    public static final double DINNER    = 65.0;  // Night
    public static final double DAILY     = 165.0; // Total per day

    // Meal end times
    private static final LocalTime BREAKFAST_END = LocalTime.of(10, 0); // 10:00 AM
    private static final LocalTime LUNCH_END     = LocalTime.of(14, 0); // 2:00 PM
    private static final LocalTime DINNER_END    = LocalTime.of(22, 0); // 10:00 PM

    
    public static double getMealsAfterTime(LocalTime time) {
        double total = 0;

        if (time.isBefore(BREAKFAST_END)) {
            total += BREAKFAST; // Breakfast counted
        }
        if (time.isBefore(LUNCH_END)) {
            total += LUNCH;     // Lunch counted
        }
        if (time.isBefore(DINNER_END)) {
            total += DINNER;    // Dinner counted
        }

        return total;
    }

    
    public static double getMealsBeforeTime(LocalTime time) {
        double total = 0;

        if (time.isAfter(BREAKFAST_END)) {
            total += BREAKFAST; // Had breakfast
        }
        if (time.isAfter(LUNCH_END)) {
            total += LUNCH;     // Had lunch
        }
        if (time.isAfter(DINNER_END)) {
            total += DINNER;    // Had dinner
        }

        return total;
    }

   
    public static double calculateMonthlyFood(LocalDate start, LocalDate end) {
        long days = ChronoUnit.DAYS.between(start, end) + 1;
        return days * DAILY;
    }

   
    public static double calculateCheckinFood(LocalDate checkinDate,
                                               LocalTime checkinTime,
                                               LocalDate monthEnd) {
        double total = 0;
        LocalDate day = checkinDate;

        while (!day.isAfter(monthEnd)) {
            if (day.equals(checkinDate)) {
                // First day - count meals after check-in time
                total += getMealsAfterTime(checkinTime);
            } else {
                // Full day
                total += DAILY;
            }
            day = day.plusDays(1);
        }

        return total;
    }

   
    public static double calculateCheckoutDeduction(LocalDate checkoutDate,
                                                     LocalTime checkoutTime,
                                                     LocalDate monthEnd) {
        double deduction = 0;
        LocalDate day = checkoutDate;

        while (!day.isAfter(monthEnd)) {
            if (day.equals(checkoutDate)) {
                // Checkout day - deduct meals after checkout time
                deduction += getMealsAfterTime(checkoutTime);
            } else {
                // Full days after checkout - deduct all meals
                deduction += DAILY;
            }
            day = day.plusDays(1);
        }

        return deduction;
    }

   
    public static String formatCurrency(double amount) {
        return String.format("₹%.2f", amount);
    }
}
