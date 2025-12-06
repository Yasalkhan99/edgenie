# EdGenie - Quick Setup Guide

## 🚀 5-Minute Setup

Follow these steps to get EdGenie running on your phone:

### Step 1: Install Flutter Dependencies

```bash
cd C:\Users\User\Documents\edgenie_app
C:\src\flutter_windows_3.38.3-stable\flutter\bin\flutter.bat pub get
```

### Step 2: Create Supabase Project

1. Go to https://supabase.com/dashboard
2. Click **New Project**
3. Fill in details:
   - Name: `edgenie`
   - Database Password: (choose a strong password)
   - Region: (select closest to you)
4. Wait 2-3 minutes for project to be created

### Step 3: Get Supabase Credentials

1. In your Supabase dashboard, go to **Settings** (gear icon)
2. Click **API** in the left sidebar
3. Copy:
   - **Project URL** (looks like: `https://xxxxxxxxxxxxx.supabase.co`)
   - **anon public** key (long string under "Project API keys")

### Step 4: Configure App

1. Open `lib\core\config\supabase_config.dart` in a text editor
2. Replace:
```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

With your actual credentials:
```dart
static const String supabaseUrl = 'https://xxxxxxxxxxxxx.supabase.co';
static const String supabaseAnonKey = 'your-actual-anon-key-here';
```

3. Save the file

### Step 5: Set Up Database

1. In Supabase dashboard, go to **SQL Editor** (database icon)
2. Click **New Query**
3. Open `supabase_schema.sql` file from your project
4. Copy ALL the content
5. Paste into Supabase SQL Editor
6. Click **Run** (play button)
7. Wait for "Success" message

### Step 6: Add Sample Questions

1. Still in **SQL Editor**, click **New Query** again
2. Open `seed_data.sql` file from your project
3. Copy ALL the content
4. Paste into Supabase SQL Editor
5. Click **Run**
6. Wait for "Success" message

Now your database has sample Math, Physics questions!

### Step 7: Build APK

```bash
cd C:\Users\User\Documents\edgenie_app
C:\src\flutter_windows_3.38.3-stable\flutter\bin\flutter.bat build apk --release
```

This will take 5-10 minutes. The APK will be created at:
```
C:\Users\User\Documents\edgenie_app\build\app\outputs\flutter-apk\app-release.apk
```

### Step 8: Install on Phone

**Method 1: Direct Transfer**
1. Connect your phone to PC via USB
2. Copy `app-release.apk` to your phone
3. On your phone, go to **Settings > Security**
4. Enable **Install from Unknown Sources**
5. Open the APK file and tap **Install**

**Method 2: Using ADB**
```bash
# Connect phone with USB debugging enabled
adb install build\app\outputs\flutter-apk\app-release.apk
```

### Step 9: First Time Use

1. Open **EdGenie** app
2. Go through onboarding screens
3. Click **Sign Up**
4. Enter:
   - Full Name
   - Email
   - Password (min 6 characters)
5. Click **Sign Up**
6. Login with your credentials
7. Select **O-Level** or **A-Level**
8. Choose a subject (e.g., Mathematics)
9. Choose a topic (e.g., Algebra)
10. Set quiz preferences:
    - Number of questions: 10
    - Difficulty: All
11. Click **Start Quiz**
12. Answer questions and complete quiz
13. View your results and track progress!

## ✅ Verification Checklist

- [ ] Flutter dependencies installed
- [ ] Supabase project created
- [ ] Credentials added to `supabase_config.dart`
- [ ] Database schema executed successfully
- [ ] Seed data added successfully
- [ ] APK built without errors
- [ ] APK installed on phone
- [ ] Can sign up and login
- [ ] Can select subjects and topics
- [ ] Can take a quiz
- [ ] Can see results and progress

## 🐛 Common Issues

### Issue: "Connection Failed" when signing up
**Solution**: 
- Check internet connection
- Verify Supabase URL and anon key are correct
- Make sure there are no extra spaces in credentials

### Issue: No subjects showing
**Solution**:
- Go to Supabase **Table Editor**
- Open `subjects` table
- Verify data is present
- Check if seed data was executed successfully

### Issue: APK build fails
**Solution**:
```bash
flutter clean
flutter pub get
flutter build apk --release
```

### Issue: App crashes on startup
**Solution**:
- Check if you added Supabase credentials
- Verify credentials are correct
- Check phone has Android 5.0 (API 21) or higher

## 📸 Testing the App

### Test Scenarios:

1. **Authentication**
   - Sign up with new email
   - Logout
   - Login again
   - Verify profile shows your name

2. **Quiz Flow**
   - Select O-Level > Mathematics > Algebra
   - Generate 5-question quiz
   - Answer all questions
   - Check results screen
   - Verify score is calculated correctly

3. **Progress Tracking**
   - Complete a quiz
   - Go to Dashboard
   - Check if statistics updated
   - Go to Progress screen
   - Verify accuracy is showing

4. **Real-time Updates**
   - Start a quiz
   - Observe score updating as you answer
   - Check if progress updates immediately

## 🎓 Adding More Questions

To add your own Cambridge questions:

### Via Supabase Dashboard:
1. Go to **Table Editor**
2. Select `questions` table
3. Click **Insert row**
4. Fill in:
   - Select `topic_id` from dropdown
   - Enter `question_text`
   - Select `MCQ` for `question_type`
   - Add `options` as JSON: `["Option A", "Option B", "Option C", "Option D"]`
   - Enter `correct_answer` (must match one option exactly)
   - Add `explanation`
   - Select `difficulty`
   - Enter `paper_source`
   - Set `marks`
5. Click **Save**

### Bulk Insert via SQL:
```sql
INSERT INTO questions (topic_id, question_text, question_type, options, correct_answer, explanation, difficulty, paper_source, marks) 
VALUES
((SELECT id FROM topics WHERE name = 'Algebra' LIMIT 1),
 'What is 2 + 2?',
 'MCQ',
 '["2", "3", "4", "5"]'::jsonb,
 '4',
 'Simple addition: 2 + 2 = 4',
 'Easy',
 'Sample Question',
 1);
```

## 📱 Sharing APK

To share the APK with friends:
1. Upload `app-release.apk` to Google Drive
2. Set sharing to "Anyone with the link"
3. Share the link
4. Friends download and install

## 🎨 Customization

Want to customize the app?

**Change Colors:**
- Edit `lib/core/theme/app_theme.dart`
- Modify `primaryColor`, `secondaryColor`, etc.

**Change App Name:**
- Edit `android/app/src/main/AndroidManifest.xml`
- Change `android:label="EdGenie"` to your desired name

**Add More Subjects:**
```sql
INSERT INTO subjects (name, code, level, description) VALUES
('Your Subject', 'CODE', 'O-Level', 'Description here');
```

## 🚨 Need Help?

If you're stuck:
1. Check this guide again carefully
2. Review the main README.md
3. Check Supabase dashboard for errors
4. Run `flutter doctor` to check Flutter setup
5. Check logs: `flutter logs`

## 🎉 Success!

If you've completed all steps, you now have a fully functional EdGenie app on your phone! 

Start practicing and ace those Cambridge exams! 📚✨

---

**Happy Learning! 🎓**

