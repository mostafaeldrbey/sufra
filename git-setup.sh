#!/usr/bin/env bash
# Sufra Issue #1 - one-click git setup. Run inside a NEW EMPTY folder:
#   REMOTE_URL=git@github.com:<you>/sufra.git bash git-setup.sh
# Without REMOTE_URL everything is created locally and the push steps are skipped.
set -euo pipefail

REMOTE_URL="${REMOTE_URL:-}"

git init -b main
git config user.name >/dev/null 2>&1 || git config user.name "Mostafa Nader"
git config user.email >/dev/null 2>&1 || git config user.email "mostafa.nader@users.noreply.local"
if [ -n "$REMOTE_URL" ]; then git remote add origin "$REMOTE_URL"; fi

# ---------- main: the OLD code, with the bug (> instead of >=) ----------
cat > pom.xml <<'POM_EOF'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <groupId>com.sufra</groupId>
    <artifactId>sufra</artifactId>
    <version>1.0.0-SNAPSHOT</version>
    <packaging>jar</packaging>

    <properties>
        <maven.compiler.release>17</maven.compiler.release>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>5.10.2</version>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-surefire-plugin</artifactId>
                <version>3.2.5</version>
            </plugin>
        </plugins>
    </build>
</project>
POM_EOF
cat > .gitignore <<'GITIGNORE_EOF'
target/
.idea/
out/
*.iml
.DS_Store
GITIGNORE_EOF
mkdir -p "src/main/java/com/sufra"
cat > src/main/java/com/sufra/DeliveryFeeCalculator.java <<'MAIN_EOF'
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
        if (subtotalPiastres > FREE_DELIVERY_FROM_PIASTRES) {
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
MAIN_EOF
git add -A
git commit -m "Add DeliveryFeeCalculator (free delivery above EGP 300.00)"
if [ -n "$REMOTE_URL" ]; then git push -u origin main; else echo "(no REMOTE_URL: skipped push of main)"; fi

# ---------- feature branch, commit 1: the failing test (RED) ----------
git checkout -b feature/mostafa-nader-tests
mkdir -p "src/test/java/com/sufra"
cat > src/test/java/com/sufra/DeliveryFeeCalculatorTest.java <<'TEST1_EOF'
package com.sufra;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class DeliveryFeeCalculatorTest {

    @Test
    void orderOfExactlyThreeHundredPoundsDeliversForFree() {
        assertEquals(0L, DeliveryFeeCalculator.feePiastres(30_000L, 9));
    }
}
TEST1_EOF
git add -A
git commit -m "Add failing test reproducing issue #1"

# ---------- commit 2: the fix (GREEN) + the other tests ----------
mkdir -p "src/main/java/com/sufra"
cat > src/main/java/com/sufra/DeliveryFeeCalculator.java <<'MAIN_EOF'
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
MAIN_EOF
mkdir -p "src/test/java/com/sufra"
cat > src/test/java/com/sufra/DeliveryFeeCalculatorTest.java <<'TEST2_EOF'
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
TEST2_EOF
git add -A
git commit -m "Fix #1: apply free delivery at exact EGP 300.00 threshold"
if [ -n "$REMOTE_URL" ]; then git push -u origin feature/mostafa-nader-tests; else echo "(no REMOTE_URL: skipped push of feature branch)"; fi

git log --oneline --all --graph
