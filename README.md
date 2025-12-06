# EdGenie - Cambridge Exam Practice & Study Companion

A complete Flutter mobile application for Cambridge O-Level and A-Level students to practice past papers, take quizzes, and track their progress with real-time analytics.

## 🎯 Features

- ✅ **Authentic Past Papers**: Practice questions from real Cambridge past papers
- ✅ **Real-time Progress Tracking**: Monitor your performance with live analytics
- ✅ **Subject & Topic Organization**: Organized by Cambridge subjects and topics
- ✅ **Smart Quiz Generation**: Customizable quizzes with difficulty levels
- ✅ **Streak System**: Build daily streaks to stay motivated
- ✅ **Beautiful UI**: Modern, intuitive interface with smooth animations
- ✅ **Offline Support**: Local caching with Hive for faster performance
- ✅ **Secure Authentication**: Email/password authentication via Supabase

## 🛠️ Tech Stack

- **Frontend**: Flutter (Dart)
- **State Management**: BLoC Pattern
- **Backend**: Supabase (PostgreSQL + Real-time)
- **Local Storage**: Hive
- **Architecture**: Clean Architecture with BLoC
- **Navigation**: GoRouter
- **Charts**: FL Chart

## 📋 Prerequisites

Before you begin, ensure you have:

- Flutter SDK 3.10.1 or higher
- Dart 3.10.1 or higher
- Android Studio / VS Code with Flutter extensions
- A Supabase account (free tier works)

## 🚀 Getting Started

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd edgenie_app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Set Up Supabase

