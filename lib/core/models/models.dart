// lib/core/models/models.dart

import 'dart:convert';

// ─────────────────────────────────────────────
// ENUMS
// ─────────────────────────────────────────────

enum Crop {
  tumatir, albasa, gyada, masara, dawa, wake, barkono, doya, rogo;

  String get displayName {
    switch (this) {
      case Crop.tumatir: return 'Tomatoes';
      case Crop.albasa:  return 'Onions';
      case Crop.gyada:   return 'Groundnuts';
      case Crop.masara:  return 'Maize';
      case Crop.dawa:    return 'Sorghum';
      case Crop.wake:    return 'Cowpeas';
      case Crop.barkono: return 'Pepper';
      case Crop.doya:    return 'Yam';
      case Crop.rogo:    return 'Cassava';
    }
  }

  String get hausaName => displayName; // kept for compatibility

  String get emoji {
    switch (this) {
      case Crop.tumatir: return '🍅';
      case Crop.albasa:  return '🧅';
      case Crop.gyada:   return '🥜';
      case Crop.masara:  return '🌽';
      case Crop.dawa:    return '🌾';
      case Crop.wake:    return '🫘';
      case Crop.barkono: return '🌶️';
      case Crop.doya:    return '🍠';
      case Crop.rogo:    return '🥔';
    }
  }

  String get code => name;
  String get imageFileName => 'crop_$name.png';
}

enum UserRole {
  farmer, buyer;

  String get displayName => this == UserRole.farmer ? 'Farmer' : 'Buyer';
}

// ─────────────────────────────────────────────
// USER MODEL
// ─────────────────────────────────────────────

class UserModel {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String state;
  final UserRole role;
  final String? avatarUrl;
  final DateTime createdAt;
  final String passwordHash; // stored locally for offline auth

