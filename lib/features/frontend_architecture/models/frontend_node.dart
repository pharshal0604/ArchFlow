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
  final String overview;
  final List<String> implementation;
  final List<String> endpoints;
  final String performanceTip;
  final String uptime;

  const FrontendNode({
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
    required this.performanceTip,
    required this.uptime,
  });
}

const List<FrontendNode> kFrontendNodes = [
  FrontendNode(
    id: 'edgemw',
    name: 'Edge Middleware',
    type: NodeType.network,
    status: NodeStatus.online,
    icon: Icons.wifi_tethering,
    iconColor: Color(0xFF5B8DEF),
    iconBg: Color(0xFF1A2540),
    connectedTo: ['compengine', 'dataorch'],
    overview:
        'The Edge layer acts as our global entry point, executing logic closest to the user to minimize latency.',
    implementation: [
      'Middleware interceptors for localized routing',
      'Edge-side JWT validation to prevent unauthenticated hits',
      'Dynamic A/B testing header injection',
    ],
    endpoints: ['/api/v1/geo-lookup', '/api/v1/edge-health'],
    performanceTip:
        'Keep Edge functions stateless and under 50MB to ensure cold starts remain negligible.',
    uptime: '99.9%',
  ),
  FrontendNode(
    id: 'compengine',
    name: 'Component Engine',
    type: NodeType.core,
    status: NodeStatus.online,
    icon: Icons.monitor_outlined,
    iconColor: Color(0xFF2ECC71),
    iconBg: Color(0xFF1A2E23),
    connectedTo: ['designsys'],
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
    uptime: '99.7%',
  ),
  FrontendNode(
    id: 'dataorch',
    name: 'Data Orchestrator',
    type: NodeType.logic,
    status: NodeStatus.online,
    icon: Icons.share,
    iconColor: Color(0xFF9B6DFF),
    iconBg: Color(0xFF231A40),
    connectedTo: ['designsys'],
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
    uptime: '98.5%',
  ),
  FrontendNode(
    id: 'designsys',
    name: 'Design System',
    type: NodeType.frontendInterface,
    status: NodeStatus.online,
    icon: Icons.palette_outlined,
    iconColor: Color(0xFFE74C3C),
    iconBg: Color(0xFF2E1A1A),
    connectedTo: ['assetpipe'],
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
    uptime: '99.8%',
  ),
  FrontendNode(
    id: 'assetpipe',
    name: 'Asset Pipeline',
    type: NodeType.assist,
    status: NodeStatus.online,
    icon: Icons.image_outlined,
    iconColor: Color(0xFFF39C12),
    iconBg: Color(0xFF2E2318),
    connectedTo: [],
    overview:
        'Handles image optimization, font subsetting, and global CDN delivery for all static assets.',
    implementation: [
      'WebP/AVIF transcoding via Sharp',
      'Responsive srcset generation at build time',
      'CDN cache invalidation on each deploy',
    ],
    endpoints: ['/assets/image', '/assets/font', '/assets/cdn-purge'],
    performanceTip:
        'Serve fonts with font-display:swap and preload critical font files in the document head.',
    uptime: '99.9%',
  ),
];

const Map<String, Color> kFrontendConnectionColors = {
  'edgemw-compengine': Color(0xFF5B8DEF),
  'edgemw-dataorch': Color(0xFF9B6DFF),
  'compengine-designsys': Color(0xFF2ECC71),
  'dataorch-designsys': Color(0xFF9B6DFF),
  'designsys-assetpipe': Color(0xFFE74C3C),
};

Color frontendConnectionColor(String a, String b) =>
    kFrontendConnectionColors['$a-$b'] ??
    kFrontendConnectionColors['$b-$a'] ??
    Colors.white24;