1. Go to [supabase.com](https://supabase.com) and create a new project
2. Once your project is ready, go to **Project Settings > API**
3. Copy your **Project URL** and **anon public key**
4. Open `lib/core/config/supabase_config.dart`
5. Replace the placeholders:

```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

### 4. Set Up Database

1. Go to your Supabase project's **SQL Editor**
2. Open `supabase_schema.sql` from the project root
3. Copy and paste the entire SQL script
4. Click **Run** to create all tables and policies

### 5. Add Sample Data

1. In the Supabase **SQL Editor**
2. Open `seed_data.sql` from the project root
3. Copy and paste the SQL script
4. Click **Run** to populate the database with sample questions

## 📱 Running the App

### Run on Android Emulator/Device

```bash
# Make sure an Android emulator is running or device is connected
flutter run
```

### Build APK for Testing

```bash
# Build debug APK
flutter build apk --debug

# Build release APK
flutter build apk --release
```

The APK will be located at:
```
build/app/outputs/flutter-apk/app-release.apk
```

### Install APK on Phone

1. Transfer the APK file to your phone
2. Enable "Install from Unknown Sources" in your phone settings
3. Tap the APK file to install
4. Open EdGenie and start practicing!

## 📂 Project Structure

```
lib/
├── core/
│   ├── config/          # App configuration (Supabase, etc.)
│   ├── constants/       # App constants
│   ├── theme/          # App theme and styling
│   └── utils/          # Utility functions
├── data/
│   ├── models/         # Data models
│   ├── repositories/   # Data repositories
│   └── datasources/    # Remote/Local data sources
├── blocs/
│   ├── auth/           # Authentication BLoC
│   ├── quiz/           # Quiz BLoC
│   ├── progress/       # Progress tracking BLoC
│   └── subject/        # Subject management BLoC
├── presentation/
│   ├── splash/         # Splash screen
│   ├── onboarding/     # Onboarding screens
│   ├── auth/           # Login/Signup screens
│   ├── dashboard/      # Main dashboard
│   ├── subjects/       # Subject selection
│   ├── quiz/           # Quiz interface
│   ├── results/        # Quiz results
│   ├── progress/       # Progress analytics
│   └── profile/        # User profile
├── app.dart           # App widget with routing
└── main.dart          # Entry point
```

## 🎨 Key Features Explained

### 1. Authentication
- Email/password authentication
- Auto profile creation on signup
- Secure session management

### 2. Quiz System
- Generate quizzes from any topic
- Select number of questions (5-50)
- Filter by difficulty (Easy, Medium, Hard)
- Real-time answer submission
- Timed quizzes with progress tracking

### 3. Progress Tracking
- Real-time accuracy calculation
- Subject-wise progress breakdown
- Visual charts and graphs
- Historical quiz attempts

### 4. Streak System
- Daily streak tracking
- Motivational badges
- Points system

## 🔧 Configuration

### Change App Name

Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<application android:label="Your App Name">
```

### Change Package Name

Edit `android/app/build.gradle.kts`:
```kotlin
defaultConfig {
    applicationId = "com.yourcompany.yourapp"
}
```

### Change App Icon

Replace icons in:
- `android/app/src/main/res/mipmap-*/ic_launcher.png`

Or use [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) package.

## 📊 Database Schema

The app uses the following main tables:

- `profiles` - User profiles
- `subjects` - Cambridge subjects
- `topics` - Topics within subjects
- `questions` - Question bank
- `quizzes` - Generated quizzes
- `quiz_attempts` - User quiz attempts (real-time)
- `user_progress` - Progress tracking (real-time)
- `daily_streaks` - Streak tracking
- `badges` - Achievement badges
- `user_badges` - Earned badges

## 🔐 Security

- Row Level Security (RLS) enabled on all tables
- Users can only access their own data
- Public read access for questions and subjects
- Secure authentication via Supabase Auth

## 📝 Adding More Questions

To add more Cambridge questions:

1. Go to Supabase **Table Editor**
2. Select the `questions` table
3. Click **Insert row**
4. Fill in the fields:
   - `topic_id`: Select the topic
   - `question_text`: The question
   - `question_type`: MCQ or SHORT_ANSWER
   - `options`: JSON array like `["Option 1", "Option 2", "Option 3", "Option 4"]`
   - `correct_answer`: The correct option
   - `explanation`: Explanation of the answer
   - `difficulty`: Easy, Medium, or Hard
   - `paper_source`: e.g., "May/June 2023 - Paper 2 Q5"
   - `marks`: Number of marks

Or bulk insert via SQL:

```sql
INSERT INTO questions (topic_id, question_text, question_type, options, correct_answer, explanation, difficulty, paper_source, marks) VALUES
('<topic-uuid>', 'Your question here?', 'MCQ', 
 '["Option A", "Option B", "Option C", "Option D"]'::jsonb, 
 'Option A', 
 'Explanation here', 
 'Medium', 'May/June 2024 - Paper 2 Q1', 2);
```

## 🐛 Troubleshooting

### Common Issues

**1. Supabase Connection Error**
- Verify your URL and anon key in `supabase_config.dart`
- Check internet connection
- Ensure RLS policies are set up correctly

**2. Build Errors**
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter build apk
```

**3. Questions Not Showing**
- Check if seed data was inserted successfully
- Verify the subject and topic IDs match

**4. Real-time Not Working**
- Ensure real-time is enabled in Supabase
- Check the publication settings for tables

## 📈 Performance Optimization

The app includes:
- Local caching with Hive
- Lazy loading of questions
- Optimized database queries with indexes
- Image caching
- Efficient state management with BLoC

## 🤝 Contributing

This is a student project for SMD course. If you'd like to add features:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is for educational purposes as part of SMD coursework.

## 👥 Team

- **Firzouq Azam** - 22K-5129
- **Mah e Seema** - 22K-5054

## 📞 Support

For issues or questions:
- Check the troubleshooting section
- Review Supabase documentation
- Check Flutter documentation

## 🎓 Acknowledgments

- Cambridge Assessment International Education for past papers
- Flutter team for the amazing framework
- Supabase for the backend platform
- All open-source contributors

---

**Made with ❤️ for Cambridge students**
