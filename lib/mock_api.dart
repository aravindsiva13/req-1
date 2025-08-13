import 'dart:convert';

enum FieldType { text, number, dropdown, date }

class CustomField {
  final String id;
  final String name;
  final FieldType type;
  final List<String> options; // for dropdown
  final bool required;

  CustomField({
    required this.id,
    required this.name,
    required this.type,
    this.options = const [],
    this.required = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.toString().split('.').last,
      'options': options,
      'required': required,
    };
  }

  static CustomField fromJson(Map<String, dynamic> json) {
    return CustomField(
      id: json['id'],
      name: json['name'],
      type: FieldType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
      ),
      options: List<String>.from(json['options']),
      required: json['required'],
    );
  }

  // Get admin names for UI dropdown
//   Future<List<String>> getAdminNames() async {
//     await Future.delayed(Duration(milliseconds: 200));
//     return List.from(_adminNames);
//   }
}

class RequestType {
  final String id;
  final String name;
  final String description;
  final List<CustomField> fields;
  final List<String> statusWorkflow;

  RequestType({
    required this.id,
    required this.name,
    required this.description,
    required this.fields,
    required this.statusWorkflow,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'fields': fields.map((f) => f.toJson()).toList(),
      'statusWorkflow': statusWorkflow,
    };
  }

  static RequestType fromJson(Map<String, dynamic> json) {
    return RequestType(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      fields: (json['fields'] as List)
          .map((f) => CustomField.fromJson(f))
          .toList(),
      statusWorkflow: List<String>.from(json['statusWorkflow']),
    );
  }
}

class StatusChangeHistory {
  final String id;
  final String adminName;
  final String fromStatus;
  final String toStatus;
  final String comment;
  final DateTime timestamp;

