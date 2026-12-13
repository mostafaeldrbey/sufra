package com.sufra;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class DeliveryFeeCalculatorTest {

    @Test
    void orderOfExactlyThreeHundredPoundsDeliversForFree() {
        assertEquals(0L, DeliveryFeeCalculator.feePiastres(30_000L, 9));
    }
}
