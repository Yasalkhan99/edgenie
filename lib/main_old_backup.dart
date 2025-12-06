import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/config/supabase_config.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('🚀 Starting EdGenie App...');

  // Initialize Hive for local storage
  print('📦 Initializing Hive...');
  await Hive.initFlutter();
  print('✅ Hive initialized');

  // Initialize Supabase
  print('🔗 Initializing Supabase...');
  await SupabaseConfig.initialize();
  print('✅ Supabase initialized');

  // Test database connection
  print('🗄️ Testing database connection...');
  try {
    final testQuery = await SupabaseConfig.client.from('subjects').select('count').limit(1);
    print('✅ Database connection successful');
  } catch (e) {
    print('❌ Database connection failed: $e');
    print('🔧 Make sure:');
    print('   1. Supabase credentials are correct in supabase_config.dart');
    print('   2. Database tables are created (run supabase_schema.sql)');
    print('   3. Row Level Security allows your user access');
  }

  print('🎯 Running EdGenie App...');
  runApp(const EdGenieApp());
}