  UserModel({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.state,
    required this.role,
    this.avatarUrl,
    required this.createdAt,
    this.passwordHash = '',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id:           json['id']?.toString() ?? '',
      fullName:     json['full_name']?.toString() ?? '',
      phoneNumber:  json['phone']?.toString() ?? '',
      state:        json['state']?.toString() ?? '',
      role: (json['role'] == 'buyer') ? UserRole.buyer : UserRole.farmer,
      avatarUrl:    json['avatar_url']?.toString(),
      createdAt:    DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      passwordHash: json['password_hash']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id':            id,
    'full_name':     fullName,
    'phone':         phoneNumber,
    'state':         state,
    'role':          role.name,
    'avatar_url':    avatarUrl,
    'created_at':    createdAt.toIso8601String(),
    'password_hash': passwordHash,
  };

  UserModel copyWith({
    String? id, String? fullName, String? phoneNumber, String? state,
    UserRole? role, String? avatarUrl, DateTime? createdAt, String? passwordHash,
  }) {
    return UserModel(
      id:           id           ?? this.id,
      fullName:     fullName     ?? this.fullName,
      phoneNumber:  phoneNumber  ?? this.phoneNumber,
      state:        state        ?? this.state,
      role:         role         ?? this.role,
      avatarUrl:    avatarUrl    ?? this.avatarUrl,
      createdAt:    createdAt    ?? this.createdAt,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }
}

// ─────────────────────────────────────────────
// LISTING MODEL
// ─────────────────────────────────────────────

class ListingModel {
  final String id;
  final String farmerId;
  final String farmerName;
  final String farmerState;
  final Crop crop;
  final double quantityKg;
  final double pricePerKg;
  final String location;
  final String? description;
  final DateTime createdAt;
  final DateTime? expiryDate;
  final bool isActive;
  final int views;
  final int interests;
  final int isSynced;

  ListingModel({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.farmerState,
    required this.crop,
    required this.quantityKg,
    required this.pricePerKg,
    required this.location,
    this.description,
    required this.createdAt,
    this.expiryDate,
    this.isActive  = true,
    this.views     = 0,
    this.interests = 0,
    this.isSynced  = 0,
  });

  double get totalPrice => quantityKg * pricePerKg;

  factory ListingModel.fromJson(Map<String, dynamic> json) {
    Crop parsedCrop;
    try {
      parsedCrop = Crop.values.byName((json['crop']?.toString() ?? 'tumatir').toLowerCase());
    } catch (_) {
      parsedCrop = Crop.tumatir;
    }
    return ListingModel(
      id:          json['id']?.toString() ?? '',
      farmerId:    json['farmer_id']?.toString() ?? '',
      farmerName:  json['farmer_name']?.toString() ?? '',
      farmerState: json['farmer_state']?.toString() ?? '',
      crop:        parsedCrop,
      quantityKg:  double.tryParse(json['quantity_kg']?.toString() ?? '0') ?? 0.0,
      pricePerKg:  double.tryParse(json['price_per_kg']?.toString() ?? '0') ?? 0.0,
      location:    json['location']?.toString() ?? '',
      description: json['description']?.toString(),
      createdAt:   DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      expiryDate:  json['expiry_date'] != null ? DateTime.tryParse(json['expiry_date'].toString()) : null,
      isActive:    json['is_active'] == 1 || json['is_active'] == true,
      views:       (json['views'] as num?)?.toInt() ?? 0,
      interests:   (json['interests'] as num?)?.toInt() ?? 0,
      isSynced:    (json['isSynced'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id':           id,
    'farmer_id':    farmerId,
    'farmer_name':  farmerName,
    'farmer_state': farmerState,
    'crop':         crop.name,
    'quantity_kg':  quantityKg,
    'price_per_kg': pricePerKg,
    'location':     location,
    'description':  description,
    'created_at':   createdAt.toIso8601String(),
    'expiry_date':  expiryDate?.toIso8601String(),
    'is_active':    isActive ? 1 : 0,
    'views':        views,
    'interests':    interests,
    'isSynced':     isSynced,
  };

  ListingModel copyWith({
    String? id, String? farmerId, String? farmerName, String? farmerState,
    Crop? crop, double? quantityKg, double? pricePerKg, String? location,
    String? description, DateTime? createdAt, DateTime? expiryDate,
    bool? isActive, int? views, int? interests, int? isSynced,
  }) {
    return ListingModel(
      id:          id          ?? this.id,
      farmerId:    farmerId    ?? this.farmerId,
      farmerName:  farmerName  ?? this.farmerName,
      farmerState: farmerState ?? this.farmerState,
      crop:        crop        ?? this.crop,
      quantityKg:  quantityKg  ?? this.quantityKg,
      pricePerKg:  pricePerKg  ?? this.pricePerKg,
      location:    location    ?? this.location,
      description: description ?? this.description,
      createdAt:   createdAt   ?? this.createdAt,
      expiryDate:  expiryDate  ?? this.expiryDate,
      isActive:    isActive    ?? this.isActive,
      views:       views       ?? this.views,
      interests:   interests   ?? this.interests,
      isSynced:    isSynced    ?? this.isSynced,
    );
  }
}

// ─────────────────────────────────────────────
// BUYER INTEREST
// ─────────────────────────────────────────────

class BuyerInterest {
  final String id;
  final String buyerId;
  final String buyerName;
  final String listingId;
  final String message;
  final DateTime createdAt;
  final String status;

  BuyerInterest({
    required this.id, required this.buyerId, required this.buyerName,
    required this.listingId, required this.message,
    required this.createdAt, required this.status,
  });

  factory BuyerInterest.fromJson(Map<String, dynamic> json) => BuyerInterest(
    id:        json['id']?.toString() ?? '',
    buyerId:   json['buyer_id']?.toString() ?? '',
    buyerName: json['buyer_name']?.toString() ?? '',
    listingId: json['listing_id']?.toString() ?? '',
    message:   json['message']?.toString() ?? '',
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    status:    json['status']?.toString() ?? 'pending',
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'buyer_id': buyerId, 'buyer_name': buyerName,
    'listing_id': listingId, 'message': message,
    'created_at': createdAt.toIso8601String(), 'status': status,
  };
}

// ─────────────────────────────────────────────
// MESSAGE MODEL
// ─────────────────────────────────────────────

class MessageModel {
  final String id;
  final String threadId;   // composite: sorted [userA, userB, listingId] joined with '_'
  final String senderId;
  final String senderName;
  final String receiverId;
  final String receiverName;
  final String? listingId;
  final String? listingCrop;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final int isSynced;

  MessageModel({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    this.listingId,
    this.listingCrop,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    this.isSynced = 0,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
    id:           json['id']?.toString() ?? '',
    threadId:     json['thread_id']?.toString() ?? '',
    senderId:     json['sender_id']?.toString() ?? '',
    senderName:   json['sender_name']?.toString() ?? '',
    receiverId:   json['receiver_id']?.toString() ?? '',
    receiverName: json['receiver_name']?.toString() ?? '',
    listingId:    json['listing_id']?.toString(),
    listingCrop:  json['listing_crop']?.toString(),
    body:         json['body']?.toString() ?? '',
    createdAt:    DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    isRead:       (json['is_read'] as num?)?.toInt() == 1,
    isSynced:     (json['is_synced'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id':            id,
    'thread_id':     threadId,
    'sender_id':     senderId,
    'sender_name':   senderName,
    'receiver_id':   receiverId,
    'receiver_name': receiverName,
    'listing_id':    listingId,
    'listing_crop':  listingCrop,
    'body':          body,
    'created_at':    createdAt.toIso8601String(),
    'is_read':       isRead ? 1 : 0,
    'is_synced':     isSynced,
  };

  /// Build a deterministic thread ID for two users around a listing.
  static String buildThreadId(String userA, String userB, String listingId) {
    final sorted = [userA, userB]..sort();
    return '${sorted[0]}_${sorted[1]}_$listingId';
  }
}

// ─────────────────────────────────────────────
// SYNC QUEUE ITEM
// ─────────────────────────────────────────────

class SyncQueueItem {
  final String id;
  final String operation;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final int retryCount;

  SyncQueueItem({
    required this.id, required this.operation, required this.data,
    required this.timestamp, this.retryCount = 0,
  });

  factory SyncQueueItem.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> parsedData = {};
    if (json['data'] is String) {
      try { parsedData = jsonDecode(json['data'] as String) as Map<String, dynamic>; } catch (_) {}
    } else if (json['data'] is Map) {
      parsedData = Map<String, dynamic>.from(json['data'] as Map);
    }
    return SyncQueueItem(
      id:         json['id']?.toString() ?? '',
      operation:  json['operation']?.toString() ?? '',
      data:       parsedData,
      timestamp:  DateTime.tryParse(json['timestamp']?.toString() ?? '') ?? DateTime.now(),
      retryCount: (json['retry_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'operation': operation, 'data': jsonEncode(data),
    'timestamp': timestamp.toIso8601String(), 'retry_count': retryCount,
  };
}
