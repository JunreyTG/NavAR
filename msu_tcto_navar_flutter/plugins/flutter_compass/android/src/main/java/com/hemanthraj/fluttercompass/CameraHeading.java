package com.hemanthraj.fluttercompass;

/** Geographic heading of the rear camera (-device Z), independent of screen rotation. */
public final class CameraHeading {
    private CameraHeading() {}
    public static double fromRotation(float[] rotation, double declination) {
        double east = -rotation[2];
        double north = -rotation[5];
        // Looking straight down/up has no stable horizontal viewing direction.
        if (Math.hypot(east, north) < .15) return Double.NaN;
        return (Math.toDegrees(Math.atan2(east, north)) + declination + 360) % 360;
    }
}
