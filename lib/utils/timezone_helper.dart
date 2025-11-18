import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class TimeZoneHelper {
  static Future<void> initialize() async {
    tz.initializeTimeZones();
    final String locationName = await tz.local.name;
    tz.setLocalLocation(tz.getLocation(locationName));
  }
}
