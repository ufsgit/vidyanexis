import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/controller/dashboard_provider.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/models/follow_up_status_model.dart';
import 'package:vidyanexis/controller/models/search_lead_status_model.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/presentation/pages/dashboard/renvolt_lead_data_page.dart';

class DashboardRenvoltTab extends StatefulWidget {
  final DashboardProvider dashBoardProvider;

  const DashboardRenvoltTab({
    super.key,
    required this.dashBoardProvider,
  });

  @override
  State<DashboardRenvoltTab> createState() => _DashboardRenvoltTabState();
}

class _DashboardRenvoltTabState extends State<DashboardRenvoltTab> {
  final Set<String> _expandedSections = {};

  DashboardProvider get dashBoardProvider => widget.dashBoardProvider;

  @override
  Widget build(BuildContext context) {
    final sections = dashBoardProvider.renvoltDashboardSections;

    if (sections.isEmpty && dashBoardProvider.isDashBoardLoading) {
      return _buildSkeleton(context);
    }

    if (sections.isEmpty) {
      return const SizedBox(
        height: 300,
        child: Center(
          child: Text('No data available'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < sections.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _buildSectionCard(context, sections[i]),
        ],
      ],
    );
  }

  Widget _buildSectionCard(
      BuildContext context, RenvoltDashboardSection section) {
    final items = section.counts.entries.toList();
    final isExpanded = _expandedSections.contains(section.key);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: isExpanded
                ? const BorderRadius.vertical(top: Radius.circular(6))
                : BorderRadius.circular(6),
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedSections.remove(section.key);
                } else {
                  _expandedSections.add(section.key);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      section.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${items.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF475569),
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: items.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'No items available',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        int crossAxisCount = 2;
                        double aspectRatio = 1.05;

                        if (constraints.maxWidth > 1200) {
                          crossAxisCount = 4;
                          aspectRatio = 2.4;
                        } else if (constraints.maxWidth > 900) {
                          crossAxisCount = 4;
                          aspectRatio = 2.0;
                        } else if (constraints.maxWidth > 600) {
                          crossAxisCount = 3;
                          aspectRatio = 1.6;
                        } else if (constraints.maxWidth > 400) {
                          crossAxisCount = 2;
                          aspectRatio = 1.15;
                        }

                        const double spacing = 24.0;

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: spacing,
                            mainAxisSpacing: spacing,
                            childAspectRatio: aspectRatio,
                          ),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final keyword = item.key;
                            final count = item.value;
                            final theme = _getCardThemeForKeyword(keyword);

                            return _RenvoltDashboardCard(
                              keyword: keyword,
                              count: count,
                              theme: theme,
                              onTap: () => _handleCardTap(
                                context: context,
                                section: section,
                                keyword: keyword,
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _handleCardTap({
    required BuildContext context,
    required RenvoltDashboardSection section,
    required String keyword,
  }) async {
    int statusId = 0;
    final normalized = keyword.trim().toLowerCase();
    if (section.isSalesSection &&
        normalized != 'total' &&
        normalized != 'total_leads') {
      statusId = (await _resolveStatusId(context, keyword)) ?? 0;
    }

    if (!context.mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RenvoltLeadDataPage(
          source: keyword,
          fromDate: dashBoardProvider.formattedFromDate,
          toDate: dashBoardProvider.formattedToDate,
          user: dashBoardProvider.selectedUser,
          statusId: statusId,
        ),
      ),
    );

    if (context.mounted) {
      await dashBoardProvider.getLeadDashboardCount(
        context: context,
        forceRefresh: true,
      );
    }
  }

  Future<int?> _resolveStatusId(BuildContext context, String keyword) async {
    final dropDownProvider =
        Provider.of<DropDownProvider>(context, listen: false);

    String norm(String s) =>
        s.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

    final normKey = norm(keyword);
    if (normKey.isEmpty) return null;

    int? searchInList(Iterable<dynamic> list) {
      for (var item in list) {
        String name = '';
        int id = 0;
        if (item is SearchLeadStatusModel) {
          name = item.statusName ?? '';
          id = item.statusId ?? 0;
        } else if (item is FollowUpStatusModel) {
          name = item.statusName ?? '';
          id = item.statusId ?? 0;
        } else if (item is Map) {
          name = (item['Status_Name'] ??
                  item['status_name'] ??
                  item['StatusName'] ??
                  item['name'] ??
                  '')
              .toString();
          id = int.tryParse((item['Status_Id'] ??
                      item['status_id'] ??
                      item['StatusId'] ??
                      item['id'] ??
                      0)
                  .toString()) ??
              0;
        }
        if (id > 0 && norm(name) == normKey) {
          return id;
        }
      }
      for (var item in list) {
        String name = '';
        int id = 0;
        if (item is SearchLeadStatusModel) {
          name = item.statusName ?? '';
          id = item.statusId ?? 0;
        } else if (item is FollowUpStatusModel) {
          name = item.statusName ?? '';
          id = item.statusId ?? 0;
        } else if (item is Map) {
          name = (item['Status_Name'] ??
                  item['status_name'] ??
                  item['StatusName'] ??
                  item['name'] ??
                  '')
              .toString();
          id = int.tryParse((item['Status_Id'] ??
                      item['status_id'] ??
                      item['StatusId'] ??
                      item['id'] ??
                      0)
                  .toString()) ??
              0;
        }
        if (id > 0 &&
            (norm(name).contains(normKey) || normKey.contains(norm(name)))) {
          return id;
        }
      }
      return null;
    }

    final fromLead = searchInList(dropDownProvider.leadStatuses);
    if (fromLead != null && fromLead > 0) return fromLead;

    final fromFollowUp = searchInList(dropDownProvider.followUpData);
    if (fromFollowUp != null && fromFollowUp > 0) return fromFollowUp;

    try {
      final response = await HttpRequest.httpGetRequest(
        endPoint: '${HttpUrls.searchStatus}?status_Name=',
      );
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        List<dynamic> rawList = [];
        if (data is List) {
          rawList = data;
        } else if (data is Map && data['data'] is List) {
          rawList = data['data'];
        }
        if (rawList.isNotEmpty) {
          final newModels = rawList
              .whereType<Map<String, dynamic>>()
              .map((m) => SearchLeadStatusModel.fromJson(m))
              .toList();
          if (newModels.isNotEmpty && dropDownProvider.leadStatuses.isEmpty) {
            dropDownProvider.setLeadStatuses(newModels);
          }
          final matchId = searchInList(rawList);
          if (matchId != null && matchId > 0) return matchId;
        }
      }
    } catch (e) {
      debugPrint('Error searching status id: $e');
    }

    return null;
  }

  _RenvoltCardTheme _getCardThemeForKeyword(String keyword) {
    const blue = [Color(0xFFEDF3FC), Color(0xFFE3ECFA)];
    const blueAccent = Color(0xFF1D6FE8);
    const indigo = [Color(0xFFEDEBF9), Color(0xFFE5E3F6)];
    const indigoAccent = Color(0xFF5B4CE6);
    const purple = [Color(0xFFF5EAF7), Color(0xFFEEE0F2)];
    const purpleAccent = Color(0xFFB832C7);
    const rose = [Color(0xFFFCEAEB), Color(0xFFF8DFE2)];
    const roseAccent = Color(0xFFE12D4D);
    const green = [Color(0xFFE9F6EC), Color(0xFFDFEFE3)];
    const greenAccent = Color(0xFF16A34A);
    const amber = [Color(0xFFFAF0E6), Color(0xFFF5E7DA)];
    const amberAccent = Color(0xFFEA8C00);

    final lower = keyword.toLowerCase();
    if (lower.contains('fresh') || lower.contains('new')) {
      return const _RenvoltCardTheme(amber, amberAccent, Icons.bolt_outlined);
    } else if (lower.contains('hot')) {
      return const _RenvoltCardTheme(rose, roseAccent, Icons.whatshot_outlined);
    } else if (lower.contains('converted') ||
        lower.contains('completed') ||
        lower.contains('confirmed')) {
      return const _RenvoltCardTheme(
          green, greenAccent, Icons.check_circle_outline);
    } else if (lower.contains('pending') || lower.contains('ongoing')) {
      return const _RenvoltCardTheme(
          amber, amberAccent, Icons.pending_actions_outlined);
    } else if (lower.contains('not_interested') ||
        lower.contains('not interested') ||
        lower.contains('rejected') ||
        lower.contains('complaint')) {
      return const _RenvoltCardTheme(rose, roseAccent, Icons.error_outline);
    } else if (lower.contains('loan')) {
      return const _RenvoltCardTheme(
          purple, purpleAccent, Icons.currency_rupee_outlined);
    } else if (lower.contains('feasibility') ||
        lower.contains('kseb') ||
        lower.contains('mnre')) {
      return const _RenvoltCardTheme(
          indigo, indigoAccent, Icons.assignment_outlined);
    } else if (lower.contains('total')) {
      return const _RenvoltCardTheme(blue, blueAccent, Icons.group_outlined);
    }

    const palettes = [
      _RenvoltCardTheme(blue, blueAccent, Icons.assignment_outlined),
      _RenvoltCardTheme(indigo, indigoAccent, Icons.search_outlined),
      _RenvoltCardTheme(purple, purpleAccent, Icons.insert_chart_outlined),
      _RenvoltCardTheme(rose, roseAccent, Icons.pie_chart_outline),
      _RenvoltCardTheme(green, greenAccent, Icons.analytics_outlined),
      _RenvoltCardTheme(amber, amberAccent, Icons.trending_up_outlined),
    ];
    return palettes[keyword.hashCode.abs() % palettes.length];
  }

  Widget _buildSkeleton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.0),
      ),
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.4,
        ),
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 30,
                    width: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 12,
                    width: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RenvoltCardTheme {
  final List<Color> gradientColors;
  final Color accentColor;
  final IconData icon;
  const _RenvoltCardTheme(this.gradientColors, this.accentColor, this.icon);
}

class _RenvoltDashboardCard extends StatefulWidget {
  final String keyword;
  final int count;
  final _RenvoltCardTheme theme;
  final VoidCallback onTap;

  const _RenvoltDashboardCard({
    required this.keyword,
    required this.count,
    required this.theme,
    required this.onTap,
  });

  @override
  State<_RenvoltDashboardCard> createState() => _RenvoltDashboardCardState();
}

class _RenvoltDashboardCardState extends State<_RenvoltDashboardCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final String displayTitle =
        widget.keyword.replaceAll('_', ' ').toUpperCase();

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.96 : (_isHovered ? 1.03 : 1.0),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, _isHovered ? -4.0 : 0.0, 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.theme.gradientColors,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.theme.accentColor
                    .withValues(alpha: _isHovered ? 0.35 : 0.0),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.theme.accentColor
                      .withValues(alpha: _isHovered ? 0.22 : 0.08),
                  blurRadius: _isHovered ? 18 : 10,
                  offset: Offset(0, _isHovered ? 8 : 4),
                )
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.count.toString(),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        displayTitle,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                          letterSpacing: 0.3,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      widget.theme.icon,
                      color: widget.theme.accentColor,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
