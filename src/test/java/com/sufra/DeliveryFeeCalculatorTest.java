package com.sufra;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class DeliveryFeeCalculatorTest {

    @Test
    void orderOfExactlyThreeHundredPoundsDeliversForFree() {
        assertEquals(0L, DeliveryFeeCalculator.feePiastres(30_000L, 9));
    }

    /** Boundary value analysis around EGP 300.00, at 9 km (fee EGP 40.00 below the limit). */
    @ParameterizedTest(name = "subtotal {0} piastres at 9 km pays {1}")
    @CsvSource({"29999, 4000", "30000, 0", "30001, 0"})
    void freeDeliveryBoundary(long subtotal, long expectedFee) {
        assertEquals(expectedFee, DeliveryFeeCalculator.feePiastres(subtotal, 9));
    }

    @ParameterizedTest(name = "{0} km under the limit pays {1}")
    @CsvSource({"3, 1500", "6, 2500", "9, 4000"})
    void feeGrowsWithDistanceBelowTheFreeLimit(int km, long expectedFee) {
        assertEquals(expectedFee, DeliveryFeeCalculator.feePiastres(10_000L, km));
    }

    @Test
    void zeroSubtotalIsRejectedWithClearMessage() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class,
                () -> DeliveryFeeCalculator.feePiastres(0L, 5));
        assertEquals("Subtotal must be positive: 0", e.getMessage());
    }

    @Test
    void negativeSubtotalIsRejectedWithClearMessage() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class,
                () -> DeliveryFeeCalculator.feePiastres(-100L, 5));
        assertEquals("Subtotal must be positive: -100", e.getMessage());
    }

    @Test
    void negativeDistanceIsRejectedWithClearMessage() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class,
                () -> DeliveryFeeCalculator.feePiastres(10_000L, -1));
        assertEquals("Distance must be 0 or more: -1", e.getMessage());
    }
}
