import 'package:flutter/material.dart';

class MockTime {
  static List<Map<String, dynamic>> apps = [
    {
      "name": "YouTube",
      "icon": Icons.ondemand_video,
      "limit": 30,
      "color": Colors.red,
    },
    {
      "name": "Google",
      "icon": Icons.language,
      "limit": 60,
      "color": Colors.blue,
    },
    {
      "name": "TikTok",
      "icon": Icons.video_library,
      "limit": 0,
      "color": Colors.purple,
    },
    {
      "name": "Juegos",
      "icon": Icons.videogame_asset,
      "limit": 45,
      "color": Colors.green,
    },
    {
      "name": "Instagram",
      "icon": Icons.photo_camera,
      "limit": 45,
      "color": Colors.orange,
    },
  ];
  static List<Map<String, dynamic>> websites = [
    {
      "name": "Google",
      "url": "google.com",
      "icon": Icons.search,
      "timeSpent": 25,
      "limit": 45,
      "color": Colors.blue,
      "favicon": "https://www.google.com/favicon.ico",
    },
    {
      "name": "YouTube",
      "url": "youtube.com",
      "icon": Icons.ondemand_video,
      "timeSpent": 35,
      "limit": 30,
      "color": Colors.red,
      "favicon": "https://www.youtube.com/favicon.ico",
    },
    {
      "name": "Wikipedia",
      "url": "wikipedia.org",
      "icon": Icons.menu_book,
      "timeSpent": 15,
      "limit": 60,
      "color": Colors.grey,
      "favicon": "https://www.wikipedia.org/favicon.ico",
    },
    {
      "name": "Instagram",
      "url": "instagram.com",
      "icon": Icons.photo_camera,
      "timeSpent": 40,
      "limit": 30,
      "color": Colors.purple,
      "favicon": "https://www.instagram.com/favicon.ico",
    },
    {
      "name": "TikTok",
      "url": "tiktok.com",
      "icon": Icons.video_library,
      "timeSpent": 55,
      "limit": 20,
      "color": Colors.black,
      "favicon": "https://www.tiktok.com/favicon.ico",
    },
  ];

  static List<Map<String, dynamic>> categories = [
    {
      "name": "Redes Sociales",
      "icon": Icons.people,
      "timeSpent": 95,
      "color": Colors.blue,
      "percentage": 0.6,
    },
    {
      "name": "Educación",
      "icon": Icons.school,
      "timeSpent": 45,
      "color": Colors.green,
      "percentage": 0.3,
    },
    {
      "name": "Entretenimiento",
      "icon": Icons.movie,
      "timeSpent": 120,
      "color": Colors.purple,
      "percentage": 0.8,
    },
    {
      "name": "Noticias",
      "icon": Icons.newspaper,
      "timeSpent": 30,
      "color": Colors.orange,
      "percentage": 0.2,
    },
  ];
}
