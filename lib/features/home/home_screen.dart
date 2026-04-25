import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/network_image_with_fallback.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/star_rating.dart';
import '../../core/widgets/shimmer_loading.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/error_state_widget.dart';
import '../../data/models/photographer.dart';
import '../photographer/photographer_profile_screen.dart';
import '../notifications/notifications_screen.dart';
import '../auth/auth_controller.dart';
import 'home_controller.dart';
import 'package:get/get.dart';

// ══════════════════════════════════════════════════════════════
//  PALETTE  — White + Purple
// ══════════════════════════════════════════════════════════════
class _P {
  // backgrounds
  static const bg      = Color(0xFFF7F5FF); // warm off-white with purple tint
  static const surface = Color(0xFFFFFFFF);
  static const card    = Color(0xFFFFFFFF);

  // purple scale
  static const p900    = Color(0xFF3B0764);
  static const p700    = Color(0xFF6D28D9);
  static const p600    = Color(0xFF7C3AED);
  static const p500    = Color(0xFF8B5CF6);
  static const p400    = Color(0xFFA78BFA);
  static const p100    = Color(0xFFEDE9FE);
  static const p50     = Color(0xFFF5F3FF);

  // text
  static const ink     = Color(0xFF1A0A2E); // near-black with purple tint
  static const subtext = Color(0xFF7B6EA0);
  static const muted   = Color(0xFFB3A8D0);

  // divider
  static const divider = Color(0xFFEAE4F6);
}

