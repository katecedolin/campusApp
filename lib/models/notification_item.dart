import 'package:flutter/material.dart';

class NotificationItem {
  final String title;
  final String subtitle;
  final IconData icon;

  const NotificationItem(this.title, this.subtitle, this.icon);
}

const mockNotifications = <NotificationItem>[
  NotificationItem('MLC Class Visit (11/17)', 'Monday at 11:00 am', Icons.event),
  NotificationItem('Eco Club Meetup', 'Today • Arts Building', Icons.group),
  NotificationItem('Library Hours Update', 'Closes at 6:00 pm this week', Icons.schedule),
  NotificationItem('Career Fair', 'Wed 2–5 pm • Courtyard', Icons.work),
  NotificationItem('New Org Featured', 'Photography Society', Icons.photo_camera),
];
