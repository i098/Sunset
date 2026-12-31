# Architecture

[AppKit](../main.swift) hosts a [SwiftUI panel](../Panel.swift) in a menu bar popover. [Configurations](../Configurations.swift) store named snapshots in local preferences and use ServiceManagement for the login item.

[Lighting](../Lighting.swift) checks aggregate key and modifier counters. It observes mouse button events outside Sunset only in click modes. [Trackpad support](../Trackpad.c) tracks contact timing without storing coordinates. The app does not send activity data to a server.

[Blood](../src/sunset.blood) computes the scheduled target, accelerated travel and default curve shape. [Swift](../Curve.swift) interpolates custom points with bounded cubic segments. The controller writes brightness through [CoreBrightness](../Bridge.h), temporarily suspends system dimming and restores the saved state on pause, sleep or normal quit. After a crash, check the keyboard brightness and automatic lighting settings in System Settings.
