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
  final String overview;
  final List<String> internals;
  final List<String> endpoints;
  final String optimizationTip;
  final String uptime;

  const DatabaseNode({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.connectedTo,
    required this.overview,
    required this.internals,
    required this.endpoints,
    required this.optimizationTip,
    required this.uptime,
  });
}

const List<DatabaseNode> kDatabaseNodes = [
  DatabaseNode(
    id: 'inmemory',
    name: 'In-Memory Cache',
    type: NodeType.hotData,
    status: NodeStatus.online,
    icon: Icons.bolt,
    iconColor: AppColors.nodeAmber,
    iconBg: AppColors.nodeAmberBg,
    connectedTo: ['primarysql'],
    overview:
        'Redis layer that reduces database load by up to 80% for frequently accessed read patterns.',
    internals: [
      'Write-through caching strategy',
      'TTL based data eviction per key',
      'PubSub for real-time cache invalidation',
    ],
    endpoints: ['/REDIS:PORT:6379', '/api/cache/health'],
    optimizationTip:
        'Always namespace keys (e.g. user:profile:123) for easier tagging and bulk invalidation.',
    uptime: '99.8%',
  ),
  DatabaseNode(
    id: 'primarysql',
    name: 'Primary SQL Engine',
    type: NodeType.relational,
    status: NodeStatus.online,
    icon: Icons.table_chart_outlined,
    iconColor: AppColors.nodeEdge,
    iconBg: AppColors.nodeEdgeBg,
    connectedTo: ['readreplica', 'searchvector'],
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
    uptime: '99.5%',
  ),
  DatabaseNode(
    id: 'readreplica',
    name: 'Read Replica Set',
    type: NodeType.relational,
    status: NodeStatus.online,
    icon: Icons.copy_all_outlined,
    iconColor: AppColors.nodePurple,
    iconBg: AppColors.nodePurpleBg,
    connectedTo: ['coldstorage'],
    overview:
        'Horizontal read scaling via streaming replicas. Offloads analytics and reporting from primary.',
    internals: [
      'Async streaming replication lag <50ms',
      'Read-only connection pool routing',
      'Replica lag monitoring via pg_stat_replication',
    ],
    endpoints: ['/replica/query', '/replica/lag', '/replica/status'],
    optimizationTip:
        'Route long-running analytical queries exclusively to replicas to avoid primary I/O contention.',
    uptime: '99.2%',
  ),
  DatabaseNode(
    id: 'searchvector',
    name: 'Search Vector',
    type: NodeType.dbIndex,
    status: NodeStatus.degraded,
    icon: Icons.search,
    iconColor: AppColors.nodeTeal,
    iconBg: AppColors.nodeTealBg,
    connectedTo: [],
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
    uptime: '94.1%',
  ),
  DatabaseNode(
    id: 'coldstorage',
    name: 'Cold Storage',
    type: NodeType.coldStorage,
    status: NodeStatus.online,
    icon: Icons.history,
    iconColor: AppColors.nodeGreen,
    iconBg: AppColors.nodeGreenBg,
    connectedTo: [],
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
    uptime: '99.9%',
  ),
];

const Map<String, Color> kDbConnectionColors = {
  'inmemory-primarysql': AppColors.nodeAmber,
  'primarysql-readreplica': AppColors.nodeEdge,
  'primarysql-searchvector': AppColors.nodeTeal,
  'readreplica-coldstorage': AppColors.nodePurple,
};

Color dbConnectionColor(String a, String b) =>
    kDbConnectionColors['$a-$b'] ??
    kDbConnectionColors['$b-$a'] ??
    Colors.white24;
