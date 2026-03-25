// lib/features/backend_architecture/models/service_node.dart

import 'package:flutter/material.dart';
import 'package:archflow/core/constants/app_enums.dart';
import 'package:archflow/core/theme/app_color.dart';

class ServiceNode {
  final String id;
  final String name;
  final NodeType type;
  final NodeStatus status;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final List<String> connectedTo;
  final String overview;
  final List<String> implementation;
  final List<String> endpoints;
  final String scalabilityTip;
  final String uptime; // ← NEW

  const ServiceNode({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.connectedTo,
    required this.overview,
    required this.implementation,
    required this.endpoints,
    required this.scalabilityTip,
    required this.uptime, // ← NEW
  });
}

const List<ServiceNode> kArchNodes = [
  ServiceNode(
    id: 'idp',
    name: 'Identity Provider',
    type: NodeType.edge,
    status: NodeStatus.online,
    icon: Icons.shield_outlined,
    iconColor: AppColors.nodeEdge,
    iconBg: AppColors.nodeEdgeBg,
    connectedTo: ['gateway'],
    overview:
        'The Identity Provider (IdP) acts as the security gateway for all system interactions.',
    implementation: [
      'JWT RSA256 Asymmetric Signing',
      'Argon2id Password Hashing',
      'Session sliding-window expiration logic',
    ],
    endpoints: ['/auth/login', '/auth/mfa/verify', '/auth/token/refresh'],
    scalabilityTip:
        'Use short-lived Access Tokens (15m) and long-lived Refresh Tokens (7d) stored in HTTP-only cookies.',
    uptime: '99.9%', // ← NEW
  ),
  ServiceNode(
    id: 'gateway',
    name: 'Core API Gateway',
    type: NodeType.logic,
    status: NodeStatus.online,
    icon: Icons.device_hub,
    iconColor: AppColors.nodePurple,
    iconBg: AppColors.nodePurpleBg,
    connectedTo: ['persistence', 'memory', 'engine'],
    overview:
        'Central routing layer that handles rate limiting, auth verification, and request forwarding.',
    implementation: [
      'Rate limiting per user/IP',
      'JWT token validation middleware',
      'Circuit breaker pattern',
    ],
    endpoints: ['/api/v1/*', '/health', '/metrics'],
    scalabilityTip:
        'Deploy behind a load balancer with sticky sessions disabled.',
    uptime: '99.7%', // ← NEW
  ),
  ServiceNode(
    id: 'engine',
    name: 'Clinical Engine',
    type: NodeType.logic,
    status: NodeStatus.online,
    icon: Icons.people_outline,
    iconColor: AppColors.nodeGreen,
    iconBg: AppColors.nodeGreenBg,
    connectedTo: ['persistence'],
    overview:
        'Core business logic engine. Processes all domain events and orchestrates workflows.',
    implementation: [
      'Event-driven architecture',
      'CQRS pattern for reads/writes',
      'Saga pattern for distributed transactions',
    ],
    endpoints: ['/engine/process', '/engine/events', '/engine/status'],
    scalabilityTip: 'Partition event streams by tenant ID.',
    uptime: '98.2%', // ← NEW
  ),
  ServiceNode(
    id: 'persistence',
    name: 'Persistence Cluster',
    type: NodeType.data,
    status: NodeStatus.degraded,
    icon: Icons.storage,
    iconColor: AppColors.nodeRed,
    iconBg: AppColors.nodeRedBg,
    connectedTo: ['memory'],
    overview:
        'Primary data store. Handles all write operations with strong consistency guarantees.',
    implementation: [
      'PostgreSQL with pgvector extension',
      'Point-in-time recovery enabled',
      'Row-level security policies',
    ],
    endpoints: ['/db/query', '/db/migrate', '/db/backup'],
    scalabilityTip:
        'Use connection pooling (PgBouncer). Partition large tables by date range.',
    uptime: '94.1%', // ← NEW
  ),
  ServiceNode(
    id: 'memory',
    name: 'Memory Store',
    type: NodeType.cache,
    status: NodeStatus.online,
    icon: Icons.memory,
    iconColor: AppColors.nodeAmber,
    iconBg: AppColors.nodeAmberBg,
    connectedTo: [],
    overview:
        'In-memory cache layer. Reduces database load for frequently accessed read patterns.',
    implementation: [
      'Redis Cluster with 3 shards',
      'LRU eviction policy',
      'Pub/Sub for real-time events',
    ],
    endpoints: ['/cache/get', '/cache/set', '/cache/invalidate'],
    scalabilityTip:
        'Set per-key TTLs based on data volatility. Never cache user PII.',
    uptime: '99.8%', // ← NEW
  ),
];

const Map<String, Color> kConnectionColors = {
  'idp-gateway': AppColors.nodeEdge,
  'gateway-persistence': AppColors.nodePurple,
  'gateway-memory': AppColors.nodeAmber,
  'gateway-engine': AppColors.nodeGreen,
  'engine-persistence': AppColors.nodeGreen,
  'persistence-memory': AppColors.nodeRed,
};

Color connectionColor(String a, String b) =>
    kConnectionColors['$a-$b'] ?? kConnectionColors['$b-$a'] ?? Colors.white24;
