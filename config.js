// ตั้งค่าการเชื่อมต่อ Supabase — เว้นว่าง = ทดสอบแบบ offline (เก็บในเบราว์เซอร์)
// anon key เป็นคีย์สาธารณะ ใส่ในเว็บได้ (สิทธิ์จริงคุมด้วย Row Level Security ใน supabase/schema.sql)
window.COOP_CONFIG = {
  supabaseUrl: 'https://obxkjjwdrrwjudabqvus.supabase.co',      // เช่น https://xxxxxxxx.supabase.co
  supabaseAnonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9ieGtqandkcnJ3anVkYWJxdnVzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY0NDM5NDIsImV4cCI6MjExMjAxOTk0Mn0.qvlFv6DoHhBdGhvsrNFW2g-v41JlHA8It8FEdqbzEIA'   // Project Settings → API → anon public
};
