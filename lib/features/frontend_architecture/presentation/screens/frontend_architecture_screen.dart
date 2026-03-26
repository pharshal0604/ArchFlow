// lib/features/frontend_architecture/presentation/frontend_architecture_screen.dart

import 'package:archflow/features/backend_architecture/presentation/widgets/arch_dot_grid.dart';
import 'package:archflow/features/frontend_architecture/models/frontend_node.dart';
import 'package:archflow/features/frontend_architecture/presentation/widgets/frontend_app_bar.dart';
import 'package:archflow/features/frontend_architecture/presentation/widgets/frontend_health_strip.dart';
import 'package:archflow/features/frontend_architecture/presentation/widgets/frontend_line_painter.dart';
import 'package:archflow/features/frontend_architecture/presentation/widgets/frontend_node_card.dart';
import 'package:archflow/features/frontend_architecture/presentation/widgets/frontend_spec_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:archflow/core/constants/app_enums.dart';
import 'package:archflow/core/theme/app_color.dart';

class FrontendArchitectureScreen extends StatefulWidget {
  const FrontendArchitectureScreen({super.key});

  @override
  State<FrontendArchitectureScreen> createState() =>
      _FrontendArchitectureScreenState();
}

class _FrontendArchitectureScreenState extends State<FrontendArchitectureScreen>
    with TickerProviderStateMixin {
  FrontendNode? _selected;
  // ✅ FIX 1: removed _filterType

  final Map<String, GlobalKey> _cardKeys = {
    for (final n in kFrontendNodes) n.id: GlobalKey(),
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
      kFrontendNodes.length,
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

  void _onCardTap(FrontendNode node) {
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

  // ✅ FIX 2: removed visibleIds filter logic entirely
  List<(String, String)> get _activeConnections {
    if (_selected == null) return [];
    final result = <(String, String)>[];
    for (final to in _selected!.connectedTo) {
      result.add((_selected!.id, to));
    }
    for (final node in kFrontendNodes) {
      if (node.id != _selected!.id &&
          node.connectedTo.contains(_selected!.id)) {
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

  // ✅ FIX 3: removed _filteredNodes getter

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

  int get _onlineCount =>
      kFrontendNodes.where((n) => n.status == NodeStatus.online).length;
  int get _degradedCount =>
      kFrontendNodes.where((n) => n.status == NodeStatus.degraded).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.archBackground,
      body: SafeArea(
        child: Column(
          children: [
            FrontendAppBar(
              pulseAnim: _pulseController,
              onlineCount: _onlineCount,
              degradedCount: _degradedCount,
            ),
            // ✅ FIX 4: removed ArchFilterChips widget
            const FrontendHealthStrip(),
            Expanded(
              child: Stack(
                children: [
                  const Positioned.fill(child: ArchDotGrid()),
                  Positioned.fill(
                    key: _canvasKey,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _flowController,
                        _revealAnim,
                      ]),
                      builder: (_, _) => CustomPaint(
                        // ✅ FIX 5: was (_, _)
                        painter: FrontendLinePainter(
                          activeConnections: _activeConnections,
                          centerFn: _cardCenterInCanvas,
                          flowProgress: _flowController.value,
                          revealProgress: _revealAnim.value,
                        ),
                      ),
                    ),
                  ),
                  _buildNodeGrid(),
                  if (_selected != null)
                    FadeTransition(
                      opacity: _panelAnim,
                      child: DraggableScrollableSheet(
                        initialChildSize: 0.42,
                        minChildSize: 0.28,
                        maxChildSize: 0.85,
                        snap: true,
                        snapSizes: const [0.28, 0.42, 0.85],
                        builder: (_, scrollController) => FrontendSpecPanel(
                          node: _selected!,
                          tabController: _tabController,
                          onClose: _closePanel,
                          allNodes: kFrontendNodes,
                          scrollController: scrollController,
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

  Widget _buildNodeGrid() {
    // ✅ FIX 6: removed filtered + empty check, direct kFrontendNodes
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = (constraints.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(kFrontendNodes.length, (i) {
              final node = kFrontendNodes[i]; // ✅ FIX 7: direct index
              final isSelected = _selected?.id == node.id;
              final isConnected = _connectedIds.contains(node.id);
              final dimmed = _selected != null && !isSelected && !isConnected;
              return ScaleTransition(
                scale: _cardEntryAnims[i], // ✅ FIX 8: i directly, no idx
                child: FadeTransition(
                  opacity: _cardEntryAnims[i],
                  child: SizedBox(
                    width: cardWidth,
                    child: FrontendNodeCard(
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