  StatusChangeHistory({
    required this.id,
    required this.adminName,
    required this.fromStatus,
    required this.toStatus,
    required this.comment,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'adminName': adminName,
      'fromStatus': fromStatus,
      'toStatus': toStatus,
      'comment': comment,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  static StatusChangeHistory fromJson(Map<String, dynamic> json) {
    return StatusChangeHistory(
      id: json['id'],
      adminName: json['adminName'],
      fromStatus: json['fromStatus'],
      toStatus: json['toStatus'],
      comment: json['comment'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class Request {
  final String id;
  final String typeId;
  final String typeName;
  final Map<String, dynamic> fieldValues;
  final String status;
  final String submittedBy;
  final DateTime submittedAt;
  final DateTime? updatedAt;
  final String? adminComments;
  final List<StatusChangeHistory> statusHistory;

  Request({
    required this.id,
    required this.typeId,
    required this.typeName,
    required this.fieldValues,
    required this.status,
    required this.submittedBy,
    required this.submittedAt,
    this.updatedAt,
    this.adminComments,
    this.statusHistory = const [],
  });

  Request copyWith({
    String? status,
    DateTime? updatedAt,
    String? adminComments,
    List<StatusChangeHistory>? statusHistory,
  }) {
    return Request(
      id: this.id,
      typeId: this.typeId,
      typeName: this.typeName,
      fieldValues: this.fieldValues,
      status: status ?? this.status,
      submittedBy: this.submittedBy,
      submittedAt: this.submittedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      adminComments: adminComments ?? this.adminComments,
      statusHistory: statusHistory ?? this.statusHistory,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'typeId': typeId,
      'typeName': typeName,
      'fieldValues': fieldValues,
      'status': status,
      'submittedBy': submittedBy,
      'submittedAt': submittedAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'adminComments': adminComments,
      'statusHistory': statusHistory.map((h) => h.toJson()).toList(),
    };
  }

  static Request fromJson(Map<String, dynamic> json) {
    return Request(
      id: json['id'],
      typeId: json['typeId'],
      typeName: json['typeName'],
      fieldValues: json['fieldValues'],
      status: json['status'],
      submittedBy: json['submittedBy'],
      submittedAt: DateTime.parse(json['submittedAt']),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      adminComments: json['adminComments'],
      statusHistory: json['statusHistory'] != null
          ? (json['statusHistory'] as List)
              .map((h) => StatusChangeHistory.fromJson(h))
              .toList()
          : [],
    );
  }
}

class MockApiService {
  static final MockApiService _instance = MockApiService._internal();
  factory MockApiService() => _instance;
  MockApiService._internal();

  // Mock admin names for demonstration
  final List<String> _adminNames = ['Admin Smith', 'Admin Johnson', 'Admin Davis', 'Admin Wilson'];

  // In-memory storage
  final List<RequestType> _requestTypes = [
    RequestType(
      id: '1',
      name: 'Leave Request',
      description: 'Request for time off',
      fields: [
        CustomField(
          id: 'start_date',
          name: 'Start Date',
          type: FieldType.date,
        ),
        CustomField(
          id: 'end_date',
          name: 'End Date',
          type: FieldType.date,
        ),
        CustomField(
          id: 'leave_type',
          name: 'Leave Type',
          type: FieldType.dropdown,
          options: ['Annual Leave', 'Sick Leave', 'Personal Leave'],
        ),
        CustomField(
          id: 'reason',
          name: 'Reason',
          type: FieldType.text,
        ),
      ],
      statusWorkflow: ['Pending', 'Manager Review', 'HR Review', 'Approved', 'Rejected'],
    ),
    RequestType(
      id: '2',
      name: 'Asset Request',
      description: 'Request for office equipment or supplies',
      fields: [
        CustomField(
          id: 'asset_type',
          name: 'Asset Type',
          type: FieldType.dropdown,
          options: ['Laptop', 'Monitor', 'Desk', 'Chair', 'Phone'],
        ),
        CustomField(
          id: 'quantity',
          name: 'Quantity',
          type: FieldType.number,
        ),
        CustomField(
          id: 'justification',
          name: 'Justification',
          type: FieldType.text,
        ),
      ],
      statusWorkflow: ['Pending', 'Budget Review', 'Procurement', 'Delivered', 'Rejected'],
    ),
  ];

  final List<Request> _requests = [];
  int _requestCounter = 0;
  int _typeCounter = 2;
  int _historyCounter = 0;

  // Request Types CRUD
  Future<List<RequestType>> getRequestTypes() async {
    await Future.delayed(Duration(milliseconds: 500));
    return List.from(_requestTypes);
  }

  Future<RequestType> createRequestType(RequestType requestType) async {
    await Future.delayed(Duration(milliseconds: 500));
    final newType = RequestType(
      id: (++_typeCounter).toString(),
      name: requestType.name,
      description: requestType.description,
      fields: requestType.fields,
      statusWorkflow: requestType.statusWorkflow,
    );
    _requestTypes.add(newType);
    return newType;
  }

  Future<RequestType> updateRequestType(RequestType requestType) async {
    await Future.delayed(Duration(milliseconds: 500));
    final index = _requestTypes.indexWhere((t) => t.id == requestType.id);
    if (index != -1) {
      _requestTypes[index] = requestType;
      return requestType;
    }
    throw Exception('Request type not found');
  }

  Future<void> deleteRequestType(String typeId) async {
    await Future.delayed(Duration(milliseconds: 500));
    _requestTypes.removeWhere((t) => t.id == typeId);
    _requests.removeWhere((r) => r.typeId == typeId);
  }

  // Requests CRUD
  Future<List<Request>> getRequests({String? userId}) async {
    await Future.delayed(Duration(milliseconds: 500));
    if (userId != null) {
      return _requests.where((r) => r.submittedBy == userId).toList();
    }
    return List.from(_requests);
  }

  Future<Request> createRequest(Request request) async {
    await Future.delayed(Duration(milliseconds: 500));
    final newRequest = Request(
      id: (++_requestCounter).toString(),
      typeId: request.typeId,
      typeName: request.typeName,
      fieldValues: request.fieldValues,
      status: request.status,
      submittedBy: request.submittedBy,
      submittedAt: DateTime.now(),
    );
    _requests.add(newRequest);
    return newRequest;
  }

  Future<Request> updateRequestStatus(
    String requestId,
    String newStatus, {
    String? adminComments,
    String? adminName,
  }) async {
    await Future.delayed(Duration(milliseconds: 500));
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final currentRequest = _requests[index];
      final currentTime = DateTime.now();
      
      // Use a random admin name if none provided (for demo purposes)
      final selectedAdminName = adminName ?? _adminNames[DateTime.now().millisecond % _adminNames.length];
      
      // Create status change history entry
      final historyEntry = StatusChangeHistory(
        id: (++_historyCounter).toString(),
        adminName: selectedAdminName,
        fromStatus: currentRequest.status,
        toStatus: newStatus,
        comment: adminComments ?? 'Status updated',
        timestamp: currentTime,
      );
      
      // Create new status history list
      final newStatusHistory = List<StatusChangeHistory>.from(currentRequest.statusHistory);
      newStatusHistory.add(historyEntry);
      
      _requests[index] = currentRequest.copyWith(
        status: newStatus,
        updatedAt: currentTime,
        adminComments: adminComments,
        statusHistory: newStatusHistory,
      );
      return _requests[index];
    }
    throw Exception('Request not found');
  }

  // Get admin names for UI dropdown
  Future<List<String>> getAdminNames() async {
    await Future.delayed(Duration(milliseconds: 200));
    return List.from(_adminNames);
  }

  // Get admin names for UI dropdown
//   Future<List<String>> getAdminNames() async {
//     await Future.delayed(Duration(milliseconds: 200));
//     return List.from(_adminNames);
//   }

  Future<RequestType?> getRequestTypeById(String typeId) async {
    await Future.delayed(Duration(milliseconds: 200));
    try {
      return _requestTypes.firstWhere((t) => t.id == typeId);
    } catch (e) {
      return null;
    }
  }
}