// ══════════════════════════════════════════════════════════════
//  HOME SCREEN
// ══════════════════════════════════════════════════════════════
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final HomeController _homeCtrl = Get.put(HomeController());
  final _categories = [
    'All', 'Wedding', 'Portrait', 'Fashion', 'Nature', 'Events', 'Food',
  ];
  int _catIdx = 0;
  late final AnimationController _ac;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..forward();
    _fade = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    return Scaffold(
      backgroundColor: _P.bg,
      body: CustomScrollView(
        controller: _homeCtrl.scrollController,
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [

          // ── Premium Loading Scanner ─────────────────────────
          CupertinoSliverRefreshControl(
            refreshTriggerPullDistance: 110.0,
            refreshIndicatorExtent: 60.0,
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 2000));
            },
            builder: (context, refreshState, pulledExtent, refreshTriggerPullDistance, refreshIndicatorExtent) {
              final double percentage = (pulledExtent / refreshTriggerPullDistance).clamp(0.0, 1.0);
              return Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Smooth glowing morphing pill
                      Transform.scale(
                        scale: percentage,
                        child: Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: _P.surface,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: _P.p500.withOpacity(0.15), blurRadius: 16, offset: const Offset(0, 8)),
                              BoxShadow(color: _P.p500.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
                            ],
                          ),
                        ),
                      ),
                      // Dynamic scanner ring
                      if (refreshState == RefreshIndicatorMode.drag || refreshState == RefreshIndicatorMode.armed)
                        SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                            value: percentage,
                            strokeWidth: 2.5,
                            backgroundColor: _P.p100,
                            valueColor: const AlwaysStoppedAnimation<Color>(_P.p600),
                          ),
                        )
                      else if (refreshState == RefreshIndicatorMode.refresh || refreshState == RefreshIndicatorMode.done)
                        const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            backgroundColor: _P.p100,
                            valueColor: AlwaysStoppedAnimation<Color>(_P.p600),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),

          // ── Hero Header ─────────────────────────────────────
          SliverToBoxAdapter(child: _HeroHeader(fade: _fade)),

          // ── Search Bar ──────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: _SearchBar(),
            ),
          ),

          // // ── Stats Row ───────────────────────────────────────
          // SliverToBoxAdapter(
          //   child: Padding(
          //     padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          //     child: _StatsRow(),
          //   ),
          // ),

          // ── Featured Banner ─────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
              child: _FeaturedBanner(),
            ),
          ),

          // ── Categories label ────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
              child: _SectionLabel(title: 'EXPLORE BY STYLE'),
            ),
          ),

          // ── Category chips ──────────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 46,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(left: 20),
                itemCount: _categories.length,
                itemBuilder: (_, i) => _CategoryChip(
                  label: _categories[i],
                  selected: i == _catIdx,
                  onTap: () {
                    setState(() => _catIdx = i);
                    _homeCtrl.filterByCategory(_categories[i]);
                  },
                ),
              ),
            ),
          ),

          // ── Top Photographers label ──────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _SectionLabel(title: 'TOP PHOTOGRAPHERS'),
                  GestureDetector(
                    onTap: () {},
                    child: const Text('See All',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _P.p600,
                            letterSpacing: 0.3)),
                  ),
                ],
              ),
            ),
          ),

          // ── Horizontal photographer cards ────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 318,
              child: Obx(() {
                if (_homeCtrl.isLoading.value && _homeCtrl.topPhotographers.isEmpty) {
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 20),
                    itemCount: 3,
                    itemBuilder: (_, __) => const ShimmerPhotographerCard(),
                  );
                }
                if (_homeCtrl.hasError.value) {
                  return ErrorStateWidget(
                    title: 'Couldn\'t load photographers',
                    onRetry: () => _homeCtrl.fetchHomeData(),
                  );
                }
                if (_homeCtrl.topPhotographers.isEmpty) {
                  return EmptyStateWidget.noPhotographers();
                }
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(left: 20),
                  itemCount: _homeCtrl.topPhotographers.length,
                  itemBuilder: (_, i) => _PhotographerCard(
                    photographer: _homeCtrl.topPhotographers[i],
                    onTap: () => Navigator.push(
                      context,
                      _pageRoute(PhotographerProfileScreen(
                          photographer: _homeCtrl.topPhotographers[i],
                          heroTag: 'top-avatar')),
                    ),
                  ),
                );
              }),
            ),
          ),

          // ── Near You label ───────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _SectionLabel(title: 'NEAR YOU'),
                  GestureDetector(
                    onTap: () {},
                    child: Row(children: const [
                      Icon(Icons.map_outlined, size: 13, color: _P.p600),
                      SizedBox(width: 4),
                      Text('Map View',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _P.p600,
                              letterSpacing: 0.3)),
                    ]),
                  ),
                ],
              ),
            ),
          ),

          // ── Near You list ────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            sliver: Obx(() {
               if (_homeCtrl.isLoading.value && _homeCtrl.nearYouPhotographers.isEmpty) {
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, __) => const ShimmerListItem(),
                      childCount: 4,
                    ),
                  );
               }
               if (_homeCtrl.nearYouPhotographers.isEmpty) {
                 return SliverToBoxAdapter(child: EmptyStateWidget.noPhotographers());
               }
               return SliverList(
                delegate: SliverChildBuilderDelegate(
                      (_, i) => PhotographerListItem(
                    photographer: _homeCtrl.nearYouPhotographers[i],
                    heroTagPrefix: 'near-avatar',
                    onTap: () => Navigator.push(
                      context,
                      _pageRoute(PhotographerProfileScreen(
                          photographer: _homeCtrl.nearYouPhotographers[i],
                          heroTag: 'near-avatar')),
                    ),
                  ),
                  childCount: _homeCtrl.nearYouPhotographers.length,
                ),
              );
            }),
          ),

          // ── Loading More indicator ─────────────────────────────
          SliverToBoxAdapter(
            child: Obx(() {
              if (!_homeCtrl.isLoadingMore.value) return const SizedBox(height: 100);
              return const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 100),
                child: ShimmerListItem(),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  HERO HEADER
// ══════════════════════════════════════════════════════════════
class _HeroHeader extends StatelessWidget {
  final Animation<double> fade;
  const _HeroHeader({required this.fade});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: Stack(
        children: [
          // Background photo
          Positioned.fill(
            child: NetworkImageWithFallback(
              url:
              'https://images.unsplash.com/photo-1492691527719-9d1e07e534b4?w=800',
              fit: BoxFit.cover,
            ),
          ),
          // Top dark scrim
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xCC1A0A2E), Color(0x00000000)],
                  stops: [0.0, 0.60],
                ),
              ),
            ),
          ),
          // Bottom scrim fades into warm-white bg
          Positioned(
            bottom: 0, left: 0, right: 0, height: 90,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Color(0xFFF7F5FF), Colors.transparent],
                ),
              ),
            ),
          ),
          // Purple radial orb accent (top-right)
          Positioned(
            top: -50, right: -50,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [_P.p600.withOpacity(0.32), Colors.transparent],
                ),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: FadeTransition(
              opacity: fade,
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Good Morning,',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white.withOpacity(0.65),
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: 0.4),
                              ),
                              const SizedBox(height: 2),
                              Obx(() {
                                final user = Get.find<AuthController>().currentUser.value;
                                final name = user != null ? user.name.split(' ').first : 'Guest';
                                return Text(
                                  '$name 👋',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: 26,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: -0.5,
                                      height: 1.15),
                                );
                              }),
                            ],
                          ),
                        ),
                        _NotificationButton(),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Location pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.22)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on_rounded,
                              color: _P.p400, size: 13),
                          const SizedBox(width: 5),
                          Text(
                            'Kolkata, West Bengal',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.88)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  NOTIFICATION BUTTON
