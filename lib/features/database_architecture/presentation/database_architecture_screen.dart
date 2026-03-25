// lib/features/database_architecture/presentation/database_architecture_screen.dart

import 'package:archflow/features/architecture/presentation/widget/arch_dot_grid.dart';
import 'package:flutter/material.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/features/database_architecture/models/database_node.dart';
import 'widgets/db_app_bar.dart';
import 'widgets/db_line_painter.dart';
import 'widgets/db_node_card.dart';
import 'widgets/db_spec_panel.dart';

class DatabaseArchitectureScreen extends StatefulWidget {
  const DatabaseArchitectureScreen({super.key});

  @override
  State<DatabaseArchitectureScreen> createState() =>
      _DatabaseArchitectureScreenState();
}

class _DatabaseArchitectureScreenState extends State<DatabaseArchitectureScreen>
    with TickerProviderStateMixin {
  DatabaseNode? _selected;

  late AnimationController _pulseController;
  late AnimationController _flowController;
  late AnimationController _revealController;
  late AnimationController _panelController;
  late List<AnimationController> _cardEntryControllers;

  late Animation<double> _revealAnim;
  late Animation<double> _panelAnim;
  late List<Animation<double>> _cardEntryAnims;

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
      duration: const Duration(milliseconds: 350),
    );
    _panelAnim = CurvedAnimation(
      parent: _panelController,
      curve: Curves.easeOutCubic,
    );

    _cardEntryControllers = List.generate(
      kDatabaseNodes.length,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 480),
      ),
    );
    _cardEntryAnims = _cardEntryControllers
        .map((c) => CurvedAnimation(parent: c, curve: Curves.easeOutBack))
        .toList();

    for (int i = 0; i < _cardEntryControllers.length; i++) {
      Future.delayed(Duration(milliseconds: 90 * i), () {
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
    for (final c in _cardEntryControllers) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Selection ────────────────────────────────────────────────────────────────

  void _onCardTap(DatabaseNode node) {
    if (_selected?.id == node.id) {
      _closePanel();
    } else {
      setState(() => _selected = node);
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

  // ── Active connections ────────────────────────────────────────────────────────

  List<(String, String)> get _activeConnections {
    if (_selected == null) return [];
    final result = <(String, String)>[];

    for (final to in _selected!.connectedTo) {
      result.add((_selected!.id, to));
    }
    for (final node in kDatabaseNodes) {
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

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.archBackground,
      body: SafeArea(
        child: Column(
          children: [
            DbAppBar(pulseAnim: _pulseController),
            Expanded(
              child: Stack(
                children: [
                  // 1. Dot grid
                  const Positioned.fill(child: ArchDotGrid()),

                  // 2. Connection canvas
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _flowController,
                        _revealAnim,
                      ]),
                      builder: (_, _) => CustomPaint(
                        painter: DbLinePainter(
                          nodes: kDatabaseNodes,
                          activeConnections: _activeConnections,
                          selectedId: _selected?.id,
                          flowProgress: _flowController.value,
                          revealProgress: _revealAnim.value,
                        ),
                      ),
                    ),
                  ),

                  // 3. Topology canvas — horizontal scroll, position-based
                  _buildTopologyCanvas(),

                  // 4. Spec panel
                  if (_selected != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: DbSpecPanel(
                        node: _selected!,
                        sizeAnim: _panelAnim,
                        onClose: _closePanel,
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

  // ── Topology canvas ───────────────────────────────────────────────────────────

  Widget _buildTopologyCanvas() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: kDbCanvasWidth,
        height: kDbCanvasHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: List.generate(kDatabaseNodes.length, (i) {
            final node = kDatabaseNodes[i];
            final isSelected = _selected?.id == node.id;
            final isConnected = _connectedIds.contains(node.id);
            final dimmed = _selected != null && !isSelected && !isConnected;

            return Positioned(
              left: node.canvasX,
              top: node.canvasY,
              child: ScaleTransition(
                scale: _cardEntryAnims[i],
                child: FadeTransition(
                  opacity: _cardEntryAnims[i],
                  child: DbNodeCard(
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
        ),
      ),
    );
  }
}
