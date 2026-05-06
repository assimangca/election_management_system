import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/voter.dart';

class SupabaseService {
  static final _db = Supabase.instance.client;

  // ── VOTERS ─────────────────────────────────────────────
  static Future<List<Voter>> getVoters() async {
    final response = await _db
        .from('voters')
        .select('id, user_id, barangay, address, phone, dob, gender, status, reg_date, profiles(name, email)')
        .order('reg_date', ascending: false);
    return (response as List).map((v) => Voter.fromMap(v)).toList();
  }

  static Future<Map<String, dynamic>?> getVoterByUserId(String userId) async {
    final response = await _db
        .from('voters')
        .select()
        .eq('user_id', userId)
        .maybeSingle();
    return response;
  }

  static Future<void> updateVoterStatus(String voterId, String status) async {
    await _db.from('voters').update({'status': status}).eq('id', voterId);
  }

  // ── NOTIFICATIONS ──────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getNotifications() async {
    final response = await _db
        .from('notifications')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<void> sendNotification({
    required String title,
    required String message,
    required String recipients,
  }) async {
    await _db.from('notifications').insert({
      'title': title,
      'message': message,
      'recipients': recipients,
    });
  }

  // ── MESSAGES ───────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getMessages(String userId) async {
    final response = await _db
        .from('messages')
        .select()
        .or('sender_id.eq.$userId,receiver_id.eq.$userId')
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    await _db.from('messages').insert({
      'sender_id': senderId,
      'receiver_id': receiverId,
      'text': text,
    });
  }

  // ── VOTER REGISTRATION ─────────────────────────────────
  static Future<void> registerVoter({
    required String userId,
    required String barangay,
    required String address,
    required String phone,
    required String dob,
    required String gender,
  }) async {
    await _db.from('voters').insert({
      'user_id': userId,
      'barangay': barangay,
      'address': address,
      'phone': phone,
      'dob': dob,
      'gender': gender,
      'status': 'Pending',
      'reg_date': DateTime.now().toIso8601String(),
    });
  }

  // ── STATS ──────────────────────────────────────────────
  static Future<Map<String, int>> getDashboardStats() async {
    final total    = await _db.from('voters').select('id');
    final active   = await _db.from('voters').select('id').eq('status', 'Active');
    final inactive = await _db.from('voters').select('id').eq('status', 'Inactive');
    final pending  = await _db.from('voters').select('id').eq('status', 'Pending');
    return {
      'total':    (total    as List).length,
      'active':   (active   as List).length,
      'inactive': (inactive as List).length,
      'pending':  (pending  as List).length,
    };
  }
}