// ══════════════════════════════════════════════════════════════
class _NotificationButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const NotificationsScreen())),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Colors.white.withOpacity(0.14),
              border: Border.all(color: Colors.white.withOpacity(0.22)),
            ),
            child: const Icon(Icons.notifications_outlined,
                color: Colors.white, size: 20),
          ),
          Positioned(
            top: 9,
            right: 9,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _P.p500,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  SEARCH BAR
// ══════════════════════════════════════════════════════════════
class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: _P.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _P.divider),
          boxShadow: [
            BoxShadow(
                color: _P.p600.withOpacity(0.08),
                blurRadius: 18,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: _P.muted, size: 20),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Search photographers...',
                style: TextStyle(
                    fontSize: 14,
                    color: _P.muted,
                    fontWeight: FontWeight.w400),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [_P.p500, _P.p700]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.tune_rounded,
                  color: Colors.white, size: 14),
            ),
          ],
        ),
      ),
    );
  }
}
//
// // ══════════════════════════════════════════════════════════════
// //  STATS ROW
// // ══════════════════════════════════════════════════════════════
// class _StatsRow extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final stats = [
//       {'icon': Icons.camera_alt_outlined,  'value': '1,200+', 'label': 'Photographers'},
//       {'icon': Icons.star_rounded,          'value': '4.9',    'label': 'Avg Rating'},
//       {'icon': Icons.check_circle_outline,  'value': '320+',   'label': 'Verified'},
//     ];
//     return Row(
//       children: List.generate(stats.length, (i) {
//         final s = stats[i];
//         return Expanded(
//           child: Container(
//             margin: EdgeInsets.only(right: i < 2 ? 10 : 0),
//             padding: const EdgeInsets.symmetric(vertical: 14),
//             decoration: BoxDecoration(
//               color: _P.surface,
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(color: _P.divider),
//               boxShadow: [
//                 BoxShadow(
//                     color: _P.p600.withOpacity(0.06),
//                     blurRadius: 10,
//                     offset: const Offset(0, 3)),
//               ],
//             ),
//             child: Column(
//               children: [
//                 Container(
//                   width: 34, height: 34,
//                   decoration: BoxDecoration(
//                     color: _P.p100,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Icon(s['icon'] as IconData,
//                       color: _P.p600, size: 17),
//                 ),
//                 const SizedBox(height: 7),
//                 Text(s['value'] as String,
//                     style: const TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w800,
//                         color: _P.ink,
//                         letterSpacing: -0.3)),
//                 const SizedBox(height: 2),
//                 Text(s['label'] as String,
//                     style: const TextStyle(
//                         fontSize: 10,
//                         color: _P.subtext,
//                         fontWeight: FontWeight.w500,
//                         letterSpacing: 0.2)),
//               ],
//             ),
//           ),
//         );
//       }),
//     );
//   }
// }

