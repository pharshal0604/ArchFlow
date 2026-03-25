// lib/features/database_architecture/models/database_node.dart

import 'package:flutter/material.dart';
import 'package:archflow/core/constants/app_enums.dart';
import 'package:archflow/core/theme/app_color.dart';

class DatabaseNode {
  final String id;
  final String name;
  final NodeType type;
  final NodeStatus status;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final List<String> connectedTo;
  final double canvasX;
  final double canvasY;
  final String overview;
  final List<String> internals;
  final List<String> endpoints;
  final String optimizationTip;

  static const double kW = 164.0;
  static const double kH = 100.0;

  Offset get center => Offset(canvasX + kW / 2, canvasY + kH / 2);

  const DatabaseNode({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.connectedTo,
    required this.canvasX,
    required this.canvasY,
    required this.overview,
    required this.internals,
    required this.endpoints,
    required this.optimizationTip,
  });
}

// ─── Canvas constants ─────────────────────────────────────────────────────────

const double kDbCanvasWidth = 740.0;
const double kDbCanvasHeight = 280.0;

// ─── Static data ──────────────────────────────────────────────────────────────

const List<DatabaseNode> kDatabaseNodes = [
  DatabaseNode(
    id: 'in_memory',
    name: 'In-Memory Cache',
    type: NodeType.hotData,
    status: NodeStatus.syncing,
    icon: Icons.bolt,
    iconColor: AppColors.nodeAmber,
    iconBg: AppColors.nodeAmberBg,
    connectedTo: ['primary_sql'],
    canvasX: 24,
    canvasY: 78,
    overview: 'Redis layer database load ko 80% tak kam karti hai.',
    internals: [
      'Write-through caching strategy',
      'TTL based data eviction',
      'Pub/Sub for real-time invalidation',
    ],
    endpoints: ['REDIS_PORT:6379', '/api/cache/health'],
    optimizationTip:
        "Hamesha keys ko namespace karein (e.g. 'user:profile:123') tagging ke liye.",
  ),
  DatabaseNode(
    id: 'primary_sql',
    name: 'Primary SQL Engine',
    type: NodeType.relational,
    status: NodeStatus.syncing,
    icon: Icons.table_chart_outlined,
    iconColor: AppColors.nodeEdge,
    iconBg: AppColors.nodeEdgeBg,
    connectedTo: ['read_replica', 'search_vector'],
    canvasX: 216,
    canvasY: 136,
    overview:
        'PostgreSQL primary node handling all write operations with ACID guarantees and WAL-based replication.',
    internals: [
      'WAL-based streaming replication',
      'Row-level security per tenant',
      'pgvector extension for embeddings',
    ],
    endpoints: ['/db/query', '/db/migrate', '/db/healthz'],
    optimizationTip:
        'Use PgBouncer in transaction mode to cap connection overhead under high concurrency.',
  ),
  DatabaseNode(
    id: 'read_replica',
    name: 'Read Replica Set',
    type: NodeType.relational,
    status: NodeStatus.syncing,
    icon: Icons.copy_all_outlined,
    iconColor: AppColors.nodePurple,
    iconBg: AppColors.nodePurpleBg,
    connectedTo: ['cold_storage'],
    canvasX: 400,
    canvasY: 60,
    overview:
        'Horizontal read scaling via streaming replicas. Offloads analytics and reporting queries from primary.',
    internals: [
      'Async streaming replication (lag < 50ms)',
      'Read-only connection pool routing',
      'Replica lag monitoring via pg_stat_replication',
    ],
    endpoints: ['/replica/query', '/replica/lag', '/replica/status'],
    optimizationTip:
        'Route long-running analytical queries exclusively to replicas to avoid primary I/O contention.',
  ),
  DatabaseNode(
    id: 'search_vector',
    name: 'Search & Vector',
    type: NodeType.dbIndex,
    status: NodeStatus.syncing,
    icon: Icons.search,
    iconColor: AppColors.nodeTeal,
    iconBg: AppColors.nodeTealBg,
    connectedTo: [],
    canvasX: 400,
    canvasY: 190,
    overview:
        'Unified full-text search and vector similarity layer backed by pgvector and Elasticsearch.',
    internals: [
      'HNSW index for ANN vector search',
      'BM25 full-text ranking pipeline',
      'Dual-write sync from primary on INSERT/UPDATE',
    ],
    endpoints: ['/search/query', '/search/index', '/search/vector'],
    optimizationTip:
        'Set ef_construction=128 for HNSW index to balance build time and recall accuracy.',
  ),
  DatabaseNode(
    id: 'cold_storage',
    name: 'Cold Storage',
    type: NodeType.coldStorage,
    status: NodeStatus.syncing,
    icon: Icons.history,
    iconColor: AppColors.nodeGreen,
    iconBg: AppColors.nodeGreenBg,
    connectedTo: [],
    canvasX: 580,
    canvasY: 118,
    overview:
        'Object storage archive for historical data, audit logs, and point-in-time snapshots.',
    internals: [
      'Parquet columnar format for analytics',
      'Lifecycle policy: move to Glacier after 90d',
      'Encrypted at rest with AES-256',
    ],
    endpoints: ['/archive/store', '/archive/fetch', '/archive/purge'],
    optimizationTip:
        'Partition archived data by year/month prefix to enable efficient range scans on S3.',
  ),
];

// ─── Connection map ───────────────────────────────────────────────────────────

const Map<String, Color> kDbConnectionColors = {
  'in_memory-primary_sql': AppColors.nodeAmber,
  'primary_sql-read_replica': AppColors.nodeEdge,
  'primary_sql-search_vector': AppColors.nodeTeal,
  'read_replica-cold_storage': AppColors.nodePurple,
};

const List<(String, String)> kDbAllConnections = [
  ('in_memory', 'primary_sql'),
  ('primary_sql', 'read_replica'),
  ('primary_sql', 'search_vector'),
  ('read_replica', 'cold_storage'),
];

Color dbConnectionColor(String a, String b) =>
    kDbConnectionColors['$a-$b'] ??
    kDbConnectionColors['$b-$a'] ??
    Colors.white24;
