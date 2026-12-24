# google_mobile_ads pulls in Room 2.2.5, whose own rule keeps the database class but not the
# constructor that Room calls by reflection. Without it a release build crashes as it opens.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