// ══════════════════════════════════════════════════════════════
//  FEATURED BANNER
// ══════════════════════════════════════════════════════════════
class _FeaturedBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 215,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: _P.p600.withOpacity(0.30),
              blurRadius: 28,
              offset: const Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Right-side photo
            Positioned.fill(
              child: Row(children: [
                Expanded(flex: 3, child: Container()),
                Expanded(
                  flex: 2,
                  child: NetworkImageWithFallback(
                    url:
                    'https://images.unsplash.com/photo-1606216794074-735e91aa2c92?w=400',
                    fit: BoxFit.cover,
                    height: 215,
                  ),
                ),
              ]),
            ),
            // Purple gradient overlay
            Positioned.fill(
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _P.p900,
                      _P.p700,
                      Color(0xEE7C3AED),
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.48, 0.58, 0.70],
                  ),
                ),
              ),
            ),
            // Top shimmer
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.07),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Text content
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Tag pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.25)),
                    ),
                    child: const Text(
                      'FEATURED OFFER',
                      style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Monsoon\nPortrait Sale',
                    style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                        letterSpacing: -0.4),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.local_offer_rounded,
                        color: _P.p400, size: 13),
                    const SizedBox(width: 5),
                    Text('Up to 30% off',
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.80),
                            fontWeight: FontWeight.w500)),
                  ]),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 9),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.14),
                              blurRadius: 8,
                              offset: const Offset(0, 3)),
                        ],
                      ),
                      child: const Text(
                        'Explore Now',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _P.p700,
                            letterSpacing: 0.2),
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
}

// ══════════════════════════════════════════════════════════════
//  SECTION LABEL  (small-caps with purple accent bar)
// ══════════════════════════════════════════════════════════════
class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_P.p400, _P.p700],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _P.p600,
              letterSpacing: 2.5),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  CATEGORY CHIP
// ══════════════════════════════════════════════════════════════
class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(right: 10),
        padding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(colors: [_P.p500, _P.p700])
              : null,
          color: selected ? null : _P.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: selected ? Colors.transparent : _P.divider),
          boxShadow: selected
              ? [
            BoxShadow(
                color: _P.p600.withOpacity(0.30),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ]
              : [
            BoxShadow(
                color: _P.p600.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
            color: selected ? Colors.white : _P.subtext,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  PHOTOGRAPHER CARD  (horizontal scroll)
// ══════════════════════════════════════════════════════════════
class _PhotographerCard extends StatelessWidget {
  final Photographer photographer;
  final VoidCallback onTap;
  const _PhotographerCard(
      {required this.photographer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 195,
        margin: const EdgeInsets.only(right: 16, bottom: 4),
        decoration: BoxDecoration(
          color: _P.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _P.divider),
          boxShadow: [
            BoxShadow(
                color: _P.p600.withOpacity(0.09),
                blurRadius: 18,
                offset: const Offset(0, 5)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(22)),
              child: Stack(children: [
                Hero(
                  tag: 'top-avatar-${photographer.id}',
                  child: NetworkImageWithFallback(
                      url: photographer.portfolio.isNotEmpty ? photographer.portfolio[0] : '',
                      height: 155,
                      width: 195,
                      fit: BoxFit.cover),
                ),
                // Bottom gradient
                Positioned(
                  bottom: 0, left: 0, right: 0, height: 60,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xAA000000), Colors.transparent],
                      ),
                    ),
                  ),
                ),
                // Rating badge
                Positioned(
                  top: 10, right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.93),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.10),
                            blurRadius: 6),
                      ],
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.star_rounded,
                          color: Color(0xFFF59E0B), size: 12),
                      const SizedBox(width: 3),
                      Text(photographer.rating.toString(),
                          style: const TextStyle(
                              color: _P.ink,
                              fontSize: 11,
                              fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
                // Verified badge
                if (photographer.isVerified)
                  Positioned(
                    bottom: 8, left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [_P.p500, _P.p700]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.verified_rounded,
                                size: 9, color: Colors.white),
                            SizedBox(width: 3),
                            Text('Verified',
                                style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.3)),
                          ]),
                    ),
                  ),
              ]),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(photographer.name,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _P.ink,
                          letterSpacing: -0.1),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(photographer.specialty,
                      style: const TextStyle(
                          fontSize: 11,
                          color: _P.subtext,
                          fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 10),
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        color: _P.muted, size: 12),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                          photographer.location.split(',')[0],
                          style: const TextStyle(
                              fontSize: 11, color: _P.muted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  // Price pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _P.p100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '₹${(photographer.pricePerHour / 100).round() * 100}/hr',
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _P.p700),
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
}

