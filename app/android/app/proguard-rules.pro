# With this call, the game draws up to the edges of the screen. Google Play
# looks for it in the finished file and warns when it isn't there. Without this
# rule, R8 copies what the call does into MainActivity, and the call is gone.
-keep class androidx.activity.EdgeToEdge {
    public static void enable(...);
}
