// lib/features/frontend_architecture/models/frontend_node.dart
import 'package:flutter/material.dart';
import 'package:archflow/core/constants/app_enums.dart';

class FrontendNode {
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
  final List<String> implementation;
  final List<String> endpoints;
  final String performanceTip;

  static const double kW = 152.0;
  static const double kH = 98.0;

  // Center in canvas-space — used directly by painter (no GlobalKey needed)
  Offset get center => Offset(canvasX + kW / 2, canvasY + kH / 2);

  const FrontendNode({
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
    required this.implementation,
    required this.endpoints,
    required this.performanceTip,
  });
}

// ─── Canvas layout constants ──────────────────────────────────────────────────

const double kFrontendCanvasWidth = 810.0;
const double kFrontendCanvasHeight = 278.0;

// ─── Static data ──────────────────────────────────────────────────────────────

const List<FrontendNode> kFrontendNodes = [
  FrontendNode(
    id: 'edge_mw',
    name: 'Edge Middleware',
    type: NodeType.network,
    status: NodeStatus.online,
    icon: Icons.wifi_tethering,
    iconColor: Color(0xFF5B8DEF),
    iconBg: Color(0xFF1A2540),
    connectedTo: ['comp_engine', 'data_orch'],
    canvasX: 24,
    canvasY: 88,
    overview:
        'The Edge layer acts as our global entry point, executing logic closest to the user to minimize latency.',
    implementation: [
      'Middleware interceptors for localized routing',
      'Edge-side JWT validation to prevent unauthenticated hits to the origin',
      'Dynamic A/B testing header injection',
    ],
    endpoints: ['/api/v1/geo-lookup', '/api/v1/edge/health'],
    performanceTip:
        'Keep Edge functions stateless and under 50MB to ensure cold starts remain negligible.',
  ),
  FrontendNode(
    id: 'comp_engine',
    name: 'Component Engine',
    type: NodeType.core,
    status: NodeStatus.online,
    icon: Icons.monitor_outlined,
    iconColor: Color(0xFF2ECC71),
    iconBg: Color(0xFF1A2E23),
    connectedTo: ['design_sys'],
    canvasX: 228,
    canvasY: 22,
    overview:
        'Manages the lifecycle of UI components, handling SSR, hydration, and client-side rendering strategies.',
    implementation: [
      'Server-side rendering with streaming support',
      'Lazy hydration for below-fold components',
      'Code-splitting per route boundary',
    ],
    endpoints: ['/render/component', '/render/stream', '/render/hydrate'],
    performanceTip:
        'Use Server Components for static subtrees to eliminate client JS bundle overhead.',
  ),
  FrontendNode(
    id: 'data_orch',
    name: 'Data Orchestrator',
    type: NodeType.logic,
    status: NodeStatus.online,
    icon: Icons.share,
    iconColor: Color(0xFF9B6DFF),
    iconBg: Color(0xFF231A40),
    connectedTo: ['design_sys'],
    canvasX: 228,
    canvasY: 158,
    overview:
        'Orchestrates data fetching, caching, and state synchronization across the entire frontend layer.',
    implementation: [
      'GraphQL fragment colocation per component',
      'Optimistic UI updates with automatic rollback',
      'Normalized cache via Apollo InMemoryCache',
    ],
    endpoints: ['/data/query', '/data/mutate', '/data/subscribe'],
    performanceTip:
        'Batch GraphQL queries with DataLoader to reduce network round-trips per render.',
  ),
  FrontendNode(
    id: 'design_sys',
    name: 'Design System',
    type: NodeType.frontendInterface,
    status: NodeStatus.online,
    icon: Icons.palette_outlined,
    iconColor: Color(0xFFE74C3C),
    iconBg: Color(0xFF2E1A1A),
    connectedTo: ['asset_pipe'],
    canvasX: 432,
    canvasY: 46,
    overview:
        'Single source of truth for UI primitives, design tokens, and the component library consumed across all surfaces.',
    implementation: [
      'Design tokens via CSS custom properties',
      'Chromatic visual regression testing pipeline',
      'Storybook-driven component documentation',
    ],
    endpoints: ['/ds/tokens', '/ds/components', '/ds/icons'],
    performanceTip:
        'Publish design tokens as a versioned package to enforce consistency across teams.',
  ),
  FrontendNode(
    id: 'asset_pipe',
    name: 'Asset Pipeline',
    type: NodeType.assist,
    status: NodeStatus.online,
    icon: Icons.image_outlined,
    iconColor: Color(0xFFF39C12),
    iconBg: Color(0xFF2E2318),
    connectedTo: [],
    canvasX: 608,
    canvasY: 102,
    overview:
        'Handles image optimization, font subsetting, and global CDN delivery for all static assets.',
    implementation: [
      'WebP/AVIF transcoding via Sharp',
      'Responsive srcset generation at build time',
      'CDN cache invalidation on each deploy',
    ],
    endpoints: ['/assets/image', '/assets/font', '/assets/cdn/purge'],
    performanceTip:
        'Serve fonts with font-display: swap and preload critical font files in the document head.',
  ),
];

// ─── Connection map ───────────────────────────────────────────────────────────

const Map<String, Color> kFrontendConnectionColors = {
  'edge_mw-comp_engine': Color(0xFF5B8DEF),
  'edge_mw-data_orch': Color(0xFF9B6DFF),
  'comp_engine-design_sys': Color(0xFF2ECC71),
  'data_orch-design_sys': Color(0xFF9B6DFF),
  'design_sys-asset_pipe': Color(0xFFE74C3C),
};

// All logical connections (used for resting-state faint lines)
const List<(String, String)> kFrontendAllConnections = [
  ('edge_mw', 'comp_engine'),
  ('edge_mw', 'data_orch'),
  ('comp_engine', 'design_sys'),
  ('data_orch', 'design_sys'),
  ('design_sys', 'asset_pipe'),
];

Color frontendConnectionColor(String a, String b) =>
    kFrontendConnectionColors['$a-$b'] ??
    kFrontendConnectionColors['$b-$a'] ??
    Colors.white24;
