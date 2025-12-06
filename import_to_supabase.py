#!/usr/bin/env python3
"""
Direct import to Supabase - Execute SQL in batches
"""
import lib.session
import os
import sys

# Read the SQL file
print("📥 Reading bulk_import.sql...")
with open("bulk_import.sql", "r", encoding="utf-8") as f:
    lines = f.readlines()

print(f"✅ Found {len(lines)} SQL statements")

# Set your Supabase details
SUPABASE_URL = os.getenv("SUPABASE_URL", "https://xqgknhvvxsjgppjnsjcv.supabase.co")
SUPABASE_KEY = os.getenv("SUPABASE_ANON_KEY", "your_anon_key_here")

print(f"\n🔑 Using Supabase project: {SUPABASE_URL}")
print("\n" + "="*60)
print("MANUAL IMPORT INSTRUCTIONS:")
print("="*60)
print("1. Open Supabase SQL Editor:")
print(f"   {SUPABASE_URL.replace('https://', 'https://supabase.com/dashboard/project/')}/sql/new")
print("\n2. Copy bulk_import.sql content")
print("\n3. Paste and RUN in SQL Editor")
print("\n4. Wait for completion")
print("\nOR use Supabase CLI:")
print("   supabase db execute -f bulk_import.sql")
print("="*60)

# Split into manageable batches (1000 per file)
batch_size = 1000
total_batches = (len(lines) + batch_size - 1) // batch_size

print(f"\n📦 Splitting into {total_batches} batches...")
for i in range(total_batches):
    start = i * batch_size
    end = min((i + 1) * batch_size, len(lines))
    batch_lines = lines[start:end]
    
    filename = f"batch_{i+1:02d}_of_{total_batches:02d}.sql"
    with open(filename, "w", encoding="utf-8") as f:
        f.writelines(batch_lines)
    
    print(f"   ✅ {filename}: {len(batch_lines)} statements")

print(f"\n✅ Created {total_batches} batch files!")
print("\nTo import: Run each batch file in Supabase SQL Editor")

