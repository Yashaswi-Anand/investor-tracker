# Picked up by Flutter's Gradle plugin for release builds.

# WorkManager, which the ad SDK brings in, creates its Room database by
# reflection when the app starts. R8 keeps the class but not the constructor,
# and the app then stops before its first frame. Release builds only: no
# debug run or widget test shows it.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
