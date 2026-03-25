// lib/features/backend_architecture/presentation/backend_architecture_screen.dart
import 'package:archflow/features/backend_architecture/model/service_node.dart';
import 'package:archflow/features/architecture/presentation/widget/arch_app_bar.dart';
import 'package:archflow/features/architecture/presentation/widget/arch_dot_grid.dart';
import 'package:archflow/features/architecture/presentation/widget/arch_filter_chips.dart';
import 'package:archflow/features/architecture/presentation/widget/arch_health_strip.dart';
import 'package:archflow/features/architecture/presentation/widget/arch_line_painter.dart';
import 'package:archflow/features/architecture/presentation/widget/arch_node_card.dart';
import 'package:archflow/features/architecture/presentation/widget/arch_spec_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:archflow/core/constants/app_enums.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:google_fonts/google_fonts.dart';

class BackendArchitectureScreen extends StatefulWidget {
  const BackendArchitectureScreen({super.key});

  @override
  State<BackendArchitectureScreen> createState() =>
      _BackendArchitectureScreenState();
}

class _BackendArchitectureScreenState extends State<BackendArchitectureScreen>
    with TickerProviderStateMixin {
  ServiceNode? _selected;
  NodeType? _filterType;

  final Map<String, GlobalKey> _cardKeys = {
    for (final n in kArchNodes) n.id: GlobalKey(),
  };
  final GlobalKey _canvasKey = GlobalKey();

  late AnimationController _pulseController;
  late AnimationController _flowController;
  late AnimationController _revealController;
  late AnimationController _panelController;
  late List<AnimationController> _cardEntryControllers;

  late Animation<double> _revealAnim;
  late Animation<double> _panelAnim;
  late List<Animation<double>> _cardEntryAnims;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _flowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _revealAnim = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeOutCubic,
    );

    _panelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _panelAnim = CurvedAnimation(
      parent: _panelController,
      curve: Curves.easeOutCubic,
    );

    _tabController = TabController(length: 4, vsync: this);

    _cardEntryControllers = List.generate(
      kArchNodes.length,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 480),
      ),
    );
    _cardEntryAnims = _cardEntryControllers
        .map((c) => CurvedAnimation(parent: c, curve: Curves.easeOutBack))
        .toList();

    for (int i = 0; i < _cardEntryControllers.length; i++) {
      Future.delayed(Duration(milliseconds: 80 * i), () {
        if (mounted) _cardEntryControllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _flowController.dispose();
    _revealController.dispose();
    _panelController.dispose();
    _tabController.dispose();
    for (final c in _cardEntryControllers) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Selection ─────────────────────────────────────────────────────────────

  void _onCardTap(ServiceNode node) {
    HapticFeedback.lightImpact();
    if (_selected?.id == node.id) {
      _closePanel();
    } else {
      setState(() {
        _selected = node;
        _tabController.index = 0;
      });
      _revealController.forward(from: 0);
      _panelController.forward(from: 0);
    }
  }

  void _closePanel() {
    _revealController.reverse();
    _panelController.reverse().then((_) {
      if (mounted) setState(() => _selected = null);
    });
  }

  // ── Active connections ────────────────────────────────────────────────────

  List<(String, String)> get _activeConnections {
    if (_selected == null) return [];

    final visibleIds = _filteredNodes.map((n) => n.id).toSet();
    if (!visibleIds.contains(_selected!.id)) return [];

    final result = <(String, String)>[];
    for (final to in _selected!.connectedTo) {
      if (visibleIds.contains(to)) result.add((_selected!.id, to));
    }
    for (final node in kArchNodes) {
      if (node.id != _selected!.id &&
          node.connectedTo.contains(_selected!.id) &&
          visibleIds.contains(node.id)) {
        result.add((node.id, _selected!.id));
      }
    }
    return result;
  }

  Set<String> get _connectedIds {
    final ids = <String>{};
    for (final (a, b) in _activeConnections) {
      ids.add(a);
      ids.add(b);
    }
    return ids;
  }

  List<ServiceNode> get _filteredNodes => _filterType == null
      ? kArchNodes
      : kArchNodes.where((n) => n.type == _filterType).toList();

  // ── Canvas coordinate helper ──────────────────────────────────────────────

  Offset? _cardCenterInCanvas(String id) {
    try {
      final cardCtx = _cardKeys[id]?.currentContext;
      final canvasCtx = _canvasKey.currentContext;
      if (cardCtx == null || canvasCtx == null) return null;
      if (!cardCtx.mounted || !canvasCtx.mounted) return null;

      final cardBox = cardCtx.findRenderObject() as RenderBox?;
      final canvasBox = canvasCtx.findRenderObject() as RenderBox?;
      if (cardBox == null || canvasBox == null) return null;
      if (!cardBox.hasSize || !canvasBox.hasSize) return null;

      final globalCenter = cardBox.localToGlobal(
        Offset(cardBox.size.width / 2, cardBox.size.height / 2),
      );
      return canvasBox.globalToLocal(globalCenter);
    } catch (_) {
      return null;
    }
  }

  // ── Stats ─────────────────────────────────────────────────────────────────

  int get _onlineCount =>
      kArchNodes.where((n) => n.status == NodeStatus.online).length;

  int get _degradedCount =>
      kArchNodes.where((n) => n.status == NodeStatus.degraded).length;

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.archBackground,
      body: SafeArea(
        child: Column(
          children: [
            ArchAppBar(
              pulseAnim: _pulseController,
              onlineCount: _onlineCount,
              degradedCount: _degradedCount,
            ),
            ArchFilterChips(
              selected: _filterType,
              onChanged: (type) {
                setState(() => _filterType = type);
                if (_selected != null &&
                    type != null &&
                    _selected!.type != type) {
                  _closePanel();
                }
              },
            ),
            const ArchHealthStrip(),
            Expanded(
              child: Stack(
                children: [
                  // 1. Dot grid
                  const Positioned.fill(child: ArchDotGrid()),

                  // 2. Connection lines
                  Positioned.fill(
                    key: _canvasKey,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _flowController,
                        _revealAnim,
                      ]),
                      builder: (_, _) => CustomPaint(
                        // ← FIXED: __ not _
                        painter: ArchLinePainter(
                          activeConnections: _activeConnections,
                          centerFn: _cardCenterInCanvas,
                          flowProgress: _flowController.value,
                          revealProgress: _revealAnim.value,
                        ),
                      ),
                    ),
                  ),

                  // 3. Node grid
                  _buildNodeGrid(),

                  // 4. Draggable spec panel
                  if (_selected != null)
                    FadeTransition(
                      opacity: _panelAnim,
                      child: DraggableScrollableSheet(
                        initialChildSize: 0.42,
                        minChildSize: 0.28,
                        maxChildSize: 0.85,
                        snap: true,
                        snapSizes: const [0.28, 0.42, 0.85],
                        builder: (_, scrollController) => ArchSpecPanel(
                          node: _selected!,
                          tabController: _tabController,
                          onClose: _closePanel,
                          allNodes: kArchNodes,
                          scrollController: scrollController, // ← NEW
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Node grid ─────────────────────────────────────────────────────────────

  Widget _buildNodeGrid() {
    final filtered = _filteredNodes;

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.filter_list_off,
              color: AppColors.archTextMuted,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              'No nodes match this filter',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 13,
                color: AppColors.archTextMuted,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = (constraints.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(filtered.length, (i) {
              final node = filtered[i];
              final idx = kArchNodes.indexWhere((n) => n.id == node.id);
              final isSelected = _selected?.id == node.id;
              final isConnected = _connectedIds.contains(node.id);
              final dimmed = _selected != null && !isSelected && !isConnected;

              return ScaleTransition(
                scale: _cardEntryAnims[idx],
                child: FadeTransition(
                  opacity: _cardEntryAnims[idx],
                  child: SizedBox(
                    width: cardWidth,
                    child: ArchNodeCard(
                      key: _cardKeys[node.id],
                      node: node,
                      isSelected: isSelected,
                      isConnected: isConnected,
                      dimmed: dimmed,
                      onTap: () => _onCardTap(node),
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