// ══════════════════════════════════════════════════════════════
//  PHOTOGRAPHER LIST ITEM  — public / reusable
// ══════════════════════════════════════════════════════════════
class PhotographerListItem extends StatelessWidget {
  final Photographer photographer;
  final VoidCallback onTap;
  final String heroTagPrefix;
  const PhotographerListItem(
      {super.key, required this.photographer, required this.onTap, this.heroTagPrefix = 'near-avatar'});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _P.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _P.divider),
          boxShadow: [
            BoxShadow(
                color: _P.p600.withOpacity(0.07),
                blurRadius: 14,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail with verified dot
            Stack(
              children: [
                Hero(
                  tag: '$heroTagPrefix-${photographer.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: NetworkImageWithFallback(
                        url: photographer.portfolio.isNotEmpty ? photographer.portfolio[0] : '',
                        width: 88,
                        height: 88,
                        fit: BoxFit.cover),
                  ),
                ),
                if (photographer.isVerified)
                  Positioned(
                    bottom: 4, right: 4,
                    child: Container(
                      width: 18, height: 18,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [_P.p500, _P.p700]),
                        shape: BoxShape.circle,
                        border:
                        Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: const Icon(Icons.verified_rounded,
                          size: 10, color: Colors.white),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(photographer.name,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _P.ink,
                          letterSpacing: -0.2),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(photographer.specialty,
                      style: const TextStyle(
                          fontSize: 12, color: _P.subtext)),
                  const SizedBox(height: 7),
                  Row(children: [
                    StarRating(rating: photographer.rating),
                    const SizedBox(width: 6),
                    Text('(${photographer.reviewCount})',
                        style: const TextStyle(
                            fontSize: 11, color: _P.muted)),
                  ]),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      // Price pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: _P.p100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '₹${(photographer.pricePerHour / 100).round() * 100}/hr',
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _P.p700),
                        ),
                      ),
                      // Location
                      Row(children: [
                        const Icon(Icons.location_on_outlined,
                            color: _P.muted, size: 12),
                        const SizedBox(width: 3),
                        Text(photographer.location.split(',')[0],
                            style: const TextStyle(
                                fontSize: 11, color: _P.subtext)),
                      ]),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  PAGE ROUTE — smooth fade transition
// ══════════════════════════════════════════════════════════════
Route _pageRoute(Widget page) => PageRouteBuilder(
  pageBuilder: (_, a, __) => page,
  transitionsBuilder: (_, anim, __, child) => FadeTransition(
    opacity:
    CurvedAnimation(parent: anim, curve: Curves.easeOut),
    child: child,
  ),
  transitionDuration: const Duration(milliseconds: 280),
);