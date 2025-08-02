
// File: lib/core/constants/app_icons.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AppIcons {
  // Navigation & General
  static const IconData home = FontAwesomeIcons.house;
  static const IconData search = FontAwesomeIcons.magnifyingGlass;
  static const IconData filter = FontAwesomeIcons.filter;
  static const IconData heart = FontAwesomeIcons.heart; // Regular heart (outline)
  static const IconData heartSolid = FontAwesomeIcons.solidHeart; // Solid heart (filled)
  static const IconData user = FontAwesomeIcons.user;
  static const IconData mapMarkedAlt = FontAwesomeIcons.mapLocationDot; // Changed to mapLocationDot for better fit
  static const IconData plus = FontAwesomeIcons.plus;
  static const IconData shareNodes = FontAwesomeIcons.shareNodes; // Universal share icon
  static const IconData phone = FontAwesomeIcons.phone; // Phone icon for contact

  // Property Features
  static const IconData bed = FontAwesomeIcons.bed;
  static const IconData bath = FontAwesomeIcons.bath;
  static const IconData locationDot = FontAwesomeIcons.locationDot; // For precise location
  static const IconData dollarSign = FontAwesomeIcons.dollarSign; // For price
  static const IconData squareFoot = FontAwesomeIcons.rulerCombined; // For area, or consider FontAwesomeIcons.expand or a custom icon. (Changed from FontAwesomeIcons.area which is not standard)

  // Cities / Locations
  static const IconData globe = FontAwesomeIcons.globe;
  static const IconData building = FontAwesomeIcons.building;
  static const IconData lightbulb = FontAwesomeIcons.lightbulb; // For "Noor City"
  static const IconData city = FontAwesomeIcons.city;
  static const IconData landmark = FontAwesomeIcons.landmark; // For "Capital" / major city
  static const IconData tree = FontAwesomeIcons.tree; // For "Rehab" (greenery)
  static const IconData umbrellaBeach = FontAwesomeIcons.umbrellaBeach; // For "North Coast"

  // Account Types
  static const IconData userShield = FontAwesomeIcons.userShield; // Admin
  static const IconData edit = FontAwesomeIcons.solidEdit; // Editor (Changed from FontAwesomeIcons.edit which is outline)

  // Social Icons (for share options)
  static const IconData whatsapp = FontAwesomeIcons.whatsapp;
  static const IconData facebookF = FontAwesomeIcons.facebookF;
  static const IconData twitter = FontAwesomeIcons.twitter;
  static const IconData linkedinIn = FontAwesomeIcons.linkedinIn;
  static const IconData link = FontAwesomeIcons.link; // For copy link
}