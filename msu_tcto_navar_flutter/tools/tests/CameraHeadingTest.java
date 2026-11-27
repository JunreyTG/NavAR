package com.hemanthraj.fluttercompass;
public final class CameraHeadingTest {
    private static void expect(double actual,double expected) {
        if(Math.abs(actual-expected)>.0001) throw new AssertionError(actual+" != "+expected);
    }
    public static void main(String[] args) {
        float[] north={1,0,0,0,0,-1,0,1,0};
        expect(CameraHeading.fromRotation(north,0),0);
        expect(CameraHeading.fromRotation(new float[]{0,0,-1,-1,0,0,0,1,0},0),90);
        expect(CameraHeading.fromRotation(new float[]{-1,0,0,0,0,1,0,1,0},0),180);
        expect(CameraHeading.fromRotation(new float[]{0,0,1,1,0,0,0,1,0},0),270);
        expect(CameraHeading.fromRotation(new float[]{0,-1,0,0,0,-1,1,0,0},0),0);
        expect(CameraHeading.fromRotation(new float[]{1,0,0,0,.5f,-.8660254f,0,.8660254f,.5f},0),0);
        expect(CameraHeading.fromRotation(north,-5),355);
        if(!Double.isNaN(CameraHeading.fromRotation(new float[]{1,0,0,0,1,0,0,0,1},0))) throw new AssertionError("Vertical camera axis must be invalid");
        for(int degrees=0;degrees<=720;degrees++) {
            double angle=Math.toRadians(degrees);
            float[] r={(float)Math.cos(angle),0,(float)-Math.sin(angle),(float)-Math.sin(angle),0,(float)-Math.cos(angle),0,1,0};
            double error=((CameraHeading.fromRotation(r,0)-(degrees%360)+540)%360)-180;
            if(Math.abs(error)>.0001) throw new AssertionError("Rotation mismatch at "+degrees);
        }
        System.out.println("Camera heading checks passed: cardinal directions, tilt, landscape roll, declination and two complete turns.");
    }
}
