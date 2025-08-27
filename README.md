# Loomie 🦉

A beautiful task management app built with Flutter, featuring a friendly owl mascot to guide you through your daily tasks.

## Features

✨ **Beautiful Design**
- Pastel color scheme (Primary: #7C83FD, Secondary: #96BAFF)
- Clean typography using Poppins and Inter fonts
- Rounded corners (16px radius) throughout the app
- Dark mode support

🦉 **Mascot Integration**
- Loomie the owl appears throughout the app with different moods
- Dynamic greetings based on time of day
- Friendly onboarding experience

📱 **Core Functionality**
- Onboarding with wake-up time selection
- User authentication (login/signup)
- Task management with categories
- Calendar view with task integration
- Settings with customizable preferences

## Screens Implemented

1. **Onboarding Screen** - Welcome with mascot and time picker
2. **Login/Signup Screen** - Authentication with form validation
3. **Dashboard** - Daily tasks with greeting and mascot
4. **Add Task Screen** - Create tasks with categories and dates
5. **Calendar Screen** - Monthly view with task indicators
6. **Wake-up Screen** - Morning motivation screen
7. **Settings Screen** - App preferences and logout

## Project Structure

```
lib/
├── main.dart                 # App entry point with theme and routing
├── screens/                  # All app screens
│   ├── onboarding_screen.dart
│   ├── login_screen.dart
│   ├── dashboard_screen.dart
│   ├── add_task_screen.dart
│   ├── calendar_screen.dart
│   ├── wake_up_screen.dart
│   └── settings_screen.dart
└── widgets/                  # Reusable components
    ├── mascot_widget.dart    # Owl mascot with different moods
    ├── primary_button.dart   # Consistent button styling
    └── task_row_widget.dart  # Task list item with actions
```

## Dependencies

- `google_fonts` - Typography (Poppins & Inter)
- `table_calendar` - Calendar functionality
- `shared_preferences` - Local storage for settings

## Getting Started

1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Run `flutter run` to start the app

## Design System

**Colors:**
- Primary: #7C83FD (Pastel blue)
- Secondary: #96BAFF (Soft lavender)
- Background: White/Black (theme dependent)

**Typography:**
- Headlines: Poppins (Bold/Semi-bold)
- Body text: Inter (Regular)

**Components:**
- All cards and buttons use 16px border radius
- Consistent padding and spacing
- Material 3 design principles
