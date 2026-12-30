# With this call, the game draws up to the edges of the screen. Google Play seems
# to look for it in the finished file, and warned when it wasn't there. Without
# these rules, R8 copies what the call does into MainActivity, and it is gone.
-keep class androidx.activity.EdgeToEdge {
    public static void enable*(...);
}
-keepnames class androidx.activity.ComponentActivity
-keepnames class androidx.activity.SystemBarStyle
