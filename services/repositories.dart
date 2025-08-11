import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';
import '../models/sawah.dart';
import '../models/user.dart';
import '../models/field.dart';
import '../models/task.dart';
import '../models/gallery_image.dart';
import '../models/shop.dart';
import '../models/client_request.dart';
import '../models/report.dart';
import '../models/history_log.dart';

class BaseRepository {
  SupabaseClient get client => SupabaseService.client;
}

class SawahRepository extends BaseRepository {
  Future<List<Sawah>> listByUser(String userId) async {
    final List<dynamic> rows = await client
        .from('sawah')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return rows.map((e) => Sawah.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<Sawah> insert(Sawah model) async {
    final Map<String, dynamic> rows = await client
        .from('sawah')
        .insert(model.toMap())
        .select()
        .single();
    return Sawah.fromMap(rows);
  }

  Future<Sawah> update(Sawah model) async {
    final Map<String, dynamic> rows = await client
        .from('sawah')
        .update(model.toMap())
        .eq('id', model.id)
        .select()
        .single();
    return Sawah.fromMap(rows);
  }
}

class UserRepository extends BaseRepository {
  Future<AppUser?> getById(String id) async {
    final data = await client.from('users').select().eq('id', id).maybeSingle();
    if (data == null) return null;
    return AppUser.fromMap(data);
  }

  Future<List<AppUser>> getAll() async {
    final List<dynamic> rows = await client
        .from('users')
        .select()
        .order('created_at', ascending: false);
    return rows.map((e) => AppUser.fromMap(e as Map<String, dynamic>)).toList();
  }
}

class FieldsRepository extends BaseRepository {
  Future<List<FieldModel>> listByUser(String userId) async {
    final List<dynamic> rows = await client
        .from('fields')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return rows
        .map((e) => FieldModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}

class TasksRepository extends BaseRepository {
  Future<List<TaskModel>> upcomingForUser(String userId) async {
    final List<dynamic> rows = await client
        .from('tasks')
        .select()
        .eq('staff_id', userId)
        .order('scheduled_date', ascending: true);
    return rows
        .map((e) => TaskModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}

class GalleryRepository extends BaseRepository {
  Future<List<GalleryImage>> listByUser(String userId) async {
    final List<dynamic> rows = await client
        .from('gallery_images')
        .select()
        .eq('user_id', userId)
        .order('uploaded_at', ascending: false);
    return rows
        .map((e) => GalleryImage.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}

class ShopRepository extends BaseRepository {
  Future<List<ShopItem>> listItems() async {
    final List<dynamic> rows = await client
        .from('shop_items')
        .select()
        .order('created_at', ascending: false);
    return rows
        .map((e) => ShopItem.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<ShopOrder> createOrder(
    ShopOrder order,
    List<ShopOrderItem> items,
  ) async {
    final response = await client.rpc(
      'create_shop_order',
      params: {
        'p_order': order.toMap(),
        'p_items': items.map((e) => e.toMap()).toList(),
      },
    );
    return ShopOrder.fromMap(response as Map<String, dynamic>);
  }
}

class ClientRequestsRepository extends BaseRepository {
  Future<List<ClientRequest>> listByClient(String clientId) async {
    final List<dynamic> rows = await client
        .from('client_requests')
        .select()
        .eq('client_id', clientId)
        .order('created_at', ascending: false);
    return rows
        .map((e) => ClientRequest.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}

class ReportsRepository extends BaseRepository {
  Future<List<ReportModel>> list() async {
    final List<dynamic> rows = await client
        .from('reports')
        .select()
        .order('generated_at', ascending: false);
    return rows
        .map((e) => ReportModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}

class HistoryRepository extends BaseRepository {
  Future<List<HistoryLog>> listByUser(String userId) async {
    final List<dynamic> rows = await client
        .from('history_logs')
        .select()
        .eq('user_id', userId)
        .order('timestamp', ascending: false);
    return rows
        .map((e) => HistoryLog.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}
