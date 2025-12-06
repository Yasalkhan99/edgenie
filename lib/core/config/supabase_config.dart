import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // TODO: Replace with your Supabase credentials
  static const String supabaseUrl = 'https://yrciurvbftnkaodxzbdk.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlyY2l1cnZiZnRua2FvZHh6YmRrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ3ODIzNTMsImV4cCI6MjA4MDM1ODM1M30.qDlsjADFM_Tv4db5oRInluVdPFEIslmlO2x0vsZ2Lpc';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      realtimeClientOptions: const RealtimeClientOptions(
        eventsPerSecond: 10,
      ),
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}

