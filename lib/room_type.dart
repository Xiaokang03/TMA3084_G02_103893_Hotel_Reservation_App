import 'package:flutter/material.dart';

// Available room preferences
enum RoomPreference { single, double, family }

// Room information model
class RoomType {
  final RoomPreference preference;
  final String name;
  final IconData icon;
  final String description;

  bool isExpanded;

  RoomType({
    required this.preference,
    required this.name,
    required this.icon,
    required this.description,
    this.isExpanded = false,
  });
}

// Generate room list based on the selected preference
List<RoomType> buildRooms(RoomPreference preferred) {
  return [
    RoomType(
      preference: RoomPreference.single,
      name: 'Single Room',
      icon: Icons.single_bed,
      description: 'One guest, one single bed. RM 120 per night.',
      isExpanded: preferred == RoomPreference.single,
    ),
    RoomType(
      preference: RoomPreference.double,
      name: 'Double Room',
      icon: Icons.king_bed,
      description: 'Two guests, one double bed. RM 180 per night.',
      isExpanded: preferred == RoomPreference.double,
    ),
    RoomType(
      preference: RoomPreference.family,
      name: 'Family Room',
      icon: Icons.family_restroom,
      description: 'Four guests, two beds, living area. RM 260 per night.',
      isExpanded: preferred == RoomPreference.family,
    ),
  ];
}
