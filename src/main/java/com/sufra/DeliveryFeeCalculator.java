package com.sufra;

/**
 * Delivery fee for a Sufra order. Money is always a long number of piastres
 * (EGP 1 = 100 piastres): no double anywhere.
 */
public final class DeliveryFeeCalculator {

    /** Orders of EGP 300.00 or more deliver for free. */
    public static final long FREE_DELIVERY_FROM_PIASTRES = 30_000L;

    private DeliveryFeeCalculator() {
    }

    /**
     * @param subtotalPiastres order subtotal in piastres, must be positive
     * @param distanceKm       distance to the customer in km, must be 0 or more
     * @return the delivery fee in piastres, 0 when the order qualifies for free delivery
     */
    public static long feePiastres(long subtotalPiastres, int distanceKm) {
        if (subtotalPiastres <= 0) {
            throw new IllegalArgumentException("Subtotal must be positive: " + subtotalPiastres);
        }
        if (distanceKm < 0) {
            throw new IllegalArgumentException("Distance must be 0 or more: " + distanceKm);
        }
        if (subtotalPiastres >= FREE_DELIVERY_FROM_PIASTRES) {
            return 0L;
        }
        return distanceFee(distanceKm);
    }

    /** Up to 3 km: EGP 15.00. 4 to 6 km: EGP 25.00. 7 km or more: EGP 40.00. */
    private static long distanceFee(int distanceKm) {
        if (distanceKm <= 3) {
            return 1_500L;
        }
        if (distanceKm <= 6) {
            return 2_500L;
        }
        return 4_000L;
    }
}
